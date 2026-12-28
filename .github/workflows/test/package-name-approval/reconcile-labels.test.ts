import { beforeEach, describe, expect, it, vi } from "vitest";
import { createMockCore, createMockGithub } from "@azure-tools/github-core/test/mocks";

vi.mock("node:fs/promises", () => ({ readFile: vi.fn() }));
vi.mock("yaml", () => ({ parse: vi.fn() }));

import { readFile } from "node:fs/promises";
import { parse } from "yaml";
import type { WorkflowRuns } from "@azure-tools/github-core/github";
import { createIssueCommentsCache } from "@azure-tools/github-core/comment";
import { reconcilePackageNameReview } from "../../src/package-name-approval/reconcile-labels.ts";
import {
  ANALYSIS_REQUIRED_MARKER,
  projectReviewMarker,
} from "../../src/package-name-approval/project-reviews.ts";

const protectedLabelsYaml = {
  "global-approvers": ["global-admin1"],
  "package-name-java-approved": {
    "management-plane": ["mgmt-approver"],
    "data-plane": ["java-approver"],
  },
  "package-name-python-approved": {
    "management-plane": ["mgmt-approver"],
    "data-plane": ["python-approver"],
  },
  "package-name-approved-all": {
    "management-plane": ["mgmt-approver"],
    "data-plane": ["global-admin1"],
  },
};

type LabelEvent = {
  event: string;
  label: { name: string };
  actor?: { login?: string };
};

const labeled = (name: string, login: string): LabelEvent => ({
  event: "labeled",
  label: { name },
  actor: { login },
});
const unlabeled = (name: string, login: string): LabelEvent => ({
  event: "unlabeled",
  label: { name },
  actor: { login },
});
const bot = "github-actions[bot]";

describe("reconcilePackageNameReview", () => {
  let github: ReturnType<typeof createMockGithub>;
  let core: ReturnType<typeof createMockCore>;
  let labels: Set<string>;
  let history: LabelEvent[];
  let artifactText: string;

  function setup(initial: string[], events: LabelEvent[]) {
    labels = new Set(initial);
    history = [...events];
    github.rest.issues.listEvents.mockResolvedValue({ data: history });
  }

  function setExistingStatus(state: string, description: string) {
    github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
      data: {
        statuses: [{ context: "Package Name Approval", state, description }],
        total_count: 1,
      },
    });
  }

  function run(workflowRuns?: WorkflowRuns) {
    return reconcilePackageNameReview({
      github,
      core,
      owner: "owner",
      repo: "repo",
      issueNumber: 42,
      headSha: "a".repeat(40),
      baseRef: "main",
      currentLabels: [...labels],
      workflowRuns,
      commentsCache: createIssueCommentsCache(github, "owner", "repo", 42),
      listRunArtifacts: () =>
        Promise.resolve([
          {
            id: 1,
            name: "package-name-results.json",
            expired: false,
            size_in_bytes: artifactText.length,
          },
        ]),
    });
  }

  function analysisRun(conclusion: string): WorkflowRuns {
    return [
      {
        id: 7,
        name: "Package Name Approval - Analyze Code",
        status: "completed",
        conclusion,
        run_attempt: 1,
        updated_at: "2025-01-01T00:00:00Z",
      } as WorkflowRuns[number],
    ];
  }

  function lastStatus() {
    return github.rest.repos.createCommitStatus.mock.lastCall?.[0] as
      | { state: string; description: string }
      | undefined;
  }

  beforeEach(() => {
    vi.clearAllMocks();
    vi.mocked(readFile).mockResolvedValue("yaml-content");
    vi.mocked(parse).mockReturnValue(protectedLabelsYaml);
    github = createMockGithub();
    core = createMockCore();
    artifactText = JSON.stringify({ projects: [], prNumber: 42 });
    github.rest.actions.downloadArtifact.mockImplementation(() =>
      Promise.resolve({ data: new TextEncoder().encode(artifactText) }),
    );
    setExistingStatus("pending", "Package name review in progress");
    const names = () => [...labels].map((name) => ({ name }));
    github.rest.issues.addLabels.mockImplementation(({ labels: added }: { labels: string[] }) => {
      added.forEach((label) => {
        if (!labels.has(label)) history.push(labeled(label, bot));
        labels.add(label);
      });
      return Promise.resolve({ data: names() });
    });
    github.rest.issues.removeLabel.mockImplementation(({ name }: { name: string }) => {
      if (labels.delete(name)) history.push(unlabeled(name, bot));
      return Promise.resolve({ data: names() });
    });
    github.rest.issues.listLabelsOnIssue.mockImplementation(() =>
      Promise.resolve({ data: names() }),
    );
    github.rest.pulls.get.mockImplementation(() => Promise.resolve({ data: { labels: names() } }));
  });

  it("skips history, policy and status work when the PR has no package-name labels or review", async () => {
    setup(["data-plane"], []);

    await expect(run()).resolves.toEqual(["data-plane"]);
    expect(readFile).not.toHaveBeenCalled();
    expect(github.rest.issues.listEvents).not.toHaveBeenCalled();
    expect(github.rest.issues.listComments).toHaveBeenCalledTimes(1);
    expect(github.rest.repos.getCombinedStatusForRef).not.toHaveBeenCalled();
  });

  it.each(["spec-author", "other-bot[bot]"])(
    "does not load history for a review marker from %s",
    async (login) => {
      setup(["data-plane"], []);
      github.rest.issues.listComments.mockResolvedValue({
        data: [{ id: 1, user: { login }, body: "<!-- package-name-review-bot -->" }],
      });

      await run();

      expect(github.rest.issues.listEvents).not.toHaveBeenCalled();
      expect(readFile).not.toHaveBeenCalled();
      expect(github.rest.repos.getCombinedStatusForRef).not.toHaveBeenCalled();
    },
  );

  it("removes an approval applied by an unauthorized user", async () => {
    setup(
      [
        "data-plane",
        "package-name-review-required",
        "package-name-java-pending",
        "package-name-java-approved",
      ],
      [
        labeled("package-name-review-required", bot),
        labeled("package-name-java-pending", bot),
        labeled("package-name-java-approved", "stranger"),
      ],
    );

    const result = await run();

    expect(result).not.toContain("package-name-java-approved");
    expect(labels.has("package-name-java-pending")).toBe(true);
    expect(lastStatus()).toMatchObject({ state: "pending", description: "Pending: java" });
  });

  it("restores unauthorized removals before evaluating approvals", async () => {
    setup(
      [
        "data-plane",
        "package-name-review-required",
        "package-name-java-pending",
        "package-name-java-approved",
      ],
      [
        labeled("package-name-review-required", bot),
        labeled("package-name-java-pending", bot),
        labeled("package-name-python-pending", bot),
        unlabeled("package-name-python-pending", "stranger"),
        labeled("package-name-java-approved", "java-approver"),
      ],
    );

    await run();

    expect(labels.has("package-name-python-pending")).toBe(true);
    expect(labels.has("package-name-java-pending")).toBe(false);
    expect(labels.has("package-name-approved")).toBe(false);
    expect(lastStatus()).toMatchObject({ state: "pending", description: "Pending: python" });
    expect(github.rest.issues.listComments).toHaveBeenCalledTimes(1);
  });

  it("uses persisted review state to restore all labels after a queued removal event is replaced", async () => {
    setup(
      ["data-plane"],
      [
        labeled("package-name-review-required", bot),
        labeled("package-name-java-pending", bot),
        unlabeled("package-name-review-required", "stranger"),
        unlabeled("package-name-java-pending", "stranger"),
      ],
    );
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 1,
          user: { login: bot },
          body: "Pending package review\n<!-- package-name-review-bot -->",
        },
      ],
    });

    await run();

    expect(labels.has("package-name-review-required")).toBe(true);
    expect(labels.has("package-name-java-pending")).toBe(true);
    expect(lastStatus()).toMatchObject({ state: "pending", description: "Pending: java" });
    expect(github.rest.issues.listEvents).toHaveBeenCalledTimes(1);
    expect(github.rest.issues.listComments).toHaveBeenCalledTimes(1);
  });

  it("corrects the status after an authorized removal, whatever the trigger", async () => {
    setup(
      ["data-plane", "package-name-java-pending"],
      [
        labeled("package-name-review-required", bot),
        labeled("package-name-java-pending", bot),
        unlabeled("package-name-review-required", "java-approver"),
      ],
    );

    await run();

    expect(labels.has("package-name-review-required")).toBe(false);
    expect(lastStatus()).toMatchObject({
      state: "success",
      description: "No package name review required",
    });
  });

  it("does no further work for an approval that was already applied", async () => {
    setup(
      [
        "data-plane",
        "package-name-review-required",
        "package-name-python-pending",
        "package-name-java-approved",
      ],
      [
        labeled("package-name-review-required", bot),
        labeled("package-name-java-pending", bot),
        labeled("package-name-python-pending", bot),
        labeled("package-name-java-approved", "java-approver"),
        unlabeled("package-name-java-pending", bot),
      ],
    );
    setExistingStatus("pending", "Pending: python");

    await run();

    expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(github.rest.issues.listLabelsOnIssue).not.toHaveBeenCalled();
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });

  it("fails closed without changes when history and labels disagree", async () => {
    setup(
      ["data-plane", "package-name-review-required", "package-name-java-approved"],
      [labeled("package-name-review-required", bot), unlabeled("package-name-java-approved", "x")],
    );

    await expect(run()).rejects.toThrow("package-name-java-approved");
    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });

  it("fails closed when the latest label event has no actor", async () => {
    setup(
      ["data-plane", "package-name-review-required"],
      [{ ...labeled("package-name-review-required", bot), actor: undefined }],
    );

    await expect(run()).rejects.toThrow("actor is unavailable");
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });

  it("creates the first status once analysis for the head is complete", async () => {
    setup(["data-plane"], []);
    github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
      data: { statuses: [], total_count: 0 },
    });

    await run(analysisRun("success"));

    expect(lastStatus()).toMatchObject({
      state: "success",
      description: "No package name review required",
    });
  });

  it("uses the updated review instead of the cached analysis-required notice", async () => {
    setup(
      ["data-plane", "package-name-review-required"],
      [labeled("package-name-review-required", bot)],
    );
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 1,
          user: { login: bot },
          body: `${ANALYSIS_REQUIRED_MARKER}\n<!-- package-name-review-bot -->`,
        },
      ],
    });
    artifactText = JSON.stringify({
      prNumber: 42,
      projects: [
        {
          typespecPath: "specification/example/data-plane/Example",
          namespacesFound: { java: "azure-example" },
          isMgmt: false,
          isDataPlane: true,
        },
      ],
    });

    await run(analysisRun("success"));

    expect(lastStatus()).toMatchObject({ state: "pending", description: "Pending: java" });
    expect(github.rest.issues.listComments).toHaveBeenCalledTimes(1);
    expect(github.rest.issues.updateComment).toHaveBeenCalledTimes(1);
  });

  it("does not replay the previous approval after analysis resets its label", async () => {
    const path = "specification/example/data-plane/Example";
    setup(
      ["data-plane", "package-name-approved", "package-name-java-approved"],
      [
        labeled("package-name-approved", bot),
        labeled("package-name-java-approved", "java-approver"),
      ],
    );
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 1,
          user: { login: bot },
          body: [
            projectReviewMarker(path),
            "| java | `azure-old` | — | — | ✅ Approved | java-approver |",
            "<!-- package-name-review-bot -->",
          ].join("\n"),
        },
      ],
    });
    artifactText = JSON.stringify({
      prNumber: 42,
      projects: [
        {
          typespecPath: path,
          namespacesFound: { java: "azure-new" },
          isMgmt: false,
          isDataPlane: true,
        },
      ],
    });

    await run(analysisRun("success"));

    expect(labels.has("package-name-java-approved")).toBe(false);
    expect(labels.has("package-name-java-pending")).toBe(true);
    expect(lastStatus()).toMatchObject({ state: "pending", description: "Pending: java" });
    // Reset attribution precedes label writes; enforcement needs the post-write history.
    expect(github.rest.issues.listEvents).toHaveBeenCalledTimes(2);
    expect(github.rest.issues.listComments).toHaveBeenCalledTimes(1);
  });
});
