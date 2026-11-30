import {
  createRule,
  getDiscriminator,
  resolveEncodedName,
  type Model,
  type Program,
  type Type,
} from "@typespec/compiler";
import {
  createReporter,
  defaultExcludeOptions,
  excludeOptionSchema,
  getRuleUrl,
  getTypeUsage,
} from "./utils.ts";

function isSingleStringValue(type: Type): boolean {
  return (
    type.kind === "String" ||
    (type.kind === "UnionVariant" && type.type.kind === "String") ||
    (type.kind === "EnumMember" && typeof (type.value ?? type.name) === "string")
  );
}

function isDiscriminatedBy(program: Program, model: Model | undefined, name: string): boolean {
  for (let current = model; current; current = current.baseModel) {
    if (getDiscriminator(program, current)?.propertyName === name) return true;
  }
  return false;
}

export const noObjectMarkerRule = createRule({
  name: "no-object-marker",
  severity: "warning",
  description:
    "Models must not add an `object` property that only repeats the model type as a string value.",
  url: getRuleUrl("no-object-marker"),
  messages: {
    default:
      'Remove this "object" marker property; it only repeats the model type, which SDK emitters already know.',
  },
  defaultOptions: defaultExcludeOptions,
  optionSchema: excludeOptionSchema,
  create(context) {
    const report = createReporter(context);
    const program = context.program;
    return {
      modelProperty(property) {
        if (!isSingleStringValue(property.type)) return;
        if (resolveEncodedName(program, property, "application/json") !== "object") return;
        if (isDiscriminatedBy(program, property.model, property.name)) return;
        if (getTypeUsage(program).openAIOnly.has(property)) return;
        report({ target: property });
      },
    };
  },
});
