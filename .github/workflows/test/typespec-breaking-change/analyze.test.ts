import { mkdir, mkdtemp, rm, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { afterAll, beforeAll, describe, expect, it, vi } from "vitest";
import {
  analyze,
  findChangedTypeSpecProjects,
  normalizeLocation,
} from "../../src/typespec-breaking-change/analyze.ts";

const { getChangedFiles } = vi.hoisted(() => ({ getChangedFiles: vi.fn() }));
vi.mock("@azure-tools/specs-shared/changed-files", async (importOriginal) => ({
  ...(await importOriginal<object>()),
  getChangedFiles,
}));

// Stand-in for the CLI: writes the JSON/Markdown reports, then exits with the code encoded in the
// project folder name (e.g. "exit-2").
const FAKE_CLI = `
import { writeFileSync } from "node:fs";
const args = process.argv.slice(2);
const value = (flag) => args[args.indexOf(flag) + 1];
const code = Number(/exit-(\\d)/.exec(args[0])[1]);
if (code === 2) {
  console.error("Analysis failed: head revision has compile errors");
  process.exit(2);
}
const root = process.cwd().replaceAll("\\\\", "/");
writeFileSync(value("--json-output"), JSON.stringify({
  counts: { comparisonsPerformed: 1 },
  findings: [
    { kind: "property-removed", severity: "error", rule: "r", phase: "cross-version", suppressed: false,
      message: "removed", versionPair: { baseVersion: "v1", headVersion: "v2" },
      location: { file: root + "/specification/a/exit-1/main.tsp", line: 3 },
      suppression: { example: "@breakingChangeJustification(...)" } },
    { kind: "property-renamed", severity: "error", rule: "r", phase: "cross-version", suppressed: true,
      suppressionReason: "approved rename", message: "renamed",
      versionPair: { baseVersion: "v1", headVersion: "v2" } },
    { kind: "response-status-added", severity: "ignore", rule: "r", phase: "cross-version",
      suppressed: false, message: "ignored", versionPair: { baseVersion: "v1", headVersion: "v2" } },
  ],
}));
writeFileSync(value("--markdown-output"), "| finding table |");
process.exit(code);
`;

describe("analyze", () => {
  let dir: string;
  let cli: string;

  beforeAll(async () => {
    dir = await mkdtemp(join(tmpdir(), "bc-analyze-test-"));
    cli = join(dir, "fake-cli.mjs");
    await writeFile(cli, FAKE_CLI);
  });

  afterAll(async () => {
    await rm(dir, { recursive: true, force: true });
  });

  it("keeps error findings, records analysis failures, and never throws", async () => {
    const { report, summary } = await analyze({
      repoRoot: dir,
      specPaths: ["specification/a/exit-1", "specification/b/exit-2"],
      baseRevision: "base",
      headRevision: "head",
      cliPath: cli,
    });

    expect(report.projects).toEqual([
      { specPath: "specification/a/exit-1", status: "analyzed", comparisonsPerformed: 1 },
      {
        specPath: "specification/b/exit-2",
        status: "failed",
        error: "Analysis failed: head revision has compile errors",
      },
    ]);
    expect(report.findings.map((finding) => [finding.kind, finding.justified])).toEqual([
      ["property-removed", false],
      ["property-renamed", true],
    ]);
    expect(report.findings[0]).toMatchObject({
      location: { file: "specification/a/exit-1/main.tsp", line: 3, revision: "head" },
      suggestedFix: "@breakingChangeJustification(...)",
    });
    expect(report.findings[1].justification).toBe("approved rename");
    expect(summary).toContain("| finding table |");
    expect(summary).toContain("head revision has compile errors");
  });

  it("records a missing CLI as a failed project", async () => {
    const { report } = await analyze({
      repoRoot: dir,
      specPaths: ["specification/a/exit-0"],
      baseRevision: "base",
      headRevision: "head",
      cliPath: join(dir, "missing-cli.mjs"),
    });
    expect(report.projects[0].status).toBe("failed");
  });
});

describe("normalizeLocation", () => {
  it("maps head files from the workspace and base files from the base worktree", () => {
    expect(
      normalizeLocation({ file: "/work/repo/specification/a/main.tsp", line: 2 }, "/work/repo"),
    ).toEqual({ file: "specification/a/main.tsp", line: 2, revision: "head" });
    expect(
      normalizeLocation(
        { file: "/tmp/typespec-breaking-change-base-x/specification/a/main.tsp", line: 4 },
        "/work/repo",
      ),
    ).toEqual({ file: "specification/a/main.tsp", line: 4, revision: "base" });
    expect(normalizeLocation({ file: "/tmp/lib/intrinsics.tsp", line: 1 }, "/work/repo")).toBe(
      undefined,
    );
    // A sibling directory sharing the root's prefix isn't inside the repo.
    expect(normalizeLocation({ file: "/work/repo2/lib/main.tsp", line: 1 }, "/work/repo")).toBe(
      undefined,
    );
  });
});

describe("findChangedTypeSpecProjects", () => {
  let root: string;

  beforeAll(async () => {
    root = await mkdtemp(join(tmpdir(), "bc-projects-test-"));
    for (const project of ["specification/a/A", "specification/a/B", "specification/b/C"]) {
      await mkdir(join(root, project), { recursive: true });
      await writeFile(join(root, project, "tspconfig.yaml"), "");
    }
  });

  afterAll(async () => {
    await rm(root, { recursive: true, force: true });
  });

  it("returns every project in changed services as repository-relative paths", async () => {
    getChangedFiles.mockResolvedValue(["specification/a/Shared/models.tsp", "README.md"]);

    await expect(findChangedTypeSpecProjects(root, "base", "head")).resolves.toEqual([
      "specification/a/A",
      "specification/a/B",
    ]);
    expect(getChangedFiles).toHaveBeenCalledWith(
      expect.objectContaining({ cwd: root, baseCommitish: "base", headCommitish: "head" }),
    );
  });

  it("returns no projects when no specification files changed", async () => {
    getChangedFiles.mockResolvedValue([".github/workflows/x.yaml"]);

    await expect(findChangedTypeSpecProjects(root, "base", "head")).resolves.toEqual([]);
  });
});
