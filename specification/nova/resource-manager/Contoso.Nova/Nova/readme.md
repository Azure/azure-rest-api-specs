# Contoso.Nova

> see https://aka.ms/autorest

This is the AutoRest configuration file for Nova service.

## Getting Started

To build the SDKs for My API, simply install AutoRest via `npm` (`npm install -g autorest`) and then run:

> `autorest readme.md`

To see additional help and options, run:

> `autorest --help`

For other options on installation see [Installing AutoRest](https://github.com/Azure/autorest/blob/main/docs/install/readme.md) on the AutoRest github page.

---

## Configuration

### Basic Information

These are the global settings for the Nova service.


```yaml
openapi-type: arm
openapi-subtype: rpaas
tag: package-2026-12-03-preview

```


```yaml
modelerfour:
  flatten-models: false

```

### Tag: package-2026-12-03-preview

These settings apply only when `--tag=package-2026-12-03-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-12-03-preview'
input-file:
  - preview/2026-12-03-preview/openapi.json
```

