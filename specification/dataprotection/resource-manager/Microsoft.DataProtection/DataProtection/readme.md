# DataProtection

> see https://aka.ms/autorest

This is the AutoRest configuration file for DataProtection.

---

## Getting Started

To build the SDK for DataProtection, simply [Install AutoRest](https://aka.ms/autorest/install) and in this folder, run:

> `autorest`

To see additional help and options, run:

> `autorest --help`

---

## Configuration

### Basic Information

These are the global settings for the DataProtection API.

```yaml
title: Data Protection Client
description: Open API 2.0 Specs for Azure Data Protection service
openapi-type: arm
tag: package-2027-01-01
csharp-sdks-folder: ./Generated/CSharp
python-sdks-folder: ./Generated/Python
go-sdk-folder: ./Generated/Golang
license-header: MICROSOFT_MIT
suppressions:
  - code: ResourceNameRestriction
    reason: "BackupInstance Resource is created by DPP Service, so regex wont add much value here."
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
  - stable/2027-01-01/dataprotection.json
suppressions:
  - code: AvoidAdditionalProperties
    from: dataprotection.json
    reason: There are objects that need a generic key-value pair in contract.
```

#### Restore request changes

Starting with API version `2027-01-01`, restore and validate-restore requests, including cross-region restore, require `sourceResourceId` to identify the datasource protected by the source backup instance.
Restore-as-files requests also require `restoreTargetInfo.targetDetails.targetResourceArmId` to identify the same storage account and blob container or file share as `url`.
Earlier API versions retain their existing schema requirements and service-side validation.

This version carries forward the existing `2026-07-01` GA surface. Cross-tenant vault mappings and cross-tenant restore remain available only in `2026-08-31-preview`; they are not promoted to GA by this version.

### Tag: package-2026-08-31-preview

These settings apply only when `--tag=package-2026-08-31-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-08-31-preview'
input-file:
  - preview/2026-08-31-preview/dataprotection.json
suppressions:
  - code: GetCollectionOnlyHasValueAndNextLink
    from: dataprotection.json
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.DataProtection/backupVaults/{vaultName}/crossTenantVaultMappings"].get.responses["200"].schema.properties
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.DataProtection/backupVaults/{vaultName}/crossTenantVaultMappings/{mappingName}/backupInstances"].get.responses["200"].schema.properties
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.DataProtection/backupVaults/{vaultName}/crossTenantVaultMappings/{mappingName}/backupInstances/{backupInstanceName}/recoveryPoints"].get.responses["200"].schema.properties
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.DataProtection/backupVaults/{vaultName}/crossTenantVaultMappings/{mappingName}/backupJobs"].get.responses["200"].schema.properties
    reason: >-
      The cross-tenant list responses reuse the shared DPP list models (CrossTenantVaultMappingList,
      BackupInstanceResourceList, AzureBackupRecoveryPointResourceList, AzureBackupJobResourceList).
      Each exposes value inline and inherits nextLink from the shared DppResourceList base via allOf,
      so the models satisfy the value + nextLink contract; LintDiff does not resolve the allOf
      composition and reports a false positive. The identical shared list models already ship on the
      non-cross-tenant list paths and were suppressed on prior DPP tags.
  - code: AvoidAdditionalProperties
    from: dataprotection.json
    where:
      - $.definitions.InnerError.properties.additionalInfo
      - $.definitions.UserFacingError.properties.properties
    reason: Pre-existing DPP error contract, unchanged by cross-tenant restore. These are open key/value maps that surface arbitrary provider error detail; re-emitted only because this is a new preview version.
  - code: AvoidAdditionalProperties
    from: dataprotection.json
    where:
      - $.definitions.JobExtendedInfo.properties.additionalDetails
      - $.definitions.JobSubTask.properties.additionalDetails
    reason: Pre-existing DPP job model, unchanged by cross-tenant restore. additionalDetails is an open key/value map carrying free-form job diagnostic details; re-emitted only because this is a new preview version.
  - code: AvoidAdditionalProperties
    from: dataprotection.json
    where:
      - $.definitions.KubernetesClusterRestoreCriteria.properties.namespaceMappings
      - $.definitions.KubernetesClusterVaultTierRestoreCriteria.properties.namespaceMappings
      - $.definitions.ResourceListSelectionCriteria.properties.resourceNameOverrides
    reason: Pre-existing DPP restore-criteria models, unchanged by cross-tenant restore. These are user-supplied source-to-target maps whose keys are caller-defined and cannot be enumerated in the contract; re-emitted only because this is a new preview version.
```

### Tag: package-2026-07-01

These settings apply only when `--tag=package-2026-07-01` is specified on the command line.

```yaml $(tag) == 'package-2026-07-01'
input-file:
  - stable/2026-07-01/dataprotection.json
suppressions:
  - code: AvoidAdditionalProperties
    from: dataprotection.json
    reason: There are objects that need a generic key-value pair in contract.
```

### Tag: package-2026-06-01

These settings apply only when `--tag=package-2026-06-01` is specified on the command line.

```yaml $(tag) == 'package-2026-06-01'
input-file:
  - stable/2026-06-01/dataprotection.json
suppressions:
  - code: AvoidAdditionalProperties
    from: dataprotection.json
    reason: There are objects that need a generic key-value pair in contract.
```

### Tag: package-2026-04-01-preview

These settings apply only when `--tag=package-2026-04-01-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-04-01-preview'
input-file:
  - preview/2026-04-01-preview/dataprotection.json
```

### Tag: package-2026-03-01

These settings apply only when `--tag=package-2026-03-01` is specified on the command line.

```yaml $(tag) == 'package-2026-03-01'
input-file:
  - stable/2026-03-01/dataprotection.json
```

### Tag: package-2025-09-01

These settings apply only when `--tag=package-2025-09-01` is specified on the command line.

```yaml $(tag) == 'package-2025-09-01'
input-file:
  - stable/2025-09-01/dataprotection.json
```

### Tag: package-2025-07-01

These settings apply only when `--tag=package-2025-07-01` is specified on the command line.

```yaml $(tag) == 'package-2025-07-01'
input-file:
  - stable/2025-07-01/dataprotection.json
```

### Tag: package-2025-02-01

These settings apply only when `--tag=package-2025-02-01` is specified on the command line.

```yaml $(tag) == 'package-2025-02-01'
input-file:
  - stable/2025-02-01/dataprotection.json
```

### Tag: package-2025-01

These settings apply only when `--tag=package-2025-01` is specified on the command line.

```yaml $(tag) == 'package-2025-01'
input-file:
  - stable/2025-01-01/dataprotection.json
```

### Tag: package-2024-04

These settings apply only when `--tag=package-2024-04` is specified on the command line.

```yaml $(tag) == 'package-2024-04'
input-file:
  - stable/2024-04-01/dataprotection.json
```

### Tag: package-preview-2024-02

These settings apply only when `--tag=package-preview-2024-02` is specified on the command line.

```yaml $(tag) == 'package-preview-2024-02'
input-file:
  - preview/2024-02-01-preview/dataprotection.json
suppressions:
  - code: AvoidAdditionalProperties
    from: dataprotection.json
    reason: There are objects that need a generic key-value pair in contract.
  - code: GetCollectionOnlyHasValueAndNextLink
    from: dataprotection.json
    reason: Seems like a tool bug, as the flagged contract satisfies the given condition.
```

### Tag: package-2024-03

These settings apply only when `--tag=package-2024-03` is specified on the command line.

```yaml $(tag) == 'package-2024-03'
input-file:
  - stable/2024-03-01/dataprotection.json
```

### Tag: package-2023-12

These settings apply only when `--tag=package-2023-12` is specified on the command line.

```yaml $(tag) == 'package-2023-12'
input-file:
  - stable/2023-12-01/dataprotection.json
```

### Tag: package-2023-11

These settings apply only when `--tag=package-2023-11` is specified on the command line.

```yaml $(tag) == 'package-2023-11'
input-file:
  - stable/2023-11-01/dataprotection.json
```

### Tag: package-preview-2023-08

These settings apply only when `--tag=package-preview-2023-08` is specified on the command line.

```yaml $(tag) == 'package-preview-2023-08'
input-file:
  - preview/2023-08-01-preview/dataprotection.json
```

### Tag: package-preview-2023-06

These settings apply only when `--tag=package-preview-2023-06` is specified on the command line.

```yaml $(tag) == 'package-preview-2023-06'
input-file:
  - preview/2023-06-01-preview/dataprotection.json
```

### Tag: package-2023-05

These settings apply only when `--tag=package-2023-05` is specified on the command line.

```yaml $(tag) == 'package-2023-05'
input-file:
  - stable/2023-05-01/dataprotection.json
```

### Tag: package-preview-2023-04

These settings apply only when `--tag=package-preview-2023-04` is specified on the command line.

```yaml $(tag) == 'package-preview-2023-04'
input-file:
  - preview/2023-04-01-preview/dataprotection.json
```

### Tag: package-2023-01

These settings apply only when `--tag=package-2023-01` is specified on the command line.

```yaml $(tag) == 'package-2023-01'
input-file:
  - stable/2023-01-01/dataprotection.json
```

### Tag: package-2022-12

These settings apply only when `--tag=package-2022-12` is specified on the command line.

```yaml $(tag) == 'package-2022-12'
input-file:
  - stable/2022-12-01/dataprotection.json
```

### Tag: package-preview-2022-11

These settings apply only when `--tag=package-preview-2022-11` is specified on the command line.

```yaml $(tag) == 'package-preview-2022-11'
input-file:
  - preview/2022-11-01-preview/dataprotection.json
```

### Tag: package-2022-10-preview

These settings apply only when `--tag=package-2022-10-preview` is specified on the command line.

```yaml $(tag) == 'package-2022-10-preview'
input-file:
  - preview/2022-10-01-preview/dataprotection.json
```

### Tag: package-preview-2022-09

These settings apply only when `--tag=package-preview-2022-09` is specified on the command line.

```yaml $(tag) == 'package-preview-2022-09'
input-file:
  - preview/2022-09-01-preview/dataprotection.json
```

### Tag: package-2022-05

These settings apply only when `--tag=package-2022-05` is specified on the command line.

```yaml $(tag) == 'package-2022-05'
input-file:
  - stable/2022-05-01/dataprotection.json
```

### Tag: package-2022-04

These settings apply only when `--tag=package-2022-04` is specified on the command line.

```yaml $(tag) == 'package-2022-04'
input-file:
  - stable/2022-04-01/dataprotection.json
```

### Tag: package-preview-2022-03

These settings apply only when `--tag=package-preview-2022-03` is specified on the command line.

```yaml $(tag) == 'package-preview-2022-03'
input-file:
  - preview/2022-03-31-preview/dataprotection.json
```

### Tag: package-preview-2022-02

These settings apply only when `--tag=package-preview-2022-02` is specified on the command line.

```yaml $(tag) == 'package-preview-2022-02'
input-file:
  - preview/2022-02-01-preview/dataprotection.json
```

### Tag: package-2022-01

These settings apply only when `--tag=package-2022-01` is specified on the command line.

```yaml $(tag) == 'package-2022-01'
input-file:
  - stable/2022-01-01/dataprotection.json
```

### Tag: package-2021-10-preview

These settings apply only when `--tag=package-2021-10-preview` is specified on the command line.

```yaml $(tag) == 'package-2021-10-preview'
input-file:
  - preview/2021-10-01-preview/dataprotection.json
```

### Tag: package-2021-07

These settings apply only when `--tag=package-2021-07` is specified on the command line.

```yaml $(tag) == 'package-2021-07'
input-file:
  - stable/2021-07-01/dataprotection.json
```

### Tag: package-2021-01

These settings apply only when `--tag=package-2021-01` is specified on the command line.

```yaml $(tag) == 'package-2021-01'
input-file:
  - stable/2021-01-01/dataprotection.json
```

### Tag: package-2021-02-preview

These settings apply only when `--tag=package-2021-02-preview` is specified on the command line.

```yaml $(tag) == 'package-2021-02-preview'
input-file:
  - preview/2021-02-01-preview/dataprotection.json
```

### Tag: package-2021-06-preview

These settings apply only when `--tag=package-2021-06-preview` is specified on the command line.

```yaml $(tag) == 'package-2021-06-preview'
input-file:
  - preview/2021-06-01-preview/dataprotection.json
```

### Tag: package-2021-12-preview

These settings apply only when `--tag=package-2021-12-preview` is specified on the command line.

```yaml $(tag) == 'package-2021-12-preview'
input-file:
  - preview/2021-12-01-preview/dataprotection.json
```

### Tag: package-2022-03

These settings apply only when `--tag=package-2022-03` is specified on the command line.

```yaml $(tag) == 'package-2022-03'
input-file:
  - stable/2022-03-01/dataprotection.json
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
  - repo: azure-sdk-for-go
  - repo: azure-sdk-for-js
  - repo: azure-sdk-for-node
  - repo: azure-sdk-for-ruby
    after_scripts:
      - bundle install && rake arm:regen_all_profiles['azure_mgmt_data_protection']
  - repo: azure-powershell
```

## Python

See configuration in [readme.python.md](./readme.python.md)

## Go

See configuration in [readme.go.md](./readme.go.md)

## Java

See configuration in [readme.java.md](./readme.java.md)

## Suppression

```yaml
directive:
  - suppress: ParametersInPost
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.DataProtection/locations/{location}/fetchSecondaryRecoveryPoints"].post
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.DataProtection/locations/{location}/fetchCrossRegionRestoreJobs"].post
```
