import { beforeEach, describe, expect, it, vi } from "vitest";
import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";

vi.mock("node:fs/promises", () => ({ readFile: vi.fn() }));
vi.mock("yaml", () => ({ parse: vi.fn() }));

import { readFile } from "node:fs/promises";
import { parse } from "yaml";
import {
  isPackageNameLabelTrigger,
  reconcilePackageNameLabels,
} from "../../src/package-name-approval/reconcile-labels.ts";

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

describe("reconcilePackageNameLabels", () => {
  let github: ReturnType<typeof createMockGithub>;
  let core: ReturnType<typeof createMockCore>;
  let labels: Set<string>;

  function setup(initial: string[], events: LabelEvent[]) {
    labels = new Set(initial);
    github.rest.issues.listEvents.mockResolvedValue({ data: events });
  }

  function run(triggeredByLabelEvent = false, publishStatus = true) {
    return reconcilePackageNameLabels({
      github,
      core,
      owner: "owner",
      repo: "repo",
      issueNumber: 42,
      headSha: "a".repeat(40),
      currentLabels: [...labels],
      triggeredByLabelEvent,
      publishStatus,
    });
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

  it("skips policy work when the PR has no package-name label history", async () => {
    setup(["data-plane"], []);

    const result = await run();

    expect(result).toEqual({ labels: ["data-plane"], errors: [] });
    expect(github.rest.issues.listEvents).toHaveBeenCalledOnce();
    expect(readFile).not.toHaveBeenCalled();
  });

  it("restores unauthorized removals after a package-label run is replaced", async () => {
    setup(
      [],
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

  it("removes an approval applied by an unauthorized user, whatever the trigger", async () => {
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

    expect(labels.has("package-name-java-approved")).toBe(false);
    expect(labels.has("package-name-java-pending")).toBe(true);
    expect(result.labels).not.toContain("package-name-java-approved");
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

  it("restores review-required removed while closed once a reopen triggers reconciliation", async () => {
    setup(
      ["data-plane"],
      [
        labeled("package-name-review-required", bot),
        labeled("package-name-java-pending", bot),
        unlabeled("package-name-java-pending", "stranger"),
        unlabeled("package-name-review-required", "stranger"),
      ],
    );

    await run(true);

    expect(labels.has("package-name-review-required")).toBe(true);
    expect(labels.has("package-name-java-pending")).toBe(true);
    expect(lastStatus()).toMatchObject({ state: "pending" });
  });

  it("enforces closed-PR label changes without publishing a status", async () => {
    setup(
      ["data-plane", "package-name-review-required"],
      [
        labeled("package-name-review-required", bot),
        labeled("package-name-java-pending", bot),
        unlabeled("package-name-java-pending", "stranger"),
      ],
    );

    await run(true, false);

    expect(labels.has("package-name-java-pending")).toBe(true);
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

    await run();

    expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(github.rest.issues.listLabelsOnIssue).not.toHaveBeenCalled();
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });

  it("updates status after an authorized removal when the label run was replaced", async () => {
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

  it("fails closed without publishing a status when history and labels disagree", async () => {
    setup(
      ["data-plane", "package-name-review-required", "package-name-java-approved"],
      [labeled("package-name-review-required", bot)],
    );
    github.rest.issues.listEvents.mockResolvedValue({
      data: [
        labeled("package-name-review-required", bot),
        unlabeled("package-name-java-approved", "x"),
      ],
    });

    const result = await run(true);

    expect(result.errors[0]?.message).toContain("package-name-java-approved");
    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });

  it("fails closed when the latest label event has no actor", async () => {
    setup(
      ["data-plane", "package-name-review-required"],
      [{ ...labeled("package-name-review-required", bot), actor: undefined }],
    );

    const result = await run(true);

    expect(result.errors[0]?.message).toContain("actor is unavailable");
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });
});

describe("isPackageNameLabelTrigger", () => {
  it.each([
    [
      "pull_request_target",
      { action: "labeled", label: { name: "package-name-java-approved" } },
      true,
    ],
    [
      "pull_request_target",
      { action: "unlabeled", label: { name: "package-name-review-required" } },
      true,
    ],
    ["pull_request_target", { action: "reopened" }, true],
    ["pull_request_target", { action: "labeled", label: { name: "data-plane" } }, false],
    ["workflow_run", { action: "completed" }, false],
  ])("%s %j -> %s", (eventName, payload, expected) => {
    const context = createMockContext();
    context.eventName = eventName;
    context.payload = payload;
    expect(isPackageNameLabelTrigger(context)).toBe(expected);
  });
});
