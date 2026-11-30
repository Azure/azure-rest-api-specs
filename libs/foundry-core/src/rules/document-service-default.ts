import { createRule } from "@typespec/compiler";
import {
  createReporter,
  defaultExcludeOptions,
  excludeOptionSchema,
  getDocText,
  getRuleUrl,
  getTypeUsage,
} from "./utils.ts";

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
  defaultOptions: defaultExcludeOptions,
  optionSchema: excludeOptionSchema,
  create(context) {
    const report = createReporter(context);
    return {
      exit(program) {
        for (const property of getTypeUsage(program).input) {
          if (property.kind !== "ModelProperty") continue;
          if (!property.optional || property.defaultValue === undefined) continue;
          if (serviceDefaultPhrase.test(getDocText(program, property))) continue;
          report({ target: property });
        }
      },
    };
  },
});
