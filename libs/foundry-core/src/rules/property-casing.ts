import { createRule, paramMessage, resolveEncodedName } from "@typespec/compiler";
import {
  createReporter,
  defaultExcludeOptions,
  excludeOptionSchema,
  getRuleUrl,
  getTypeUsage,
  isHttpMetadataOrBody,
  snakeCasePattern,
  toSnakeCase,
} from "./utils.ts";

export const propertyCasingRule = createRule({
  name: "property-casing",
  severity: "warning",
  description: "Model property wire names must be snake_case.",
  url: getRuleUrl("property-casing"),
  messages: {
    default: paramMessage`Property "${"name"}" must use a snake_case wire name, such as "${"suggestion"}".`,
  },
  defaultOptions: defaultExcludeOptions,
  optionSchema: excludeOptionSchema,
  create(context) {
    const report = createReporter(context);
    const program = context.program;
    return {
      modelProperty(property) {
        if (isHttpMetadataOrBody(program, property)) return;
        if (getTypeUsage(program).openAIOnly.has(property)) return;
        const name = resolveEncodedName(program, property, "application/json");
        if (snakeCasePattern.test(name)) return;
        report({ target: property, format: { name, suggestion: toSnakeCase(name) } });
      },
    };
  },
});
