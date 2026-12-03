import { strToU8, zipSync } from "fflate";
import { describe, expect, it } from "vitest";
import { createIssueCommentsCache } from "@azure-tools/github-core/comment";
import type { WorkflowRuns } from "@azure-tools/github-core/github";
import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";
import { CheckConclusion, CheckStatus } from "../../../shared/src/github.ts";
import {
  TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
  TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
} from "../../src/label.ts";
import {
  formatSuppressionsStateMetadata,
  getSuppressionApprovalDigest,
  getSuppressionApprovalFingerprint,
  reconcileTypeSpecSuppressions,
  renderSuppressionsCommentBody,
  TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER,
  TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME,
  TYPESPEC_SUPPRESSIONS_REPORT_FILE_NAME,
  TYPESPEC_SUPPRESSIONS_WORKFLOW_NAME,
  type TypeSpecSuppressionsReport,
} from "../../src/typespec-suppressions/suppressions-comment.ts";

const mockCore = createMockCore();

function mockReportDownload(report: unknown): { data: Buffer } {
  return {
    data: Buffer.from(
      zipSync({
        [TYPESPEC_SUPPRESSIONS_REPORT_FILE_NAME]: strToU8(JSON.stringify(report)),
      }),
    ),
  };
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

function makeSuppressionsRun(
  overrides: Partial<{
    id: number;
    run_attempt: number;
    status: string;
    conclusion: string | null;
    updated_at: string;
    html_url: string;
    head_branch: string;
  }> = {},
): WorkflowRuns[number] {
  return {
    id: 300,
    run_attempt: 1,
    name: TYPESPEC_SUPPRESSIONS_WORKFLOW_NAME,
    status: CheckStatus.COMPLETED,
    conclusion: CheckConclusion.FAILURE,
    updated_at: "2026-01-01T00:00:00Z",
    html_url: "https://github.com/test-owner/test-repo/actions/runs/300",
    head_branch: "feature",
    ...overrides,
  } as unknown as WorkflowRuns[number];
}

describe("getSuppressionApprovalFingerprint", () => {
  const suppression = {
    specPath: "specification/demo",
    sourceKind: "inline" as const,
    ruleName: "@azure-tools/typespec-azure-core/no-rpc-path-params",
    justification: "approved for demo",
    sourceFile: "specification/demo/main.tsp",
    anchorPath: "namespace:Demo",
    location: { line: 12, column: 3 },
    rawText: '#suppress "@azure-tools/typespec-azure-core/no-rpc-path-params"',
  };

  it("ignores analysis revisions, locations, metadata, and report ordering", () => {
    const first = {
      baseRevision: "base-one",
      headRevision: "head-one",
      checkedSuppressions: {
        checkRules: ["rule-b", "rule-a"],
        requiresApproval: true,
        newSuppressions: [
          suppression,
          {
            ...suppression,
            ruleName: "rule-two",
            anchorPath: "namespace:Demo/model:Two",
          },
        ],
      },
    };
    const second = {
      baseRevision: "base-two",
      headRevision: "head-two",
      checkedSuppressions: {
        checkRules: ["rule-c"],
        requiresApproval: true,
        newSuppressions: [
          {
            ...suppression,
            ruleName: "rule-two",
            anchorPath: "namespace:Demo/model:Two",
            location: { line: 99, column: 1 },
            rawText: "  #suppress changed formatting",
            ruleMetadata: { description: "updated documentation" },
          },
          {
            ...suppression,
            location: { line: 42, column: 7 },
          },
        ],
      },
    };

    expect(getSuppressionApprovalFingerprint(first)).toBe(
      getSuppressionApprovalFingerprint(second),
    );
  });

  it("changes when approval-relevant suppression content changes", () => {
    const approved = {
      checkedSuppressions: {
        checkRules: [],
        requiresApproval: true,
        newSuppressions: [suppression],
      },
    };
    const changed = {
      checkedSuppressions: {
        checkRules: [],
        requiresApproval: true,
        newSuppressions: [{ ...suppression, justification: "a different reason" }],
      },
    };

    expect(getSuppressionApprovalFingerprint(approved)).not.toBe(
      getSuppressionApprovalFingerprint(changed),
    );
  });
});

describe("renderSuppressionsCommentBody", () => {
  const options = {
    owner: "test-owner",
    repo: "test-repo",
    pullNumber: 42,
    isApproved: false,
    runUrl: "https://github.com/test-owner/test-repo/actions/runs/123",
  };

  it("returns undefined when nothing requires approval", () => {
    expect(renderSuppressionsCommentBody({ requiresApproval: false }, options)).toBeUndefined();
  });

  it("renders a heading and the discouraged-suppressions warning", () => {
    const body = renderSuppressionsCommentBody(
      {
        requiresApproval: true,
        newSuppressions: [
          {
            specPath: "specification/demo",
            sourceKind: "inline",
            ruleName: "@azure-tools/typespec-azure-core/no-rpc-path-params",
            justification: "approved for demo",
            sourceFile: "specification/demo/main.tsp",
            anchorPath: "namespace:Demo",
            location: { line: 12, column: 3 },
            rawText: "#suppress",
          },
        ],
      },
      options,
    );

    expect(body).toContain("## TypeSpec suppressions requiring review");
    expect(body).toContain("Suppressions are strongly discouraged");
    expect(body).toContain("❌ Approval required — 1 suppression");
    // Source link text is the file name + line only (full path stays in the href).
    expect(body).toContain(
      '<a href="https://github.com/test-owner/test-repo/pull/42/files#diff-efaa719245fb34e480918c08f8fe8f5b6f620477e1053f1d6f0e2a0ca5f05e69R12">main.tsp#L12</a>',
    );
  });

  it("reflects approval status in the heading and status cells", () => {
    const report: import("../../src/typespec-suppressions/suppressions-comment.ts").TypeSpecSuppressionsReport =
      {
        requiresApproval: true,
        newSuppressions: [
          {
            specPath: "specification/demo",
            sourceKind: "inline",
            ruleName: "@azure-tools/typespec-azure-core/no-rpc-path-params",
            justification: "approved for demo",
            sourceFile: "specification/demo/main.tsp",
            anchorPath: "namespace:Demo",
            location: { line: 12, column: 3 },
            rawText: "#suppress",
          },
        ],
      };

    const pending = renderSuppressionsCommentBody(report, {
      ...options,
      isApproved: false,
    });
    expect(pending).toContain("❌ Approval required");
    expect(pending).toContain('<td align="center">❌</td>');

    const approved = renderSuppressionsCommentBody(report, {
      ...options,
      isApproved: true,
    });
    expect(approved).toContain("✅ Approved");
    expect(approved).toContain('<td align="center">✅</td>');
  });
});

describe("reconcileTypeSpecSuppressions", () => {
  function runReconcile(
    github: ReturnType<typeof createMockGithub>,
    overrides: Partial<Parameters<typeof reconcileTypeSpecSuppressions>[0]> = {},
  ) {
    return reconcileTypeSpecSuppressions({
      github,
      core: mockCore,
      owner: "test-owner",
      repo: "test-repo",
      issueNumber: 42,
      workflowRuns: [makeSuppressionsRun()],
      currentLabels: [],
      commentsCache: createIssueCommentsCache(github, "test-owner", "test-repo", 42),
      listRunArtifacts: () =>
        Promise.resolve([
          { id: 1, name: TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME, size_in_bytes: 512 },
        ]),
      ...overrides,
    });
  }

  it("skips artifact listing and download on clean PRs with no prior comment or labels", async () => {
    const github = createMockGithub();
    github.rest.issues.listComments.mockResolvedValue({ data: [] });
    let artifactListings = 0;

    const result = await runReconcile(github, {
      workflowRuns: [makeSuppressionsRun({ conclusion: CheckConclusion.SUCCESS })],
      listRunArtifacts: () => {
        artifactListings += 1;
        return Promise.resolve([]);
      },
    });

    expect(result).toEqual({ labels: [], unverifiedOverride: false, errors: [] });
    expect(artifactListings).toBe(0);
    expect(github.rest.actions.downloadArtifact).not.toHaveBeenCalled();
    expect(github.rest.issues.createComment).not.toHaveBeenCalled();
  });

  it("preserves existing pre-migration approval on unrelated events and backfills state metadata", async () => {
    const github = createMockGithub();
    const report = makeSuppressionReport("approved before migration");
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 50,
          user: { login: "github-actions[bot]", type: "Bot" },
          body: `Legacy comment without state metadata\n<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
        },
      ],
    });
    github.rest.actions.downloadArtifact.mockResolvedValue(mockReportDownload(report));

    const lintDiffContext = Object.assign(createMockContext(), {
      eventName: "workflow_run",
      payload: {
        action: "completed",
        workflow_run: { name: "Swagger LintDiff - Analyze Code", conclusion: "success" },
      },
    });

    const result = await runReconcile(github, {
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
      context: lintDiffContext,
    });

    expect(result.unverifiedOverride).toBe(false);
    expect(result.labels).toContain(TYPESPEC_SUPPRESSIONS_APPROVED_LABEL);
    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(github.rest.actions.listWorkflowRunsForRepo).not.toHaveBeenCalled();
    const updatedBody = (github.rest.issues.updateComment.mock.calls[0][0] as { body: string })
      .body;
    expect(updatedBody).toContain("✅ Approved");
    expect(updatedBody).toContain(
      `run=300;attempt=1;digest=${getSuppressionApprovalDigest(report)};approved=true;resolved=false`,
    );
  });

  it("invalidates approval on digest change, preserves unchanged digest on a new run, and skips downloads in steady state", async () => {
    const oldReport = makeSuppressionReport("old reason");
    const newReport = makeSuppressionReport("changed reason");
    const oldDigest = getSuppressionApprovalDigest(oldReport);

    // 1. Digest changed on newer run 301 (triggered by unrelated workflow) -> invalidates approval.
    const github1 = createMockGithub();
    github1.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 50,
          user: { login: "github-actions[bot]", type: "Bot" },
          body: [
            "Old comment",
            formatSuppressionsStateMetadata({
              runId: 300,
              attempt: 1,
              digest: oldDigest,
              approved: true,
              resolved: false,
            }),
            `<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
          ].join("\n"),
        },
      ],
    });
    github1.rest.actions.downloadArtifact.mockResolvedValue(mockReportDownload(newReport));

    const changed = await runReconcile(github1, {
      workflowRuns: [makeSuppressionsRun({ id: 301 })],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });

    expect(changed.unverifiedOverride).toBe(false);
    expect(changed.labels).toEqual([TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL]);
    expect(github1.rest.issues.removeLabel).toHaveBeenCalledExactlyOnceWith({
      owner: "test-owner",
      repo: "test-repo",
      issue_number: 42,
      name: TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
    });

    // 2. Newer run 302 with UNCHANGED digest -> preserves approval.
    const github2 = createMockGithub();
    github2.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 50,
          user: { login: "github-actions[bot]", type: "Bot" },
          body: [
            "Approved comment",
            formatSuppressionsStateMetadata({
              runId: 300,
              attempt: 1,
              digest: oldDigest,
              approved: true,
              resolved: false,
            }),
            `<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
          ].join("\n"),
        },
      ],
    });
    github2.rest.actions.downloadArtifact.mockResolvedValue(mockReportDownload(oldReport));

    const unchanged = await runReconcile(github2, {
      workflowRuns: [makeSuppressionsRun({ id: 302 })],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });

    expect(unchanged.unverifiedOverride).toBe(false);
    expect(unchanged.labels).toContain(TYPESPEC_SUPPRESSIONS_APPROVED_LABEL);
    expect(github2.rest.issues.removeLabel).not.toHaveBeenCalled();

    // 3. Steady-state same run 300 attempt 1 -> skips artifact download completely.
    const github3 = createMockGithub();
    github3.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 50,
          user: { login: "github-actions[bot]", type: "Bot" },
          body: [
            "Approved comment",
            formatSuppressionsStateMetadata({
              runId: 300,
              attempt: 1,
              digest: oldDigest,
              approved: true,
              resolved: false,
            }),
            `<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
          ].join("\n"),
        },
      ],
    });
    const steady = await runReconcile(github3, {
      workflowRuns: [makeSuppressionsRun({ id: 300, run_attempt: 1 })],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });
    expect(steady.unverifiedOverride).toBe(false);
    expect(github3.rest.actions.downloadArtifact).not.toHaveBeenCalled();
  });

  it("re-verifies rerun attempt 2 even when run ID matches attempt 1", async () => {
    const github = createMockGithub();
    const attempt1Report = makeSuppressionReport("attempt 1 reason");
    const attempt2Report = makeSuppressionReport("attempt 2 changed reason");
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 50,
          user: { login: "github-actions[bot]", type: "Bot" },
          body: [
            "Attempt 1 approved",
            formatSuppressionsStateMetadata({
              runId: 300,
              attempt: 1,
              digest: getSuppressionApprovalDigest(attempt1Report),
              approved: true,
              resolved: false,
            }),
            `<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
          ].join("\n"),
        },
      ],
    });
    github.rest.actions.downloadArtifact.mockResolvedValue(mockReportDownload(attempt2Report));

    const result = await runReconcile(github, {
      workflowRuns: [makeSuppressionsRun({ id: 300, run_attempt: 2 })],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });

    expect(github.rest.actions.downloadArtifact).toHaveBeenCalledTimes(1);
    expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
      expect.objectContaining({ name: TYPESPEC_SUPPRESSIONS_APPROVED_LABEL }),
    );
    expect(result.labels).toEqual([TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL]);
  });

  it("resolves an existing comment and removes review-required when suppressions are cleared", async () => {
    const github = createMockGithub();
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 50,
          user: { login: "github-actions[bot]", type: "Bot" },
          body: `Previous review comment\n<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
        },
      ],
    });
    github.rest.actions.downloadArtifact.mockResolvedValue(
      mockReportDownload(makeSuppressionReport("", false)),
    );

    const result = await runReconcile(github, {
      workflowRuns: [makeSuppressionsRun({ conclusion: CheckConclusion.SUCCESS })],
      currentLabels: [TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL],
    });

    expect(result).toEqual({ labels: [], unverifiedOverride: false, errors: [] });
    expect(github.rest.issues.removeLabel).toHaveBeenCalledExactlyOnceWith({
      owner: "test-owner",
      repo: "test-repo",
      issue_number: 42,
      name: TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
    });
    expect(github.rest.issues.updateComment).toHaveBeenCalledTimes(1);
    expect((github.rest.issues.updateComment.mock.calls[0][0] as { body: string }).body).toContain(
      "No TypeSpec suppressions require review",
    );
    expect(github.rest.issues.createComment).not.toHaveBeenCalled();
  });

  it("fails closed on cancelled runs, malformed reports, and failed stale-approval removal", async () => {
    // 1. Cancelled run with approved label -> unverifiedOverride: true.
    const githubCancelled = createMockGithub();
    const cancelled = await runReconcile(githubCancelled, {
      workflowRuns: [makeSuppressionsRun({ conclusion: CheckConclusion.CANCELLED })],
      currentLabels: [TYPESPEC_SUPPRESSIONS_APPROVED_LABEL],
    });
    expect(cancelled.unverifiedOverride).toBe(true);

    // 2. Malformed JSON report missing requiresApproval -> fails closed + reports error.
    const githubMalformed = createMockGithub();
    githubMalformed.rest.issues.listComments.mockResolvedValue({ data: [] });
    githubMalformed.rest.actions.downloadArtifact.mockResolvedValue(mockReportDownload({}));
    const malformed = await runReconcile(githubMalformed, {
      currentLabels: [TYPESPEC_SUPPRESSIONS_APPROVED_LABEL],
    });
    expect(malformed.unverifiedOverride).toBe(true);
    expect(malformed.errors).toHaveLength(1);

    // 3. Stale approval removal fails -> stays fail-closed (unverifiedOverride: true) and reports error.
    const githubRemoveFail = createMockGithub();
    const oldDigest = getSuppressionApprovalDigest(makeSuppressionReport("old"));
    githubRemoveFail.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 50,
          user: { login: "github-actions[bot]", type: "Bot" },
          body: [
            "Old comment",
            formatSuppressionsStateMetadata({
              runId: 299,
              attempt: 1,
              digest: oldDigest,
              approved: true,
              resolved: false,
            }),
            `<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
          ].join("\n"),
        },
      ],
    });
    githubRemoveFail.rest.actions.downloadArtifact.mockResolvedValue(
      mockReportDownload(makeSuppressionReport("changed")),
    );
    githubRemoveFail.rest.issues.removeLabel.mockRejectedValue(new Error("GitHub 500"));

    const removeFail = await runReconcile(githubRemoveFail, {
      workflowRuns: [makeSuppressionsRun({ id: 300 })],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });
    expect(removeFail.unverifiedOverride).toBe(true);
    expect(removeFail.errors.map((e) => e.message)).toEqual(["GitHub 500"]);
  });
});
