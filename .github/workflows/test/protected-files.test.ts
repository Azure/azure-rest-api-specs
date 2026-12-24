import { mkdir, mkdtemp, rename, rm, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { simpleGit } from "simple-git";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { getChangedFiles } from "../../shared/src/changed-files.ts";
import { checkProtectedFiles } from "../src/protected-files.ts";
import { createMockContext, createMockCore } from "@azure-tools/github-core/test/mocks";

vi.mock("../../shared/src/changed-files.ts", () => ({ getChangedFiles: vi.fn() }));

function setup() {
  const context = createMockContext();
  context.eventName = "pull_request";
  context.actor = "spec-author";
  context.payload = { pull_request: { number: 1, user: { login: "spec-author" } } };
  const core = createMockCore();
  return { core, context, run: () => checkProtectedFiles({ context, core }) };
}

describe("Protected Files", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    vi.mocked(getChangedFiles).mockResolvedValue([]);
  });

  it.each(
    [
      [],
      ["specification/widgets/main.tsp"],
      [".github/CODEOWNERS"],
      [".github/protected-labels.yml"],
      [".github/new-policy.yml"],
      ["package.json", "pnpm-lock.yaml"],
      [".github/workflows/protected-files.yaml"],
      ["eng/tools/example/package.json"],
      ["new-directory/config.json", "README.md"],
      [".github/skills/custom/SKILL.md"],
      [".github/skills/custom/nested/file.ts"],
      [".github/skills/custom/azsdk-common-example/SKILL.md"],
      [".github/skills/azsdk-custom/SKILL.md"],
      ["eng/common-other/script.ps1"],
    ].map((files) => ({ files })),
  )("leaves repository-managed changes $files to code-owner review", async ({ files }) => {
    const { core, run } = setup();
    vi.mocked(getChangedFiles).mockResolvedValue(files);
    expect((await run()).conclusion).toBe("success");
    expect(core.error).not.toHaveBeenCalled();
    expect(core.setFailed).not.toHaveBeenCalled();
    expect(core.info).toHaveBeenCalledWith("No changes to synchronized files.");
  });

  it("reports only synchronized files in a mixed PR", async () => {
    const { core, run } = setup();
    vi.mocked(getChangedFiles).mockResolvedValue([
      ".github/protected-labels.yml",
      "specification/widgets/main.tsp",
      ".github/skills/azsdk-common-example/SKILL.md",
      ".github/workflows/test.yaml",
      "eng/common/script.ps1",
    ]);
    const result = await run();
    expect(result.conclusion).toBe("failure");
    expect(core.error).toHaveBeenCalledTimes(2);
    expect(core.error).toHaveBeenNthCalledWith(1, expect.any(String), {
      file: ".github/skills/azsdk-common-example/SKILL.md",
    });
    expect(core.error).toHaveBeenNthCalledWith(2, expect.any(String), {
      file: "eng/common/script.ps1",
    });
    expect(result.summary).not.toContain(".github/protected-labels.yml");
    expect(result.summary).not.toContain(".github/workflows/test.yaml");
    expect(core.setFailed).toHaveBeenCalledWith(
      "Make changes to synchronized files in Azure/azure-sdk-tools. See https://aka.ms/ci-fix#protected-files.",
    );
  });

  it.each([
    "eng/common/script.ps1",
    "eng/common",
    ".github/skills/azsdk-common-example/SKILL.md",
    ".github/skills/azsdk-common-example",
    ".github/skills/azsdk-common-example/.hidden/config.json",
    ".GITHUB/SKILLS/AZSDK-COMMON-EXAMPLE/SKILL.md",
    "eng/common/.hidden",
  ])("directs synced changes in %s to their source repository", async (file) => {
    const { core, run } = setup();
    vi.mocked(getChangedFiles).mockResolvedValue([file]);
    expect((await run()).conclusion).toBe("failure");
    expect(core.error).toHaveBeenCalledWith(
      `File '${file}' is synced from Azure/azure-sdk-tools. Remove this change from your PR and make the change in Azure/azure-sdk-tools instead.`,
      { file },
    );
  });

  it.each([
    { from: "eng/common/test.ps1", to: undefined },
    {
      from: "eng/common/test.ps1",
      to: "specification/widgets/test.ps1",
    },
    {
      from: "specification/widgets/test.ps1",
      to: "eng/common/test.ps1",
    },
    {
      from: "eng/common/old.ps1",
      to: "eng/common/new.ps1",
    },
  ])("blocks synchronized deletions and renames: $from -> $to", async ({ from, to }) => {
    const directory = await mkdtemp(join(tmpdir(), "protected-files-"));
    try {
      const git = simpleGit(directory);
      await git.init();
      await git.addConfig("user.name", "Test");
      await git.addConfig("user.email", "test@example.com");
      await git.addConfig("commit.gpgsign", "false");
      await mkdir(dirname(join(directory, from)), { recursive: true });
      await writeFile(join(directory, from), "test content\n");
      await git.add(["--all"]);
      await git.commit("Initial file");
      if (to) {
        await mkdir(dirname(join(directory, to)), { recursive: true });
        await rename(join(directory, from), join(directory, to));
      } else {
        await rm(join(directory, from));
      }
      await git.add(["--all"]);
      await git.commit("Change file");

      const actual = await vi.importActual<typeof import("../../shared/src/changed-files.ts")>(
        "../../shared/src/changed-files.ts",
      );
      vi.mocked(getChangedFiles).mockImplementationOnce((options) =>
        actual.getChangedFiles({ ...options, cwd: directory }),
      );
      const { core, run } = setup();
      expect((await run()).conclusion).toBe("failure");
      for (const file of [from, to].filter((file) => file?.startsWith("eng/common/"))) {
        expect(core.error).toHaveBeenCalledWith(expect.any(String), { file });
      }
      expect(core.setFailed).toHaveBeenCalledOnce();
    } finally {
      await rm(directory, { recursive: true, force: true });
    }
  });

  it("propagates diff errors instead of passing", async () => {
    const { core, run } = setup();
    const error = new Error("Unable to read the merge parent");
    vi.mocked(getChangedFiles).mockRejectedValueOnce(error);
    await expect(run()).rejects.toThrow(error);
    expect(core.info).not.toHaveBeenCalledWith("No changes to synchronized files.");
  });

  it("rejects non-PR events", async () => {
    const { context, run } = setup();
    context.eventName = "workflow_dispatch";
    await expect(run()).rejects.toThrow("Unsupported event for Protected Files");
    expect(getChangedFiles).not.toHaveBeenCalled();
  });

  it("does not require or consult the PR author", async () => {
    const { context, run } = setup();
    context.payload = {};
    vi.mocked(getChangedFiles).mockResolvedValue([".github/protected-labels.yml"]);
    expect((await run()).conclusion).toBe("success");
    expect(getChangedFiles).toHaveBeenCalledOnce();
  });
});
