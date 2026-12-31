# RecoveryServices.Backup

> see https://aka.ms/autorest

This is the AutoRest configuration file for RecoveryServicesBackup.

---

## Getting Started

To build the SDK for RecoveryServicesBackup, simply [Install AutoRest](https://aka.ms/autorest/install) and in this folder, run:

> `autorest`

To see additional help and options, run:

> `autorest --help`

---

## Configuration

### Basic Information

These are the global settings for the RecoveryServicesBackup API.

```yaml
title: Recovery Services Backup Client
description: Open API 2.0 Specs for Azure RecoveryServices Backup service
openapi-type: arm
tag: package-2027-01-01
csharp-sdks-folder: ./Generated/CSharp
python-sdks-folder: ./Generated/Python
go-sdk-folder: ./Generated/Golang

license-header: MICROSOFT_MIT
```

### Stamp Overrides

```yaml $(package-passivestamp)
tag: package-passivestamp-2023-01-15
```

```yaml $(package-activestamp)
tag: package-2027-01-01
```

### Validations

Run validations when `--validate` is specified on command line

```yaml $(validate)
azure-validator: true
model-validator: true
semantic-validator: true
message-format: json
```

### Tag: package-2027-01-01

These settings apply only when `--tag=package-2027-01-01` is specified on the command line.

```yaml $(tag) == 'package-2027-01-01'
input-file:
  - stable/2027-01-01/bms.json
```

### Tag: package-preview-2026-10-31-preview

These settings apply only when `--tag=package-preview-2026-10-31-preview` is specified on the command line.

```yaml $(tag) == 'package-preview-2026-10-31-preview'
input-file:
  - preview/2026-10-31-preview/bms.json
```

### Tag: package-2026-11-01

These settings apply only when `--tag=package-2026-11-01` is specified on the command line.

```yaml $(tag) == 'package-2026-11-01'
input-file:
  - stable/2026-11-01/bms.json
```

### Tag: package-2026-10-01

These settings apply only when `--tag=package-2026-10-01` is specified on the command line.

```yaml $(tag) == 'package-2026-10-01'
input-file:
  - stable/2026-10-01/bms.json
```

### Tag: package-preview-2026-08-31-preview

These settings apply only when `--tag=package-preview-2026-08-31-preview` is specified on the command line.

```yaml $(tag) == 'package-preview-2026-08-31-preview'
input-file:
  - preview/2026-08-31-preview/bms.json
```

### Tag: package-2026-08-01

These settings apply only when `--tag=package-2026-08-01` is specified on the command line.

```yaml $(tag) == 'package-2026-08-01'
input-file:
  - stable/2026-08-01/bms.json
```

### Tag: package-2026-07-01

These settings apply only when `--tag=package-2026-07-01` is specified on the command line.

```yaml $(tag) == 'package-2026-07-01'
input-file:
  - stable/2026-07-01/bms.json
```

### Tag: package-preview-2026-05-31-preview

These settings apply only when `--tag=package-preview-2026-05-31-preview` is specified on the command line.

```yaml $(tag) == 'package-preview-2026-05-31-preview'
input-file:
  - preview/2026-05-31-preview/bms.json
```

### Tag: package-2026-05-01

These settings apply only when `--tag=package-2026-05-01` is specified on the command line.

```yaml $(tag) == 'package-2026-05-01'
input-file:
  - stable/2026-05-01/bms.json
```

### Tag: package-preview-2026-03-31-preview

These settings apply only when `--tag=package-preview-2026-03-31-preview` is specified on the command line.

```yaml $(tag) == 'package-preview-2026-03-31-preview'
input-file:
  - preview/2026-03-31-preview/bms.json
```

### Tag: package-2026-02-01

These settings apply only when `--tag=package-2026-02-01` is specified on the command line.

```yaml $(tag) == 'package-2026-02-01'
input-file:
  - stable/2026-02-01/bms.json
```

### Tag: package-preview-2026-01-31-preview

These settings apply only when `--tag=package-preview-2026-01-31-preview` is specified on the command line.

```yaml $(tag) == 'package-preview-2026-01-31-preview'
input-file:
  - preview/2026-01-31-preview/bms.json
```

### Tag: package-2026-01-01

These settings apply only when `--tag=package-2026-01-01` is specified on the command line.

```yaml $(tag) == 'package-2026-01-01'
input-file:
  - stable/2026-01-01/bms.json
```

### Tag: package-2025-08-01

These settings apply only when `--tag=package-2025-08-01` is specified on the command line.

```yaml $(tag) == 'package-2025-08-01'
input-file:
  - stable/2025-08-01/bms.json
```

### Tag: package-preview-2025-02-28-preview

These settings apply only when `--tag=package-preview-2025-02-28-preview` is specified on the command line.

```yaml $(tag) == 'package-preview-2025-02-28-preview'
input-file:
  - preview/2025-02-28-preview/bms.json
```

### Tag: package-2025-02-01

These settings apply only when `--tag=package-2025-02-01` is specified on the command line.

```yaml $(tag) == 'package-2025-02-01'
input-file:
  - stable/2025-02-01/bms.json
```

### Tag: package-2025-01-01

These settings apply only when `--tag=package-2025-01-01` is specified on the command line.

```yaml $(tag) == 'package-2025-01-01'
input-file:
  - stable/2025-01-01/bms.json
```

### Tag: package-preview-2024-11

These settings apply only when `--tag=package-preview-2024-11` is specified on the command line.

```yaml $(tag) == 'package-preview-2024-11'
input-file:
  - preview/2024-11-01-preview/bms.json
```

### Tag: package-2024-10

These settings apply only when `--tag=package-2024-10` is specified on the command line.

```yaml $(tag) == 'package-2024-10'
input-file:
  - stable/2024-10-01/bms.json
```

### Tag: package-preview-2024-07

These settings apply only when `--tag=package-preview-2024-07` is specified on the command line.

```yaml $(tag) == 'package-preview-2024-07'
input-file:
  - preview/2024-07-30-preview/bms.json
```

### Tag: package-preview-2024-04

These settings apply only when `--tag=package-preview-2024-04` is specified on the command line.

```yaml $(tag) == 'package-preview-2024-04'
input-file:
  - preview/2024-04-30-preview/bms.json
```

### Tag: package-2024-04

These settings apply only when `--tag=package-2024-04` is specified on the command line.

```yaml $(tag) == 'package-2024-04'
input-file:
  - stable/2024-04-01/bms.json
```

### Tag: package-2024-02

These settings apply only when `--tag=package-2024-02` is specified on the command line.

```yaml $(tag) == 'package-2024-02'
input-file:
  - stable/2024-02-01/bms.json
```

### Tag: package-2024-01

These settings apply only when `--tag=package-2024-01` is specified on the command line.

```yaml $(tag) == 'package-2024-01'
input-file:
  - stable/2024-01-01/bms.json
```

### Tag: package-2023-08

These settings apply only when `--tag=package-2023-08` is specified on the command line.

```yaml $(tag) == 'package-2023-08'
input-file:
  - stable/2023-08-01/bms.json
```

### Tag: package-2023-06

These settings apply only when `--tag=package-2023-06` is specified on the command line.

```yaml $(tag) == 'package-2023-06'
input-file:
  - stable/2023-06-01/bms.json
```

### Tag: package-2023-04

These settings apply only when `--tag=package-2023-04` is specified on the command line.

```yaml $(tag) == 'package-2023-04'
input-file:
  - stable/2023-04-01/bms.json
```

### Tag: package-2023-02

These settings apply only when `--tag=package-2023-02` is specified on the command line.

```yaml $(tag) == 'package-2023-02'
input-file:
  - stable/2023-02-01/bms.json
```

### Tag: package-passivestamp-2023-01-15

These settings apply only when `--tag=package-passivestamp-2023-01-15` is specified on the command line.

```yaml $(tag) == 'package-passivestamp-2023-01-15'
input-file:
  - stable/2023-01-15/bms.json
```

### Tag: package-2023-01

These settings apply only when `--tag=package-2023-01` is specified on the command line.

```yaml $(tag) == 'package-2023-01'
input-file:
  - stable/2023-01-01/bms.json
```

### Tag: package-2022-10

These settings apply only when `--tag=package-2022-10` is specified on the command line.

```yaml $(tag) == 'package-2022-10'
input-file:
  - stable/2022-10-01/bms.json
```

### Tag: package-preview-2022-09

These settings apply only when `--tag=package-preview-2022-09` is specified on the command line.

```yaml $(tag) == 'package-preview-2022-09'
input-file:
  - preview/2022-09-30-preview/bms.json
```

### Tag: package-2022-09-preview

These settings apply only when `--tag=package-2022-09-preview` is specified on the command line.

```yaml $(tag) == 'package-2022-09-preview'
input-file:
  - preview/2022-09-01-preview/bms.json
```

### Tag: package-2022-06-01-preview

These settings apply only when `--tag=package-2022-06-01-preview` is specified on the command line.

```yaml $(tag) == 'package-2022-06-01-preview'
input-file:
  - preview/2022-06-01-preview/bms.json
```

### Tag: package-2022-04

These settings apply only when `--tag=package-2022-04` is specified on the command line.

```yaml $(tag) == 'package-2022-04'
input-file:
  - stable/2022-04-01/bms.json
```

### Tag: package-2022-03

These settings apply only when `--tag=package-2022-03` is specified on the command line.

```yaml $(tag) == 'package-2022-03'
input-file:
  - stable/2022-03-01/bms.json
```

### Tag: package-2022-02

These settings apply only when `--tag=package-2022-02` is specified on the command line.

```yaml $(tag) == 'package-2022-02'
input-file:
  - stable/2022-02-01/bms.json
```

### Tag: package-2022-01

These settings apply only when `--tag=package-2022-01` is specified on the command line.

```yaml $(tag) == 'package-2022-01'
input-file:
  - stable/2022-01-01/bms.json
```

### Tag: package-2021-12

These settings apply only when `--tag=package-2021-12` is specified on the command line.

```yaml $(tag) == 'package-2021-12'
input-file:
  - stable/2021-12-01/bms.json
```

### Tag: package-passivestamp-2021-11-15

These settings apply only when `--tag=package-passivestamp-2021-11-15` is specified on the command line.

```yaml $(tag) == 'package-passivestamp-2021-11-15'
input-file:
  - stable/2021-11-15/bms.json
```

### Tag: package-passivestamp-2018-12-20

These settings apply only when `--tag=package-passivestamp-2018-12-20` is specified on the command line.

```yaml $(tag) == 'package-passivestamp-2018-12-20'
input-file:
  - stable/2018-12-20/bms.json
```

### Tag: package-2021-10

These settings apply only when `--tag=package-2021-10` is specified on the command line.

```yaml $(tag) == 'package-2021-10'
input-file:
  - stable/2021-10-01/bms.json
```

### Tag: package-2021-08

These settings apply only when `--tag=package-2021-08` is specified on the command line.

```yaml $(tag) == 'package-2021-08'
input-file:
  - stable/2021-08-01/bms.json
```

### Tag: package-2021-07

These settings apply only when `--tag=package-2021-07` is specified on the command line.

```yaml $(tag) == 'package-2021-07'
input-file:
  - stable/2021-07-01/bms.json
```

### Tag: package-2021-06

These settings apply only when `--tag=package-2021-06` is specified on the command line.

```yaml $(tag) == 'package-2021-06'
input-file:
  - stable/2021-06-01/bms.json
```

### Tag: package-2021-04

These settings apply only when `--tag=package-2021-04` is specified on the command line.

```yaml $(tag) == 'package-2021-04'
input-file:
  - stable/2021-04-01/bms.json
```

### Tag: package-2021-03

These settings apply only when `--tag=package-2021-03` is specified on the command line.

```yaml $(tag) == 'package-2021-03'
input-file:
  - stable/2021-03-01/bms.json
```

### Tag: package-2021-02-10

These settings apply only when `--tag=package-2021-02-10` is specified on the command line.

```yaml $(tag) == 'package-2021-02-10'
input-file:
  - stable/2021-02-10/bms.json
```

### Tag: package-2021-02-preview

These settings apply only when `--tag=package-2021-02-preview` is specified on the command line.

```yaml $(tag) == 'package-2021-02-preview'
input-file:
  - preview/2021-02-01-preview/bms.json
```

### Tag: package-2021-02

These settings apply only when `--tag=package-2021-02` is specified on the command line.

```yaml $(tag) == 'package-2021-02'
input-file:
  - stable/2021-02-01/bms.json
```

### Tag: package-2021-01

These settings apply only when `--tag=package-2021-01` is specified on the command line.

```yaml $(tag) == 'package-2021-01'
input-file:
  - stable/2021-01-01/bms.json
```

### Tag: package-2020-12

These settings apply only when `--tag=package-2020-12` is specified on the command line.

```yaml $(tag) == 'package-2020-12'
input-file:
  - stable/2020-12-01/bms.json
```

### Tag: package-2020-10

These settings apply only when `--tag=package-2020-10` is specified on the command line.

```yaml $(tag) == 'package-2020-10'
input-file:
  - stable/2020-10-01/bms.json
```

### Tag: package-2020-07

These settings apply only when `--tag=package-2020-07` is specified on the command line.

```yaml $(tag) == 'package-2020-07'
input-file:
  - stable/2020-07-01/bms.json
```

### Tag: package-2020-02

These settings apply only when `--tag=package-2020-02` is specified on the command line.

```yaml $(tag) == 'package-2020-02'
input-file:
  - stable/2020-02-02/bms.json
```

### Tag: package-2019-06

These settings apply only when `--tag=package-2019-06` is specified on the command line.

```yaml $(tag) == 'package-2019-06'
input-file:
  - stable/2019-06-15/bms.json
```

### Tag: package-2019-05

These settings apply only when `--tag=package-2019-05` is specified on the command line.

```yaml $(tag) == 'package-2019-05'
input-file:
  - stable/2019-05-13/bms.json
```

### Tag: package-2017-07

These settings apply only when `--tag=package-2017-07` is specified on the command line.

```yaml $(tag) == 'package-2017-07'
input-file:
  - stable/2017-07-01/bms.json
```

### Tag: package-2016-06

These settings apply only when `--tag=package-2016-06` is specified on the command line.

```yaml $(tag) == 'package-2016-06'
input-file:
  - stable/2016-06-01/recoveryservicesbackup.json
  - stable/2016-06-01/registeredIdentities.json
```

### Tag: package-2016-08

These settings apply only when `--tag=package-2016-08` is specified on the command line.

```yaml $(tag) == 'package-2016-08'
input-file:
  - stable/2016-08-10/operations.json
```

### Tag: package-2016-12

These settings apply only when `--tag=package-2016-12` is specified on the command line.

```yaml $(tag) == 'package-2016-12'
input-file:
  - stable/2016-12-01/bms.json
```

### Tag: package-2017-07-only

These settings apply only when `--tag=package-2017-07` is specified on the command line.

```yaml $(tag) == 'package-2017-07-only'
input-file:
  - stable/2017-07-01/bms.json
```

---

# Code Generation

## Swagger to SDK

This section describes what SDK should be generated by the automatic system.
This is not used by Autorest itself.

```yaml $(swagger-to-sdk)
swagger-to-sdk:
  - repo: azure-sdk-for-net
  - repo: azure-sdk-for-python
  - repo: azure-sdk-for-java
  - repo: azure-sdk-for-js
  - repo: azure-sdk-for-node
  - repo: azure-sdk-for-ruby
    after_scripts:
      - bundle install && rake arm:regen_all_profiles['azure_mgmt_recovery_services_backup']
  - repo: azure-resource-manager-schemas
  - repo: azure-powershell
```

## Python

See configuration in [readme.python.md](./readme.python.md)

## Java

See configuration in [readme.java.md](./readme.java.md)

## Suppression

```yaml $(directive)
directive:
  - suppress: ImplementPrivateEndpointAPIs
    from: stable/2018-12-20/bms.json
    reason: Existing API version. Private Endpoint are not supposed to be implemented for this API version dedicated for CRR, that uses API version based routing.
  - suppress: ImplementPrivateEndpointAPIs
    from: stable/2021-06-01/bms.json
    reason: Addition of new API version is specific to MSI support for our service, to ensure sign off we commit we will take a fix for Private endpoint in Ni.
  - suppress: TrackedResourceBeyondsThirdLevel
    from: bms.json
    where: $.definitions.RecoveryPointResource
    reason: This is an existing resource in our service and is present across API version. Suppressing for API versions 2021-11-15, 2023-01-15 for fixing completeness for CRR Get recoverypoints API.
  - suppress: TrackedResourceBeyondsThirdLevel
    from: bms.json
    where: $.definitions.JobResource
    reason: JobResource is an existing resource whose shape and tracked-resource status are unchanged from prior API versions. The cross-tenant child-jobs pass-through API (backupCrossTenantVaultMappings/{name}/backupJobs/{jobName}/backupChildJobs) exposes this existing resource for read-only retrieval of jobs from the source vault; it does not introduce a new tracked resource or a new writable resource path beyond the third nesting level, so the constraint the rule enforces does not apply to this read-only pass-through.
  - suppress: DefinitionsPropertiesNamesCamelCase
    from: bms.json
    where: $.definitions.IaaSVMBulkRestoreRequest.properties.skipPreOLRBackup
    reason: skipPreOLRBackup preserves the exact wire property name used by the service's IaaS VM restore requests (OLR = Original Location Restore, an established Azure Backup domain acronym). Renaming the acronym to satisfy strict camelCase would break wire compatibility with the service and existing clients.
  - suppress: RequiredPropertiesMissingInResourceModel
    from: bms.json
    where: $.definitions.BulkRestoreRecoveryPointsResponse
    reason: BulkRestoreRecoveryPointsResponse is the payload of the bulk recovery-point-discovery operation-result GET, not an ARM resource. The service returns a dictionary (ResourceDictionary<RecoveryPoint>) keyed by the source protected item's ARM ID; this is a transient operation result with no ARM resource identity, so it has no id/name/type and none can be added without diverging from the shipped wire.
  - suppress: BodyTopLevelProperties
    from: bms.json
    where: $.definitions.BulkRestoreRecoveryPointsResponse
    reason: BulkRestoreRecoveryPointsResponse is a dictionary-shaped operation-result payload whose top-level members (value = map of protected-item ARM ID to recovery point, and nextLink) are dictated by the service's ResourceDictionary<RecoveryPoint> wire contract. It is not an ARM resource envelope, so its top-level properties cannot be limited to the ARM resource property set.
  - suppress: AvoidAdditionalProperties
    from: bms.json
    where: $.definitions.BulkRestoreRecoveryPointsResponse.properties.value
    reason: The value member of BulkRestoreRecoveryPointsResponse is a dynamic map keyed by the source protected item's ARM ID (service ResourceDictionary<RecoveryPoint>). The key set is caller-supplied and unbounded, so the response is inherently an additionalProperties map and cannot be expressed as a fixed-property object without diverging from the shipped wire.
  - suppress: LroErrorContent
    from: bms.json
    reason: The azure backup service's API infra handles the conversation from exceptions to custom error CloudError. Changing this would be breaking change for our service.
  - suppress: ConsistentPatchProperties
    from: bms.json
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.RecoveryServices/vaults/{vaultName}/backupFabrics/{fabricName}/protectionContainers/{containerName}/protectedItems/{protectedItemName}/recoveryPoints/{recoveryPointId}"].patch.parameters[8]["schema"]
    reason: Known false alarm for the discriminator pattern that causes ConsistentPatchProperties rule to fail.
  - suppress: AllTrackedResourcesMustHaveDelete
    from: bms.json
    where: $.definitions.ProtectedItemResource
    reason: ProtectedItemResource is exposed read-only on the cross-tenant pass-through paths (BackupProtectedItemsFromCrossTenantVault) where DELETE is intentionally not supported. The standard (non-cross-tenant) path retains DELETE; the lint rule cannot scope its check to exclude the read-only cross-tenant mirror.
  - suppress: NestedResourcesMustHaveListOperation
    from: bms.json
    where: $.definitions.CrossTenantVaultMapping
    reason: CrossTenantVaultMapping has a list operation at /backupCrossTenantVaultMappings (operationId CrossTenantVaultMappings_List). The lint rule cannot match the resource to its list path due to the custom path segment name.
  - suppress: NestedResourcesMustHaveListOperation
    from: bms.json
    where: $.definitions.VaultCredentialCertificateResponse
    reason: VaultCredentialCertificateResponse is returned by the operationResults GET endpoint as an async polling result, not as a standalone nested resource with CRUD lifecycle.
  - suppress: ResourceNameRestriction
    from: bms.json
    reason: |
      crossTenantVaultMappingName on the CrossTenantVaultMapping resource model has a real pattern (^[A-Za-z][A-Za-z0-9]{1,99}$). The remaining ResourceNameRestriction surface comes from vaultName, which is inherited from the parent VaultResource with NamePattern="" for backward compatibility across all stable api-versions (2025-02-01, 2025-08-01, 2026-01-01). Adding a pattern at the source would propagate via shared TypeSpec into all stable versions and trip openapi-diff rule 1036 (ConstraintChanged) on every vault path.

suppressions:
  - from: bms.json
    code: ProvisioningStateSpecifiedForLROPut
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.RecoveryServices/vaults/{vaultName}/backupFabrics/{fabricName}/protectionContainers/{containerName}/protectedItems/{protectedItemName}"].put
    reason: The existing API contract is legacy code and not be able to change.
  - from: bms.json
    code: ProvisioningStateMustBeReadOnly
    reason: |
      provisioningState is modeled as a named union (CrossTenantProvisioningState) with @visibility(Lifecycle.Read)
      in TypeSpec, but the Swagger emitter outputs $ref + sibling readOnly:true; per OpenAPI 2.0 / JSON Reference
      semantics, siblings of $ref are stripped at resolution, so LintDiff's Spectral rule (which runs with
      resolved:true) cannot observe the readOnly. The rule source
      (azure-openapi-validator/.../provisioning-state-must-be-read-only.ts) checks for literal readOnly===true on
      the resolved property -- there is no x-ms-mutability / @extension escape hatch, and decorators alone do not
      inject readOnly into the union definition.
      The only emitter-level fix is the autorest option `use-read-only-status-schema: true`, but enabling it
      re-emits every stable api-version's bms.json (adds readOnly:true inside 4 pre-existing LRO-status unions
      per file).
      The same emission shape exists in azurefleet.json (FleetProperties.provisioningState) and several other
      RPs (playwrighttesting, newrelic, eventhub, cdn, eventgrid, ...); LintDiff is diff-only so those are
      grandfathered. Net-new cross-tenant resources introduced by this PR (CrossTenantVaultMapping,
      VaultCredentialCertificateResponse) trip the rule from scratch -- hence this suppression.
  - from: bms.json
    code: GuidUsage
    reason: GUIDs are used for sourceTenantId, aadTenantId, servicePrincipalClientId, and servicePrincipalObjectId under Cross Tenant Restore properties. Suppression added upon feedback from ARM reviewer.
  - from: bms.json
    code: XMSSecretInResponse
    where:
      - $.definitions.AzureFileShareBrowseRecoveryPointRequest.properties.continuationToken
      - $.definitions.AzureFileShareBrowseRecoveryPointRequestResource.properties.properties.properties.continuationToken
      - $.definitions.AzureFileShareBrowseRecoveryPointResponse.properties.continuationToken
      - $.definitions.AzureFileShareBrowseRecoveryPointResponseResource.properties.properties.properties.continuationToken
    reason: The continuation token contains opaque pagination state returned by Browse and supplied unchanged in the next Browse request. It is not authentication material or a credential.
```
