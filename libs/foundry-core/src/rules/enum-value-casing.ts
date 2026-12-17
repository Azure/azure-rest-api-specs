import {
  createRule,
  paramMessage,
  type EnumMember,
  type ModelProperty,
  type Type,
  type UnionVariant,
} from "@typespec/compiler";
import { createReporter, getRuleUrl } from "./rule-helpers.ts";
import { getTypeUsage } from "./type-usage.ts";
import { isHttpMetadataOrBody } from "./http-properties.ts";
import { toSnakeCase } from "./naming.ts";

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
  create(context) {
    const report = createReporter(context);
    const { program } = context;
    const isUsed = (type: Type) => {
      const { input, output } = getTypeUsage(program);
      return input.has(type) || output.has(type);
    };
    const check = (value: string, target: UnionVariant | EnumMember | ModelProperty): void => {
      if (valuePattern.test(value) || featureKeyPattern.test(value)) return;
      report({ target, format: { value, suggestion: toSnakeCase(value) } });
    };
    return {
      unionVariant(variant) {
        if (variant.type.kind === "String" && isUsed(variant)) {
          check(variant.type.value, variant);
        }
      },
      enumMember(member) {
        const value = member.value ?? member.name;
        if (typeof value === "string" && isUsed(member)) check(value, member);
      },
      modelProperty(property) {
        if (
          property.type.kind === "String" &&
          isUsed(property) &&
          !isHttpMetadataOrBody(program, property)
        ) {
          check(property.type.value, property);
        }
      },
    };
  },
});
