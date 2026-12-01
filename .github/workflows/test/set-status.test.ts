import { beforeEach, describe, expect, it } from "vitest";
import { CheckConclusion, CheckStatus, CommitStatusState } from "../../shared/src/github.ts";
import { fullGitSha } from "../../shared/test/examples.ts";
import {
  MONITORED_STATUS_CHECKS,
  selectChecksForEvent,
  shouldSyncStatusesForEvent,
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

      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith({
        owner: "test-owner",
        repo: "test-repo",
        sha: fullGitSha,
        state: expectedState,
        context: "Swagger Avocado",
        target_url: expectedUrl,
      });
      expect(core.setOutput).toHaveBeenCalledWith("arm_signoff_recheck_needed", "true");
    },
  );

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

  it("isolates per-check sync errors so sibling checks and ARM recheck still complete before failing", async () => {
    github.rest.repos.createCommitStatus
      .mockRejectedValueOnce(new Error("transient API error"))
      .mockResolvedValueOnce({});

    await expect(
      syncMonitoredStatusesImpl({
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
      }),
    ).rejects.toThrow("Failed to sync 1 check status(es): Swagger Avocado: transient API error");

    // First check (Swagger Avocado) failed, yet sibling check (Swagger ModelValidation) still wrote.
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledTimes(2);
    expect(github.rest.repos.createCommitStatus).toHaveBeenNthCalledWith(
      2,
      expect.objectContaining({ context: "Swagger ModelValidation" }),
    );
    expect(core.error).toHaveBeenCalledWith(
      "Failed to sync status 'Swagger Avocado': transient API error",
    );
    expect(core.setOutput).toHaveBeenCalledWith("arm_signoff_recheck_needed", "false");
  });

  it("emits arm_signoff_recheck_needed immediately so a later check failure cannot suppress ARM dispatch", async () => {
    github.rest.repos.createCommitStatus
      .mockResolvedValueOnce({})
      .mockRejectedValueOnce(new Error("transient API error"));

    await expect(
      syncMonitoredStatusesImpl({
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
      }),
    ).rejects.toThrow(
      "Failed to sync 1 check status(es): Swagger ModelValidation: transient API error",
    );

    expect(core.setOutput).toHaveBeenCalledWith("arm_signoff_recheck_needed", "true");
  });

  it("sets arm_signoff_recheck_needed to false for non-ARM checks", async () => {
    await syncMonitoredStatusesImpl({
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

    expect(core.setOutput).toHaveBeenCalledWith("arm_signoff_recheck_needed", "false");
  });

  it("avoids ARM signoff loops on unchanged non-targeted runs, supports targeted retries, and suppresses stale heads", async () => {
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
    const noLoop = await syncMonitoredStatusesImpl({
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
    expect(noLoop).toEqual({ changedContexts: [], armSignoffRecheckNeeded: false });
    expect(core.setOutput).toHaveBeenLastCalledWith("arm_signoff_recheck_needed", "false");

    // Unchanged status on an Avocado-targeted retry -> still emits recheck.
    const retry = await syncMonitoredStatusesImpl({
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
    expect(retry).toEqual({ changedContexts: [], armSignoffRecheckNeeded: true });
    expect(core.setOutput).toHaveBeenLastCalledWith("arm_signoff_recheck_needed", "true");

    // Stale head (armSignoffEligible: false) -> never emits recheck even when targeted.
    const stale = await syncMonitoredStatusesImpl({
      owner: "test-owner",
      repo: "test-repo",
      head_sha: fullGitSha,
      issue_number: 123,
      target_url: "https://test.com/run",
      github,
      core,
      checks: [AVOCADO_CHECK],
      eventTargetedContexts: new Set(["Swagger Avocado"]),
      armSignoffEligible: false,
    });
    expect(stale).toEqual({ changedContexts: [], armSignoffRecheckNeeded: false });
    expect(core.setOutput).toHaveBeenLastCalledWith("arm_signoff_recheck_needed", "false");
  });

  it("fails closed on unverified overrides and skips extra API calls for already-recorded failed runs", async () => {
    github.rest.issues.listLabelsOnIssue.mockResolvedValue({
      data: [{ name: "typespec-suppressions-approved" }],
    });
    github.rest.actions.listWorkflowRunsForRepo.mockResolvedValue({
      data: [
        {
          id: 777,
          name: "TypeSpec Suppressions - Analyze Code",
          status: CheckStatus.COMPLETED,
          conclusion: CheckConclusion.FAILURE,
          updated_at: "2026-01-01",
          html_url: "https://test.com/actions/runs/777",
        },
        {
          id: 888,
          name: "Swagger ModelValidation - Analyze Code",
          status: CheckStatus.COMPLETED,
          conclusion: CheckConclusion.FAILURE,
          updated_at: "2026-01-01",
          html_url: "https://test.com/actions/runs/888",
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
            context: "Swagger ModelValidation",
            state: CommitStatusState.FAILURE,
            description: null,
            target_url: "https://test.com/actions/runs/888/job/999?pr=123",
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
      target_url: "https://test.com/current-run",
      github,
      core,
      checks: MONITORED_STATUS_CHECKS.filter((c) =>
        ["TypeSpec Suppressions", "Swagger ModelValidation"].includes(c.requiredStatusName),
      ),
      unverifiedOverrideContexts: new Set(["TypeSpec Suppressions"]),
    });

    // Only TypeSpec Suppressions queried artifacts (ModelValidation reused its existing failed job URL).
    expect(github.rest.actions.listWorkflowRunArtifacts).toHaveBeenCalledTimes(1);
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith({
      owner: "test-owner",
      repo: "test-repo",
      sha: fullGitSha,
      state: CommitStatusState.FAILURE,
      context: "TypeSpec Suppressions",
      target_url: "https://test.com/actions/runs/777",
    });
    expect(result).toEqual({
      changedContexts: ["TypeSpec Suppressions"],
      armSignoffRecheckNeeded: false,
    });
  });

  it("reuses pre-fetched PR labels, workflow runs, and cached artifacts without extra API calls", async () => {
    const listRunArtifacts = () => Promise.resolve([{ name: "job-summary" }]);

    await syncMonitoredStatusesImpl({
      owner: "test-owner",
      repo: "test-repo",
      head_sha: fullGitSha,
      issue_number: 123,
      target_url: "https://test.com/current-run",
      github,
      core,
      checks: [AVOCADO_CHECK],
      prLabels: [],
      workflowRuns: [
        {
          id: 555,
          name: "Swagger Avocado - Analyze Code",
          status: CheckStatus.COMPLETED,
          conclusion: CheckConclusion.FAILURE,
          updated_at: "2026-01-01",
          html_url: "https://test.com/actions/runs/555",
        },
      ] as unknown as Parameters<typeof syncMonitoredStatusesImpl>[0]["workflowRuns"],
      listRunArtifacts,
    });

    expect(github.rest.issues.listLabelsOnIssue).not.toHaveBeenCalled();
    expect(github.rest.actions.listWorkflowRunsForRepo).not.toHaveBeenCalled();
    expect(github.rest.actions.listWorkflowRunArtifacts).not.toHaveBeenCalled();
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith({
      owner: "test-owner",
      repo: "test-repo",
      sha: fullGitSha,
      state: CommitStatusState.FAILURE,
      context: "Swagger Avocado",
      target_url: "https://test.com/actions/runs/555",
    });
  });

  it("syncs statuses on open PR, non-skipped workflow_run, and workflow_dispatch backfill events", () => {
    expect(
      shouldSyncStatusesForEvent(
        Object.assign(createMockContext(), { eventName: "workflow_dispatch", payload: {} }),
      ),
    ).toBe(true);
    expect(
      shouldSyncStatusesForEvent(
        Object.assign(createMockContext(), {
          eventName: "workflow_run",
          payload: { workflow_run: { conclusion: CheckConclusion.SUCCESS } },
        }),
      ),
    ).toBe(true);
    expect(
      shouldSyncStatusesForEvent(
        Object.assign(createMockContext(), {
          eventName: "pull_request_target",
          payload: { pull_request: { state: "closed" } },
        }),
      ),
    ).toBe(false);
  });
});
