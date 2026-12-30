import { createTypeSpecLibrary, defineLinter } from "@typespec/compiler";

export const $lib = createTypeSpecLibrary({
  name: "@azure-tools/typespec-azure-rulesets",
  diagnostics: {},
});

export const $linter = defineLinter({
  rules: [],
  ruleSets: {
    "data-plane": {
      extends: ["@azure-tools/typespec-azure-rulesets-original/data-plane"],
      enable: {
        "@azure-tools/typespec-azure-core/no-localized-doc-links": true,
        "@azure-tools/typespec-azure-core/no-request-body": true,
        "@azure-tools/typespec-azure-core/list-operation-missing-200-response": true,
        "@azure-tools/typespec-client-generator-core/no-get-lro": true,
        "@azure-tools/typespec-azure-core/use-known-enum-default": true,
        "@azure-tools/typespec-client-generator-core/no-repeated-client-name": true,
      },
    },
    "resource-manager": {
      extends: ["@azure-tools/typespec-azure-rulesets-original/resource-manager"],
      enable: {
        "@azure-tools/typespec-client-generator-core/no-get-lro": true,
        "@azure-tools/typespec-azure-resource-manager/use-scope-path-standard-name": true,
        "@azure-tools/typespec-azure-resource-manager/private-link-resource-schema": true,
        "@azure-tools/typespec-azure-core/no-request-body": true,
        "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema": true,
        "@azure-tools/typespec-azure-resource-manager/no-repeated-path-info": true,
        "@azure-tools/typespec-azure-resource-manager/require-error-decorator": true,
        "@azure-tools/typespec-azure-core/list-operation-missing-200-response": true,
        "@azure-tools/typespec-azure-core/no-localized-doc-links": true,
        "@azure-tools/typespec-azure-resource-manager/no-empty-post-response": true,
        "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path": true,
        "@azure-tools/typespec-azure-core/use-known-enum-default": true,
        "@azure-tools/typespec-azure-resource-manager/missing-error-response": true,
        "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put": true,
        "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes": true,
        "@azure-tools/typespec-azure-resource-manager/no-resource-duplicates": true,
        "@azure-tools/typespec-azure-resource-manager/no-resource-name-conflict": true,
        "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing": true,
        "@azure-tools/typespec-azure-resource-manager/use-model-request-body": true,
        "@azure-tools/typespec-azure-resource-manager/list-response-envelope": true,
        "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op": true,
        "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties": true,
        "@azure-tools/typespec-azure-resource-manager/no-query-in-post": true,
        "@azure-tools/typespec-azure-resource-manager/resource-missing-list": true,
        "@azure-tools/typespec-azure-resource-manager/use-standard-error": true,
        "@azure-tools/typespec-azure-resource-manager/lro-missing-polling-metadata": true,
        "@azure-tools/typespec-azure-resource-manager/lro-response-mismatch": true,
        "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations": true,
        "@azure-tools/typespec-client-generator-core/no-repeated-client-name": true,
        "@azure-tools/typespec-azure-resource-manager/use-standard-operations-response": true,
      },
    },
    "client-sdk": {
      extends: ["@azure-tools/typespec-azure-rulesets-original/client-sdk"],
      enable: {
        "@azure-tools/typespec-client-generator-core/no-repeated-client-name": true,
        "@azure-tools/typespec-client-generator-core/no-get-lro": true,
      },
    },
  },
});
