import { defineLinter, type LinterRuleSet } from "@typespec/compiler";
import { $linter as azureCoreLinter } from "@azure-tools/typespec-azure-core";
import { $linter as clientGeneratorLinter } from "@azure-tools/typespec-client-generator-core";
import { $lib } from "./lib.ts";
import { actionSeparatorRule } from "./rules/action-separator.ts";
import { createOpenAICompatibleRule } from "./rules/azure-rule-wrapper.ts";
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
import { routeCasingRule } from "./rules/route-casing.ts";
import { standardPaginationRule } from "./rules/standard-pagination.ts";
import { useDataPlaneOperationRule } from "./rules/use-data-plane-operation.ts";
import { useFoundryTimestampRule } from "./rules/use-foundry-timestamp.ts";
import { useJobTemplatesRule } from "./rules/use-job-templates.ts";
import { useUnionVariantReferenceRule } from "./rules/use-union-variant-reference.ts";

const azureCoreRules = [
  "bad-record-type",
  "documentation-required",
  "no-closed-literal-union",
  "no-enum",
  "no-multiple-discriminator",
  "no-nullable",
  "no-openapi",
  "no-query-explode",
  "no-response-body",
  "no-string-discriminator",
  "no-unknown",
  "operation-missing-api-version",
  "use-standard-names",
].map((name) => createOpenAICompatibleRule(azureCoreLinter, name));

const clientGeneratorRules = [
  createOpenAICompatibleRule(clientGeneratorLinter, "property-name-conflict"),
];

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
  routeCasingRule,
  standardPaginationRule,
  useDataPlaneOperationRule,
  useFoundryTimestampRule,
  useJobTemplatesRule,
  useUnionVariantReferenceRule,
  ...azureCoreRules,
  ...clientGeneratorRules,
];

// Extend this ruleset after the Azure rulesets, because it replaces their settings for upstream
// Azure Core and client-generator rules.
const upstreamRuleDisableReason =
  "Use the Foundry Core wrapper, which skips OpenAI-compatible declarations.";
const dataPlane: LinterRuleSet = {
  enable: {
    ...Object.fromEntries(rules.map((rule) => [`${$lib.name}/${rule.name}`, true])),
    // Foundry property names are snake_case. Model names keep acronyms, such as AI and MCP, and
    // the job operation templates are camelCase, so those names are not checked.
    "@azure-tools/typespec-azure-core/casing-style": {
      modelProperty: "snake_case",
      model: false,
      operationTemplate: false,
    },
  },
  disable: {
    ...Object.fromEntries(
      azureCoreRules.map((rule) => [
        `@azure-tools/typespec-azure-core/${rule.name}`,
        upstreamRuleDisableReason,
      ]),
    ),
    "@azure-tools/typespec-client-generator-core/property-name-conflict": upstreamRuleDisableReason,
    "@azure-tools/typespec-azure-core/use-standard-operations":
      "Foundry operations use FoundryDataPlaneOperation instead, which use-data-plane-operation checks.",
  },
};

export const $linter = defineLinter({
  rules,
  ruleSets: {
    "data-plane": dataPlane,
  },
});
