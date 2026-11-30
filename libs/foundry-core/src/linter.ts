import { defineLinter, type LinterRuleSet } from "@typespec/compiler";
import { $lib } from "./lib.ts";
import { actionSeparatorRule } from "./rules/action-separator.ts";
import { completeJobOperationsRule } from "./rules/complete-job-operations.ts";
import { documentNumericRangeRule } from "./rules/document-numeric-range.ts";
import { documentServiceDefaultRule } from "./rules/document-service-default.ts";
import { documentStringLengthRule } from "./rules/document-string-length.ts";
import { enumValueCasingRule } from "./rules/enum-value-casing.ts";
import { extensibleOutputUnionRule } from "./rules/extensible-output-union.ts";
import { flatRoutesRule } from "./rules/flat-routes.ts";
import { jobRouteNamingRule } from "./rules/job-route-naming.ts";
import { noObjectMarkerRule } from "./rules/no-object-marker.ts";
import { previewFeatureKeyRule } from "./rules/preview-feature-key.ts";
import { propertyCasingRule } from "./rules/property-casing.ts";
import { routeCasingRule } from "./rules/route-casing.ts";
import { standardPaginationRule } from "./rules/standard-pagination.ts";
import { useDataPlaneOperationRule } from "./rules/use-data-plane-operation.ts";
import { useFoundryTimestampRule } from "./rules/use-foundry-timestamp.ts";
import { useJobTemplatesRule } from "./rules/use-job-templates.ts";
import { useUnionVariantReferenceRule } from "./rules/use-union-variant-reference.ts";

const rules = [
  actionSeparatorRule,
  completeJobOperationsRule,
  documentNumericRangeRule,
  documentServiceDefaultRule,
  documentStringLengthRule,
  enumValueCasingRule,
  extensibleOutputUnionRule,
  flatRoutesRule,
  jobRouteNamingRule,
  noObjectMarkerRule,
  previewFeatureKeyRule,
  propertyCasingRule,
  routeCasingRule,
  standardPaginationRule,
  useDataPlaneOperationRule,
  useFoundryTimestampRule,
  useJobTemplatesRule,
  useUnionVariantReferenceRule,
];

const dataPlane: LinterRuleSet = {
  enable: Object.fromEntries(rules.map((rule) => [`${$lib.name}/${rule.name}`, true])),
};

export const $linter = defineLinter({
  rules,
  ruleSets: {
    "data-plane": dataPlane,
  },
});
