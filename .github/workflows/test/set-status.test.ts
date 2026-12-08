import { beforeEach, describe, expect, it } from "vitest";
import { CheckConclusion, CheckStatus, CommitStatusState } from "../../shared/src/github.ts";
import { fullGitSha } from "../../shared/test/examples.ts";
import {
  findLatestWorkflowRun,
  matchesWorkflowName,
  MONITORED_STATUS_CHECKS,
  selectChecksForEvent,
  syncMonitoredStatusesImpl,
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
  it("matches canonical and [TEST-IGNORE] names and returns the newest created run", () => {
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
          created_at: "2026-01-01T00:00:00Z",
          updated_at: "2026-01-01T00:00:00Z",
        },
        {
          id: 2,
          name: "[TEST-IGNORE] Swagger Avocado - Analyze Code",
          created_at: "2026-01-02T00:00:00Z",
          updated_at: "2026-01-02T00:00:00Z",
        },
        {
          id: 3,
          name: "Unrelated Workflow",
          created_at: "2026-01-03T00:00:00Z",
          updated_at: "2026-01-03T00:00:00Z",
        },
      ],
      "Swagger Avocado - Analyze Code",
    );
    expect(latest?.id).toBe(2);
  });

  it("does not let a delayed completion or rerun make an older workflow run newer", () => {
    const latest = findLatestWorkflowRun(
      [
        {
          id: 1,
          name: "Swagger LintDiff - Analyze Code",
          created_at: "2026-01-01T00:00:00Z",
          updated_at: "2026-01-03T00:00:00Z",
          run_attempt: 2,
        },
        {
          id: 2,
          name: "Swagger LintDiff - Analyze Code",
          created_at: "2026-01-02T00:00:00Z",
          updated_at: "2026-01-02T00:00:00Z",
        },
      ],
      "Swagger LintDiff - Analyze Code",
    );

    expect(latest?.id).toBe(2);
  });

  it("returns no run when matching runs have an ambiguous creation time", () => {
    const latest = findLatestWorkflowRun(
      [
        {
          id: 1,
          name: "Swagger LintDiff - Analyze Code",
          created_at: "2026-01-01T00:00:00Z",
        },
        {
          id: 2,
          name: "Swagger LintDiff - Analyze Code",
          created_at: "2026-01-01T00:00:00Z",
        },
      ],
      "Swagger LintDiff - Analyze Code",
    );

    expect(latest).toBeUndefined();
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

describe("syncMonitoredStatusesImpl", () => {
  let core: ReturnType<typeof createMockCore>;
  let github: ReturnType<typeof createMockGithub>;

  beforeEach(() => {
    core = createMockCore();
    github = createMockGithub();
  });

  it.each([null, undefined, "", "abc123"])("throws when head_sha is %o", async (head_sha) => {
    await expect(
      syncMonitoredStatusesImpl({
        owner: "test-owner",
        repo: "test-repo",
        head_sha: head_sha as string,
        issue_number: 123,
        target_url: "https://test.com/run",
        github,
        core,
        checks: [AVOCADO_CHECK],
      }),
    ).rejects.toThrow("head_sha is not a valid full git SHA");
  });

  it.each([null, undefined, NaN, 0, -1])("throws when issue_number is %o", async (issue_number) => {
    await expect(
      syncMonitoredStatusesImpl({
        owner: "test-owner",
        repo: "test-repo",
        head_sha: fullGitSha,
        issue_number: issue_number as number,
        target_url: "https://test.com/run",
        github,
        core,
        checks: [AVOCADO_CHECK],
      }),
    ).rejects.toThrow("issue_number must be a positive integer");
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
      if (checkStatus) {
        github.rest.actions.listWorkflowRunsForRepo.mockResolvedValue({
          data: [
            {
              id: 42,
              name: "Swagger Avocado - Analyze Code",
              status: checkStatus,
              conclusion: checkConclusion,
              updated_at: "2026-01-01",
              html_url: "https://test.com/workflow_run_html_url",
            },
          ],
        });
        github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({
          data: artifactNames.map((name) => ({ name })),
        });
        if (checkConclusion === CheckConclusion.FAILURE) {
          github.rest.actions.listJobsForWorkflowRun.mockResolvedValue({
            data: [
              { conclusion: CheckConclusion.FAILURE, html_url: "https://test.com/job_html_url" },
            ],
          });
        }
      }

      const result = await syncMonitoredStatusesImpl({
        owner: "test-owner",
        repo: "test-repo",
        head_sha: fullGitSha,
        issue_number: 123,
        target_url: "https://test.com/set_status_url",
        github,
        core,
        checks: [AVOCADO_CHECK],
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

  it("keeps status pending when matching runs cannot be ordered", async () => {
    github.rest.actions.listWorkflowRunsForRepo.mockResolvedValue({
      data: [
        {
          id: 42,
          name: "Swagger Avocado - Analyze Code",
          status: CheckStatus.COMPLETED,
          conclusion: CheckConclusion.SUCCESS,
          created_at: "2026-01-01T00:00:00Z",
          updated_at: "2026-01-01T00:00:00Z",
          html_url: "https://test.com/run-42",
        },
        {
          id: 43,
          name: "Swagger Avocado - Analyze Code",
          status: CheckStatus.COMPLETED,
          conclusion: CheckConclusion.FAILURE,
          created_at: "2026-01-01T00:00:00Z",
          updated_at: "2026-01-02T00:00:00Z",
          html_url: "https://test.com/run-43",
        },
      ],
    });

    await syncMonitoredStatusesImpl({
      owner: "test-owner",
      repo: "test-repo",
      head_sha: fullGitSha,
      issue_number: 123,
      target_url: "https://test.com/set_status_url",
      github,
      core,
      checks: [AVOCADO_CHECK],
    });

    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
      expect.objectContaining({
        state: CommitStatusState.PENDING,
        context: "Swagger Avocado",
        target_url: "https://test.com/set_status_url",
      }),
    );
    expect(core.info).toHaveBeenCalledWith(
      "Could not identify a unique latest run for 'Swagger Avocado - Analyze Code'; keeping its status pending.",
    );
  });

  it("shares API reads across checks, links approved statuses to the analyzer report, and skips unchanged writes", async () => {
    github.rest.issues.listLabelsOnIssue.mockResolvedValue({
      data: [{ name: "Approved-Avocado" }],
    });
    github.rest.actions.listWorkflowRunsForRepo.mockResolvedValue({
      data: [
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
    });
    github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({
      data: [{ name: "job-summary" }],
    });
    github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
      data: {
        statuses: [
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
        ],
        total_count: 2,
      },
    });

    await syncMonitoredStatusesImpl({
      owner: "test-owner",
      repo: "test-repo",
      head_sha: fullGitSha,
      issue_number: 123,
      target_url: "https://test.com/current-run",
      github,
      core,
      checks: MONITORED_STATUS_CHECKS.filter((c) =>
        ["Swagger Avocado", "Swagger LintDiff", "Swagger ModelValidation"].includes(
          c.requiredStatusName,
        ),
      ),
    });

    expect(github.rest.issues.listLabelsOnIssue).toHaveBeenCalledTimes(1);
    expect(github.rest.actions.listWorkflowRunsForRepo).toHaveBeenCalledTimes(1);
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

    const result = await syncMonitoredStatusesImpl({
      owner: "test-owner",
      repo: "test-repo",
      head_sha: fullGitSha,
      issue_number: 123,
      target_url: "https://test.com/run",
      github,
      core,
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

  it("includes the HTTP status when an API error has an empty message", async () => {
    github.rest.repos.createCommitStatus.mockRejectedValueOnce(
      Object.assign(new Error(""), { status: 500 }),
    );

    const result = await syncMonitoredStatusesImpl({
      owner: "test-owner",
      repo: "test-repo",
      head_sha: fullGitSha,
      issue_number: 123,
      target_url: "https://test.com/run",
      github,
      core,
      checks: [AVOCADO_CHECK],
    });

    expect(core.error).toHaveBeenCalledWith(
      "Failed to sync status 'Swagger Avocado': HTTP 500: Error",
    );
    expect(result.errors.map((error) => error.message)).toEqual([
      "Swagger Avocado: HTTP 500: Error",
    ]);
  });

  it("preserves armSignoffRecheckNeeded when a later check fails", async () => {
    github.rest.repos.createCommitStatus
      .mockResolvedValueOnce({})
      .mockRejectedValueOnce(new Error("transient API error"));

    const result = await syncMonitoredStatusesImpl({
      owner: "test-owner",
      repo: "test-repo",
      head_sha: fullGitSha,
      issue_number: 123,
      target_url: "https://test.com/run",
      github,
      core,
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
    const result = await syncMonitoredStatusesImpl({
      owner: "test-owner",
      repo: "test-repo",
      head_sha: fullGitSha,
      issue_number: 123,
      target_url: "https://test.com/run",
      github,
      core,
      checks: MONITORED_STATUS_CHECKS.filter(
        (c) => c.requiredStatusName === "TypeSpec Suppressions",
      ),
    });

    expect(result).toEqual({ armSignoffRecheckNeeded: false, errors: [] });
  });

  it("avoids ARM signoff loops on unchanged non-targeted runs and preserves targeted retries", async () => {
    github.rest.actions.listWorkflowRunsForRepo.mockResolvedValue({
      data: [
        {
          id: 10,
          name: "Swagger Avocado - Analyze Code",
          status: CheckStatus.COMPLETED,
          conclusion: CheckConclusion.SUCCESS,
          updated_at: "2026-01-01",
          html_url: "https://test.com/avocado-run",
        },
      ],
    });
    github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
      data: {
        statuses: [
          {
            context: "Swagger Avocado",
            state: CommitStatusState.SUCCESS,
            description: null,
            target_url: "https://test.com/avocado-run",
          },
        ],
        total_count: 1,
      },
    });

    // Unchanged status on workflow_dispatch (empty eventTargetedContexts) -> no ARM loop.
    const backfillResult = await syncMonitoredStatusesImpl({
      owner: "test-owner",
      repo: "test-repo",
      head_sha: fullGitSha,
      issue_number: 123,
      target_url: "https://test.com/run",
      github,
      core,
      checks: [AVOCADO_CHECK],
      eventTargetedContexts: new Set(),
    });
    expect(backfillResult).toEqual({ armSignoffRecheckNeeded: false, errors: [] });

    // Unchanged status on an Avocado-targeted retry -> still signals recheck.
    const retryResult = await syncMonitoredStatusesImpl({
      owner: "test-owner",
      repo: "test-repo",
      head_sha: fullGitSha,
      issue_number: 123,
      target_url: "https://test.com/run",
      github,
      core,
      checks: [AVOCADO_CHECK],
      eventTargetedContexts: new Set(["Swagger Avocado"]),
    });
    expect(retryResult).toEqual({ armSignoffRecheckNeeded: true, errors: [] });
  });

  it("preserves existing fallback URL for label-overridden checks without an analyzer run", async () => {
    github.rest.issues.listLabelsOnIssue.mockResolvedValue({
      data: [{ name: "Approved-Avocado" }],
    });
    github.rest.actions.listWorkflowRunsForRepo.mockResolvedValue({ data: [] });
    github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
      data: {
        statuses: [
          {
            context: "Swagger Avocado",
            state: CommitStatusState.SUCCESS,
            description: "Found label 'Approved-Avocado'",
            target_url: "https://test.com/previous-summarize-run",
          },
        ],
        total_count: 1,
      },
    });

    const result = await syncMonitoredStatusesImpl({
      owner: "test-owner",
      repo: "test-repo",
      head_sha: fullGitSha,
      issue_number: 123,
      target_url: "https://test.com/new-summarize-run",
      github,
      core,
      checks: [AVOCADO_CHECK],
      eventTargetedContexts: new Set(),
    });

    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
    expect(result).toEqual({ armSignoffRecheckNeeded: false, errors: [] });

    // Once an analyzer run appears, the status upgrades its target_url to the analyzer report.
    github.rest.actions.listWorkflowRunsForRepo.mockResolvedValue({
      data: [
        {
          id: 55,
          name: "Swagger Avocado - Analyze Code",
          status: CheckStatus.COMPLETED,
          conclusion: CheckConclusion.FAILURE,
          updated_at: "2026-01-01",
          html_url: "https://test.com/avocado-run",
        },
      ],
    });
    github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({
      data: [{ name: "job-summary" }],
    });

    const upgradedResult = await syncMonitoredStatusesImpl({
      owner: "test-owner",
      repo: "test-repo",
      head_sha: fullGitSha,
      issue_number: 123,
      target_url: "https://test.com/new-summarize-run",
      github,
      core,
      checks: [AVOCADO_CHECK],
      eventTargetedContexts: new Set(),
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
    github.rest.issues.listLabelsOnIssue.mockResolvedValue({
      data: [{ name: "typespec-suppressions-approved" }],
    });
    github.rest.actions.listWorkflowRunsForRepo.mockResolvedValue({
      data: [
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
    });
    github.rest.actions.listWorkflowRunArtifacts.mockImplementation(
      ({ run_id }: { run_id: number }) =>
        Promise.resolve({ data: run_id === 777 ? [{ name: "job-summary" }] : [] }),
    );
    github.rest.actions.listJobsForWorkflowRun.mockResolvedValue({
      data: [
        {
          conclusion: CheckConclusion.FAILURE,
          html_url: "https://test.com/actions/runs/888/job/1002",
        },
      ],
    });
    github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
      data: {
        statuses: [
          {
            context: "Swagger ModelValidation",
            state: CommitStatusState.FAILURE,
            description: null,
            target_url: "https://test.com/actions/runs/888/job/999?pr=123",
          },
        ],
        total_count: 1,
      },
    });

    await syncMonitoredStatusesImpl({
      owner: "test-owner",
      repo: "test-repo",
      head_sha: fullGitSha,
      issue_number: 123,
      target_url: "https://test.com/current-run",
      github,
      core,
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
