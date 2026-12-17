import { paramMessage } from "@typespec/compiler";
import { createReporter, getRuleUrl } from "./rule-helpers.ts";
import { createFoundryHttpRule } from "./http-rule.ts";

export const jobRouteNamingRule = createFoundryHttpRule({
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
    return {
      httpOperation({ httpOperation, route }) {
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
      },
    };
  },
});
