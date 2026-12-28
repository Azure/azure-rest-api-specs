# ManagedNetworkFabric

> see https://aka.ms/autorest

This is the AutoRest configuration file for Managed Network Fabric.

## Getting Started

To build the SDKs for My API, simply install AutoRest via `npm` (`npm install -g autorest`) and then run:

> `autorest readme.md`

To see additional help and options, run:

> `autorest --help`

For other options on installation see [Installing AutoRest](https://aka.ms/autorest/install) on the AutoRest github page.

---

## Configuration

### Basic Information

These are the global settings for the Managed Network Fabric.

```yaml
openapi-type: arm
openapi-subtype: rpaas
tag: package-2025-07-15
```

### Tag: package-2026-07-15-preview

These settings apply only when `--tag=package-2026-07-15-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-07-15-preview'
input-file:
  - preview/2026-07-15-preview/managednetworkfabric.json
suppressions:
  - code: ArmResourcePropertiesBag
    reason: >-
      InternetGateway.properties.type is an existing GatewayType field in the
      published 2025-07-15 stable API. The InternetGateway and
      InternetGatewayProperties definitions are unchanged in this preview.
      Although properties.type repeats the ARM envelope property name, removing
      or renaming it would introduce an additional breaking change for clients
      adopting this version. Retained to preserve the published contract.
    from: managednetworkfabric.json
    where: $.definitions["InternetGateway"]
  - code: ArmResourcePropertiesBag
    from: managednetworkfabric.json
    reason: >-
      NetworkFabricSku.properties.type is an existing read-only FabricSkuType
      field in the published 2025-07-15 stable API. The NetworkFabricSku and
      NetworkFabricSkuProperties definitions are unchanged in this preview.
      Although properties.type repeats the ARM envelope property name, removing
      or renaming it would change the published response contract and client
      models. Retained to preserve the published contract.
    where: $.definitions["NetworkFabricSku"]
  - code: AvoidAdditionalProperties
    where: $.definitions.DeviceCommand.properties.validationRules
    reason: validationRules is intentionally a free-form JSON object so callers can define their own arbitrary validation rules to evaluate device command output.
  - code: PatchBodyParametersSchema
    from: managednetworkfabric.json
    # Positional index: PatchBodyParametersSchema reports at the path/operation location, not at a
    # definition, so a $.definitions.<Model> anchor does not match. Verified correct against
    # preview/2026-07-15-preview/managednetworkfabric.json. Re-verify this index if a path
    # parameter is added, removed or reordered on this PATCH - a stale index silently
    # un-scopes the suppression or lands on an unrelated parameter.
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.ManagedNetworkFabric/fabrics/{fabricName}"].patch.parameters[4].schema.properties.properties
    reason: The PATCH body and its properties object are fully optional. The only required member anywhere beneath it is url on ControllerEndpoint (properties.controllerManagedConfig.endpoints[].url), which the rule reports transitively. An endpoint array entry with no URL cannot be acted on, so url is required on the array item rather than on the PATCH body itself; making it optional would let callers submit endpoint entries the service must reject at runtime.

```

#### Fabric migration from 2026-01-15-preview

The July preview intentionally replaces the required `properties.managementMode`
field with required resource-envelope `kind`. This is a preview contract
transition, not preservation of the January request shape.

| January `properties.managementMode` | July `kind` |
| --- | --- |
| `managed` | `PlatformManaged` |
| `unmanaged` | `UserManaged` |

The RP automatically projects existing Fabric state into `kind`; this transition
does not require recreating existing Fabrics. Clients using `2026-07-15-preview`
must send top-level `kind` in create-or-replace (PUT) requests instead of
`properties.managementMode`. For existing Fabrics, use the projected `kind`
returned by GET and do not change it. `kind` is immutable and is not a PATCH field.
`ControllerManaged` is a new mode selected explicitly when creating a Fabric.

The required-envelope-`kind` rule exception and public preview-transition approval
remain to be confirmed. The suppression is not evidence of approval.

### Tag: package-2026-01-15-preview

These settings apply only when `--tag=package-2026-01-15-preview` is specified on the command line.

```yaml $(tag) == 'package-2026-01-15-preview'
input-file:
  - preview/2026-01-15-preview/managednetworkfabric.json
suppressions:
  - code: ArmResourcePropertiesBag
    reason: >-
      InternetGateway.properties.type is an existing GatewayType field in the
      published 2025-07-15 stable API. The InternetGateway and
      InternetGatewayProperties definitions are unchanged in this preview.
      Although properties.type repeats the ARM envelope property name, removing
      or renaming it would introduce an additional breaking change for clients
      adopting this version. Retained to preserve the published contract.
    from: managednetworkfabric.json
    where: $.definitions["InternetGateway"]
  - code: ArmResourcePropertiesBag
    from: managednetworkfabric.json
    reason: >-
      NetworkFabricSku.properties.type is an existing read-only FabricSkuType
      field in the published 2025-07-15 stable API. The NetworkFabricSku and
      NetworkFabricSkuProperties definitions are unchanged in this preview.
      Although properties.type repeats the ARM envelope property name, removing
      or renaming it would change the published response contract and client
      models. Retained to preserve the published contract.
    where: $.definitions["NetworkFabricSku"]
```

### Tag: package-2025-07-15

These settings apply only when `--tag=package-2025-07-15` is specified on the command line.

```yaml $(tag) == 'package-2025-07-15'
input-file:
  - stable/2025-07-15/managednetworkfabric.json
suppressions:
  - code: ArmResourcePropertiesBag
    reason: Suppressing errors to conform to the existing published API
    from: managednetworkfabric.json
    where: $.definitions["InternetGateway"]
  - code: ArmResourcePropertiesBag
    from: managednetworkfabric.json
    reason: Suppressing errors to conform to the existing published API
    where: $.definitions["NetworkFabricSku"]
```

### Tag: package-2024-06-15-preview

These settings apply only when `--tag=package-2024-06-15-preview` is specified on the command line.

```yaml $(tag) == 'package-2024-06-15-preview'
input-file:
  - preview/2024-06-15-preview/managednetworkfabric.json
suppressions:
  - code: ArmResourcePropertiesBag
    reason: Suppressing errors to conform to the existing published API
    from: managednetworkfabric.json
    where: $.definitions["InternetGateway"]
  - code: ArmResourcePropertiesBag
    from: managednetworkfabric.json
    reason: Suppressing errors to conform to the existing published API
    where: $.definitions["NetworkFabricSku"]
```

### Tag: package-2024-02-15-preview

These settings apply only when `--tag=package-2024-02-15-preview` is specified on the command line.

```yaml $(tag) == 'package-2024-02-15-preview'
input-file:
  - preview/2024-02-15-preview/managednetworkfabric.json
suppressions:
  - code: ArmResourcePropertiesBag
    reason: Suppressing errors to conform to the existing published API
    from: managednetworkfabric.json
    where: $.definitions["InternetGateway"]
  - code: ArmResourcePropertiesBag
    from: managednetworkfabric.json
    reason: Suppressing errors to conform to the existing published API
    where: $.definitions["NetworkFabricSku"]
```

### Tag: package-2023-06-15

These settings apply only when `--tag=package-2023-06-15` is specified on the command line.

```yaml $(tag) == 'package-2023-06-15'
input-file:
  - stable/2023-06-15/AccessControlLists.json
  - stable/2023-06-15/InternetGateways.json
  - stable/2023-06-15/InternetGatewayRules.json
  - stable/2023-06-15/IpCommunities.json
  - stable/2023-06-15/IpExtendedCommunities.json
  - stable/2023-06-15/IpPrefixes.json
  - stable/2023-06-15/L2IsolationDomains.json
  - stable/2023-06-15/L3IsolationDomains.json
  - stable/2023-06-15/NeighborGroups.json
  - stable/2023-06-15/NetworkDeviceSkus.json
  - stable/2023-06-15/NetworkDevices.json
  - stable/2023-06-15/NetworkFabricControllers.json
  - stable/2023-06-15/NetworkFabricSkus.json
  - stable/2023-06-15/NetworkFabrics.json
  - stable/2023-06-15/NetworkPacketBrokers.json
  - stable/2023-06-15/NetworkRacks.json
  - stable/2023-06-15/NetworkTapRules.json
  - stable/2023-06-15/NetworkTaps.json
  - stable/2023-06-15/Operations.json
  - stable/2023-06-15/RoutePolicies.json
  - stable/2023-06-15/common.json
```

### Tag: package-2023-02-01-preview

These settings apply only when `--tag=package-2023-02-01-preview` is specified on the command line.

```yaml $(tag) == 'package-2023-02-01-preview'
input-file:
  - preview/2023-02-01-preview/AccessControlLists.json
  - preview/2023-02-01-preview/IpCommunities.json
  - preview/2023-02-01-preview/IpExtendedCommunities.json
  - preview/2023-02-01-preview/IpPrefixes.json
  - preview/2023-02-01-preview/L2IsolationDomains.json
  - preview/2023-02-01-preview/L3IsolationDomains.json
  - preview/2023-02-01-preview/NetworkDeviceSkus.json
  - preview/2023-02-01-preview/NetworkDevices.json
  - preview/2023-02-01-preview/NetworkFabricControllers.json
  - preview/2023-02-01-preview/NetworkFabricSkus.json
  - preview/2023-02-01-preview/NetworkFabrics.json
  - preview/2023-02-01-preview/NetworkRackSkus.json
  - preview/2023-02-01-preview/NetworkRacks.json
  - preview/2023-02-01-preview/Operations.json
  - preview/2023-02-01-preview/RoutePolicies.json
  - preview/2023-02-01-preview/common.json
```

---

# Code Generation

## Swagger to SDK

This section describes what SDK should be generated by the automatic system.
This is not used by Autorest itself.

```yaml $(swagger-to-sdk)
swagger-to-sdk:
  - repo: azure-sdk-for-go-track2
  - repo: azure-sdk-for-java
  - repo: azure-sdk-for-js
  - repo: azure-sdk-for-ruby
    after_scripts:
      - bundle install && rake arm:regen_all_profiles['azure_mgmt_managednetworkfabric']
```

## Go

See configuration in [readme.go.md](./readme.go.md)

## Python

See configuration in [readme.python.md](./readme.python.md)

## Ruby

See configuration in [readme.ruby.md](./readme.ruby.md)

## TypeScript

See configuration in [readme.typescript.md](./readme.typescript.md)

## CSharp

See configuration in [readme.csharp.md](./readme.csharp.md)
