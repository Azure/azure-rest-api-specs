import { createHash } from "node:crypto";

/*
  Report contract between the unprivileged "TypeSpec Breaking Change - Analyze Code" workflow and
  the privileged Summarize Checks reconciliation. The analyzer only records error-severity
  findings (justified or not) and per-project analysis outcomes; everything else stays in the
  analyzer's job summary.
*/

export type BreakingChangePhase = "same-version" | "cross-version";

export type BreakingChangeLocation = {
  /** Repository-relative path using forward slashes. */
  file: string;
  line: number;
  /** Whether the location refers to the base or head revision of the PR. */
  revision: "base" | "head";
};

export type BreakingChangeFinding = {
  /** Repository-relative TypeSpec project folder. */
  specPath: string;
  phase: BreakingChangePhase;
  kind: string;
  rule: string;
  message: string;
  baseVersion: string;
  headVersion: string;
  /** True when a matching `@breakingChangeJustification` covers the finding. */
  justified: boolean;
  justification?: string;
  element?: string;
  sourceElementPath?: string;
  operation?: { method: string; path: string };
  location?: BreakingChangeLocation;
  /** Example decorator suggested by the tool for unjustified findings. */
  suggestedFix?: string;
};

export type BreakingChangeProjectResult = {
  specPath: string;
  status: "analyzed" | "failed";
  error?: string;
  comparisonsPerformed?: number;
  noComparisonReason?: string;
};

export type TypeSpecBreakingChangeReport = {
  schemaVersion: 1;
  baseRevision: string;
  headRevision: string;
  projects: BreakingChangeProjectResult[];
  findings: BreakingChangeFinding[];
};

export type PhaseEvaluation = {
  /** Findings that need a fix (versioned) or reviewer approval (unversioned). */
  findings: BreakingChangeFinding[];
  /** Versioned findings covered by a justification; they need reviewer approval. */
  justified: BreakingChangeFinding[];
  /** Whether the phase's review-required label should be present. */
  reviewRequired: boolean;
  /** Digest of the content a reviewer approves with the phase's approval label. */
  approvalDigest: string;
};

export type ReportEvaluation = {
  versioned: PhaseEvaluation;
  unversioned: PhaseEvaluation;
  failedProjects: BreakingChangeProjectResult[];
};

export function isTypeSpecBreakingChangeReport(
  value: unknown,
): value is TypeSpecBreakingChangeReport {
  if (!value || typeof value !== "object" || Array.isArray(value)) {
    return false;
  }
  const report = value as Partial<TypeSpecBreakingChangeReport>;
  return (
    report.schemaVersion === 1 &&
    typeof report.baseRevision === "string" &&
    typeof report.headRevision === "string" &&
    Array.isArray(report.projects) &&
    Array.isArray(report.findings) &&
    report.findings.every(
      (finding) =>
        !!finding &&
        typeof finding === "object" &&
        (finding.phase === "same-version" || finding.phase === "cross-version") &&
        typeof finding.specPath === "string" &&
        typeof finding.kind === "string" &&
        typeof finding.message === "string" &&
        typeof finding.justified === "boolean",
    )
  );
}

/** True when the analyzer found something that should be surfaced on the PR. */
export function reportNeedsAttention(report: TypeSpecBreakingChangeReport): boolean {
  return (
    report.findings.length > 0 || report.projects.some((project) => project.status === "failed")
  );
}

/**
 * Returns a stable approval identity. Line numbers, messages, and report ordering are excluded so
 * merging the target branch or editing unrelated text does not invalidate an approval.
 */
function getApprovalIdentity(finding: BreakingChangeFinding) {
  return {
    specPath: finding.specPath,
    phase: finding.phase,
    kind: finding.kind,
    rule: finding.rule,
    baseVersion: finding.baseVersion,
    headVersion: finding.headVersion,
    element: finding.element ?? null,
    sourceElementPath: finding.sourceElementPath ?? null,
    operation: finding.operation ?? null,
    justification: finding.justification ?? null,
  };
}

export function getApprovalDigest(findings: readonly BreakingChangeFinding[]): string {
  const items = findings.map((finding) => JSON.stringify(getApprovalIdentity(finding))).sort();
  return createHash("sha256").update(JSON.stringify(items)).digest("hex");
}

/**
 * Splits findings into the versioned (cross-version) and unversioned (same-version) checks.
 *
 * - Versioned: unjustified findings must be fixed or justified; the approval label never clears
 *   them. Justified findings need reviewer approval through `TypeSpec-BreakingChange-Approved`.
 * - Unversioned: every finding needs reviewer approval through
 *   `TypeSpec-UnversionedChange-Approved`; justifications don't apply to existing API versions.
 */
export function evaluateReport(report: TypeSpecBreakingChangeReport): ReportEvaluation {
  const versionedFindings = report.findings.filter(
    (finding) => finding.phase === "cross-version" && !finding.justified,
  );
  const versionedJustified = report.findings.filter(
    (finding) => finding.phase === "cross-version" && finding.justified,
  );
  const unversionedFindings = report.findings.filter((finding) => finding.phase === "same-version");

  return {
    versioned: {
      findings: versionedFindings,
      justified: versionedJustified,
      reviewRequired: versionedFindings.length > 0 || versionedJustified.length > 0,
      approvalDigest: getApprovalDigest(versionedJustified),
    },
    unversioned: {
      findings: unversionedFindings,
      justified: [],
      reviewRequired: unversionedFindings.length > 0,
      approvalDigest: getApprovalDigest(unversionedFindings),
    },
    failedProjects: report.projects.filter((project) => project.status === "failed"),
  };
}
