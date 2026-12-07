import { unlink } from "node:fs/promises";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import postResults, {
  buildCommentBody,
  getApprovers,
  parseCommentTable,
  resolveResetApprovers,
  shouldRemoveStaleMgmtLabel,
} from "../../src/package-name-approval/post-results.ts";
import {
  createApproversConfig,
  loadApproversConfig,
} from "../../src/package-name-approval/approvers.ts";
import { execFile } from "../../../shared/src/exec.ts";
import { commentOrUpdate, parseExistingComments } from "@azure-tools/github-core/comment";
import {
  parseProjectReviewTables,
  projectReviewMarker,
  type ProjectNamespaceResult,
} from "../../src/package-name-approval/project-reviews.ts";
import { extractInputs } from "@azure-tools/github-core/context";
import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";

vi.mock("node:fs/promises", () => ({
  readFile: vi.fn(),
  writeFile: vi.fn(),
  unlink: vi.fn(),
}));

vi.mock("../../../shared/src/exec.ts", () => ({
  execFile: vi.fn(),
}));

vi.mock("../../../shared/src/github.ts", () => ({
  PER_PAGE_MAX: 100,
}));

vi.mock("@azure-tools/github-core/comment", () => ({
  commentOrUpdate: vi.fn(),
  parseExistingComments: vi.fn().mockReturnValue([undefined, undefined]),
}));

vi.mock("@azure-tools/github-core/context", () => ({
  extractInputs: vi.fn(),
}));

vi.mock("../../src/package-name-approval/approvers.ts", async (importOriginal) => ({
  ...(await importOriginal<typeof import("../../src/package-name-approval/approvers.ts")>()),
  loadApproversConfig: vi.fn(),
}));

describe("post-results", () => {
  describe("artifact compatibility", () => {
    afterEach(() => {
      vi.clearAllMocks();
      vi.unstubAllEnvs();
    });

    it.each([
      {},
      {
        typespecPath: "specification/compute/Compute.Management",
        typespecPaths: ["specification/compute/Compute.Management"],
      },
      {
        typespecPath: null,
        typespecPaths: [
          "specification/compute/Compute.Management",
          "specification/storage/Storage.Management",
        ],
      },
    ])("preserves review labels and comments with path metadata %j", async (paths) => {
      vi.stubEnv("RUNNER_TEMP", process.cwd());
      const github = createMockGithub();
      const context = createMockContext();
      const core = createMockCore();
      vi.mocked(extractInputs).mockResolvedValue({
        owner: "owner",
        repo: "repo",
        head_sha: "head-sha",
        issue_number: 42,
        run_id: 123,
      });
      vi.mocked(loadApproversConfig).mockResolvedValue({
        "data-plane": { python: ["approver"] },
      });
      github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({
        data: { artifacts: [{ id: 1 }] },
      });
      vi.mocked(execFile).mockResolvedValue({
        stdout: JSON.stringify({
          namespacesFound: { python: "azure-compute" },
          isMgmt: false,
          isDataPlane: true,
          prNumber: 42,
          ...paths,
        }),
        stderr: "",
      });
      vi.mocked(unlink).mockResolvedValue(undefined);
      github.rest.pulls.get.mockResolvedValue({
        data: { labels: [], base: { ref: "main" }, head: { sha: "head-sha" } },
      });

      await postResults({ github, context, core });

      expect(github.rest.issues.addLabels.mock.calls).toEqual(
        expect.arrayContaining(
          ["package-name-review-required", "data-plane", "package-name-python-pending"].map(
            (label) => [{ owner: "owner", repo: "repo", issue_number: 42, labels: [label] }],
          ),
        ),
      );
      expect(vi.mocked(commentOrUpdate).mock.lastCall?.[5]).toContain(
        "| python | `azure-compute` |",
      );
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    });

    describe("project-scoped publication", () => {
      let github: ReturnType<typeof createMockGithub>;
      let context: ReturnType<typeof createMockContext>;
      let core: ReturnType<typeof createMockCore>;
      const firstPath = "specification/ai-foundry/data-plane/Foundry/src/responses";
      const secondPath = "specification/ai-foundry/data-plane/Foundry/src/fine-tuning";
      const makeProject = (path: string, name: string): ProjectNamespaceResult => ({
        typespecPath: path,
        namespacesFound: { dotnet: name },
        namespaces: {},
        allConfiguredPackageNames: { dotnet: name },
        allConfiguredNamespaces: {},
        formatResults: [],
        isMgmt: false,
        isDataPlane: true,
      });
      const first = makeProject(firstPath, "Azure.AI.Responses");
      const second = makeProject(secondPath, "Azure.AI.FineTuning");
      const previousBody = (projects: ProjectNamespaceResult[]) =>
        projects
          .map((project) =>
            [
              projectReviewMarker(project.typespecPath),
              `| dotnet | \`${project.namespacesFound.dotnet}\` | — | — | ✅ Approved by reviewer | reviewer |`,
              "| python | _(not yet configured)_ | — | — | ✅ Approved by reviewer | reviewer |",
            ].join("\n"),
          )
          .join("\n");
      const setArtifact = (projects: ProjectNamespaceResult[]) => {
        vi.mocked(execFile).mockResolvedValue({
          stdout: JSON.stringify({
            ...(projects.length === 1 ? projects[0] : { schemaVersion: 2, projects }),
            isMgmt: false,
            isDataPlane: true,
            prNumber: 42,
            action: "synchronize",
          }),
          stderr: "",
        });
      };
      const publishedBody = () => {
        const body = vi.mocked(commentOrUpdate).mock.lastCall?.[5];
        if (typeof body !== "string") throw new Error("Expected a published review comment");
        return body;
      };

      beforeEach(() => {
        vi.clearAllMocks();
        vi.stubEnv("RUNNER_TEMP", process.cwd());
        github = createMockGithub();
        context = createMockContext();
        core = createMockCore();
        vi.mocked(extractInputs).mockResolvedValue({
          owner: "owner",
          repo: "repo",
          issue_number: 42,
          head_sha: "head-sha",
          run_id: 123,
        });
        vi.mocked(loadApproversConfig).mockResolvedValue({
          "data-plane": { dotnet: ["reviewer"], python: ["reviewer"] },
          tier1: { "data-plane": ["dotnet", "python"] },
        });
        github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({
          data: { artifacts: [{ id: 1 }] },
        });
        github.rest.pulls.get.mockResolvedValue({
          data: {
            labels: [
              { name: "package-name-dotnet-approved" },
              { name: "package-name-python-approved" },
              { name: "package-name-approved" },
            ],
            base: { ref: "main" },
            head: { sha: "head-sha" },
          },
        });
        vi.mocked(parseExistingComments).mockReturnValue([undefined, undefined]);
        vi.mocked(unlink).mockResolvedValue(undefined);
        setArtifact([first, second]);
      });

      afterEach(() => {
        vi.mocked(parseExistingComments).mockReturnValue([undefined, undefined]);
        vi.unstubAllEnvs();
      });

      it("publishes both proposals once and does not inherit approval labels without project evidence", async () => {
        await postResults({ github, context, core });

        expect(commentOrUpdate).toHaveBeenCalledTimes(1);
        const tables = parseProjectReviewTables(publishedBody());
        expect(tables.get(firstPath)?.get("dotnet")).toEqual({
          namespace: "Azure.AI.Responses",
          status: "⏳ Pending",
        });
        expect(tables.get(secondPath)?.get("dotnet")).toEqual({
          namespace: "Azure.AI.FineTuning",
          status: "⏳ Pending",
        });
        expect(publishedBody()).toContain("every project shown above");
        expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
          expect.objectContaining({ name: "package-name-approved" }),
        );
        expect(github.rest.issues.listEvents).not.toHaveBeenCalled();
      });

      it.each([
        ["spec-author", "Pending"],
        ["github-actions[bot]", "Approved"],
      ])("uses managed approval state only from the workflow bot (%s)", async (login, status) => {
        const actual = await vi.importActual<typeof import("@azure-tools/github-core/comment")>(
          "@azure-tools/github-core/comment",
        );
        vi.mocked(parseExistingComments).mockImplementationOnce(actual.parseExistingComments);
        github.rest.issues.listComments.mockResolvedValue({
          data: [
            {
              id: 1,
              user: { login, type: login === "spec-author" ? "User" : "Bot" },
              body: `${previousBody([first, second])}\n<!-- package-name-review-bot -->`,
            },
          ],
        });

        await postResults({ github, context, core });

        expect(publishedBody()).toContain(
          `**Overall:** ${status === "Approved" ? "✅" : "⏳"} ${status}`,
        );
        expect(github.rest.issues.addLabels).not.toHaveBeenCalledWith(
          expect.objectContaining({ labels: ["package-name-approved"] }),
        );
        expect(vi.mocked(commentOrUpdate).mock.lastCall?.[7]).toBe("github-actions[bot]");
      });

      it.each([
        { ...first, namespacesFound: { dotnet: "Azure.AI.Responses\n| python | forged |" } },
        { ...first, typespecPath: `${firstPath}\n<!-- package-name-project:forged -->` },
        {
          ...first,
          formatResults: [
            {
              language: "dotnet",
              namespace: "Azure.AI.Responses",
              valid: false,
              error: "\n| dotnet | `Azure.AI.Responses` | — | — | ✅ Approved | reviewer |",
            },
          ],
        },
      ])("rejects artifact text that could forge approval rows", async (unsafeProject) => {
        setArtifact([unsafeProject, second]);
        await expect(postResults({ github, context, core })).rejects.toThrow();
        expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
        expect(commentOrUpdate).not.toHaveBeenCalled();
      });

      it("keeps an existing project's approvals when a new project is added", async () => {
        vi.mocked(parseExistingComments).mockReturnValue([1, previousBody([first])]);
        await postResults({ github, context, core });
        const tables = parseProjectReviewTables(publishedBody());
        expect(tables.get(firstPath)?.get("dotnet")?.status).toContain("Approved");
        expect(tables.get(firstPath)?.get("python")?.status).toContain("Approved");
        expect(tables.get(secondPath)?.get("dotnet")?.status).toContain("Pending");
        expect(tables.get(secondPath)?.get("python")?.status).toContain("Pending");
        expect(publishedBody()).toContain("**Overall:** ⏳ Pending");
      });

      it("migrates a legacy single table without discarding unconfigured-language approval", async () => {
        const legacyBody = previousBody([first]).replace(projectReviewMarker(firstPath), "");
        vi.mocked(parseExistingComments).mockReturnValue([1, legacyBody]);
        setArtifact([first]);
        await postResults({ github, context, core });
        const table = parseProjectReviewTables(publishedBody()).get(firstPath);
        expect(table?.get("dotnet")?.status).toContain("Approved");
        expect(table?.get("python")?.status).toContain("Approved");
        expect(publishedBody()).toContain("**Overall:** ✅ Approved");
      });

      it("removes obsolete language labels without disturbing reordered approved projects", async () => {
        vi.mocked(parseExistingComments).mockReturnValue([1, previousBody([first, second])]);
        github.rest.pulls.get.mockResolvedValue({
          data: {
            labels: [{ name: "package-name-rust-pending" }],
            base: { ref: "main" },
            head: { sha: "head-sha" },
          },
        });
        setArtifact([second, first]);
        await postResults({ github, context, core });
        expect(publishedBody()).toContain("**Overall:** ✅ Approved");
        expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
          expect.objectContaining({ name: "package-name-rust-pending" }),
        );
        expect(github.rest.issues.addLabels).not.toHaveBeenCalledWith(
          expect.objectContaining({ labels: ["package-name-dotnet-pending"] }),
        );
      });

      it("resets only the renamed proposal's project, including naming alignment", async () => {
        vi.mocked(parseExistingComments).mockReturnValue([1, previousBody([first, second])]);
        setArtifact([{ ...first, namespacesFound: { dotnet: "Azure.AI.NewResponses" } }, second]);
        await postResults({ github, context, core });
        const tables = parseProjectReviewTables(publishedBody());
        expect(tables.get(firstPath)?.get("dotnet")?.status).toContain("Pending");
        expect(tables.get(firstPath)?.get("python")?.status).toContain("Pending");
        expect(tables.get(secondPath)?.get("dotnet")?.status).toContain("Approved");
        expect(tables.get(secondPath)?.get("python")?.status).toContain("Approved");
        expect(github.rest.issues.createComment).toHaveBeenCalledTimes(1);
      });

      it("does not copy a removed project's approval when returning to one table", async () => {
        vi.mocked(parseExistingComments).mockReturnValue([1, previousBody([first])]);
        setArtifact([second]);
        await postResults({ github, context, core });
        const tables = parseProjectReviewTables(publishedBody());
        expect([...tables.keys()]).toEqual([secondPath]);
        expect(tables.get(secondPath)?.get("dotnet")?.status).toContain("Pending");
        expect(publishedBody()).not.toContain("### Project:");
      });

      it("preserves the retained project's approval when another project is removed", async () => {
        vi.mocked(parseExistingComments).mockReturnValue([1, previousBody([first, second])]);
        setArtifact([second]);
        await postResults({ github, context, core });
        expect(
          parseProjectReviewTables(publishedBody()).get(secondPath)?.get("python")?.status,
        ).toContain("Approved");
        expect(publishedBody()).toContain("**Overall:** ✅ Approved");
        expect(github.rest.issues.addLabels).not.toHaveBeenCalledWith(
          expect.objectContaining({ labels: ["package-name-python-pending"] }),
        );
      });

      it("ignores stale analysis without changing labels or comments", async () => {
        github.rest.pulls.get.mockResolvedValue({
          data: { head: { sha: "new-head" }, labels: [], base: { ref: "main" } },
        });
        await postResults({ github, context, core });
        expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
        expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
        expect(commentOrUpdate).not.toHaveBeenCalled();
        expect(github.rest.issues.listComments).not.toHaveBeenCalled();
      });

      it("rejects duplicate project identities before changing review state", async () => {
        setArtifact([first, first]);
        await expect(postResults({ github, context, core })).rejects.toThrow(
          "Invalid or mixed-plane",
        );
        expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
        expect(commentOrUpdate).not.toHaveBeenCalled();
      });
    });
  });

  describe("getApprovers with unprotected planes (#46728)", () => {
    const config = createApproversConfig({
      globalApprovers: [],
      labels: {
        "package-name-go-approved": {
          "management-plane": ["mgmt-approver"],
          "data-plane": "unprotected",
        },
        "package-name-java-approved": {
          "management-plane": "unprotected",
          "data-plane": ["dp-approver"],
        },
      },
      tier1: {},
    });

    it("returns 'unprotected' for a data-plane plane opted out (no throw)", () => {
      expect(getApprovers(config, false, "go")).toBe("unprotected");
    });

    it("returns 'unprotected' for a management-plane plane opted out", () => {
      expect(getApprovers(config, true, "java")).toBe("unprotected");
    });

    it("still returns the approver list for a configured plane", () => {
      expect(getApprovers(config, false, "java")).toEqual(["dp-approver"]);
    });

    it("still throws for a language absent from config (fail-closed)", () => {
      expect(() => getApprovers(config, false, "ruby")).toThrow(/No approvers configured/);
    });
  });

  describe("parseCommentTable", () => {
    it("should extract language, package name, and pending status from table rows", () => {
      const body = [
        "## Package Name Review Required",
        "",
        "| Language | Package Name | Namespace | Format | Status | Approvers |",
        "|----------|--------------|-----------|--------|--------|----------|",
        "| java | `azure-resourcemanager-compute` | `com.azure.resourcemanager.compute` | ✅ | ⏳ Pending | approver1 |",
        "| dotnet | `Azure.ResourceManager.Compute` | `Azure.ResourceManager.Compute` | ✅ | ⏳ Pending | approver-a |",
        "",
        "<!-- package-name-review-bot -->",
      ].join("\n");

      const result = parseCommentTable(body);

      expect(result.size).toBe(2);
      expect(result.get("java")).toEqual({
        namespace: "azure-resourcemanager-compute",
        status: "⏳ Pending",
      });
      expect(result.get("dotnet")).toEqual({
        namespace: "Azure.ResourceManager.Compute",
        status: "⏳ Pending",
      });
    });

    it("should extract approved status from table rows", () => {
      const body = [
        "| Language | Package Name | Namespace | Format | Status | Approvers |",
        "|----------|--------------|-----------|--------|--------|----------|",
        "| java | `azure-resourcemanager-compute` | `com.azure.resourcemanager.compute` | ✅ | ✅ Approved by @approver1 | approver1 |",
        "| dotnet | `Azure.ResourceManager.Compute` | `Azure.ResourceManager.Compute` | ✅ | ⏳ Pending | approver-a |",
      ].join("\n");

      const result = parseCommentTable(body);

      expect(result.get("java")?.status).toBe("✅ Approved by @approver1");
      expect(result.get("dotnet")?.status).toBe("⏳ Pending");
    });

    it("should return empty map for body without table", () => {
      const result = parseCommentTable("No table here");
      expect(result.size).toBe(0);
    });

    it("should handle format warning column values", () => {
      const body =
        "| dotnet | `Azure.Compute` | `Azure.Compute` | ⚠️ Invalid | ⏳ Pending | approver3, approver4 |";

      const result = parseCommentTable(body);

      expect(result.get("dotnet")).toEqual({
        namespace: "Azure.Compute",
        status: "⏳ Pending",
      });
    });

    it("should keep first match per language when duplicate rows exist", () => {
      const body = [
        "| java | `azure-resourcemanager-compute` | `com.azure.resourcemanager.compute` | ✅ | ⏳ Pending | approver-b |",
        "| java | `azure-resourcemanager-compute-v2` | `com.azure.resourcemanager.compute.v2` | ✅ | ⏳ Pending | approver-b |",
      ].join("\n");

      const result = parseCommentTable(body);

      // First match is kept
      expect(result.get("java")).toEqual({
        namespace: "azure-resourcemanager-compute",
        status: "⏳ Pending",
      });
      expect(result.size).toBe(1);
    });
  });

  describe("selective reset logic", () => {
    /**
     * Helper that mirrors the production reset logic from post-results.js.
     * Only resets a language when:
     *  1. A previous entry exists (prev !== undefined)
     *  2. The namespace actually changed (prev.namespace !== newNs)
     *  3. The language was previously approved (has approved label)
     *
     * First-time detections (!prev) are treated as new pending, not reset.
     */
    function computeResets(
      previousTable: Map<string, { namespace: string; status: string }>,
      newNamespaces: Record<string, string>,
      existingLabels?: string[],
    ): {
      resetLanguages: string[];
      preservedApprovals: Map<string, { namespace: string; status: string }>;
    } {
      const resetLanguages: string[] = [];

      const preservedApprovals: Map<string, { namespace: string; status: string }> = new Map();
      const labels = existingLabels ?? [];
      for (const [language, newNs] of Object.entries(newNamespaces)) {
        const prev = previousTable.get(language);
        if (prev && prev.namespace !== newNs) {
          const approvedLabel = `package-name-${language}-approved`;
          if (labels.includes(approvedLabel)) {
            resetLanguages.push(language);
          }
        } else if (prev && prev.status && !prev.status.includes("Pending")) {
          preservedApprovals.set(language, prev);
        }
      }
      return { resetLanguages, preservedApprovals };
    }

    it("should reset only the language whose Package name changed and was approved", () => {
      const previousTable = new Map([
        [
          "java",
          { namespace: "com.azure.resourcemanager.compute", status: "✅ Approved by @approver1" },
        ],
        [
          "dotnet",
          { namespace: "Azure.ResourceManager.Compute", status: "✅ Approved by @approver2" },
        ],
      ]);

      const newNamespaces = {
        java: "com.azure.resourcemanager.network", // changed
        dotnet: "Azure.ResourceManager.Compute", // unchanged
      };

      const existingLabels = ["package-name-java-approved", "package-name-dotnet-approved"];
      const { resetLanguages, preservedApprovals } = computeResets(
        previousTable,
        newNamespaces,
        existingLabels,
      );

      expect(resetLanguages).toEqual(["java"]);
      expect(preservedApprovals.size).toBe(1);
      expect(preservedApprovals.get("dotnet")?.status).toBe("✅ Approved by @approver2");
    });

    it("should not reset a changed namespace if it was not previously approved", () => {
      const previousTable = new Map([
        ["java", { namespace: "com.azure.resourcemanager.compute", status: "⏳ Pending" }],
        [
          "dotnet",
          { namespace: "Azure.ResourceManager.Compute", status: "✅ Approved by @approver2" },
        ],
      ]);

      const newNamespaces = {
        java: "com.azure.resourcemanager.network", // changed but was pending, not approved
        dotnet: "Azure.ResourceManager.Compute", // unchanged
      };

      const existingLabels = ["package-name-dotnet-approved"]; // java has no approved label
      const { resetLanguages, preservedApprovals } = computeResets(
        previousTable,
        newNamespaces,
        existingLabels,
      );

      expect(resetLanguages).toEqual([]);
      expect(preservedApprovals.size).toBe(1);
      expect(preservedApprovals.get("dotnet")?.status).toBe("✅ Approved by @approver2");
    });

    it("should not reset new languages not in previous comment (first detection)", () => {
      const previousTable = new Map([
        [
          "java",
          { namespace: "com.azure.resourcemanager.compute", status: "✅ Approved by @approver1" },
        ],
      ]);

      const newNamespaces = {
        java: "com.azure.resourcemanager.compute",
        python: "azure-mgmt-compute", // new language, no previous entry
      };

      const existingLabels = ["package-name-java-approved"];
      const { resetLanguages, preservedApprovals } = computeResets(
        previousTable,
        newNamespaces,
        existingLabels,
      );

      // python is new (no prev), should NOT be reset
      expect(resetLanguages).toEqual([]);
      expect(preservedApprovals.get("java")?.status).toBe("✅ Approved by @approver1");
    });

    it("should not reset any when no previous comment exists (first run)", () => {
      const previousTable: Map<string, { namespace: string; status: string }> = new Map(); // empty - first run

      const newNamespaces = {
        java: "com.azure.resourcemanager.compute",
        dotnet: "Azure.ResourceManager.Compute",
      };

      const { resetLanguages } = computeResets(previousTable, newNamespaces, []);

      // First detection: everything is new pending, nothing to reset
      expect(resetLanguages).toEqual([]);
    });

    it("should not reset any when all namespaces unchanged", () => {
      const previousTable = new Map([
        [
          "java",
          { namespace: "com.azure.resourcemanager.compute", status: "✅ Approved by @approver1" },
        ],
        [
          "dotnet",
          { namespace: "Azure.ResourceManager.Compute", status: "✅ Approved by @approver2" },
        ],
      ]);

      const newNamespaces = {
        java: "com.azure.resourcemanager.compute",
        dotnet: "Azure.ResourceManager.Compute",
      };

      const existingLabels = ["package-name-java-approved", "package-name-dotnet-approved"];
      const { resetLanguages, preservedApprovals } = computeResets(
        previousTable,
        newNamespaces,
        existingLabels,
      );

      expect(resetLanguages).toEqual([]);
      expect(preservedApprovals.size).toBe(2);
    });

    it("should only reset the single changed language when multiple exist", () => {
      const previousTable = new Map([
        [
          "java",
          { namespace: "com.azure.resourcemanager.compute", status: "✅ Approved by @approver1" },
        ],
        [
          "dotnet",
          { namespace: "Azure.ResourceManager.Compute", status: "✅ Approved by @approver2" },
        ],
        ["python", { namespace: "azure-mgmt-compute", status: "✅ Approved by @approver3" }],
        ["typescript", { namespace: "@azure/arm-compute", status: "✅ Approved by @approver4" }],
      ]);

      const newNamespaces = {
        java: "com.azure.resourcemanager.compute",
        dotnet: "Azure.ResourceManager.Compute",
        python: "azure-mgmt-compute",
        typescript: "@azure/arm-compute-2", // only TS changed
      };

      const existingLabels = [
        "package-name-java-approved",
        "package-name-dotnet-approved",
        "package-name-python-approved",
        "package-name-typescript-approved",
      ];
      const { resetLanguages, preservedApprovals } = computeResets(
        previousTable,
        newNamespaces,
        existingLabels,
      );

      expect(resetLanguages).toEqual(["typescript"]);
      expect(preservedApprovals.size).toBe(3);
    });
  });

  describe("comment body generation", () => {
    const options: Parameters<typeof buildCommentBody>[0] = {
      approversConfig: {
        "data-plane": { java: ["java-approver"], dotnet: ["dotnet-approver"] },
        "management-plane": { all: ["mgmt-approver"] },
        unprotected: { "data-plane": ["python"] },
      },
      namespacesFound: { java: "azure-messaging-example" },
      namespaces: { java: "com.azure.messaging.example" },
      allConfiguredPackageNames: { dotnet: "Azure.Messaging.Example" },
      allConfiguredNamespaces: { dotnet: "Azure.Messaging.Example" },
      formatResults: [{ language: "java", namespace: "com.azure.messaging.example", valid: true }],
      isMgmt: false,
      baseRef: "main",
      allLanguages: ["java", "dotnet", "python"],
    };

    it("renders guidance and references around changed, unchanged and missing package names", () => {
      expect(buildCommentBody(options)).toMatchInlineSnapshot(`
        "## Package Name Review Required

        **Plane:** Data Plane

        | Language | Package Name | Namespace | Format | Status | Approvers |
        |----------|--------------|-----------|--------|--------|----------|
        | java | \`azure-messaging-example\` | \`com.azure.messaging.example\` | ✅ | ⏳ Pending | @java-approver |
        | dotnet | \`Azure.Messaging.Example\` | \`Azure.Messaging.Example\` | — | ⏳ Pending _(unchanged)_ | @dotnet-approver |
        | python | _(not yet configured)_ | — | — | ⏳ Pending | _anyone_ |

        **How to approve:**
        - Per language: apply \`package-name-<language>-approved\` label
        - All at once: apply \`package-name-approved-all\` label (shortcut for mgmt plane)

        Merge is blocked until all languages are approved.

        _Approver list: [.github/protected-labels.yml](../blob/main/.github/protected-labels.yml)_
        _Process: [.github/workflows/src/package-name-approval/PACKAGE-NAME-REVIEW-PROCESS.md](../blob/main/.github/workflows/src/package-name-approval/PACKAGE-NAME-REVIEW-PROCESS.md)_
        _Package names extracted via tsp compile with typespec-metadata emitter_"
      `);
    });

    it("separates format issues and reset warnings without changing multiline diagnostics", () => {
      expect(
        buildCommentBody({
          ...options,
          isMgmt: true,
          baseRef: "release/example",
          formatResults: [
            {
              language: "java",
              namespace: "com.azure.messaging.example",
              valid: false,
              error: "Invalid package name.\n    Preserve this indentation.",
            },
          ],
          resetLanguages: ["java"],
          preservedApprovals: new Map([
            ["java", { namespace: "azure-messaging-example", status: "✅ Approved by @reviewer" }],
          ]),
        }),
      ).toMatchInlineSnapshot(`
        "## Package Name Review Required

        **Plane:** Management Plane

        | Language | Package Name | Namespace | Format | Status | Approvers |
        |----------|--------------|-----------|--------|--------|----------|
        | java | \`azure-messaging-example\` | \`com.azure.messaging.example\` | ⚠️ Invalid | ✅ Approved by @reviewer | @mgmt-approver |
        | dotnet | \`Azure.Messaging.Example\` | \`Azure.Messaging.Example\` | — | ⏳ Pending _(unchanged)_ | @mgmt-approver |
        | python | _(not yet configured)_ | — | — | ⏳ Pending | @mgmt-approver |

        > **⚠️ Format issues detected:**
        > - **java:** Invalid package name.
            Preserve this indentation.
        >
        > _Format validation does not block approval but should be reviewed._

        **How to approve:**
        - Per language: apply \`package-name-<language>-approved\` label
        - All at once: apply \`package-name-approved-all\` label (shortcut for mgmt plane)

        Merge is blocked until all languages are approved.

        > ⚠️ **Package name changed** -- approvals for java have been reset.

        _Approver list: [.github/protected-labels.yml](../blob/release/example/.github/protected-labels.yml)_
        _Process: [.github/workflows/src/package-name-approval/PACKAGE-NAME-REVIEW-PROCESS.md](../blob/release/example/.github/workflows/src/package-name-approval/PACKAGE-NAME-REVIEW-PROCESS.md)_
        _Package names extracted via tsp compile with typespec-metadata emitter_"
      `);
    });

    it("should generate a 6-column table that matches validate-approval regex", () => {
      const body = [
        "## Package Name Review Required",
        "",
        "**Plane:** Data Plane",
        "",
        "| Language | Package Name | Namespace | Format | Status | Approvers |",
        "|----------|--------------|-----------|--------|--------|----------|",
        "| java | `azure-messaging-eventgrid` | `com.azure.messaging.eventgrid` | — | ⏳ Pending | approver1 |",
      ].join("\n");

      const rowRegex = new RegExp(
        `(\\| java[^|]*\\|[^|]+\\|[^|]+\\|[^|]+\\|) ⏳ Pending (\\|)`,
        "gi",
      );
      expect(rowRegex.test(body)).toBe(true);
    });

    it("should approve rows with the validate-approval regex pattern", () => {
      const body = [
        "| java | `azure-resourcemanager-compute` | `com.azure.resourcemanager.compute` | ✅ | ⏳ Pending | approver-b |",
        "| dotnet | `Azure.ResourceManager.Compute` | `Azure.ResourceManager.Compute` | ✅ | ⏳ Pending | approver-a |",
      ].join("\n");

      const rowRegex = new RegExp(
        `(\\| java[^|]*\\|[^|]+\\|[^|]+\\|[^|]+\\|) ⏳ Pending (\\|)`,
        "gi",
      );
      const replaced = body.replace(rowRegex, "$1 ✅ Approved by @approver-b $2");

      expect(replaced).toContain("Approved by @approver-b");
      // dotnet row should not be affected
      expect(replaced).toContain("| dotnet | `Azure.ResourceManager.Compute`");
    });

    it("should include specific language names in reset warning", () => {
      const resetLanguages = ["java", "python"];
      const warning = `> ⚠️ **Package name changed** -- approvals for ${resetLanguages.join(", ")} have been reset.\n`;

      expect(warning).toContain("java, python");
      expect(warning).not.toContain("affected languages");
    });

    it("should preserve approved status for unchanged languages in comment", () => {
      const preservedApprovals = new Map([
        [
          "dotnet",
          { namespace: "Azure.ResourceManager.Compute", status: "✅ Approved by @approver2" },
        ],
      ]);

      const preserved = preservedApprovals.get("dotnet");
      const status = preserved?.status ?? "⏳ Pending";

      expect(status).toBe("✅ Approved by @approver2");
    });
  });

  describe("label skip logic", () => {
    it("should not add pending when language already approved", () => {
      const existingLabels = ["package-name-java-approved", "package-name-review-required"];
      const languages = ["java", "dotnet"];
      const labelsToAdd = new Set(["package-name-review-required"]);

      for (const language of languages) {
        const approvedLabel = `package-name-${language}-approved`;
        if (!existingLabels.includes(approvedLabel)) {
          labelsToAdd.add(`package-name-${language}-pending`);
        }
      }

      expect(labelsToAdd.has("package-name-java-pending")).toBe(false);
      expect(labelsToAdd.has("package-name-dotnet-pending")).toBe(true);
    });

    it("should remove package-name-review-required when all approved", () => {
      const existingLabels = [
        "package-name-java-approved",
        "package-name-dotnet-approved",
        "package-name-review-required",
      ];
      const languages = ["java", "dotnet"];
      const labelsToAdd = new Set(["package-name-review-required"]);

      for (const language of languages) {
        const approvedLabel = `package-name-${language}-approved`;
        if (!existingLabels.includes(approvedLabel)) {
          labelsToAdd.add(`package-name-${language}-pending`);
        }
      }

      const allApproved = languages.every((lang) =>
        existingLabels.includes(`package-name-${lang}-approved`),
      );
      if (allApproved && languages.length > 0) {
        labelsToAdd.delete("package-name-review-required");
      }

      expect(labelsToAdd.has("package-name-review-required")).toBe(false);
    });

    it("should keep package-name-review-required for empty languages (vacuous every)", () => {
      const languages: string[] = [];
      const labelsToAdd = new Set(["package-name-review-required"]);

      const allApproved = languages.every(() => false);
      if (allApproved && languages.length > 0) {
        labelsToAdd.delete("package-name-review-required");
      }

      expect(labelsToAdd.has("package-name-review-required")).toBe(true);
    });
  });

  describe("three-state Tier 1 rendering", () => {
    it("should parse unchanged status from table rows", () => {
      const body = [
        "| Language | Package Name | Namespace | Format | Status | Approvers |",
        "|----------|--------------|-----------|--------|--------|----------|",
        "| dotnet | `Azure.Messaging.EventGrid` | `Azure.Messaging.EventGrid` | — | ⏳ Pending _(unchanged)_ | @approver1 |",
        "| java | `azure-messaging-eventgrid` | `com.azure.messaging.eventgrid` | — | ⏳ Pending | @approver2 |",
        "| python | _(not yet configured)_ | — | — | ⏳ Pending | @approver3 |",
      ].join("\n");

      const result = parseCommentTable(body);

      // parseCommentTable only matches rows with backtick-wrapped package names
      // "not yet configured" rows are not parseable (by design — they have no name to track)
      expect(result.get("dotnet")?.status).toBe("⏳ Pending _(unchanged)_");
      expect(result.get("java")?.status).toBe("⏳ Pending");
      expect(result.has("python")).toBe(false);
    });

    it("structural table update should approve unchanged and pending status rows", () => {
      const body = [
        "| dotnet | `Azure.Messaging.EventGrid` | `Azure.Messaging.EventGrid` | — | ⏳ Pending _(unchanged)_ | @approver1 |",
        "| java | `azure-messaging-eventgrid` | `com.azure.messaging.eventgrid` | — | ⏳ Pending | @approver2 |",
      ].join("\n");

      // Simulate structural table update (same logic as validate-approval.js)
      const lines = body.split("\n");
      const langsToUpdate = new Set(["dotnet", "java"]);
      for (let i = 0; i < lines.length; i++) {
        const cells = lines[i].split("|");
        if (cells.length < 7) continue;
        const langCell = cells[1].trim().toLowerCase();
        const statusCell = cells[5];
        if (!statusCell || statusCell.includes("Approved")) continue;
        if (langsToUpdate.has(langCell)) {
          cells[5] = " ✅ Approved by @architect ";
          lines[i] = cells.join("|");
        }
      }
      const result = lines.join("\n");

      expect(result).toContain("✅ Approved by @architect");
      expect(result).not.toContain("⏳ Pending");
    });

    it("structural table update should not modify already approved rows", () => {
      const body =
        "| dotnet | `Azure.Foo` | `Azure.Foo` | — | ✅ Approved by @someone | @approver1 |";

      const lines = body.split("\n");
      for (let i = 0; i < lines.length; i++) {
        const cells = lines[i].split("|");
        if (cells.length < 7) continue;
        const statusCell = cells[5];
        if (!statusCell || statusCell.includes("Approved")) continue;
        cells[5] = " ✅ Approved by @other ";
        lines[i] = cells.join("|");
      }
      const result = lines.join("\n");

      // Should remain unchanged — already approved
      expect(result).toContain("Approved by @someone");
      expect(result).not.toContain("Approved by @other");
    });
  });

  describe("stale Mgmt label reconciliation (#46785)", () => {
    it("removes Mgmt when the PR is no longer management-plane", () => {
      // A push removed the management tspconfig, so detection reports isMgmt=false,
      // but the add-only label is still on the PR from a previous run.
      expect(shouldRemoveStaleMgmtLabel(false, ["Mgmt", "data-plane"])).toBe(true);
    });

    it("keeps Mgmt when the PR is still management-plane", () => {
      expect(shouldRemoveStaleMgmtLabel(true, ["Mgmt"])).toBe(false);
    });

    it("keeps Mgmt on a genuinely mixed PR (isMgmt stays true)", () => {
      // Mixed PRs set both isMgmt and isDataPlane; isMgmt true means we do not remove it.
      expect(shouldRemoveStaleMgmtLabel(true, ["Mgmt", "data-plane"])).toBe(false);
    });

    it("is a no-op when Mgmt is not present", () => {
      expect(shouldRemoveStaleMgmtLabel(false, ["data-plane"])).toBe(false);
    });
  });

  describe("resolveResetApprovers (#46786)", () => {
    const labeled = (labelName: string, login: string) => ({
      event: "labeled",
      label: { name: labelName },
      actor: { login },
    });

    it("returns [] when there are no reset languages", async () => {
      const github = createMockGithub();
      const approvers = await resolveResetApprovers(github, "Azure", "repo", 1, []);
      expect(approvers).toEqual([]);
      expect(github.rest.issues.listEvents).not.toHaveBeenCalled();
    });

    it("resolves the approver login for each reset language from labeled events", async () => {
      const github = createMockGithub();
      github.rest.issues.listEvents.mockResolvedValue({
        data: [
          labeled("package-name-go-approved", "alice"),
          labeled("package-name-python-approved", "bob"),
        ],
      });
      const approvers = await resolveResetApprovers(github, "Azure", "repo", 1, ["go", "python"]);
      expect(approvers.sort()).toEqual(["alice", "bob"]);
    });

    it("keeps only the latest approver per label", async () => {
      const github = createMockGithub();
      github.rest.issues.listEvents.mockResolvedValue({
        data: [
          labeled("package-name-go-approved", "alice"),
          labeled("package-name-go-approved", "carol"),
        ],
      });
      const approvers = await resolveResetApprovers(github, "Azure", "repo", 1, ["go"]);
      expect(approvers).toEqual(["carol"]);
    });

    it("de-duplicates the same approver across labels", async () => {
      const github = createMockGithub();
      github.rest.issues.listEvents.mockResolvedValue({
        data: [
          labeled("package-name-go-approved", "alice"),
          labeled("package-name-python-approved", "alice"),
        ],
      });
      const approvers = await resolveResetApprovers(github, "Azure", "repo", 1, ["go", "python"]);
      expect(approvers).toEqual(["alice"]);
    });

    it("excludes trusted bots and ignores non-reset labels", async () => {
      const github = createMockGithub();
      github.rest.issues.listEvents.mockResolvedValue({
        data: [
          labeled("package-name-go-approved", "github-actions[bot]"),
          labeled("package-name-java-approved", "dave"),
        ],
      });
      const approvers = await resolveResetApprovers(github, "Azure", "repo", 1, ["go"]);
      expect(approvers).toEqual([]);
    });
  });
});
