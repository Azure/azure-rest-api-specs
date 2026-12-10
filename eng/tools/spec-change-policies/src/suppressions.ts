import { getSuppressionsForTools, type Suppression } from "@azure-tools/suppressions";
import type { PrContext } from "./context.ts";

export async function ruleSuppressions(
  context: PrContext,
  path: string,
  rule: string,
): Promise<Suppression[]> {
  const suppressions = await getSuppressionsForTools(
    ["SpecChangePolicies", "TypeSpecValidation"],
    path,
    {
      baseCommitish: context.baseCommitish,
      headCommitish: context.headCommitish,
      checkingAllSpecs: false,
    },
  );
  return suppressions.filter(
    (suppression) =>
      (!suppression.rules?.length || suppression.rules.includes(rule)) &&
      !suppression.subRules?.length,
  );
}
