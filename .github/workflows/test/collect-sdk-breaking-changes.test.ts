import { mkdtemp, readFile, rm } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { expect, it, vi } from "vitest";
import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";
import {
  addedSuppressions,
  collectSdkBreakingChanges,
} from "../src/collect-sdk-breaking-changes.ts";

const path = "specification/widgets/sdk-suppressions.yaml";
const after = `suppressions:
  azure-sdk-for-go:
    - package: armwidgets
      breaking-changes:
        - Removed Widget
        - Removed Widget
`;
const entry = {
  path,
  sdkRepository: "azure-sdk-for-go",
  package: "armwidgets",
  breakingChange: "Removed Widget",
  language: "Go",
  kind: "unknown",
  action: "suppress",
};

it("returns only new, distinct entries, not removals or existing suppressions", () => {
  expect(addedSuppressions(path, after.replaceAll("Removed Widget", "Old change"), after)).toEqual([
    entry,
  ]);
  expect(addedSuppressions(path, after, after)).toEqual([]);
  expect(addedSuppressions(path, after, "")).toEqual([]);
  expect(() => addedSuppressions(path, "", "suppressions: invalid")).toThrow();
});

it("uses label history and records only suppression and client customization changes", async () => {
  const github = createMockGithub();
  const context = createMockContext();
  const core = createMockCore();
  const now = new Date("2026-12-07T06:00:00Z");
  const headSha = "a".repeat(40);
  const baseSha = "b".repeat(40);
  const mergeBase = "c".repeat(40);
  const outputDirectory = await mkdtemp(join(tmpdir(), "sdk-breaking-collection-"));
  try {
    github.rest.search.issuesAndPullRequests.mockResolvedValue({
      data: {
        total_count: 2,
        incomplete_results: false,
        items: [
          { number: 42, labels: [] },
          { number: 43, labels: [{ name: "BreakingChange-Java-Sdk" }] },
        ],
      },
    });
    github.rest.issues.listEvents.mockResolvedValue({
      data: [{ event: "unlabeled", label: { name: "BreakingChange-Go-Sdk" } }],
    });
    github.rest.pulls.get.mockImplementation(({ pull_number }: { pull_number: number }) => ({
      data: {
        number: pull_number,
        html_url: `https://github.com/owner/repo/pull/${pull_number}`,
        title: "Widgets",
        state: "closed",
        merged: true,
        head: { sha: headSha },
        base: { sha: baseSha },
      },
    }));
    github.rest.pulls.listFiles
      .mockResolvedValueOnce({
        data: [
          { filename: path, status: "modified" },
          { filename: "specification/widgets/client.tsp", status: "modified" },
        ],
      })
      .mockResolvedValueOnce({
        data: [
          { filename: path, status: "removed" },
          { filename: "specification/widgets/not-sdk-suppressions.yaml", status: "added" },
        ],
      });
    const compare = vi.fn().mockResolvedValue({ data: { merge_base_commit: { sha: mergeBase } } });
    Object.assign(github.rest.repos, { compareCommitsWithBasehead: compare });
    github.rest.repos.getContent
      .mockResolvedValueOnce({
        data: {
          type: "file",
          encoding: "base64",
          content: Buffer.from(after.replaceAll("Removed Widget", "Old change")).toString("base64"),
        },
      })
      .mockResolvedValueOnce({
        data: { type: "file", encoding: "base64", content: Buffer.from(after).toString("base64") },
      })
      .mockResolvedValueOnce({
        data: { type: "file", encoding: "base64", content: "" },
      })
      .mockResolvedValueOnce({
        data: {
          type: "file",
          encoding: "base64",
          content: Buffer.from('@@clientName(Widget, "LegacyWidget", "go");').toString("base64"),
        },
      });

    await collectSdkBreakingChanges({ github, context, core, outputDirectory, now });

    const json: unknown = JSON.parse(
      await readFile(join(outputDirectory, "sdk-breaking-changes.json"), "utf8"),
    );
    expect(json).toMatchObject({
      scannedPullRequests: 2,
      since: "2026-12-06T06:00:00.000Z",
      pullRequests: [
        {
          number: 42,
          newSuppressions: [entry],
          clientCustomizations: [
            {
              kind: "SDK name change",
              languages: ["Go"],
              code: '@@clientName(Widget, "LegacyWidget", "go");',
            },
          ],
        },
      ],
    });
    const markdown = await readFile(join(outputDirectory, "sdk-breaking-changes.md"), "utf8");
    expect(markdown).toContain("Removed Widget");
    expect(markdown).toContain("client.tsp");
    expect(markdown).toContain('@@clientName(Widget, "LegacyWidget", "go");');
    expect(github.rest.issues.listComments).not.toHaveBeenCalled();
    expect(github.rest.repos.getContent).toHaveBeenCalledTimes(4);
    expect(github.rest.repos.getContent).toHaveBeenNthCalledWith(
      1,
      expect.objectContaining({ path, ref: mergeBase }),
    );
    expect(github.rest.repos.getContent).toHaveBeenNthCalledWith(
      2,
      expect.objectContaining({ path, ref: headSha }),
    );
  } finally {
    await rm(outputDirectory, { recursive: true });
  }
});
