# Carbon

> see https://aka.ms/autorest

This is the AutoRest configuration file for Carbon.

---

## Getting Started

To build the SDK for Carbon, simply [Install AutoRest](https://aka.ms/autorest/install) and in this folder, run:

> `autorest readme.md`

To see additional help and options, run:

> `autorest --help`

---

## Configuration

### Basic Information

These are the global settings for the Carbon Optimization API.

```yaml
title: CarbonOptimizationClient
openapi-type: arm
openapi-subtype: rpaas
tag: package-2026-10-01-preview
```

### Tag: package-2025-04-01

These settings apply only when `--tag=package-2025-04-01` is specified on the command line.

```yaml $(tag) == 'package-2025-04-01'
input-file:
  - stable/2025-04-01/main.json
```

### Tag: package-2026-10-01-preview

These settings apply only when `--tag=package-2026-10-01-preview` is specified on the command line.

``` yaml $(tag) == 'package-2026-10-01-preview'
input-file:
  - preview/2026-10-01-preview/main.json
suppressions:
  - code: XMSSecretInResponse
    reason: skipToken is a pagination cursor token, not a secret credential.
    from: main.json
    where: $.definitions.BillingAccountItemDetailsReportQueryFilter.properties.skipToken
  - code: XMSSecretInResponse
    reason: skipToken is a pagination cursor token, not a secret credential.
    from: main.json
    where: $.definitions.CarbonEmissionDataListResult.properties.skipToken
  - code: XMSSecretInResponse
    reason: skipToken is a pagination cursor token, not a secret credential.
    from: main.json
    where: $.definitions.ItemDetailsQueryFilter.properties.skipToken
```

### Tag: package-2026-05-01-preview

These settings apply only when `--tag=package-2026-05-01-preview` is specified on the command line.

``` yaml $(tag) == 'package-2026-05-01-preview'
input-file:
  - preview/2026-05-01-preview/main.json
suppressions:
  - code: XMSSecretInResponse
    reason: skipToken is a pagination cursor token, not a secret credential.
    from: main.json
    where: $.definitions.BillingAccountItemDetailsReportQueryFilter.properties.skipToken
  - code: XMSSecretInResponse
    reason: skipToken is a pagination cursor token, not a secret credential.
    from: main.json
    where: $.definitions.CarbonEmissionDataListResult.properties.skipToken
  - code: XMSSecretInResponse
    reason: skipToken is a pagination cursor token, not a secret credential.
    from: main.json
    where: $.definitions.ItemDetailsQueryFilter.properties.skipToken
```

