import {
  createRule,
  paramMessage,
  type EnumMember,
  type ModelProperty,
  type UnionVariant,
} from "@typespec/compiler";
import {
  createReporter,
  defaultExcludeOptions,
  excludeOptionSchema,
  getRuleUrl,
  getTypeUsage,
  isHttpMetadataOrBody,
  toSnakeCase,
} from "./utils.ts";

/** snake_case words, optionally namespaced with dots such as `response.output_text.delta`. */
const valuePattern = /^[a-z0-9]+(?:_[a-z0-9]+)*(?:\.[a-z0-9]+(?:_[a-z0-9]+)*)*$/;
/** Foundry-Features opt-in keys use their own format, which preview-feature-key checks. */
const featureKeyPattern = /^[A-Z][A-Za-z0-9]*=V[1-9][0-9]*Preview$/;

export const enumValueCasingRule = createRule({
  name: "enum-value-casing",
  severity: "warning",
  description:
    "String enum, union and literal values sent or returned on the wire must be snake_case.",
  url: getRuleUrl("enum-value-casing"),
  messages: {
    default: paramMessage`String value "${"value"}" must be snake_case, such as "${"suggestion"}".`,
  },
  defaultOptions: defaultExcludeOptions,
  optionSchema: excludeOptionSchema,
  create(context) {
    const report = createReporter(context);
    const check = (value: string, target: UnionVariant | EnumMember | ModelProperty): void => {
      if (valuePattern.test(value) || featureKeyPattern.test(value)) return;
      report({ target, format: { value, suggestion: toSnakeCase(value) } });
    };
    return {
      exit(program) {
        const { input, output } = getTypeUsage(program);
        for (const type of new Set([...input, ...output])) {
          if (type.kind === "UnionVariant") {
            if (type.type.kind === "String") check(type.type.value, type);
          } else if (type.kind === "EnumMember") {
            const value = type.value ?? type.name;
            if (typeof value === "string") check(value, type);
          } else if (
            type.kind === "ModelProperty" &&
            type.type.kind === "String" &&
            !isHttpMetadataOrBody(program, type)
          ) {
            check(type.type.value, type);
          }
        }
      },
    };
  },
});
