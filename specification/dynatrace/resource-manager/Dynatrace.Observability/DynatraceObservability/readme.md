# dynatrace

> see https://aka.ms/autorest

This is the AutoRest configuration file for dynatrace.

## Getting Started

To build the SDKs for My API, simply install AutoRest via `npm` (`npm install -g autorest`) and then run:

> `autorest readme.md`

To see additional help and options, run:

> `autorest --help`

For other options on installation see [Installing AutoRest](https://aka.ms/autorest/install) on the AutoRest github page.

---

## Configuration

### Basic Information

These are the global settings for the dynatrace.

```yaml
openapi-type: arm
openapi-subtype: rpaas
tag: package-2024-04-24
```

### Tag: package-2026-10-23-preview

These settings apply only when `--tag=package-2026-10-23-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-10-23-preview'
input-file:
  - preview/2026-10-23-preview/dynatrace.json
suppressions:
  - code: ProvisioningStateMustBeReadOnly
    from: dynatrace.json
    where:
      - '$.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Dynatrace.Observability/monitors/{monitorName}"].*.responses.*.schema'
      - '$.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Dynatrace.Observability/monitors/{monitorName}/monitoredSubscriptions/default"].*.responses.*.schema'
      - '$.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Dynatrace.Observability/monitors/{monitorName}/singleSignOnConfigurations/{configurationName}"].*.responses.*.schema'
      - '$.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Dynatrace.Observability/monitors/{monitorName}/tagRules/{ruleSetName}"].*.responses.*.schema'
      - '$.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Dynatrace.Observability/monitors/{monitorName}/migrations/{migrationName}"].get.responses["200"].schema'
    reason: "The provisioningState properties are marked readOnly, but the validator ignores readOnly siblings of $ref. Related issue: https://github.com/Azure/azure-openapi-validator/issues/637"
  - code: GetCollectionOnlyHasValueAndNextLink
    from: dynatrace.json
    where: '$.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Dynatrace.Observability/monitors/{monitorName}/migrations"].get.responses["200"].schema.properties'
    reason: "Migration listing intentionally returns the complete collection in value without pagination or a nextLink property."
  - code: XmsPageableForListCalls
    from: dynatrace.json
    where: '$.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Dynatrace.Observability/monitors/{monitorName}/migrations"].get'
    reason: "The service returns the complete migration collection with no continuation link. The TypeSpec list has native @pageItems metadata, but the installed AutoRest emitter only emits x-ms-pageable when a nextLink exists. The unpaged contract and missing pageable metadata require API review; this suppression does not waive ARM modeling approval."
  - code: LatestVersionOfCommonTypesMustBeUsed
    from: dynatrace.json
    where: '$..["$ref"]'
    reason: "This preview retains the project's existing common-types v5 dependency. Upgrading the shared ARM types is outside this migration API change; this exception applies only to the 2026-10-23-preview Swagger."
  - code: UnSupportedPatchProperties
    from: dynatrace.json
    where: '$.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Dynatrace.Observability/monitors/{monitorName}/monitoredSubscriptions/default"].patch.parameters[4]'
    reason: "Carried forward from 2026-01-07-preview. The existing provisioningState property is marked readOnly, but the validator ignores readOnly siblings of $ref. Related issue: https://github.com/Azure/azure-openapi-validator/issues/637"
  - code: BodyTopLevelProperties
    from: dynatrace.json
    where: $.definitions.CreateResourceSupportedResponse
    reason: Carried forward from 2026-01-07-preview. Existing service response shape is unchanged; restructuring it would change the existing API contract.
  - code: OperationIdNounVerb
    from: dynatrace.json
    where:
      - '$.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Dynatrace.Observability/monitors/{monitorName}/listMonitoredComputeResources"].post.operationId'
      - '$.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Dynatrace.Observability/monitors/{monitorName}/listMonitoredResources"].post.operationId'
    reason: Carried forward from 2026-01-07-preview. Existing operation IDs are unchanged; renaming them can break generated SDKs.
  - code: RequiredPropertiesMissingInResourceModel
    from: dynatrace.json
    where: $.definitions.CreateResourceSupportedResponse
    reason: CreateResourceSupportedResponse is the response body of the creationSupported operation, not an ARM resource, so it has no id, name or type. The same suppression is used for stable 2024-04-24.
```

### Tag: package-2026-01-07-preview

These settings apply only when `--tag=package-2026-01-07-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-01-07-preview'
input-file:
  - preview/2026-01-07-preview/dynatrace.json
suppressions:
    - code: ProvisioningStateMustBeReadOnly
      from: dynatrace.json
      reason: 1. Issue in LintDiff tool. 2. All of the provisioningStates are marked as readOnly, we believe this is a false positive.  Related issue:https://github.com/Azure/azure-openapi-validator/issues/637
    - code: UnSupportedPatchProperties
      from: dynatrace.json
      reason: 1. Issue in LintDiff tool. 2. All of the provisioningStates are marked as readOnly, we believe this is a false positive.  Related issue:https://github.com/Azure/azure-openapi-validator/issues/637
    - code: BodyTopLevelProperties
      from: dynatrace.json
      reason: Existing service design behavior. Fixing this causes breaking changes.
    - code: OperationIdNounVerb
      from: dynatrace.json
      reason: Existing service design behavior. Fixing this causes breaking changes.
    - code: PatchBodyParametersSchema
      from: dynatrace.json
      reason: Empty object can still be passed, properties are not mandatory for the update schema.
    - code: RequiredPropertiesMissingInResourceModel
      from: dynatrace.json
      where: $.definitions.CreateResourceSupportedResponse
      reason: CreateResourceSupportedResponse is the response body of the creationSupported operation, not an ARM resource, so it has no id, name or type. The same suppression is used for stable 2024-04-24.
```

### Tag: package-2025-11-03-preview

These settings apply only when `--tag=package-2025-11-03-preview` is specified on the command line.

```yaml $(tag) == 'package-2025-11-03-preview'
input-file:
  - preview/2025-11-03-preview/dynatrace.json
suppressions:
    - code: ProvisioningStateMustBeReadOnly
      from: dynatrace.json
      reason: 1. Issue in LintDiff tool. 2. All of the provisioningStates are marked as readOnly, we believe this is a false positive.  Related issue:https://github.com/Azure/azure-openapi-validator/issues/637
    - code: UnSupportedPatchProperties
      from: dynatrace.json
      reason: 1. Issue in LintDiff tool. 2. All of the provisioningStates are marked as readOnly, we believe this is a false positive.  Related issue:https://github.com/Azure/azure-openapi-validator/issues/637
    - code: BodyTopLevelProperties
      from: dynatrace.json
      reason: Existing service design behavior. Fixing this causes breaking changes.
    - code: OperationIdNounVerb
      from: dynatrace.json
      reason: Existing service design behavior. Fixing this causes breaking changes.
    - code: PatchBodyParametersSchema
      from: dynatrace.json
      reason: Empty object can still be passed, properties are not mandatory for the update schema.
    - code: RequiredPropertiesMissingInResourceModel
      from: dynatrace.json
      where: $.definitions.CreateResourceSupportedResponse
      reason: CreateResourceSupportedResponse is the response body of the creationSupported operation, not an ARM resource, so it has no id, name or type. The same suppression is used for stable 2024-04-24.
```

### Tag: package-2024-04-24

These settings apply only when `--tag=package-2024-04-24` is specified on the command line.

```yaml $(tag) == 'package-2024-04-24'
input-file:
  - stable/2024-04-24/dynatrace.json
suppressions:
    - code: ProvisioningStateMustBeReadOnly
      from: dynatrace.json
      reason: 1. Issue in LintDiff tool. 2. All of the provisioningStates are marked as readOnly, we believe this is a false positive.  Related issue:https://github.com/Azure/azure-openapi-validator/issues/637
    - code: UnSupportedPatchProperties
      from: dynatrace.json
      reason: 1. Issue in LintDiff tool. 2. All of the provisioningStates are marked as readOnly, we believe this is a false positive.  Related issue:https://github.com/Azure/azure-openapi-validator/issues/637
    - code: BodyTopLevelProperties
      from: dynatrace.json
      reason: Existing service design behavior. Fixing this causes breaking changes.
    - code: PatchBodyParametersSchema
      from: dynatrace.json
      reason: Empty object can still be passed, properties are not mandatory for the update schema.
    - code: RequiredPropertiesMissingInResourceModel
      from: dynatrace.json
      reason: It is similar to any other model. We believe this is a false positive.
    - code: OperationIdNounVerb
      from: dynatrace.json
      reason: False positive.
```

### Tag: package-2024-04-24-preview

These settings apply only when `--tag=package-2024-04-24-preview` is specified on the command line.

```yaml $(tag) == 'package-2024-04-24-preview'
input-file:
  - preview/2024-04-24-preview/dynatrace.json
suppressions:
    - code: UnSupportedPatchProperties
      from: dynatrace.json
      reason: 1. Issue in LintDiff tool. 2. All of the provisioningStates are marked as readOnly, we believe this is a false positive.  Related issue:https://github.com/Azure/azure-openapi-validator/issues/637
    - code: EvenSegmentedPathForPutOperation
      from: dynatrace.json
      reason: 1. Issue in LintDiff tool. 2. In TypeSpec we use @singleton (OpenAPI path ends with /default), we believe this is a false positive.  Related issue:https://github.com/Azure/azure-openapi-validator/issues/646
    - code: XmsPageableForListCalls
      from: dynatrace.json
      reason: 1. Issue in LintDiff tool. 2. In TypeSpec we use @singleton (OpenAPI path ends with /default), we believe this is a false positive.  Related issue:https://github.com/Azure/azure-openapi-validator/issues/646
    - code: ProvisioningStateMustBeReadOnly
      from: dynatrace.json
      reason: 1. Issue in LintDiff tool. 2. All of the provisioningStates are marked as readOnly, we believe this is a false positive.  Related issue:https://github.com/Azure/azure-openapi-validator/issues/637
    - code: BodyTopLevelProperties
      from: dynatrace.json
      reason: Existing service design behavior. Fixing this causes breaking changes.
    - code: OperationIdNounVerb
      from: dynatrace.json
      reason: Existing service design behavior. Fixing this causes breaking changes.
    - code: PatchBodyParametersSchema
      from: dynatrace.json
      reason: Empty object can still be passed, properties are not mandatory for the update schema.
    - code: LroLocationHeader
      from: dynatrace.json
      reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
    - code: RequiredPropertiesMissingInResourceModel
      from: dynatrace.json
      reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
    - code: XMSSecretInResponse
      from: dynatrace.json
      reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
```

### Tag: package-2023-11-24-preview

These settings apply only when `--tag=package-2023-11-24-preview` is specified on the command line.

```yaml $(tag) == 'package-2023-11-24-preview'
input-file:
  - preview/2023-11-24-preview/dynatrace.json
suppressions:
  - code: BodyTopLevelProperties
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: DeleteResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: LroLocationHeader
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: NoErrorCodeResponses
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: OperationIdNounVerb
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PatchIdentityProperty
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PostResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ProvisioningStateMustBeReadOnly
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: RequiredPropertiesMissingInResourceModel
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ResourceNameRestriction
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: UnSupportedPatchProperties
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: XMSSecretInResponse
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
```

### Tag: package-2023-11-11-preview

These settings apply only when `--tag=package-2023-11-11-preview` is specified on the command line.

```yaml $(tag) == 'package-2023-11-11-preview'
input-file:
  - preview/2023-11-11-preview/dynatrace.json
suppressions:
  - code: BodyTopLevelProperties
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: DeleteResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: LroLocationHeader
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: NoErrorCodeResponses
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: OperationIdNounVerb
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PatchIdentityProperty
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PostResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ProvisioningStateMustBeReadOnly
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: RequiredPropertiesMissingInResourceModel
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ResourceNameRestriction
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: UnSupportedPatchProperties
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: XMSSecretInResponse
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
```

### Tag: package-2023-09-20-preview

These settings apply only when `--tag=package-2023-09-20-preview` is specified on the command line.

```yaml $(tag) == 'package-2023-09-20-preview'
input-file:
  - preview/2023-09-20-preview/dynatrace.json
suppressions:
  - code: BodyTopLevelProperties
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: DeleteResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: LroLocationHeader
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: NoErrorCodeResponses
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: OperationIdNounVerb
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PatchIdentityProperty
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PostResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ProvisioningStateMustBeReadOnly
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: RequiredPropertiesMissingInResourceModel
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ResourceNameRestriction
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: UnSupportedPatchProperties
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: XMSSecretInResponse
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
```

### Tag: package-2023-09-12-preview

These settings apply only when `--tag=package-2023-09-12-preview` is specified on the command line.

```yaml $(tag) == 'package-2023-09-12-preview'
input-file:
  - preview/2023-09-12-preview/dynatrace.json
suppressions:
  - code: DeleteResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: LroExtension
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: LroLocationHeader
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: NoErrorCodeResponses
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: OperationIdNounVerb
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PatchIdentityProperty
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PostResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ProvisioningStateMustBeReadOnly
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ResourceNameRestriction
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: XMSSecretInResponse
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
```

### Tag: package-2023-08-22-preview

These settings apply only when `--tag=package-2023-08-22-preview` is specified on the command line.

```yaml $(tag) == 'package-2023-08-22-preview'
input-file:
  - preview/2023-08-22-preview/dynatrace.json
suppressions:
  - code: DeleteResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: LroLocationHeader
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: NoErrorCodeResponses
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: OperationIdNounVerb
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PatchIdentityProperty
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PostResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ProvisioningStateMustBeReadOnly
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ResourceNameRestriction
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: XMSSecretInResponse
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
```

### Tag: package-2023-08-14-preview

These settings apply only when `--tag=package-2023-08-14-preview` is specified on the command line.

```yaml $(tag) == 'package-2023-08-14-preview'
input-file:
  - preview/2023-08-14-preview/dynatrace.json
suppressions:
  - code: DeleteResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: LroLocationHeader
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: NoErrorCodeResponses
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: OperationIdNounVerb
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PatchIdentityProperty
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PostResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ProvisioningStateMustBeReadOnly
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ResourceNameRestriction
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: XMSSecretInResponse
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
```

### Tag: package-2023-04-27

These settings apply only when `--tag=package-2023-04-27` is specified on the command line.

```yaml $(tag) == 'package-2023-04-27'
input-file:
  - stable/2023-04-27/dynatrace.json
```

### Tag: package-2021-09-01

These settings apply only when `--tag=package-2021-09-01` is specified on the command line.

```yaml $(tag) == 'package-2021-09-01'
input-file:
  - stable/2021-09-01/dynatrace.json
```

### Tag: package-2022-10-01-preview

These settings apply only when `--tag=package-2022-10-01-preview` is specified on the command line.

```yaml $(tag) == 'package-2022-10-01-preview'
input-file:
  - preview/2022-10-01-preview/dynatrace.json
suppressions:
  - code: DeleteResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: LroLocationHeader
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: NoErrorCodeResponses
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: OperationIdNounVerb
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PatchIdentityProperty
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PostResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ProvisioningStateMustBeReadOnly
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ResourceNameRestriction
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: XMSSecretInResponse
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
```

### Tag: package-2023-03-01-preview

These settings apply only when `--tag=package-2023-03-01-preview` is specified on the command line.

```yaml $(tag) == 'package-2023-03-01-preview'
input-file:
  - preview/2023-03-01-preview/dynatrace.json
suppressions:
  - code: DeleteResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: LroLocationHeader
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: NoErrorCodeResponses
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: OperationIdNounVerb
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PatchIdentityProperty
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PostResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ProvisioningStateMustBeReadOnly
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ResourceNameRestriction
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: XMSSecretInResponse
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
```

### Tag: package-2023-04-20-preview

These settings apply only when `--tag=package-2023-04-20-preview` is specified on the command line.

```yaml $(tag) == 'package-2023-04-20-preview'
input-file:
  - preview/2023-04-20-preview/dynatrace.json
suppressions:
  - code: DeleteResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: LroLocationHeader
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: NoErrorCodeResponses
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: OperationIdNounVerb
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PatchIdentityProperty
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PostResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ProvisioningStateMustBeReadOnly
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ResourceNameRestriction
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: XMSSecretInResponse
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
```

### Tag: package-2021-09-01-preview

These settings apply only when `--tag=package-2021-09-01-preview` is specified on the command line.

```yaml $(tag) == 'package-2021-09-01-preview'
input-file:
  - preview/2021-09-01-preview/dynatrace.json
```

### Tag: package-2021-06-01-preview

These settings apply only when `--tag=package-2021-06-01-preview` is specified on the command line.

```yaml $(tag) == 'package-2021-06-01-preview'
input-file:
  - preview/2021-06-01-preview/dynatrace.json
suppressions:
  - code: ConsistentPatchProperties
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: DeleteResponseCodes
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: LroLocationHeader
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: OperationIdNounVerb
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: PatchIdentityProperty
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ProvisioningStateMustBeReadOnly
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
  - code: ResourceNameRestriction
    from: dynatrace.json
    reason: Historical preview API version that is already deployed and served by the RP; published unchanged from the private azure-rest-api-specs-pr repo to bring public in sync. Fixing it would change the shipped contract.
```

---

# Code Generation

## Swagger to SDK

This section describes what SDK should be generated by the automatic system.
This is not used by Autorest itself.

```yaml $(swagger-to-sdk)
swagger-to-sdk:
  - repo: azure-sdk-for-python
  - repo: azure-sdk-for-java
  - repo: azure-sdk-for-js
    after_scripts:
      - bundle install && rake arm:regen_all_profiles['azure_mgmt_dynatrace']
```

## Suppression

``` yaml
suppressions:
  - code: SECRET_PROPERTY
    from: preview/2021-06-01-preview/dynatrace.json
    where: $.definitions.VMIngestionDetailsResponse.properties.ingestionKey
    reason: Secrets are OK to return in a POST response.

directive:
  - suppress: UnSupportedPatchProperties
    from:
      - preview/2024-04-24-preview/dynatrace.json
    reason: Breaking change to remove provisioningState property.
  - suppress: EvenSegmentedPathForPutOperation
    from:
      - preview/2024-04-24-preview/dynatrace.json
    reason: 1. Issue in LintDiff tool. 2. In TypeSpec we use @singleton (OpenAPI path ends with /default), we believe this is a false positive.  Related issue:https://github.com/Azure/azure-openapi-validator/issues/646
  - suppress: XmsPageableForListCalls
    from:
      - preview/2024-04-24-preview/dynatrace.json
    reason: 1. Issue in LintDiff tool. 2. In TypeSpec we use @singleton (OpenAPI path ends with /default), we believe this is a false positive.  Related issue:https://github.com/Azure/azure-openapi-validator/issues/646
  - suppress: ProvisioningStateMustBeReadOnly
    from:
      - preview/2024-04-24-preview/dynatrace.json
    reason: 1. Issue in LintDiff tool. 2. All of the provisioningStates are marked as readOnly, we believe this is a false positive.  Related issue:https://github.com/Azure/azure-openapi-validator/issues/637
  - suppress: BodyTopLevelProperties
    from:
      - preview/2024-04-24-preview/dynatrace.json
    reason: Existing service design behavior. Fixing this causes breaking changes.
  - suppress: OperationIdNounVerb
    from:
      - preview/2024-04-24-preview/dynatrace.json
    reason: Existing service design behavior. Fixing this causes breaking changes.
  - suppress: PatchBodyParametersSchema
    from:
      - preview/2024-04-24-preview/dynatrace.json
    reason: Empty object can still be passed, properties are not mandatory for the update schema.
  - suppress: ProvisioningStateMustBeReadOnly
    from:
      - stable/2024-04-24/dynatrace.json
    reason: 1. Issue in LintDiff tool. 2. All of the provisioningStates are marked as readOnly, we believe this is a false positive. Related issue:https://github.com/Azure/azure-openapi-validator/issues/637
  - suppress: UnSupportedPatchProperties
    from:
      - stable/2024-04-24/dynatrace.json
    reason: Breaking change to remove provisioningState property.
  - suppress: BodyTopLevelProperties
    from:
      - stable/2024-04-24/dynatrace.json
    reason: Existing service design behavior. Fixing this causes breaking changes.
  - suppress: PatchBodyParametersSchema
    from:
      - stable/2024-04-24/dynatrace.json
    reason: Empty object can still be passed, properties are not mandatory for the update schema.
  - suppress: RequiredPropertiesMissingInResourceModel
    from:
      - stable/2024-04-24/dynatrace.json
    reason: It is similar to any other model. We believe this is a false positive.
  - suppress: OperationIdNounVerb
    from:
      - stable/2024-04-24/dynatrace.json
    reason: False positive.
```

## Go

See configuration in [readme.go.md](./readme.go.md)

## Python

See configuration in [readme.python.md](./readme.python.md)

## Ruby

See configuration in [readme.ruby.md](./readme.ruby.md)

## TypeScript

See configuration in [readme.typescript.md](./readme.typescript.md)

## CSharp

See configuration in [readme.csharp.md](./readme.csharp.md)
