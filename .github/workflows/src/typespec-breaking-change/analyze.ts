import { mkdtemp, readFile, rm, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { isAbsolute, join, relative, resolve, sep } from "node:path";
import { parseArgs } from "node:util";
import { getChangedFiles } from "@azure-tools/specs-shared/changed-files";
import {
  execFile,
  execNodeBin,
  isExecError,
  type ExecFileOptions,
} from "@azure-tools/specs-shared/exec";
import {
  inlineCode,
  renderMarkdownDoc,
  section,
  type MarkdownDoc,
} from "@azure-tools/specs-shared/markdown";
import { findTypeSpecProjectsInChangedServices } from "@azure-tools/specs-shared/typespec-projects";
import {
  reportNeedsAttention,
  type BreakingChangeFinding,
  type BreakingChangeLocation,
  type BreakingChangeProjectResult,
  type TypeSpecBreakingChangeReport,
} from "./report.ts";

/*
  Finds the TypeSpec projects in services changed between the base and head revisions, runs the
  TypeSpec breaking change CLI for each one, and writes:
  - a job summary with the CLI's Markdown report per project, and
  - a compact JSON report consumed by Summarize Checks, only when there is something to surface.

  Test mode: this script always exits 0 so the check never blocks a PR. Analysis failures are
  recorded in the report and surfaced in the PR comment instead.
*/

const SUMMARY_TITLE = "TypeSpec Breaking Change Analysis";
const CLI_PACKAGE_NAME = "@azure-tools/typespec-breaking-change";
const CLI_BIN_NAME = "typespec-breaking-change";
const PROJECT_TIMEOUT_MS = 20 * 60 * 1000;
const MAX_ERROR_LENGTH = 2000;

type CliFinding = {
  kind: string;
  severity: string;
  rule: string;
  phase: "same-version" | "cross-version";
  suppressed: boolean;
  suppressionReason?: string;
  message: string;
  element?: string;
  sourceElementPath?: string;
  operation?: { method: string; path: string };
  versionPair: { baseVersion: string; headVersion: string };
  location?: { file: string; line: number };
  suppression?: { example?: string };
};

type CliReport = {
  findings: CliFinding[];
  counts?: { comparisonsPerformed?: number };
  noComparisonReason?: string;
};

/**
 * Maps a CLI source location to a repository-relative path. Head files live in the workspace;
 * base files live in the CLI's temporary base worktree, so they're mapped from `specification/`.
 */
export function normalizeLocation(
  location: CliFinding["location"],
  repoRoot: string,
): BreakingChangeLocation | undefined {
  if (!location?.file || !Number.isSafeInteger(location.line)) {
    return undefined;
  }
  const repoRelative = relative(repoRoot, location.file);
  if (repoRelative && !repoRelative.startsWith("..") && !isAbsolute(repoRelative)) {
    return { file: repoRelative.split(sep).join("/"), line: location.line, revision: "head" };
  }
  const file = location.file.replaceAll("\\", "/");
  const specIndex = file.lastIndexOf("/specification/");
  if (isAbsolute(location.file) && specIndex !== -1) {
    return { file: file.slice(specIndex + 1), line: location.line, revision: "base" };
  }
  return undefined;
}

/** Keeps error-severity findings (justified or not) in the compact report contract. */
export function toReportFindings(
  specPath: string,
  cliReport: CliReport,
  repoRoot: string,
): BreakingChangeFinding[] {
  return cliReport.findings
    .filter((finding) => finding.severity === "error")
    .map((finding) => ({
      specPath,
      phase: finding.phase,
      kind: finding.kind,
      rule: finding.rule,
      message: finding.message,
      baseVersion: finding.versionPair.baseVersion,
      headVersion: finding.versionPair.headVersion,
      justified: finding.suppressed,
      justification: finding.suppressed ? finding.suppressionReason : undefined,
      element: finding.element,
      sourceElementPath: finding.sourceElementPath,
      operation: finding.operation,
      location: normalizeLocation(finding.location, repoRoot),
      suggestedFix: finding.suppressed ? undefined : finding.suppression?.example,
    }));
}

/**
 * Returns repository-relative (forward-slash) TypeSpec project folders in every service changed
 * between `baseRevision` and `headRevision`, matching the TypeSpec validation project discovery.
 */
export async function findChangedTypeSpecProjects(
  repoRoot: string,
  baseRevision: string,
  headRevision: string,
): Promise<string[]> {
  const changedFiles = await getChangedFiles({
    cwd: repoRoot,
    baseCommitish: baseRevision,
    headCommitish: headRevision,
    // Keep both paths when TypeSpec files move between services.
    gitOptions: ["--no-renames"],
  });
  const projects = await findTypeSpecProjectsInChangedServices(repoRoot, changedFiles);
  return projects.map((project) => relative(repoRoot, project).split(sep).join("/")).sort();
}

type CliResult = {
  /** Process exit code; undefined when the CLI didn't run or didn't exit normally. */
  exitCode: number | undefined;
  stdout: string;
  stderr: string;
  error?: Error;
};

async function runCli(
  repoRoot: string,
  cliPath: string | undefined,
  args: string[],
): Promise<CliResult> {
  const options: ExecFileOptions = {
    cwd: repoRoot,
    timeout: PROJECT_TIMEOUT_MS,
    maxBuffer: 64 * 1024 * 1024,
    forwardOutput: true,
  };
  try {
    const result = cliPath
      ? await execFile(process.execPath, [resolve(cliPath), ...args], options)
      : await execNodeBin(CLI_PACKAGE_NAME, [CLI_BIN_NAME, ...args], options);
    return { exitCode: 0, ...result };
  } catch (error) {
    if (isExecError(error)) {
      const timedOut = (error as { killed?: boolean }).killed === true;
      return {
        exitCode: typeof error.code === "number" ? error.code : undefined,
        stdout: error.stdout ?? "",
        stderr: error.stderr ?? "",
        error: timedOut
          ? new Error(`Timed out after ${PROJECT_TIMEOUT_MS / 60_000} minutes`)
          : error,
      };
    }
    return {
      exitCode: undefined,
      stdout: "",
      stderr: "",
      error: error instanceof Error ? error : new Error(String(error)),
    };
  }
}

async function analyzeProject(
  repoRoot: string,
  specPath: string,
  baseRevision: string,
  cliPath: string | undefined,
): Promise<{
  project: BreakingChangeProjectResult;
  findings: BreakingChangeFinding[];
  markdown: string;
}> {
  const outputDir = await mkdtemp(join(tmpdir(), "typespec-breaking-change-"));
  try {
    const jsonPath = join(outputDir, "report.json");
    const markdownPath = join(outputDir, "report.md");
    console.log(`::group::${specPath}`);
    const result = await runCli(repoRoot, cliPath, [
      join(repoRoot, specPath),
      "--base-ref",
      baseRevision,
      "--json-output",
      jsonPath,
      "--markdown-output",
      markdownPath,
      "--omit-title",
    ]);
    console.log("::endgroup::");

    // Exit 0: no unjustified errors; 1: unjustified errors; anything else: analysis failure.
    const cliReport =
      result.exitCode === 0 || result.exitCode === 1
        ? await readFile(jsonPath, "utf8")
            .then((text) => JSON.parse(text) as CliReport)
            .catch(() => undefined)
        : undefined;
    if (cliReport && Array.isArray(cliReport.findings)) {
      const markdown = await readFile(markdownPath, "utf8").catch(() => "");
      return {
        project: {
          specPath,
          status: "analyzed",
          comparisonsPerformed: cliReport.counts?.comparisonsPerformed,
          noComparisonReason: cliReport.noComparisonReason,
        },
        findings: toReportFindings(specPath, cliReport, repoRoot),
        markdown,
      };
    }

    const outputLines = `${result.stderr}\n${result.stdout}`
      .split("\n")
      .map((line) => line.trim())
      .filter(Boolean);
    const failureLine =
      outputLines.find((line) => line.startsWith("Analysis failed:")) ??
      // Spawn errors, timeouts, and a missing CLI package have no exit code.
      (result.exitCode === undefined ? result.error?.message.split("\n")[0] : undefined) ??
      outputLines.find((line) => /error/i.test(line)) ??
      `Exited with code ${result.exitCode}`;
    const error = failureLine.slice(0, MAX_ERROR_LENGTH);
    return {
      project: { specPath, status: "failed", error },
      findings: [],
      markdown: `Analysis failed: ${error}`,
    };
  } finally {
    await rm(outputDir, { recursive: true, force: true });
  }
}

export async function analyze({
  repoRoot,
  specPaths,
  baseRevision,
  headRevision,
  cliPath,
}: {
  repoRoot: string;
  specPaths: readonly string[];
  baseRevision: string;
  headRevision: string;
  cliPath?: string;
}): Promise<{ report: TypeSpecBreakingChangeReport; summary: string }> {
  const report: TypeSpecBreakingChangeReport = {
    schemaVersion: 1,
    baseRevision,
    headRevision,
    projects: [],
    findings: [],
  };
  const summarySections: MarkdownDoc[] = [];

  for (const specPath of specPaths) {
    const normalized = relative(repoRoot, resolve(repoRoot, specPath)).split(sep).join("/");
    const result = await analyzeProject(repoRoot, normalized, baseRevision, cliPath);
    report.projects.push(result.project);
    report.findings.push(...result.findings);
    summarySections.push(section(inlineCode(normalized), result.markdown.trim() || "No findings."));
  }

  const summary = renderMarkdownDoc(
    section(SUMMARY_TITLE, [
      specPaths.length === 0 ? "No impacted TypeSpec projects were found." : undefined,
      ...summarySections,
    ]),
  );
  return { report, summary };
}

async function main(): Promise<void> {
  const { values } = parseArgs({
    options: {
      base: { type: "string" },
      head: { type: "string" },
      output: { type: "string" },
      summary: { type: "string" },
      cli: { type: "string" },
    },
  });
  if (!values.base || !values.head || !values.output) {
    throw new Error(
      "Usage: node analyze.ts --base <sha> --head <sha> --output <report.json> [--summary <file>] [--cli <cli.js>]",
    );
  }

  const repoRoot = process.cwd();
  const specPaths = await findChangedTypeSpecProjects(repoRoot, values.base, values.head);
  console.log(`Found ${specPaths.length} changed TypeSpec project(s).`);
  for (const specPath of specPaths) {
    console.log(`  ${specPath}`);
  }

  const { report, summary } = await analyze({
    repoRoot,
    specPaths,
    baseRevision: values.base,
    headRevision: values.head,
    cliPath: values.cli,
  });

  if (values.summary) {
    await writeFile(values.summary, summary);
  }
  if (reportNeedsAttention(report)) {
    await writeFile(values.output, JSON.stringify(report, null, 2));
  }
  console.log(
    `Analyzed ${report.projects.length} project(s): ${report.findings.length} finding(s), ${report.projects.filter((p) => p.status === "failed").length} failure(s).`,
  );
}

if (import.meta.main) {
  await main();
}
