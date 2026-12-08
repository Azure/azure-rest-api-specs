import type { GitHubScriptArgs } from "@azure-tools/github-core/github";
import { beforeEach, describe, expect, it, vi } from "vitest";
import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";

vi.mock("@azure-tools/github-core/context", () => ({
  extractInputs: vi.fn(),
}));

import { extractInputs } from "@azure-tools/github-core/context";
import statusCheck from "../../src/package-name-approval/status-check.ts";
import { ANALYSIS_REQUIRED_MARKER } from "../../src/package-name-approval/project-reviews.ts";

describe("status-check", () => {
  let github: ReturnType<typeof createMockGithub>;

  let context: ReturnType<typeof createMockContext>;

  let core: ReturnType<typeof createMockCore>;

  function args(): GitHubScriptArgs {
    return {
      github,
      context,
      core,
    };
  }

  beforeEach(() => {
    vi.clearAllMocks();
    github = createMockGithub();
    context = createMockContext();
    core = createMockCore();
    vi.mocked(extractInputs).mockResolvedValue({
      owner: "owner",
      repo: "repo",
      issue_number: 42,
      head_sha: "head",
      run_id: Number.NaN,
    });
  });

  it("should pass when no package-name-review-required label", async () => {
    github.rest.pulls.get.mockResolvedValue({
      data: { labels: [{ name: "other-label" }], head: { sha: "abc123" } },
    });

    await statusCheck(args());

    expect(core.info).toHaveBeenCalledWith("No package name review required, passing");
    expect(core.setFailed).not.toHaveBeenCalled();
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
      expect.objectContaining({ state: "success", context: "Package Name Approval" }),
    );
  });

  it("does not publish a stale workflow run's status on the current head", async () => {
    context.eventName = "workflow_run";
    context.payload = { workflow_run: { conclusion: "success" } };
    github.rest.pulls.get.mockResolvedValue({
      data: { labels: [], head: { sha: "new-head" } },
    });
    await statusCheck(args());
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
    expect(github.rest.issues.listComments).not.toHaveBeenCalled();
  });

  it.each([
    [],
    ["package-name-approved"],
    ["package-name-review-required", "package-name-approved", "package-name-java-approved"],
  ])("keeps analysis-required state pending regardless of labels (%j)", async (...labels) => {
    github.rest.pulls.get.mockResolvedValue({
      data: { labels: labels.map((name) => ({ name })), head: { sha: "abc123" } },
    });
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 1,
          user: { login: "github-actions[bot]" },
          body: `${ANALYSIS_REQUIRED_MARKER}\n<!-- package-name-review-bot -->`,
        },
      ],
    });
    await statusCheck(args());
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({ state: "pending", sha: "abc123" }),
    );
  });

  it("uses only the latest workflow review for analysis state", async () => {
    github.rest.pulls.get.mockResolvedValue({
      data: { labels: [], head: { sha: "abc123" } },
    });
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
    await statusCheck(args());
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({ state: "success" }),
    );
  });

  it.each(["failure", "cancelled"])(
    "keeps %s analysis pending even before labels exist",
    async (conclusion) => {
      context.eventName = "workflow_run";
      context.payload = { workflow_run: { conclusion } };
      github.rest.pulls.get.mockResolvedValue({
        data: { labels: [], head: { sha: "head" } },
      });
      await statusCheck(args());
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: "pending", sha: "head" }),
      );
    },
  );

  it("does not create a duplicate status when the current status is already correct", async () => {
    github.rest.pulls.get.mockResolvedValue({
      data: { labels: [{ name: "other-label" }], head: { sha: "abc123" } },
    });
    github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
      data: {
        statuses: [
          {
            context: "Package Name Approval",
            state: "success",
            description: "No package name review required",
          },
        ],
        total_count: 1,
      },
    });

    await statusCheck(args());

    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });

  it("should fail when pending labels remain", async () => {
    github.rest.pulls.get.mockResolvedValue({
      data: {
        head: { sha: "abc123" },
        labels: [
          { name: "package-name-review-required" },
          { name: "package-name-java-pending" },
          { name: "package-name-dotnet-pending" },
        ],
      },
    });

    await statusCheck(args());

    const infoMsg = String(
      core.info.mock.calls.find((c: unknown[]) => String(c[0]).includes("pending"))?.[0],
    );
    expect(infoMsg).toContain("java");
    expect(infoMsg).toContain("dotnet");
    expect(core.setFailed).not.toHaveBeenCalled();
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
      expect.objectContaining({ state: "pending", context: "Package Name Approval" }),
    );
  });

  it("should pass when all package names approved", async () => {
    github.rest.pulls.get.mockResolvedValue({
      data: {
        head: { sha: "abc123" },
        labels: [
          { name: "package-name-review-required" },
          { name: "package-name-approved" },
          { name: "package-name-java-approved" },
        ],
      },
    });

    await statusCheck(args());

    expect(core.info).toHaveBeenCalledWith("All package names approved - merge allowed");
    expect(core.setFailed).not.toHaveBeenCalled();
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
      expect.objectContaining({ state: "success", context: "Package Name Approval" }),
    );
  });

  it("should set pending when package-name-review-required but no pending or approved labels", async () => {
    github.rest.pulls.get.mockResolvedValue({
      data: {
        head: { sha: "abc123" },
        labels: [{ name: "package-name-review-required" }],
      },
    });

    await statusCheck(args());

    expect(core.warning).toHaveBeenCalledWith(
      "package-name-review-required is set but no pending or approved labels found",
    );
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
      expect.objectContaining({
        state: "pending",
        context: "Package Name Approval",
        description: "Package name review in progress",
      }),
    );
  });
});
