import {
  createRule,
  paramMessage,
  type ModelProperty,
  type Type,
  type Union,
} from "@typespec/compiler";
import {
  createReporter,
  defaultExcludeOptions,
  excludeOptionSchema,
  getHttpOperations,
  getRuleUrl,
  toSnakeCase,
} from "./utils.ts";

const featureKeyValuePattern = /^([A-Z][A-Za-z0-9]*)=V([1-9][0-9]*)Preview$/;
const featureKeyNamePattern = /^([a-z][a-z0-9]*(?:_[a-z0-9]+)*)_v([1-9][0-9]*)_preview$/;

export const previewFeatureKeyRule = createRule({
  name: "preview-feature-key",
  severity: "warning",
  description:
    "Foundry-Features opt-in keys must use `FeatureName=V<n>Preview` values and matching `feature_name_v<n>_preview` member names.",
  url: getRuleUrl("preview-feature-key"),
  messages: {
    value: paramMessage`Foundry-Features key "${"value"}" must use the "FeatureName=V<n>Preview" format, such as "Widgets=V1Preview".`,
    name: paramMessage`Name the Foundry-Features key member for "${"value"}" "${"suggestion"}" so that the member name matches the feature and version.`,
  },
  defaultOptions: defaultExcludeOptions,
  optionSchema: excludeOptionSchema,
  create(context) {
    const report = createReporter(context);
    return {
      exit(program) {
        const unions = new Set<Union>();
        const collect = (type: Type, header: ModelProperty): void => {
          if (type.kind === "UnionVariant") {
            unions.add(type.union);
          } else if (type.kind === "Union") {
            if (type.name) unions.add(type);
            else for (const variant of type.variants.values()) collect(variant.type, header);
          } else if (type.kind === "String" && !featureKeyValuePattern.test(type.value)) {
            // Literal types are shared by value, so report on the header that uses the literal.
            report({ messageId: "value", target: header, format: { value: type.value } });
          }
        };
        for (const httpOperation of getHttpOperations(program)) {
          for (const parameter of httpOperation.parameters.parameters) {
            if (
              parameter.type === "header" &&
              parameter.name.toLowerCase() === "foundry-features"
            ) {
              collect(parameter.param.type, parameter.param);
            }
          }
        }
        for (const union of unions) {
          for (const variant of union.variants.values()) {
            if (variant.type.kind !== "String") continue;
            const value = variant.type.value;
            const valueMatch = featureKeyValuePattern.exec(value);
            if (valueMatch === null) {
              report({ messageId: "value", target: variant, format: { value } });
              continue;
            }
            const [, feature, version] = valueMatch;
            const nameMatch =
              typeof variant.name === "string" ? featureKeyNamePattern.exec(variant.name) : null;
            if (
              nameMatch === null ||
              nameMatch[1].replace(/_/g, "") !== feature.toLowerCase() ||
              nameMatch[2] !== version
            ) {
              report({
                messageId: "name",
                target: variant,
                format: { value, suggestion: `${toSnakeCase(feature)}_v${version}_preview` },
              });
            }
          }
        }
      },
    };
  },
});
