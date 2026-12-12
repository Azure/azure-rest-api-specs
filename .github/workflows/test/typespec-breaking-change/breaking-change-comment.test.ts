import { beforeEach, describe, expect, it, vi } from "vitest";
import type { RunArtifactMetadata } from "@azure-tools/github-core/artifacts";
import { createIssueCommentsCache } from "@azure-tools/github-core/comment";
import type { WorkflowRuns } from "@azure-tools/github-core/github";
import {
  createMockCore,
  createMockGithub,
  type MockGithub,
} from "@azure-tools/github-core/test/mocks";
import { CheckConclusion, CheckStatus } from "../../../shared/src/github.ts";
import {
  TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL,
  TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL,
  TYPESPEC_UNVERSIONED_CHANGE_APPROVED_LABEL,
  TYPESPEC_UNVERSIONED_CHANGE_REVIEW_REQUIRED_LABEL,
} from "../../src/label.ts";
import {
  formatBreakingChangeState,
  getSafeRunUrl,
  getTypeSpecBreakingChangeCommentUrl,
  parseBreakingChangeState,
  reconcileTypeSpecBreakingChanges,
  TYPESPEC_BREAKING_CHANGE_COMMENT_IDENTIFIER,
  TYPESPEC_BREAKING_CHANGE_COMMENT_TITLE,
  TYPESPEC_BREAKING_CHANGE_REPORT_ARTIFACT_NAME,
  TYPESPEC_BREAKING_CHANGE_RESOLVED_COMMENT_BODY,
  TYPESPEC_BREAKING_CHANGE_WORKFLOW_NAME,
} from "../../src/typespec-breaking-change/breaking-change-comment.ts";
import {
  evaluateReport,
  getApprovalDigest,
  type BreakingChangeFinding,
  type TypeSpecBreakingChangeReport,
} from "../../src/typespec-breaking-change/report.ts";

const mockCore = createMockCore();
const HEAD_SHA = "1".repeat(40);
const BASE_SHA = "2".repeat(40);

function makeFinding(overrides: Partial<BreakingChangeFinding> = {}): BreakingChangeFinding {
  return {
    specPath: "specification/demo/Demo",
    phase: "cross-version",
    kind: "property-removed",
    rule: "cross-version-property-removed",
    message: "Property 'name' was removed.",
    baseVersion: "2025-01-01",
    headVersion: "2026-01-01",
    justified: false,
    element: "name",
    sourceElementPath: "Demo.Widget.name",
    location: { file: "specification/demo/Demo/main.tsp", line: 12, revision: "head" },
    ...overrides,
  };
}

function makeReport(
  findings: BreakingChangeFinding[],
  projects: TypeSpecBreakingChangeReport["projects"] = [
    { specPath: "specification/demo/Demo", status: "analyzed" },
  ],
): TypeSpecBreakingChangeReport {
  return { schemaVersion: 1, baseRevision: BASE_SHA, headRevision: HEAD_SHA, projects, findings };
}

function makeRun(overrides: Record<string, unknown> = {}): WorkflowRuns[number] {
  return {
    id: 400,
    run_attempt: 1,
    name: TYPESPEC_BREAKING_CHANGE_WORKFLOW_NAME,
    status: CheckStatus.COMPLETED,
    conclusion: CheckConclusion.SUCCESS,
    run_started_at: "2026-01-01T00:00:00Z",
    updated_at: "2026-01-01T00:00:00Z",
    html_url: "https://github.com/o/r/actions/runs/400",
    ...overrides,
  } as unknown as WorkflowRuns[number];
}

function botComment(body: string, id = 70) {
  return { id, user: { login: "github-actions[bot]", type: "Bot" }, body };
}

function stateFor(
  report: TypeSpecBreakingChangeReport,
  overrides: Partial<Parameters<typeof formatBreakingChangeState>[0]> = {},
): string {
  const evaluation = evaluateReport(report);
  return `body\n${formatBreakingChangeState({
    runId: 399,
    attempt: 1,
    versionedDigest: evaluation.versioned.approvalDigest,
    unversionedDigest: evaluation.unversioned.approvalDigest,
    versionedReviewRequired: evaluation.versioned.reviewRequired,
    unversionedReviewRequired: evaluation.unversioned.reviewRequired,
    versionedApproved: false,
    unversionedApproved: false,
    ...overrides,
  })}\n<!-- ${TYPESPEC_BREAKING_CHANGE_COMMENT_IDENTIFIER} -->`;
}

describe("evaluateReport", () => {
  it("separates versioned fixes, justified changes, and unversioned changes", () => {
    const evaluation = evaluateReport(
      makeReport([
        makeFinding(),
        makeFinding({ justified: true, justification: "Service never returned it" }),
        makeFinding({
          phase: "same-version",
          baseVersion: "2025-01-01",
          headVersion: "2025-01-01",
        }),
        makeFinding({ phase: "same-version", justified: true }),
      ]),
    );
    expect(evaluation.versioned.findings).toHaveLength(1);
    expect(evaluation.versioned.justified).toHaveLength(1);
    expect(evaluation.versioned.reviewRequired).toBe(true);
    // Justifications don't apply to existing API versions.
    expect(evaluation.unversioned.findings).toHaveLength(2);
    expect(evaluation.unversioned.reviewRequired).toBe(true);
  });

  it("needs no review when only justified-free, error-free projects were analyzed", () => {
    const evaluation = evaluateReport(makeReport([]));
    expect(evaluation.versioned.reviewRequired).toBe(false);
    expect(evaluation.unversioned.reviewRequired).toBe(false);
  });
});

describe("getApprovalDigest", () => {
  it("ignores line numbers, messages, and ordering but tracks justification text", () => {
    const first = makeFinding({ justified: true, justification: "reason" });
    const second = makeFinding({ justified: true, justification: "reason", element: "kind" });
    const moved = {
      ...first,
      message: "reworded",
      location: { ...first.location!, line: 99 },
    };
    expect(getApprovalDigest([first, second])).toBe(getApprovalDigest([second, moved]));
    expect(getApprovalDigest([first])).not.toBe(
      getApprovalDigest([{ ...first, justification: "different reason" }]),
    );
  });
});

describe("parseBreakingChangeState", () => {
  it("round-trips the bot state marker", () => {
    const state = {
      runId: 12,
      attempt: 2,
      versionedDigest: "a".repeat(64),
      unversionedDigest: "b".repeat(64),
      versionedReviewRequired: true,
      unversionedReviewRequired: false,
      versionedApproved: true,
      unversionedApproved: false,
    };
    const body = `x\n${formatBreakingChangeState(state)}\n<!-- ${TYPESPEC_BREAKING_CHANGE_COMMENT_IDENTIFIER} -->`;
    expect(parseBreakingChangeState(body)).toEqual(state);
    expect(parseBreakingChangeState("no marker")).toBeUndefined();
  });
});

describe("getSafeRunUrl", () => {
  it("accepts GitHub Actions run URLs and falls back for anything else", () => {
    expect(getSafeRunUrl("https://github.com/o/r/actions/runs/400/attempts/2", "o", "r", 400)).toBe(
      "https://github.com/o/r/actions/runs/400/attempts/2",
    );
    for (const url of [
      undefined,
      "javascript:alert(1)",
      "https://evil.example/o/r/actions/runs/400",
      'https://github.com/o/r/actions/runs/400" onclick="x',
    ]) {
      expect(getSafeRunUrl(url, "o", "r", 400)).toBe("https://github.com/o/r/actions/runs/400");
    }
  });
});

describe("getTypeSpecBreakingChangeCommentUrl", () => {
  const comments = (body: string) =>
    [botComment(`${body}\n<!-- ${TYPESPEC_BREAKING_CHANGE_COMMENT_IDENTIFIER} -->`, 71)] as never;

  it("links to a comment with findings but not to a resolved or missing comment", () => {
    expect(getTypeSpecBreakingChangeCommentUrl(comments("findings"), "o", "r", 5)).toBe(
      "https://github.com/o/r/pull/5#issuecomment-71",
    );
    expect(
      getTypeSpecBreakingChangeCommentUrl(
        comments(TYPESPEC_BREAKING_CHANGE_RESOLVED_COMMENT_BODY),
        "o",
        "r",
        5,
      ),
    ).toBeUndefined();
    expect(getTypeSpecBreakingChangeCommentUrl([], "o", "r", 5)).toBeUndefined();
  });
});

describe("reconcileTypeSpecBreakingChanges", () => {
  let github: MockGithub;
  let artifacts: RunArtifactMetadata[];
  const listRunArtifacts = vi.fn(() => Promise.resolve(artifacts));

  beforeEach(() => {
    vi.clearAllMocks();
    github = createMockGithub();
    artifacts = [];
    github.rest.pulls.get.mockResolvedValue({ data: { state: "open", head: { sha: HEAD_SHA } } });
  });

  function useReport(report: TypeSpecBreakingChangeReport) {
    artifacts = [
      {
        id: 9,
        name: TYPESPEC_BREAKING_CHANGE_REPORT_ARTIFACT_NAME,
        expired: false,
        size_in_bytes: 100,
        created_at: "2026-01-01T00:01:00Z",
      },
    ];
    github.rest.actions.downloadArtifact.mockResolvedValue({
      data: Buffer.from(JSON.stringify(report)),
    });
  }

  function reconcile(labels: string[], comments: ReturnType<typeof botComment>[] = []) {
    github.rest.issues.listComments.mockResolvedValue({ data: comments });
    return reconcileTypeSpecBreakingChanges({
      github,
      core: mockCore,
      owner: "o",
      repo: "r",
      issueNumber: 5,
      headSha: HEAD_SHA,
      workflowRuns: [makeRun()],
      currentLabels: labels,
      commentsCache: createIssueCommentsCache(github, "o", "r", 5),
      listRunArtifacts,
    });
  }

  it("makes no writes for a clean PR without a report", async () => {
    const result = await reconcile([]);
    expect(result).toEqual({ labels: [], errors: [] });
    expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
    expect(github.rest.issues.createComment).not.toHaveBeenCalled();
    expect(github.rest.actions.downloadArtifact).not.toHaveBeenCalled();
  });

  it("adds both review-required labels and posts the test-mode comment", async () => {
    useReport(makeReport([makeFinding(), makeFinding({ phase: "same-version" })]));

    const result = await reconcile([]);

    expect(result.labels).toEqual([
      TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL,
      TYPESPEC_UNVERSIONED_CHANGE_REVIEW_REQUIRED_LABEL,
    ]);
    expect(github.rest.issues.addLabels).toHaveBeenCalledTimes(1);
    expect(github.rest.issues.addLabels).toHaveBeenCalledWith(
      expect.objectContaining({
        labels: [
          TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL,
          TYPESPEC_UNVERSIONED_CHANGE_REVIEW_REQUIRED_LABEL,
        ],
      }),
    );
    const body = (github.rest.issues.createComment.mock.calls[0][0] as { body: string }).body;
    expect(body).toContain(`## ${TYPESPEC_BREAKING_CHANGE_COMMENT_TITLE}`);
    expect(body).toContain("don't block merging");
    expect(body).toContain(
      `https://github.com/o/r/blob/${HEAD_SHA}/specification/demo/Demo/main.tsp#L12`,
    );
    expect(parseBreakingChangeState(body)).toMatchObject({
      runId: 400,
      versionedReviewRequired: true,
      unversionedReviewRequired: true,
    });
  });

  it("keeps an approval whose justified changes are unchanged since the last run", async () => {
    const report = makeReport([makeFinding({ justified: true, justification: "reason" })]);
    useReport(report);

    const result = await reconcile(
      [TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL, TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL],
      [botComment(stateFor(report))],
    );

    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(result.labels).toContain(TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL);
    const body = (github.rest.issues.updateComment.mock.calls[0][0] as { body: string }).body;
    expect(body).toContain(
      `Justifications approved with \`${TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL}\``,
    );
  });

  it("removes approvals whose approved content changed", async () => {
    const previous = makeReport([
      makeFinding({ justified: true, justification: "reason" }),
      makeFinding({ phase: "same-version" }),
    ]);
    useReport(
      makeReport([
        makeFinding({ justified: true, justification: "new reason" }),
        makeFinding({ phase: "same-version", element: "other" }),
      ]),
    );

    const result = await reconcile(
      [
        TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL,
        TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL,
        TYPESPEC_UNVERSIONED_CHANGE_REVIEW_REQUIRED_LABEL,
        TYPESPEC_UNVERSIONED_CHANGE_APPROVED_LABEL,
      ],
      [botComment(stateFor(previous))],
    );

    expect(
      github.rest.issues.removeLabel.mock.calls.map((call) => (call[0] as { name: string }).name),
    ).toEqual([
      TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL,
      TYPESPEC_UNVERSIONED_CHANGE_APPROVED_LABEL,
    ]);
    expect(result.labels).toEqual([
      TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL,
      TYPESPEC_UNVERSIONED_CHANGE_REVIEW_REQUIRED_LABEL,
    ]);
  });

  it("doesn't remove approvals once the PR head moved", async () => {
    useReport(makeReport([makeFinding({ justified: true, justification: "new" })]));
    github.rest.pulls.get.mockResolvedValue({
      data: { state: "open", head: { sha: "3".repeat(40) } },
    });

    await reconcile([TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL], [botComment("old comment")]);

    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(github.rest.issues.updateComment).not.toHaveBeenCalled();
  });

  it("resolves the comment and labels when a later run has nothing to report", async () => {
    const previous = makeReport([makeFinding()]);

    const result = await reconcile(
      [TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL],
      [botComment(stateFor(previous, { versionedReviewRequired: true }))],
    );

    expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
      expect.objectContaining({ name: TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL }),
    );
    expect(result.labels).toEqual([]);
    const body = (github.rest.issues.updateComment.mock.calls[0][0] as { body: string }).body;
    expect(body).toContain("No TypeSpec breaking changes were found");
  });

  it("keeps review-required labels when a project failed to analyze", async () => {
    useReport(
      makeReport(
        [],
        [{ specPath: "specification/demo/Demo", status: "failed", error: "compile error" }],
      ),
    );

    const result = await reconcile([TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL]);

    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(result.labels).toEqual([TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL]);
    const body = (github.rest.issues.createComment.mock.calls[0][0] as { body: string }).body;
    expect(body).toContain("compile error");
  });

  it("keeps approval labels when a project failed to analyze", async () => {
    const previous = makeReport([makeFinding({ justified: true, justification: "reason" })]);
    useReport(
      makeReport(
        [],
        [{ specPath: "specification/demo/Demo", status: "failed", error: "compile error" }],
      ),
    );

    const result = await reconcile(
      [TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL, TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL],
      [botComment(stateFor(previous))],
    );

    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(result.labels).toEqual([
      TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL,
      TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL,
    ]);
    // The partial analysis must not replace the digest that approvals are compared against.
    const body = (github.rest.issues.updateComment.mock.calls[0][0] as { body: string }).body;
    expect(parseBreakingChangeState(body)?.versionedDigest).toBe(
      evaluateReport(previous).versioned.approvalDigest,
    );
  });

  it("falls back to the constructed run URL for an unexpected html_url", async () => {
    useReport(makeReport([makeFinding()]));
    github.rest.issues.listComments.mockResolvedValue({ data: [] });

    await reconcileTypeSpecBreakingChanges({
      github,
      core: mockCore,
      owner: "o",
      repo: "r",
      issueNumber: 5,
      headSha: HEAD_SHA,
      workflowRuns: [makeRun({ html_url: "javascript:alert(1)" })],
      currentLabels: [],
      commentsCache: createIssueCommentsCache(github, "o", "r", 5),
      listRunArtifacts,
    });

    const body = (github.rest.issues.createComment.mock.calls[0][0] as { body: string }).body;
    expect(body).not.toContain("javascript:");
    expect(body).toContain("(https://github.com/o/r/actions/runs/400)");
  });

  it("reports a schema error for a malformed report artifact", async () => {
    const finding: Partial<BreakingChangeFinding> = makeFinding();
    delete finding.baseVersion;
    useReport(makeReport([finding as BreakingChangeFinding]));

    const result = await reconcile([]);

    expect(result.errors).toHaveLength(1);
    expect(result.errors[0].message).toContain("does not match the expected schema");
    expect(github.rest.issues.createComment).not.toHaveBeenCalled();
  });

  it("skips the download when the run was already reconciled with the same labels", async () => {
    const report = makeReport([makeFinding()]);
    useReport(report);

    await reconcile(
      [TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL],
      [botComment(stateFor(report, { runId: 400 }))],
    );

    expect(listRunArtifacts).not.toHaveBeenCalled();
    expect(github.rest.issues.updateComment).not.toHaveBeenCalled();
  });

  it("leaves feedback unchanged while the analysis is still running", async () => {
    github.rest.issues.listComments.mockResolvedValue({ data: [] });
    const result = await reconcileTypeSpecBreakingChanges({
      github,
      core: mockCore,
      owner: "o",
      repo: "r",
      issueNumber: 5,
      headSha: HEAD_SHA,
      workflowRuns: [makeRun({ status: CheckStatus.IN_PROGRESS, conclusion: null })],
      currentLabels: [TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL],
      commentsCache: createIssueCommentsCache(github, "o", "r", 5),
      listRunArtifacts,
    });
    expect(result.labels).toEqual([TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL]);
    expect(listRunArtifacts).not.toHaveBeenCalled();
  });
});
