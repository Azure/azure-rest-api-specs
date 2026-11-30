import {
  createRule,
  getTypeName,
  isArrayModelType,
  paramMessage,
  type Scalar,
  type Type,
} from "@typespec/compiler";
import {
  createReporter,
  defaultExcludeOptions,
  excludeOptionSchema,
  getRuleUrl,
  getTypeUsage,
  isHttpMetadataOrBody,
} from "./utils.ts";

const dateTimeScalars = new Set(["utcDateTime", "offsetDateTime"]);

function collectScalars(type: Type, scalars: Scalar[]): void {
  if (type.kind === "Scalar") {
    scalars.push(type);
  } else if (type.kind === "Union") {
    for (const variant of type.variants.values()) collectScalars(variant.type, scalars);
  } else if (type.kind === "Model" && isArrayModelType(type)) {
    collectScalars(type.indexer.value, scalars);
  }
}

/** Returns true for a date-time scalar that is not, and does not extend, FoundryTimestamp. */
function isNonFoundryDateTime(scalar: Scalar): boolean {
  for (let current: Scalar | undefined = scalar; current; current = current.baseScalar) {
    if (current.name === "FoundryTimestamp") return false;
    if (dateTimeScalars.has(current.name) && current.namespace?.name === "TypeSpec") return true;
  }
  return false;
}

export const useFoundryTimestampRule = createRule({
  name: "use-foundry-timestamp",
  severity: "warning",
  description:
    "Date-time properties must use FoundryTimestamp, which is encoded as Unix epoch seconds.",
  url: getRuleUrl("use-foundry-timestamp"),
  messages: {
    default: paramMessage`Use FoundryTimestamp (Unix epoch seconds) for "${"name"}" instead of "${"type"}".`,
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
        const scalars: Scalar[] = [];
        collectScalars(property.type, scalars);
        const dateTime = scalars.find(isNonFoundryDateTime);
        if (dateTime === undefined) return;
        report({ target: property, format: { name: property.name, type: getTypeName(dateTime) } });
      },
    };
  },
});
