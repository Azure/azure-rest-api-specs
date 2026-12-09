import type { Suppression } from "@azure-tools/suppressions";
import { dirname, resolve } from "pathe";
import type { Diagnostic } from "./rule-result.ts";

/**
 * Audit a suppression entry scoped to `target` (project folder or tspconfig.yaml).
 * `isUnused` re-runs the suppressed check and returns true when it would pass.
 */
export async function auditUnusedSuppression(
  suppression: Suppression,
  rule: string,
  target: string,
  isUnused: () => Promise<boolean>,
): Promise<Diagnostic | undefined> {
  const path = suppression.source?.path ?? target;
  const location = suppression.source && {
    line: suppression.source.line,
    column: suppression.source.column,
  };
  if (!isProjectSpecific(suppression, target)) {
    return {
      severity: "warning",
      code: "suppression-audit-skipped-shared",
      message: `Skipping audit for '${rule}' because its suppression paths may cover multiple projects. Split it into project-specific entries to audit it.`,
      path,
      location,
    };
  }

  try {
    if (!(await isUnused())) return undefined;
  } catch (error) {
    return {
      severity: "warning",
      code: "suppression-audit-incomplete",
      message: `Could not assess suppression for '${rule}': ${String(error)}`,
      path,
      location,
    };
  }
  return {
    severity: "error",
    code: "unused-suppression",
    message: `Suppression for '${rule}' does not hide a failure in ${target}.`,
    path,
    location,
    help: "Remove this rule or sub-rule from the suppression.",
  };
}

function isProjectSpecific(suppression: Suppression, target: string): boolean {
  if (suppression.paths.length !== 1 || /[*?[\]{}!]/.test(suppression.paths[0])) return false;
  return (
    !suppression.source ||
    resolve(dirname(suppression.source.path), suppression.paths[0]) === resolve(target)
  );
}
