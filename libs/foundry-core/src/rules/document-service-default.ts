import { createRule, getDoc } from "@typespec/compiler";
import { createReporter, getRuleUrl } from "./rule-helpers.ts";
import { getTypeUsage } from "./type-usage.ts";

const serviceDefaultPhrase = /if omitted, the service defaults to/i;

export const documentServiceDefaultRule = createRule({
  name: "document-service-default",
  severity: "warning",
  description:
    'Optional request properties with a default must document it as "If omitted, the service defaults to ...".',
  url: getRuleUrl("document-service-default"),
  messages: {
    default:
      'Document this default with the exact form "If omitted, the service defaults to ..." so that SDK users can tell the service default from the client default.',
  },
  create(context) {
    const report = createReporter(context);
    const { program } = context;
    return {
      modelProperty(property) {
        if (!getTypeUsage(program).input.has(property)) return;
        if (!property.optional || property.defaultValue === undefined) return;
        if (serviceDefaultPhrase.test(getDoc(program, property) ?? "")) return;
        report({ target: property });
      },
    };
  },
});
