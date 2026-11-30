import { createRule, paramMessage, type Model, type Type } from "@typespec/compiler";
import {
  createReporter,
  defaultExcludeOptions,
  excludeOptionSchema,
  getRuleUrl,
  getTypeUsage,
} from "./utils.ts";

/** Finds the named union variant or enum member with a string value, as `Type.member`. */
function findNamedMember(type: Type, value: string, depth = 0): string | undefined {
  if (depth > 5) return undefined;
  if (type.kind === "Union") {
    for (const variant of type.variants.values()) {
      if (
        type.name &&
        typeof variant.name === "string" &&
        variant.type.kind === "String" &&
        variant.type.value === value
      ) {
        return `${type.name}.${variant.name}`;
      }
      const nested = findNamedMember(variant.type, value, depth + 1);
      if (nested !== undefined) return nested;
    }
  } else if (type.kind === "Enum") {
    for (const member of type.members.values()) {
      if ((member.value ?? member.name) === value) return `${type.name}.${member.name}`;
    }
  }
  return undefined;
}

export const useUnionVariantReferenceRule = createRule({
  name: "use-union-variant-reference",
  severity: "warning",
  description:
    "Reference the named union variant or enum member instead of repeating its string value.",
  url: getRuleUrl("use-union-variant-reference"),
  messages: {
    default: paramMessage`Use "${"reference"}" instead of repeating the string value "${"value"}".`,
  },
  defaultOptions: defaultExcludeOptions,
  optionSchema: excludeOptionSchema,
  create(context) {
    const report = createReporter(context);
    const program = context.program;
    return {
      modelProperty(property) {
        const type = property.type;
        const model = property.model;
        // Only literals declared in this model; shared shapes spread into it are not specific to its base.
        if (type.kind !== "String" || model?.node === undefined) return;
        if (property.node?.parent !== model.node) return;
        if (getTypeUsage(program).openAIOnly.has(property)) return;
        for (let base: Model | undefined = model.baseModel; base; base = base.baseModel) {
          const inherited = base.properties.get(property.name);
          if (inherited === undefined) continue;
          const reference = findNamedMember(inherited.type, type.value);
          if (reference !== undefined) {
            report({ target: property, format: { reference, value: type.value } });
          }
          return;
        }
      },
    };
  },
});
