# Windows 365

> see https://aka.ms/autorest

This is the AutoRest configuration file for the Windows 365 resource provider.

## Getting Started

To build the SDKs, install AutoRest via `npm` (`npm install -g autorest`) and run:

> `autorest readme.md`

For additional help and options, run:

> `autorest --help`

---

## Configuration

### Basic Information

```yaml
openapi-type: arm
openapi-subtype: rpaas
tag: package-2026-11-01-preview
```

### Tag: package-2026-11-01-preview

These settings apply only when `--tag=package-2026-11-01-preview` is specified.

```yaml $(tag) == 'package-2026-11-01-preview'
input-file:
  - preview/2026-11-01-preview/windows365.json
```

## Service connector identity mappings

Starting with `2026-11-01-preview`, service connectors support multiple user-assigned
managed identities, with or without a system-assigned managed identity.

The optional `properties.targetResourceIdentityMappings` array associates target
resources with managed identities. Each entry requires a `targetResourceId` and
a `principalId`. Existing user-assigned identities can be assigned to the connector
and mapped using their known principal IDs in the same PUT request, including when
creating the connector. For a system-assigned identity, create or enable the identity
first, then configure mappings after its principal ID is available.

The service validates that each principal belongs to one of the connector's
assigned managed identities. Each target resource can appear only once, but the
same principal can be used for multiple target resources.

Mappings can be supplied through PUT or PATCH and are returned by GET and list
operations. When PATCH includes the array, it replaces the entire mapping list.
An empty array clears all mappings; omitting the array leaves existing mappings
unchanged.

---

# Code Generation

## Swagger to SDK

```yaml $(swagger-to-sdk)
swagger-to-sdk:
  - repo: azure-resource-manager-schemas
  - repo: azure-cli-extensions
```
