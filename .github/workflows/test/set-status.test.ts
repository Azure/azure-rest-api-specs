import { beforeEach, describe, expect, it } from "vitest";
import { CheckConclusion, CheckStatus, CommitStatusState } from "../../shared/src/github.ts";
import { fullGitSha } from "../../shared/test/examples.ts";
import {
  findLatestWorkflowRun,
  matchesWorkflowName,
  mergeTriggeringWorkflowRun,
  MONITORED_STATUS_CHECKS,
  selectChecksForEvent,
  syncMonitoredStatuses,
} from "../src/set-status.ts";
import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";

const AVOCADO_CHECK = MONITORED_STATUS_CHECKS.find(
  (c) => c.requiredStatusName === "Swagger Avocado",
)!;

describe("findLatestWorkflowRun", () => {
  it("matches canonical and [TEST-IGNORE] names and returns the most recently updated run", () => {
    expect(
      matchesWorkflowName("Swagger Avocado - Analyze Code", "Swagger Avocado - Analyze Code"),
    ).toBe(true);
    expect(
      matchesWorkflowName(
        "[TEST-IGNORE] Swagger Avocado - Analyze Code",
        "Swagger Avocado - Analyze Code",
      ),
    ).toBe(true);
    expect(matchesWorkflowName("Other Workflow", "Swagger Avocado - Analyze Code")).toBe(false);
    expect(matchesWorkflowName(null, "Swagger Avocado - Analyze Code")).toBe(false);

    const latest = findLatestWorkflowRun(
      [
        {
          id: 1,
          name: "Swagger Avocado - Analyze Code",
          updated_at: "2026-01-01T00:00:00Z",
        },
        {
          id: 2,
          name: "[TEST-IGNORE] Swagger Avocado - Analyze Code",
          updated_at: "2026-01-02T00:00:00Z",
        },
        {
          id: 3,
          name: "Unrelated Workflow",
          updated_at: "2026-01-03T00:00:00Z",
        },
      ],
      "Swagger Avocado - Analyze Code",
    );
    expect(latest?.id).toBe(2);
  });
});

describe("selectChecksForEvent", () => {
  it("selects all checks on PR open/synchronize/reopened", () => {
    for (const action of ["opened", "synchronize", "reopened"]) {
      const context = Object.assign(createMockContext(), {
        eventName: "pull_request_target",
        payload: { action, pull_request: { state: "open" } },
      });
      expect(selectChecksForEvent(context)).toHaveLength(MONITORED_STATUS_CHECKS.length);
    }
  });

  it("selects only checks matching the changed override label", () => {
    const breakingChangeContext = Object.assign(createMockContext(), {
      eventName: "pull_request_target",
      payload: {
        action: "labeled",
        pull_request: { state: "open" },
        label: { name: "BreakingChange-Approved-Benign" },
      },
    });
    expect(selectChecksForEvent(breakingChangeContext).map((c) => c.requiredStatusName)).toEqual([
      "Swagger BreakingChange",
      "Breaking Change(Cross-Version)",
    ]);

    const unrelatedLabelContext = Object.assign(createMockContext(), {
      eventName: "pull_request_target",
      payload: {
        action: "labeled",
        pull_request: { state: "open" },
        label: { name: "Service Attention" },
      },
    });
    expect(selectChecksForEvent(unrelatedLabelContext)).toEqual([]);
  });

  it("selects only the matching analyzer workflow (including TEST-IGNORE) and skips unrelated events", () => {
    const analyzerContext = Object.assign(createMockContext(), {
      eventName: "workflow_run",
      payload: {
        action: "completed",
        workflow_run: {
          name: "[TEST-IGNORE] Swagger LintDiff - Analyze Code",
          conclusion: CheckConclusion.SUCCESS,
        },
      },
    });
    expect(selectChecksForEvent(analyzerContext).map((c) => c.requiredStatusName)).toEqual([
      "Swagger LintDiff",
    ]);

    for (const ignored of [
      {
        eventName: "workflow_run",
        payload: {
          action: "completed",
          workflow_run: {
            name: "Swagger LintDiff - Analyze Code",
            conclusion: CheckConclusion.SKIPPED,
          },
        },
      },
      { eventName: "workflow_dispatch", payload: {} },
    ]) {
      expect(selectChecksForEvent(Object.assign(createMockContext(), ignored))).toEqual([]);
    }
  });
});

type SyncOptions = Parameters<typeof syncMonitoredStatuses>[0];

describe("syncMonitoredStatuses", () => {
  let core: ReturnType<typeof createMockCore>;
  let github: ReturnType<typeof createMockGithub>;

  beforeEach(() => {
    core = createMockCore();
    github = createMockGithub();
  });

  function sync(
    overrides: Partial<Omit<SyncOptions, "workflowRuns" | "listRunArtifacts">> & {
      workflowRuns?: object[];
      artifactsByRun?: Record<number, string[]>;
    } = {},
  ) {
    const { workflowRuns = [], artifactsByRun = {}, ...rest } = overrides;
    return syncMonitoredStatuses({
      owner: "test-owner",
      repo: "test-repo",
      head_sha: fullGitSha,
      issue_number: 123,
      target_url: "https://test.com/run",
      github,
      core,
      checks: [AVOCADO_CHECK],
      prLabels: [],
      workflowRuns: workflowRuns as SyncOptions["workflowRuns"],
      listRunArtifacts: (runId) =>
        Promise.resolve((artifactsByRun[runId] ?? []).map((name) => ({ name }))),
      ...rest,
    });
  }

  function mockCombinedStatuses(
    statuses: { context: string; state: string; description: string | null; target_url: string }[],
  ) {
    github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
      data: { statuses, total_count: statuses.length },
    });
  }

  it.each([null, undefined, "", "abc123"])("throws when head_sha is %o", async (head_sha) => {
    await expect(sync({ head_sha: head_sha as string })).rejects.toThrow(
      "head_sha is not a valid full git SHA",
    );
  });

  it.each([null, undefined, NaN, 0, -1])("throws when issue_number is %o", async (issue_number) => {
    await expect(sync({ issue_number: issue_number as number })).rejects.toThrow(
      "issue_number must be a positive integer",
    );
  });

  it.each([
    [
      CheckStatus.COMPLETED,
      CheckConclusion.SUCCESS,
      CommitStatusState.SUCCESS,
      [],
      "https://test.com/workflow_run_html_url",
    ],
    [
      CheckStatus.COMPLETED,
      CheckConclusion.FAILURE,
      CommitStatusState.FAILURE,
      [],
      "https://test.com/job_html_url?pr=123",
    ],
    [
      CheckStatus.COMPLETED,
      CheckConclusion.FAILURE,
      CommitStatusState.FAILURE,
      ["job-summary"],
      "https://test.com/workflow_run_html_url",
    ],
    [
      CheckStatus.IN_PROGRESS,
      null,
      CommitStatusState.PENDING,
      [],
      "https://test.com/workflow_run_html_url",
    ],
    [null, null, CommitStatusState.PENDING, [], "https://test.com/set_status_url"],
  ])(
    "maps analyzer state (%s, %s, %o) => %s (%s)",
    async (checkStatus, checkConclusion, expectedState, artifactNames, expectedUrl) => {
      if (checkConclusion === CheckConclusion.FAILURE) {
        github.rest.actions.listJobsForWorkflowRun.mockResolvedValue({
          data: [
            { conclusion: CheckConclusion.FAILURE, html_url: "https://test.com/job_html_url" },
          ],
        });
      }

      const result = await sync({
        target_url: "https://test.com/set_status_url",
        workflowRuns: checkStatus
          ? [
              {
                id: 42,
                name: "Swagger Avocado - Analyze Code",
                status: checkStatus,
                conclusion: checkConclusion,
                updated_at: "2026-01-01",
                html_url: "https://test.com/workflow_run_html_url",
              },
            ]
          : [],
        artifactsByRun: { 42: artifactNames },
      });

      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith({
        owner: "test-owner",
        repo: "test-repo",
        sha: fullGitSha,
        state: expectedState,
        context: "Swagger Avocado",
        target_url: expectedUrl,
      });
      expect(result).toEqual({ armSignoffRecheckNeeded: true, errors: [] });
      expect(core.setOutput).not.toHaveBeenCalled();
    },
  );

  it("links approved statuses to the analyzer report and skips unchanged writes", async () => {
    mockCombinedStatuses([
      {
        context: "Swagger LintDiff",
        state: CommitStatusState.SUCCESS,
        description: null,
        target_url: "https://test.com/lintdiff-run",
      },
      {
        context: "Swagger ModelValidation",
        state: CommitStatusState.PENDING,
        description: null,
        target_url: "https://test.com/previous-run",
      },
    ]);

    await sync({
      target_url: "https://test.com/current-run",
      prLabels: ["Approved-Avocado"],
      workflowRuns: [
        {
          id: 1,
          name: "Swagger Avocado - Analyze Code",
          status: CheckStatus.COMPLETED,
          conclusion: CheckConclusion.FAILURE,
          updated_at: "2026-01-01",
          html_url: "https://test.com/avocado-run",
        },
        {
          id: 2,
          name: "Swagger LintDiff - Analyze Code",
          status: CheckStatus.COMPLETED,
          conclusion: CheckConclusion.SUCCESS,
          updated_at: "2026-01-01",
          html_url: "https://test.com/lintdiff-run",
        },
      ],
      artifactsByRun: { 1: ["job-summary"] },
      checks: MONITORED_STATUS_CHECKS.filter((c) =>
        ["Swagger Avocado", "Swagger LintDiff", "Swagger ModelValidation"].includes(
          c.requiredStatusName,
        ),
      ),
    });

    expect(github.rest.repos.getCombinedStatusForRef).toHaveBeenCalledTimes(1);
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith({
      owner: "test-owner",
      repo: "test-repo",
      sha: fullGitSha,
      state: CommitStatusState.SUCCESS,
      context: "Swagger Avocado",
      description: "Found label 'Approved-Avocado'",
      target_url: "https://test.com/avocado-run",
    });
  });

  it("isolates per-check sync errors so sibling checks still run and returns errors", async () => {
    github.rest.repos.createCommitStatus
      .mockRejectedValueOnce(new Error("transient API error"))
      .mockResolvedValueOnce({});

    const result = await sync({
      checks: MONITORED_STATUS_CHECKS.filter((c) =>
        ["Swagger ModelValidation", "Swagger Avocado"].includes(c.requiredStatusName),
      ),
    });

    // First check (Swagger Avocado) failed, yet sibling check (Swagger ModelValidation) still wrote.
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledTimes(2);
    expect(github.rest.repos.createCommitStatus).toHaveBeenNthCalledWith(
      2,
      expect.objectContaining({ context: "Swagger ModelValidation" }),
    );
    expect(core.error).toHaveBeenCalledWith(
      "Failed to sync status 'Swagger Avocado': transient API error",
    );
    expect(result.armSignoffRecheckNeeded).toBe(false);
    expect(result.errors.map((e) => e.message)).toEqual(["Swagger Avocado: transient API error"]);
  });

  it("preserves armSignoffRecheckNeeded when a later check fails", async () => {
    github.rest.repos.createCommitStatus
      .mockResolvedValueOnce({})
      .mockRejectedValueOnce(new Error("transient API error"));

    const result = await sync({
      checks: MONITORED_STATUS_CHECKS.filter((c) =>
        ["Swagger Avocado", "Swagger ModelValidation"].includes(c.requiredStatusName),
      ),
    });

    expect(result.armSignoffRecheckNeeded).toBe(true);
    expect(result.errors.map((e) => e.message)).toEqual([
      "Swagger ModelValidation: transient API error",
    ]);
  });

  it("returns armSignoffRecheckNeeded false for non-ARM checks", async () => {
    const result = await sync({
      checks: MONITORED_STATUS_CHECKS.filter(
        (c) => c.requiredStatusName === "TypeSpec Suppressions",
      ),
    });

    expect(result).toEqual({ armSignoffRecheckNeeded: false, errors: [] });
  });

  it("avoids ARM signoff loops on unchanged non-targeted runs and preserves targeted retries", async () => {
    const workflowRuns = [
      {
        id: 10,
        name: "Swagger Avocado - Analyze Code",
        status: CheckStatus.COMPLETED,
        conclusion: CheckConclusion.SUCCESS,
        updated_at: "2026-01-01",
        html_url: "https://test.com/avocado-run",
      },
    ];
    mockCombinedStatuses([
      {
        context: "Swagger Avocado",
        state: CommitStatusState.SUCCESS,
        description: null,
        target_url: "https://test.com/avocado-run",
      },
    ]);

    // Unchanged status on workflow_dispatch (empty eventTargetedContexts) -> no ARM loop.
    expect(await sync({ workflowRuns, eventTargetedContexts: new Set() })).toEqual({
      armSignoffRecheckNeeded: false,
      errors: [],
    });

    // Unchanged status on an Avocado-targeted retry -> still signals recheck.
    expect(
      await sync({ workflowRuns, eventTargetedContexts: new Set(["Swagger Avocado"]) }),
    ).toEqual({ armSignoffRecheckNeeded: true, errors: [] });
  });

  it("preserves existing fallback URL for label-overridden checks without an analyzer run", async () => {
    mockCombinedStatuses([
      {
        context: "Swagger Avocado",
        state: CommitStatusState.SUCCESS,
        description: "Found label 'Approved-Avocado'",
        target_url: "https://test.com/previous-summarize-run",
      },
    ]);
    const options = {
      target_url: "https://test.com/new-summarize-run",
      prLabels: ["Approved-Avocado"],
      eventTargetedContexts: new Set<string>(),
    };

    const result = await sync(options);

    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
    expect(result).toEqual({ armSignoffRecheckNeeded: false, errors: [] });

    // Once an analyzer run appears, the status upgrades its target_url to the analyzer report.
    const upgradedResult = await sync({
      ...options,
      workflowRuns: [
        {
          id: 55,
          name: "Swagger Avocado - Analyze Code",
          status: CheckStatus.COMPLETED,
          conclusion: CheckConclusion.FAILURE,
          updated_at: "2026-01-01",
          html_url: "https://test.com/avocado-run",
        },
      ],
      artifactsByRun: { 55: ["job-summary"] },
    });

    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith({
      owner: "test-owner",
      repo: "test-repo",
      sha: fullGitSha,
      state: CommitStatusState.SUCCESS,
      context: "Swagger Avocado",
      description: "Found label 'Approved-Avocado'",
      target_url: "https://test.com/avocado-run",
    });
    expect(upgradedResult).toEqual({ armSignoffRecheckNeeded: true, errors: [] });
  });

  it("fails closed on unverified overrides and re-resolves failed job links on rerun attempt 2", async () => {
    github.rest.actions.listJobsForWorkflowRun.mockResolvedValue({
      data: [
        {
          conclusion: CheckConclusion.FAILURE,
          html_url: "https://test.com/actions/runs/888/job/1002",
        },
      ],
    });
    mockCombinedStatuses([
      {
        context: "Swagger ModelValidation",
        state: CommitStatusState.FAILURE,
        description: null,
        target_url: "https://test.com/actions/runs/888/job/999?pr=123",
      },
    ]);

    await sync({
      target_url: "https://test.com/current-run",
      prLabels: ["typespec-suppressions-approved"],
      workflowRuns: [
        {
          id: 777,
          run_attempt: 1,
          name: "TypeSpec Suppressions - Analyze Code",
          status: CheckStatus.COMPLETED,
          conclusion: CheckConclusion.FAILURE,
          updated_at: "2026-01-01",
          html_url: "https://test.com/actions/runs/777",
        },
        {
          id: 888,
          run_attempt: 2,
          name: "Swagger ModelValidation - Analyze Code",
          status: CheckStatus.COMPLETED,
          conclusion: CheckConclusion.FAILURE,
          updated_at: "2026-01-02",
          html_url: "https://test.com/actions/runs/888",
        },
      ],
      artifactsByRun: { 777: ["job-summary"] },
      checks: MONITORED_STATUS_CHECKS.filter((c) =>
        ["TypeSpec Suppressions", "Swagger ModelValidation"].includes(c.requiredStatusName),
      ),
      unverifiedOverrideContexts: new Set(["TypeSpec Suppressions"]),
    });

    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith({
      owner: "test-owner",
      repo: "test-repo",
      sha: fullGitSha,
      state: CommitStatusState.FAILURE,
      context: "TypeSpec Suppressions",
      target_url: "https://test.com/actions/runs/777",
    });
    // Attempt 2 on run 888 must not keep attempt 1's stale job/999 URL.
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith({
      owner: "test-owner",
      repo: "test-repo",
      sha: fullGitSha,
      state: CommitStatusState.FAILURE,
      context: "Swagger ModelValidation",
      target_url: "https://test.com/actions/runs/888/job/1002?pr=123",
    });
  });
});

describe("mergeTriggeringWorkflowRun", () => {
  type Runs = Parameters<typeof mergeTriggeringWorkflowRun>[0];

  function createCompletedRunContext(overrides: Record<string, unknown> = {}) {
    return Object.assign(createMockContext(), {
      eventName: "workflow_run",
      payload: {
        action: "completed",
        workflow_run: {
          id: 456,
          name: "Swagger Avocado - Analyze Code",
          event: "pull_request",
          head_sha: fullGitSha,
          status: CheckStatus.COMPLETED,
          conclusion: CheckConclusion.SUCCESS,
          run_attempt: 1,
          updated_at: "2026-12-02T18:00:00Z",
          html_url: "https://test.com/actions/runs/456",
          ...overrides,
        },
      },
    });
  }

  it("appends the triggering completed pull_request run when the runs list omits it", () => {
    const core = createMockCore();
    const merged = mergeTriggeringWorkflowRun([], createCompletedRunContext(), fullGitSha, core);

    expect(merged).toHaveLength(1);
    expect(merged[0]).toMatchObject({
      id: 456,
      status: CheckStatus.COMPLETED,
      conclusion: CheckConclusion.SUCCESS,
    });
  });

  it("ignores non-matching events, non-pull_request runs, and stale head SHAs", () => {
    const core = createMockCore();
    const otherSha = "1".repeat(40);
    const existing = [] as Runs;

    expect(
      mergeTriggeringWorkflowRun(
        existing,
        Object.assign(createMockContext(), { eventName: "pull_request_target", payload: {} }),
        fullGitSha,
        core,
      ),
    ).toBe(existing);

    expect(
      mergeTriggeringWorkflowRun(
        existing,
        createCompletedRunContext({ event: "workflow_dispatch" }),
        fullGitSha,
        core,
      ),
    ).toBe(existing);

    expect(
      mergeTriggeringWorkflowRun(
        existing,
        createCompletedRunContext({ head_sha: otherSha }),
        fullGitSha,
        core,
      ),
    ).toBe(existing);
  });

  it("replaces a stale listed entry for the same run but preserves a newer listed attempt", () => {
    const core = createMockCore();

    const replacedSameAttempt = mergeTriggeringWorkflowRun(
      [
        {
          id: 456,
          name: "Swagger Avocado - Analyze Code",
          status: CheckStatus.IN_PROGRESS,
          conclusion: null,
          run_attempt: 1,
          updated_at: "2026-12-02T17:59:00Z",
          html_url: "https://test.com/actions/runs/456",
        },
      ] as Runs,
      createCompletedRunContext({ run_attempt: 1 }),
      fullGitSha,
      core,
    );
    expect(replacedSameAttempt).toHaveLength(1);
    expect(replacedSameAttempt[0]).toMatchObject({
      id: 456,
      status: CheckStatus.COMPLETED,
      conclusion: CheckConclusion.SUCCESS,
    });

    const keptNewerAttempt = mergeTriggeringWorkflowRun(
      [
        {
          id: 456,
          name: "Swagger Avocado - Analyze Code",
          status: CheckStatus.IN_PROGRESS,
          conclusion: null,
          run_attempt: 2,
          updated_at: "2026-12-02T18:01:00Z",
          html_url: "https://test.com/actions/runs/456",
        },
      ] as Runs,
      createCompletedRunContext({ run_attempt: 1 }),
      fullGitSha,
      core,
    );
    expect(keptNewerAttempt).toHaveLength(1);
    expect(keptNewerAttempt[0]).toMatchObject({
      id: 456,
      status: CheckStatus.IN_PROGRESS,
      run_attempt: 2,
    });
  });

  it("keeps distinct newer runs intact so findLatestWorkflowRun prefers them", () => {
    const core = createMockCore();
    const merged = mergeTriggeringWorkflowRun(
      [
        {
          id: 457,
          name: "Swagger Avocado - Analyze Code",
          status: CheckStatus.IN_PROGRESS,
          conclusion: null,
          run_attempt: 1,
          updated_at: "2026-12-02T18:01:00Z",
          html_url: "https://test.com/actions/runs/457",
        },
      ] as Runs,
      createCompletedRunContext(),
      fullGitSha,
      core,
    );

    expect(findLatestWorkflowRun(merged, "Swagger Avocado - Analyze Code")?.id).toBe(457);
  });
});
