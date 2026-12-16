import { paramMessage } from "@typespec/compiler";
import { createReporter, getRuleUrl } from "./rule-helpers.ts";
import { toSnakeCase } from "./naming.ts";
import { createFoundryHttpRule } from "./http-rule.ts";

/** Uppercase letters or hyphens mean a segment does not use lowercase `snake_case` words. */
const nonSnakeCaseSegment = /[A-Z-]/;

export const routeCasingRule = createFoundryHttpRule({
  name: "route-casing",
  severity: "warning",
  description: "Route segments and actions must be lowercase with `_` as the word delimiter.",
  url: getRuleUrl("route-casing"),
  messages: {
    default: paramMessage`Route segment "${"segment"}" must be lowercase with "_" as the word delimiter, such as "${"suggestion"}".`,
  },
  create(context) {
    const report = createReporter(context);
    return {
      httpOperation({ httpOperation, route: { segments, action } }) {
        const names = segments
          .filter((segment) => segment.kind === "static")
          .map((segment) => segment.value);
        if (action !== undefined) names.push(action);
        const segment = names.find((name) => nonSnakeCaseSegment.test(name));
        if (segment === undefined) return;
        report({
          target: httpOperation.operation,
          format: { segment, suggestion: toSnakeCase(segment) },
        });
      },
    };
  },
});
