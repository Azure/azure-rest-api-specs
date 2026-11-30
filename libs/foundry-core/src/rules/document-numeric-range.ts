import {
  createRule,
  getMaxValue,
  getMaxValueExclusive,
  getMinValue,
  getMinValueExclusive,
  paramMessage,
} from "@typespec/compiler";
import { formatNumber, mentionsNumber } from "./documentation.ts";
import {
  createReporter,
  defaultExcludeOptions,
  excludeOptionSchema,
  getDocText,
  getRuleUrl,
  getTypeUsage,
} from "./utils.ts";

export const documentNumericRangeRule = createRule({
  name: "document-numeric-range",
  severity: "warning",
  description:
    "Request properties with numeric bound decorators must state the effective range in their documentation.",
  url: getRuleUrl("document-numeric-range"),
  messages: {
    default: paramMessage`State the allowed range of "${"name"}" (${"range"}) in its documentation; SDK users do not see the bound decorators.`,
  },
  defaultOptions: defaultExcludeOptions,
  optionSchema: excludeOptionSchema,
  create(context) {
    const report = createReporter(context);
    return {
      exit(program) {
        for (const property of getTypeUsage(program).input) {
          if (property.kind !== "ModelProperty") continue;
          const min = getMinValue(program, property);
          const minExclusive = getMinValueExclusive(program, property);
          const max = getMaxValue(program, property);
          const maxExclusive = getMaxValueExclusive(program, property);
          const bounds = [min, minExclusive, max, maxExclusive].filter(
            (bound) => bound !== undefined,
          );
          if (bounds.length === 0) continue;
          const doc = getDocText(program, property);
          if (bounds.every((bound) => mentionsNumber(doc, bound))) continue;
          const lower =
            min !== undefined
              ? `at least ${formatNumber(min)}`
              : minExclusive !== undefined
                ? `greater than ${formatNumber(minExclusive)}`
                : undefined;
          const upper =
            max !== undefined
              ? `at most ${formatNumber(max)}`
              : maxExclusive !== undefined
                ? `less than ${formatNumber(maxExclusive)}`
                : undefined;
          report({
            target: property,
            format: {
              name: property.name,
              range: [lower, upper].filter((part) => part !== undefined).join(" and "),
            },
          });
        }
      },
    };
  },
});
