# Resource

> see https://aka.ms/autorest
> This is the AutoRest configuration file for microsoftphysicalnetwork.

## Getting Started

To build the SDKs for My API, simply install AutoRest via `npm` (`npm install -g autorest`) and then run:

> `autorest readme.md`

To see additional help and options, run:

> `autorest --help`

For other options on installation see [Installing AutoRest](https://aka.ms/autorest/install) on the AutoRest github page.

---

## Configuration

### Basic Information

These are the global settings for the Resource API.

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

LintDiff findings on the subscription-scoped DeletedResourceGroups surface are
suppressed below to keep the spec at parity with its ARM-reviewed design. The
`PostResponseCodes` suppression preserves the exact response shapes of the
already-shipped `Microsoft.Resources/SoftDelete` OpenAPI baseline (top-level
deletedResources ops) and of the ARM-reviewed DeletedResourceGroups design
(deletedResourceGroups ops added in 2026-10-01-preview). The
`GuidUsage` suppression covers the intentional consequences of modeling deleted
resource groups as a subscription-scoped resource keyed by the ARM-assigned GUID,
each explained in its own `reason` below.

```yaml
directive:
  - suppress: PostResponseCodes
    from: openapi.json
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Resources/deletedResources/{deletedResourceId}/purge"].post
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Resources/deletedResources/{deletedResourceId}/undelete"].post
      - $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}/purge"].post
      - $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}/undelete"].post
      - $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}/deletedResources/{deletedResourceId}/purge"].post
    reason: >-
      The purge and undelete POST operations preserve the exact response shapes of
      their approved contracts: the top-level deletedResources purge/undelete match
      the already-shipped OpenAPI baseline (Microsoft.Resources/SoftDelete), and the
      deletedResourceGroups purge/undelete added in 2026-10-01-preview match the
      ARM-reviewed DeletedResourceGroups design. Purge returns a body-less 200 and
      undelete is a 202-only long-running operation. LintDiff PostResponseCodes
      prefers a 204 for the body-less success and a 200/204 companion for the async
      return, but adding those would diverge from the response contracts already
      released to customers and blessed in api-review; the impl-accurate response
      codes are deferred to a future api-version.
```

```yaml $(tag) == 'package-softdelete-2026-10'
directive:
  - suppress: GuidUsage
    from: openapi.json
    where:
      - $.definitions["Azure.Core.uuid"].format
      - $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}"].*.parameters[*].format
      - $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}/undelete"].*.parameters[*].format
      - $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}/purge"].*.parameters[*].format
      - $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}/deletedResources"].*.parameters[*].format
      - $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}/deletedResources/{deletedResourceId}"].*.parameters[*].format
      - $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}/deletedResources/{deletedResourceId}/purge"].*.parameters[*].format
    reason: >-
      Applies only to the deletedResourceGroupId identifier (the
      DeletedResourceGroupProperties.deletedResourceGroupId property via the shared
      Azure.Core.uuid definition, and the deletedResourceGroupId path parameters).
      It is the immutable GUID that ARM assigns to each soft-deleted resource group
      instance and is the key of the tracking resource in the ARM-reviewed design,
      not a customer-supplied name.
```
