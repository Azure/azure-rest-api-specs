import { existsSync } from "node:fs";
import { readFile } from "node:fs/promises";
import {
  escapeMarkdown,
  renderMarkdownDoc,
  section,
  table,
} from "@azure-tools/specs-shared/markdown";
import { AnalysisResultSchema, MarkdownHeadingId, type AnalysisResult } from "./types.ts";
import { publishResultInComment } from "./publish-result-in-comment.ts";
import type { GitHubScriptArgs } from "@azure-tools/github-core/github";

export async function buildAnalysisReport(resultFilePath: string): Promise<{
  command: string;
  report: string;
  result: AnalysisResult;
}> {
  const result = AnalysisResultSchema.parse(JSON.parse(await readFile(resultFilePath, "utf8")));
  const projectReports = result.projects.map((project) => {
    const breakingChanges = project.breakingChanges.filter(
      (change) => change.suppressionStatus !== "suppressed",
    );
    const tableRows: string[][] = breakingChanges.length
      ? breakingChanges.map((change) => [
          escapeMarkdown(change.id),
          escapeMarkdown(change.breakingChange),
          escapeMarkdown(change.category),
          escapeMarkdown(change.suggestedFix),
        ])
      : [["-", "No SDK breaking changes or No unsuppressed breaking changes.", "-", "-"]];

    const projectReport = [
      `**Typespec Project:** ${project.typespecProject}`,
      "",
      `**SDK Package:** ${project.sdkPackage}`,
      "",
      project.analysisStatus === "success"
        ? table([["ID", "Breaking change", "Category", "Suggested fix"], ...tableRows])
        : `Analysis skipped or failed. Analysis status: ${project.analysisStatus}`,
    ];
    const breakingChangeSummaryUrl = [
      result.analysisWorkflowUrl,
      "#",
      `${project.sdkPackage}-${MarkdownHeadingId.BreakingChange}`,
    ].join("");
    projectReport.push(
      "",
      `[View SDK Breaking Change Analysis Details](${breakingChangeSummaryUrl})`,
    );
    return projectReport;
  });

  const analyseSection = section(
    `SDK Breaking Change Analysis for ${result.sdkLanguage}`,
    `**Analyzed commit:** \`${result.headSha}\``,
  );
  return {
    command: `/azsdk sdk-breaking-analysis ${result.sdkLanguage}`,
    report: [
      renderMarkdownDoc(analyseSection, 2),
      "",
      ...projectReports.flatMap((projectReport) => [...projectReport, ""]),
    ].join("\n"),
    result,
  };
}

export async function publishAnalysisResult({
  github,
  context,
  core,
  resultFilePath,
}: GitHubScriptArgs & { resultFilePath: string }): Promise<void> {
  if (!resultFilePath) {
    throw new Error("resultFilePath is required.");
  }
  if (!existsSync(resultFilePath)) {
    throw new Error(`SDK analysis result file does not exist: ${resultFilePath}`);
  }

  const { command, report, result } = await buildAnalysisReport(resultFilePath);
  core.setOutput("issue_number", result.prNumber);
  core.setOutput("head_sha", result.headSha);
  if (result.status !== "success") {
    const errorMessage = `SDK breaking-change analysis failed.\n\n${result.errorMessage ?? ""}\n\n[See analysis workflow](${result.analysisWorkflowUrl})`;
    core.warning(errorMessage);
    await publishResultInComment(
      { github, context, core },
      result.prNumber,
      command,
      `❌ ${errorMessage}`,
      result.headSha,
    );
    return;
  }
  const { data: pull } = await github.rest.pulls.get({
    ...context.repo,
    pull_number: result.prNumber,
  });
  if (pull.head.sha !== result.headSha) {
    const staleMessage = `Analysis result for ${result.headSha} is stale; current PR head is ${pull.head.sha}.`;
    core.warning(staleMessage);
    await publishResultInComment(
      { github, context, core },
      result.prNumber,
      command,
      `⚠️ ${staleMessage}`,
      result.headSha,
    );
    return;
  }

  await publishResultInComment(
    { github, context, core },
    result.prNumber,
    command,
    report,
    result.headSha,
  );
}
