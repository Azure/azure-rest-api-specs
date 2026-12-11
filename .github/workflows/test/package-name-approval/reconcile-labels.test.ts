import { beforeEach, describe, expect, it, vi } from "vitest";
import { createMockCore, createMockGithub } from "@azure-tools/github-core/test/mocks";

vi.mock("node:fs/promises", () => ({ readFile: vi.fn() }));
vi.mock("yaml", () => ({ parse: vi.fn() }));

import { readFile } from "node:fs/promises";
import { parse } from "yaml";
import type { WorkflowRuns } from "@azure-tools/github-core/github";
import { createIssueCommentsCache } from "@azure-tools/github-core/comment";
import { reconcilePackageNameReview } from "../../src/package-name-approval/reconcile-labels.ts";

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

  function setup(initial: string[], events: LabelEvent[]) {
    labels = new Set(initial);
    github.rest.issues.listEvents.mockResolvedValue({ data: events });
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
      listRunArtifacts: () => Promise.resolve([]),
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
    setExistingStatus("pending", "Package name review in progress");
    const names = () => [...labels].map((name) => ({ name }));
    github.rest.issues.addLabels.mockImplementation(({ labels: added }: { labels: string[] }) => {
      added.forEach((label) => labels.add(label));
      return Promise.resolve({ data: names() });
    });
    github.rest.issues.removeLabel.mockImplementation(({ name }: { name: string }) => {
      labels.delete(name);
      return Promise.resolve({ data: names() });
    });
    github.rest.issues.listLabelsOnIssue.mockImplementation(() =>
      Promise.resolve({ data: names() }),
    );
    github.rest.pulls.get.mockImplementation(() => Promise.resolve({ data: { labels: names() } }));
  });

  it("skips policy and status work when the PR has no package-name labels or history", async () => {
    setup(["data-plane"], []);

    await expect(run()).resolves.toEqual(["data-plane"]);
    expect(readFile).not.toHaveBeenCalled();
    expect(github.rest.repos.getCombinedStatusForRef).not.toHaveBeenCalled();
  });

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
  });

  it("restores every package-name label an unauthorized user removed, whatever the trigger", async () => {
    setup(
      ["data-plane"],
      [
        labeled("package-name-review-required", bot),
        labeled("package-name-java-pending", bot),
        unlabeled("package-name-review-required", "stranger"),
        unlabeled("package-name-java-pending", "stranger"),
      ],
    );

    await run();

    expect(labels.has("package-name-review-required")).toBe(true);
    expect(labels.has("package-name-java-pending")).toBe(true);
    expect(lastStatus()).toMatchObject({ state: "pending", description: "Pending: java" });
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

  it("does not create the first status on a head that namespace detection has not evaluated", async () => {
    setup(
      ["data-plane", "package-name-java-pending"],
      [
        labeled("package-name-review-required", bot),
        labeled("package-name-java-pending", bot),
        unlabeled("package-name-review-required", "java-approver"),
      ],
    );
    github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
      data: { statuses: [], total_count: 0 },
    });

    await run();

    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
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

  it("keeps approved labels pending when analysis failed", async () => {
    setup(
      ["data-plane", "package-name-review-required", "package-name-approved"],
      [labeled("package-name-review-required", bot), labeled("package-name-approved", bot)],
    );

    await run(analysisRun("failure"));

    expect(lastStatus()).toMatchObject({
      state: "pending",
      description: "Package name analysis must succeed before approval",
    });
  });
});
