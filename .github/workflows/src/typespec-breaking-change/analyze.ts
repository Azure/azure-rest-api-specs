import { spawnSync } from "node:child_process";
import { mkdtemp, readFile, rm, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { isAbsolute, join, relative, resolve, sep } from "node:path";
import { parseArgs } from "node:util";
import {
  reportNeedsAttention,
  type BreakingChangeFinding,
  type BreakingChangeLocation,
  type BreakingChangeProjectResult,
  type TypeSpecBreakingChangeReport,
} from "./report.ts";

/*
  Runs the TypeSpec breaking change CLI for each impacted project and writes:
  - a job summary with the CLI's Markdown report per project, and
  - a compact JSON report consumed by Summarize Checks, only when there is something to surface.

  Test mode: this script always exits 0 so the check never blocks a PR. Analysis failures are
  recorded in the report and surfaced in the PR comment instead.
*/

const SUMMARY_TITLE = "TypeSpec Breaking Change Analysis [TEST - informational, not blocking]";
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
  const file = location.file.replaceAll("\\", "/");
  const root = repoRoot.replaceAll("\\", "/").replace(/\/?$/, "/");
  if (file.startsWith(root)) {
    return { file: file.slice(root.length), line: location.line, revision: "head" };
  }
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

function getCliCommand(repoRoot: string, cliPath: string | undefined): [string, string[]] {
  if (cliPath) {
    return [process.execPath, [resolve(cliPath)]];
  }
  const bin =
    process.platform === "win32" ? "typespec-breaking-change.cmd" : "typespec-breaking-change";
  return [join(repoRoot, "node_modules", ".bin", bin), []];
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
    const [command, prefixArgs] = getCliCommand(repoRoot, cliPath);
    console.log(`::group::${specPath}`);
    const result = spawnSync(
      command,
      [
        ...prefixArgs,
        join(repoRoot, specPath),
        "--base-ref",
        baseRevision,
        "--json-output",
        jsonPath,
        "--markdown-output",
        markdownPath,
        "--omit-title",
      ],
      {
        cwd: repoRoot,
        encoding: "utf8",
        maxBuffer: 64 * 1024 * 1024,
        timeout: PROJECT_TIMEOUT_MS,
        shell: process.platform === "win32" && !cliPath,
      },
    );
    process.stdout.write(result.stdout ?? "");
    process.stderr.write(result.stderr ?? "");
    console.log("::endgroup::");

    // Exit 0: no unjustified errors; 1: unjustified errors; anything else: analysis failure.
    const cliReport =
      result.status === 0 || result.status === 1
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

    const outputLines = `${result.stderr ?? ""}\n${result.stdout ?? ""}`
      .split("\n")
      .map((line) => line.trim())
      .filter(Boolean);
    const failureLine =
      outputLines.find((line) => line.startsWith("Analysis failed:")) ??
      result.error?.message ??
      outputLines.find((line) => /error/i.test(line)) ??
      `Exited with code ${result.status ?? result.signal}`;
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
  const summary = [`# ${SUMMARY_TITLE}`, ""];
  if (specPaths.length === 0) {
    summary.push("No impacted TypeSpec projects were found.");
  }

  for (const specPath of specPaths) {
    const normalized = relative(repoRoot, resolve(repoRoot, specPath)).split(sep).join("/");
    const result = await analyzeProject(repoRoot, normalized, baseRevision, cliPath);
    report.projects.push(result.project);
    report.findings.push(...result.findings);
    summary.push(`## ${normalized}`, "", result.markdown.trim() || "No findings.", "");
  }

  return { report, summary: summary.join("\n") };
}

async function main(): Promise<void> {
  const { values } = parseArgs({
    options: {
      base: { type: "string" },
      head: { type: "string" },
      "folders-file": { type: "string" },
      output: { type: "string" },
      summary: { type: "string" },
      cli: { type: "string" },
    },
  });
  if (!values.base || !values.head || !values["folders-file"] || !values.output) {
    throw new Error(
      "Usage: node analyze.ts --base <sha> --head <sha> --folders-file <file> --output <report.json> [--summary <file>] [--cli <cli.js>]",
    );
  }

  const repoRoot = process.cwd();
  const specPaths = (await readFile(values["folders-file"], "utf8"))
    .split(/\r?\n/)
    .map((line) => line.trim())
    .filter(Boolean);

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
