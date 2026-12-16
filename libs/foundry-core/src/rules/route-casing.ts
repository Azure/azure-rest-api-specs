import { createRule, paramMessage } from "@typespec/compiler";
import { createReporter, getRuleUrl } from "./rule-helpers.ts";
import { getOperationAnalysis } from "./operation-analysis.ts";
import { toSnakeCase } from "./naming.ts";

/** Uppercase letters or hyphens mean a segment does not use lowercase `snake_case` words. */
const nonSnakeCaseSegment = /[A-Z-]/;

export const routeCasingRule = createRule({
  name: "route-casing",
  severity: "warning",
  description: "Route segments and actions must be lowercase with `_` as the word delimiter.",
  url: getRuleUrl("route-casing"),
  messages: {
    default: paramMessage`Route segment "${"segment"}" must be lowercase with "_" as the word delimiter, such as "${"suggestion"}".`,
  },
  create(context) {
    const report = createReporter(context);
    const { program } = context;
    return {
      operation(op) {
        for (const {
          httpOperation,
          route: { segments, action },
        } of getOperationAnalysis(program).byOperation.get(op) ?? []) {
          const names = segments
            .filter((segment) => segment.kind === "static")
            .map((segment) => segment.value);
          if (action !== undefined) names.push(action);
          const segment = names.find((name) => nonSnakeCaseSegment.test(name));
          if (segment === undefined) continue;
          report({
            target: httpOperation.operation,
            format: { segment, suggestion: toSnakeCase(segment) },
          });
        }
      },
    };
  },
});
