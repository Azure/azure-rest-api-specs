import type { GitHubScriptArgs } from "@azure-tools/github-core/github";
import { existsSync } from "node:fs";
import { writeFile } from "node:fs/promises";
import { dirname, join, resolve } from "node:path";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { getChangedFilesStatuses } from "../../../shared/src/changed-files.ts";
import {
  generateTypeSpecMetadata,
  type TypeSpecMetadata,
} from "../../../shared/src/typespec-metadata.ts";
import detectNamespaces from "../../src/package-name-approval/detect-namespaces.ts";
import { PackageNameResultsSchema } from "../../src/package-name-approval/project-reviews.ts";
import {
  loadFormatRules,
  validateAllNamespaces,
} from "../../src/package-name-approval/validate-format.ts";
import { createMockContext, createMockCore } from "@azure-tools/github-core/test/mocks";

vi.mock("node:fs/promises", async (importOriginal) => ({
  ...(await importOriginal<typeof import("node:fs/promises")>()),
  writeFile: vi.fn(),
}));
vi.mock("node:fs", async (importOriginal) => ({
  ...(await importOriginal<typeof import("node:fs")>()),
  existsSync: vi.fn(),
}));
vi.mock("../../../shared/src/typespec-metadata.ts", () => ({
  generateTypeSpecMetadata: vi.fn(),
}));
vi.mock("../../../shared/src/changed-files.ts", async (importOriginal) => ({
  ...(await importOriginal<typeof import("../../../shared/src/changed-files.ts")>()),
  getChangedFilesStatuses: vi.fn(),
}));
vi.mock("../../src/package-name-approval/validate-format.ts", () => ({
  loadFormatRules: vi.fn(),
  validateAllNamespaces: vi.fn(),
}));

const file = "specification/compute/Compute.Management/tspconfig.yaml";
const workspace = resolve("head-checkout");
const baseRefDir = resolve("base-checkout");
const runnerTemp = resolve("runner-temp");
let core: ReturnType<typeof createMockCore>;
let context: ReturnType<typeof createMockContext>;

function args(): GitHubScriptArgs {
  const input: Partial<GitHubScriptArgs> = { context, core };
  return input as GitHubScriptArgs;
}

function mockFileStatuses(
  modifications: string[],
  extra: { additions?: string[]; renames?: { from: string; to: string }[] } = {},
) {
  vi.mocked(getChangedFilesStatuses).mockResolvedValue({
    additions: extra.additions ?? [],
    modifications,
    deletions: [],
    renames: extra.renames ?? [],
    total: modifications.length + (extra.additions?.length ?? 0) + (extra.renames?.length ?? 0),
  });
}

function metadata(
  languages: Record<string, Array<{ packageName?: string; namespace?: string }>> = {
    csharp: [
      { packageName: "Azure.ResourceManager.Compute", namespace: "Azure.ResourceManager.Compute" },
    ],
  },
  type: "management" | "data" = "management",
): TypeSpecMetadata {
  return {
    emitterVersion: "0.4.0",
    generatedAt: "2026-01-01T00:00:00Z",
    typespec: { namespace: "Test", type },
    languages: Object.fromEntries(
      Object.entries(languages).map(([language, entries]) => [
        language,
        entries.map((entry) => ({ emitterName: `test-${language}`, ...entry })),
      ]),
    ),
  };
}

function writtenResults() {
  const data = vi.mocked(writeFile).mock.lastCall?.[1];
  if (typeof data !== "string") throw new Error("Expected a JSON result artifact");
  return PackageNameResultsSchema.parse(JSON.parse(data));
}

describe("detect-namespaces", () => {
  beforeEach(() => {
    vi.resetAllMocks();
    vi.stubEnv("GITHUB_WORKSPACE", workspace);
    vi.stubEnv("BASE_REF_DIR", baseRefDir);
    vi.stubEnv("RUNNER_TEMP", runnerTemp);
    core = createMockCore();
    context = createMockContext();
    context.payload = { pull_request: { number: 42 }, action: "opened" };
    vi.mocked(existsSync).mockReturnValue(true);
    vi.mocked(loadFormatRules).mockResolvedValue(null);
    vi.mocked(validateAllNamespaces).mockReturnValue([]);
    vi.mocked(generateTypeSpecMetadata).mockResolvedValue(metadata());
    mockFileStatuses([], { additions: [file] });
  });

  afterEach(() => vi.unstubAllEnvs());

  it("publishes a single project using the same contract as multiple projects", async () => {
    vi.mocked(generateTypeSpecMetadata).mockResolvedValue(
      metadata({
        csharp: [
          {
            packageName: "Azure.ResourceManager.Compute",
            namespace: "Azure.ResourceManager.Compute",
          },
        ],
        java: [
          {
            packageName: "azure-resourcemanager-compute",
            namespace: "com.azure.resourcemanager.compute",
          },
        ],
        python: [{ packageName: "azure-mgmt-compute" }],
        typescript: [{ packageName: "@azure/arm-compute" }],
      }),
    );
    await detectNamespaces(args());
    const packageNames = {
      dotnet: "Azure.ResourceManager.Compute",
      java: "azure-resourcemanager-compute",
      python: "azure-mgmt-compute",
      typescript: "@azure/arm-compute",
    };
    const namespaces = {
      dotnet: "Azure.ResourceManager.Compute",
      java: "com.azure.resourcemanager.compute",
    };
    expect(writtenResults()).toEqual({
      projects: [
        {
          typespecPath: "specification/compute/Compute.Management",
          namespacesFound: packageNames,
          namespaces,
          allConfiguredPackageNames: packageNames,
          allConfiguredNamespaces: namespaces,
          formatResults: [],
          isMgmt: true,
          isDataPlane: false,
        },
      ],
      prNumber: 42,
    });
    expect(core.setOutput).toHaveBeenCalledWith("results", "true");
    expect(core.setOutput).toHaveBeenCalledWith(
      "results_path",
      join(runnerTemp, "package-name-results.json"),
    );
  });

  it("detects data-plane names without running management-plane format validation", async () => {
    vi.mocked(generateTypeSpecMetadata).mockResolvedValue(
      metadata(
        {
          python: [{ packageName: "azure-compute" }],
        },
        "data",
      ),
    );
    await detectNamespaces(args());
    expect(writtenResults().projects).toMatchObject([{ isMgmt: false, isDataPlane: true }]);
    expect(validateAllNamespaces).not.toHaveBeenCalled();
  });

  it("publishes a PR-matched empty result for unrelated changes", async () => {
    mockFileStatuses(["specification/compute/readme.md"]);
    await detectNamespaces(args());
    expect(generateTypeSpecMetadata).not.toHaveBeenCalled();
    expect(writtenResults()).toEqual({ projects: [], prNumber: 42 });
    expect(loadFormatRules).not.toHaveBeenCalled();
  });

  it.each(["main.tsp", "client.tsp"])(
    "passes the %s entrypoint, timeout, logger, and each checkout",
    async (entrypoint) => {
      mockFileStatuses([file]);
      if (entrypoint === "client.tsp") {
        vi.mocked(existsSync).mockImplementation((path) => !String(path).endsWith("main.tsp"));
      }
      await detectNamespaces(args());
      expect(generateTypeSpecMetadata).toHaveBeenCalledTimes(2);
      for (const [index, checkout] of [workspace, baseRefDir].entries()) {
        const folder = dirname(join(checkout, file));
        expect(generateTypeSpecMetadata).toHaveBeenNthCalledWith(index + 1, folder, {
          entrypoint: join(folder, entrypoint),
          timeout: 120_000,
          logger: core,
        });
      }
      expect(writtenResults()).toEqual({ projects: [], prNumber: 42 });
    },
  );

  it("skips a head project with neither entrypoint", async () => {
    vi.mocked(existsSync).mockReturnValue(false);
    await detectNamespaces(args());
    expect(generateTypeSpecMetadata).not.toHaveBeenCalled();
    expect(core.warning).toHaveBeenCalledWith(expect.stringContaining("no main.tsp or client.tsp"));
    expect(writtenResults()).toEqual({ projects: [], prNumber: 42 });
  });

  it("filters unchanged names while retaining all configured names in the artifact", async () => {
    mockFileStatuses([file]);
    vi.mocked(generateTypeSpecMetadata)
      .mockResolvedValueOnce(
        metadata({
          csharp: [{ packageName: "Azure.Compute" }],
          typescript: [{ packageName: "@azure/arm-compute-v2", namespace: "Azure.Compute" }],
        }),
      )
      .mockResolvedValueOnce(
        metadata({
          csharp: [{ packageName: "Azure.Compute" }],
          typescript: [{ packageName: "@azure/arm-compute" }],
        }),
      );
    await detectNamespaces(args());
    expect(writtenResults().projects).toMatchObject([
      {
        namespacesFound: { typescript: "@azure/arm-compute-v2" },
        namespaces: { typescript: "Azure.Compute" },
        allConfiguredPackageNames: { dotnet: "Azure.Compute", typescript: "@azure/arm-compute-v2" },
      },
    ]);
    expect(core.info).toHaveBeenCalledWith(
      expect.stringContaining("Package name unchanged for dotnet"),
    );
  });

  it("does not compile a base version for additions", async () => {
    await detectNamespaces(args());
    expect(generateTypeSpecMetadata).toHaveBeenCalledTimes(1);
    expect(core.setOutput).toHaveBeenCalledWith("results", "true");
  });

  it("keeps proposals and configured names with their owning projects", async () => {
    const otherFile = "specification/storage/Storage.Management/tspconfig.yaml";
    mockFileStatuses([], { additions: [file, otherFile] });
    vi.mocked(generateTypeSpecMetadata)
      .mockResolvedValueOnce(metadata())
      .mockResolvedValueOnce(metadata({ python: [{ packageName: "azure-mgmt-storage" }] }));
    await detectNamespaces(args());
    expect(writtenResults()).toMatchObject({
      projects: [
        {
          typespecPath: "specification/compute/Compute.Management",
          namespacesFound: { dotnet: "Azure.ResourceManager.Compute" },
          allConfiguredPackageNames: { dotnet: "Azure.ResourceManager.Compute" },
        },
        {
          typespecPath: "specification/storage/Storage.Management",
          namespacesFound: { python: "azure-mgmt-storage" },
          allConfiguredPackageNames: { python: "azure-mgmt-storage" },
        },
      ],
    });
    expect(core.setOutput).toHaveBeenCalledWith("results", "true");
  });

  it("validates management-plane format for each project's proposal instead of the last name", async () => {
    mockFileStatuses([], {
      additions: [file, "specification/storage/Storage.Management/tspconfig.yaml"],
    });
    vi.mocked(generateTypeSpecMetadata)
      .mockResolvedValueOnce(metadata())
      .mockResolvedValueOnce(
        metadata({ csharp: [{ packageName: "Azure.ResourceManager.Storage" }] }),
      );
    vi.mocked(loadFormatRules).mockResolvedValue({ dotnet: { pattern: "Azure.*" } });
    vi.mocked(validateAllNamespaces).mockImplementation((names) => [
      { language: "dotnet", namespace: names.dotnet, valid: true },
    ]);

    await detectNamespaces(args());

    expect(writtenResults()).toMatchObject({
      projects: [
        { formatResults: [{ namespace: "Azure.ResourceManager.Compute", valid: true }] },
        { formatResults: [{ namespace: "Azure.ResourceManager.Storage", valid: true }] },
      ],
    });
  });

  it("excludes unchanged projects without borrowing their configured names", async () => {
    const otherFile = "specification/storage/Storage.Management/tspconfig.yaml";
    mockFileStatuses([otherFile], { additions: [file] });
    const unchanged = metadata({ python: [{ packageName: "azure-mgmt-storage" }] });
    vi.mocked(generateTypeSpecMetadata)
      .mockResolvedValueOnce(metadata())
      .mockResolvedValueOnce(unchanged)
      .mockResolvedValueOnce(unchanged);
    await detectNamespaces(args());
    expect(writtenResults().projects).toMatchObject([
      {
        typespecPath: "specification/compute/Compute.Management",
        namespacesFound: { dotnet: "Azure.ResourceManager.Compute" },
        allConfiguredPackageNames: {
          dotnet: "Azure.ResourceManager.Compute",
        },
      },
    ]);
  });

  it("retains both Foundry .NET proposals from the #47581 layout", async () => {
    const root = "specification/ai-foundry/data-plane/Foundry/src";
    const responses = `${root}/sdk-csharp-azure-ai-agentserver-responses`;
    const fineTuning = `${root}/sdk-python-azure-ai-finetuningsessions`;
    mockFileStatuses([], {
      additions: [`${responses}/tspconfig.yaml`, `${fineTuning}/tspconfig.yaml`],
    });
    vi.mocked(generateTypeSpecMetadata)
      .mockResolvedValueOnce(
        metadata({ csharp: [{ packageName: "Azure.AI.AgentServer.Responses" }] }, "data"),
      )
      .mockResolvedValueOnce(
        metadata(
          {
            csharp: [{ packageName: "Azure.AI.FineTuningSessions" }],
            java: [{ packageName: "com.azure:azure-ai-finetuningsessions" }],
            python: [{ packageName: "azure-ai-finetuningsessions" }],
            typescript: [{ packageName: "@azure/ai-finetuningsessions" }],
          },
          "data",
        ),
      );

    await detectNamespaces(args());

    expect(writtenResults()).toMatchObject({
      projects: [
        { typespecPath: responses, namespacesFound: { dotnet: "Azure.AI.AgentServer.Responses" } },
        {
          typespecPath: fineTuning,
          namespacesFound: {
            dotnet: "Azure.AI.FineTuningSessions",
            java: "com.azure:azure-ai-finetuningsessions",
            python: "azure-ai-finetuningsessions",
            typescript: "@azure/ai-finetuningsessions",
          },
        },
      ],
    });
  });

  it("rejects mixed-plane proposals before publishing an artifact", async () => {
    mockFileStatuses([], {
      additions: [file, "specification/ai-foundry/data-plane/Foundry/tspconfig.yaml"],
    });
    vi.mocked(generateTypeSpecMetadata)
      .mockResolvedValueOnce(metadata())
      .mockResolvedValueOnce(metadata({ python: [{ packageName: "azure-ai-foundry" }] }, "data"));

    await expect(detectNamespaces(args())).rejects.toThrow("Mixed management-plane and data-plane");
    expect(writeFile).not.toHaveBeenCalled();
    expect(core.setOutput).not.toHaveBeenCalled();
  });

  it("excludes skipped projects from the artifact paths", async () => {
    const skippedFile = "specification/storage/Storage.Management/tspconfig.yaml";
    mockFileStatuses([], { additions: [file, skippedFile] });
    vi.mocked(existsSync).mockImplementation(
      (path) => !String(path).includes("Storage.Management"),
    );
    await detectNamespaces(args());
    expect(writtenResults().projects.map((project) => project.typespecPath)).toEqual([
      "specification/compute/Compute.Management",
    ]);
    expect(generateTypeSpecMetadata).toHaveBeenCalledTimes(1);
  });

  it.each(["missing config", "compile failure"])("treats base %s as new", async (reason) => {
    mockFileStatuses([file]);
    vi.mocked(existsSync).mockImplementation((path) => {
      if (!String(path).startsWith(baseRefDir)) return true;
      return reason === "compile failure";
    });
    if (reason === "compile failure") {
      vi.mocked(generateTypeSpecMetadata)
        .mockResolvedValueOnce(metadata())
        .mockRejectedValueOnce(new Error("base compiler diagnostic"));
    }
    await detectNamespaces(args());
    expect(core.setOutput).toHaveBeenCalledWith("results", "true");
    if (reason === "compile failure") {
      expect(core.warning).toHaveBeenCalledWith(
        expect.stringContaining("base compiler diagnostic"),
      );
    } else {
      expect(generateTypeSpecMetadata).toHaveBeenCalledTimes(1);
    }
  });

  it("propagates head failures without publishing successful results", async () => {
    const error = new Error("head compiler diagnostic");
    vi.mocked(generateTypeSpecMetadata).mockRejectedValue(error);
    await expect(detectNamespaces(args())).rejects.toBe(error);
    expect(writeFile).not.toHaveBeenCalled();
    expect(core.setOutput).not.toHaveBeenCalled();
  });

  it("normalizes the C# emitter alias to dotnet", async () => {
    vi.mocked(generateTypeSpecMetadata).mockResolvedValue(
      metadata({ "http-client-csharp": [{ packageName: "Azure.Compute" }] }),
    );
    await detectNamespaces(args());
    expect(writtenResults().projects).toMatchObject([
      { namespacesFound: { dotnet: "Azure.Compute" } },
    ]);
  });

  it("uses the old path for a renamed base project", async () => {
    const oldPath = "specification/compute/old/tspconfig.yaml";
    mockFileStatuses([], { renames: [{ from: oldPath, to: file }] });
    await detectNamespaces(args());
    const baseFolder = dirname(join(baseRefDir, oldPath));
    expect(generateTypeSpecMetadata).toHaveBeenNthCalledWith(2, baseFolder, {
      entrypoint: join(baseFolder, "main.tsp"),
      timeout: 120_000,
      logger: core,
    });
    expect(writtenResults()).toEqual({ projects: [], prNumber: 42 });
  });

  it("records the current project path for renamed configurations", async () => {
    const oldPath = "specification/compute/old/tspconfig.yaml";
    mockFileStatuses([], { renames: [{ from: oldPath, to: file }] });
    vi.mocked(generateTypeSpecMetadata)
      .mockResolvedValueOnce(metadata())
      .mockResolvedValueOnce(metadata({ csharp: [{ packageName: "Azure.Compute" }] }));
    await detectNamespaces(args());
    expect(writtenResults().projects.map((project) => project.typespecPath)).toEqual([
      "specification/compute/Compute.Management",
    ]);
  });
});
