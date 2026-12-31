import { describe, expect, it } from "vitest";
import { createIssueCommentsCache } from "@azure-tools/github-core/comment";
import type { WorkflowRuns } from "@azure-tools/github-core/github";
import { createMockCore, createMockGithub } from "@azure-tools/github-core/test/mocks";
import { CheckConclusion, CheckStatus } from "../../../shared/src/github.ts";
import {
  TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
  TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
} from "../../src/label.ts";
import {
  downloadSuppressionsReport,
  formatSuppressionsStateMetadata,
  getSuppressionApprovalDigest,
  getSuppressionApprovalFingerprint,
  MAX_SUPPRESSIONS_REPORT_JSON_BYTES,
  reconcileTypeSpecSuppressions,
  renderSuppressionsCommentBody,
  TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER,
  TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME,
  TYPESPEC_SUPPRESSIONS_WORKFLOW_NAME,
  type TypeSpecSuppressionsReport,
} from "../../src/typespec-suppressions/suppressions-comment.ts";

const mockCore = createMockCore();
const HEAD_SHA = "1111111111111111111111111111111111111111";

function toByteStream(
  bytes: Uint8Array,
  chunkSize = bytes.byteLength || 1,
): ReadableStream<Uint8Array> {
  return new ReadableStream({
    start(controller) {
      for (let offset = 0; offset < bytes.byteLength; offset += chunkSize) {
        controller.enqueue(bytes.subarray(offset, Math.min(offset + chunkSize, bytes.byteLength)));
      }
      controller.close();
    },
  });
}

function mockArtifactDownload(report: object): { data: Buffer } {
  return {
    data: Buffer.from(JSON.stringify(report)),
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
    run_started_at: string | undefined;
    created_at: string;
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
    run_started_at: "2026-01-01T00:00:00Z",
    created_at: "2026-01-01T00:00:00Z",
    updated_at: "2026-01-01T00:00:00Z",
    html_url: "https://github.com/test-owner/test-repo/actions/runs/300",
    head_branch: "feature",
    ...overrides,
  } as unknown as WorkflowRuns[number];
}

function makeBotComment(body: string, id = 50) {
  return {
    id,
    user: { login: "github-actions[bot]", type: "Bot" },
    body,
  };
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
    expect(body).toContain(
      "For management-plane (ARM) PRs, include these suppressions in the ARM review.",
    );
    expect(body).toContain(
      "For data-plane PRs, ask a data-plane API reviewer (`azure-data-plane-api-reviewers`) to review them.",
    );
    expect(body).toContain(
      "https://github.com/Azure/azure-rest-api-specs/blob/main/.github/protected-labels.yml",
    );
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
    expect(approved).toContain("label has been applied");
    expect(approved).not.toContain("Ask an ARM API reviewer");
  });

  it("validates and HTML-escapes rule documentationUrl values", () => {
    const baseSuppression = {
      specPath: "specification/demo",
      sourceKind: "inline" as const,
      ruleName: "@azure-tools/typespec-azure-core/no-rpc-path-params",
      justification: "approved for demo",
      sourceFile: "specification/demo/main.tsp",
      anchorPath: "namespace:Demo",
      location: { line: 12, column: 3 },
      rawText: "#suppress",
    };

    const body = renderSuppressionsCommentBody(
      {
        requiresApproval: true,
        newSuppressions: [
          {
            ...baseSuppression,
            ruleName: "valid-https",
            ruleMetadata: { documentationUrl: "https://example.com/docs?a=1&b=2" },
          },
          {
            ...baseSuppression,
            ruleName: "javascript-scheme",
            ruleMetadata: { documentationUrl: "javascript:alert(1)" },
          },
          {
            ...baseSuppression,
            ruleName: "raw-html-breakout",
            ruleMetadata: { documentationUrl: '""><!-- injected -->' },
          },
          {
            ...baseSuppression,
            ruleName: "https-with-injection",
            ruleMetadata: {
              documentationUrl: 'https://example.com/docs""><!-- typespec-suppressions-state -->',
            },
          },
        ],
      },
      options,
    );

    expect(body).toContain(
      '<a href="https://example.com/docs?a=1&amp;b=2"><code>valid-https</code></a>',
    );
    expect(body).toContain("<strong><code>javascript-scheme</code></strong>");
    expect(body).not.toContain("javascript:");
    expect(body).toContain("<strong><code>raw-html-breakout</code></strong>");
    expect(body).not.toContain("<!-- injected -->");
    expect(body).not.toContain("<!-- typespec-suppressions-state -->");
    expect(body).not.toContain('"">');
  });
});

describe("downloadSuppressionsReport", () => {
  const sampleReport = {
    requiresApproval: true,
    newSuppressions: [
      {
        specPath: "specification/demo",
        sourceKind: "inline" as const,
        ruleName: "@azure-tools/typespec-azure-core/no-rpc-path-params",
        justification: "needs review",
        sourceFile: "specification/demo/main.tsp",
        anchorPath: "namespace:Demo",
        location: { line: 12, column: 3 },
        rawText: "#suppress",
      },
    ],
  };

  it("downloads and parses the latest non-expired raw JSON report artifact from a response stream", async () => {
    const github = createMockGithub();
    const reportBytes = new TextEncoder().encode(JSON.stringify(sampleReport));
    github.rest.actions.downloadArtifact.mockResolvedValue({ data: toByteStream(reportBytes) });

    const report = await downloadSuppressionsReport(
      github,
      mockCore,
      "test-owner",
      "test-repo",
      300,
      () =>
        Promise.resolve([
          {
            id: 10,
            name: TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME,
            updated_at: "2025-01-01T00:00:00Z",
            size_in_bytes: reportBytes.byteLength,
          },
          {
            id: 11,
            name: TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME,
            updated_at: "2025-01-02T00:00:00Z",
            size_in_bytes: reportBytes.byteLength,
          },
          {
            id: 12,
            name: TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME,
            updated_at: "2025-01-03T00:00:00Z",
            expired: true,
            size_in_bytes: reportBytes.byteLength,
          },
        ]),
    );

    expect(report).toEqual(sampleReport);
    expect(github.rest.actions.downloadArtifact).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({
        artifact_id: 11,
        request: { parseSuccessResponseBody: false },
      }),
    );
  });

  it("rejects invalid report JSON missing a boolean requiresApproval", async () => {
    const github = createMockGithub();
    github.rest.actions.downloadArtifact.mockResolvedValue(mockArtifactDownload({}));

    await expect(
      downloadSuppressionsReport(github, mockCore, "test-owner", "test-repo", 302, () =>
        Promise.resolve([
          { id: 30, name: TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME, size_in_bytes: 2 },
        ]),
      ),
    ).rejects.toThrow(/requiresApproval/);
  });

  it("rejects oversized artifact metadata and oversized download streams", async () => {
    const githubMeta = createMockGithub();
    await expect(
      downloadSuppressionsReport(githubMeta, mockCore, "test-owner", "test-repo", 303, () =>
        Promise.resolve([
          {
            id: 31,
            name: TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME,
            size_in_bytes: MAX_SUPPRESSIONS_REPORT_JSON_BYTES + 1,
          },
        ]),
      ),
    ).rejects.toThrow(/exceeds maximum size/);
    expect(githubMeta.rest.actions.downloadArtifact).not.toHaveBeenCalled();

    const githubStream = createMockGithub();
    const oversizedBytes = new Uint8Array(MAX_SUPPRESSIONS_REPORT_JSON_BYTES + 1);
    githubStream.rest.actions.downloadArtifact.mockResolvedValue({
      data: toByteStream(oversizedBytes, 1024 * 1024),
    });
    await expect(
      downloadSuppressionsReport(githubStream, mockCore, "test-owner", "test-repo", 304, () =>
        Promise.resolve([{ id: 32, name: TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME }]),
      ),
    ).rejects.toThrow(/exceeds \d+ bytes/);
  });
});

describe("reconcileTypeSpecSuppressions", () => {
  function runReconcile(
    github: ReturnType<typeof createMockGithub>,
    overrides: Partial<Parameters<typeof reconcileTypeSpecSuppressions>[0]> = {},
  ) {
    if (!github.rest.pulls.get.getMockImplementation()) {
      github.rest.pulls.get.mockResolvedValue({
        data: { state: "open", head: { sha: HEAD_SHA } },
      });
    }
    return reconcileTypeSpecSuppressions({
      github,
      core: mockCore,
      owner: "test-owner",
      repo: "test-repo",
      issueNumber: 42,
      headSha: HEAD_SHA,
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

  it("migrates legacy marker-less bot comments by preserving approval and stamping the digest", async () => {
    const github = createMockGithub();
    const report = makeSuppressionReport("legacy suppression");
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        makeBotComment(
          `Legacy comment without state metadata\n<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
        ),
      ],
    });
    github.rest.actions.downloadArtifact.mockResolvedValue(mockArtifactDownload(report));

    const result = await runReconcile(github, {
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });

    expect(result).toEqual({
      labels: [TYPESPEC_SUPPRESSIONS_APPROVED_LABEL, TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL],
      unverifiedOverride: false,
      errors: [],
    });
    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    const updatedBody = (github.rest.issues.updateComment.mock.calls[0][0] as { body: string })
      .body;
    expect(updatedBody).toContain("✅ Approved");
    expect(updatedBody).toContain(
      `run=300;attempt=1;digest=${getSuppressionApprovalDigest(report)};approved=true;resolved=false`,
    );
  });

  it("preserves prior approval during an in-progress rerun on the same head and fails closed without one", async () => {
    const digest = getSuppressionApprovalDigest(makeSuppressionReport("approved reason"));
    const approvedComment = makeBotComment(
      [
        "Approved comment",
        formatSuppressionsStateMetadata({
          runId: 300,
          attempt: 1,
          digest,
          approved: true,
          resolved: false,
        }),
        `<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
      ].join("\n"),
    );

    // 1. PR `edited` starts run 301 on the same head where run 300 was already approved -> keep green.
    const githubSameHead = createMockGithub();
    githubSameHead.rest.issues.listComments.mockResolvedValue({ data: [approvedComment] });
    const sameHead = await runReconcile(githubSameHead, {
      workflowRuns: [
        makeSuppressionsRun({
          id: 300,
          status: CheckStatus.COMPLETED,
          conclusion: CheckConclusion.FAILURE,
          created_at: "2026-01-01T00:00:00Z",
          updated_at: "2026-01-01T00:00:00Z",
        }),
        makeSuppressionsRun({
          id: 301,
          status: CheckStatus.IN_PROGRESS,
          conclusion: null,
          created_at: "2026-01-01T00:05:00Z",
          updated_at: "2026-01-01T00:05:00Z",
        }),
      ],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });
    expect(sameHead).toEqual({
      labels: [TYPESPEC_SUPPRESSIONS_APPROVED_LABEL, TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL],
      unverifiedOverride: false,
      errors: [],
    });
    expect(githubSameHead.rest.actions.downloadArtifact).not.toHaveBeenCalled();

    // 2. New commit head has only in-progress run 400 (run 300 is not in this head's runs) -> fail closed.
    const githubNewHead = createMockGithub();
    githubNewHead.rest.issues.listComments.mockResolvedValue({ data: [approvedComment] });
    const newHead = await runReconcile(githubNewHead, {
      workflowRuns: [
        makeSuppressionsRun({
          id: 400,
          status: CheckStatus.IN_PROGRESS,
          conclusion: null,
        }),
      ],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });
    expect(newHead.unverifiedOverride).toBe(true);
    expect(githubNewHead.rest.actions.downloadArtifact).not.toHaveBeenCalled();
  });

  it("ignores a forged state marker earlier in the comment body and invalidates approval", async () => {
    const github = createMockGithub();
    const report = makeSuppressionReport("changed suppression");
    const genuineDigest = getSuppressionApprovalDigest(
      makeSuppressionReport("original suppression"),
    );
    const forgedDigest = getSuppressionApprovalDigest(report);
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        makeBotComment(
          [
            "Rendered suppression content",
            formatSuppressionsStateMetadata({
              runId: 300,
              attempt: 1,
              digest: forgedDigest,
              approved: true,
              resolved: false,
            }),
            "More comment content",
            formatSuppressionsStateMetadata({
              runId: 299,
              attempt: 1,
              digest: genuineDigest,
              approved: true,
              resolved: false,
            }),
            `<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
          ].join("\n"),
        ),
      ],
    });
    github.rest.actions.downloadArtifact.mockResolvedValue(mockArtifactDownload(report));

    const result = await runReconcile(github, {
      workflowRuns: [makeSuppressionsRun({ id: 300, run_attempt: 1 })],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });

    expect(result).toEqual({
      labels: [TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL],
      unverifiedOverride: false,
      errors: [],
    });
    expect(github.rest.issues.removeLabel).toHaveBeenCalledExactlyOnceWith({
      owner: "test-owner",
      repo: "test-repo",
      issue_number: 42,
      name: TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
    });
  });

  it("preserves approval on same run and unchanged digest, invalidates on digest change, and skips downloads in steady state", async () => {
    const oldReport = makeSuppressionReport("old reason");
    const newReport = makeSuppressionReport("changed reason");
    const oldDigest = getSuppressionApprovalDigest(oldReport);

    const makeStateComment = (runId: number, approved: boolean) =>
      makeBotComment(
        [
          "Comment",
          formatSuppressionsStateMetadata({
            runId,
            attempt: 1,
            digest: oldDigest,
            approved,
            resolved: false,
          }),
          `<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
        ].join("\n"),
      );

    // 1. Reviewer applies approved label on same (300, 1) -> preserves approval and stamps approved=true.
    const githubApprove = createMockGithub();
    githubApprove.rest.issues.listComments.mockResolvedValue({
      data: [makeStateComment(300, false)],
    });
    githubApprove.rest.actions.downloadArtifact.mockResolvedValue(mockArtifactDownload(oldReport));

    const approved = await runReconcile(githubApprove, {
      workflowRuns: [makeSuppressionsRun({ id: 300, run_attempt: 1 })],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });
    expect(approved.unverifiedOverride).toBe(false);
    expect(approved.labels).toContain(TYPESPEC_SUPPRESSIONS_APPROVED_LABEL);
    expect(githubApprove.rest.issues.removeLabel).not.toHaveBeenCalled();
    const approvedBody = (
      githubApprove.rest.issues.updateComment.mock.calls[0][0] as { body: string }
    ).body;
    expect(approvedBody).toContain("✅ Approved");
    expect(approvedBody).toContain(
      `run=300;attempt=1;digest=${oldDigest};approved=true;resolved=false`,
    );

    // 2. Newer run 302 with unchanged digest -> preserves approval.
    const githubUnchanged = createMockGithub();
    githubUnchanged.rest.issues.listComments.mockResolvedValue({
      data: [makeStateComment(300, true)],
    });
    githubUnchanged.rest.actions.downloadArtifact.mockResolvedValue(
      mockArtifactDownload(oldReport),
    );
    const unchanged = await runReconcile(githubUnchanged, {
      workflowRuns: [makeSuppressionsRun({ id: 302 })],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });
    expect(unchanged.unverifiedOverride).toBe(false);
    expect(unchanged.labels).toContain(TYPESPEC_SUPPRESSIONS_APPROVED_LABEL);
    expect(githubUnchanged.rest.issues.removeLabel).not.toHaveBeenCalled();

    // 3. Digest changed on newer run 303 -> invalidates approval.
    const githubChanged = createMockGithub();
    githubChanged.rest.issues.listComments.mockResolvedValue({
      data: [makeStateComment(302, true)],
    });
    githubChanged.rest.actions.downloadArtifact.mockResolvedValue(mockArtifactDownload(newReport));
    const changed = await runReconcile(githubChanged, {
      workflowRuns: [makeSuppressionsRun({ id: 303 })],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });
    expect(changed.unverifiedOverride).toBe(false);
    expect(changed.labels).toEqual([TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL]);
    expect(githubChanged.rest.issues.removeLabel).toHaveBeenCalledExactlyOnceWith({
      owner: "test-owner",
      repo: "test-repo",
      issue_number: 42,
      name: TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
    });

    // 4. Steady-state same run 300 attempt 1 -> skips artifact download completely.
    const githubSteady = createMockGithub();
    githubSteady.rest.issues.listComments.mockResolvedValue({
      data: [makeStateComment(300, true)],
    });
    const steady = await runReconcile(githubSteady, {
      workflowRuns: [makeSuppressionsRun({ id: 300, run_attempt: 1 })],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });
    expect(steady.unverifiedOverride).toBe(false);
    expect(githubSteady.rest.actions.downloadArtifact).not.toHaveBeenCalled();
  });

  it("binds rerun attempt 2 to current-attempt artifacts and fails closed when only attempt 1's report or no run_started_at exists", async () => {
    const attempt1Report = makeSuppressionReport("attempt 1 reason");
    const attempt2Report = makeSuppressionReport("attempt 2 changed reason");
    const priorComment = makeBotComment(
      [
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
    );
    const attempt1Artifact = {
      id: 1,
      name: TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME,
      size_in_bytes: 512,
      created_at: "2026-01-01T00:02:00Z",
      updated_at: "2026-01-01T00:02:00Z",
    };

    // 1. Both attempt 1 and attempt 2 artifacts exist -> downloads attempt 2 and invalidates changed digest.
    const githubValid = createMockGithub();
    githubValid.rest.issues.listComments.mockResolvedValue({ data: [priorComment] });
    githubValid.rest.actions.downloadArtifact.mockResolvedValue(
      mockArtifactDownload(attempt2Report),
    );
    const valid = await runReconcile(githubValid, {
      workflowRuns: [
        makeSuppressionsRun({ id: 300, run_attempt: 2, run_started_at: "2026-01-01T01:00:00Z" }),
      ],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
      listRunArtifacts: () =>
        Promise.resolve([
          attempt1Artifact,
          {
            id: 2,
            name: TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME,
            size_in_bytes: 512,
            created_at: "2026-01-01T01:02:00Z",
            updated_at: "2026-01-01T01:02:00Z",
          },
        ]),
    });
    expect(githubValid.rest.actions.downloadArtifact).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({ artifact_id: 2 }),
    );
    expect(valid.labels).toEqual([TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL]);

    // 2. Only attempt 1's artifact exists -> fails closed without downloading or advancing state.
    const githubStale = createMockGithub();
    githubStale.rest.issues.listComments.mockResolvedValue({ data: [priorComment] });
    const stale = await runReconcile(githubStale, {
      workflowRuns: [
        makeSuppressionsRun({ id: 300, run_attempt: 2, run_started_at: "2026-01-01T01:00:00Z" }),
      ],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
      listRunArtifacts: () => Promise.resolve([attempt1Artifact]),
    });
    expect(stale.unverifiedOverride).toBe(true);
    expect(githubStale.rest.actions.downloadArtifact).not.toHaveBeenCalled();
    expect(githubStale.rest.issues.updateComment).not.toHaveBeenCalled();

    // 3. Missing run_started_at on attempt 2 -> fails closed.
    const githubMissingStart = createMockGithub();
    githubMissingStart.rest.issues.listComments.mockResolvedValue({ data: [priorComment] });
    const missingStart = await runReconcile(githubMissingStart, {
      workflowRuns: [makeSuppressionsRun({ id: 300, run_attempt: 2, run_started_at: undefined })],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });
    expect(missingStart.unverifiedOverride).toBe(true);
    expect(githubMissingStart.rest.actions.downloadArtifact).not.toHaveBeenCalled();
  });

  it("skips deleting approval if PR head moved before stale-approval removal", async () => {
    const github = createMockGithub();
    const oldDigest = getSuppressionApprovalDigest(makeSuppressionReport("old"));
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        makeBotComment(
          [
            "Approved comment",
            formatSuppressionsStateMetadata({
              runId: 299,
              attempt: 1,
              digest: oldDigest,
              approved: true,
              resolved: false,
            }),
            `<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
          ].join("\n"),
        ),
      ],
    });
    github.rest.actions.downloadArtifact.mockResolvedValue(
      mockArtifactDownload(makeSuppressionReport("changed")),
    );
    github.rest.pulls.get.mockResolvedValue({
      data: { state: "open", head: { sha: "2222222222222222222222222222222222222222" } },
    });

    const result = await runReconcile(github, {
      workflowRuns: [makeSuppressionsRun({ id: 300 })],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });

    expect(result).toEqual({
      labels: [TYPESPEC_SUPPRESSIONS_APPROVED_LABEL, TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL],
      unverifiedOverride: true,
      errors: [],
    });
    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(github.rest.issues.updateComment).not.toHaveBeenCalled();
  });

  it("resolves an existing comment and removes review-required when suppressions are cleared", async () => {
    const github = createMockGithub();
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        makeBotComment(
          `Previous review comment\n<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
        ),
      ],
    });
    github.rest.actions.downloadArtifact.mockResolvedValue(
      mockArtifactDownload(makeSuppressionReport("", false)),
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
    expect((github.rest.issues.updateComment.mock.calls[0][0] as { body: string }).body).toContain(
      "No TypeSpec suppressions require review",
    );
    expect(github.rest.issues.createComment).not.toHaveBeenCalled();
  });

  it("does not advance comment state when stale-approval removal fails and retries removal on the next reconciliation", async () => {
    const oldDigest = getSuppressionApprovalDigest(makeSuppressionReport("old"));
    const changedReport = makeSuppressionReport("changed");
    const changedDigest = getSuppressionApprovalDigest(changedReport);

    let storedCommentBody = [
      "Old comment",
      formatSuppressionsStateMetadata({
        runId: 299,
        attempt: 1,
        digest: oldDigest,
        approved: true,
        resolved: false,
      }),
      `<!-- ${TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER} -->`,
    ].join("\n");

    const github = createMockGithub();
    github.rest.issues.listComments.mockImplementation(() =>
      Promise.resolve({ data: [makeBotComment(storedCommentBody)] }),
    );
    github.rest.issues.updateComment.mockImplementation(({ body }: { body: string }) => {
      storedCommentBody = body;
      return Promise.resolve({ data: { id: 50, body } });
    });
    github.rest.actions.downloadArtifact.mockImplementation(() =>
      Promise.resolve(mockArtifactDownload(changedReport)),
    );

    // First reconciliation: removeLabel fails -> fails closed and leaves prior comment untouched.
    github.rest.issues.removeLabel.mockRejectedValueOnce(new Error("GitHub 500"));
    const first = await runReconcile(github, {
      workflowRuns: [makeSuppressionsRun({ id: 300 })],
      currentLabels: [
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      ],
    });

    expect(first.unverifiedOverride).toBe(true);
    expect(first.labels).toEqual([
      TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
      TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
    ]);
    expect(first.errors.map((e) => e.message)).toEqual(["GitHub 500"]);
    expect(github.rest.issues.updateComment).not.toHaveBeenCalled();
    expect(storedCommentBody).toContain(`run=299;attempt=1;digest=${oldDigest};approved=true`);

    // Second reconciliation: retries removeLabel, succeeds, updates comment to pending, clears unverifiedOverride.
    github.rest.issues.removeLabel.mockResolvedValueOnce({ data: [] });
    const second = await runReconcile(github, {
      workflowRuns: [makeSuppressionsRun({ id: 300 })],
      currentLabels: first.labels,
    });

    expect(second).toEqual({
      labels: [TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL],
      unverifiedOverride: false,
      errors: [],
    });
    expect(github.rest.issues.removeLabel).toHaveBeenCalledTimes(2);
    expect(github.rest.issues.updateComment).toHaveBeenCalledTimes(1);
    expect(storedCommentBody).toContain("❌ Approval required");
    expect(storedCommentBody).toContain(
      `run=300;attempt=1;digest=${changedDigest};approved=false;resolved=false`,
    );
  });
});
