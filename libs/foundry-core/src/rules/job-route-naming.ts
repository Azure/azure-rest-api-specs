import { createRule, paramMessage } from "@typespec/compiler";
import { createReporter, getRuleUrl } from "./rule-helpers.ts";
import { getOperationAnalysis } from "./operation-analysis.ts";

export const jobRouteNamingRule = createRule({
  name: "job-route-naming",
  severity: "warning",
  description:
    "Job collections must be named `<attributive_noun>_jobs`, such as `/widget_export_jobs`.",
  url: getRuleUrl("job-route-naming"),
  messages: {
    bare: paramMessage`Name the job collection "<attributive_noun>_jobs", such as "/widget_export_jobs", instead of "${"segment"}".`,
    singular: paramMessage`Pluralize the head noun of job collection "${"segment"}" as "${"suggestion"}".`,
  },
  create(context) {
    const report = createReporter(context);
    const { program } = context;
    return {
      operation(op) {
        for (const { httpOperation, route } of getOperationAnalysis(program).byOperation.get(op) ??
          []) {
          for (const { kind, value } of route.segments) {
            if (kind !== "static") continue;
            const name = value.toLowerCase();
            if (name === "jobs") {
              report({
                messageId: "bare",
                target: httpOperation.operation,
                format: { segment: value },
              });
              break;
            }
            if (/(?:^|_)job$/.test(name)) {
              report({
                messageId: "singular",
                target: httpOperation.operation,
                format: { segment: value, suggestion: `${value}s` },
              });
              break;
            }
          }
        }
      },
    };
  },
});
