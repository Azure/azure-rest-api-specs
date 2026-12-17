import { createRule, getDoc, getMaxLength, getMinLength, paramMessage } from "@typespec/compiler";
import { formatNumber, mentionsNumber } from "./documentation.ts";
import { createReporter, getRuleUrl } from "./rule-helpers.ts";
import { getTypeUsage } from "./type-usage.ts";

export const documentStringLengthRule = createRule({
  name: "document-string-length",
  severity: "warning",
  description:
    "Request properties with string length decorators must state the maximum, and any minimum above 1, in their documentation.",
  url: getRuleUrl("document-string-length"),
  messages: {
    default: paramMessage`State the length limit of "${"name"}" (${"range"}) in its documentation; SDK users do not see the length decorators.`,
  },
  create(context) {
    const report = createReporter(context);
    const { program } = context;
    return {
      modelProperty(property) {
        if (!getTypeUsage(program).input.has(property)) return;
        const max = getMaxLength(program, property);
        const min = getMinLength(program, property);
        const required = [max, min !== undefined && min > 1 ? min : undefined].filter(
          (bound) => bound !== undefined,
        );
        if (required.length === 0) return;
        if (required.every((bound) => mentionsNumber(getDoc(program, property) ?? "", bound))) {
          return;
        }
        const range =
          min !== undefined && max !== undefined
            ? `from ${formatNumber(min)} to ${formatNumber(max)} characters`
            : max !== undefined
              ? `up to ${formatNumber(max)} characters`
              : `at least ${formatNumber(min ?? 0)} characters`;
        report({ target: property, format: { name: property.name, range } });
      },
    };
  },
});
