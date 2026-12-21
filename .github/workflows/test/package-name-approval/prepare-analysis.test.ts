import { execFileSync } from "node:child_process";
import { copyFile, mkdir, mkdtemp, readFile, rm, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { pathToFileURL } from "node:url";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";
import prepareAnalysis from "../../src/package-name-approval/prepare-analysis.ts";

describe("prepare package-name analysis", () => {
  let directory: string;
  let repo: string;
  let config: string;
  let base: string;
  let preparePath: string;
  let core: ReturnType<typeof createMockCore>;
  let context: ReturnType<typeof createMockContext>;

  function git(...args: string[]): string {
    return execFileSync(
      "git",
      ["-c", "user.name=Test", "-c", "user.email=test@example.com", ...args],
      { cwd: repo, encoding: "utf8", stdio: ["ignore", "pipe", "pipe"] },
    ).trim();
  }

  function commit(): string {
    git("add", ".");
    git("commit", "-qm", "Fixture");
    return git("rev-parse", "HEAD");
  }

  function checkoutMerge(): void {
    const merge = git(
      "commit-tree",
      git("write-tree"),
      "-p",
      base,
      "-p",
      git("rev-parse", "HEAD"),
      "-m",
      "Merge",
    );
    git("checkout", "-q", "--detach", merge);
  }

  function run() {
    return prepareAnalysis({ github: createMockGithub(), context, core });
  }

  beforeEach(async () => {
    directory = await mkdtemp(join(tmpdir(), "package-name-analysis-"));
    repo = join(directory, "repo");
    config = join(
      repo,
      "specification",
      "ai-foundry",
      "data-plane",
      "Foundry",
      "src",
      "responses",
      "tspconfig.yaml",
    );
    await mkdir(dirname(config), { recursive: true });
    await writeFile(config, "original\n");
    await writeFile(join(repo, "README.md"), "original\n");
    preparePath = join(
      repo,
      ".github",
      "workflows",
      "src",
      "package-name-approval",
      "prepare-analysis.ts",
    );
    await mkdir(dirname(preparePath), { recursive: true });
    await copyFile(
      new URL("../../src/package-name-approval/prepare-analysis.ts", import.meta.url),
      preparePath,
    );
    git("init", "-q");
    base = commit();
    core = createMockCore();
    context = createMockContext();
    context.payload = { pull_request: { number: 42 }, action: "synchronize" };
    vi.stubEnv("GITHUB_WORKSPACE", repo);
    vi.stubEnv("RUNNER_TEMP", directory);
  });

  afterEach(async () => {
    vi.unstubAllEnvs();
    await rm(directory, { recursive: true, force: true });
  });

  it.each([false, true])(
    "publishes empty results without analysis after a full revert (%s)",
    async (revert) => {
      if (revert) {
        await writeFile(config, "changed\n");
        commit();
        await writeFile(config, "original\n");
      }
      await writeFile(join(repo, "README.md"), "changed\n");
      commit();
      checkoutMerge();

      git("sparse-checkout", "set", ".github");
      const outputs: unknown = JSON.parse(
        execFileSync(
          process.execPath,
          [
            "--input-type=module",
            "-e",
            `
      const { default: prepare } = await import(${JSON.stringify(pathToFileURL(preparePath).href)});
      const outputs = {};
      await prepare({
        context: { payload: { pull_request: { number: 42 } } },
        core: { info() {}, setOutput(name, value) { outputs[name] = value; } },
      });
      console.log(JSON.stringify(outputs));
    `,
          ],
          { cwd: repo, encoding: "utf8" },
        ),
      );

      expect(outputs).toMatchObject({ requires_analysis: false, results: "true" });
      expect(
        JSON.parse(await readFile(join(directory, "package-name-results.json"), "utf8")),
      ).toEqual({
        projects: [],
        prNumber: 42,
      });
    },
  );

  it("requires full analysis for a retained config change without publishing empty results", async () => {
    await writeFile(config, "changed\n");
    commit();
    checkoutMerge();

    await run();

    expect(core.setOutput).toHaveBeenCalledExactlyOnceWith("requires_analysis", true);
    await expect(readFile(join(directory, "package-name-results.json"))).rejects.toMatchObject({
      code: "ENOENT",
    });
  });

  it("fails explicitly rather than publishing empty results when the diff cannot be read", async () => {
    await expect(run()).rejects.toThrow("Unable to check package-name configuration changes");
    expect(core.setOutput).not.toHaveBeenCalled();
  });
});
