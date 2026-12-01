import { strToU8, zipSync } from "fflate";
import { describe, expect, it } from "vitest";
import {
  createIssueCommentsCache,
  GITHUB_ACTIONS_BOT_LOGIN,
} from "@azure-tools/github-core/comment";
import type { WorkflowRuns } from "@azure-tools/github-core/github";
import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";
import { REVIEW_REQUIRED_LABELS } from "../../../shared/src/breaking-change.ts";
import { CheckConclusion, CheckStatus } from "../../../shared/src/github.ts";
import { fullGitSha } from "../../../shared/test/examples.ts";
import {
  TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
  TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
} from "../../src/label.ts";
import { createWorkflowRunArtifactsCache } from "../../src/pr-feedback/archive.ts";
import {
  CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_PATH,
  SWAGGER_BREAKING_CHANGE_WORKFLOW_PATH,
  TYPESPEC_SUPPRESSIONS_WORKFLOW_PATH,
  type PrFeedbackWorkflowPolicy,
} from "../../src/pr-feedback/policy.ts";
import {
  reconcilePrFeedback,
  shouldReconcilePrFeedbackForEvent,
} from "../../src/pr-feedback/reconcile.ts";
import {
  formatSuppressionsStateMetadata,
  getSuppressionApprovalDigest,
  TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER,
  TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME,
  TYPESPEC_SUPPRESSIONS_REPORT_FILE_NAME,
  type TypeSpecSuppressionsReport,
} from "../../src/typespec-suppressions/suppressions-comment.ts";

function zipJson(fileName: string, payload: unknown): Buffer {
  return Buffer.from(zipSync({ [fileName]: strToU8(JSON.stringify(payload)) }));
}

function makeRun(
  overrides: Partial<{
    id: number;
    name: string;
    path: string;
    event: string;
    status: string;
    conclusion: string | null;
    updated_at: string;
    html_url: string;
    head_branch: string;
  }>,
): WorkflowRuns[number] {
  return {
    id: 100,
    name: "Workflow",
    path: ".github/workflows/demo.yaml",
    event: "pull_request",
    status: CheckStatus.COMPLETED,
    conclusion: CheckConclusion.SUCCESS,
    updated_at: "2026-01-01T00:00:00Z",
    html_url: "https://github.com/Azure/azure-rest-api-specs/actions/runs/100",
    head_branch: "feature",
    ...overrides,
  } as unknown as WorkflowRuns[number];
}

function makeSuppressionReport(
  justification: string,
  requiresApproval = true,
): TypeSpecSuppressionsReport {
  return {
    requiresApproval,
    newSuppressions: requiresApproval
      ? [
          {
            specPath: "specification/demo",
            sourceKind: "inline",
            ruleName: "@azure-tools/typespec-azure-core/no-rpc-path-params",
            justification,
            sourceFile: "specification/demo/main.tsp",
            anchorPath: "namespace:Demo/op:get",
            location: { line: 10, column: 1 },
            rawText: `#suppress "@azure-tools/typespec-azure-core/no-rpc-path-params" "${justification}"`,
          },
        ]
      : [],
  };
}

describe("reconcilePrFeedback", () => {
  it("reconciles declarative pr-feedback.json with bot-owned markers, batched labels, and error isolation", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    const policies: PrFeedbackWorkflowPolicy[] = [
      {
        workflowPath: ".github/workflows/good-analyzer.yaml",
        mode: "declarative",
        allowedCommentMarkers: ["GoodMarker"],
        allowedLabelsToAdd: ["GoodLabel"],
        allowedLabelsToRemove: ["ObsoleteLabel"],
      },
      {
        workflowPath: ".github/workflows/bad-analyzer.yaml",
        mode: "declarative",
        allowedCommentMarkers: ["BadMarker"],
        allowedLabelsToAdd: ["BadLabel"],
        allowedLabelsToRemove: [],
      },
    ];

    // Non-bot human comment spoofing GoodMarker must be ignored when updating bot-owned comments.
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 99,
          body: "Spoof\n<!-- GoodMarker -->",
          user: { login: "untrusted-user", type: "User" },
        },
      ],
    });
    github.rest.issues.createComment.mockResolvedValue({ data: { id: 200 } });

    github.rest.actions.listWorkflowRunArtifacts.mockImplementation(
      ({ run_id }: { run_id: number }) =>
        Promise.resolve({
          data: {
            artifacts: [
              {
                id: run_id * 10,
                name: "pr-feedback",
                size_in_bytes: 256,
                updated_at: "2026-01-01T00:00:00Z",
              },
            ],
          },
        }),
    );
    github.rest.actions.downloadArtifact.mockImplementation(
      ({ artifact_id }: { artifact_id: number }) => {
        if (artifact_id === 1010) {
          return Promise.resolve({
            data: zipJson("pr-feedback.json", {
              schemaVersion: 1,
              comments: [{ marker: "GoodMarker", action: "upsert", body: "Validated report" }],
              labels: { add: ["GoodLabel"], remove: ["ObsoleteLabel"] },
            }),
          });
        }
        // Bad analyzer tries to add a protected approval label -> rejected & isolated.
        return Promise.resolve({
          data: zipJson("pr-feedback.json", {
            schemaVersion: 1,
            labels: { add: ["ARMSignedOff"] },
          }),
        });
      },
    );

    const commentsCache = createIssueCommentsCache(github, "Azure", "specs", 42);
    const artifactsCache = createWorkflowRunArtifactsCache(github, "Azure", "specs");

    const result = await reconcilePrFeedback({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      headSha: fullGitSha,
      pr: { state: "open", head: { sha: fullGitSha }, labels: [{ name: "ObsoleteLabel" }] },
      workflowRuns: [
        makeRun({ id: 101, path: ".github/workflows/good-analyzer.yaml" }),
        makeRun({ id: 102, path: ".github/workflows/bad-analyzer.yaml" }),
      ],
      commentsCache,
      artifactsCache,
      policies,
    });

    expect(result.errors).toHaveLength(1);
    expect(result.errors[0].workflowPath).toBe(".github/workflows/bad-analyzer.yaml");
    expect(result.labelsAdded).toEqual(["GoodLabel"]);
    expect(result.labelsRemoved).toEqual(["ObsoleteLabel"]);
    expect(result.updatedLabels).toEqual(["GoodLabel"]);

    // Created a new bot comment rather than trying to edit the non-bot comment #99.
    expect(github.rest.issues.updateComment).not.toHaveBeenCalled();
    expect(github.rest.issues.createComment).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "specs",
      issue_number: 42,
      body: "Validated report\n<!-- GoodMarker -->",
    });
    expect(github.rest.issues.addLabels).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "specs",
      issue_number: 42,
      labels: ["GoodLabel"],
    });
    expect(github.rest.issues.removeLabel).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "specs",
      issue_number: 42,
      name: "ObsoleteLabel",
    });
  });

  it("reconciles breaking-change pair with precedence from pr-feedback.json and falls back to legacy artifacts", async () => {
    const github = createMockGithub();
    const core = createMockCore();

    github.rest.actions.listWorkflowRunArtifacts.mockImplementation(
      ({ run_id }: { run_id: number }) => {
        if (run_id === 201) {
          return Promise.resolve({
            data: {
              artifacts: [{ id: 2010, name: "pr-feedback", size_in_bytes: 128 }],
            },
          });
        }
        // Cross-version run from an un-rebased branch using legacy empty artifact names.
        return Promise.resolve({
          data: {
            artifacts: [{ id: 2020, name: `${REVIEW_REQUIRED_LABELS.BREAKING_CHANGE}=true` }],
          },
        });
      },
    );
    github.rest.actions.downloadArtifact.mockResolvedValue({
      data: zipJson("pr-feedback.json", {
        schemaVersion: 1,
        labels: { add: [REVIEW_REQUIRED_LABELS.VERSIONING], remove: [] },
      }),
    });

    const result = await reconcilePrFeedback({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      headSha: fullGitSha,
      pr: {
        state: "open",
        head: { sha: fullGitSha },
        labels: [{ name: REVIEW_REQUIRED_LABELS.VERSIONING }],
      },
      workflowRuns: [
        makeRun({ id: 201, path: SWAGGER_BREAKING_CHANGE_WORKFLOW_PATH }),
        makeRun({ id: 202, path: CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_PATH }),
      ],
      commentsCache: createIssueCommentsCache(github, "Azure", "specs", 42),
      artifactsCache: createWorkflowRunArtifactsCache(github, "Azure", "specs"),
    });

    // BreakingChangeReviewRequired takes precedence over VersioningReviewRequired.
    expect(result.labelsAdded).toEqual([REVIEW_REQUIRED_LABELS.BREAKING_CHANGE]);
    expect(result.labelsRemoved).toEqual([REVIEW_REQUIRED_LABELS.VERSIONING]);
    expect(result.updatedLabels).toEqual([REVIEW_REQUIRED_LABELS.BREAKING_CHANGE]);
  });

  it("waits until both breaking-change workflows complete before touching review-required labels", async () => {
    const github = createMockGithub();
    const core = createMockCore();

    const result = await reconcilePrFeedback({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      headSha: fullGitSha,
      pr: {
        state: "open",
        head: { sha: fullGitSha },
        labels: [{ name: REVIEW_REQUIRED_LABELS.BREAKING_CHANGE }],
      },
      workflowRuns: [
        makeRun({ id: 201, path: SWAGGER_BREAKING_CHANGE_WORKFLOW_PATH }),
        makeRun({
          id: 202,
          path: CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_PATH,
          status: CheckStatus.IN_PROGRESS,
          conclusion: null,
        }),
      ],
      commentsCache: createIssueCommentsCache(github, "Azure", "specs", 42),
      artifactsCache: createWorkflowRunArtifactsCache(github, "Azure", "specs"),
    });

    expect(result.labelsAdded).toEqual([]);
    expect(result.labelsRemoved).toEqual([]);
    expect(github.rest.actions.listWorkflowRunArtifacts).not.toHaveBeenCalled();
  });

  it("invalidates stale TypeSpec suppression approval on digest change even when triggered by another workflow", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    const oldReport = makeSuppressionReport("old justification");
    const newReport = makeSuppressionReport("changed justification");
    const oldDigest = getSuppressionApprovalDigest(oldReport);

    github.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 50,
          user: { login: GITHUB_ACTIONS_BOT_LOGIN, type: "Bot" },
          body: [
            "Old comment",
            formatSuppressionsStateMetadata({
              runId: 300,
              digest: oldDigest,
              approved: true,
              resolved: false,
            }),
            `<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
          ].join("\n"),
        },
      ],
    });
    github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({
      data: {
        artifacts: [
          {
            id: 3010,
            name: TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME,
            size_in_bytes: 512,
          },
        ],
      },
    });
    github.rest.actions.downloadArtifact.mockResolvedValue({
      data: zipJson(TYPESPEC_SUPPRESSIONS_REPORT_FILE_NAME, newReport),
    });

    // Triggering event is Swagger LintDiff (e.g. TypeSpec Suppressions run was superseded by concurrency).
    const context = Object.assign(createMockContext(), {
      eventName: "workflow_run",
      payload: {
        action: "completed",
        workflow_run: {
          path: ".github/workflows/lintdiff-code.yaml",
          conclusion: CheckConclusion.SUCCESS,
        },
      },
    });

    const result = await reconcilePrFeedback({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      headSha: fullGitSha,
      pr: {
        state: "open",
        head: { sha: fullGitSha },
        labels: [
          { name: TYPESPEC_SUPPRESSIONS_APPROVED_LABEL },
          { name: TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL },
        ],
      },
      workflowRuns: [
        makeRun({
          id: 301,
          name: "TypeSpec Suppressions - Analyze Code",
          path: TYPESPEC_SUPPRESSIONS_WORKFLOW_PATH,
          conclusion: CheckConclusion.FAILURE,
        }),
      ],
      commentsCache: createIssueCommentsCache(github, "Azure", "specs", 42),
      artifactsCache: createWorkflowRunArtifactsCache(github, "Azure", "specs"),
      context,
    });

    expect(result.labelsRemoved).toEqual([TYPESPEC_SUPPRESSIONS_APPROVED_LABEL]);
    expect(result.updatedLabels).toEqual([TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL]);
    expect(result.unverifiedOverrideContexts.size).toBe(0);
    expect(github.rest.issues.updateComment).toHaveBeenCalledTimes(1);
    const updatedBody = (github.rest.issues.updateComment.mock.calls[0][0] as { body: string })
      .body;
    expect(updatedBody).toContain("❌ Approval required");
    expect(updatedBody).toContain(
      `run=301;digest=${getSuppressionApprovalDigest(newReport)};approved=false;resolved=false`,
    );
  });

  it("skips artifact download on steady-state TypeSpec suppression runs and preserves unchanged approval digests", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    const report = makeSuppressionReport("same justification");
    const digest = getSuppressionApprovalDigest(report);

    github.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 50,
          user: { login: GITHUB_ACTIONS_BOT_LOGIN, type: "Bot" },
          body: [
            "Approved comment",
            formatSuppressionsStateMetadata({
              runId: 301,
              digest,
              approved: true,
              resolved: false,
            }),
            `<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
          ].join("\n"),
        },
      ],
    });

    const result = await reconcilePrFeedback({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      headSha: fullGitSha,
      pr: {
        state: "open",
        head: { sha: fullGitSha },
        labels: [
          { name: TYPESPEC_SUPPRESSIONS_APPROVED_LABEL },
          { name: TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL },
        ],
      },
      workflowRuns: [
        makeRun({
          id: 301,
          name: "TypeSpec Suppressions - Analyze Code",
          path: TYPESPEC_SUPPRESSIONS_WORKFLOW_PATH,
          conclusion: CheckConclusion.FAILURE,
        }),
      ],
      commentsCache: createIssueCommentsCache(github, "Azure", "specs", 42),
      artifactsCache: createWorkflowRunArtifactsCache(github, "Azure", "specs"),
    });

    expect(result.labelsAdded).toEqual([]);
    expect(result.labelsRemoved).toEqual([]);
    expect(result.unverifiedOverrideContexts.size).toBe(0);
    expect(github.rest.actions.listWorkflowRunArtifacts).not.toHaveBeenCalled();
    expect(github.rest.actions.downloadArtifact).not.toHaveBeenCalled();
    expect(github.rest.issues.updateComment).not.toHaveBeenCalled();
  });

  it("fails closed on TypeSpec suppression override when report artifact is missing or analyzer has not completed", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    github.rest.issues.listComments.mockResolvedValue({ data: [] });
    github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({ data: { artifacts: [] } });

    // Case 1: Completed run missing report artifact.
    const missingArtifactResult = await reconcilePrFeedback({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      headSha: fullGitSha,
      pr: {
        state: "open",
        head: { sha: fullGitSha },
        labels: [{ name: TYPESPEC_SUPPRESSIONS_APPROVED_LABEL }],
      },
      workflowRuns: [
        makeRun({
          id: 305,
          name: "TypeSpec Suppressions - Analyze Code",
          path: TYPESPEC_SUPPRESSIONS_WORKFLOW_PATH,
          conclusion: CheckConclusion.FAILURE,
        }),
      ],
      commentsCache: createIssueCommentsCache(github, "Azure", "specs", 42),
      artifactsCache: createWorkflowRunArtifactsCache(github, "Azure", "specs"),
    });

    expect([...missingArtifactResult.unverifiedOverrideContexts]).toEqual([
      "TypeSpec Suppressions",
    ]);
    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();

    // Case 2: Analyzer still in progress while old approval label is present on PR.
    const pendingRunResult = await reconcilePrFeedback({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      headSha: fullGitSha,
      pr: {
        state: "open",
        head: { sha: fullGitSha },
        labels: [{ name: TYPESPEC_SUPPRESSIONS_APPROVED_LABEL }],
      },
      workflowRuns: [
        makeRun({
          id: 306,
          name: "TypeSpec Suppressions - Analyze Code",
          path: TYPESPEC_SUPPRESSIONS_WORKFLOW_PATH,
          status: CheckStatus.IN_PROGRESS,
          conclusion: null,
        }),
      ],
      commentsCache: createIssueCommentsCache(github, "Azure", "specs", 42),
      artifactsCache: createWorkflowRunArtifactsCache(github, "Azure", "specs"),
    });

    expect([...pendingRunResult.unverifiedOverrideContexts]).toEqual(["TypeSpec Suppressions"]);
  });

  it("no-ops PR-scoped writes when PR head SHA has moved or PR is closed", async () => {
    const github = createMockGithub();
    const core = createMockCore();

    const stale = await reconcilePrFeedback({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      headSha: fullGitSha,
      pr: {
        state: "open",
        head: { sha: "0".repeat(40) },
        labels: [{ name: TYPESPEC_SUPPRESSIONS_APPROVED_LABEL }],
      },
      workflowRuns: [makeRun({ id: 301, path: TYPESPEC_SUPPRESSIONS_WORKFLOW_PATH })],
      commentsCache: createIssueCommentsCache(github, "Azure", "specs", 42),
      artifactsCache: createWorkflowRunArtifactsCache(github, "Azure", "specs"),
      context: Object.assign(createMockContext(), {
        eventName: "workflow_run",
        payload: {
          action: "completed",
          workflow_run: { path: TYPESPEC_SUPPRESSIONS_WORKFLOW_PATH },
        },
      }),
    });

    expect(stale.skippedReason).toBe("stale-head");
    expect([...stale.unverifiedOverrideContexts]).toEqual(["TypeSpec Suppressions"]);
    expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(github.rest.issues.createComment).not.toHaveBeenCalled();
    expect(github.rest.issues.listComments).not.toHaveBeenCalled();

    const closed = await reconcilePrFeedback({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      headSha: fullGitSha,
      pr: { state: "closed", head: { sha: fullGitSha }, labels: [] },
      workflowRuns: [makeRun({ id: 301, path: TYPESPEC_SUPPRESSIONS_WORKFLOW_PATH })],
      commentsCache: createIssueCommentsCache(github, "Azure", "specs", 42),
      artifactsCache: createWorkflowRunArtifactsCache(github, "Azure", "specs"),
    });
    expect(closed.skippedReason).toBe("pr-closed");
  });

  it("enables reconciliation on workflow_dispatch backfill, open PR, and non-skipped workflow_run", () => {
    expect(
      shouldReconcilePrFeedbackForEvent(
        Object.assign(createMockContext(), { eventName: "workflow_dispatch", payload: {} }),
      ),
    ).toBe(true);
    expect(
      shouldReconcilePrFeedbackForEvent(
        Object.assign(createMockContext(), {
          eventName: "workflow_run",
          payload: { workflow_run: { conclusion: CheckConclusion.SKIPPED } },
        }),
      ),
    ).toBe(false);
    expect(
      shouldReconcilePrFeedbackForEvent(
        Object.assign(createMockContext(), {
          eventName: "pull_request_target",
          payload: { pull_request: { state: "open" } },
        }),
      ),
    ).toBe(true);
  });
});
