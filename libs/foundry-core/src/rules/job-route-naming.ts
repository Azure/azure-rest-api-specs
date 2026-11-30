import { createRule, paramMessage } from "@typespec/compiler";
import {
  createReporter,
  defaultExcludeOptions,
  excludeOptionSchema,
  getFoundryHttpOperations,
  getRuleUrl,
  parseRoute,
} from "./utils.ts";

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
  defaultOptions: defaultExcludeOptions,
  optionSchema: excludeOptionSchema,
  create(context) {
    const report = createReporter(context);
    return {
      exit(program) {
        for (const httpOperation of getFoundryHttpOperations(program)) {
          for (const { kind, value } of parseRoute(httpOperation.path).segments) {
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
