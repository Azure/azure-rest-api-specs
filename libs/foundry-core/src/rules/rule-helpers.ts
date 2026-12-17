import {
  getLocationContext,
  type DiagnosticMessages,
  type DiagnosticTarget,
  type LinterRuleContext,
  type LinterRuleDiagnosticReport,
  type Program,
  type Type,
} from "@typespec/compiler";
import type { Node } from "@typespec/compiler/ast";

/** Returns the documentation URL for a Foundry Core lint rule. */
export function getRuleUrl(ruleName: string): string {
  return `https://github.com/Azure/azure-rest-api-specs/blob/main/libs/foundry-core/docs/linter.md#${ruleName}`;
}

/** Returns true when the target is declared in the consuming project rather than a library. */
export function isInProject(program: Program, target: DiagnosticTarget): boolean {
  return getLocationContext(program, target).type === "project";
}

type TypeReport<DM extends DiagnosticMessages, M extends keyof DM> = LinterRuleDiagnosticReport<
  DM,
  M
> & { target: Type };

/**
 * Creates a reporter that reports each source declaration at most once, even when template
 * instances or spread copies of it are visited separately.
 */
export function createReporter<DM extends DiagnosticMessages>(
  context: LinterRuleContext<DM>,
): <M extends keyof DM>(report: TypeReport<DM, M>) => void {
  const seen = new Set<Node>();
  return (report) => {
    const node = report.target.node;
    if (node !== undefined) {
      if (seen.has(node)) return;
      seen.add(node);
    }
    context.reportDiagnostic(report);
  };
}
