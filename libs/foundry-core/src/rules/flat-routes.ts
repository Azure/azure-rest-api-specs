import { createRule, paramMessage } from "@typespec/compiler";
import {
  createReporter,
  defaultExcludeOptions,
  excludeOptionSchema,
  getFoundryHttpOperations,
  getRuleUrl,
  parseRoute,
} from "./utils.ts";

export const flatRoutesRule = createRule({
  name: "flat-routes",
  severity: "warning",
  description:
    "Routes must start with a top-level collection, not a namespace prefix or a nested collection.",
  url: getRuleUrl("flat-routes"),
  messages: {
    default: paramMessage`Route "/${"first"}/${"second"}" nests a collection under a static segment; give independent resources a top-level collection such as "/${"first"}_${"second"}", and nest contained resources under an identifier such as "/${"first"}/{id}/${"second"}".`,
  },
  defaultOptions: defaultExcludeOptions,
  optionSchema: excludeOptionSchema,
  create(context) {
    const report = createReporter(context);
    return {
      exit(program) {
        for (const httpOperation of getFoundryHttpOperations(program)) {
          const [first, second] = parseRoute(httpOperation.path).segments;
          if (first?.kind !== "static" || second?.kind !== "static") continue;
          report({
            target: httpOperation.operation,
            format: { first: first.value, second: second.value },
          });
        }
      },
    };
  },
});
