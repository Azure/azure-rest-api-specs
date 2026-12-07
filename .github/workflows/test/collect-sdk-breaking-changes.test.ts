import { mkdtemp, readFile, rm } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { afterEach, describe, expect, it, vi } from "vitest";
import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";
import {
  addedSuppressions,
  collectSdkBreakingChanges,
  extractAnalysisChanges,
  resolveChanges,
} from "../src/collect-sdk-breaking-changes.ts";

const project = "specification/widgets/resource-manager/Widgets";
const sha = "a".repeat(40);
const analysis = [
  "/azsdk sdk-breaking-analysis Go",
  `**Typespec Project:** ${project}`,
  "**SDK Package:** armwidgets",
  "| ID | Breaking change | Category | Suggested fix |",
  "| --- | --- | --- | --- |",
  '| 123 | Model &#96;Widget&#96; renamed | conversion-need resolve | Restore @@clientName(Widgets.Widget, "OldWidget", "go");. |',
  `<!-- sdk-breaking-change-head-sha: ${sha} -->`,
  "<!-- /azsdk sdk-breaking-analysis Go -->",
].join("\n");
const suppressionPath = `${project}/sdk-suppressions.yaml`;
const suppression = {
  path: suppressionPath,
  sdkRepository: "azure-sdk-for-go",
  package: "armwidgets",
  breakingChange: "Model `Widget` renamed",
};

describe("SDK breaking-change evidence", () => {
  it("extracts categories, suggestions, project and package without corrupting escaped signatures", () => {
    const [change] = extractAnalysisChanges(analysis.replace("renamed |", "renamed\\|changed |"));
    expect(change).toMatchObject({
      id: "123",
      breakingChange: "Model `Widget` renamed|changed",
      category: "conversion-need resolve",
      typespecProject: project,
      sdkPackage: "armwidgets",
      finalAction: "unknown",
    });
    expect(extractAnalysisChanges("| 123 | Not an analysis table | x | y |")).toEqual([]);
  });

  it("collects newly added suppression entries, not existing or removed entries", () => {
    const before =
      "suppressions:\n  azure-sdk-for-go:\n    - package: armwidgets\n      breaking-changes:\n        - Old change\n";
    const after = before + "        - New change\n";
    expect(addedSuppressions(suppressionPath, before, after)).toEqual([
      { ...suppression, breakingChange: "New change" },
    ]);
    expect(addedSuppressions(suppressionPath, after, before)).toEqual([]);
    expect(() => addedSuppressions(suppressionPath, "", "suppressions: invalid")).toThrow();
  });

  it("requires exact suppression language, package, project and change", () => {
    const changes = extractAnalysisChanges(analysis);
    expect(resolveChanges(changes, "Go", [suppression], [])[0].finalAction).toBe("suppress");
    for (const wrong of [
      { ...suppression, sdkRepository: "azure-sdk-for-java" },
      { ...suppression, package: "other" },
      { ...suppression, path: "other/sdk-suppressions.yaml" },
      { ...suppression, breakingChange: "Different change" },
    ]) {
      expect(resolveChanges(changes, "Go", [wrong], [])[0].finalAction).toBe("unknown");
    }
  });

  it("attributes only added matching customization statements, not unrelated edits or proposals", () => {
    const changes = extractAnalysisChanges(analysis);
    const file = {
      path: `${project}/client.tsp`,
      status: "modified",
      patch: '@@ -1,1 +1,4 @@\n+@@clientName(\n+  Widgets.Widget, "OldWidget", "go"\n+);\n',
    };
    expect(resolveChanges(changes, "Go", [], [file])[0]).toMatchObject({
      finalAction: "mitigate",
      evidence: [file.path],
    });
    for (const candidate of [
      { ...file, patch: '+@@clientName(Widgets.Other, "OldWidget", "go");' },
      { ...file, patch: '+// @@clientName(Widgets.Widget, "OldWidget", "go");' },
      { ...file, patch: '+/* @@clientName(Widgets.Widget, "OldWidget", "go"); */' },
      { ...file, patch: '@@ -1 +1 @@\n @@clientName(Widgets.Widget, "OldWidget", "go");' },
      { ...file, path: "specification/other/client.tsp" },
      { ...file, patch: null },
      { ...file, status: "removed" },
    ]) {
      expect(resolveChanges(changes, "Go", [], [candidate])[0].finalAction).toBe("unknown");
    }
  });
});

describe("daily collection", () => {
  const directories: string[] = [];
  afterEach(async () => {
    await Promise.all(directories.splice(0).map((directory) => rm(directory, { recursive: true })));
  });
  async function setup() {
    const outputDirectory = await mkdtemp(join(tmpdir(), "sdk-breaking-collection-"));
    directories.push(outputDirectory);
    const github = createMockGithub();
    const core = createMockCore();
    const context = createMockContext();
    const now = new Date("2026-12-07T06:00:00Z");
    github.rest.search.issuesAndPullRequests.mockResolvedValue({
      data: { total_count: 1, incomplete_results: false, items: [{ number: 42, labels: [] }] },
    });
    github.rest.issues.listEvents.mockResolvedValue({
      data: [{ event: "unlabeled", label: { name: "BreakingChange-Go-Sdk" } }],
    });
    github.rest.pulls.get.mockResolvedValue({
      data: {
        number: 42,
        html_url: "https://github.com/owner/repo/pull/42",
        title: "Widgets",
        state: "closed",
        merged: true,
        updated_at: now.toISOString(),
        head: { sha },
        base: { sha: "b".repeat(40) },
      },
    });
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          body: analysis,
          user: { login: "github-actions[bot]" },
          html_url: "https://github.com/owner/repo/pull/42#issuecomment-1",
          updated_at: now.toISOString(),
        },
      ],
    });
    return { github, core, context, now, outputDirectory };
  }

  it("includes closed PRs with removed labels and persists analysis, code and inferred action", async () => {
    const args = await setup();
    args.github.rest.pulls.listFiles.mockResolvedValue({
      data: [
        {
          filename: `${project}/client.tsp`,
          status: "modified",
          patch: '+@@clientName(Widgets.Widget, "OldWidget", "go");',
        },
      ],
    });
    await collectSdkBreakingChanges(args);
    const output: unknown = JSON.parse(
      await readFile(join(args.outputDirectory, "sdk-breaking-changes.json"), "utf8"),
    );
    expect(output).toMatchObject({
      since: "2026-12-06T06:00:00.000Z",
      pullRequests: [
        {
          historicalLabels: ["BreakingChange-Go-Sdk"],
          languages: [{ changes: [{ finalAction: "mitigate" }] }],
          typespecChanges: [{ patch: '+@@clientName(Widgets.Widget, "OldWidget", "go");' }],
        },
      ],
    });
    const markdown = await readFile(join(args.outputDirectory, "sdk-breaking-changes.md"), "utf8");
    expect(markdown).toContain("conversion-need resolve");
    expect(markdown).toContain('@@clientName(Widgets.Widget, "OldWidget", "go");');
    expect(args.github.rest.search.issuesAndPullRequests).toHaveBeenCalledWith(
      expect.objectContaining({
        q: "repo:owner/repo is:pr updated:2026-12-06T06:00:00.000Z..2026-12-07T06:00:00.000Z",
      }),
    );
  });

  it("skips unrelated PRs without fetching comments and diffs", async () => {
    const args = await setup();
    args.github.rest.issues.listEvents.mockResolvedValue({ data: [] });
    await collectSdkBreakingChanges(args);
    expect(args.github.rest.pulls.get).not.toHaveBeenCalled();
    expect(args.github.rest.issues.listComments).not.toHaveBeenCalled();
  });

  it("does not use contributor-authored analysis as resolution evidence", async () => {
    const args = await setup();
    args.github.rest.issues.listComments.mockResolvedValue({
      data: [
        { body: analysis, user: { login: "contributor" }, updated_at: args.now.toISOString() },
      ],
    });
    await collectSdkBreakingChanges(args);
    const output: unknown = JSON.parse(
      await readFile(join(args.outputDirectory, "sdk-breaking-changes.json"), "utf8"),
    );
    expect(output).toMatchObject({
      pullRequests: [{ languages: [{ analysis: null, changes: [] }] }],
    });
  });

  it("compares suppression contents at the merge base and recorded head", async () => {
    const args = await setup();
    const compare = vi.fn().mockResolvedValue({
      data: { merge_base_commit: { sha: "d".repeat(40) } },
    });
    Object.assign(args.github.rest.repos, { compareCommitsWithBasehead: compare });
    args.github.rest.pulls.listFiles.mockResolvedValue({
      data: [{ filename: suppressionPath, status: "modified", patch: "+suppression" }],
    });
    const before =
      "suppressions:\n  azure-sdk-for-go:\n    - package: armwidgets\n      breaking-changes: []\n";
    const after =
      "suppressions:\n  azure-sdk-for-go:\n    - package: armwidgets\n      breaking-changes:\n        - Model `Widget` renamed\n";
    args.github.rest.repos.getContent
      .mockResolvedValueOnce({
        data: { type: "file", encoding: "base64", content: Buffer.from(before).toString("base64") },
      })
      .mockResolvedValueOnce({
        data: { type: "file", encoding: "base64", content: Buffer.from(after).toString("base64") },
      });
    await collectSdkBreakingChanges(args);
    const output: unknown = JSON.parse(
      await readFile(join(args.outputDirectory, "sdk-breaking-changes.json"), "utf8"),
    );
    expect(output).toMatchObject({
      pullRequests: [
        {
          newSuppressions: [suppression],
          languages: [{ changes: [{ finalAction: "suppress" }] }],
        },
      ],
    });
    expect(args.github.rest.repos.getContent).toHaveBeenNthCalledWith(
      1,
      expect.objectContaining({
        path: suppressionPath,
        ref: "d".repeat(40),
      }),
    );
    expect(args.github.rest.repos.getContent).toHaveBeenNthCalledWith(
      2,
      expect.objectContaining({
        path: suppressionPath,
        ref: sha,
      }),
    );
  });

  it("fails explicitly for incomplete search results rather than publishing a partial dataset", async () => {
    const args = await setup();
    args.github.rest.search.issuesAndPullRequests.mockResolvedValue({
      data: { total_count: 1001, incomplete_results: false, items: [] },
    });
    await expect(collectSdkBreakingChanges(args)).rejects.toThrow("partial");
    expect(args.github.rest.issues.listEvents).not.toHaveBeenCalled();
  });

  it("rejects inconsistent PR revisions", async () => {
    const args = await setup();
    args.github.rest.pulls.get.mockResolvedValueOnce({
      data: { number: 42, head: { sha: "c".repeat(40) }, base: { sha: "b".repeat(40) } },
    });
    await expect(collectSdkBreakingChanges(args)).rejects.toThrow("changed during collection");
  });
});
