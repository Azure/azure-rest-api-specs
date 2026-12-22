import * as fs from "node:fs";
import * as path from "node:path";
import { analyzeBehavioralDiscrepancies, classifyApiQualityCategory } from "./analyze-behavior.ts";
import { evaluateExampleOavCompleteness, type XMsExampleDocument } from "./generate-examples.ts";
import {
  GENERATED_EXAMPLES_DIRNAME,
  loadAllProbeTraces,
  loadLedger,
  saveLedger,
} from "./ledger-store.ts";
import { refreshOperationDocumentedPropertySemantics } from "./plan-inventory.ts";
import { renderLocalHtmlReportBundle } from "./render-html-report.ts";
import { isPathOrAncestorDeclaredSecret } from "./sanitize-example.ts";
import {
  API_QUALITY_CATEGORIES,
  DISCREPANCY_RULES,
  type BehavioralDiscrepancy,
  type CoverageLedger,
  type OperationContract,
  type OperationCoverageEntry,
  type TypeSpecSourceLocation,
  type TypeSpecSourceReference,
  type TypeSpecSourceSnippet,
} from "./types.ts";

export interface BlackboxSummaryReport {
  generatedAt: string;
  serviceName: string;
  providerNamespace: string;
  apiVersion: string;
  availableApiVersions: string[];
  armBaseUrl: string;
  typespecProjectDir: string;
  entrypointFile: string;
  disposableResourceGroup?: CoverageLedger["disposableResourceGroup"];
  coverageSummary: {
    totalOperations: number;
    testedOperations: number;
    untestedOperations: number;
    coveragePercent: number;
    passRatePercent: number;
    passedClean: number;
    passedWithMismatch: number;
    failedServiceError: number;
    blocked: number;
    pending: number;
  };
  discrepancySummary: {
    total: number;
    blocking: number;
    warning: number;
    info: number;
    byRule: Record<string, number>;
    byCategory: Record<string, number>;
  };
  discrepancies: BehavioralDiscrepancy[];
  operations: Array<{
    operationId: string;
    method: string;
    pathTemplate: string;
    sourceLocation?: string;
    phase: string;
    status: string;
    attempts: number;
    lastHttpStatus?: number;
    discrepancyCount: number;
    generatedExamplesCount: number;
    blockerReason?: string;
  }>;
  generatedExampleFiles: string[];
  exampleSummary: {
    totalGenerated: number;
    oavComplete: number;
    wireSubsetIncomplete: number;
    incompleteExamples: Array<{
      file: string;
      operationId: string;
      observedStatusCodes: string[];
      missingDeclaredStatusCodes: string[];
      reasons: string[];
    }>;
  };
}

function formatSourceLoc(
  typespecProjectDir: string,
  loc: BehavioralDiscrepancy["sourceLocation"],
): string | undefined {
  if (!loc) {
    return undefined;
  }
  const rel = path.relative(typespecProjectDir, loc.file).replace(/\\/g, "/");
  return `${rel}:${loc.line}`;
}

function scanCompleteOperationEndLine(
  allLines: string[],
  startScanLine: number,
  maxEndLine: number,
): { endLine: number; truncated: boolean } {
  let depth = 0;
  let inBlockComment = false;
  let inTripleString = false;

  for (let lineNum = startScanLine; lineNum <= maxEndLine; lineNum++) {
    const line = allLines[lineNum - 1];
    let inString = false;
    for (let i = 0; i < line.length; i++) {
      const ch = line[i];
      const next = i + 1 < line.length ? line[i + 1] : "";
      const next2 = i + 2 < line.length ? line[i + 2] : "";

      if (inBlockComment) {
        if (ch === "*" && next === "/") {
          inBlockComment = false;
          i++;
        }
        continue;
      }
      if (inTripleString) {
        if (ch === '"' && next === '"' && next2 === '"') {
          inTripleString = false;
          i += 2;
        }
        continue;
      }
      if (inString) {
        if (ch === "\\") {
          i++;
        } else if (ch === '"') {
          inString = false;
        }
        continue;
      }

      if (ch === "/" && next === "/") {
        break;
      }
      if (ch === "/" && next === "*") {
        inBlockComment = true;
        i++;
        continue;
      }
      if (ch === '"' && next === '"' && next2 === '"') {
        inTripleString = true;
        i += 2;
        continue;
      }
      if (ch === '"') {
        inString = true;
        continue;
      }
      if (ch === "=" && next === ">") {
        i++;
        continue;
      }
      if (ch === "<" || ch === "(" || ch === "{" || ch === "[") {
        depth++;
      } else if (ch === ">" || ch === ")" || ch === "}" || ch === "]") {
        depth = Math.max(0, depth - 1);
      } else if (ch === ";" && depth === 0) {
        return { endLine: lineNum, truncated: false };
      }
    }
  }
  return { endLine: maxEndLine, truncated: maxEndLine < allLines.length };
}

function readBoundedTypeSpecSnippet(
  typespecProjectDir: string,
  loc: TypeSpecSourceLocation | undefined,
  fileLinesCache: Map<string, string[] | null>,
  role: TypeSpecSourceReference["role"] = "definition",
): TypeSpecSourceSnippet | undefined {
  if (!loc || !loc.file || loc.line <= 0) {
    return undefined;
  }
  const resolvedFile = path.resolve(loc.file);
  const resolvedProject = path.resolve(typespecProjectDir);
  const normFile = resolvedFile.replace(/\\/g, "/").toLowerCase();
  const normProject = resolvedProject.replace(/\\/g, "/").toLowerCase();
  // Only read .tsp source files inside the TypeSpec project (or specification/ tree) so arbitrary paths are never read.
  if (
    !normFile.endsWith(".tsp") ||
    (!normFile.startsWith(`${normProject}/`) && !normFile.includes("/specification/"))
  ) {
    return undefined;
  }

  let allLines = fileLinesCache.get(resolvedFile);
  if (allLines === undefined) {
    try {
      allLines = fs.existsSync(resolvedFile)
        ? fs.readFileSync(resolvedFile, "utf8").split(/\r?\n/)
        : null;
    } catch {
      allLines = null;
    }
    fileLinesCache.set(resolvedFile, allLines);
  }
  if (!allLines || loc.line > allLines.length) {
    return undefined;
  }

  if (role === "operation") {
    const MAX_OPERATION_SNIPPET_LINES = 40;
    let startLine = loc.line;
    let upBalance = 0;
    for (let probe = loc.line - 1; probe >= Math.max(1, loc.line - 15); probe--) {
      const trimmed = allLines[probe - 1].trim();
      if (!trimmed || trimmed.endsWith(";") || trimmed.endsWith("{") || trimmed.endsWith("*/")) {
        break;
      }
      if (upBalance > 0) {
        startLine = probe;
        for (const ch of trimmed) {
          if (ch === ")" || ch === "}" || ch === "]") upBalance++;
          else if (ch === "(" || ch === "{" || ch === "[") upBalance = Math.max(0, upBalance - 1);
        }
        continue;
      }
      if (trimmed.startsWith("@") || trimmed.startsWith("#")) {
        startLine = probe;
        continue;
      }
      if (trimmed === ")" || trimmed === "})" || trimmed === "])") {
        startLine = probe;
        for (const ch of trimmed) {
          if (ch === ")" || ch === "}" || ch === "]") upBalance++;
          else if (ch === "(" || ch === "{" || ch === "[") upBalance = Math.max(0, upBalance - 1);
        }
        continue;
      }
      break;
    }
    const maxEndLine = Math.min(allLines.length, startLine + MAX_OPERATION_SNIPPET_LINES - 1);
    const { endLine, truncated } = scanCompleteOperationEndLine(allLines, loc.line, maxEndLine);
    const lines = allLines.slice(startLine - 1, endLine);
    if (truncated) {
      lines.push("  // ... (truncated; click the .tsp link above for full declaration)");
    }
    return {
      startLine,
      highlightLine: loc.line,
      lines,
    };
  }

  // Show up to 5 focused lines centered around highlightLine (expanding upward to include enclosing union/model header if close).
  let startLine = Math.max(1, loc.line - 2);
  let endLine = Math.min(allLines.length, loc.line + 2);
  for (let probe = loc.line - 1; probe >= Math.max(1, loc.line - 5); probe--) {
    const trimmed = allLines[probe - 1].trim();
    if (/^(?:union|enum|model|interface)\s+[A-Za-z0-9_]+/.test(trimmed)) {
      startLine = probe;
      break;
    }
  }
  if (endLine - startLine > 6) {
    endLine = Math.min(allLines.length, startLine + 6);
    if (endLine < loc.line) {
      startLine = Math.max(1, loc.line - 3);
      endLine = Math.min(allLines.length, loc.line + 2);
    }
  }
  return {
    startLine,
    highlightLine: loc.line,
    lines: allLines.slice(startLine - 1, endLine),
  };
}

export interface BuildSummaryReportOptions {
  emitHtml?: boolean;
  extraWorkDirs?: string[];
  htmlOutputDir?: string;
}

function reconcileRetainedRoundTripDiscrepancy(
  discrepancy: BehavioralDiscrepancy,
  contract: OperationContract,
): BehavioralDiscrepancy | undefined {
  const droppedProperties = discrepancy.evidence?.droppedProperties;
  if (!Array.isArray(droppedProperties)) {
    return discrepancy;
  }
  const retained = droppedProperties.filter(
    (path): path is string =>
      typeof path === "string" &&
      !isPathOrAncestorDeclaredSecret(path, contract.secretProperties, contract.secretCycleRules) &&
      !isPathOrAncestorDeclaredSecret(path, contract.nonRoundTripBodyProperties ?? []),
  );
  if (retained.length === 0) {
    return undefined;
  }
  if (retained.length === droppedProperties.length) {
    return discrepancy;
  }
  return {
    ...discrepancy,
    summary: `Writable non-secret property(ies) [${retained.join(", ")}] sent in PUT were absent from the resource representation returned by the service.`,
    actualWireBehavior: `Properties omitted in response: [${retained.join(", ")}].`,
    evidence: {
      ...discrepancy.evidence,
      droppedProperties: retained,
    },
  };
}

export function summarizeOperationCoverage(
  entries: OperationCoverageEntry[],
): BlackboxSummaryReport["coverageSummary"] {
  const totalOperations = entries.length;
  const passedClean = entries.filter((entry) => entry.status === "passed").length;
  const passedWithMismatch = entries.filter(
    (entry) => entry.status === "passed_with_mismatch",
  ).length;
  const failedServiceError = entries.filter(
    (entry) => entry.status === "failed_service_error",
  ).length;
  const blocked = entries.filter((entry) => entry.status === "blocked").length;
  const pending = entries.filter(
    (entry) => entry.status === "pending" || entry.status === "skipped",
  ).length;
  const testedOperations = entries.filter(
    (entry) => entry.attempts > 0 || entry.traceFiles.length > 0,
  ).length;
  const untestedOperations = totalOperations - testedOperations;
  const coveragePercent =
    totalOperations === 0 ? 100 : Number(((testedOperations / totalOperations) * 100).toFixed(1));
  const passRatePercent =
    testedOperations === 0 ? 0 : Number(((passedClean / testedOperations) * 100).toFixed(1));
  return {
    totalOperations,
    testedOperations,
    untestedOperations,
    coveragePercent,
    passRatePercent,
    passedClean,
    passedWithMismatch,
    failedServiceError,
    blocked,
    pending,
  };
}

export async function buildSummaryReport(
  workDir: string,
  options?: BuildSummaryReportOptions,
): Promise<{
  jsonPath: string;
  markdownPath: string;
  htmlDir?: string;
  htmlIndexPath?: string;
  report: BlackboxSummaryReport;
}> {
  const { runTypeSpecLiveValidation } = await import("./analyze-behavior.ts");
  const ledger = loadLedger(workDir);
  try {
    if (await refreshOperationDocumentedPropertySemantics(ledger)) {
      ledger.updatedAt = new Date().toISOString();
    }
  } catch {
    // Preserve report generation when the original TypeSpec source tree is unavailable.
  }
  const traces = loadAllProbeTraces(workDir);

  // Deduplicate discrepancies by (operationId, ruleId, summary), re-evaluating TypeSpec schema + behavioral rules across saved traces.
  const dedupedDiscrepancies = new Map<string, BehavioralDiscrepancy>();
  const perOpDiscrepancyCounts = new Map<string, number>();
  for (const trace of traces) {
    const contract = ledger.operations[trace.operationId];
    let recomputed: BehavioralDiscrepancy[] = [];
    if (contract && trace.exchanges[0]) {
      const savedRespErrs = trace.responseSchemaErrors;
      const needsRespLocationBackfill =
        Array.isArray(savedRespErrs) &&
        savedRespErrs.length > 0 &&
        savedRespErrs.some((e) => !e.sourceLocation && !e.propertyLocation);

      const reqErrs =
        trace.requestSchemaErrors ??
        (
          await runTypeSpecLiveValidation(
            ledger.typespecProjectDir,
            ledger.apiVersion,
            contract.operationId,
            trace.exchanges[0],
          )
        ).requestErrors;
      let respErrs = savedRespErrs;
      if (!respErrs || needsRespLocationBackfill) {
        const refreshed = (
          await runTypeSpecLiveValidation(
            ledger.typespecProjectDir,
            ledger.apiVersion,
            contract.operationId,
            trace.exchanges[0],
          )
        ).responseErrors;
        if (refreshed.length > 0 || !respErrs) {
          respErrs = refreshed;
        }
      }
      recomputed = analyzeBehavioralDiscrepancies({
        contract,
        expectError: trace.expectError,
        exchanges: trace.exchanges,
        observedLro: trace.observedLro,
        requestSchemaErrors: reqErrs,
        responseSchemaErrors: respErrs,
        armBaseUrl: ledger.armBaseUrl,
      });
    }
    // Use freshly recomputed rules as authoritative when the trace has a contract and initial exchange,
    // retaining probe-time-only ROUNDTRIP-MUTABILITY-DRIFT (which requires runtime priorPutBody).
    const traceDiscrepanciesForReport =
      contract && trace.exchanges[0]
        ? [
            ...recomputed,
            ...trace.discrepancies.flatMap((d) => {
              if (d.ruleId !== DISCREPANCY_RULES.ROUNDTRIP_MUTABILITY_DRIFT) {
                return [];
              }
              const reconciled = reconcileRetainedRoundTripDiscrepancy(d, contract);
              return reconciled ? [reconciled] : [];
            }),
          ]
        : trace.discrepancies;
    for (const d of traceDiscrepanciesForReport) {
      if (!d.sourceLocation && contract?.sourceLocation) {
        d.sourceLocation = contract.sourceLocation;
      }
      d.category = d.category ?? classifyApiQualityCategory(d);
      const key = `${d.operationId}::${d.ruleId}::${d.summary}`;
      const existing = dedupedDiscrepancies.get(key);
      if (!existing) {
        dedupedDiscrepancies.set(key, d);
        perOpDiscrepancyCounts.set(
          d.operationId,
          (perOpDiscrepancyCounts.get(d.operationId) ?? 0) + 1,
        );
      } else if (
        (!existing.relatedLocations || existing.relatedLocations.length <= 1) &&
        d.relatedLocations &&
        d.relatedLocations.length > (existing.relatedLocations?.length ?? 0)
      ) {
        existing.relatedLocations = d.relatedLocations;
        if (d.evidence?.issues) {
          existing.evidence = { ...existing.evidence, issues: d.evidence.issues };
        }
      }
    }
  }
  const tracedOperations = new Set(traces.map((t) => t.operationId));
  for (const [opId, entry] of Object.entries(ledger.coverage)) {
    if (tracedOperations.has(opId) || perOpDiscrepancyCounts.has(opId)) {
      entry.discrepancyCount = perOpDiscrepancyCounts.get(opId) ?? 0;
      if (entry.status === "passed" && entry.discrepancyCount > 0) {
        entry.status = "passed_with_mismatch";
      } else if (entry.status === "passed_with_mismatch" && entry.discrepancyCount === 0) {
        entry.status = "passed";
      }
    }
  }
  saveLedger(workDir, ledger);
  const discrepancies = [...dedupedDiscrepancies.values()];

  const snippetFileCache = new Map<string, string[] | null>();
  for (const d of discrepancies) {
    if ((!d.relatedLocations || d.relatedLocations.length === 0) && d.sourceLocation) {
      d.relatedLocations = [
        {
          role: "operation",
          symbol: d.operationId,
          location: d.sourceLocation,
        },
      ];
    }
    if (d.relatedLocations && d.relatedLocations.length > 0) {
      for (const ref of d.relatedLocations) {
        if (!ref.snippet) {
          ref.snippet = readBoundedTypeSpecSnippet(
            ledger.typespecProjectDir,
            ref.location,
            snippetFileCache,
            ref.role,
          );
        }
      }
    }
  }

  const byRule: Record<string, number> = {};
  const byCategory: Record<string, number> = {
    [API_QUALITY_CATEGORIES.LIVE_BREAKING_CHANGE]: 0,
    [API_QUALITY_CATEGORIES.UNDOCUMENTED_BEHAVIOR]: 0,
    [API_QUALITY_CATEGORIES.SPEC_BEHAVIOR_INCONSISTENCY]: 0,
    [API_QUALITY_CATEGORIES.NOT_PUBLIC_FACING]: 0,
    [API_QUALITY_CATEGORIES.API_DESIGN_GAP]: 0,
  };
  let blocking = 0;
  let warning = 0;
  let info = 0;
  for (const d of discrepancies) {
    byRule[d.ruleId] = (byRule[d.ruleId] ?? 0) + 1;
    const cat = d.category ?? classifyApiQualityCategory(d);
    d.category = cat;
    byCategory[cat] = (byCategory[cat] ?? 0) + 1;
    if (d.severity === "blocking") blocking++;
    else if (d.severity === "warning") warning++;
    else info++;
  }

  const orderedEntries = ledger.executionOrder.map((opId) => ledger.coverage[opId]);
  const coverageSummary = summarizeOperationCoverage(orderedEntries);

  const examplesDir = path.join(workDir, GENERATED_EXAMPLES_DIRNAME, ledger.apiVersion);
  const generatedExampleFiles = fs.existsSync(examplesDir)
    ? fs
        .readdirSync(examplesDir)
        .filter((f) => f.endsWith(".json"))
        .sort()
        .map((f) => path.join(examplesDir, f))
    : [];

  let oavCompleteCount = 0;
  const incompleteExamples: BlackboxSummaryReport["exampleSummary"]["incompleteExamples"] = [];
  for (const exFile of generatedExampleFiles) {
    try {
      const parsed = JSON.parse(fs.readFileSync(exFile, "utf8")) as Partial<XMsExampleDocument>;
      const opId = parsed.operationId ?? path.basename(exFile, ".json");
      const oavCheck = evaluateExampleOavCompleteness(ledger.operations[opId], {
        responses: parsed.responses ?? {},
      });
      if (oavCheck.oavComplete) {
        oavCompleteCount++;
      } else {
        incompleteExamples.push({
          file: exFile,
          operationId: opId,
          observedStatusCodes: oavCheck.observedStatusCodes,
          missingDeclaredStatusCodes: oavCheck.missingDeclaredStatusCodes,
          reasons: oavCheck.oavIssues,
        });
      }
    } catch (err) {
      incompleteExamples.push({
        file: exFile,
        operationId: path.basename(exFile, ".json"),
        observedStatusCodes: [],
        missingDeclaredStatusCodes: [],
        reasons: [err instanceof Error ? err.message : String(err)],
      });
    }
  }

  const report: BlackboxSummaryReport = {
    generatedAt: new Date().toISOString(),
    serviceName: ledger.serviceName,
    providerNamespace: ledger.providerNamespace,
    apiVersion: ledger.apiVersion,
    availableApiVersions: ledger.availableApiVersions,
    armBaseUrl: ledger.armBaseUrl,
    typespecProjectDir: ledger.typespecProjectDir,
    entrypointFile: ledger.entrypointFile,
    disposableResourceGroup: ledger.disposableResourceGroup,
    coverageSummary,
    discrepancySummary: {
      total: discrepancies.length,
      blocking,
      warning,
      info,
      byRule,
      byCategory,
    },
    discrepancies,
    operations: orderedEntries.map((e) => ({
      operationId: e.operationId,
      method: e.method,
      pathTemplate: e.pathTemplate,
      sourceLocation: formatSourceLoc(ledger.typespecProjectDir, e.sourceLocation),
      phase: e.phase,
      status: e.status,
      attempts: e.attempts,
      lastHttpStatus: e.lastHttpStatus,
      discrepancyCount: e.discrepancyCount,
      generatedExamplesCount: e.generatedExamples.length,
      blockerReason: e.blockerReason,
    })),
    generatedExampleFiles,
    exampleSummary: {
      totalGenerated: generatedExampleFiles.length,
      oavComplete: oavCompleteCount,
      wireSubsetIncomplete: incompleteExamples.length,
      incompleteExamples,
    },
  };

  const jsonPath = path.join(workDir, "blackbox-report.json");
  const markdownPath = path.join(workDir, "blackbox-report.md");
  fs.writeFileSync(jsonPath, `${JSON.stringify(report, null, 2)}\n`, "utf8");
  fs.writeFileSync(markdownPath, renderMarkdownReport(report), "utf8");

  let htmlDir: string | undefined;
  let htmlIndexPath: string | undefined;
  if (options?.emitHtml !== false) {
    const htmlBundle = await renderLocalHtmlReportBundle({
      workDir,
      precomputedPrimaryReport: report,
      extraWorkDirs: options?.extraWorkDirs,
      outputDir: options?.htmlOutputDir,
    });
    htmlDir = htmlBundle.htmlDir;
    htmlIndexPath = htmlBundle.htmlIndexPath;
  }

  return {
    jsonPath,
    markdownPath,
    ...(htmlDir ? { htmlDir } : {}),
    ...(htmlIndexPath ? { htmlIndexPath } : {}),
    report,
  };
}

function renderMarkdownReport(report: BlackboxSummaryReport): string {
  const lines: string[] = [];
  lines.push(
    `# ARM TypeSpec Blackbox Report: \`${report.providerNamespace}\` (\`${report.apiVersion}\`)`,
  );
  lines.push("");
  lines.push(`- **Generated at**: ${report.generatedAt}`);
  lines.push(`- **TypeSpec Project**: \`${report.typespecProjectDir}\``);
  lines.push(`- **Target ARM Endpoint**: \`${report.armBaseUrl}\``);
  lines.push(
    `- **API Coverage**: **${report.coverageSummary.testedOperations} / ${report.coverageSummary.totalOperations} (${report.coverageSummary.coveragePercent}%)**`,
  );
  lines.push(
    `- **API Pass Rate**: **${report.coverageSummary.passedClean} / ${report.coverageSummary.testedOperations} (${report.coverageSummary.passRatePercent}%)**`,
  );
  lines.push(
    `  - Passed with spec mismatch: ${report.coverageSummary.passedWithMismatch} | Service error: ${report.coverageSummary.failedServiceError} | Blocked: ${report.coverageSummary.blocked} | Pending/skipped: ${report.coverageSummary.pending} | Untested (zero attempts): ${report.coverageSummary.untestedOperations}`,
  );
  lines.push(
    `- **Behavioral Discrepancies**: **${report.discrepancySummary.total}** (Blocking: ${report.discrepancySummary.blocking}, Warning: ${report.discrepancySummary.warning}, Info: ${report.discrepancySummary.info})`,
  );
  lines.push(
    `- **Generated Sanitized Examples**: **${report.exampleSummary.totalGenerated}** (**${report.exampleSummary.oavComplete}** OAV-complete for \`--write-to-spec\`, **${report.exampleSummary.wireSubsetIncomplete}** wire-subset partial 2xx)`,
  );
  if (report.disposableResourceGroup) {
    lines.push(
      `- **Disposable Test RG**: \`${report.disposableResourceGroup.name}\` (${report.disposableResourceGroup.location}) — cleanup status: **\`${report.disposableResourceGroup.cleanupStatus}\`**`,
    );
  }
  lines.push("");

  lines.push("## 1. TypeSpec-vs-Service Behavioral Discrepancies");
  lines.push("");
  if (report.discrepancies.length === 0) {
    lines.push(
      "No TypeSpec-vs-service behavioral discrepancies were detected across tested operations.",
    );
    lines.push("");
  } else {
    lines.push("### Discrepancies by API Quality Category");
    lines.push("");
    lines.push("| API Quality Category | Count |");
    lines.push("| --- | --- |");
    for (const [catName, count] of Object.entries(report.discrepancySummary.byCategory)) {
      lines.push(`| ${catName} | ${count} |`);
    }
    lines.push("");

    for (const d of report.discrepancies) {
      const badge =
        d.severity === "blocking"
          ? "[BLOCKING]"
          : d.severity === "warning"
            ? "[WARNING]"
            : "[INFO]";
      const locLabel = formatSourceLoc(report.typespecProjectDir, d.sourceLocation);
      const category = d.category ?? classifyApiQualityCategory(d);
      const roleLabels: Record<TypeSpecSourceReference["role"], string> = {
        definition: "Type Definition",
        property: "Property",
        operation: "Operation",
      };
      const provParts = (d.relatedLocations ?? []).map((ref) => {
        const refLoc = formatSourceLoc(report.typespecProjectDir, ref.location);
        return `**${roleLabels[ref.role]}**: \`${ref.symbol}\` (\`${refLoc ?? ref.location.file}\`)`;
      });
      lines.push(
        `### ${badge} \`${d.ruleId}\` — \`${d.operationId}\`${locLabel ? ` (\`${locLabel}\`)` : ""}`,
      );
      lines.push("");
      lines.push(`- **Category**: ${category}`);
      if (provParts.length > 0) {
        lines.push(`- **TypeSpec Provenance**: ${provParts.join(" · ")}`);
      }
      lines.push(`- **Summary**: ${d.summary}`);
      lines.push(`- **TypeSpec Expectation**: ${d.specExpectation}`);
      lines.push(`- **Actual Live Behavior**: ${d.actualWireBehavior}`);
      lines.push("");
    }
  }

  lines.push("## 2. Operation Coverage Matrix");
  lines.push("");
  lines.push(
    "| Operation ID | TypeSpec Source | Method | Phase | Status | HTTP | Discrepancies | Examples | Notes |",
  );
  lines.push("| --- | --- | --- | --- | --- | --- | --- | --- | --- |");
  for (const op of report.operations) {
    const note = op.blockerReason
      ? op.blockerReason
          .slice(0, 100)
          .replace(/\\/g, "\\\\")
          .replace(/\|/g, "\\|")
          .replace(/\r?\n/g, " ")
      : "";
    lines.push(
      `| \`${op.operationId}\` | ${op.sourceLocation ? `\`${op.sourceLocation}\`` : "-"} | \`${op.method}\` | ${op.phase} | \`${op.status}\` | ${op.lastHttpStatus ?? "-"} | ${op.discrepancyCount} | ${op.generatedExamplesCount} | ${note} |`,
    );
  }
  lines.push("");

  lines.push("## 3. Generated Real-Life Examples");
  lines.push("");
  if (report.generatedExampleFiles.length === 0) {
    lines.push("No example files generated yet.");
  } else {
    const incompleteByFile = new Map(
      report.exampleSummary.incompleteExamples.map((item) => [item.file, item]),
    );
    for (const exFile of report.generatedExampleFiles) {
      const inc = incompleteByFile.get(exFile);
      if (inc) {
        const missingNote =
          inc.missingDeclaredStatusCodes.length > 0
            ? `, missing declared \`[${inc.missingDeclaredStatusCodes.join(", ")}]\``
            : "";
        lines.push(
          `- \`${path.basename(exFile)}\` — wire-subset \`[${inc.observedStatusCodes.join(", ")}]\`${missingNote}; skipped by \`--write-to-spec\` (\`${exFile}\`)`,
        );
      } else {
        lines.push(`- \`${path.basename(exFile)}\` — OAV-complete (\`${exFile}\`)`);
      }
    }
  }
  lines.push("");

  return lines.join("\n");
}
