import type { LinterDefinition } from "@typespec/compiler";
import { createOpenAICompatibleTargetFilter } from "./utils.ts";

type SyncLinterRule = Extract<LinterDefinition["rules"][number], { async?: false }>;

/** Reuses an upstream rule while ignoring findings exclusive to OpenAI-compatible APIs. */
export function createOpenAICompatibleRule(
  source: LinterDefinition,
  ruleName: string,
): SyncLinterRule {
  const rule = source.rules.find((candidate) => candidate.name === ruleName);
  if (rule === undefined) {
    throw new Error(`The linter does not define the ${ruleName} rule.`);
  }
  if (rule.async === true) {
    throw new Error(`The ${ruleName} rule is asynchronous and cannot be wrapped.`);
  }

  return {
    ...rule,
    create(context) {
      const isOpenAICompatibleTarget = createOpenAICompatibleTargetFilter(context.program);
      return rule.create({
        ...context,
        reportDiagnostic: (diagnostic) => {
          if (!isOpenAICompatibleTarget(diagnostic.target)) {
            context.reportDiagnostic(diagnostic);
          }
        },
      });
    },
  };
}
