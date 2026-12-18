import { createHash } from "node:crypto";
import * as z from "zod";

/*
  Report contract between the unprivileged "TypeSpec Breaking Change - Analyze Code" workflow and
  the privileged Summarize Checks reconciliation. The analyzer only records error-severity
  findings (justified or not) and per-project analysis outcomes; everything else stays in the
  analyzer's job summary.
*/

export const BreakingChangePhaseSchema = z.enum(["same-version", "cross-version"]);
export type BreakingChangePhase = z.infer<typeof BreakingChangePhaseSchema>;

export const BreakingChangeLocationSchema = z.object({
  /** Repository-relative path using forward slashes. */
  file: z.string(),
  line: z.number().int(),
  /** Whether the location refers to the base or head revision of the PR. */
  revision: z.enum(["base", "head"]),
});
export type BreakingChangeLocation = z.infer<typeof BreakingChangeLocationSchema>;

export const BreakingChangeFindingSchema = z.object({
  /** Repository-relative TypeSpec project folder. */
  specPath: z.string(),
  phase: BreakingChangePhaseSchema,
  kind: z.string(),
  rule: z.string(),
  message: z.string(),
  baseVersion: z.string(),
  headVersion: z.string(),
  /** True when a matching `@breakingChangeJustification` covers the finding. */
  justified: z.boolean(),
  justification: z.string().optional(),
  element: z.string().optional(),
  sourceElementPath: z.string().optional(),
  operation: z.object({ method: z.string(), path: z.string() }).optional(),
  location: BreakingChangeLocationSchema.optional(),
  /** Example decorator suggested by the tool for unjustified findings. */
  suggestedFix: z.string().optional(),
});
export type BreakingChangeFinding = z.infer<typeof BreakingChangeFindingSchema>;

export const BreakingChangeProjectResultSchema = z.object({
  specPath: z.string(),
  status: z.enum(["analyzed", "failed"]),
  error: z.string().optional(),
  comparisonsPerformed: z.number().int().nonnegative().optional(),
  noComparisonReason: z.string().optional(),
});
export type BreakingChangeProjectResult = z.infer<typeof BreakingChangeProjectResultSchema>;

export const TypeSpecBreakingChangeReportSchema = z.object({
  schemaVersion: z.literal(1),
  baseRevision: z.string(),
  headRevision: z.string(),
  projects: z.array(BreakingChangeProjectResultSchema),
  findings: z.array(BreakingChangeFindingSchema),
});
export type TypeSpecBreakingChangeReport = z.infer<typeof TypeSpecBreakingChangeReportSchema>;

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
 *   them. Justified findings need reviewer approval through `typespec-breaking-change-approved`.
 * - Unversioned: every finding needs reviewer approval through
 *   `typespec-unversioned-change-approved`; justifications don't apply to existing API versions.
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
