import path from "node:path";
import type { EnsureReleasePlanResult } from "./types.ts";

export function getReleasePlanArtifactInfo(artifactJson: string, workspace: string) {
  const artifact = JSON.parse(artifactJson) as EnsureReleasePlanResult;
  const details = artifact.releasePlan?.release_plan_details;
  const releasePlanId = toStringValue(details?.ReleasePlanId);

  return {
    outcome: artifact.outcome,
    releasePlanId,
    workItemId: toStringValue(details?.WorkItemId) || releasePlanId,
    typespecProjectPath: resolveTypespecProjectPath(details?.APISpecProjectPath ?? "", workspace),
    selection: artifact.details,
  };
}

export function toStringValue(value: unknown): string {
  if (value === null || value === undefined) {
    return "";
  }
  if (
    typeof value === "string" ||
    typeof value === "number" ||
    typeof value === "boolean" ||
    typeof value === "bigint"
  ) {
    return String(value);
  }
  return "";
}

/**
 * Resolves a TypeSpec project path from release-plan data against the workspace root.
 */
export function resolveTypespecProjectPath(rawPath: string, workspace: string): string {
  const trimmed = rawPath.trim();
  if (!trimmed) {
    return "";
  }
  if (path.isAbsolute(trimmed)) {
    return trimmed;
  }
  return path.resolve(workspace, trimmed);
}
