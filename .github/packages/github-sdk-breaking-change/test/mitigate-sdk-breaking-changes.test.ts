import { mkdir, readFile, rm, writeFile } from "node:fs/promises";
import { join } from "node:path";
import type { ExecFileOptions, ExecResult } from "@azure-tools/specs-shared/exec";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { parse } from "yaml";

const { execFileMock } = vi.hoisted(() => ({
  execFileMock:
    vi.fn<(file: string, args?: string[], options?: ExecFileOptions) => Promise<ExecResult>>(),
}));

vi.mock("@azure-tools/specs-shared/exec", () => ({ execFile: execFileMock }));

import { AnalysisResultSchema, MitigationResultSchema } from "../src/types.ts";
import { mitigateSdkBreakingChanges } from "../src/mitigate-sdk-breaking-changes.ts";
import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";
import {
  SuppressBreakingChanges as commitBreakingChangeSuppressions,
  resolveBreakingChangeStrategies,
} from "../src/resolve-breaking-change-strategies.ts";

let temporaryDirectory: string;
let analysisResultPath: string;
let mitigationResultPath: string;
let specificationRepositoryPath: string;
let core: ReturnType<typeof createMockCore>;
let strategyResultPath: string;

beforeEach(async () => {
  core = createMockCore();
  temporaryDirectory = join(import.meta.dirname, `mitigation-${crypto.randomUUID()}`);
  analysisResultPath = join(temporaryDirectory, "sdk-breaking-change-analysis.json");
  mitigationResultPath = join(temporaryDirectory, "results", "sdk-breaking-change-mitigation.json");
  strategyResultPath = join(temporaryDirectory, "results", "sdk-breaking-change-strategies.json");
  specificationRepositoryPath = join(temporaryDirectory, "specs");
  await mkdir(join(specificationRepositoryPath, "specification", "service", "Widget.Service"), {
    recursive: true,
  });
  await writeFile(
    analysisResultPath,
    JSON.stringify({
      schemaVersion: 1,
      prNumber: 42,
      headSha: "a".repeat(40),
      sdkLanguage: "Java",
      analysisWorkflowUrl: "https://github.com/owner/repo/actions/runs/123",
      status: "success",
      projects: [
        {
          typespecProject: "specification/service/Widget.Service",
          sdkPackage: "armwidget",
          status: "success",
          analysisStatus: "success",
          breakingChanges: [
            {
              id: "model-change",
              breakingChange: "Model changed",
              category: "spec change",
              suggestedFix: "Restore compatibility",
              originBreaks: ["- Model property removed", "- Method signature changed"],
            },
          ],
        },
      ],
    }),
  );

  execFileMock.mockResolvedValue({
    stdout: `${JSON.stringify({
      success: true,
      typeSpecChangesSummary: ["Added client customization"],
    })}\n`,
    stderr: "",
  });
});

describe("breaking-change resolution strategies", () => {
  let github: ReturnType<typeof createMockGithub>;
  const context = createMockContext();

  beforeEach(async () => {
    const analysis = AnalysisResultSchema.parse(
      JSON.parse(await readFile(analysisResultPath, "utf8")),
    );
    analysis.projects[0].breakingChanges[0].originBreaks = [
      "Model property removed",
      "Method signature changed",
    ];
    await writeFile(analysisResultPath, JSON.stringify(analysis));
    github = createMockGithub();
    github.rest.pulls.get.mockResolvedValue({
      data: {
        state: "open",
        head: { sha: "a".repeat(40), ref: "feature", repo: { full_name: "owner/repo" } },
      },
    });
    github.rest.repos.getContent.mockRejectedValue({ status: 404 });
    github.request
      .mockResolvedValueOnce({ data: { tree: { sha: "base-tree" } } })
      .mockResolvedValueOnce({ data: { sha: "next-tree" } })
      .mockResolvedValueOnce({ data: { sha: "b".repeat(40) } })
      .mockResolvedValueOnce({});
  });

  async function resolveStrategies(stdout: string): Promise<void> {
    execFileMock.mockResolvedValue({ stdout, stderr: "" });
    await resolveBreakingChangeStrategies({
      github,
      context,
      core,
      analysisResultPath,
      strategyResultPath,
      copilotCliPath: "copilot",
    });
  }

  async function selectSuppression(): Promise<void> {
    await resolveStrategies(
      JSON.stringify([
        {
          typespecProject: "specification/service/Widget.Service",
          id: "model-change",
          strategy: "suppression",
          reason: "Intentionally accepted change without a compatible representation",
        },
      ]),
    );
  }

  it.each(["stderr", "stdout"])(
    "reports CLI %s instead of the command prompt when strategy execution fails",
    async (stream) => {
      execFileMock.mockRejectedValue(
        Object.assign(
          new Error(`Command failed: copilot --prompt private-diff\n${"x".repeat(10_000)}`),
          {
            code: 1,
            stdout: "",
            stderr: "",
            [stream]: "CLI diagnostic: request rejected",
          },
        ),
      );
      await resolveBreakingChangeStrategies({
        github,
        context,
        core,
        analysisResultPath,
        strategyResultPath,
        copilotCliPath: "copilot",
      });
      expect(core.warning).toHaveBeenCalledWith(
        "Strategy analysis failed (exit code 1); defaulting to none: CLI diagnostic: request rejected",
      );
      expect(core.warning.mock.calls.flat().join("\n")).not.toContain("private-diff");
      const result = AnalysisResultSchema.parse(
        JSON.parse(await readFile(strategyResultPath, "utf8")),
      );
      expect(result.projects[0].breakingChanges[0].resolutionStrategy).toBe("none");
    },
  );

  async function commitSuppressions(): Promise<void> {
    await commitBreakingChangeSuppressions({
      github,
      context,
      core,
      analysisResultPath,
      strategyResultPath,
    });
  }

  it.each(["committed", "already-present", "stale", "failed"])(
    "combines %s suppression with mitigation results",
    async (outcome) => {
      await selectSuppression();
      await mitigateSdkBreakingChanges({
        core,
        analysisResultPath: strategyResultPath,
        mitigationResultPath,
        mitigationWorkflowUrl: "https://github.com/owner/repo/actions/runs/456",
        specificationRepositoryPath,
        resultDirPath: temporaryDirectory,
        azureSdkCliPath: "azsdk",
      });
      const result = MitigationResultSchema.parse(
        JSON.parse(await readFile(mitigationResultPath, "utf8")),
      );
      result.customizationCode = "existing mitigation diff";
      result.projects[0].breakingChanges.push({
        id: "other-change",
        breakingChange: "Other change",
        suggestedFix: "Restore compatibility",
        isResolved: true,
        status: "mitigationProposed",
      });
      await writeFile(mitigationResultPath, JSON.stringify(result));
      if (outcome === "already-present") {
        github.rest.repos.getContent.mockResolvedValue({
          data: {
            type: "file",
            encoding: "base64",
            content: Buffer.from(
              "suppressions:\n  azure-sdk-for-java:\n    - package: armwidget\n      breaking-changes:\n        - Model property removed\n        - Method signature changed\n",
            ).toString("base64"),
          },
        });
      } else if (outcome === "stale") {
        github.rest.pulls.get.mockResolvedValue({
          data: { state: "open", head: { sha: "c".repeat(40), repo: { full_name: "owner/repo" } } },
        });
      } else if (outcome === "failed") {
        github.request.mockReset().mockRejectedValue(new Error("Push rejected"));
      }
      const pending = commitBreakingChangeSuppressions({
        github,
        context,
        core,
        analysisResultPath,
        strategyResultPath,
        mitigationResultPath,
      });
      if (outcome === "failed") await expect(pending).rejects.toThrow("Push rejected");
      else await pending;
      const combined = MitigationResultSchema.parse(
        JSON.parse(await readFile(mitigationResultPath, "utf8")),
      );
      expect(combined.customizationCode).toBe("existing mitigation diff");
      expect(combined.projects[0].breakingChanges[1]).toEqual(
        result.projects[0].breakingChanges[1],
      );
      expect(combined.projects[0].breakingChanges[0]).toMatchObject({
        status: outcome === "committed" || outcome === "already-present" ? "suppressed" : "none",
        isResolved: false,
      });
      if (outcome === "committed") {
        expect(combined.projects[0].breakingChanges[0].resolutionCommitSha).toBe("b".repeat(40));
      } else {
        expect(combined.projects[0].breakingChanges[0]).not.toHaveProperty("resolutionCommitSha");
      }
      expect(combined.suppression).toEqual(
        outcome === "committed"
          ? { status: "success", commitSha: "b".repeat(40) }
          : outcome === "already-present"
            ? { status: "success" }
            : outcome === "stale"
              ? { status: "skipped" }
              : { status: "failure", errorMessage: "Push rejected" },
      );
    },
  );

  it("records a complete strategy decision and its rationale", async () => {
    await selectSuppression();
    const result = AnalysisResultSchema.parse(
      JSON.parse(await readFile(strategyResultPath, "utf8")),
    );
    expect(result.projects[0].breakingChanges[0]).toMatchObject({
      resolutionStrategy: "suppression",
      resolutionReason: "Intentionally accepted change without a compatible representation",
    });
    expect(execFileMock.mock.calls[0][1]).toEqual(expect.arrayContaining(["--deny-tool", "*"]));
  });

  it.each([
    "not JSON",
    "[]",
    JSON.stringify([
      {
        typespecProject: "specification/service/Widget.Service",
        id: "unknown",
        strategy: "suppression",
        reason: "Accepted",
      },
    ]),
  ])("defaults to none for invalid or incomplete strategies: %s", async (stdout) => {
    await resolveStrategies(stdout);
    const result = AnalysisResultSchema.parse(
      JSON.parse(await readFile(strategyResultPath, "utf8")),
    );
    expect(result.projects[0].breakingChanges[0].resolutionStrategy).toBe("none");
    await commitSuppressions();
    expect(github.request).not.toHaveBeenCalled();
  });

  it.each(["mitigation", "proposalMitigation", "none"] as const)(
    "honors the %s strategy when choosing automatic actions",
    async (strategy) => {
      await resolveStrategies(
        JSON.stringify([
          {
            typespecProject: "specification/service/Widget.Service",
            id: "model-change",
            strategy,
            reason:
              strategy === "mitigation"
                ? "Automatic mitigation is allowed"
                : "Manual review required",
          },
        ]),
      );
      const analysis = AnalysisResultSchema.parse(
        JSON.parse(await readFile(strategyResultPath, "utf8")),
      );
      expect(analysis.projects[0].breakingChanges[0].resolutionStrategy).toBe(strategy);
      execFileMock
        .mockClear()
        .mockResolvedValue({ stdout: JSON.stringify({ success: true }), stderr: "" });
      await mitigateSdkBreakingChanges({
        core,
        analysisResultPath: strategyResultPath,
        mitigationResultPath,
        mitigationWorkflowUrl: "https://github.com/owner/repo/actions/runs/456",
        specificationRepositoryPath,
        resultDirPath: temporaryDirectory,
        azureSdkCliPath: "azsdk",
      });
      await commitSuppressions();
      expect(github.request).not.toHaveBeenCalled();
      const result = MitigationResultSchema.parse(
        JSON.parse(await readFile(mitigationResultPath, "utf8")),
      );
      if (strategy === "none") {
        expect(execFileMock).not.toHaveBeenCalled();
        expect(result.projects[0].breakingChanges[0]).toMatchObject({
          resolutionStrategy: "none",
          resolutionReason: "Manual review required",
          isResolved: false,
          status: "none",
        });
      } else {
        expect(execFileMock).toHaveBeenCalledOnce();
        expect(result.projects[0].breakingChanges[0].status).toBe("mitigationProposed");
      }
    },
  );

  it("generates a mitigation proposal without committing suppression files", async () => {
    const analysis = AnalysisResultSchema.parse(
      JSON.parse(await readFile(analysisResultPath, "utf8")),
    );
    analysis.projects[0].breakingChanges[0].resolutionStrategy = "proposalMitigation";
    analysis.projects[0].breakingChanges[0].resolutionReason =
      "Review the proposal before applying it";
    await mkdir(join(temporaryDirectory, "results"), { recursive: true });
    await writeFile(strategyResultPath, JSON.stringify(analysis));

    await mitigateSdkBreakingChanges({
      core,
      analysisResultPath: strategyResultPath,
      mitigationResultPath,
      mitigationWorkflowUrl: "https://github.com/owner/repo/actions/runs/456",
      specificationRepositoryPath,
      resultDirPath: temporaryDirectory,
      azureSdkCliPath: "azsdk",
    });
    await commitSuppressions();

    const result = MitigationResultSchema.parse(
      JSON.parse(await readFile(mitigationResultPath, "utf8")),
    );
    expect(execFileMock).toHaveBeenCalledOnce();
    expect(result.projects[0].breakingChanges[0]).toMatchObject({
      id: "model-change",
      status: "mitigationProposed",
      typespecChangesSummary: ["Added client customization"],
    });
    expect(result.projects[0].breakingChanges[0]).not.toHaveProperty("resolutionCommitSha");
    expect(github.request).not.toHaveBeenCalled();
  });

  it("commits only suppression files using original findings and a non-force branch update", async () => {
    await selectSuppression();
    const strategy = AnalysisResultSchema.parse(
      JSON.parse(await readFile(strategyResultPath, "utf8")),
    );
    strategy.projects[0].sdkPackage = "untrusted-package";
    strategy.projects[0].breakingChanges[0].originBreaks = ["Untrusted finding"];
    await writeFile(strategyResultPath, JSON.stringify(strategy));
    await commitSuppressions();
    const treeCall = github.request.mock.calls.find(
      ([route]) => route === "POST /repos/{owner}/{repo}/git/trees",
    );
    expect(treeCall?.[1]).toMatchObject({
      base_tree: "base-tree",
      tree: [
        {
          path: "specification/service/Widget.Service/sdk-suppressions.yaml",
          mode: "100644",
          type: "blob",
        },
      ],
    });
    const tree = treeCall?.[1] as { tree: { content: string }[] };
    expect(parse(tree.tree[0].content)).toEqual({
      suppressions: {
        "azure-sdk-for-java": [
          {
            package: "armwidget",
            "breaking-changes": ["Model property removed", "Method signature changed"],
          },
        ],
      },
    });
    expect(github.request).toHaveBeenLastCalledWith("PATCH /repos/{owner}/{repo}/git/refs/{ref}", {
      owner: "owner",
      repo: "repo",
      ref: "heads/feature",
      sha: "b".repeat(40),
      force: false,
    });
  });

  it("preserves plain-text findings with YAML punctuation and newlines", async () => {
    const originBreaks = [
      "Property removed: Widget.name",
      "Method changed # retain this text",
      "[Widget] changed",
      "First line\nSecond line",
      "- A literal leading dash",
    ];
    const analysis = AnalysisResultSchema.parse(
      JSON.parse(await readFile(analysisResultPath, "utf8")),
    );
    analysis.projects[0].breakingChanges[0].originBreaks = originBreaks;
    await writeFile(analysisResultPath, JSON.stringify(analysis));
    await selectSuppression();
    await commitSuppressions();
    const tree = github.request.mock.calls[1][1] as { tree: { content: string }[] };
    expect(parse(tree.tree[0].content)).toEqual({
      suppressions: {
        "azure-sdk-for-java": [{ package: "armwidget", "breaking-changes": originBreaks }],
      },
    });
  });

  it("merges existing suppressions without duplicating entries or losing other languages", async () => {
    await selectSuppression();
    github.rest.repos.getContent.mockResolvedValue({
      data: {
        type: "file",
        encoding: "base64",
        content: Buffer.from(
          JSON.stringify({
            suppressions: {
              "azure-sdk-for-java": [
                { package: "armwidget", "breaking-changes": ["Model property removed"] },
              ],
              "azure-sdk-for-go": [{ package: "other", "breaking-changes": ["Keep me"] }],
            },
          }),
        ).toString("base64"),
      },
    });
    await commitSuppressions();
    const tree = github.request.mock.calls[1][1] as { tree: { content: string }[] };
    expect(parse(tree.tree[0].content)).toEqual({
      suppressions: {
        "azure-sdk-for-java": [
          {
            package: "armwidget",
            "breaking-changes": ["Model property removed", "Method signature changed"],
          },
        ],
        "azure-sdk-for-go": [{ package: "other", "breaking-changes": ["Keep me"] }],
      },
    });
  });

  it("does not create empty commits when suppressions already exist", async () => {
    await selectSuppression();
    github.rest.repos.getContent.mockResolvedValue({
      data: {
        type: "file",
        encoding: "base64",
        content: Buffer.from(
          JSON.stringify({
            suppressions: {
              "azure-sdk-for-java": [
                {
                  package: "armwidget",
                  "breaking-changes": ["Model property removed", "Method signature changed"],
                },
              ],
            },
          }),
        ).toString("base64"),
      },
    });
    await commitSuppressions();
    expect(github.request).not.toHaveBeenCalled();
  });

  it.each([
    { state: "closed", sha: "a".repeat(40), repository: "owner/repo" },
    { state: "open", sha: "b".repeat(40), repository: "owner/repo" },
    { state: "open", sha: "a".repeat(40), repository: "fork/repo" },
  ])("does not write to closed, stale, or forked PRs: %j", async ({ state, sha, repository }) => {
    await selectSuppression();
    github.rest.pulls.get.mockResolvedValue({
      data: { state, head: { sha, ref: "feature", repo: { full_name: repository } } },
    });
    await commitSuppressions();
    expect(github.rest.repos.getContent).not.toHaveBeenCalled();
    expect(github.request).not.toHaveBeenCalled();
  });

  it("rejects strategy artifacts for a different analyzed commit", async () => {
    await selectSuppression();
    const strategy = AnalysisResultSchema.parse(
      JSON.parse(await readFile(strategyResultPath, "utf8")),
    );
    strategy.headSha = "b".repeat(40);
    await writeFile(strategyResultPath, JSON.stringify(strategy));
    await expect(commitSuppressions()).rejects.toThrow("do not match");
    expect(github.request).not.toHaveBeenCalled();
  });

  it("rejects invalid YAML rather than replacing existing suppressions", async () => {
    await selectSuppression();
    github.rest.repos.getContent.mockResolvedValue({
      data: {
        type: "file",
        encoding: "base64",
        content: Buffer.from("suppressions: [").toString("base64"),
      },
    });
    await expect(commitSuppressions()).rejects.toThrow("Invalid suppression YAML");
    expect(github.request).not.toHaveBeenCalled();
  });

  it.each(["specification/../outside", "specification/service/../../outside"])(
    "rejects unsafe suppression paths: %s",
    async (typespecProject) => {
      const analysis = AnalysisResultSchema.parse(
        JSON.parse(await readFile(analysisResultPath, "utf8")),
      );
      analysis.projects[0].typespecProject = typespecProject;
      await writeFile(analysisResultPath, JSON.stringify(analysis));
      analysis.projects[0].breakingChanges[0].resolutionStrategy = "suppression";
      analysis.projects[0].breakingChanges[0].resolutionReason = "Accepted change";
      await mkdir(join(temporaryDirectory, "results"), { recursive: true });
      await writeFile(strategyResultPath, JSON.stringify(analysis));
      await expect(commitSuppressions()).rejects.toThrow("Invalid suppression project path");
      expect(github.rest.repos.getContent).not.toHaveBeenCalled();
      expect(github.request).not.toHaveBeenCalled();
    },
  );

  it("does not retry or force a branch update rejected after a concurrent push", async () => {
    await selectSuppression();
    github.request
      .mockReset()
      .mockResolvedValueOnce({ data: { tree: { sha: "base-tree" } } })
      .mockResolvedValueOnce({ data: { sha: "next-tree" } })
      .mockResolvedValueOnce({ data: { sha: "b".repeat(40) } })
      .mockRejectedValueOnce(new Error("Update is not a fast forward"));
    await expect(commitSuppressions()).rejects.toThrow("not a fast forward");
    expect(github.request).toHaveBeenCalledTimes(4);
    expect(github.request).toHaveBeenLastCalledWith(
      "PATCH /repos/{owner}/{repo}/git/refs/{ref}",
      expect.objectContaining({ force: false }),
    );
  });
});

afterEach(async () => {
  vi.clearAllMocks();
  await rm(temporaryDirectory, { recursive: true, force: true });
});

describe("mitigateSdkBreakingChanges", () => {
  it("does not customize changes selected for suppression", async () => {
    const analysis = AnalysisResultSchema.parse(
      JSON.parse(await readFile(analysisResultPath, "utf8")),
    );
    analysis.projects[0].breakingChanges[0].resolutionStrategy = "suppression";
    analysis.projects[0].breakingChanges[0].resolutionReason = "Accepted preview change";
    await writeFile(analysisResultPath, JSON.stringify(analysis));

    await mitigateSdkBreakingChanges({
      core,
      analysisResultPath,
      mitigationResultPath,
      mitigationWorkflowUrl: "https://github.com/owner/repo/actions/runs/456",
      specificationRepositoryPath,
      resultDirPath: temporaryDirectory,
      azureSdkCliPath: join(temporaryDirectory, "azsdk"),
    });

    expect(execFileMock).not.toHaveBeenCalled();
    const result = MitigationResultSchema.parse(
      JSON.parse(await readFile(mitigationResultPath, "utf8")),
    );
    expect(result.projects[0].breakingChanges[0]).toMatchObject({
      resolutionStrategy: "suppression",
      resolutionReason: "Accepted preview change",
      isResolved: false,
    });
  });

  it.each(["skipped", "failure"] as const)(
    "ignores projects with analysis status %s while mitigating successful projects",
    async (analysisStatus) => {
      const analysis = AnalysisResultSchema.parse(
        JSON.parse(await readFile(analysisResultPath, "utf8")),
      );
      analysis.projects.unshift({
        typespecProject: "specification/service/Skipped.Service",
        sdkPackage: "",
        analysisStatus,
        breakingChanges: [],
      });
      await writeFile(analysisResultPath, JSON.stringify(analysis));

      await mitigateSdkBreakingChanges({
        core,
        analysisResultPath,
        mitigationResultPath,
        mitigationWorkflowUrl: "https://github.com/owner/repo/actions/runs/456",
        specificationRepositoryPath,
        resultDirPath: temporaryDirectory,
        azureSdkCliPath: join(temporaryDirectory, "azsdk"),
      });

      const result = MitigationResultSchema.parse(
        JSON.parse(await readFile(mitigationResultPath, "utf8")),
      );
      expect(result.status).toBe("success");
      expect(result.projects).toHaveLength(1);
      expect(result.projects[0].typespecProject).toBe("specification/service/Widget.Service");
      expect(result.projects[0].breakingChanges[0].isResolved).toBe(true);
      expect(execFileMock).toHaveBeenCalledOnce();
    },
  );

  it("runs customization and writes a cleaned mitigation result", async () => {
    await mitigateSdkBreakingChanges({
      core,
      analysisResultPath,
      mitigationResultPath,
      mitigationWorkflowUrl: "https://github.com/owner/repo/actions/runs/456",
      specificationRepositoryPath,
      resultDirPath: temporaryDirectory,
      azureSdkCliPath: join(temporaryDirectory, "azsdk"),
      forwardOutput: true,
    });

    const result = MitigationResultSchema.parse(
      JSON.parse(await readFile(mitigationResultPath, "utf8")),
    );
    expect(result.projects[0].breakingChanges).toEqual([
      {
        id: "model-change",
        breakingChange: "Model changed",
        suggestedFix: "Restore compatibility",
        isResolved: true,
        status: "mitigationProposed",
        typespecChangesSummary: ["Added client customization"],
      },
    ]);
    const [command, args, options] = execFileMock.mock.calls[0];
    expect(command).toBe(
      join(temporaryDirectory, "azsdk", process.platform === "win32" ? "azsdk.exe" : "azsdk"),
    );
    expect(args).toContain("customized-update");
    expect(args?.[(args?.indexOf("--customization-request") ?? -2) + 1]).toContain("Model changed");
    expect(options).toEqual({ forwardOutput: true });
    expect(core.summary.addRaw).toHaveBeenCalledExactlyOnceWith(
      [
        "## SDK breaking-change mitigation",
        `**Analyzed commit:** \`${"a".repeat(40)}\``,
        '<a name="breaking-change-model-change-mitigation"></a>',
        "## Breaking Change model-change",
        "### Suppression",
        "Follow the [suppression guideline](https://github.com/Azure/azure-rest-api-specs/wiki/SDK-Breaking-Changes#how-to-suppress-the-sdk-breaking-changes) to add follow breaking change items to sdk-suppressions.yaml.\n\n```yaml\n- Model property removed\n- Method signature changed\n```",
      ].join("\n\n"),
    );
    expect(core.summary.write).toHaveBeenCalledOnce();
  });

  it("logs command errors and continues", async () => {
    const error = new Error("azsdk failed");
    execFileMock.mockRejectedValue(error);
    const consoleErrorMock = vi.spyOn(console, "error").mockImplementation(() => {});

    await mitigateSdkBreakingChanges({
      core,
      analysisResultPath,
      mitigationResultPath,
      mitigationWorkflowUrl: "https://github.com/owner/repo/actions/runs/456",
      specificationRepositoryPath,
      resultDirPath: temporaryDirectory,
      azureSdkCliPath: join(temporaryDirectory, "azsdk"),
    });

    expect(consoleErrorMock).toHaveBeenCalledWith(
      "Failed to mitigate SDK breaking change 1 for specification/service/Widget.Service:",
      error,
    );
    const result = MitigationResultSchema.parse(
      JSON.parse(await readFile(mitigationResultPath, "utf8")),
    );
    expect(result.projects[0].breakingChanges).toEqual([
      {
        id: "model-change",
        breakingChange: "Model changed",
        suggestedFix: "Restore compatibility",
        isResolved: false,
        status: "none",
      },
    ]);
    expect(core.summary.addRaw).toHaveBeenCalledWith(
      expect.stringContaining("```yaml\n- Model property removed\n- Method signature changed\n```"),
    );
    expect(core.summary.write).toHaveBeenCalledOnce();
  });

  it("marks the change unresolved when customization does not succeed", async () => {
    execFileMock.mockResolvedValue({
      stdout: `${JSON.stringify({ success: false })}\n`,
      stderr: "",
    });

    await mitigateSdkBreakingChanges({
      core,
      analysisResultPath,
      mitigationResultPath,
      mitigationWorkflowUrl: "https://github.com/owner/repo/actions/runs/456",
      specificationRepositoryPath,
      resultDirPath: temporaryDirectory,
      azureSdkCliPath: join(temporaryDirectory, "azsdk"),
    });

    const result = MitigationResultSchema.parse(
      JSON.parse(await readFile(mitigationResultPath, "utf8")),
    );
    expect(result.projects[0].breakingChanges).toEqual([
      {
        id: "model-change",
        breakingChange: "Model changed",
        suggestedFix: "Restore compatibility",
        isResolved: false,
        status: "mitigationProposed",
      },
    ]);
  });

  it("writes a failure result for orchestration errors", async () => {
    await writeFile(
      analysisResultPath,
      JSON.stringify({
        schemaVersion: 1,
        prNumber: 42,
        headSha: "a".repeat(40),
        sdkLanguage: "Java",
        analysisWorkflowUrl: "https://github.com/owner/repo/actions/runs/123",
        status: "success",
        projects: [
          {
            typespecProject: "specification/service/Missing.Service",
            sdkPackage: "armwidget",
            status: "success",
            analysisStatus: "success",
            breakingChanges: [
              {
                id: "model-change",
                breakingChange: "Model changed",
                category: "spec change",
                suggestedFix: "Restore compatibility",
                originBreaks: ["- Model property removed"],
              },
            ],
          },
        ],
      }),
    );
    const consoleErrorMock = vi.spyOn(console, "error").mockImplementation(() => {});

    await mitigateSdkBreakingChanges({
      core,
      analysisResultPath,
      mitigationResultPath,
      mitigationWorkflowUrl: "https://github.com/owner/repo/actions/runs/456",
      specificationRepositoryPath,
      resultDirPath: temporaryDirectory,
      azureSdkCliPath: join(temporaryDirectory, "azsdk"),
    });

    const result = MitigationResultSchema.parse(
      JSON.parse(await readFile(mitigationResultPath, "utf8")),
    );
    expect(result.status).toBe("failure");
    expect(result.errorMessage).toContain("Missing.Service");
    expect(consoleErrorMock).toHaveBeenCalledWith(
      "SDK breaking-change mitigation failed.",
      expect.any(Error),
    );
    expect(core.summary.addRaw).toHaveBeenCalledExactlyOnceWith(
      `## SDK breaking-change mitigation\n\n**Analyzed commit:** \`${"a".repeat(40)}\``,
    );
    expect(core.summary.write).toHaveBeenCalledOnce();
  });

  it("writes a summary without suppression sections when there are no breaking changes", async () => {
    const analysis = AnalysisResultSchema.parse(
      JSON.parse(await readFile(analysisResultPath, "utf8")),
    );
    analysis.projects[0].breakingChanges = [];
    await writeFile(analysisResultPath, JSON.stringify(analysis));

    await mitigateSdkBreakingChanges({
      core,
      analysisResultPath,
      mitigationResultPath,
      mitigationWorkflowUrl: "https://github.com/owner/repo/actions/runs/456",
      specificationRepositoryPath,
      resultDirPath: temporaryDirectory,
      azureSdkCliPath: join(temporaryDirectory, "azsdk"),
    });

    expect(execFileMock).not.toHaveBeenCalled();
    expect(core.summary.addRaw).toHaveBeenCalledExactlyOnceWith(
      `## SDK breaking-change mitigation\n\n**Analyzed commit:** \`${"a".repeat(40)}\``,
    );
    expect(core.summary.write).toHaveBeenCalledOnce();
    const result = MitigationResultSchema.parse(
      JSON.parse(await readFile(mitigationResultPath, "utf8")),
    );
    expect(result.status).toBe("success");
    expect(result.projects[0].breakingChanges).toEqual([]);
  });
});
