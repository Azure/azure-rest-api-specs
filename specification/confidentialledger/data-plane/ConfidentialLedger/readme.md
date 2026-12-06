# Confidential Ledger

> see https://aka.ms/autorest

This is the AutoRest configuration file for Confidential Ledger.

Confidential Ledger provides SDKs for the following languages:

- [Python](https://github.com/Azure/azure-sdk-for-python/tree/main/sdk/confidentialledger/azure-confidentialledger/azure/confidentialledger)
- [Javascript/Typescript](https://github.com/Azure/azure-sdk-for-js/blob/main/sdk/confidentialledger/confidential-ledger-rest/swagger/README.md)
- [Java](https://github.com/Azure/azure-sdk-for-java/blob/main/sdk/confidentialledger/azure-security-confidentialledger/swagger/README.md)
- [C#](https://github.com/Azure/azure-sdk-for-net/blob/main/sdk/confidentialledger/Azure.Security.ConfidentialLedger/src/autorest.md)

## Configuration

### Basic Information

This is a TypeSpec project so we only want the readme for the default tag and point to the outputted swagger file.
This is used for some tools such as doc generation and swagger apiview generation it isn't used for SDK code gen as we
use the native TypeSpec code generation configured in the tspconfig.yaml file.

```yaml
openapi-type: data-plane
tag: package-2027-02-01-preview
```

### Tag: package-2022-05-13-ledger

These settings apply only when `--tag=package-2022-05-13-ledger` is specified on the command line.

```yaml $(tag) == 'package-2022-05-13-ledger'
input-file:
  - stable/2022-05-13/confidentialledger.json
directive:
  - suppress: HostParametersValidation
    reason: Existing API, change would potentially be breaking.
```

### Tag: package-2026-02-23

These settings apply only when `--tag=package-2026-02-23` is specified on the command line.

```yaml $(tag) == 'package-2026-02-23'
input-file:
  - stable/2026-02-23/confidentialledger.json
directive:
  - suppress: HostParametersValidation
    reason: Existing API, change would potentially be breaking.
```

### Tag: package-2027-02-01-preview

These settings apply only when `--tag=package-2027-02-01-preview` is specified on the command line.

```yaml $(tag) == 'package-2027-02-01-preview'
input-file:
  - preview/2027-02-01-preview/confidentialledger.json
directive:
  - suppress: HostParametersValidation
    reason: Existing API, change would potentially be breaking.
```

### Tag: package-2026-07-31-preview

These settings apply only when `--tag=package-2026-07-31-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-07-31-preview'
input-file:
  - preview/2026-07-31-preview/confidentialledger.json
directive:
  - suppress: HostParametersValidation
    reason: Existing API, change would potentially be breaking.
```

### Tag: package-2024-12-09-preview

These settings apply only when `--tag=package-2024-12-09-preview` is specified on the command line.

```yaml $(tag) == 'package-2024-12-09-preview'
input-file:
  - preview/2024-12-09-preview/confidentialledger.json
directive:
  - suppress: HostParametersValidation
    reason: Existing API, change would potentially be breaking.
```
