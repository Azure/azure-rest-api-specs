import type { LinterDefinition } from "@typespec/compiler";
import { getOpenAIExclusiveTargetFilter } from "./openai-exclusive.ts";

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
      let isOpenAIExclusive: ReturnType<typeof getOpenAIExclusiveTargetFilter> | undefined;
      return rule.create({
        ...context,
        reportDiagnostic: (diagnostic) => {
          isOpenAIExclusive ??= getOpenAIExclusiveTargetFilter(context.program);
          if (!isOpenAIExclusive(diagnostic.target)) {
            context.reportDiagnostic(diagnostic);
          }
        },
      });
    },
  };
}
