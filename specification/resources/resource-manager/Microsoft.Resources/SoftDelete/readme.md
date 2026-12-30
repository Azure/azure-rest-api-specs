# SoftDelete

> see https://aka.ms/autorest
> This is the AutoRest configuration file for SoftDelete (Microsoft.Resources).

## Getting Started

To build the SDKs for SoftDelete, simply install AutoRest via `npm` (`npm install -g autorest`) and then run:

> `autorest readme.md`

To see additional help and options, run:

> `autorest --help`

For other options on installation see [Installing AutoRest](https://aka.ms/autorest/install) on the AutoRest github page.

---

## Configuration

### Basic Information

These are the global settings for the SoftDelete API.

```yaml
openapi-type: arm
openapi-subtype: providerHub
tag: package-softdelete-2025-03
title: SoftDelete
```

### Tag: package-softdelete-2024-10

These settings apply only when `--tag=package-softdelete-2024-10` is specified on the command line.

```yaml $(tag) == 'package-softdelete-2024-10'
input-file:
  - preview/2024-10-01-preview/openapi.json
```

### Tag: package-softdelete-2025-03

These settings apply only when `--tag=package-softdelete-2025-03` is specified on the command line.

```yaml $(tag) == 'package-softdelete-2025-03'
input-file:
  - stable/2025-03-01/openapi.json
```

### Tag: package-softdelete-2026-10

These settings apply only when `--tag=package-softdelete-2026-10` is specified on the command line.

```yaml $(tag) == 'package-softdelete-2026-10'
input-file:
  - preview/2026-10-01-preview/openapi.json
```

### Suppression

The `PostResponseCodes` LintDiff rule is suppressed below for the three purge
operations (deleted resource, deleted resource group, and deleted resource
within a deleted resource group), which model ARM's actual 200/202/204
behavior in all api-versions. The `ResourceNameRestriction` rule is suppressed
for the deleteOptions extension resource, whose `resourceName` is the name of
the target resource owned by another resource provider.

```yaml
directive:
  - suppress: PostResponseCodes
    from: openapi.json
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Resources/deletedResources/{deletedResourceId}/purge"].post
      - $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}/purge"].post
      - $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}/deletedResources/{deletedResourceId}/purge"].post
    reason: >-
      Purge returns 200 (completed synchronously), 202 with Location/Retry-After
      (accepted, long-running) or 204 (nothing to purge), matching ARM's
      implementation; the same contract is applied to all api-versions. LintDiff
      PostResponseCodes only allows {202, 200, default} or {202, 204, default}
      for a long-running POST, so it is suppressed for these operations.
  - suppress: ResourceNameRestriction
    from: openapi.json
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/{resourceProviderNamespace}/{resourceType}/{resourceName}/providers/Microsoft.Resources/deleteOptions/default"]
    reason: >-
      resourceName is the name of the target resource that the delete options
      extension resource is attached to. Its naming rules are owned by that
      resource's provider, so no single pattern applies.
```
