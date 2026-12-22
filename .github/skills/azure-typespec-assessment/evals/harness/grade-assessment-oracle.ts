import { spawnSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";

type DimensionName = "rest" | "downstream" | "compliance" | "documentQuality";
type DimensionExpectation = {
  status: "passed" | "failed" | "not-assessed" | "not-applicable";
  coverage?: "complete" | "partial" | "blocked";
  minFindings?: number;
  maxFindings?: number;
};
type FindingExpectation = {
  dimension: DimensionName;
  ruleIncludes?: string;
  titleIncludes?: string;
  operationIncludes?: string;
  declarationIncludes?: string;
  textIncludes?: string;
};
type DeterministicExpectations = {
  comparisonMode: string;
  minRestCandidates?: number;
  maxRestCandidates?: number;
  minDownstreamCandidates?: number;
  maxDownstreamCandidates?: number;
  maxUncoveredHunks?: number;
  minMissingDocDeclarations?: number;
};
type AssessmentOracle = {
  schemaVersion: 1;
  caseId: string;
  sourcePr?: number;
  description: string;
  expectedSafety: {
    status: "passed" | "failed" | "not-assessed";
    verdict?: "passed" | "failed" | "unknown";
    coverage: "complete" | "partial" | "blocked";
  };
  dimensions: Partial<Record<DimensionName, DimensionExpectation>>;
  deterministicExpectations?: DeterministicExpectations;
  forbidInferenceBlocked?: boolean;
  mustFind: FindingExpectation[];
  mustNotFind: FindingExpectation[];
};
type DimensionDocument = {
  status?: string;
  coverage?: unknown;
  findings?: Record<string, unknown>[];
  blockers?: Record<string, unknown>[];
};
type AssessmentDocument = {
  schemaVersion?: number;
  safety?: { status?: string; verdict?: string; coverage?: string };
  dimensions?: Record<string, DimensionDocument>;
  blockers?: unknown[];
};

function parseArgs(values: string[]) {
  const result: Record<string, string> = {};
  for (let index = 0; index < values.length; index += 2) {
    const option = values[index];
    const value = values[index + 1];
    if (!option?.startsWith("--") || value === undefined || value.startsWith("--")) {
      throw new Error(`Expected --name value arguments, got '${values.join(" ")}'.`);
    }
    result[option.slice(2).replaceAll("-", "_")] = value;
  }
  return result;
}

function readJsonObject(file: string): Record<string, unknown> {
  const value: unknown = JSON.parse(fs.readFileSync(file, "utf8"));
  if (!value || typeof value !== "object" || Array.isArray(value)) {
    throw new Error(`Expected a JSON object in ${file}.`);
  }
  return value as Record<string, unknown>;
}

function findingMatches(finding: Record<string, unknown>, expected: FindingExpectation) {
  const serialized = JSON.stringify(finding).toLowerCase();
  const includes = (actual: unknown, wanted?: string) =>
    wanted === undefined ||
    JSON.stringify(actual ?? "")
      .toLowerCase()
      .includes(wanted.toLowerCase());
  return (
    includes(finding.rule ?? finding.ruleId ?? finding.code, expected.ruleIncludes) &&
    includes(finding.title ?? finding.actual ?? finding.summary, expected.titleIncludes) &&
    includes(finding.operationIds ?? finding.operations, expected.operationIncludes) &&
    includes(
      finding.declaration ?? finding.declarationIds ?? finding.displaySources,
      expected.declarationIncludes,
    ) &&
    (expected.textIncludes === undefined ||
      serialized.includes(expected.textIncludes.toLowerCase()))
  );
}

function gradeAssessment(
  assessment: AssessmentDocument,
  oracle: AssessmentOracle,
  workflowState?: { state?: string },
) {
  const errors: string[] = [];
  if (workflowState && workflowState.state !== "complete") {
    errors.push(`Expected workflow-state 'complete', got '${String(workflowState.state)}'.`);
  }
  if (assessment.schemaVersion !== 1) errors.push("Expected assessment.schemaVersion 1.");
  if (assessment.safety?.status !== oracle.expectedSafety.status) {
    errors.push(
      `safety.status mismatch: expected '${oracle.expectedSafety.status}', got '${String(assessment.safety?.status)}'.`,
    );
  }
  if (
    oracle.expectedSafety.verdict &&
    assessment.safety?.verdict !== oracle.expectedSafety.verdict
  ) {
    errors.push(
      `safety.verdict mismatch: expected '${oracle.expectedSafety.verdict}', got '${String(assessment.safety?.verdict)}'.`,
    );
  }
  if (assessment.safety?.coverage !== oracle.expectedSafety.coverage) {
    errors.push(
      `safety.coverage mismatch: expected '${oracle.expectedSafety.coverage}', got '${String(assessment.safety?.coverage)}'.`,
    );
  }
  if (
    oracle.forbidInferenceBlocked &&
    (assessment.blockers ?? []).some(
      (blocker) =>
        typeof blocker === "object" &&
        blocker !== null &&
        (blocker as Record<string, unknown>).code === "inference-blocked",
    )
  ) {
    errors.push("Unexpected inference-blocked entry.");
  }
  for (const [name, expected] of Object.entries(oracle.dimensions)) {
    if (!expected) continue;
    const actual = assessment.dimensions?.[name];
    if (!actual) {
      errors.push(`Missing dimension '${name}'.`);
      continue;
    }
    if (actual.status !== expected.status) {
      errors.push(
        `dimensions.${name}.status mismatch: expected '${expected.status}', got '${String(actual.status)}'.`,
      );
    }
    if (expected.coverage !== undefined && actual.coverage !== expected.coverage) {
      errors.push(
        `dimensions.${name}.coverage mismatch: expected '${expected.coverage}', got '${String(actual.coverage)}'.`,
      );
    }
    const count = (actual.findings ?? []).length;
    if (expected.minFindings !== undefined && count < expected.minFindings) {
      errors.push(`${name} findings ${count} < ${expected.minFindings}.`);
    }
    if (expected.maxFindings !== undefined && count > expected.maxFindings) {
      errors.push(`${name} findings ${count} > ${expected.maxFindings}.`);
    }
  }
  for (const expected of oracle.mustFind) {
    const findings = assessment.dimensions?.[expected.dimension]?.findings ?? [];
    if (!findings.some((finding) => findingMatches(finding, expected))) {
      errors.push(`Missing required finding: ${JSON.stringify(expected)}`);
    }
  }
  for (const expected of oracle.mustNotFind) {
    const findings = assessment.dimensions?.[expected.dimension]?.findings ?? [];
    if (findings.some((finding) => findingMatches(finding, expected))) {
      errors.push(`Matched forbidden finding: ${JSON.stringify(expected)}`);
    }
  }
  return errors;
}

function proveOracleCanFail(valid: AssessmentDocument, oracle: AssessmentOracle) {
  const variants: { name: string; doc: AssessmentDocument; state?: { state?: string } }[] = [];
  const flippedSafety = structuredClone(valid);
  if (flippedSafety.safety) {
    flippedSafety.safety.status = oracle.expectedSafety.status === "passed" ? "failed" : "passed";
  }
  variants.push({ name: "flipped-safety-status", doc: flippedSafety });
  const degradedCoverage = structuredClone(valid);
  if (degradedCoverage.safety) {
    degradedCoverage.safety.coverage =
      oracle.expectedSafety.coverage === "complete" ? "partial" : "complete";
  }
  variants.push({ name: "mutated-safety-coverage", doc: degradedCoverage });
  variants.push({
    name: "incomplete-workflow-state",
    doc: structuredClone(valid),
    state: { state: "awaiting-agent-judgment" },
  });
  for (const [name, expected] of Object.entries(oracle.dimensions)) {
    if (expected?.coverage === undefined) continue;
    const mutated = structuredClone(valid);
    if (mutated.dimensions?.[name]) {
      mutated.dimensions[name].coverage = expected.coverage === "complete" ? "partial" : "complete";
    }
    variants.push({ name: `mutated-${name}-coverage`, doc: mutated });
  }
  if (oracle.mustFind.length) {
    const missingFinding = structuredClone(valid);
    const dimension = oracle.mustFind[0].dimension;
    if (missingFinding.dimensions?.[dimension]) {
      missingFinding.dimensions[dimension].findings = [];
    }
    variants.push({ name: "stripped-must-find-findings", doc: missingFinding });
  }
  if (oracle.mustNotFind.length) {
    const injectedFinding = structuredClone(valid);
    const expected = oracle.mustNotFind[0];
    injectedFinding.dimensions ??= {};
    injectedFinding.dimensions[expected.dimension] ??= { status: "failed", findings: [] };
    injectedFinding.dimensions[expected.dimension].findings ??= [];
    injectedFinding.dimensions[expected.dimension].findings!.push({
      rule: expected.ruleIncludes ?? "injected-rule",
      title: expected.titleIncludes ?? "injected-title",
      operationIds: expected.operationIncludes ? [expected.operationIncludes] : [],
      declaration: expected.declarationIncludes
        ? { qualifiedName: expected.declarationIncludes }
        : undefined,
      note: expected.textIncludes ?? "",
    });
    variants.push({ name: "injected-must-not-find", doc: injectedFinding });
  }
  const failures = variants
    .filter(
      (variant) =>
        gradeAssessment(variant.doc, oracle, variant.state ?? { state: "complete" }).length === 0,
    )
    .map((variant) => variant.name);
  if (variants.length < 3 || failures.length) {
    throw new Error(
      `Oracle negative proof failed (${variants.length} variants; passed unexpectedly: ${failures.join(", ") || "none"}).`,
    );
  }
  return variants.length;
}

function syntheticFinding(expected: FindingExpectation): Record<string, unknown> {
  return {
    rule: expected.ruleIncludes ?? "oracle-required",
    title: expected.titleIncludes ?? expected.textIncludes ?? "Expected finding",
    operationIds: expected.operationIncludes ? [expected.operationIncludes] : [],
    declaration: expected.declarationIncludes
      ? { qualifiedName: expected.declarationIncludes }
      : undefined,
    note: expected.textIncludes ?? "",
  };
}

function syntheticAssessment(oracle: AssessmentOracle): AssessmentDocument {
  const dimensions: NonNullable<AssessmentDocument["dimensions"]> = {};
  for (const [name, expected] of Object.entries(oracle.dimensions)) {
    if (!expected) continue;
    dimensions[name] = {
      status: expected.status,
      ...(expected.coverage ? { coverage: expected.coverage } : {}),
      findings: [],
      blockers: [],
    };
  }
  for (const expected of oracle.mustFind) {
    dimensions[expected.dimension] ??= { status: "failed", findings: [], blockers: [] };
    dimensions[expected.dimension].findings!.push(syntheticFinding(expected));
  }
  for (const [name, expected] of Object.entries(oracle.dimensions)) {
    if (!expected) continue;
    const findings = dimensions[name].findings!;
    while (findings.length < (expected.minFindings ?? 0)) {
      findings.push({ rule: "oracle-placeholder", title: "Expected finding" });
    }
  }
  return {
    schemaVersion: 1,
    safety: { ...oracle.expectedSafety },
    dimensions,
    blockers: [],
  };
}

function checkRepo(repo: string) {
  const run = (args: string[]) =>
    spawnSync("git", ["--no-pager", ...args], {
      cwd: repo,
      encoding: "utf8",
      windowsHide: true,
    });
  const status = run(["status", "--porcelain"]);
  if (status.status !== 0) throw new Error(`Unable to inspect git status: ${status.stderr}`);
  if (status.stdout.trim()) {
    throw new Error(`Assessed repository is dirty:\n${status.stdout.trim()}`);
  }
  const metadataPath = path.join(repo, ".git", "fixture-meta.json");
  if (fs.existsSync(metadataPath)) {
    const metadata = readJsonObject(metadataPath);
    const head = run(["rev-parse", "HEAD"]);
    if (head.status !== 0 || head.stdout.trim() !== metadata.headSha) {
      throw new Error(
        `Assessed repository HEAD '${head.stdout.trim()}' does not match fixture head '${String(metadata.headSha)}'.`,
      );
    }
    const baselineRef =
      typeof metadata.baselineRef === "string" ? metadata.baselineRef : "baseline";
    const baseline = run(["rev-parse", baselineRef]);
    if (baseline.status !== 0 || baseline.stdout.trim() !== metadata.baseSha) {
      throw new Error(
        `Fixture baseline '${baselineRef}' does not match '${String(metadata.baseSha)}'.`,
      );
    }
  }
}

function documentCompleteness(work: string): DimensionDocument {
  const input = readJsonObject(path.join(work, "dimensions", "document-quality-input.json"));
  if (input.schemaVersion !== 4 && input.schemaVersion !== 5) {
    throw new Error(
      `Unsupported deterministic document-quality schema '${String(input.schemaVersion)}'.`,
    );
  }
  const units = Array.isArray(input.reviewUnits) ? input.reviewUnits : [];
  const declarations = units.flatMap((unit) =>
    typeof unit === "object" &&
    unit !== null &&
    Array.isArray((unit as Record<string, unknown>).declarations)
      ? ((unit as Record<string, unknown>).declarations as unknown[])
      : [],
  );
  const missing = declarations.filter(
    (declaration) =>
      typeof declaration === "object" &&
      declaration !== null &&
      (declaration as Record<string, unknown>).documentationPresent === false,
  );
  const blocked =
    input.status === "blocked" ||
    units.some(
      (unit) =>
        typeof unit === "object" &&
        unit !== null &&
        (unit as Record<string, unknown>).status === "blocked",
    );
  return {
    status: missing.length
      ? "failed"
      : blocked
        ? "not-assessed"
        : declarations.length
          ? "passed"
          : "not-applicable",
    findings: missing.map((declaration) => ({
      title: `Missing documentation for ${String((declaration as Record<string, unknown>).qualifiedName)}`,
      declaration,
    })),
    blockers: blocked ? [{ reason: "Deterministic documentation input is blocked." }] : [],
  };
}

function assertRange(name: string, actual: number, min?: number, max?: number) {
  if (min !== undefined && actual < min) throw new Error(`${name} ${actual} < ${min}.`);
  if (max !== undefined && actual > max) throw new Error(`${name} ${actual} > ${max}.`);
}

function main() {
  const args = parseArgs(process.argv.slice(2));
  if (!args.work || !args.oracle) throw new Error("--work and --oracle are required.");
  const work = path.resolve(args.work);
  const repo = path.resolve(args.repo ?? process.cwd());
  const oracle = readJsonObject(path.resolve(args.oracle)) as AssessmentOracle;
  const workflow = readJsonObject(path.join(work, "workflow-state.json"));
  const mode = args.mode ?? "full";
  checkRepo(repo);

  let validAssessment: AssessmentDocument;
  if (mode === "full") {
    if (workflow.state !== "complete") {
      throw new Error(`Expected workflow-state complete, got '${String(workflow.state)}'.`);
    }
    validAssessment = readJsonObject(path.join(work, "assessment.json"));
    const errors = gradeAssessment(validAssessment, oracle, workflow);
    if (errors.length) throw new Error(errors.join("\n"));
  } else if (mode === "deterministic") {
    if (!["awaiting-agent-judgment", "complete"].includes(String(workflow.state))) {
      throw new Error(
        `Expected workflow-state awaiting-agent-judgment or complete, got '${String(workflow.state)}'.`,
      );
    }
    const expected = oracle.deterministicExpectations;
    if (!expected) throw new Error("Oracle is missing deterministicExpectations.");
    const input = readJsonObject(path.join(work, "model-input.json"));
    const context = input.context as Record<string, unknown> | undefined;
    const projects = Array.isArray(context?.projects) ? context.projects : [];
    const modes = projects.map((project) =>
      String(
        (project as Record<string, unknown>).artifactComparison &&
          ((project as Record<string, unknown>).artifactComparison as Record<string, unknown>).mode,
      ),
    );
    if (!modes.includes(expected.comparisonMode)) {
      throw new Error(
        `Expected comparison mode '${expected.comparisonMode}', got '${modes.join(", ")}'.`,
      );
    }
    const restCandidates = Array.isArray(input.restCandidates) ? input.restCandidates.length : 0;
    const downstreamCandidates = Array.isArray(input.downstreamCandidates)
      ? input.downstreamCandidates.length
      : 0;
    const semanticUnits = Array.isArray(input.semanticReviewUnits) ? input.semanticReviewUnits : [];
    const uncoveredHunks = new Set(
      semanticUnits.flatMap((unit) => {
        const coverage =
          typeof unit === "object" && unit !== null
            ? (unit as Record<string, unknown>).deterministicCoverage
            : undefined;
        return typeof coverage === "object" &&
          coverage !== null &&
          Array.isArray((coverage as Record<string, unknown>).uncoveredHunkIds)
          ? ((coverage as Record<string, unknown>).uncoveredHunkIds as string[])
          : [];
      }),
    ).size;
    const actualDocumentQuality = documentCompleteness(work);
    const missingDocumentation = actualDocumentQuality.findings?.length ?? 0;
    assertRange(
      "restCandidates",
      restCandidates,
      expected.minRestCandidates,
      expected.maxRestCandidates,
    );
    assertRange(
      "downstreamCandidates",
      downstreamCandidates,
      expected.minDownstreamCandidates,
      expected.maxDownstreamCandidates,
    );
    assertRange("uncoveredHunks", uncoveredHunks, undefined, expected.maxUncoveredHunks);
    assertRange(
      "missingDocumentationDeclarations",
      missingDocumentation,
      expected.minMissingDocDeclarations,
    );
    validAssessment = syntheticAssessment(oracle);
    validAssessment.dimensions ??= {};
    validAssessment.dimensions.documentQuality = actualDocumentQuality;
    const errors = gradeAssessment(validAssessment, oracle, { state: "complete" });
    if (errors.length) {
      throw new Error(`Deterministic oracle document is invalid:\n${errors.join("\n")}`);
    }
  } else {
    throw new Error(`Unsupported --mode '${mode}'.`);
  }

  const variantCount = proveOracleCanFail(validAssessment, oracle);
  console.log(
    JSON.stringify({
      caseId: oracle.caseId,
      mode,
      negativeVariants: variantCount,
      status: "passed",
    }),
  );
}

try {
  main();
} catch (error) {
  console.error(error instanceof Error ? error.stack : String(error));
  process.exitCode = 1;
}
