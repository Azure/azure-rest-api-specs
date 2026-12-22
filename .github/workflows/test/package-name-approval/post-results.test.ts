import { beforeEach, describe, expect, it, vi } from "vitest";
import {
  buildProjectReviewSection,
  getApprovers,
  reconcilePackageNameAnalysis,
  resolveResetApprovers,
} from "../../src/package-name-approval/post-results.ts";
import {
  createApproversConfig,
  loadApproversConfig,
} from "../../src/package-name-approval/approvers.ts";
import {
  commentOrUpdate,
  createIssueCommentsCache,
  parseExistingComments,
  type IssueComment,
} from "@azure-tools/github-core/comment";
import type { WorkflowRuns } from "@azure-tools/github-core/github";
import {
  parseProjectReviewTables,
  projectReviewMarker,
  type ProjectNamespaceResult,
  ANALYSIS_REQUIRED_MARKER,
} from "../../src/package-name-approval/project-reviews.ts";
import { setPackageNameStatus } from "../../src/package-name-approval/status-check.ts";
import { createMockCore, createMockGithub } from "@azure-tools/github-core/test/mocks";

vi.mock("@azure-tools/github-core/comment", async (importOriginal) => ({
  ...(await importOriginal<typeof import("@azure-tools/github-core/comment")>()),
  commentOrUpdate: vi.fn(),
  parseExistingComments: vi.fn(),
}));
vi.mock("../../src/package-name-approval/approvers.ts", async (importOriginal) => ({
  ...(await importOriginal<typeof import("../../src/package-name-approval/approvers.ts")>()),
  loadApproversConfig: vi.fn(),
}));

describe("post-results", () => {
  describe("reconcilePackageNameAnalysis", () => {
    let github: ReturnType<typeof createMockGithub>;
    let core: ReturnType<typeof createMockCore>;
    let labels: string[];
    let run: WorkflowRuns[number];
    let artifactText: string | undefined;
    const listRunArtifacts = vi.fn();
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
    const setArtifactText = (text: string | undefined) => {
      artifactText = text;
    };
    const setArtifact = (projects: ProjectNamespaceResult[]) =>
      setArtifactText(JSON.stringify({ projects, prNumber: 42 }));
    const reconcile = (workflowRuns: WorkflowRuns = [run]) =>
      reconcilePackageNameAnalysis({
        github,
        core,
        owner: "owner",
        repo: "repo",
        issueNumber: 42,
        baseRef: "main",
        currentLabels: labels,
        workflowRuns,
        commentsCache: createIssueCommentsCache(github, "owner", "repo", 42),
        listRunArtifacts,
      });
    const publishedBody = () => {
      const body = vi.mocked(commentOrUpdate).mock.lastCall?.[5];
      if (typeof body !== "string") throw new Error("Expected a published review comment");
      return body;
    };
    const expectNoReviewMutations = () => {
      expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
      expect(commentOrUpdate).not.toHaveBeenCalled();
      expect(loadApproversConfig).not.toHaveBeenCalled();
    };

    beforeEach(() => {
      vi.clearAllMocks();
      github = createMockGithub();
      core = createMockCore();
      labels = [
        "package-name-dotnet-approved",
        "package-name-python-approved",
        "package-name-approved",
      ];
      run = {
        id: 123,
        name: "Package Name Approval - Analyze Code",
        status: "completed",
        conclusion: "success",
        run_attempt: 1,
        run_started_at: "2025-01-01T00:00:00Z",
        updated_at: "2025-01-01T00:05:00Z",
        pull_requests: [{ number: 42 }],
      } as WorkflowRuns[number];
      vi.mocked(loadApproversConfig).mockResolvedValue({
        "data-plane": { dotnet: ["reviewer"], python: ["reviewer"] },
        "management-plane": { all: ["reviewer"] },
        tier1: { "data-plane": ["dotnet", "python"] },
      });
      listRunArtifacts.mockImplementation(() =>
        Promise.resolve(
          artifactText === undefined
            ? []
            : [
                {
                  id: 1,
                  name: "package-name-results.json",
                  expired: false,
                  size_in_bytes: artifactText.length,
                  created_at: "2025-01-01T00:04:00Z",
                },
              ],
        ),
      );
      github.rest.actions.downloadArtifact.mockImplementation(() =>
        Promise.resolve({ data: new TextEncoder().encode(artifactText ?? "") }),
      );
      vi.mocked(commentOrUpdate).mockReset();
      vi.mocked(parseExistingComments).mockReset().mockReturnValue([undefined, undefined]);
      setArtifact([first, second]);
    });

    it.each([[first], [first, second]])(
      "uses the same publication path for project %j",
      async (...projects) => {
        setArtifact(projects);
        await expect(reconcile()).resolves.toEqual({ analysis: "complete", changed: true });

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
        expect(publishedBody()).toContain("<!-- package-name-analysis-run:123:1 -->");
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

      await reconcile();

      expect(publishedBody()).toMatchSnapshot();
    });

    it.each([
      ["spec-author", "Pending"],
      ["github-actions[bot]", "Approved"],
    ])("uses managed approval state only from the workflow bot (%s)", async (login, status) => {
      const actual = await vi.importActual<typeof import("@azure-tools/github-core/comment")>(
        "@azure-tools/github-core/comment",
      );
      vi.mocked(parseExistingComments).mockImplementation(actual.parseExistingComments);
      github.rest.issues.listComments.mockResolvedValue({
        data: [
          {
            id: 1,
            user: { login, type: login === "spec-author" ? "User" : "Bot" },
            body: `${previousBody([first, second])}\n<!-- package-name-review-bot -->`,
          },
        ],
      });

      await reconcile();

      expect(
        parseProjectReviewTables(publishedBody()).get(firstPath)?.get("dotnet")?.status,
      ).toContain(status);
      expect(vi.mocked(commentOrUpdate).mock.lastCall?.[7]).toBe("github-actions[bot]");
    });

    it("applies each analysis run attempt once", async () => {
      vi.mocked(parseExistingComments).mockReturnValue([
        1,
        "review\n<!-- package-name-analysis-run:123:1 -->",
      ]);

      await expect(reconcile()).resolves.toEqual({ analysis: "complete", changed: false });

      expect(listRunArtifacts).not.toHaveBeenCalled();
      expectNoReviewMutations();
    });

    it("ignores artifacts uploaded by an earlier attempt of the run", async () => {
      run = { ...run, run_attempt: 2, run_started_at: "2025-01-01T00:10:00Z" };
      labels = ["package-name-review-required", "package-name-dotnet-pending"];

      await expect(reconcile()).resolves.toEqual({ analysis: "complete", changed: true });

      expect(github.rest.actions.downloadArtifact).not.toHaveBeenCalled();
      expect(publishedBody()).toContain(ANALYSIS_REQUIRED_MARKER);
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    });

    it.each([
      [{ status: "in_progress", conclusion: null }, "unavailable"],
      [{ status: "completed", conclusion: "failure" }, "failed"],
      [{ status: "completed", conclusion: "cancelled" }, "failed"],
    ])(
      "does not change review state for an unfinished or failed run (%j)",
      async (state, analysis) => {
        run = { ...run, ...state };

        await expect(reconcile()).resolves.toEqual({ analysis, changed: false });

        expect(listRunArtifacts).not.toHaveBeenCalled();
        expectNoReviewMutations();
      },
    );

    it("reports analysis as unavailable when the analyzer did not run", async () => {
      run = { ...run, name: "Other workflow" };

      await expect(reconcile()).resolves.toEqual({ analysis: "unavailable", changed: false });

      expectNoReviewMutations();
    });

    it.each([
      { status: "completed", conclusion: "success" },
      { status: "in_progress", conclusion: null },
      { status: "completed", conclusion: "failure" },
    ])(
      "skips a newer foreign-PR run before inspecting its state or artifacts (%j)",
      async (state) => {
        const foreign = {
          ...run,
          ...state,
          id: 124,
          updated_at: "2025-01-01T00:06:00Z",
          pull_requests: [{ number: 99 }],
        } as WorkflowRuns[number];

        await expect(reconcile([run, foreign])).resolves.toEqual({
          analysis: "complete",
          changed: true,
        });

        expect(listRunArtifacts).toHaveBeenCalledExactlyOnceWith(run.id);
        expect(publishedBody()).toContain("<!-- package-name-analysis-run:123:1 -->");
      },
    );

    it("does not fetch comments or artifacts when every run belongs to another PR", async () => {
      run = { ...run, pull_requests: [{ number: 99 }] } as WorkflowRuns[number];

      await expect(reconcile()).resolves.toEqual({ analysis: "unavailable", changed: false });

      expect(listRunArtifacts).not.toHaveBeenCalled();
      expect(github.rest.issues.listComments).not.toHaveBeenCalled();
      expectNoReviewMutations();
    });

    it.each([
      [{ status: "in_progress", conclusion: null }, "unavailable"],
      [{ status: "completed", conclusion: "failure" }, "failed"],
    ])("does not bypass this PR's newer incomplete or failed run (%j)", async (state, analysis) => {
      const latest = {
        ...run,
        ...state,
        id: 124,
        updated_at: "2025-01-01T00:06:00Z",
      } as WorkflowRuns[number];

      await expect(reconcile([run, latest])).resolves.toEqual({ analysis, changed: false });

      expect(listRunArtifacts).not.toHaveBeenCalled();
      expectNoReviewMutations();
    });

    it("does not bypass an unfinished run whose PR association is missing", async () => {
      const latest = {
        ...run,
        id: 124,
        updated_at: "2025-01-01T00:06:00Z",
        pull_requests: [],
        status: "in_progress",
        conclusion: null,
      };

      await expect(reconcile([run, latest])).resolves.toEqual({
        analysis: "unavailable",
        changed: false,
      });

      expect(listRunArtifacts).not.toHaveBeenCalled();
      expectNoReviewMutations();
    });

    it.each([10, 11])(
      "bounds artifact-based lookup for %i runs without PR associations",
      async (count) => {
        // Real fork analyzer runs can have pull_requests: [] (for example, run 50129717909).
        const runs = Array.from({ length: count }, (_, index) => ({
          ...run,
          id: 200 + index,
          pull_requests: [],
          updated_at: new Date(Date.UTC(2025, 0, 1, 0, count - index)).toISOString(),
        }));
        listRunArtifacts.mockImplementation((id: number) =>
          Promise.resolve([
            {
              id,
              name: "package-name-results.json",
              expired: false,
              size_in_bytes: 100,
              created_at: "2025-01-01T00:04:00Z",
            },
          ]),
        );
        github.rest.actions.downloadArtifact.mockImplementation(
          ({ artifact_id }: { artifact_id: number }) =>
            Promise.resolve({
              data: new TextEncoder().encode(
                JSON.stringify({
                  projects: [first],
                  prNumber: artifact_id === runs.at(-1)?.id ? 42 : 99,
                }),
              ),
            }),
        );

        if (count === 10) {
          await expect(reconcile(runs)).resolves.toEqual({ analysis: "complete", changed: true });
          expect(publishedBody()).toContain("<!-- package-name-analysis-run:209:1 -->");
        } else {
          await expect(reconcile(runs)).rejects.toThrow(
            "Package-name analysis lookup exceeded 10 artifacts",
          );
          expectNoReviewMutations();
        }
        expect(listRunArtifacts).toHaveBeenCalledTimes(10);
        expect(github.rest.actions.downloadArtifact).toHaveBeenCalledTimes(10);
        expect(github.rest.issues.listComments).toHaveBeenCalledTimes(1);
      },
    );

    it.each([
      {},
      { typespecPath: firstPath, typespecPaths: [firstPath] },
      { typespecPath: null, typespecPaths: [firstPath, secondPath] },
    ])("requires fresh analysis for a flat artifact with path metadata %j", async (paths) => {
      setArtifactText(
        JSON.stringify({
          namespacesFound: first.namespacesFound,
          isMgmt: false,
          isDataPlane: true,
          ...paths,
          prNumber: 42,
        }),
      );

      await expect(reconcile()).resolves.toEqual({ analysis: "complete", changed: true });

      expect(core.warning).toHaveBeenCalledWith(expect.stringContaining("Invalid or outdated"));
      expect(publishedBody()).toContain(ANALYSIS_REQUIRED_MARKER);
      expect(publishedBody()).toContain("Update the PR branch");
      expect(github.rest.issues.addLabels).toHaveBeenCalledWith(
        expect.objectContaining({ labels: ["package-name-review-required"] }),
      );
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
      expect(loadApproversConfig).not.toHaveBeenCalled();
    });

    it.each([
      "",
      "{",
      JSON.stringify({ projects: [first, first], prNumber: 42 }),
      JSON.stringify({
        projects: [first, { ...second, isMgmt: true, isDataPlane: false }],
        prNumber: 42,
      }),
    ])("keeps malformed or mismatched results pending (%s)", async (text) => {
      setArtifactText(text);

      await reconcile();

      expect(core.warning).toHaveBeenCalledWith(expect.stringContaining("Invalid or outdated"));
      expect(publishedBody()).toContain(ANALYSIS_REQUIRED_MARKER);
      expect(github.rest.issues.addLabels).toHaveBeenCalledWith(
        expect.objectContaining({ labels: ["package-name-review-required"] }),
      );
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
      expect(loadApproversConfig).not.toHaveBeenCalled();
    });

    it.each([[], [first]])(
      "does not fall back when the run's PR association contradicts its results (%j)",
      async (...projects) => {
        labels = ["package-name-review-required", "package-name-dotnet-pending"];
        setArtifactText(JSON.stringify({ projects, prNumber: 99 }));
        const older = { ...run, id: 122, updated_at: "2025-01-01T00:04:00Z" };

        await expect(reconcile([run, older])).resolves.toEqual({
          analysis: "unavailable",
          changed: false,
        });

        expect(listRunArtifacts).toHaveBeenCalledExactlyOnceWith(run.id);
        expectNoReviewMutations();
        expect(github.rest.issues.deleteComment).not.toHaveBeenCalled();
      },
    );

    it("requires fresh analysis when a shared-head run has no result identifying its PR", async () => {
      labels = ["package-name-review-required", "package-name-dotnet-pending"];
      setArtifactText(undefined);

      await reconcile();

      expect(publishedBody()).toContain(ANALYSIS_REQUIRED_MARKER);
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
      expect(github.rest.issues.deleteComment).not.toHaveBeenCalled();
      expect(loadApproversConfig).not.toHaveBeenCalled();
    });

    it("clears review state only after this PR's explicit empty result", async () => {
      const actual = await vi.importActual<typeof import("@azure-tools/github-core/comment")>(
        "@azure-tools/github-core/comment",
      );
      vi.mocked(parseExistingComments).mockImplementation(actual.parseExistingComments);
      github.rest.issues.listComments.mockResolvedValue({
        data: [
          {
            id: 1,
            user: { login: "github-actions[bot]" },
            body: `${ANALYSIS_REQUIRED_MARKER}\n<!-- package-name-review-bot -->`,
          },
        ],
      });
      labels = ["package-name-review-required", "package-name-dotnet-pending"];
      setArtifact([]);
      const commentsCache = createIssueCommentsCache(github, "owner", "repo", 42);

      await expect(
        reconcilePackageNameAnalysis({
          github,
          core,
          owner: "owner",
          repo: "repo",
          issueNumber: 42,
          baseRef: "main",
          currentLabels: labels,
          workflowRuns: [run],
          commentsCache,
          listRunArtifacts,
        }),
      ).resolves.toEqual({ analysis: "complete", changed: true });

      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-review-required" }),
      );
      expect(github.rest.issues.deleteComment).toHaveBeenCalledExactlyOnceWith({
        owner: "owner",
        repo: "repo",
        comment_id: 1,
      });
      await setPackageNameStatus({
        github,
        core,
        owner: "owner",
        repo: "repo",
        headSha: "head-sha",
        labels: [],
        analysis: "complete",
        commentsCache,
      });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: "success" }),
      );
      expect(github.rest.issues.listComments).toHaveBeenCalledTimes(1);
    });

    it.each([
      { name: "package-name-results", expired: false },
      { name: "package-name-results.json", expired: true },
    ])("requires fresh analysis instead of clearing review for %j", async (artifact) => {
      labels = ["package-name-review-required", "package-name-dotnet-pending"];
      listRunArtifacts.mockResolvedValue([
        { id: 2, ...artifact, size_in_bytes: 10, created_at: "2025-01-01T00:04:00Z" },
      ]);

      await expect(reconcile()).resolves.toEqual({ analysis: "complete", changed: true });

      expect(github.rest.actions.downloadArtifact).not.toHaveBeenCalled();
      expect(publishedBody()).toContain(ANALYSIS_REQUIRED_MARKER);
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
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

      await reconcile();

      expect(publishedBody()).toContain(ANALYSIS_REQUIRED_MARKER);
      expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
      expect(loadApproversConfig).not.toHaveBeenCalled();
    });

    it("keeps rejected legacy analysis blocked until a fresh analysis run", async () => {
      const actual = await vi.importActual<typeof import("@azure-tools/github-core/comment")>(
        "@azure-tools/github-core/comment",
      );
      vi.mocked(parseExistingComments).mockImplementation(actual.parseExistingComments);
      vi.mocked(commentOrUpdate).mockImplementation(actual.commentOrUpdate);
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
      setArtifactText(JSON.stringify({ ...first, prNumber: 42 }));

      await reconcile();
      expect(comments[0].body).toContain(ANALYSIS_REQUIRED_MARKER);

      // Labels still show the old approvals, but the status stays pending.
      await setPackageNameStatus({
        github,
        core,
        owner: "owner",
        repo: "repo",
        headSha: "head-sha",
        labels,
        analysis: "complete",
        commentsCache: createIssueCommentsCache(github, "owner", "repo", 42),
      });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
        expect.objectContaining({ state: "pending", sha: "head-sha" }),
      );

      // Rerunning the same attempt does not reprocess it.
      await expect(reconcile()).resolves.toEqual({ analysis: "complete", changed: false });

      run = { ...run, id: 456 };
      setArtifact([first, second]);
      await reconcile();
      expect(comments[0].body).not.toContain(ANALYSIS_REQUIRED_MARKER);
      const tables = parseProjectReviewTables(comments[0].body ?? "");
      expect(tables.get(firstPath)?.get("dotnet")?.status).toContain("Pending");
      expect(tables.get(secondPath)?.get("dotnet")?.status).toContain("Pending");
    });

    it("keeps an existing project's approvals when a new project is added", async () => {
      vi.mocked(parseExistingComments).mockReturnValue([1, previousBody([first])]);
      await reconcile();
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
      await reconcile();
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
      labels = ["package-name-rust-pending", "Mgmt"];
      setArtifact([second, first]);
      await reconcile();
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
      await reconcile();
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
      await reconcile();
      const tables = parseProjectReviewTables(publishedBody());
      expect([...tables.keys()]).toEqual([secondPath]);
      expect(tables.get(secondPath)?.get("dotnet")?.status).toContain("Pending");
    });

    it("preserves the retained project's approval when another project is removed", async () => {
      vi.mocked(parseExistingComments).mockReturnValue([1, previousBody([first, second])]);
      setArtifact([second]);
      await reconcile();
      expect(
        parseProjectReviewTables(publishedBody()).get(secondPath)?.get("python")?.status,
      ).toContain("Approved");
      expect(github.rest.issues.addLabels).not.toHaveBeenCalledWith(
        expect.objectContaining({ labels: ["package-name-python-pending"] }),
      );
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
      setArtifact([]);
      labels = ["package-name-review-required", "Mgmt"];

      await expect(reconcile()).resolves.toEqual({ analysis: "complete", changed: true });

      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "package-name-review-required" }),
      );
      expect(github.rest.issues.removeLabel).toHaveBeenCalledWith(
        expect.objectContaining({ name: "Mgmt" }),
      );
      expect(github.rest.issues.deleteComment).toHaveBeenCalledExactlyOnceWith(
        expect.objectContaining({ comment_id: 4 }),
      );
      expect(loadApproversConfig).not.toHaveBeenCalled();
    });

    it("does nothing when successful analysis finds no proposals and no review exists", async () => {
      setArtifact([]);
      labels = [];

      await expect(reconcile()).resolves.toEqual({ analysis: "complete", changed: false });

      expectNoReviewMutations();
      expect(github.rest.issues.deleteComment).not.toHaveBeenCalled();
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
