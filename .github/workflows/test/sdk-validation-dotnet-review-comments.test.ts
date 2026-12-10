import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";
import { describe, expect, it } from "vitest";
import {
  buildSdkReviewSummary,
  publishSdkReviewSummary,
  type PublishableRemediationFinding,
} from "../src/sdk-validation-dotnet-review-comments.ts";

const HEAD_SHA = "1".repeat(40);
const SPEC_FILE = "specification/widget/Widget.Management/models.tsp";
const REPOSITORY_URL = "https://github.com/owner/repo";
const WORKFLOW_URL = "https://github.com/owner/repo/actions/runs/1";

function createFinding(
  overrides: Partial<PublishableRemediationFinding> = {},
): PublishableRemediationFinding {
  return {
    reviewIndex: 0,
    findingIndex: 0,
    severity: "high",
    generatedLocation: {
      file: "sdk/widget/Azure.Widget/src/Generated/Widget.cs",
      line: 12,
    },
    title: "Generic model name",
    evidence: "The generated model lacks service context.",
    remediation: {
      target: "client.tsp",
      suggestion: "Add a C#-scoped @@clientName decorator.",
      confidence: "high",
      sourceLocation: {
        file: SPEC_FILE,
        line: 1,
      },
    },
    ...overrides,
  };
}

describe("buildSdkReviewSummary", () => {
  it("sanitizes agent-provided Markdown and mentions", () => {
    const finding = createFinding({
      title: "<details>@team *breaking*</details>",
    });
    const summary = buildSdkReviewSummary({
      findings: [finding],
      validatedFindingCount: 1,
      headSha: HEAD_SHA,
      repositoryUrl: REPOSITORY_URL,
      workflowRunUrl: WORKFLOW_URL,
    });

    expect(summary).not.toContain("<details>");
    expect(summary).not.toContain("@team");
    expect(summary).toContain("&#64;team");
  });

  it("includes evidence, exact TypeSpec locations, and the complete workflow link", () => {
    const summary = buildSdkReviewSummary({
      findings: [createFinding()],
      validatedFindingCount: 1,
      headSha: HEAD_SHA,
      repositoryUrl: REPOSITORY_URL,
      workflowRunUrl: WORKFLOW_URL,
    });

    expect(summary).toContain("Evidence: The generated model lacks service context.");
    expect(summary).toContain(
      `TypeSpec: [\`${SPEC_FILE}:1\`](${REPOSITORY_URL}/blob/${HEAD_SHA}/${SPEC_FILE}#L1)`,
    );
    expect(summary).toContain(`[View validated workflow results](${WORKFLOW_URL})`);
  });

  it("preserves copyable TypeSpec decorator syntax", () => {
    const summary = buildSdkReviewSummary({
      findings: [createFinding()],
      validatedFindingCount: 1,
      headSha: HEAD_SHA,
      repositoryUrl: REPOSITORY_URL,
      workflowRunUrl: WORKFLOW_URL,
    });

    expect(summary).toContain("&#64;&#64;clientName");
    expect(summary).not.toContain("\u200B");
  });

  it("does not claim complete review coverage", () => {
    const summary = buildSdkReviewSummary({
      findings: [],
      validatedFindingCount: 0,
      headSha: HEAD_SHA,
      repositoryUrl: REPOSITORY_URL,
      workflowRunUrl: WORKFLOW_URL,
    });

    expect(summary).toContain("This run produced no validated findings");
    expect(summary).not.toContain("All validated findings");
    expect(summary).not.toContain("No high-confidence generated SDK defects");
  });

  it("distinguishes filtered findings from no validated findings", () => {
    const summary = buildSdkReviewSummary({
      findings: [],
      validatedFindingCount: 1,
      headSha: HEAD_SHA,
      repositoryUrl: REPOSITORY_URL,
      workflowRunUrl: WORKFLOW_URL,
    });

    expect(summary).toContain("This run produced no publishable findings");
    expect(summary).not.toContain("This run produced no validated findings");
    expect(summary).toContain(`[View validated workflow results](${WORKFLOW_URL})`);
  });
});

describe("publishSdkReviewSummary", () => {
  it("replaces an older managed comment with the newer generation", async () => {
    const github = createMockGithub();
    const context = createMockContext();
    const core = createMockCore();
    const olderComment = {
      id: 7,
      body: [
        "older result",
        "<!-- generated-dotnet-sdk-review-generation run-number=10 run-attempt=1 -->",
        "<!-- generated-dotnet-sdk-review-summary -->",
      ].join("\n"),
      user: { login: "github-actions[bot]", type: "Bot" },
    };
    github.rest.issues.listComments
      .mockResolvedValueOnce({ data: [olderComment] })
      .mockResolvedValueOnce({
        data: [
          olderComment,
          {
            id: 8,
            body: [
              "newer result",
              "<!-- generated-dotnet-sdk-review-generation run-number=11 run-attempt=1 -->",
              "<!-- generated-dotnet-sdk-review-summary -->",
            ].join("\n"),
            user: { login: "github-actions[bot]", type: "Bot" },
          },
        ],
      });
    github.rest.issues.createComment.mockResolvedValue({
      data: { id: 8 },
    });

    const published = await publishSdkReviewSummary({ github, context, core }, 42, "newer result", {
      runNumber: 11,
      runAttempt: 1,
    });

    expect(published).toBe(true);
    expect(github.rest.issues.deleteComment).toHaveBeenCalledWith({
      owner: context.repo.owner,
      repo: context.repo.repo,
      comment_id: 7,
    });
  });

  it("removes its comment when a newer generation publishes concurrently", async () => {
    const github = createMockGithub();
    const context = createMockContext();
    const core = createMockCore();
    github.rest.issues.listComments.mockResolvedValueOnce({ data: [] }).mockResolvedValueOnce({
      data: [
        {
          id: 11,
          body: [
            "newer result",
            "<!-- generated-dotnet-sdk-review-generation run-number=11 run-attempt=1 -->",
            "<!-- generated-dotnet-sdk-review-summary -->",
          ].join("\n"),
          user: { login: "github-actions[bot]", type: "Bot" },
        },
      ],
    });
    github.rest.issues.createComment.mockResolvedValue({
      data: { id: 10 },
    });

    const published = await publishSdkReviewSummary({ github, context, core }, 42, "older result", {
      runNumber: 10,
      runAttempt: 1,
    });

    expect(published).toBe(false);
    expect(github.rest.issues.deleteComment).toHaveBeenCalledWith({
      owner: context.repo.owner,
      repo: context.repo.repo,
      comment_id: 10,
    });
  });
});
