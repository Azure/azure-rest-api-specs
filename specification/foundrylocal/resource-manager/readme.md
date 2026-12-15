# foundrylocal

> see https://aka.ms/autorest

This is the AutoRest configuration file for foundrylocal.

## Getting Started

To build the SDKs for FoundryLocal, simply install AutoRest via `npm` (`npm install -g autorest`) and then run:

> `autorest readme.md`

To see additional help and options, run:

> `autorest --help`

For other options on installation see [Installing AutoRest](https://aka.ms/autorest/install) on the AutoRest github page.

---

## Configuration

### Basic Information

These are the global settings for the foundrylocal.

```yaml
openapi-type: arm
openapi-subtype: rpaas
tag: package-2026-12-01-preview
```

### Suppression

```yaml
directive:
  - suppress: AvoidAdditionalProperties
    from: openapi.json
    where: $.definitions.ModelDeploymentProperties.properties.nodeSelector
    reason: >-
      Kubernetes node selector key-value pairs (defined by cluster
      admin). Pure pass-through; RP performs no validation.
  - suppress: AvoidAdditionalProperties
    from: openapi.json
    where: $.definitions.ModelDeploymentUpdateProperties.properties.nodeSelector
    reason: >-
      Kubernetes node selector key-value pairs (defined by cluster
      admin). Pure pass-through; RP performs no validation.
  - suppress: PatchBodyParametersSchema
    from: openapi.json
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.FoundryLocal/modelsServices/{modelsServiceName}/modelDeployments/{modelDeploymentName}"].patch.parameters[5].schema.properties.properties
    reason: >-
      `model` is a discriminated union and can be updated. Its discriminator
      `kind` is required only when `model` is included in the PATCH body.
```

### Tag: package-2026-12-01-preview

These settings apply only when `--tag=package-2026-12-01-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-12-01-preview'
input-file:
  - Microsoft.FoundryLocal/foundrylocal/preview/2026-12-01-preview/openapi.json
```
