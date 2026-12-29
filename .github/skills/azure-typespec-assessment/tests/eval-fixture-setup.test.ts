import { execFileSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { expect, test } from "vitest";

const setup = fileURLToPath(new URL("../evals/fixtures/_shared/setup.ts", import.meta.url));
const project = "specification/widget/resource-manager/Microsoft.Widget/Widget";

test.each(["workspace snapshot", "standalone inputs"])(
  "initializes %s without staging unrelated files",
  (mode) => {
    const root = fs.mkdtempSync(path.join(os.tmpdir(), "assessment-fixture-setup-"));
    const fixture = path.join(root, "eval-fixture");
    const inputs = mode === "workspace snapshot" ? path.join(fixture, "workspace-inputs") : fixture;
    const env: NodeJS.ProcessEnv = {
      ...process.env,
      GIT_CONFIG_NOSYSTEM: "1",
      GIT_CONFIG_GLOBAL: path.join(root, "no-global-config"),
    };
    delete env.GIT_DIR;
    delete env.GIT_WORK_TREE;
    try {
      for (const dir of [
        inputs,
        path.join(fixture, "base"),
        path.join(fixture, "head"),
        path.join(root, ".github"),
      ]) {
        fs.mkdirSync(dir, { recursive: true });
      }
      fs.copyFileSync(setup, path.join(fixture, "setup.ts"));
      fs.writeFileSync(path.join(fixture, ".gitignore"), "/eval-fixture/\n");
      for (const file of ["package.json", "pnpm-lock.yaml", "pnpm-workspace.yaml"]) {
        fs.writeFileSync(
          path.join(inputs, file),
          file === "package.json" ? '{"type":"module"}' : "test\n",
        );
      }
      if (mode === "workspace snapshot") {
        fs.mkdirSync(path.join(inputs, ".github", "dependency"), { recursive: true });
        fs.writeFileSync(path.join(inputs, ".github", "dependency", "package.json"), "{}");
      }
      fs.writeFileSync(path.join(root, ".github", "unrelated"), "preserve");
      fs.writeFileSync(path.join(fixture, "base", "model.tsp"), "baseline");
      fs.writeFileSync(path.join(fixture, "head", "model.tsp"), "target");

      execFileSync(process.execPath, [path.join(fixture, "setup.ts")], { cwd: root, env });
      const git = (...args: string[]) =>
        execFileSync("git", args, { cwd: root, env, encoding: "utf8" });
      expect(git("show", `origin/main:${project}/model.tsp`)).toBe("baseline");
      expect(git("show", `HEAD:${project}/model.tsp`)).toBe("target");
      expect(git("ls-files")).not.toContain(".github/unrelated");
      if (mode === "workspace snapshot") {
        expect(git("ls-files")).toContain(".github/dependency/package.json");
      }
    } finally {
      fs.rmSync(root, { recursive: true, force: true });
    }
  },
);
