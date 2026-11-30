import { createRule, getMaxLength, getMinLength, paramMessage } from "@typespec/compiler";
import { formatNumber, mentionsNumber } from "./documentation.ts";
import {
  createReporter,
  defaultExcludeOptions,
  excludeOptionSchema,
  getDocText,
  getRuleUrl,
  getTypeUsage,
} from "./utils.ts";

export const documentStringLengthRule = createRule({
  name: "document-string-length",
  severity: "warning",
  description:
    "Request properties with string length decorators must state the maximum, and any minimum above 1, in their documentation.",
  url: getRuleUrl("document-string-length"),
  messages: {
    default: paramMessage`State the length limit of "${"name"}" (${"range"}) in its documentation; SDK users do not see the length decorators.`,
  },
  defaultOptions: defaultExcludeOptions,
  optionSchema: excludeOptionSchema,
  create(context) {
    const report = createReporter(context);
    return {
      exit(program) {
        for (const property of getTypeUsage(program).input) {
          if (property.kind !== "ModelProperty") continue;
          const max = getMaxLength(program, property);
          const min = getMinLength(program, property);
          const required = [max, min !== undefined && min > 1 ? min : undefined].filter(
            (bound) => bound !== undefined,
          );
          if (required.length === 0) continue;
          if (required.every((bound) => mentionsNumber(getDocText(program, property), bound))) {
            continue;
          }
          const range =
            min !== undefined && max !== undefined
              ? `from ${formatNumber(min)} to ${formatNumber(max)} characters`
              : max !== undefined
                ? `up to ${formatNumber(max)} characters`
                : `at least ${formatNumber(min ?? 0)} characters`;
          report({ target: property, format: { name: property.name, range } });
        }
      },
    };
  },
});
