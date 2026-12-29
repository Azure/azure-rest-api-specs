import type { FinalComplianceAssessment } from "./runtime-types.ts";

export type AssessmentMode = "full" | "fast";

export function resolveAssessmentMode(value: unknown): AssessmentMode {
  if (value === undefined) return "full";
  if (value !== "full" && value !== "fast") {
    throw new Error("--assessment-mode must be full or fast.");
  }
  return value;
}

export function assertNoFastGuidelines(inputs: Record<string, unknown>) {
  for (const [name, value] of Object.entries(inputs)) {
    if (value !== undefined && (!Array.isArray(value) || value.length)) {
      throw new Error(`Fast mode rejects Azure Guidelines ${name}.`);
    }
  }
}

export function skippedGuidelines(intentIds: string[]): FinalComplianceAssessment {
  return {
    status: "not-assessed",
    skippedReason: "fast-mode",
    summary: "Azure Guidelines were not assessed in fast mode.",
    coverage: {
      semanticIntentCount: intentIds.length,
      assessedIntentCount: 0,
      selectedDocumentCount: 0,
      unassessedIntentIds: [...intentIds],
    },
    intentAssessments: [],
    findings: [],
    retrievalFailures: [],
    blockers: [],
  };
}
