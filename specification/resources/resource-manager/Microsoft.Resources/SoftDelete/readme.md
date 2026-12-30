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
`PostResponseCodes` suppression covers purge, which models ARM's actual
200/202/204 behavior in all api-versions, and undelete, which keeps its shipped
202-only long-running shape.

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
      Purge returns 200 (completed synchronously), 202 with Location/Retry-After
      (accepted, long-running) or 204 (nothing to purge), matching ARM's
      implementation; the same contract is applied to all api-versions. Undelete is
      a 202-only long-running operation, matching the shipped contract. LintDiff
      PostResponseCodes does not allow 200 and 202 together on a POST, or a
      202-only POST, so it is suppressed for these operations.
```
