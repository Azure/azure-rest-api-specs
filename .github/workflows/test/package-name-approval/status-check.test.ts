import { beforeEach, describe, expect, it, vi } from "vitest";
import { createMockCore, createMockGithub } from "@azure-tools/github-core/test/mocks";
import type { PackageNameAnalysis } from "../../src/package-name-approval/post-results.ts";
import { ANALYSIS_REQUIRED_MARKER } from "../../src/package-name-approval/project-reviews.ts";
import { setPackageNameStatus } from "../../src/package-name-approval/status-check.ts";
import { createIssueCommentsCache } from "@azure-tools/github-core/comment";

describe("setPackageNameStatus", () => {
  let github: ReturnType<typeof createMockGithub>;
  let core: ReturnType<typeof createMockCore>;

  function setStatus(labels: string[], analysis: PackageNameAnalysis = "complete") {
    return setPackageNameStatus({
      github,
      core,
      owner: "owner",
      repo: "repo",
      headSha: "abc123",
      labels,
      analysis,
      commentsCache: createIssueCommentsCache(github, "owner", "repo", 42),
    });
  }

  function existingStatus(state: string, description: string) {
    github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
      data: {
        statuses: [{ context: "Package Name Approval", state, description }],
        total_count: 1,
      },
    });
  }

  beforeEach(() => {
    vi.clearAllMocks();
    github = createMockGithub();
    core = createMockCore();
  });

  it("passes when no package-name review is required", async () => {
    await setStatus(["other-label"]);

    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({
        sha: "abc123",
        state: "success",
        context: "Package Name Approval",
      }),
    );
  });

  it("does not create a status before analysis is available", async () => {
    await setStatus(["package-name-review-required", "package-name-approved"], "unavailable");

    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
    expect(github.rest.issues.listComments).not.toHaveBeenCalled();
  });

  it("corrects an existing status when analysis is unavailable", async () => {
    existingStatus("success", "All package names approved");

    await setStatus(["package-name-review-required", "package-name-java-pending"], "unavailable");

    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({ state: "pending", description: "Pending: java" }),
    );
  });

  it("keeps failed analysis pending regardless of labels", async () => {
    await setStatus(["package-name-review-required", "package-name-approved"], "failed");

    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({
        state: "pending",
        description: "Package name analysis must succeed before approval",
      }),
    );
    expect(github.rest.issues.listComments).not.toHaveBeenCalled();
  });

  it.each([
    [[]],
    [["package-name-approved"]],
    [["package-name-review-required", "package-name-approved", "package-name-java-approved"]],
  ])("keeps analysis-required state pending regardless of labels (%j)", async (labels) => {
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 1,
          user: { login: "github-actions[bot]" },
          body: `${ANALYSIS_REQUIRED_MARKER}\n<!-- package-name-review-bot -->`,
        },
      ],
    });

    await setStatus(labels);

    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({ state: "pending", sha: "abc123" }),
    );
  });

  it("uses only the latest workflow review for analysis state", async () => {
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 1,
          user: { login: "github-actions[bot]" },
          body: `${ANALYSIS_REQUIRED_MARKER}\n<!-- package-name-review-bot -->`,
        },
        {
          id: 2,
          user: { login: "github-actions[bot]" },
          body: "Fresh review\n<!-- package-name-review-bot -->",
        },
        {
          id: 3,
          user: { login: "other-bot[bot]" },
          body: `${ANALYSIS_REQUIRED_MARKER}\n<!-- package-name-review-bot -->`,
        },
      ],
    });

    await setStatus([]);

    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({ state: "success" }),
    );
  });

  it("does not write when the current status is already correct", async () => {
    existingStatus("success", "No package name review required");

    await setStatus(["other-label"]);

    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });

  it("stays pending while pending labels remain", async () => {
    await setStatus([
      "package-name-review-required",
      "package-name-java-pending",
      "package-name-dotnet-pending",
    ]);

    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({ state: "pending", description: "Pending: java, dotnet" }),
    );
  });

  it("passes when all package names are approved", async () => {
    await setStatus([
      "package-name-review-required",
      "package-name-approved",
      "package-name-java-approved",
    ]);

    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({ state: "success", description: "All package names approved" }),
    );
  });

  it("stays pending when review is required without pending or approved labels", async () => {
    await setStatus(["package-name-review-required"]);

    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({
        state: "pending",
        description: "Package name review in progress",
      }),
    );
  });
});
