import { paramMessage } from "@typespec/compiler";
import { createReporter, getRuleUrl } from "./rule-helpers.ts";
import { createFoundryHttpRule } from "./http-rule.ts";

export const flatRoutesRule = createFoundryHttpRule({
  name: "flat-routes",
  severity: "warning",
  description:
    "Routes must start with a top-level collection, not a namespace prefix or a nested collection.",
  url: getRuleUrl("flat-routes"),
  messages: {
    default: paramMessage`Route "/${"first"}/${"second"}" nests a collection under a static segment; give independent resources a top-level collection such as "/${"first"}_${"second"}", and nest contained resources under an identifier such as "/${"first"}/{id}/${"second"}".`,
  },
  create(context) {
    const report = createReporter(context);
    return {
      httpOperation({ httpOperation, route }) {
        const [first, second] = route.segments;
        if (first?.kind !== "static" || second?.kind !== "static") return;
        report({
          target: httpOperation.operation,
          format: { first: first.value, second: second.value },
        });
      },
    };
  },
});
