import { unlink } from "node:fs/promises";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import postResults, {
  buildProjectReviewSection,
  getApprovers,
  resolveResetApprovers,
} from "../../src/package-name-approval/post-results.ts";
import {
  createApproversConfig,
  loadApproversConfig,
} from "../../src/package-name-approval/approvers.ts";
import { execFile } from "../../../shared/src/exec.ts";
import {
  commentOrUpdate,
  parseExistingComments,
  type IssueComment,
} from "@azure-tools/github-core/comment";
import {
  parseProjectReviewTables,
  projectReviewMarker,
  type ProjectNamespaceResult,
  ANALYSIS_REQUIRED_MARKER,
} from "../../src/package-name-approval/project-reviews.ts";
import statusCheck from "../../src/package-name-approval/status-check.ts";
import { extractInputs } from "@azure-tools/github-core/context";
import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";

vi.mock("node:fs/promises", () => ({
  writeFile: vi.fn(),
  unlink: vi.fn(),
}));
vi.mock("../../../shared/src/exec.ts", () => ({ execFile: vi.fn() }));
vi.mock("@azure-tools/github-core/comment", async (importOriginal) => ({
  ...(await importOriginal<typeof import("@azure-tools/github-core/comment")>()),
  commentOrUpdate: vi.fn(),
  parseExistingComments: vi.fn(),
}));
vi.mock("@azure-tools/github-core/context", () => ({ extractInputs: vi.fn() }));
vi.mock("../../src/package-name-approval/approvers.ts", async (importOriginal) => ({
  ...(await importOriginal<typeof import("../../src/package-name-approval/approvers.ts")>()),
  loadApproversConfig: vi.fn(),
}));

describe("post-results", () => {
  describe("project review publication", () => {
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
        stdout: JSON.stringify({ projects, prNumber: 42 }),
        stderr: "",
      });
    };
    const publishedBody = () => {
      const body = vi.mocked(commentOrUpdate).mock.lastCall?.[5];
      if (typeof body !== "string") throw new Error("Expected a published review comment");
      return body;
    };
    const expectNoReviewMutations = () => {
      expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
      expect(commentOrUpdate).not.toHaveBeenCalled();
      expect(github.rest.issues.listComments).not.toHaveBeenCalled();
      expect(loadApproversConfig).not.toHaveBeenCalled();
    };

    beforeEach(() => {
      vi.clearAllMocks();
      vi.stubEnv("RUNNER_TEMP", process.cwd());
      github = createMockGithub();
      context = createMockContext();
      context.payload = { workflow_run: { conclusion: "success" } };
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
        "management-plane": { all: ["reviewer"] },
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
      vi.mocked(parseExistingComments).mockReset().mockReturnValue([undefined, undefined]);
      vi.mocked(unlink).mockResolvedValue(undefined);
      setArtifact([first, second]);
    });

    afterEach(() => vi.unstubAllEnvs());

    it.each([[first], [first, second]])(
      "uses the same publication path for project %j",
      async (...projects) => {
        setArtifact(projects);
        await postResults({ github, context, core });

        expect(commentOrUpdate).toHaveBeenCalledTimes(1);
        const tables = parseProjectReviewTables(publishedBody());
        expect([...tables.keys()]).toEqual(projects.map((project) => project.typespecPath));
        for (const project of projects) {
          expect(tables.get(project.typespecPath)?.get("dotnet")).toEqual({
            namespace: project.namespacesFound.dotnet,
            status: "⏳ Pending",
          });
        }
        expect(publishedBody().includes("### Project:")).toBe(projects.length > 1);
        expect(publishedBody()).not.toContain("**Overall:**");
        expect(publishedBody().match(/\*\*Plane:\*\*/g)).toHaveLength(1);
        expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
          expect.objectContaining({ name: "package-name-approved" }),
        );
        expect(github.rest.issues.listEvents).not.toHaveBeenCalled();
      },
    );

    it.each([1, 2])("renders the complete %i-project comment", async (count) => {
      const languages = ["dotnet", "java", "python", "typescript"];
      vi.mocked(loadApproversConfig).mockResolvedValue({
        "data-plane": Object.fromEntries(languages.map((language) => [language, ["reviewer"]])),
        tier1: { "data-plane": languages },
      });
      const responses = {
        ...first,
        typespecPath: "specification/example/data-plane/Responses",
        namespaces: { dotnet: "Azure.AI.Responses" },
      };
      const fineTuning = {
        ...second,
        typespecPath: "specification/example/data-plane/FineTuning",
        namespacesFound: {
          dotnet: "Azure.AI.FineTuning",
          java: "com.azure:azure-ai-finetuning",
          python: "azure-ai-finetuning",
          typescript: "@azure/ai-finetuning",
        },
        namespaces: {
          dotnet: "Azure.AI.FineTuning",
          java: "com.azure.ai.finetuning",
          python: "azure.ai.finetuning",
          typescript: "@azure/ai-finetuning",
        },
      };
      setArtifact(count === 1 ? [fineTuning] : [responses, fineTuning]);

      await postResults({ github, context, core });

      expect(publishedBody()).toMatchSnapshot();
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

      expect(
        parseProjectReviewTables(publishedBody()).get(firstPath)?.get("dotnet")?.status,
      ).toContain(status);
      expect(vi.mocked(commentOrUpdate).mock.lastCall?.[7]).toBe("github-actions[bot]");
    });

    it.each([
      {},
      { typespecPath: firstPath, typespecPaths: [firstPath] },
      { typespecPath: null, typespecPaths: [firstPath, secondPath] },
    ])("requires fresh analysis for a flat artifact with path metadata %j", async (paths) => {
      vi.mocked(execFile).mockResolvedValue({
        stdout: JSON.stringify({
          namespacesFound: first.namespacesFound,
          isMgmt: false,
          isDataPlane: true,
          ...paths,
          prNumber: 42,
        }),
        stderr: "",
      });

      await expect(postResults({ github, context, core })).rejects.toThrow("Update the PR branch");

      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ sha: "head-sha", state: "pending" }),
      );
      expect(publishedBody()).toContain(ANALYSIS_REQUIRED_MARKER);
      expect(github.rest.issues.addLabels).toHaveBeenCalledWith(
        expect.objectContaining({ labels: ["package-name-review-required"] }),
      );
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
      expect(loadApproversConfig).not.toHaveBeenCalled();
    });

    it.each([
      "",
      "{",
      JSON.stringify({ projects: [], prNumber: 42 }),
      JSON.stringify({ projects: [first], prNumber: 99 }),
      JSON.stringify({ projects: [first, first], prNumber: 42 }),
      JSON.stringify({
        projects: [first, { ...second, isMgmt: true, isDataPlane: false }],
        prNumber: 42,
      }),
    ])("keeps malformed or mismatched results pending (%s)", async (stdout) => {
      vi.mocked(execFile).mockResolvedValue({ stdout, stderr: "" });
      await expect(postResults({ github, context, core })).rejects.toThrow("Invalid or outdated");
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: "pending" }),
      );
      expect(publishedBody()).toContain(ANALYSIS_REQUIRED_MARKER);
      expect(github.rest.issues.addLabels).toHaveBeenCalledWith(
        expect.objectContaining({ labels: ["package-name-review-required"] }),
      );
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
      expect(loadApproversConfig).not.toHaveBeenCalled();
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
      expect(publishedBody()).toContain(ANALYSIS_REQUIRED_MARKER);
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
      expect(loadApproversConfig).not.toHaveBeenCalled();
    });

    it("keeps rejected legacy analysis blocked through label events until fresh analysis", async () => {
      const actual = await vi.importActual<typeof import("@azure-tools/github-core/comment")>(
        "@azure-tools/github-core/comment",
      );
      vi.mocked(parseExistingComments).mockImplementation(actual.parseExistingComments);
      vi.mocked(commentOrUpdate)
        .mockImplementationOnce(actual.commentOrUpdate)
        .mockImplementationOnce(actual.commentOrUpdate);
      const comments: IssueComment[] = [
        {
          id: 1,
          user: { login: "github-actions[bot]" },
          body: "| dotnet | `Azure.AI.FineTuning` | — | — | ✅ Approved | reviewer |\n<!-- package-name-review-bot -->",
        },
      ];
      github.rest.issues.listComments.mockResolvedValue({ data: comments });
      github.rest.issues.updateComment.mockImplementation(({ body }: { body: string }) => {
        comments[0].body = body;
        return Promise.resolve();
      });
      vi.mocked(execFile).mockResolvedValue({
        stdout: JSON.stringify({ ...first, prNumber: 42 }),
        stderr: "",
      });

      await expect(postResults({ github, context, core })).rejects.toThrow("Invalid or outdated");
      expect(comments[0].body).toContain(ANALYSIS_REQUIRED_MARKER);
      // The live PR fixture still has only old approved labels, not review-required.
      context.eventName = "pull_request_target";
      github.rest.repos.createCommitStatus.mockClear();
      await statusCheck({ github, context, core });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
        expect.objectContaining({ state: "pending", sha: "head-sha" }),
      );

      setArtifact([first, second]);
      github.rest.issues.listComments.mockClear();
      await postResults({ github, context, core });
      expect(comments[0].body).not.toContain(ANALYSIS_REQUIRED_MARKER);
      const tables = parseProjectReviewTables(comments[0].body ?? "");
      expect(tables.get(firstPath)?.get("dotnet")?.status).toContain("Pending");
      expect(tables.get(secondPath)?.get("dotnet")?.status).toContain("Pending");
      expect(github.rest.issues.listComments).toHaveBeenCalledTimes(1);
    });

    it("keeps an existing project's approvals when a new project is added", async () => {
      vi.mocked(parseExistingComments).mockReturnValue([1, previousBody([first])]);
      await postResults({ github, context, core });
      const tables = parseProjectReviewTables(publishedBody());
      expect(tables.get(firstPath)?.get("dotnet")?.status).toContain("Approved");
      expect(tables.get(firstPath)?.get("python")?.status).toContain("Approved");
      expect(tables.get(secondPath)?.get("dotnet")?.status).toContain("Pending");
      expect(tables.get(secondPath)?.get("python")?.status).toContain("Pending");
      expect(github.rest.issues.addLabels).toHaveBeenCalledWith(
        expect.objectContaining({ labels: ["package-name-dotnet-pending"] }),
      );
    });

    it("requires fresh approval when an old comment cannot identify its project", async () => {
      vi.mocked(parseExistingComments).mockReturnValue([
        1,
        previousBody([first]).replace(projectReviewMarker(firstPath), ""),
      ]);
      setArtifact([first]);
      await postResults({ github, context, core });
      const table = parseProjectReviewTables(publishedBody()).get(firstPath);
      expect(table?.get("dotnet")?.status).toContain("Pending");
      expect(table?.get("python")?.status).toContain("Pending");
      expect(core.info).toHaveBeenCalledWith(expect.stringContaining("no project identifiers"));
      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-approved" }),
      );
    });

    it("removes obsolete labels without disturbing reordered approved projects", async () => {
      vi.mocked(parseExistingComments).mockReturnValue([1, previousBody([first, second])]);
      github.rest.pulls.get.mockResolvedValue({
        data: {
          labels: [{ name: "package-name-rust-pending" }, { name: "Mgmt" }],
          base: { ref: "main" },
          head: { sha: "head-sha" },
        },
      });
      setArtifact([second, first]);
      await postResults({ github, context, core });
      expect(github.rest.issues.addLabels).toHaveBeenCalledWith(
        expect.objectContaining({ labels: ["package-name-approved"] }),
      );
      for (const name of ["package-name-rust-pending", "Mgmt"]) {
        expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
          expect.objectContaining({ name }),
        );
      }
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
    });

    it("preserves the retained project's approval when another project is removed", async () => {
      vi.mocked(parseExistingComments).mockReturnValue([1, previousBody([first, second])]);
      setArtifact([second]);
      await postResults({ github, context, core });
      expect(
        parseProjectReviewTables(publishedBody()).get(secondPath)?.get("python")?.status,
      ).toContain("Approved");
      expect(github.rest.issues.addLabels).not.toHaveBeenCalledWith(
        expect.objectContaining({ labels: ["package-name-python-pending"] }),
      );
    });

    it("ignores stale analysis before parsing old artifacts or changing review state", async () => {
      vi.mocked(execFile).mockResolvedValue({ stdout: "{}", stderr: "" });
      github.rest.pulls.get.mockResolvedValue({
        data: { head: { sha: "new-head" }, labels: [], base: { ref: "main" } },
      });
      await postResults({ github, context, core });
      expectNoReviewMutations();
      expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
    });

    it("does not clear review state when failed analysis has no artifact", async () => {
      context.payload = { workflow_run: { conclusion: "failure" } };
      github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({ data: { artifacts: [] } });
      await postResults({ github, context, core });
      expectNoReviewMutations();
      expect(github.rest.pulls.get).not.toHaveBeenCalled();
      expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
    });

    it("clears stale review labels after successful analysis finds no proposals", async () => {
      const actual = await vi.importActual<typeof import("@azure-tools/github-core/comment")>(
        "@azure-tools/github-core/comment",
      );
      vi.mocked(parseExistingComments).mockImplementation(actual.parseExistingComments);
      github.rest.issues.listComments.mockResolvedValue({
        data: [
          {
            id: 3,
            user: { login: "other-bot[bot]", type: "Bot" },
            body: `${ANALYSIS_REQUIRED_MARKER}\n<!-- package-name-review-bot -->`,
          },
          {
            id: 4,
            user: { login: "github-actions[bot]", type: "Bot" },
            body: `${ANALYSIS_REQUIRED_MARKER}\n<!-- package-name-review-bot -->`,
          },
        ],
      });
      github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({ data: { artifacts: [] } });
      github.rest.pulls.get.mockResolvedValue({
        data: {
          labels: [{ name: "package-name-review-required" }, { name: "Mgmt" }],
          head: { sha: "head-sha" },
        },
      });
      await postResults({ github, context, core });
      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-review-required" }),
      );
      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "Mgmt" }),
      );
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: "success" }),
      );
      expect(github.rest.issues.deleteComment).toHaveBeenCalledExactlyOnceWith(
        expect.objectContaining({ comment_id: 4 }),
      );
      expect(loadApproversConfig).not.toHaveBeenCalled();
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

    it("returns 'unprotected' for a data-plane plane opted out", () => {
      expect(getApprovers(config, false, "go")).toBe("unprotected");
    });
    it("returns 'unprotected' for a management-plane plane opted out", () => {
      expect(getApprovers(config, true, "java")).toBe("unprotected");
    });
    it("returns the approver list for a configured plane", () => {
      expect(getApprovers(config, false, "java")).toEqual(["dp-approver"]);
    });
    it("throws for a language absent from config", () => {
      expect(() => getApprovers(config, false, "ruby")).toThrow(/No approvers configured/);
    });
  });

  describe("project table rendering", () => {
    const options: Parameters<typeof buildProjectReviewSection>[0] = {
      approversConfig: {
        "data-plane": { java: ["java-approver"], dotnet: ["dotnet-approver"] },
        "management-plane": { all: ["mgmt-approver"] },
        unprotected: { "data-plane": ["python"] },
      },
      projectPath: "specification/example/Example",
      namespacesFound: { java: "azure-messaging-example" },
      namespaces: { java: "com.azure.messaging.example" },
      allConfiguredPackageNames: { dotnet: "Azure.Messaging.Example" },
      allConfiguredNamespaces: { dotnet: "Azure.Messaging.Example" },
      formatResults: [{ language: "java", namespace: "com.azure.messaging.example", valid: true }],
      isMgmt: false,
      allLanguages: ["java", "dotnet", "python"],
    };

    it("renders configured, unchanged and unconfigured language rows", () => {
      const body = buildProjectReviewSection(options);
      expect(body).toContain(projectReviewMarker(options.projectPath));
      expect(body).toContain(
        "| java | `azure-messaging-example` | `com.azure.messaging.example` | ✅ | ⏳ Pending | @java-approver |",
      );
      expect(body).toContain(
        "| dotnet | `Azure.Messaging.Example` | `Azure.Messaging.Example` | — | ⏳ Pending _(unchanged)_ | @dotnet-approver |",
      );
      expect(body).toContain("| python | _(not yet configured)_ | — | — | ⏳ Pending | _anyone_ |");
    });

    it("retains project approvals and renders format issues and reset warnings", () => {
      const body = buildProjectReviewSection({
        ...options,
        isMgmt: true,
        formatResults: [
          {
            language: "java",
            namespace: "azure-messaging-example",
            valid: false,
            error: "Invalid package name",
          },
        ],
        resetLanguages: ["java"],
        preservedApprovals: new Map([
          ["java", { namespace: "azure-messaging-example", status: "✅ Approved by reviewer" }],
        ]),
      });
      expect(body).toContain("⚠️ Invalid | ✅ Approved by reviewer | @mgmt-approver |");
      expect(body).toContain("> - **java:** Invalid package name");
      expect(body).toContain("approvals for java have been reset");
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
      expect(await resolveResetApprovers(github, "Azure", "repo", 1, [])).toEqual([]);
      expect(github.rest.issues.listEvents).not.toHaveBeenCalled();
    });
    it("resolves the approver login for each reset language", async () => {
      const github = createMockGithub();
      github.rest.issues.listEvents.mockResolvedValue({
        data: [
          labeled("package-name-go-approved", "alice"),
          labeled("package-name-python-approved", "bob"),
        ],
      });
      expect(
        (await resolveResetApprovers(github, "Azure", "repo", 1, ["go", "python"])).sort(),
      ).toEqual(["alice", "bob"]);
    });
    it("keeps only the latest approver per label", async () => {
      const github = createMockGithub();
      github.rest.issues.listEvents.mockResolvedValue({
        data: [
          labeled("package-name-go-approved", "alice"),
          labeled("package-name-go-approved", "carol"),
        ],
      });
      expect(await resolveResetApprovers(github, "Azure", "repo", 1, ["go"])).toEqual(["carol"]);
    });
    it("de-duplicates the same approver across labels", async () => {
      const github = createMockGithub();
      github.rest.issues.listEvents.mockResolvedValue({
        data: [
          labeled("package-name-go-approved", "alice"),
          labeled("package-name-python-approved", "alice"),
        ],
      });
      expect(await resolveResetApprovers(github, "Azure", "repo", 1, ["go", "python"])).toEqual([
        "alice",
      ]);
    });
    it("excludes trusted bots and ignores non-reset labels", async () => {
      const github = createMockGithub();
      github.rest.issues.listEvents.mockResolvedValue({
        data: [
          labeled("package-name-go-approved", "github-actions[bot]"),
          labeled("package-name-java-approved", "dave"),
        ],
      });
      expect(await resolveResetApprovers(github, "Azure", "repo", 1, ["go"])).toEqual([]);
    });
  });
});
