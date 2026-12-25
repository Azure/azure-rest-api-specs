import { execFileSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { expect, test, vi } from "vitest";
import { stageWorkspaceInputs } from "../evals/pipeline/stage-workspace-inputs.ts";

test("stages tracked and unignored dependency inputs without npm credentials or ignored output", () => {
  const workspace = fs.mkdtempSync(path.join(os.tmpdir(), "assessment-stage-inputs-"));
  const root = path.join(workspace, "repo");
  const output = path.join(workspace, "output");
  fs.mkdirSync(path.join(root, "packages", "local", "dist"), { recursive: true });
  const write = (file: string, text: string) => fs.writeFileSync(path.join(root, file), text);
  vi.stubEnv("GIT_CONFIG_NOSYSTEM", "1");
  vi.stubEnv("GIT_CONFIG_GLOBAL", path.join(workspace, "no-global-config"));
  vi.stubEnv("GIT_DIR", undefined);
  vi.stubEnv("GIT_WORK_TREE", undefined);
  try {
    execFileSync("git", ["init", "--quiet"], { cwd: root });
    write(".gitignore", "dist/\n.npmrc\n");
    write("package.json", JSON.stringify({ dependencies: { local: "workspace:*" } }));
    write("pnpm-workspace.yaml", 'packages:\n  - "packages/*"\n');
    write("pnpm-lock.yaml", "lockfileVersion: '9.0'\n");
    write(".npmrc", "secret");
    write("packages/local/package.json", JSON.stringify({ name: "local" }));
    write("packages/local/source.ts", "export {};");
    write("packages/local/dist/tracked.js", "tracked");
    write("packages/local/dist/generated.js", "generated");
    execFileSync("git", ["add", "--force", ".npmrc", "packages/local/dist/tracked.js"], {
      cwd: root,
    });

    stageWorkspaceInputs(root, output);

    expect(fs.readFileSync(path.join(output, "packages/local/source.ts"), "utf8")).toBe(
      "export {};",
    );
    expect(fs.readFileSync(path.join(output, "packages/local/dist/tracked.js"), "utf8")).toBe(
      "tracked",
    );
    expect(fs.existsSync(path.join(output, "packages/local/dist/generated.js"))).toBe(false);
    expect(fs.existsSync(path.join(output, ".npmrc"))).toBe(false);
  } finally {
    vi.unstubAllEnvs();
    fs.rmSync(workspace, { recursive: true, force: true });
  }
});
