import type { Suppression } from "@azure-tools/suppressions";
import { dirname, resolve } from "pathe";
import type { Diagnostic } from "./rule-result.ts";

export async function auditUnusedSuppression(
  suppression: Suppression,
  rule: string,
  folder: string,
  target: string,
  assess: (project: string) => Promise<boolean | undefined>,
): Promise<Diagnostic | undefined> {
  if (!isProjectSpecific(suppression, target)) {
    return {
      severity: "warning",
      code: "suppression-audit-skipped-shared",
      message: `Skipping audit for '${rule}' because its suppression paths may cover multiple projects. Split it into project-specific entries to audit it.`,
      path: suppression.source?.path ?? target,
      location: suppression.source && {
        line: suppression.source.line,
        column: suppression.source.column,
      },
    };
  }

  try {
    const result = await assess(folder);
    return result === true ? unusedSuppression(suppression, rule, target) : undefined;
  } catch (error) {
    return {
      severity: "warning",
      code: "suppression-audit-incomplete",
      message: `Could not assess suppression for '${rule}': ${String(error)}`,
      path: target,
    };
  }
}

function isProjectSpecific(suppression: Suppression, target: string): boolean {
  const [path] = suppression.paths;
  if (
    suppression.paths.length !== 1 ||
    ["*", "?", "[", "]", "{", "}", "!"].some((character) => path.includes(character))
  ) {
    return false;
  }

  if (!suppression.source) return true;
  return resolve(dirname(suppression.source.path), path) === resolve(target);
}

export function unusedSuppression(
  suppression: Suppression,
  rule: string,
  target: string,
): Diagnostic {
  return {
    severity: "error",
    code: "unused-suppression",
    message: `Suppression for '${rule}' does not hide a failure in ${target}.`,
    path: suppression.source?.path,
    location: suppression.source && {
      line: suppression.source.line,
      column: suppression.source.column,
    },
    help: "Remove this rule or sub-rule from the suppression.",
  };
}
