# AzureResilienceManagement

> see https://aka.ms/autorest

This is the AutoRest configuration file for AzureResilienceManagement.

## Getting Started

To build the SDKs for My API, simply install AutoRest via `npm` (`npm install -g autorest`) and then run:

> `autorest readme.md`

To see additional help and options, run:

> `autorest --help`

For other options on installation see [Installing AutoRest](https://aka.ms/autorest/install) on the AutoRest github page.

---

## Configuration

### Basic Information

These are the global settings for the AzureResilienceManagement.

```yaml
title: AzureResilienceManagementClient
openapi-type: arm
openapi-subtype: rpaas
tag: package-2026-10-01
```

### Tag: package-2027-01-01-preview

These settings apply only when `--tag=package-2027-01-01-preview` is specified on the command line.

```yaml $(tag) == 'package-2027-01-01-preview'
input-file:
  - preview/2027-01-01-preview/openapi.json
```

### Tag: package-2026-12-31-preview

These settings apply only when `--tag=package-2026-12-31-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-12-31-preview'
input-file:
  - preview/2026-12-31-preview/openapi.json
```

### Tag: package-2026-12-30-preview

These settings apply only when `--tag=package-2026-12-30-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-12-30-preview'
input-file:
  - preview/2026-12-30-preview/openapi.json
```

### Tag: package-2026-11-30-preview

These settings apply only when `--tag=package-2026-11-30-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-11-30-preview'
input-file:
  - preview/2026-11-30-preview/openapi.json
```

### Tag: package-2026-10-31-preview

These settings apply only when `--tag=package-2026-10-31-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-10-31-preview'
input-file:
  - preview/2026-10-31-preview/openapi.json
```

### Tag: package-2026-10-01

These settings apply only when `--tag=package-2026-10-01` is specified on the command line.

```yaml $(tag) == 'package-2026-10-01'
input-file:
  - stable/2026-10-01/openapi.json
```

### Tag: package-2026-09-30-preview

These settings apply only when `--tag=package-2026-09-30-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-09-30-preview'
input-file:
  - preview/2026-09-30-preview/openapi.json
```

### Tag: package-2026-08-31-preview

These settings apply only when `--tag=package-2026-08-31-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-08-31-preview'
input-file:
  - preview/2026-08-31-preview/openapi.json
```

### Tag: package-2026-06-01-preview

These settings apply only when `--tag=package-2026-06-01-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-06-01-preview'
input-file:
  - preview/2026-06-01-preview/openapi.json
```

### Tag: package-2026-04-01-preview

These settings apply only when `--tag=package-2026-04-01-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-04-01-preview'
input-file:
  - preview/2026-04-01-preview/openapi.json
```

### Tag: package-2026-03-01-preview

These settings apply only when `--tag=package-2026-03-01-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-03-01-preview'
input-file:
  - preview/2026-03-01-preview/openapi.json
```

### Tag: package-2025-02-01-preview

These settings apply only when `--tag=package-2025-02-01-preview` is specified on the command line.

```yaml $(tag) == 'package-2025-02-01-preview'
input-file:
  - preview/2025-02-01-preview/openapi.json
```

### Suppression

```yaml
suppressions:
  - code: AvoidAdditionalProperties
    from: openapi.json
    reason: Passed as script parameters to downstream RP - Runbook of Microsoft.Automation
    where: $.definitions.RecoveryGroupCustomRunbookAction.properties.parameters

  - code: AvoidAnonymousTypes
    from: openapi.json
    reason: This is being reported in pre-defined Azure.ResourceManager.CommonTypes.ManagedServiceIdentityUpdate

  - code: TenantLevelAPIsNotAllowed
    from: openapi.json
    reason: Resiliency scenarios are modelled around a SG (Service Group), which is a Tenant level resource.

  - code: XMSSecretInResponse
    from: openapi.json
    where: $.definitions.ServiceGroupTenantParameters.properties.skipToken
    reason: skipToken is the standard Azure OData paging continuation token ($skipToken), not a secret. The linter flags it due to the Token substring in the name; the property carries opaque pagination state and is not sensitive.
```

```yaml $(tag) == 'package-2026-11-30-preview'
directive:
  - suppress: GuidUsage
    from: openapi.json
    where: $.definitions["Azure.Core.uuid"].format
    reason: >-
      Used only for TargetScope.subscriptionId and TargetEnvironment.targetSubscriptionIds.
      These are Azure subscription identifiers, which are GUIDs.
      Requested by @umpatel in https://github.com/Azure/azure-rest-api-specs/pull/47089#discussion_r4209716799,
      https://github.com/Azure/azure-rest-api-specs/pull/47089#discussion_r4209716959,
      https://github.com/Azure/azure-rest-api-specs/pull/47089#discussion_r4209716968,
      and https://github.com/Azure/azure-rest-api-specs/pull/47089#discussion_r4209716988.
```

```yaml $(tag) == 'package-2026-12-30-preview'
directive:
  - suppress: GuidUsage
    from: openapi.json
    where: $.definitions["Azure.Core.uuid"].format
    reason: >-
      Used only for TargetScope.subscriptionId and TargetEnvironment.targetSubscriptionIds.
      These are Azure subscription identifiers, which are GUIDs.
      Carried forward from package-2026-11-30-preview; see
      https://github.com/Azure/azure-rest-api-specs/pull/47089#discussion_r4209716799.
```

```yaml $(tag) == 'package-2026-12-31-preview' || $(tag) == 'package-2027-01-01-preview'
directive:
  - suppress: GuidUsage
    from: openapi.json
    where: $.definitions["Azure.Core.uuid"].format
    reason: >-
      Used only for TargetScope.subscriptionId and TargetEnvironment.targetSubscriptionIds.
      These are Azure subscription identifiers, which are GUIDs.
      Carried forward from package-2026-11-30-preview; see
      https://github.com/Azure/azure-rest-api-specs/pull/47089#discussion_r4209716799.
```

```yaml $(tag) == 'package-2027-01-01-preview'
suppressions:
  - code: RepeatedPathInfo
    from: openapi.json
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.AzureResilienceManagement/resiliencyAgents/{resiliencyAgentName}/conversations/{conversationId}"].put.parameters[4]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.AzureResilienceManagement/resiliencyAgents/{resiliencyAgentName}/responses/{responseId}"].put.parameters[4]
    reason: The service returns conversationId and responseId as read-only runtime identifiers. The PUT examples omit these properties from the request bodies, but the OpenAPI v2 operations reuse the response schemas, so the validator treats them as request fields.
  - code: ParametersInPost
    from: openapi.json
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.AzureResilienceManagement/resiliencyAgents/{resiliencyAgentName}/conversations/{conversationId}/listItems"].post.parameters
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.AzureResilienceManagement/resiliencyAgents/{resiliencyAgentName}/responses/{responseId}/listItems"].post.parameters
    reason: The listItems actions are pageable POST operations whose opaque $skipToken remains in the query string. To continue, the client repeats the bodyless POST at the returned nextLink.
  - code: AvoidAdditionalProperties
    from: openapi.json
    where:
      - $.definitions.ResiliencyAgentConversationProperties.properties.metadata
      - $.definitions.ResiliencyAgentConversationUpdateProperties.properties.metadata
      - $.definitions.ResiliencyAgentResponseProperties.properties.metadata
      - $.definitions.ResiliencyAgentResponseUpdateProperties.properties.metadata
    reason: Conversation and response metadata are OpenAI-aligned string-to-string dictionaries, so fixed property names cannot represent the user-defined keys allowed by the wire contract.
  - code: AvoidAdditionalProperties
    from: openapi.json
    where: $.definitions.ResiliencyAgentConversationItem
    reason: Conversation item properties remain intentionally dynamic in this preview to support OpenAI-aligned item shapes. The schema models the common type discriminator and optional service-assigned id.
  - code: DefinitionsPropertiesNamesCamelCase
    from: openapi.json
    where:
      - $.definitions.ResiliencyAgentResponseProperties.properties.incomplete_details
      - $.definitions.ResiliencyAgentResponseUsage.properties.input_tokens
      - $.definitions.ResiliencyAgentResponseUsage.properties.input_tokens_details
      - $.definitions.ResiliencyAgentResponseUsage.properties.output_tokens
      - $.definitions.ResiliencyAgentResponseUsage.properties.output_tokens_details
      - $.definitions.ResiliencyAgentResponseUsage.properties.total_tokens
      - $.definitions.ResiliencyAgentResponseInputTokenDetails.properties.cached_tokens
      - $.definitions.ResiliencyAgentResponseOutputTokenDetails.properties.reasoning_tokens
    reason: These response and usage fields preserve their established OpenAI wire names. TypeSpec emits camelCase x-ms-client-name values so generated Azure SDK properties remain idiomatic without changing the service payload.
  - code: PatchBodyParametersSchema
    from: openapi.json
    where:
      - $.paths["/providers/Microsoft.Management/serviceGroups/{serviceGroupName}/providers/Microsoft.AzureResilienceManagement/recoveryPlans/{recoveryPlanName}"].patch.parameters[3].schema.properties.properties
      - $.paths["/providers/Microsoft.Management/serviceGroups/{serviceGroupName}/providers/Microsoft.AzureResilienceManagement/recoveryPlans/{recoveryPlanName}/recoveryConfigProfiles/{recoveryConfigProfileName}"].patch.parameters[4].schema.properties.properties
    reason: The existing recovery plan and recovery configuration profile PATCH contracts use resiliencyType and workloadType, respectively, to select the request subtype.
```
