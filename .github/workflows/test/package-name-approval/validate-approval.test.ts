import { beforeEach, describe, expect, it, vi } from "vitest";
import { createMockCore, createMockGithub } from "@azure-tools/github-core/test/mocks";
import {
  createIssueCommentsCache,
  type IssueCommentsCache,
} from "@azure-tools/github-core/comment";
import {
  validateLabelChange,
  type LabelChange,
} from "../../src/package-name-approval/validate-approval.ts";
import { parsePackageNamePolicy } from "../../src/package-name-approval/policy.ts";
import { ANALYSIS_REQUIRED_MARKER } from "../../src/package-name-approval/project-reviews.ts";

/** Mock protected-labels.yml content */
const protectedLabelsYaml = {
  "global-approvers": ["global-admin1", "global-admin2"],
  "BreakingChange-Approved-Benign": ["someone"],
  "package-name-dotnet-approved": {
    "management-plane": ["approver3", "approver4"],
    "data-plane": ["approver2", "approver4"],
  },
  "package-name-java-approved": {
    "management-plane": ["approver3", "approver4"],
    "data-plane": ["approver1"],
  },
  "package-name-python-approved": {
    "management-plane": ["approver3", "approver4"],
    "data-plane": ["approver3"],
  },
  "package-name-approved-all": {
    "management-plane": ["approver3", "approver4"],
    "data-plane": ["global-admin1", "global-admin2"],
  },
  "package-name-go-approved": {
    "management-plane": ["approver3", "approver4"],
    "data-plane": "unprotected",
  },
};

function createLabelChange({
  action,
  labelName,
  actor,
  labels,
  isMgmt = false,
  noPlane = false,
}: {
  action: LabelChange["action"];
  labelName: string;
  actor: string;
  labels?: string[];
  isMgmt?: boolean;
  noPlane?: boolean;
}) {
  const planeLabels = isMgmt ? ["resource-manager"] : noPlane ? [] : ["data-plane"];
  const labelNames: string[] = [...(labels ?? []), ...planeLabels];
  return {
    action,
    targetLabel: labelName,
    actor,
    labels: labelNames,
  };
}

describe("validate-approval", () => {
  let github: ReturnType<typeof createMockGithub>;

  let core: ReturnType<typeof createMockCore>;
  let change: ReturnType<typeof createLabelChange>;
  let commentsCache: IssueCommentsCache;

  function args(): LabelChange {
    return {
      github,
      core,
      owner: "owner",
      repo: "repo",
      prNumber: 42,
      packageNamePolicy: parsePackageNamePolicy(protectedLabelsYaml),
      commentsCache,
      ...change,
    };
  }

  beforeEach(() => {
    vi.clearAllMocks();
    github = createMockGithub();
    core = createMockCore();
    commentsCache = createIssueCommentsCache(github, "owner", "repo", 42);
  });

  describe("labeled - per-language approval", () => {
    it.each(["package-name-java-approved", "package-name-approved-all"])(
      "does not accept %s while fresh analysis is required",
      async (labelName) => {
        change = createLabelChange({
          action: "labeled",
          labelName,
          actor: "global-admin1",
          labels: ["package-name-review-required", "package-name-java-pending"],
          isMgmt: true,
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

        await validateLabelChange(args());

        expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
        expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
        expect(github.rest.issues.updateComment).not.toHaveBeenCalled();
        expect(github.rest.issues.createComment).not.toHaveBeenCalled();
        expect(github.rest.pulls.get).not.toHaveBeenCalled();
        expect(core.warning).toHaveBeenCalledWith(
          "Fresh package-name analysis is required before accepting approvals",
        );
      },
    );

    it("approves the language across both project tables without adding a summary", async () => {
      change = createLabelChange({
        action: "labeled",
        labelName: "package-name-java-approved",
        actor: "approver1",
        labels: [
          "package-name-review-required",
          "package-name-java-approved",
          "package-name-java-pending",
        ],
      });
      github.rest.pulls.get.mockResolvedValue({
        data: { labels: [{ name: "package-name-java-approved" }] },
      });
      github.rest.issues.listComments.mockResolvedValue({
        data: [
          {
            id: 123,
            user: { type: "Bot", login: "github-actions[bot]" },
            body: [
              "### Project: A",
              "| java | `azure-ai-a` | — | — | ⏳ Pending | reviewer |",
              "### Project: B",
              "| java | `azure-ai-b` | — | — | ⏳ Pending | reviewer |",
              "<!-- package-name-review-bot -->",
            ].join("\n"),
          },
        ],
      });

      await validateLabelChange(args());

      expect(github.rest.issues.listComments).toHaveBeenCalledTimes(1);
      expect((await commentsCache.get())[0].body).toContain("✅ Approved by @approver1");

      expect(github.rest.issues.updateComment).toHaveBeenCalledWith(
        expect.objectContaining({
          comment_id: 123,
          body: expect.stringContaining(
            "| java | `azure-ai-a` | — | — | ✅ Approved by @approver1 |",
          ) as unknown,
        }),
      );
      expect(github.rest.issues.updateComment).toHaveBeenCalledWith(
        expect.objectContaining({
          body: expect.stringContaining(
            "| java | `azure-ai-b` | — | — | ✅ Approved by @approver1 |",
          ) as unknown,
        }),
      );
      expect(github.rest.issues.updateComment).toHaveBeenCalledWith(
        expect.objectContaining({
          body: expect.not.stringContaining("**Overall:**") as unknown,
        }),
      );
    });

    it("should skip when package-name-review-required label is absent", async () => {
      change = createLabelChange({
        action: "labeled",
        labelName: "package-name-java-approved",
        actor: "approver1",
        labels: ["package-name-java-pending"],
      });

      await validateLabelChange(args());

      expect(core.info).toHaveBeenCalledWith("No namespace review, skipping");
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    });

    it("should skip non-namespace labels", async () => {
      change = createLabelChange({
        action: "labeled",
        labelName: "some-other-label",
        actor: "anyone",
        labels: ["package-name-review-required"],
      });

      await validateLabelChange(args());

      expect(core.info).toHaveBeenCalledWith(
        expect.stringContaining("is not a namespace approval label"),
      );
    });

    it("should allow authorized approver to approve their language", async () => {
      change = createLabelChange({
        action: "labeled",
        labelName: "package-name-java-approved",
        actor: "approver1",
        labels: ["package-name-review-required", "package-name-java-pending"],
      });

      github.rest.pulls.get.mockResolvedValue({
        data: { labels: [{ name: "package-name-review-required" }] },
      });
      (github.rest.issues as Record<string, unknown>).listComments = vi
        .fn()
        .mockResolvedValue({ data: [] });

      await validateLabelChange(args());

      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-java-pending" }),
      );
    });

    it("should allow global approver to approve any language", async () => {
      change = createLabelChange({
        action: "labeled",
        labelName: "package-name-java-approved",
        actor: "global-admin1",
        labels: ["package-name-review-required", "package-name-java-pending"],
      });

      github.rest.pulls.get.mockResolvedValue({
        data: { labels: [{ name: "package-name-review-required" }] },
      });
      (github.rest.issues as Record<string, unknown>).listComments = vi
        .fn()
        .mockResolvedValue({ data: [] });

      await validateLabelChange(args());

      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-java-pending" }),
      );
    });

    it("should allow mgmt-plane approver for mgmt PR", async () => {
      change = createLabelChange({
        action: "labeled",
        labelName: "package-name-dotnet-approved",
        actor: "approver3",
        labels: ["package-name-review-required", "package-name-dotnet-pending"],
        isMgmt: true,
      });

      github.rest.pulls.get.mockResolvedValue({
        data: { labels: [{ name: "package-name-review-required" }] },
      });
      (github.rest.issues as Record<string, unknown>).listComments = vi
        .fn()
        .mockResolvedValue({ data: [] });

      await validateLabelChange(args());

      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-dotnet-pending" }),
      );
    });

    it("should reject an unauthorized per-language approver before changing review state", async () => {
      change = createLabelChange({
        action: "labeled",
        labelName: "package-name-java-approved",
        actor: "random-user",
        labels: ["package-name-review-required", "package-name-java-pending"],
      });

      await validateLabelChange(args());

      expect(github.rest.issues.removeLabel).toHaveBeenCalledTimes(1);
      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-java-approved" }),
      );
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-java-pending" }),
      );
      expect(github.rest.pulls.get).not.toHaveBeenCalled();
      expect(core.warning).toHaveBeenCalledWith(
        "random-user is not authorized to apply package-name-java-approved, removing",
      );
      expect(github.rest.issues.createComment).toHaveBeenCalledWith(
        expect.objectContaining({
          body: expect.stringContaining(
            "is not authorized to apply `package-name-java-approved`. Label removed.",
          ) as unknown,
        }),
      );
    });

    it("should allow any user when the plane is unprotected (#46728)", async () => {
      change = createLabelChange({
        action: "labeled",
        labelName: "package-name-go-approved",
        actor: "random-user",
        labels: ["package-name-review-required", "package-name-go-pending"],
      });

      github.rest.pulls.get.mockResolvedValue({
        data: { labels: [{ name: "package-name-review-required" }] },
      });
      (github.rest.issues as Record<string, unknown>).listComments = vi
        .fn()
        .mockResolvedValue({ data: [] });

      await validateLabelChange(args());

      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-go-pending" }),
      );
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-go-approved" }),
      );
    });

    it("should stay fail-closed for a label absent from config (not 'unprotected')", async () => {
      // "unprotected" status (label not in protected-labels.yml) must NOT be treated
      // as an opt-out here; only an explicit plane keyword (plane-unprotected) opens.
      change = createLabelChange({
        action: "labeled",
        labelName: "package-name-ruby-approved",
        actor: "random-user",
        labels: ["package-name-review-required", "package-name-ruby-pending"],
      });

      await validateLabelChange(args());

      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-ruby-approved" }),
      );
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-ruby-pending" }),
      );
      // A label absent from protected-labels.yml has no known approver list, so the removal
      // stays silent rather than posting an empty "Only  can apply this label" message.
      expect(github.rest.issues.createComment).not.toHaveBeenCalled();
    });

    it("should skip when the plane is not yet reconciled (only stale Mgmt present) (#46785)", async () => {
      // A management PR in the window after post-results adds "Mgmt" + review-required but
      // before summarize-checks adds "resource-manager". Neither reconciled plane label is
      // present, so a data-plane approver must NOT be able to consume approvals; defer.
      change = createLabelChange({
        action: "labeled",
        labelName: "package-name-java-approved",
        actor: "approver1", // authorized java data-plane approver in the test config
        labels: ["package-name-review-required", "package-name-java-pending", "Mgmt"],
        noPlane: true,
      });

      await validateLabelChange(args());

      expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
      expect(github.rest.issues.createComment).not.toHaveBeenCalled();
    });
  });

  describe("labeled - package-name-approved-all shortcut", () => {
    it("should approve all pending languages for authorized user", async () => {
      change = createLabelChange({
        action: "labeled",
        labelName: "package-name-approved-all",
        actor: "approver3",
        labels: [
          "package-name-review-required",
          "package-name-dotnet-pending",
          "package-name-java-pending",
        ],
        isMgmt: true,
      });

      github.rest.pulls.get.mockResolvedValue({
        data: { labels: [] },
      });
      (github.rest.issues as Record<string, unknown>).listComments = vi
        .fn()
        .mockResolvedValue({ data: [] });

      await validateLabelChange(args());

      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-dotnet-pending" }),
      );
      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-java-pending" }),
      );
    });

    it("should reject package-name-approved-all on data-plane PR", async () => {
      change = createLabelChange({
        action: "labeled",
        labelName: "package-name-approved-all",
        actor: "approver3",
        labels: ["package-name-review-required", "package-name-dotnet-pending"],
      });

      await validateLabelChange(args());

      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-approved-all" }),
      );
      expect(github.rest.issues.createComment).toHaveBeenCalledWith(
        expect.objectContaining({
          body: expect.stringContaining("only available on management-plane") as unknown,
        }),
      );
    });

    it("should reject an unauthorized shortcut before expanding approvals", async () => {
      change = createLabelChange({
        action: "labeled",
        labelName: "package-name-approved-all",
        actor: "random-user",
        labels: [
          "package-name-review-required",
          "package-name-dotnet-pending",
          "package-name-java-pending",
        ],
        isMgmt: true,
      });

      await validateLabelChange(args());

      expect(github.rest.issues.removeLabel).toHaveBeenCalledTimes(1);
      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-approved-all" }),
      );
      expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
      expect(github.rest.pulls.get).not.toHaveBeenCalled();
      expect(core.warning).toHaveBeenCalledWith(
        "random-user is not authorized to apply package-name-approved-all, removing",
      );
      expect(github.rest.issues.createComment).toHaveBeenCalledWith(
        expect.objectContaining({
          body: expect.stringContaining(
            "is not authorized to apply `package-name-approved-all`. Label removed.",
          ) as unknown,
        }),
      );
    });
  });

  describe("unlabeled - guard against unauthorized removal", () => {
    it("should re-apply pending label when removed by unauthorized user", async () => {
      change = createLabelChange({
        action: "unlabeled",
        labelName: "package-name-java-pending",
        actor: "random-user",
        labels: ["package-name-review-required"],
      });

      await validateLabelChange(args());

      expect(github.rest.issues.addLabels).toHaveBeenCalledWith(
        expect.objectContaining({
          labels: ["package-name-java-pending"],
        }),
      );
      expect(github.rest.issues.createComment).toHaveBeenCalledWith(
        expect.objectContaining({
          body: expect.stringContaining("not authorized to remove") as unknown,
        }),
      );
    });

    it("should allow trusted bot to remove pending label", async () => {
      change = createLabelChange({
        action: "unlabeled",
        labelName: "package-name-java-pending",
        actor: "github-actions[bot]",
        labels: ["package-name-review-required"],
      });

      await validateLabelChange(args());

      expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
      const infoArgs = core.info.mock.calls.map((call: unknown[]) => String(call[0]));
      expect(infoArgs.some((message: string) => message.includes("trusted bot"))).toBe(true);
    });

    it("should allow authorized approver to remove pending label", async () => {
      change = createLabelChange({
        action: "unlabeled",
        labelName: "package-name-dotnet-pending",
        actor: "approver2",
        labels: ["package-name-review-required"],
      });

      await validateLabelChange(args());

      expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
      const infoArgs = core.info.mock.calls.map((call: unknown[]) => String(call[0]));
      expect(infoArgs.some((message: string) => message.includes("authorized approver"))).toBe(
        true,
      );
    });

    it("should ignore non-namespace labels on unlabeled", async () => {
      change = createLabelChange({
        action: "unlabeled",
        labelName: "some-other-label",
        actor: "random-user",
        labels: ["package-name-review-required"],
      });

      await validateLabelChange(args());

      expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
      const infoArgs = core.info.mock.calls.map((call: unknown[]) => String(call[0]));
      expect(infoArgs.some((message: string) => message.includes("not a namespace label"))).toBe(
        true,
      );
    });

    it("should guard package-name-review-required label too", async () => {
      change = createLabelChange({
        action: "unlabeled",
        labelName: "package-name-review-required",
        actor: "random-user",
        labels: [],
      });

      await validateLabelChange(args());

      expect(github.rest.issues.addLabels).toHaveBeenCalledWith(
        expect.objectContaining({
          labels: ["package-name-review-required"],
        }),
      );
    });
  });
});
