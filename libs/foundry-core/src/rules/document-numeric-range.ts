import {
  createRule,
  getDoc,
  getMaxValue,
  getMaxValueExclusive,
  getMinValue,
  getMinValueExclusive,
  paramMessage,
} from "@typespec/compiler";
import { formatNumber, mentionsNumber } from "./documentation.ts";
import { createReporter, getRuleUrl } from "./rule-helpers.ts";
import { getTypeUsage } from "./type-usage.ts";

export const documentNumericRangeRule = createRule({
  name: "document-numeric-range",
  severity: "warning",
  description:
    "Request properties with numeric bound decorators must state the effective range in their documentation.",
  url: getRuleUrl("document-numeric-range"),
  messages: {
    default: paramMessage`State the allowed range of "${"name"}" (${"range"}) in its documentation; SDK users do not see the bound decorators.`,
  },
  create(context) {
    const report = createReporter(context);
    const { program } = context;
    return {
      modelProperty(property) {
        if (!getTypeUsage(program).input.has(property)) return;
        const min = getMinValue(program, property);
        const minExclusive = getMinValueExclusive(program, property);
        const max = getMaxValue(program, property);
        const maxExclusive = getMaxValueExclusive(program, property);
        const bounds = [min, minExclusive, max, maxExclusive].filter(
          (bound) => bound !== undefined,
        );
        if (bounds.length === 0) return;
        const doc = getDoc(program, property) ?? "";
        if (bounds.every((bound) => mentionsNumber(doc, bound))) return;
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
      },
    };
  },
});
