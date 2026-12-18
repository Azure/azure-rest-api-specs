import { execFileSync } from "node:child_process";
import { mkdir, mkdtemp, rm, writeFile } from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { afterEach, describe, expect, it, vi } from "vitest";
import {
  analyzeTypeSpecSuppressions,
  analyzeTypeSpecSuppressionsFromDirectories,
} from "../src/index.ts";

async function initTempRepo(): Promise<string> {
  const repoRoot = await mkdtemp(path.join(os.tmpdir(), "typespec-suppressions-"));
  execFileSync("git", ["init"], { cwd: repoRoot });
  execFileSync("git", ["config", "user.name", "Test"], { cwd: repoRoot });
  execFileSync("git", ["config", "user.email", "test@example.com"], { cwd: repoRoot });
  return repoRoot;
}

function git(repoRoot: string, args: string[]): string {
  return execFileSync("git", ["-c", "commit.gpgsign=false", ...args], {
    cwd: repoRoot,
    encoding: "utf8",
  }).trim();
}

/**
 * Creates a base + head commit with a known set of new/changed suppressions:
 * - new:       @azure-tools/rule-new-inline, @azure-tools/rule-new-config
 * - changed:   @azure-tools/rule-config (justification updated)
 * - unchanged: @azure-tools/rule-inline
 */
async function setupBaseAndHead(
  repoRoot: string,
): Promise<{ specPath: string; baseRevision: string; headRevision: string }> {
  const specPath = "specification/demo/resource-manager/Microsoft.Demo/Demo";
  const specFolder = path.join(repoRoot, specPath);
  await mkdir(specFolder, { recursive: true });

  await writeFile(
    path.join(specFolder, "tspconfig.yaml"),
    `linter:
  disable:
    "@azure-tools/rule-config": "base reason"
`,
  );
  await writeFile(
    path.join(specFolder, "main.tsp"),
    `namespace Demo;

model Widget {
  #suppress "@azure-tools/rule-inline" "base inline reason"
  name: string;
}
`,
  );

  git(repoRoot, ["add", "."]);
  git(repoRoot, ["commit", "-m", "base"]);
  const baseRevision = git(repoRoot, ["rev-parse", "HEAD"]);

  await writeFile(
    path.join(specFolder, "tspconfig.yaml"),
    `linter:
  disable:
    "@azure-tools/rule-config": "updated reason"
    "@azure-tools/rule-new-config": "new reason"
`,
  );
  await writeFile(
    path.join(specFolder, "main.tsp"),
    `namespace Demo;

model Widget {
  #suppress "@azure-tools/rule-inline" "base inline reason"
  name: string;
}

interface Widgets {
  #suppress "@azure-tools/rule-new-inline" "new inline reason"
  read(): Widget;
}
`,
  );

  git(repoRoot, ["add", "."]);
  git(repoRoot, ["commit", "-m", "head"]);
  const headRevision = git(repoRoot, ["rev-parse", "HEAD"]);

  return { specPath, baseRevision, headRevision };
}

describe("analyzeTypeSpecSuppressions", { timeout: 30_000 }, () => {
  const tempRepos: string[] = [];

  afterEach(async () => {
    vi.restoreAllMocks();
    await Promise.all(
      tempRepos.splice(0).map((repoRoot) => rm(repoRoot, { recursive: true, force: true })),
    );
  });

  it("reports every unused client.tsp addition, including emitter suppressions", async () => {
    const root = await mkdtemp(path.join(os.tmpdir(), "typespec-suppressions-"));
    tempRepos.push(root);
    const baseRoot = path.join(root, "base");
    const headRoot = path.join(root, "head");
    const specPath = "specification/demo/Demo";
    for (const directory of [baseRoot, headRoot]) {
      await mkdir(path.join(directory, specPath), { recursive: true });
      await writeFile(
        path.join(directory, specPath, "tspconfig.yaml"),
        "emit:\n  - '@azure-tools/typespec-autorest'\n",
      );
    }
    await writeFile(path.join(baseRoot, specPath, "main.tsp"), "model Existing {}\n");
    await writeFile(
      path.join(headRoot, specPath, "client.tsp"),
      `model Existing {}
#suppress "deprecated" "unnecessary"
model Added {}
#suppress "@azure-tools/typespec-autorest/union-unsupported" "emitter only"
union EmitterSpecific {}
`,
    );

    const report = await analyzeTypeSpecSuppressionsFromDirectories({
      baseRoot,
      headRoot,
      specPaths: [specPath],
    });
    expect(report.unusedSuppressions.map((record) => record.anchorPath)).toEqual([
      "union:EmitterSpecific",
      "model:Added",
    ]);
    expect(report.newSuppressions).toHaveLength(2);
  });

  it("reports unused added and changed directives from checked-out head sources", async () => {
    const repoRoot = await initTempRepo();
    tempRepos.push(repoRoot);
    const specPath = "specification/demo/Demo";
    const specFolder = path.join(repoRoot, specPath);
    await mkdir(specFolder, { recursive: true });
    await writeFile(path.join(specFolder, "tspconfig.yaml"), "{}\n");
    await writeFile(
      path.join(specFolder, "main.tsp"),
      `#suppress "deprecated" "existing unused suppression"
model Existing {}
`,
    );
    git(repoRoot, ["add", "."]);
    git(repoRoot, ["commit", "-m", "base"]);
    const baseRevision = git(repoRoot, ["rev-parse", "HEAD"]);
    await writeFile(
      path.join(specFolder, "tspconfig.yaml"),
      'linter:\n  enable:\n    "@typespec/compiler/unused-using": true\n',
    );
    await writeFile(
      path.join(specFolder, "models.tsp"),
      `namespace Support { model Item {} }

#suppress "@typespec/compiler/unused-using" "intentional unused using"
using Support;

#deprecated "Use another model."
model Old {}

#suppress "deprecated" "needed for compatibility"
model Used {
  old: Old;
}

#suppress "deprecated" "unnecessary"
model Unused {}
`,
    );
    await writeFile(
      path.join(specFolder, "main.tsp"),
      `import "./models.tsp";

#suppress "deprecated" "existing unused suppression"
model Existing {}
`,
    );
    git(repoRoot, ["add", "."]);
    git(repoRoot, ["commit", "-m", "head"]);
    const headRevision = git(repoRoot, ["rev-parse", "HEAD"]);
    const report = await analyzeTypeSpecSuppressions({
      cwd: repoRoot,
      baseRevision,
      headRevision,
      specPaths: [specPath],
      checkRules: [],
    });
    expect(report.unusedSuppressions.map((record) => record.anchorPath)).toEqual(["model:Unused"]);
    expect(report.checkedSuppressions?.requiresApproval).toBe(false);
    expect(report.newSuppressions).toHaveLength(3);
  });

  it("reports changed inline suppressions when the compiler marks them unused", async () => {
    const root = await mkdtemp(path.join(os.tmpdir(), "typespec-suppressions-"));
    tempRepos.push(root);
    const baseRoot = path.join(root, "base");
    const headRoot = path.join(root, "head");
    const specPath = "specification/demo/Demo";
    for (const directory of [baseRoot, headRoot]) {
      await mkdir(path.join(directory, specPath), { recursive: true });
      await writeFile(path.join(directory, specPath, "tspconfig.yaml"), "{}\n");
    }
    await writeFile(
      path.join(baseRoot, specPath, "main.tsp"),
      '#suppress "deprecated" "base reason"\nmodel Widget {}\n',
    );
    await writeFile(
      path.join(headRoot, specPath, "main.tsp"),
      '#suppress "deprecated" "updated reason"\nmodel Widget {}\n',
    );

    const report = await analyzeTypeSpecSuppressionsFromDirectories({
      baseRoot,
      headRoot,
      specPaths: [specPath],
    });

    expect(report.changedSuppressions).toHaveLength(1);
    expect(report.unusedSuppressions).toEqual([report.changedSuppressions[0].after]);
  });

  it.each(["diagnostic", "exception"])(
    "preserves the approval diff on a compiler %s",
    async (failure) => {
      const repoRoot = await initTempRepo();
      tempRepos.push(repoRoot);
      const specPath = "specification/demo/Demo";
      const specFolder = path.join(repoRoot, specPath);
      await mkdir(specFolder, { recursive: true });
      await writeFile(path.join(specFolder, "tspconfig.yaml"), "{}\n");
      await writeFile(path.join(specFolder, "main.tsp"), "model Existing {}\n");
      git(repoRoot, ["add", "."]);
      git(repoRoot, ["commit", "-m", "base"]);
      const baseRevision = git(repoRoot, ["rev-parse", "HEAD"]);
      await writeFile(
        path.join(specFolder, "main.tsp"),
        failure === "diagnostic"
          ? '#suppress "deprecated" "reason"\nmodel Broken { value: Missing; }\n'
          : 'import "./validator.js";\n#suppress "deprecated" "reason"\nmodel Broken {}\n',
      );
      if (failure === "exception") {
        await writeFile(
          path.join(specFolder, "validator.js"),
          'export function $onValidate() { throw new Error("validator failed"); }\n',
        );
      }
      git(repoRoot, ["add", "."]);
      git(repoRoot, ["commit", "-m", "head"]);
      const warn = vi.spyOn(console, "warn").mockImplementation(() => {});
      const report = await analyzeTypeSpecSuppressions({
        cwd: repoRoot,
        baseRevision,
        headRevision: "HEAD",
        specPaths: [specPath],
      });
      expect(report.unusedSuppressions).toEqual([]);
      expect(report.newSuppressions).toHaveLength(1);
      expect(warn).toHaveBeenCalledWith(
        expect.stringContaining(`Unable to determine unused suppressions for ${specPath}:`),
      );
    },
  );

  it("classifies new and changed suppressions from git revisions", async () => {
    const repoRoot = await initTempRepo();
    tempRepos.push(repoRoot);

    const specPath = "specification/demo/resource-manager/Microsoft.Demo/Demo";
    const specFolder = path.join(repoRoot, specPath);
    await mkdir(specFolder, { recursive: true });

    await writeFile(
      path.join(specFolder, "tspconfig.yaml"),
      `linter:
  disable:
    "@azure-tools/rule-config": "base reason"
`,
    );
    await writeFile(
      path.join(specFolder, "main.tsp"),
      `namespace Demo;

model Widget {
  #suppress "@azure-tools/rule-inline" "base inline reason"
  name: string;
}
`,
    );

    git(repoRoot, ["add", "."]);
    git(repoRoot, ["commit", "-m", "base"]);
    const baseRevision = git(repoRoot, ["rev-parse", "HEAD"]);

    await writeFile(
      path.join(specFolder, "tspconfig.yaml"),
      `linter:
  disable:
    "@azure-tools/rule-config": "updated reason"
    "@azure-tools/rule-new-config": "new reason"
`,
    );
    await writeFile(
      path.join(specFolder, "main.tsp"),
      `namespace Demo;

model Widget {
  #suppress "@azure-tools/rule-inline" "base inline reason"
  name: string;
}

interface Widgets {
  #suppress "@azure-tools/rule-new-inline" "new inline reason"
  read(): Widget;
}
`,
    );

    git(repoRoot, ["add", "."]);
    git(repoRoot, ["commit", "-m", "head"]);
    const headRevision = git(repoRoot, ["rev-parse", "HEAD"]);

    const report = await analyzeTypeSpecSuppressions({
      cwd: repoRoot,
      baseRevision,
      headRevision,
      specPaths: [specPath],
    });

    expect(report.requiresApproval).toBe(true);
    expect(report.counts).toEqual({
      specs: 1,
      base: 2,
      head: 4,
      new: 2,
      removed: 0,
      changed: 1,
      unchanged: 1,
    });
    expect(report.newSuppressions.map((suppression) => suppression.ruleName)).toEqual([
      "@azure-tools/rule-new-inline",
      "@azure-tools/rule-new-config",
    ]);
    expect(report.changedSuppressions).toHaveLength(1);
    expect(report.changedSuppressions[0].before.justification).toBe("base reason");
    expect(report.changedSuppressions[0].after.justification).toBe("updated reason");
  });

  it("does not duplicate suppressions from nested TypeSpec projects", async () => {
    const repoRoot = await initTempRepo();
    tempRepos.push(repoRoot);

    const parentSpecPath = "specification/demo/resource-manager/Microsoft.Demo";
    const childSpecPath = `${parentSpecPath}/Demo`;
    await mkdir(path.join(repoRoot, childSpecPath), { recursive: true });

    await writeFile(
      path.join(repoRoot, parentSpecPath, "tspconfig.yaml"),
      "linter:\n  disable: {}\n",
    );
    await writeFile(path.join(repoRoot, parentSpecPath, "main.tsp"), "namespace Demo.Parent;\n");
    await writeFile(
      path.join(repoRoot, childSpecPath, "tspconfig.yaml"),
      "linter:\n  disable: {}\n",
    );
    await writeFile(path.join(repoRoot, childSpecPath, "main.tsp"), "namespace Demo.Child;\n");

    git(repoRoot, ["add", "."]);
    git(repoRoot, ["commit", "-m", "base"]);
    const baseRevision = git(repoRoot, ["rev-parse", "HEAD"]);

    await writeFile(
      path.join(repoRoot, parentSpecPath, "main.tsp"),
      `namespace Demo.Parent;

#suppress "@azure-tools/rule-parent" "parent reason"
model ParentWidget {}
`,
    );
    await writeFile(
      path.join(repoRoot, childSpecPath, "main.tsp"),
      `namespace Demo.Child;

#suppress "@azure-tools/rule-child" "child reason"
model ChildWidget {}
`,
    );

    git(repoRoot, ["add", "."]);
    git(repoRoot, ["commit", "-m", "head"]);
    const headRevision = git(repoRoot, ["rev-parse", "HEAD"]);

    const report = await analyzeTypeSpecSuppressions({
      cwd: repoRoot,
      baseRevision,
      headRevision,
      specPaths: [parentSpecPath, childSpecPath],
    });

    expect(report.counts).toEqual({
      specs: 2,
      base: 0,
      head: 2,
      new: 2,
      removed: 0,
      changed: 0,
      unchanged: 0,
    });
    expect(report.newSuppressions.map((suppression) => suppression.ruleName)).toEqual([
      "@azure-tools/rule-parent",
      "@azure-tools/rule-child",
    ]);
    expect(report.specs[0].headSuppressions.map((suppression) => suppression.ruleName)).toEqual([
      "@azure-tools/rule-parent",
    ]);
    expect(report.specs[1].headSuppressions.map((suppression) => suppression.ruleName)).toEqual([
      "@azure-tools/rule-child",
    ]);
  });

  it("preserves suppressions when a TypeSpec project directory is renamed", async () => {
    const repoRoot = await initTempRepo();
    tempRepos.push(repoRoot);

    const baseSpecPath = "specification/demo/old/Demo";
    const headSpecPath = "specification/demo/new/Demo";
    const baseSpecFolder = path.join(repoRoot, baseSpecPath);
    await mkdir(baseSpecFolder, { recursive: true });
    await writeFile(
      path.join(baseSpecFolder, "tspconfig.yaml"),
      `linter:
  disable:
    "@azure-tools/rule-config": "existing config reason"
`,
    );
    await writeFile(
      path.join(baseSpecFolder, "main.tsp"),
      `namespace Demo;

model Widget {
  #suppress "@azure-tools/rule-inline" "existing inline reason"
  name: string;
}
`,
    );

    git(repoRoot, ["add", "."]);
    git(repoRoot, ["commit", "-m", "base"]);
    const baseRevision = git(repoRoot, ["rev-parse", "HEAD"]);

    await mkdir(path.dirname(path.join(repoRoot, headSpecPath)), { recursive: true });
    git(repoRoot, ["mv", baseSpecPath, headSpecPath]);
    git(repoRoot, ["commit", "-m", "move project"]);
    const headRevision = git(repoRoot, ["rev-parse", "HEAD"]);

    const report = await analyzeTypeSpecSuppressions({
      cwd: repoRoot,
      baseRevision,
      headRevision,
      specPaths: [headSpecPath],
    });

    expect(report.requiresApproval).toBe(false);
    expect(report.counts).toEqual({
      specs: 1,
      base: 2,
      head: 2,
      new: 0,
      removed: 0,
      changed: 0,
      unchanged: 2,
    });
    expect(report.specs[0].baseSuppressions.map((suppression) => suppression.sourceFile)).toEqual([
      `${headSpecPath}/main.tsp`,
      `${headSpecPath}/tspconfig.yaml`,
    ]);

    await writeFile(
      path.join(repoRoot, headSpecPath, "main.tsp"),
      `namespace Demo;

model Widget {
  #suppress "@azure-tools/rule-inline" "existing inline reason"
  name: string;
  #suppress "@azure-tools/rule-new" "new suppression after move"
  description: string;
}
`,
    );
    git(repoRoot, ["add", "."]);
    git(repoRoot, ["commit", "-m", "add suppression after move"]);
    const suppressionHeadRevision = git(repoRoot, ["rev-parse", "HEAD"]);

    const changedReport = await analyzeTypeSpecSuppressions({
      cwd: repoRoot,
      baseRevision,
      headRevision: suppressionHeadRevision,
      specPaths: [headSpecPath],
    });

    expect(changedReport.requiresApproval).toBe(true);
    expect(changedReport.counts).toEqual({
      specs: 1,
      base: 2,
      head: 3,
      new: 1,
      removed: 0,
      changed: 0,
      unchanged: 2,
    });
    expect(changedReport.newSuppressions.map((suppression) => suppression.ruleName)).toEqual([
      "@azure-tools/rule-new",
    ]);
  }, 60_000);

  it("preserves unscoped suppressions when a TypeSpec file is renamed", async () => {
    const repoRoot = await initTempRepo();
    tempRepos.push(repoRoot);

    const specPath = "specification/demo/Demo";
    const specFolder = path.join(repoRoot, specPath);
    const baseFilePath = path.join(specFolder, "back-compatible.tsp");
    const headFilePath = path.join(specFolder, "compatibility.tsp");
    await mkdir(specFolder, { recursive: true });
    await writeFile(path.join(specFolder, "tspconfig.yaml"), "linter:\n  disable: {}\n");
    await writeFile(
      baseFilePath,
      `model Widget {
  name: string;
  description: string;
}

#suppress "@azure-tools/rule-existing" "existing compatibility suppression"
@@Legacy.flattenProperty(Widget.name);
`,
    );

    git(repoRoot, ["add", "."]);
    git(repoRoot, ["commit", "-m", "base"]);
    const baseRevision = git(repoRoot, ["rev-parse", "HEAD"]);

    git(repoRoot, ["mv", baseFilePath, headFilePath]);
    git(repoRoot, ["commit", "-m", "rename compatibility file"]);
    const renamedRevision = git(repoRoot, ["rev-parse", "HEAD"]);

    const renamedReport = await analyzeTypeSpecSuppressions({
      cwd: repoRoot,
      baseRevision,
      headRevision: renamedRevision,
      specPaths: [specPath],
    });

    expect(renamedReport.requiresApproval).toBe(false);
    expect(renamedReport.counts).toEqual({
      specs: 1,
      base: 1,
      head: 1,
      new: 0,
      removed: 0,
      changed: 0,
      unchanged: 1,
    });
    expect(renamedReport.specs[0].baseSuppressions[0].sourceFile).toBe(
      `${specPath}/compatibility.tsp`,
    );

    await writeFile(
      headFilePath,
      `model Widget {
  name: string;
  description: string;
}

#suppress "@azure-tools/rule-existing" "existing compatibility suppression"
@@Legacy.flattenProperty(Widget.name);

#suppress "@azure-tools/rule-new" "new compatibility suppression"
@@Legacy.flattenProperty(Widget.description);
`,
    );
    git(repoRoot, ["add", "."]);
    git(repoRoot, ["commit", "-m", "add suppression after file rename"]);
    const suppressionHeadRevision = git(repoRoot, ["rev-parse", "HEAD"]);

    const changedReport = await analyzeTypeSpecSuppressions({
      cwd: repoRoot,
      baseRevision,
      headRevision: suppressionHeadRevision,
      specPaths: [specPath],
    });

    expect(changedReport.requiresApproval).toBe(true);
    expect(changedReport.counts).toEqual({
      specs: 1,
      base: 1,
      head: 2,
      new: 1,
      removed: 0,
      changed: 0,
      unchanged: 1,
    });
    expect(changedReport.newSuppressions.map((suppression) => suppression.ruleName)).toEqual([
      "@azure-tools/rule-new",
    ]);
  }, 60_000);

  it("omits checkedSuppressions in legacy mode (no checkRules)", async () => {
    const repoRoot = await initTempRepo();
    tempRepos.push(repoRoot);
    const { specPath, baseRevision, headRevision } = await setupBaseAndHead(repoRoot);

    const report = await analyzeTypeSpecSuppressions({
      cwd: repoRoot,
      baseRevision,
      headRevision,
      specPaths: [specPath],
    });

    expect(report.checkRules).toBeUndefined();
    expect(report.checkedSuppressions).toBeUndefined();
    expect(report.requiresApproval).toBe(true);
  });

  it("scopes checkedSuppressions to the provided rules while keeping the full diff", async () => {
    const repoRoot = await initTempRepo();
    tempRepos.push(repoRoot);
    const { specPath, baseRevision, headRevision } = await setupBaseAndHead(repoRoot);

    const report = await analyzeTypeSpecSuppressions({
      cwd: repoRoot,
      baseRevision,
      headRevision,
      specPaths: [specPath],
      checkRules: ["@azure-tools/rule-new-config", "@azure-tools/rule-config"],
    });

    // Full diff is preserved at the top level.
    expect(report.requiresApproval).toBe(true);
    expect(report.newSuppressions).toHaveLength(2);
    expect(report.changedSuppressions).toHaveLength(1);

    // Checked block only contains the listed rules (exact full-name match).
    expect(report.checkRules).toEqual(["@azure-tools/rule-config", "@azure-tools/rule-new-config"]);
    expect(report.checkedSuppressions).toBeDefined();
    expect(report.checkedSuppressions?.requiresApproval).toBe(true);
    expect(report.checkedSuppressions?.counts).toEqual({ new: 1, removed: 0, changed: 1 });
    expect(report.checkedSuppressions?.newSuppressions.map((s) => s.ruleName)).toEqual([
      "@azure-tools/rule-new-config",
    ]);
    expect(report.checkedSuppressions?.changedSuppressions).toHaveLength(1);
    expect(report.checkedSuppressions?.changedSuppressions[0].after.ruleName).toBe(
      "@azure-tools/rule-config",
    );
  });

  it("emits an empty checkedSuppressions block (no approval) for an empty rule list", async () => {
    const repoRoot = await initTempRepo();
    tempRepos.push(repoRoot);
    const { specPath, baseRevision, headRevision } = await setupBaseAndHead(repoRoot);

    const report = await analyzeTypeSpecSuppressions({
      cwd: repoRoot,
      baseRevision,
      headRevision,
      specPaths: [specPath],
      checkRules: [],
    });

    // Checked-only mode is active even with zero rules, but nothing is gated.
    expect(report.checkRules).toEqual([]);
    expect(report.checkedSuppressions).toBeDefined();
    expect(report.checkedSuppressions?.requiresApproval).toBe(false);
    expect(report.checkedSuppressions?.newSuppressions).toHaveLength(0);
    expect(report.checkedSuppressions?.changedSuppressions).toHaveLength(0);
    expect(report.checkedSuppressions?.counts).toEqual({ new: 0, removed: 0, changed: 0 });
  });

  it("enriches known TypeSpec Azure rules with documentation metadata", async () => {
    const repoRoot = await initTempRepo();
    tempRepos.push(repoRoot);

    const specPath = "specification/demo/resource-manager/Microsoft.Demo/Demo";
    const specFolder = path.join(repoRoot, specPath);
    await mkdir(specFolder, { recursive: true });

    await writeFile(
      path.join(specFolder, "tspconfig.yaml"),
      `linter:
  disable:
    "@azure-tools/typespec-azure-core/no-rpc-path-params": "approved for demo"
`,
    );
    await writeFile(path.join(specFolder, "main.tsp"), "namespace Demo;\n");

    git(repoRoot, ["add", "."]);
    git(repoRoot, ["commit", "-m", "base"]);
    const baseRevision = git(repoRoot, ["rev-parse", "HEAD"]);

    await writeFile(
      path.join(specFolder, "main.tsp"),
      `namespace Demo;

interface Widgets {
  #suppress "@azure-tools/typespec-azure-core/rpc-operation-request-body" "approved for demo"
  read(): void;
}
`,
    );

    git(repoRoot, ["add", "."]);
    git(repoRoot, ["commit", "-m", "head"]);
    const headRevision = git(repoRoot, ["rev-parse", "HEAD"]);

    const report = await analyzeTypeSpecSuppressions({
      cwd: repoRoot,
      baseRevision,
      headRevision,
      specPaths: [specPath],
    });

    expect(report.newSuppressions[0].ruleMetadata).toMatchObject({
      packageName: "@azure-tools/typespec-azure-core",
      localRuleName: "rpc-operation-request-body",
      documentationUrl:
        "https://azure.github.io/typespec-azure/docs/libraries/azure-core/rules/rpc-operation-request-body",
    });
  });
});
