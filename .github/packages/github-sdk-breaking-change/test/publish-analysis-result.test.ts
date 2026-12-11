import { mkdir, rm, writeFile } from "node:fs/promises";
import { join } from "node:path";
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import type { AnalysisResult } from "../src/types.ts";
import { buildAnalysisReport, publishAnalysisResult } from "../src/publish-analysis-result.ts";
import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";

const analyzedSha = "6fb74c85cd16a8e13d4ad1aca058993cd076fa8b";
const analysisWorkflowUrl = "https://github.com/owner/repo/actions/runs/123";
let resultsPath: string;
let resultFilePath: string;
let analysisResult: AnalysisResult;

beforeEach(async () => {
  resultsPath = join(import.meta.dirname, `results-${crypto.randomUUID()}`);
  resultFilePath = join(resultsPath, "sdk-breaking-change-analysis.json");
  await mkdir(resultsPath, { recursive: true });
  analysisResult = {
    schemaVersion: 1,
    prNumber: 42,
    headSha: analyzedSha,
    sdkLanguage: "Go",
    analysisWorkflowUrl,
    status: "success",
    HasUnsuppressedBreakingChange: true,
    projects: [
      {
        typespecProject: "specification/service/Widget.Service",
        sdkPackage: "armwidget",
        analysisStatus: "success",
        HasUnsuppressedBreakingChange: true,
        breakingChanges: [
          {
            id: "model-change",
            breakingChange: "Model changed",
            category: "spec change",
            suggestedFix: "Restore the old shape",
            originBreaks: ["model-change"],
            suppressionStatus: "none",
          },
          {
            id: "property-change",
            breakingChange: "Property changed",
            category: "spec change",
            suggestedFix: "",
            originBreaks: ["property-change"],
            suppressionStatus: "none",
          },
        ],
      },
    ],
  };
  await writeFile(
    join(resultsPath, "sdk-breaking-change-analysis.json"),
    JSON.stringify(analysisResult),
  );
});

afterEach(async () => {
  await rm(resultsPath, { recursive: true, force: true });
});

describe("buildAnalysisReport", () => {
  it.each(["none", "partiallySuppressed"] as const)(
    "excludes suppressed changes while retaining changes with suppression status %s",
    async (suppressionStatus) => {
      analysisResult.projects[0].breakingChanges[0].suppressionStatus = "suppressed";
      analysisResult.projects[0].breakingChanges[1].suppressionStatus = suppressionStatus;
      await writeFile(resultFilePath, JSON.stringify(analysisResult));

      const { result, report } = await buildAnalysisReport(resultFilePath);

      expect(report).not.toContain("model-change");
      expect(report).not.toContain("Model changed");
      expect(report).toContain("| property-change | Property changed | spec change |  |");
      expect(report).not.toContain("No SDK breaking changes or No unsuppressed breaking changes.");
      expect(result.projects).toEqual(analysisResult.projects);
    },
  );

  it("shows the no-breaking-changes row when all changes are suppressed", async () => {
    for (const change of analysisResult.projects[0].breakingChanges) {
      change.suppressionStatus = "suppressed";
    }
    await writeFile(resultFilePath, JSON.stringify(analysisResult));

    const { report } = await buildAnalysisReport(resultFilePath);

    expect(report).toContain(
      "| - | No SDK breaking changes or No unsuppressed breaking changes. | - | - |",
    );
    expect(report).not.toContain("Model changed");
    expect(report).not.toContain("Property changed");
  });

  it.each(["skipped", "failure"] as const)(
    "reports analysis status %s without implying no breaking changes were detected",
    async (analysisStatus) => {
      analysisResult.projects = [
        {
          typespecProject: "specification/service/Widget.Service",
          sdkPackage: "",
          analysisStatus,
          breakingChanges: [],
          HasUnsuppressedBreakingChange: false,
        },
      ];
      await writeFile(
        join(resultsPath, "sdk-breaking-change-analysis.json"),
        JSON.stringify(analysisResult),
      );

      const { result, report } = await buildAnalysisReport(resultFilePath);

      expect(result.projects).toEqual(analysisResult.projects);
      expect(report).toContain(`Analysis skipped or failed. Analysis status: ${analysisStatus}`);
      expect(report).not.toContain("No SDK breaking changes or No unsuppressed breaking changes.");
      expect(report).not.toContain("| ID | Breaking change | Category | Suggested fix |");
    },
  );

  it("shows the no-breaking-changes row for a successfully analyzed project", async () => {
    analysisResult.projects[0].breakingChanges = [];
    await writeFile(
      join(resultsPath, "sdk-breaking-change-analysis.json"),
      JSON.stringify(analysisResult),
    );

    const { report } = await buildAnalysisReport(resultFilePath);

    expect(report).toContain("| ID | Breaking change | Category | Suggested fix |");
    expect(report).toContain(
      "| - | No SDK breaking changes or No unsuppressed breaking changes. | - | - |",
    );
    expect(report).not.toContain("Analysis skipped or failed.");
  });

  it("rejects a successful analysis project without a package name", async () => {
    analysisResult.projects[0].sdkPackage = "";
    await writeFile(
      join(resultsPath, "sdk-breaking-change-analysis.json"),
      JSON.stringify(analysisResult),
    );

    await expect(buildAnalysisReport(resultFilePath)).rejects.toThrow(
      "Successful analysis requires an SDK package name.",
    );
  });

  it("builds the command and report from downloaded results", async () => {
    const result = await buildAnalysisReport(resultFilePath);

    expect(result.command).toBe("/azsdk sdk-breaking-analysis Go");
    expect(
      result.report.startsWith(
        `## SDK Breaking Change Analysis for Go\n\n**Analyzed commit:** \`${analyzedSha}\``,
      ),
    ).toBe(true);
    expect(result.report).toContain(`**Analyzed commit:** \`${analyzedSha}\``);
    expect(result.report).toContain(
      `[View SDK Breaking Change Analysis Details](${analysisWorkflowUrl}#armwidget-breaking-change)`,
    );
    expect(result.report).toContain("| ID | Breaking change | Category | Suggested fix |");
    expect(result.report).toContain(
      "| model-change | Model changed | spec change | Restore the old shape |",
    );
    expect(result.report).toContain("| property-change | Property changed | spec change |  |");
  });
});

describe("publishAnalysisResult", () => {
  it("reports a missing result file before publishing", async () => {
    await rm(resultFilePath);
    const github = createMockGithub();

    await expect(
      publishAnalysisResult({
        github,
        context: createMockContext(),
        core: createMockCore(),
        resultFilePath,
      }),
    ).rejects.toThrow(`SDK analysis result file does not exist: ${resultFilePath}`);
    expect(github.rest.issues.createComment).not.toHaveBeenCalled();
    expect(github.rest.pulls.get).not.toHaveBeenCalled();
  });

  it("publishes a current analysis result", async () => {
    const github = createMockGithub();
    github.rest.pulls.get.mockResolvedValue({ data: { head: { sha: analyzedSha } } });
    const core = createMockCore();

    await publishAnalysisResult({
      github,
      context: createMockContext(),
      core,
      resultFilePath,
    });

    expect(github.rest.issues.createComment).toHaveBeenCalled();
    const comment = github.rest.issues.createComment.mock.calls[0]?.[0] as {
      issue_number: number;
      body: string;
    };
    expect(comment.issue_number).toBe(42);
    expect(comment.body).toMatch(/^\/azsdk sdk-breaking-analysis Go\n\n/);
    expect(comment.body).toContain(
      `## SDK Breaking Change Analysis for Go\n\n**Analyzed commit:** \`${analyzedSha}\``,
    );
    expect(comment.body).toContain(`<!-- sdk-breaking-change-head-sha: ${analyzedSha} -->`);
    expect(core.setOutput).toHaveBeenCalledWith("issue_number", 42);
    expect(core.setOutput).toHaveBeenCalledWith("head_sha", analyzedSha);
  });

  it("publishes the error message for a failed analysis", async () => {
    analysisResult.status = "failure";
    analysisResult.errorMessage = "SDK generation failed.";
    await writeFile(
      join(resultsPath, "sdk-breaking-change-analysis.json"),
      JSON.stringify(analysisResult),
    );
    const github = createMockGithub();
    const core = createMockCore();

    await publishAnalysisResult({ github, context: createMockContext(), core, resultFilePath });

    const errorMessage = [
      "SDK breaking-change analysis failed.",
      "",
      "SDK generation failed.",
      "",
      `[See analysis workflow](${analysisWorkflowUrl})`,
    ].join("\n");
    expect(core.warning).toHaveBeenCalledWith(errorMessage);
    expect(github.rest.issues.createComment).toHaveBeenCalledWith(
      expect.objectContaining({
        issue_number: 42,
        body: [
          `/azsdk sdk-breaking-analysis Go`,
          "",
          `❌ ${errorMessage}`,
          `<!-- sdk-breaking-change-head-sha: ${analyzedSha} -->`,
          "<!-- /azsdk sdk-breaking-analysis Go -->",
        ].join("\n"),
      }),
    );
    expect(github.rest.pulls.get).not.toHaveBeenCalled();
  });

  it("publishes a stale analysis warning", async () => {
    const github = createMockGithub();
    const currentSha = "a".repeat(40);
    github.rest.pulls.get.mockResolvedValue({ data: { head: { sha: currentSha } } });
    const core = createMockCore();

    await publishAnalysisResult({ github, context: createMockContext(), core, resultFilePath });

    expect(core.warning).toHaveBeenCalledWith(expect.stringContaining("is stale"));
    expect(github.rest.issues.createComment).toHaveBeenCalledWith(
      expect.objectContaining({
        issue_number: 42,
        body: [
          "/azsdk sdk-breaking-analysis Go",
          "",
          `⚠️ Analysis result for ${analyzedSha} is stale; current PR head is ${currentSha}.`,
          `<!-- sdk-breaking-change-head-sha: ${analyzedSha} -->`,
          "<!-- /azsdk sdk-breaking-analysis Go -->",
        ].join("\n"),
      }),
    );
  });
});
