import { createRule, paramMessage, type Union } from "@typespec/compiler";
import {
  createReporter,
  defaultExcludeOptions,
  excludeOptionSchema,
  getRuleUrl,
  getTypeUsage,
} from "./utils.ts";

/** Returns the number of string literal variants, or undefined if it is not a closed string union. */
function countClosedStringLiterals(union: Union): number | undefined {
  let literals = 0;
  for (const variant of union.variants.values()) {
    const type = variant.type;
    if (type.kind === "String") literals++;
    else if (type.kind === "Intrinsic" && type.name === "null") continue;
    else return undefined;
  }
  return literals;
}

export const extensibleOutputUnionRule = createRule({
  name: "extensible-output-union",
  severity: "warning",
  description:
    "String unions and enums used in responses must be extensible unions with a `string` variant.",
  url: getRuleUrl("extensible-output-union"),
  messages: {
    union: paramMessage`Add a "string" variant to union "${"name"}"; unions used in responses must stay extensible so that existing clients can handle future values.`,
    enum: paramMessage`Replace enum "${"name"}" with a union that includes a "string" variant; values used in responses must stay extensible so that existing clients can handle future values.`,
    inline:
      'Declare these response values as a named union with a "string" variant instead of an inline closed union.',
  },
  defaultOptions: defaultExcludeOptions,
  optionSchema: excludeOptionSchema,
  create(context) {
    const report = createReporter(context);
    return {
      exit(program) {
        for (const type of getTypeUsage(program).output) {
          if (type.kind === "Enum") {
            report({ messageId: "enum", target: type, format: { name: type.name } });
            continue;
          }
          if (type.kind !== "Union") continue;
          const literals = countClosedStringLiterals(type);
          if (literals === undefined || literals < (type.name ? 1 : 2)) continue;
          if (type.name) {
            report({ messageId: "union", target: type, format: { name: type.name } });
          } else {
            report({ messageId: "inline", target: type });
          }
        }
      },
    };
  },
});
