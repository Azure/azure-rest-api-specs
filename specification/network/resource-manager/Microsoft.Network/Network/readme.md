# Network

> see https://aka.ms/autorest

This is the AutoRest configuration file for Network.

---

## Note: VMSS fixed `2018-10-01` captured-schema exception

The VMSS network APIs emitted in `vmssNetworkConfiguration.json` and `vmssPublicIpAddress.json` are an **intentional, long-standing exception** to the "same-version stable API surface must not change" (captured-schema) rule. Although these feature files are emitted into each current Network version directory, the operations retain the fixed `2018-10-01` api-version while returning the **latest** `NetworkInterface` and `PublicIPAddress` types. Consequently, additive changes to the shared `Common` types (e.g., new properties such as `firstPartyServiceTagId`) ripple into the fixed `2018-10-01` VMSS contract **by design**, and BreakingChange/versioning tooling may flag them (e.g., OAD rule [`1041 AddedPropertyInResponse`](https://github.com/Azure/openapi-diff/blob/main/docs/rules/1041.md)). This is expected and has already been signed off for SDKs, PowerShell, CLI, and Terraform. Do not "fix" this by scoping the property out of `2018-10-01`.

Precedent (the latest network types have long been captured under `2018-10-01`):

- [`stable/2025-01-01/vmssNetworkInterface.json` (L6)](https://github.com/Azure/azure-rest-api-specs/blob/main/specification/network/resource-manager/Microsoft.Network/Network/stable/2025-01-01/vmssNetworkInterface.json#L6)
- [`stable/2024-10-01/vmssNetworkInterface.json` (L6)](https://github.com/Azure/azure-rest-api-specs/blob/main/specification/network/resource-manager/Microsoft.Network/Network/stable/2024-10-01/vmssNetworkInterface.json#L6)
- The same `2018-10-01` spec was similarly updated during the `2025-07-01` TypeSpec network version update in [PR #42717](https://github.com/Azure/azure-rest-api-specs/pull/42717).
- Full history of previously checked-in changes to these types: [VMSS network schema changes 2019-07-01 to 2025-01-01](https://github.com/markcowl/azure-rest-api-specs/blob/markcowl/vmss-network-schema-change-report/specification/network/resource-manager/Microsoft.Network/Network/Vmss/vmss-network-api-schema-changes-2019-07-01-to-2025-01-01.md).

---

## Getting Started

To build the SDK for Network, simply [Install AutoRest](https://aka.ms/autorest/install) and in this folder, run:

> `autorest`

To see additional help and options, run:

> `autorest --help`

---

## Configuration

### Basic Information

These are the global settings for the Network API.

```yaml
title: NetworkManagementClient
description: Network Client
openapi-type: arm
tag: package-2026-09-01
```
### Tag: package-2026-09-01

These settings apply only when `--tag=package-2026-09-01` is specified on the command line.

```yaml $(tag) == 'package-2026-09-01'
input-file:
  - stable/2026-09-01/applicationGateway.json
  - stable/2026-09-01/authenticationPolicy.json
  - stable/2026-09-01/azureWebCategory.json
  - stable/2026-09-01/common.json
  - stable/2026-09-01/expressRoute.json
  - stable/2026-09-01/firewall.json
  - stable/2026-09-01/firewallPolicy.json
  - stable/2026-09-01/firstPartyServiceTag.json
  - stable/2026-09-01/interconnectGroup.json
  - stable/2026-09-01/loadBalancer.json
  - stable/2026-09-01/networkGateway.json
  - stable/2026-09-01/networkingOperations.json
  - stable/2026-09-01/networkManager.json
  - stable/2026-09-01/networkSecurityPerimeter.json
  - stable/2026-09-01/networkWatcher.json
  - stable/2026-09-01/serviceGateway.json
  - stable/2026-09-01/virtualNetwork.json
  - stable/2026-09-01/virtualNetworkAppliance.json
  - stable/2026-09-01/virtualWan.json
  - stable/2026-09-01/vmssNetworkConfiguration.json
  - stable/2026-09-01/vmssPublicIpAddress.json
suppressions:
  # --- VMSS fixed 2018-10-01 compatibility surface ---
  # See "Note: VMSS fixed `2018-10-01` captured-schema exception" at the top of this readme.
  # These are released traits of the VMSS contract and cannot be changed without breaking clients.
  - code: PathResourceProviderMatchNamespace
    from: vmssNetworkConfiguration.json
    reason: The VMSS network APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: PathResourceProviderMatchNamespace
    from: vmssPublicIpAddress.json
    reason: The VMSS public IP APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: ResourceNameRestriction
    from: vmssNetworkConfiguration.json
    reason: virtualMachineScaleSetName, networkInterfaceName and ipConfigurationName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: ResourceNameRestriction
    from: vmssPublicIpAddress.json
    reason: virtualMachineScaleSetName, networkInterfaceName, ipConfigurationName and publicIpAddressName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: OperationIdNounVerb
    from: vmssNetworkConfiguration.json
    reason: The NetworkInterfaces_* operation IDs shipped in 2018-10-01 and are baked into released SDKs for .NET, Python, Java, JavaScript, Go, PowerShell, CLI and Terraform. Renaming these operation IDs would be a breaking change.
  - code: ParametersInPointGet
    from: vmssNetworkConfiguration.json
    reason: The $expand query parameter on the VMSS network interface point GET operations shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: ParametersInPointGet
    from: vmssPublicIpAddress.json
    reason: The $expand query parameter on the VMSS public IP address point GET operation shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: PathResourceProviderNamePascalCase
    from: vmssNetworkConfiguration.json
    reason: The lowercase microsoft.Compute provider spelling on the VMSS IP configuration list route shipped in 2018-10-01. Normalizing the released route is outside this compatibility-only change.
  # --- stable/2026-09-01/networkGateway.json ---
  - code: ResourceNameRestriction
    from: networkGateway.json
    reason: virtualNetworkGatewayName is an existing parent resource path parameter, used consistently across all 36 VirtualNetworkGateways operations in this spec - none of which define a pattern (established in 2025-07-01 and earlier). Adding a pattern only on the new VirtualNetworkGateways_GetEffectiveRoutes operation would be inconsistent with the rest of the resource, and adding it across all operations would be a breaking change to prior API versions.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}/getEffectiveRoutes"]
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: networkVirtualApplianceName is an existing parent resource path parameter established in prior API versions (2025-07-01 and earlier). Adding a pattern constraint would be a breaking change to those versions.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/prepareMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/executeMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/commitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/abortMigration"]
  - code: ParametersInPointGet
    from: loadBalancer.json
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/loadBalancers/{loadBalancerName}"].get.parameters
    reason: '"detailLevel" query parameter approved for GET LoadBalancer to reduce response payload for large resources. Approved in ARM Office Hours by Gary Li on 2/13/2025.'
  - code: ProvisioningStateMustBeReadOnly
    from: networkManager.json
    reason: provisioningState is correctly marked readOnly in CommitProperties definition. The linter does not follow $ref chains to verify readOnly in referenced schemas.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].put.responses["201"].schema
  - code: ProvisioningStateMustBeReadOnly
    from: virtualNetworkAppliance.json
    reason: provisioningState is correctly marked readOnly via @visibility(Lifecycle.Read) on the property itself in TypeSpec (VirtualNetworkApplianceCapabilityProperties.provisioningState references the shared Common.ProvisioningState enum). azure-openapi-validator and oav ignore keywords placed as siblings of a $ref per JSON Schema/OpenAPI semantics, so the emitted "readOnly:true" sibling next to the $ref is dropped before this lint check runs against the referenced enum - it is a documented limitation of the linter's $ref resolution (see https://azure.github.io/typespec-azure/docs/troubleshoot/status-read-only-error/), not a spec defect. The official workaround, use-read-only-status-schema, is a project-wide typespec-autorest emitter flag with no per-model scope; it would restructure the shared Common.ProvisioningState schema used across every resource in this RP (including the pre-existing VirtualNetworkAppliance and its IP configuration, which use this identical pattern), so it is out of scope for this additive PR.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkAppliances/{virtualNetworkApplianceName}/capabilities/{capabilityName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkAppliances/{virtualNetworkApplianceName}/capabilities/{capabilityName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkAppliances/{virtualNetworkApplianceName}/capabilities/{capabilityName}"].put.responses["201"].schema
  - code: PutResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].put
  - code: PutResponseCodes
    from: networkSecurityPerimeter.json
    reason: Perimeter creation is asynchronous when business continuity and disaster recovery is enabled for the subscription. It returns 202 Accepted with Azure-AsyncOperation and Location headers. The NSP association PUT above also declares a 202 response.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].put
  - code: ProvisioningStateMustBeReadOnly
    from: networkSecurityPerimeter.json
    reason: provisioningState is correctly marked readOnly in NetworkSecurityPerimeterProperties. The linter does not follow $ref chains to verify readOnly in referenced schemas.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].put.responses["202"].schema
  - code: DeleteResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/linkReferences/{linkReferenceName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/links/{linkName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firstPartyServiceTags/{firstPartyServiceTagName}"].delete
  - code: ProvisioningStateMustBeReadOnly
    from: interconnectGroup.json
    reason: provisioningState is correctly marked readOnly in the referenced schema. The linter does not follow $ref chains to verify readOnly.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].patch.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}/subgroups/{subgroupName}"].get.responses["200"].schema
  - code: ProvisioningStateMustBeReadOnly
    from: virtualNetwork.json
    reason: >-
      provisioningState is correctly marked readOnly as a sibling of $ref in the generated swagger.
      The TypeSpec source uses @visibility(Lifecycle.Read) on provisioningState. The lint rule does
      not follow $ref chains to verify readOnly. See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].put.responses["201"].schema
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: >-
      applicationSecurityGroupName is an existing parent resource path parameter established in prior
      API versions. Adding a pattern constraint would be a breaking change to existing clients.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"]
  - code: ProvisioningStateMustBeReadOnly
    from: expressRoute.json
    reason: The emitted {$ref, readOnly true} shape matches all pre-existing peer resources in expressRoute.json (ExpressRouteCircuit, ExpressRoutePort, etc.). A Network-RP-wide TypeSpec correction is tracked separately.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].patch.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}/members/{memberName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/authorizations/{authorizationName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/authorizations/{authorizationName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/authorizations/{authorizationName}"].get.responses["200"].schema
  - code: ResourceNameRestriction
    from: interconnectGroup.json
    reason: Subgroup is a read-only child resource with no PUT operation. Pattern restriction is not applicable.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}/subgroups/{subgroupName}"]
  - code: RequiredPropertiesMissingInResourceModel
    from: interconnectGroup.json
    reason: name, id and type properties are inherited from the upper level
    where:
      - $.definitions.InterconnectGroup
      - $.definitions.InterconnectGroupListResult
      - $.definitions.Subgroup
      - $.definitions.SubgroupListResult
  - code: PatchIdentityProperty
    reason: False alarm.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}"].patch.parameters[2]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/flowLogs/{flowLogName}"].patch.parameters[3]
  - code: SystemDataDefinitionsCommonTypes
    from: virtualNetwork.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: common.json
    reason: False alarm.
  - code: PutRequestResponseSchemeArm
    from: common.json
    reason: API spec code issue in PutRequestResponseSchemeArm validation.
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayAddressLocationsResult
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayServicesResult
  - code: ProvisioningStateMustBeReadOnly
    from: firewallPolicy.json
    reason: The emitted {$ref, readOnly true} shape matches all pre-existing FirewallPolicy child resources (e.g. FirewallPolicyRuleCollectionGroup) which reference Common.ProvisioningState. A Network-RP-wide TypeSpec correction is tracked separately.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].put.responses["201"].schema
  - code: AvoidAdditionalProperties
    from: firewallPolicy.json
    reason: >-
      KubeLabelSelector.matchLabels intentionally represents an open-ended Kubernetes label map
      (string-to-string dictionary) and therefore requires additionalProperties.
    where:
      - $.definitions.KubeLabelSelector.properties.matchLabels
  - code: ResourceNameRestriction
    from: firewallPolicy.json
    reason: >-
      firewallPolicyName is the name parameter of the parent FirewallPolicy resource, inherited by
      the KubeSelectorGroup child path via @parentResource. The child does not define or own the
      parent's name parameter, so the naming pattern restriction is governed by the FirewallPolicy
      resource and is not applicable on the child path.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"]
  - code: ProvisioningStateMustBeReadOnly
    from: firstPartyServiceTag.json
    reason: >-
      The TypeSpec emitter correctly places readOnly: true as a sibling of $ref, which AutoRest
      supports (along with description, title, nullable, and x-* extensions). The TypeSpec source
      correctly marks provisioningState with @visibility(Lifecycle.Read). The lintdiff rule does
      not recognize readOnly next to $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
  - code: ProvisioningStateMustBeReadOnly
    from: networkWatcher.json
    reason: >-
      The TypeSpec emitter correctly places readOnly: true as a sibling of $ref, which AutoRest
      supports (along with description, title, nullable, and x-* extensions). The TypeSpec source
      correctly marks provisioningState with @visibility(Lifecycle.Read). The lintdiff rule does
      not recognize readOnly next to $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].patch.responses["200"].schema
  - code: XMSSecretInResponse
    from: expressRoute.json
    reason: >-
      activationKey is not a secret value, it is a base64 encoded string used for multi-cloud circuit provisioning.
    where:
      - $.definitions.ExpressRouteCircuit.properties.properties.properties.activationKey
      - $.definitions.ExpressRouteCircuitPropertiesFormat.properties.activationKey
  - code: ResourceNameRestriction
    from: expressRoute.json
    reason: The crossConnectionName parameter is used consistently across all ExpressRoute operations for backward compatibility. Adding a pattern constraint to a brownfield resource parameter would break existing API clients that rely on the current parameter definition.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/validateCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/getCircuitMigrationInfo"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/prepareCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/shutDownBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/restoreBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/migrateCircuit"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/commitCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/rollbackCircuitMigration"]
  - code: LatestVersionOfCommonTypesMustBeUsed
    from: expressRoute.json
    reason: The Network TypeSpec project currently targets ARM common types v5. These actions follow the same project-wide common-types version to avoid unrelated contract churn.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/validateCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/getCircuitMigrationInfo"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/prepareCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/shutDownBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/restoreBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/migrateCircuit"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/commitCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/rollbackCircuitMigration"]
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: The resource name parameter 'virtualNetworkName' is not defined with a 'pattern' restriction. Suppress it to avoid breaking change because it is referenced by all Virtual Network APIs.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/moveIpConfigurations"]
  - code: PostResponseCodes
    from: virtualNetwork.json
    reason: LRO POST operation returns 200 with no schema for completion status and 202 for async acceptance. This is the standard TypeSpec ArmResourceActionAsync pattern for void LRO operations.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/moveIpConfigurations"].post
  # --- stable/2026-03-01/authenticationPolicy.json ---
  # AuthenticationPolicy is generated from TypeSpec and uses the shared Network RP legacy Resource
  # envelope (common.json#/definitions/Resource), the same base type used by every other resource
  # in this package. The findings below are inherent to that shared base or to package-wide
  # configuration, and are scoped with where: wherever the finding applies to specific nodes.
  - code: ProvisioningStateMustBeReadOnly
    from: authenticationPolicy.json
    reason: >-
      provisioningState is marked readOnly in TypeSpec (@visibility(Lifecycle.Read)) but is emitted
      as a $ref to the shared ProvisioningState enum. The linter does not recognize readOnly next to
      $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].patch.responses["200"].schema
  - code: RequiredPropertiesMissingInResourceModel
    from: authenticationPolicy.json
    reason: >-
      AuthenticationPolicy extends the local Network RP Resource base type
      (common.json#/definitions/Resource), the established envelope for all Network RP resources. Its
      id/name/type read-only properties are defined on the shared base and referenced via allOf,
      consistent with every other Network RP resource. AuthenticationPolicyListResult is the paged
      list envelope for that resource, not a resource itself, so id/name/type do not apply to it.
    where:
      - $.definitions.AuthenticationPolicy
      - $.definitions.AuthenticationPolicyListResult
  - code: XMSSecretInResponse
    from: authenticationPolicy.json
    reason: >-
      clientSecret does not hold secret material. It carries only an absolute HTTPS Key Vault secret
      URL (an https-only url in TypeSpec); the secret value itself is never accepted or returned by
      this API and is read from Key Vault at runtime using the resource's user-assigned identity.
      The linter flags the property purely because its name ends in a sensitive keyword. Annotating
      it with x-ms-secret would be incorrect, because that would stop the service returning the Key
      Vault reference on GET, which callers need in order to see how a policy is configured. The
      property name matches the contract implemented by the Network resource provider and so cannot
      be renamed.
    where:
      - $.definitions.AuthenticationProviderProperties.properties.clientSecret
  - code: LatestVersionOfCommonTypesMustBeUsed
    from: authenticationPolicy.json
    reason: >-
      The common-types version is a package-wide setting: arm-types-dir in the Network tspconfig.yaml
      pins the entire Microsoft.Network TypeSpec project to common-types v5, so every generated file
      in this package references v5. This suppression is intentionally not scoped with where: because
      the finding applies to every common-types reference in the file (ApiVersionParameter,
      SubscriptionIdParameter, ResourceGroupNameParameter and systemData) rather than to any single
      definition. Moving to v6 has to be done for the whole package and all of its already-published
      API versions at once, which is out of scope for this resource.
directive:
  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.ProxyResource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterProxyResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.Resource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.systemData"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterSystemData"
```


### Tag: package-2026-07-01

These settings apply only when `--tag=package-2026-07-01` is specified on the command line.

```yaml $(tag) == 'package-2026-07-01'
input-file:
  - stable/2026-07-01/applicationGateway.json
  - stable/2026-07-01/authenticationPolicy.json
  - stable/2026-07-01/azureWebCategory.json
  - stable/2026-07-01/common.json
  - stable/2026-07-01/expressRoute.json
  - stable/2026-07-01/firewall.json
  - stable/2026-07-01/firewallPolicy.json
  - stable/2026-07-01/firstPartyServiceTag.json
  - stable/2026-07-01/interconnectGroup.json
  - stable/2026-07-01/loadBalancer.json
  - stable/2026-07-01/networkGateway.json
  - stable/2026-07-01/networkingOperations.json
  - stable/2026-07-01/networkManager.json
  - stable/2026-07-01/networkSecurityPerimeter.json
  - stable/2026-07-01/networkWatcher.json
  - stable/2026-07-01/serviceGateway.json
  - stable/2026-07-01/virtualNetwork.json
  - stable/2026-07-01/virtualNetworkAppliance.json
  - stable/2026-07-01/virtualWan.json
  - stable/2026-07-01/vmssNetworkConfiguration.json
  - stable/2026-07-01/vmssPublicIpAddress.json
suppressions:
  # --- VMSS fixed 2018-10-01 compatibility surface ---
  # See "Note: VMSS fixed `2018-10-01` captured-schema exception" at the top of this readme.
  # These are released traits of the VMSS contract and cannot be changed without breaking clients.
  - code: PathResourceProviderMatchNamespace
    from: vmssNetworkConfiguration.json
    reason: The VMSS network APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: PathResourceProviderMatchNamespace
    from: vmssPublicIpAddress.json
    reason: The VMSS public IP APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: ResourceNameRestriction
    from: vmssNetworkConfiguration.json
    reason: virtualMachineScaleSetName, networkInterfaceName and ipConfigurationName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: ResourceNameRestriction
    from: vmssPublicIpAddress.json
    reason: virtualMachineScaleSetName, networkInterfaceName, ipConfigurationName and publicIpAddressName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: OperationIdNounVerb
    from: vmssNetworkConfiguration.json
    reason: The NetworkInterfaces_* operation IDs shipped in 2018-10-01 and are baked into released SDKs for .NET, Python, Java, JavaScript, Go, PowerShell, CLI and Terraform. Renaming these operation IDs would be a breaking change.
  - code: ParametersInPointGet
    from: vmssNetworkConfiguration.json
    reason: The $expand query parameter on the VMSS network interface point GET operations shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: ParametersInPointGet
    from: vmssPublicIpAddress.json
    reason: The $expand query parameter on the VMSS public IP address point GET operation shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: PathResourceProviderNamePascalCase
    from: vmssNetworkConfiguration.json
    reason: The lowercase microsoft.Compute provider spelling on the VMSS IP configuration list route shipped in 2018-10-01. Normalizing the released route is outside this compatibility-only change.
  # --- stable/2026-07-01/networkGateway.json ---
  - code: ResourceNameRestriction
    from: networkGateway.json
    reason: virtualNetworkGatewayName is an existing parent resource path parameter, used consistently across all 36 VirtualNetworkGateways operations in this spec - none of which define a pattern (established in 2025-07-01 and earlier). Adding a pattern only on the new VirtualNetworkGateways_GetEffectiveRoutes operation would be inconsistent with the rest of the resource, and adding it across all operations would be a breaking change to prior API versions.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}/getEffectiveRoutes"]
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: networkVirtualApplianceName is an existing parent resource path parameter established in prior API versions (2025-07-01 and earlier). Adding a pattern constraint would be a breaking change to those versions.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/prepareMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/executeMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/commitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/abortMigration"]
  - code: ParametersInPointGet
    from: loadBalancer.json
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/loadBalancers/{loadBalancerName}"].get.parameters
    reason: '"detailLevel" query parameter approved for GET LoadBalancer to reduce response payload for large resources. Approved in ARM Office Hours by Gary Li on 2/13/2025.'
  - code: ProvisioningStateMustBeReadOnly
    from: networkManager.json
    reason: provisioningState is correctly marked readOnly in CommitProperties definition. The linter does not follow $ref chains to verify readOnly in referenced schemas.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].put.responses["201"].schema
  - code: ProvisioningStateMustBeReadOnly
    from: virtualNetworkAppliance.json
    reason: provisioningState is correctly marked readOnly via @visibility(Lifecycle.Read) on the property itself in TypeSpec (VirtualNetworkApplianceCapabilityProperties.provisioningState references the shared Common.ProvisioningState enum). azure-openapi-validator and oav ignore keywords placed as siblings of a $ref per JSON Schema/OpenAPI semantics, so the emitted "readOnly:true" sibling next to the $ref is dropped before this lint check runs against the referenced enum - it is a documented limitation of the linter's $ref resolution (see https://azure.github.io/typespec-azure/docs/troubleshoot/status-read-only-error/), not a spec defect. The official workaround, use-read-only-status-schema, is a project-wide typespec-autorest emitter flag with no per-model scope; it would restructure the shared Common.ProvisioningState schema used across every resource in this RP (including the pre-existing VirtualNetworkAppliance and its IP configuration, which use this identical pattern), so it is out of scope for this additive PR.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkAppliances/{virtualNetworkApplianceName}/capabilities/{capabilityName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkAppliances/{virtualNetworkApplianceName}/capabilities/{capabilityName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkAppliances/{virtualNetworkApplianceName}/capabilities/{capabilityName}"].put.responses["201"].schema
  - code: PutResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].put
  - code: PutResponseCodes
    from: networkSecurityPerimeter.json
    reason: Perimeter creation is asynchronous when business continuity and disaster recovery is enabled for the subscription. It returns 202 Accepted with Azure-AsyncOperation and Location headers. The NSP association PUT above also declares a 202 response.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].put
  - code: ProvisioningStateMustBeReadOnly
    from: networkSecurityPerimeter.json
    reason: provisioningState is correctly marked readOnly in NetworkSecurityPerimeterProperties. The linter does not follow $ref chains to verify readOnly in referenced schemas.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].put.responses["202"].schema
  - code: DeleteResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/linkReferences/{linkReferenceName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/links/{linkName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firstPartyServiceTags/{firstPartyServiceTagName}"].delete
  - code: ProvisioningStateMustBeReadOnly
    from: interconnectGroup.json
    reason: provisioningState is correctly marked readOnly in the referenced schema. The linter does not follow $ref chains to verify readOnly.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].patch.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}/subgroups/{subgroupName}"].get.responses["200"].schema
  - code: ProvisioningStateMustBeReadOnly
    from: virtualNetwork.json
    reason: >-
      provisioningState is correctly marked readOnly as a sibling of $ref in the generated swagger.
      The TypeSpec source uses @visibility(Lifecycle.Read) on provisioningState. The lint rule does
      not follow $ref chains to verify readOnly. See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].put.responses["201"].schema
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: >-
      applicationSecurityGroupName is an existing parent resource path parameter established in prior
      API versions. Adding a pattern constraint would be a breaking change to existing clients.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"]
  - code: ProvisioningStateMustBeReadOnly
    from: expressRoute.json
    reason: The emitted {$ref, readOnly true} shape matches all pre-existing peer resources in expressRoute.json (ExpressRouteCircuit, ExpressRoutePort, etc.). A Network-RP-wide TypeSpec correction is tracked separately.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].patch.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}/members/{memberName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/authorizations/{authorizationName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/authorizations/{authorizationName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/authorizations/{authorizationName}"].get.responses["200"].schema
  - code: ResourceNameRestriction
    from: interconnectGroup.json
    reason: Subgroup is a read-only child resource with no PUT operation. Pattern restriction is not applicable.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}/subgroups/{subgroupName}"]
  - code: RequiredPropertiesMissingInResourceModel
    from: interconnectGroup.json
    reason: name, id and type properties are inherited from the upper level
    where:
      - $.definitions.InterconnectGroup
      - $.definitions.InterconnectGroupListResult
      - $.definitions.Subgroup
      - $.definitions.SubgroupListResult
  - code: PatchIdentityProperty
    reason: False alarm.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}"].patch.parameters[2]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/flowLogs/{flowLogName}"].patch.parameters[3]
  - code: SystemDataDefinitionsCommonTypes
    from: virtualNetwork.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: common.json
    reason: False alarm.
  - code: PutRequestResponseSchemeArm
    from: common.json
    reason: API spec code issue in PutRequestResponseSchemeArm validation.
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayAddressLocationsResult
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayServicesResult
  - code: ProvisioningStateMustBeReadOnly
    from: firewallPolicy.json
    reason: The emitted {$ref, readOnly true} shape matches all pre-existing FirewallPolicy child resources (e.g. FirewallPolicyRuleCollectionGroup) which reference Common.ProvisioningState. A Network-RP-wide TypeSpec correction is tracked separately.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].put.responses["201"].schema
  - code: AvoidAdditionalProperties
    from: firewallPolicy.json
    reason: >-
      KubeLabelSelector.matchLabels intentionally represents an open-ended Kubernetes label map
      (string-to-string dictionary) and therefore requires additionalProperties.
    where:
      - $.definitions.KubeLabelSelector.properties.matchLabels
  - code: ResourceNameRestriction
    from: firewallPolicy.json
    reason: >-
      firewallPolicyName is the name parameter of the parent FirewallPolicy resource, inherited by
      the KubeSelectorGroup child path via @parentResource. The child does not define or own the
      parent's name parameter, so the naming pattern restriction is governed by the FirewallPolicy
      resource and is not applicable on the child path.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"]
  - code: ProvisioningStateMustBeReadOnly
    from: firstPartyServiceTag.json
    reason: >-
      The TypeSpec emitter correctly places readOnly: true as a sibling of $ref, which AutoRest
      supports (along with description, title, nullable, and x-* extensions). The TypeSpec source
      correctly marks provisioningState with @visibility(Lifecycle.Read). The lintdiff rule does
      not recognize readOnly next to $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
  - code: ProvisioningStateMustBeReadOnly
    from: networkWatcher.json
    reason: >-
      The TypeSpec emitter correctly places readOnly: true as a sibling of $ref, which AutoRest
      supports (along with description, title, nullable, and x-* extensions). The TypeSpec source
      correctly marks provisioningState with @visibility(Lifecycle.Read). The lintdiff rule does
      not recognize readOnly next to $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].patch.responses["200"].schema
  - code: XMSSecretInResponse
    from: expressRoute.json
    reason: >-
      activationKey is not a secret value, it is a base64 encoded string used for multi-cloud circuit provisioning.
    where:
      - $.definitions.ExpressRouteCircuit.properties.properties.properties.activationKey
      - $.definitions.ExpressRouteCircuitPropertiesFormat.properties.activationKey
  - code: ResourceNameRestriction
    from: expressRoute.json
    reason: The crossConnectionName parameter is used consistently across all ExpressRoute operations for backward compatibility. Adding a pattern constraint to a brownfield resource parameter would break existing API clients that rely on the current parameter definition.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/validateCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/getCircuitMigrationInfo"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/prepareCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/shutDownBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/restoreBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/migrateCircuit"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/commitCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/rollbackCircuitMigration"]
  - code: LatestVersionOfCommonTypesMustBeUsed
    from: expressRoute.json
    reason: The Network TypeSpec project currently targets ARM common types v5. These actions follow the same project-wide common-types version to avoid unrelated contract churn.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/validateCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/getCircuitMigrationInfo"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/prepareCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/shutDownBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/restoreBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/migrateCircuit"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/commitCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/rollbackCircuitMigration"]
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: The resource name parameter 'virtualNetworkName' is not defined with a 'pattern' restriction. Suppress it to avoid breaking change because it is referenced by all Virtual Network APIs.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/moveIpConfigurations"]
  - code: PostResponseCodes
    from: virtualNetwork.json
    reason: LRO POST operation returns 200 with no schema for completion status and 202 for async acceptance. This is the standard TypeSpec ArmResourceActionAsync pattern for void LRO operations.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/moveIpConfigurations"].post
  # --- stable/2026-03-01/authenticationPolicy.json ---
  # AuthenticationPolicy is generated from TypeSpec and uses the shared Network RP legacy Resource
  # envelope (common.json#/definitions/Resource), the same base type used by every other resource
  # in this package. The findings below are inherent to that shared base or to package-wide
  # configuration, and are scoped with where: wherever the finding applies to specific nodes.
  - code: ProvisioningStateMustBeReadOnly
    from: authenticationPolicy.json
    reason: >-
      provisioningState is marked readOnly in TypeSpec (@visibility(Lifecycle.Read)) but is emitted
      as a $ref to the shared ProvisioningState enum. The linter does not recognize readOnly next to
      $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].patch.responses["200"].schema
  - code: RequiredPropertiesMissingInResourceModel
    from: authenticationPolicy.json
    reason: >-
      AuthenticationPolicy extends the local Network RP Resource base type
      (common.json#/definitions/Resource), the established envelope for all Network RP resources. Its
      id/name/type read-only properties are defined on the shared base and referenced via allOf,
      consistent with every other Network RP resource. AuthenticationPolicyListResult is the paged
      list envelope for that resource, not a resource itself, so id/name/type do not apply to it.
    where:
      - $.definitions.AuthenticationPolicy
      - $.definitions.AuthenticationPolicyListResult
  - code: XMSSecretInResponse
    from: authenticationPolicy.json
    reason: >-
      clientSecret does not hold secret material. It carries only an absolute HTTPS Key Vault secret
      URL (an https-only url in TypeSpec); the secret value itself is never accepted or returned by
      this API and is read from Key Vault at runtime using the resource's user-assigned identity.
      The linter flags the property purely because its name ends in a sensitive keyword. Annotating
      it with x-ms-secret would be incorrect, because that would stop the service returning the Key
      Vault reference on GET, which callers need in order to see how a policy is configured. The
      property name matches the contract implemented by the Network resource provider and so cannot
      be renamed.
    where:
      - $.definitions.AuthenticationProviderProperties.properties.clientSecret
  - code: LatestVersionOfCommonTypesMustBeUsed
    from: authenticationPolicy.json
    reason: >-
      The common-types version is a package-wide setting: arm-types-dir in the Network tspconfig.yaml
      pins the entire Microsoft.Network TypeSpec project to common-types v5, so every generated file
      in this package references v5. This suppression is intentionally not scoped with where: because
      the finding applies to every common-types reference in the file (ApiVersionParameter,
      SubscriptionIdParameter, ResourceGroupNameParameter and systemData) rather than to any single
      definition. Moving to v6 has to be done for the whole package and all of its already-published
      API versions at once, which is out of scope for this resource.
directive:
  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.ProxyResource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterProxyResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.Resource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.systemData"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterSystemData"
```


### Tag: package-2026-05-01

These settings apply only when `--tag=package-2026-05-01` is specified on the command line.

```yaml $(tag) == 'package-2026-05-01'
input-file:
  - stable/2026-05-01/applicationGateway.json
  - stable/2026-05-01/authenticationPolicy.json
  - stable/2026-05-01/azureWebCategory.json
  - stable/2026-05-01/common.json
  - stable/2026-05-01/expressRoute.json
  - stable/2026-05-01/firewall.json
  - stable/2026-05-01/firewallPolicy.json
  - stable/2026-05-01/firstPartyServiceTag.json
  - stable/2026-05-01/interconnectGroup.json
  - stable/2026-05-01/loadBalancer.json
  - stable/2026-05-01/networkGateway.json
  - stable/2026-05-01/networkingOperations.json
  - stable/2026-05-01/networkManager.json
  - stable/2026-05-01/networkSecurityPerimeter.json
  - stable/2026-05-01/networkWatcher.json
  - stable/2026-05-01/serviceGateway.json
  - stable/2026-05-01/virtualNetwork.json
  - stable/2026-05-01/virtualNetworkAppliance.json
  - stable/2026-05-01/virtualWan.json
  - stable/2026-05-01/vmssNetworkConfiguration.json
  - stable/2026-05-01/vmssPublicIpAddress.json
suppressions:
  # --- VMSS fixed 2018-10-01 compatibility surface ---
  # See "Note: VMSS fixed `2018-10-01` captured-schema exception" at the top of this readme.
  # These are released traits of the VMSS contract and cannot be changed without breaking clients.
  - code: PathResourceProviderMatchNamespace
    from: vmssNetworkConfiguration.json
    reason: The VMSS network APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: PathResourceProviderMatchNamespace
    from: vmssPublicIpAddress.json
    reason: The VMSS public IP APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: ResourceNameRestriction
    from: vmssNetworkConfiguration.json
    reason: virtualMachineScaleSetName, networkInterfaceName and ipConfigurationName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: ResourceNameRestriction
    from: vmssPublicIpAddress.json
    reason: virtualMachineScaleSetName, networkInterfaceName, ipConfigurationName and publicIpAddressName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: OperationIdNounVerb
    from: vmssNetworkConfiguration.json
    reason: The NetworkInterfaces_* operation IDs shipped in 2018-10-01 and are baked into released SDKs for .NET, Python, Java, JavaScript, Go, PowerShell, CLI and Terraform. Renaming these operation IDs would be a breaking change.
  - code: ParametersInPointGet
    from: vmssNetworkConfiguration.json
    reason: The $expand query parameter on the VMSS network interface point GET operations shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: ParametersInPointGet
    from: vmssPublicIpAddress.json
    reason: The $expand query parameter on the VMSS public IP address point GET operation shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: PathResourceProviderNamePascalCase
    from: vmssNetworkConfiguration.json
    reason: The lowercase microsoft.Compute provider spelling on the VMSS IP configuration list route shipped in 2018-10-01. Normalizing the released route is outside this compatibility-only change.
  # --- stable/2026-05-01/networkGateway.json ---
  - code: ResourceNameRestriction
    from: networkGateway.json
    reason: virtualNetworkGatewayName is an existing parent resource path parameter, used consistently across all 36 VirtualNetworkGateways operations in this spec - none of which define a pattern (established in 2025-07-01 and earlier). Adding a pattern only on the new VirtualNetworkGateways_GetEffectiveRoutes operation would be inconsistent with the rest of the resource, and adding it across all operations would be a breaking change to prior API versions.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}/getEffectiveRoutes"]
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: networkVirtualApplianceName is an existing parent resource path parameter established in prior API versions (2025-07-01 and earlier). Adding a pattern constraint would be a breaking change to those versions.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/prepareMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/executeMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/commitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/abortMigration"]
  - code: ParametersInPointGet
    from: loadBalancer.json
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/loadBalancers/{loadBalancerName}"].get.parameters
    reason: '"detailLevel" query parameter approved for GET LoadBalancer to reduce response payload for large resources. Approved in ARM Office Hours by Gary Li on 2/13/2025.'
  - code: ProvisioningStateMustBeReadOnly
    from: networkManager.json
    reason: provisioningState is correctly marked readOnly in CommitProperties definition. The linter does not follow $ref chains to verify readOnly in referenced schemas.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].put.responses["201"].schema
  - code: ProvisioningStateMustBeReadOnly
    from: virtualNetworkAppliance.json
    reason: provisioningState is correctly marked readOnly via @visibility(Lifecycle.Read) on the property itself in TypeSpec (VirtualNetworkApplianceCapabilityProperties.provisioningState references the shared Common.ProvisioningState enum). azure-openapi-validator and oav ignore keywords placed as siblings of a $ref per JSON Schema/OpenAPI semantics, so the emitted "readOnly:true" sibling next to the $ref is dropped before this lint check runs against the referenced enum - it is a documented limitation of the linter's $ref resolution (see https://azure.github.io/typespec-azure/docs/troubleshoot/status-read-only-error/), not a spec defect. The official workaround, use-read-only-status-schema, is a project-wide typespec-autorest emitter flag with no per-model scope; it would restructure the shared Common.ProvisioningState schema used across every resource in this RP (including the pre-existing VirtualNetworkAppliance and its IP configuration, which use this identical pattern), so it is out of scope for this additive PR.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkAppliances/{virtualNetworkApplianceName}/capabilities/{capabilityName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkAppliances/{virtualNetworkApplianceName}/capabilities/{capabilityName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkAppliances/{virtualNetworkApplianceName}/capabilities/{capabilityName}"].put.responses["201"].schema
  - code: PutResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].put
  - code: DeleteResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/linkReferences/{linkReferenceName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/links/{linkName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firstPartyServiceTags/{firstPartyServiceTagName}"].delete
  - code: ProvisioningStateMustBeReadOnly
    from: interconnectGroup.json
    reason: provisioningState is correctly marked readOnly in the referenced schema. The linter does not follow $ref chains to verify readOnly.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].patch.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}/subgroups/{subgroupName}"].get.responses["200"].schema
  - code: ProvisioningStateMustBeReadOnly
    from: virtualNetwork.json
    reason: >-
      provisioningState is correctly marked readOnly as a sibling of $ref in the generated swagger.
      The TypeSpec source uses @visibility(Lifecycle.Read) on provisioningState. The lint rule does
      not follow $ref chains to verify readOnly. See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].put.responses["201"].schema
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: >-
      applicationSecurityGroupName is an existing parent resource path parameter established in prior
      API versions. Adding a pattern constraint would be a breaking change to existing clients.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"]
  - code: ProvisioningStateMustBeReadOnly
    from: expressRoute.json
    reason: The emitted {$ref, readOnly true} shape matches all pre-existing peer resources in expressRoute.json (ExpressRouteCircuit, ExpressRoutePort, etc.). A Network-RP-wide TypeSpec correction is tracked separately.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].patch.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}/members/{memberName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/authorizations/{authorizationName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/authorizations/{authorizationName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/authorizations/{authorizationName}"].get.responses["200"].schema
  - code: ResourceNameRestriction
    from: interconnectGroup.json
    reason: Subgroup is a read-only child resource with no PUT operation. Pattern restriction is not applicable.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}/subgroups/{subgroupName}"]
  - code: RequiredPropertiesMissingInResourceModel
    from: interconnectGroup.json
    reason: name, id and type properties are inherited from the upper level
    where:
      - $.definitions.InterconnectGroup
      - $.definitions.InterconnectGroupListResult
      - $.definitions.Subgroup
      - $.definitions.SubgroupListResult
  - code: PatchIdentityProperty
    reason: False alarm.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}"].patch.parameters[2]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/flowLogs/{flowLogName}"].patch.parameters[3]
  - code: SystemDataDefinitionsCommonTypes
    from: virtualNetwork.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: common.json
    reason: False alarm.
  - code: PutRequestResponseSchemeArm
    from: common.json
    reason: API spec code issue in PutRequestResponseSchemeArm validation.
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayAddressLocationsResult
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayServicesResult
  - code: ProvisioningStateMustBeReadOnly
    from: firewallPolicy.json
    reason: The emitted {$ref, readOnly true} shape matches all pre-existing FirewallPolicy child resources (e.g. FirewallPolicyRuleCollectionGroup) which reference Common.ProvisioningState. A Network-RP-wide TypeSpec correction is tracked separately.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].put.responses["201"].schema
  - code: AvoidAdditionalProperties
    from: firewallPolicy.json
    reason: >-
      KubeLabelSelector.matchLabels intentionally represents an open-ended Kubernetes label map
      (string-to-string dictionary) and therefore requires additionalProperties.
    where:
      - $.definitions.KubeLabelSelector.properties.matchLabels
  - code: ResourceNameRestriction
    from: firewallPolicy.json
    reason: >-
      firewallPolicyName is the name parameter of the parent FirewallPolicy resource, inherited by
      the KubeSelectorGroup child path via @parentResource. The child does not define or own the
      parent's name parameter, so the naming pattern restriction is governed by the FirewallPolicy
      resource and is not applicable on the child path.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"]
  - code: ProvisioningStateMustBeReadOnly
    from: firstPartyServiceTag.json
    reason: >-
      The TypeSpec emitter correctly places readOnly: true as a sibling of $ref, which AutoRest
      supports (along with description, title, nullable, and x-* extensions). The TypeSpec source
      correctly marks provisioningState with @visibility(Lifecycle.Read). The lintdiff rule does
      not recognize readOnly next to $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
  - code: ProvisioningStateMustBeReadOnly
    from: networkWatcher.json
    reason: >-
      The TypeSpec emitter correctly places readOnly: true as a sibling of $ref, which AutoRest
      supports (along with description, title, nullable, and x-* extensions). The TypeSpec source
      correctly marks provisioningState with @visibility(Lifecycle.Read). The lintdiff rule does
      not recognize readOnly next to $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].patch.responses["200"].schema
  - code: XMSSecretInResponse
    from: expressRoute.json
    reason: >-
      activationKey is not a secret value, it is a base64 encoded string used for multi-cloud circuit provisioning.
    where:
      - $.definitions.ExpressRouteCircuit.properties.properties.properties.activationKey
      - $.definitions.ExpressRouteCircuitPropertiesFormat.properties.activationKey
  - code: ResourceNameRestriction
    from: expressRoute.json
    reason: The crossConnectionName parameter is used consistently across all ExpressRoute operations for backward compatibility. Adding a pattern constraint to a brownfield resource parameter would break existing API clients that rely on the current parameter definition.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/validateCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/getCircuitMigrationInfo"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/prepareCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/shutDownBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/restoreBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/migrateCircuit"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/commitCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/rollbackCircuitMigration"]
  - code: LatestVersionOfCommonTypesMustBeUsed
    from: expressRoute.json
    reason: The Network TypeSpec project currently targets ARM common types v5. These actions follow the same project-wide common-types version to avoid unrelated contract churn.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/validateCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/getCircuitMigrationInfo"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/prepareCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/shutDownBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/restoreBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/migrateCircuit"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/commitCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/rollbackCircuitMigration"]
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: The resource name parameter 'virtualNetworkName' is not defined with a 'pattern' restriction. Suppress it to avoid breaking change because it is referenced by all Virtual Network APIs.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/moveIpConfigurations"]
  - code: PostResponseCodes
    from: virtualNetwork.json
    reason: LRO POST operation returns 200 with no schema for completion status and 202 for async acceptance. This is the standard TypeSpec ArmResourceActionAsync pattern for void LRO operations.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/moveIpConfigurations"].post
  # --- stable/2026-03-01/authenticationPolicy.json ---
  # AuthenticationPolicy is generated from TypeSpec and uses the shared Network RP legacy Resource
  # envelope (common.json#/definitions/Resource), the same base type used by every other resource
  # in this package. The findings below are inherent to that shared base or to package-wide
  # configuration, and are scoped with where: wherever the finding applies to specific nodes.
  - code: ProvisioningStateMustBeReadOnly
    from: authenticationPolicy.json
    reason: >-
      provisioningState is marked readOnly in TypeSpec (@visibility(Lifecycle.Read)) but is emitted
      as a $ref to the shared ProvisioningState enum. The linter does not recognize readOnly next to
      $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].patch.responses["200"].schema
  - code: RequiredPropertiesMissingInResourceModel
    from: authenticationPolicy.json
    reason: >-
      AuthenticationPolicy extends the local Network RP Resource base type
      (common.json#/definitions/Resource), the established envelope for all Network RP resources. Its
      id/name/type read-only properties are defined on the shared base and referenced via allOf,
      consistent with every other Network RP resource. AuthenticationPolicyListResult is the paged
      list envelope for that resource, not a resource itself, so id/name/type do not apply to it.
    where:
      - $.definitions.AuthenticationPolicy
      - $.definitions.AuthenticationPolicyListResult
  - code: XMSSecretInResponse
    from: authenticationPolicy.json
    reason: >-
      clientSecret does not hold secret material. It carries only an absolute HTTPS Key Vault secret
      URL (an https-only url in TypeSpec); the secret value itself is never accepted or returned by
      this API and is read from Key Vault at runtime using the resource's user-assigned identity.
      The linter flags the property purely because its name ends in a sensitive keyword. Annotating
      it with x-ms-secret would be incorrect, because that would stop the service returning the Key
      Vault reference on GET, which callers need in order to see how a policy is configured. The
      property name matches the contract implemented by the Network resource provider and so cannot
      be renamed.
    where:
      - $.definitions.AuthenticationProviderProperties.properties.clientSecret
  - code: LatestVersionOfCommonTypesMustBeUsed
    from: authenticationPolicy.json
    reason: >-
      The common-types version is a package-wide setting: arm-types-dir in the Network tspconfig.yaml
      pins the entire Microsoft.Network TypeSpec project to common-types v5, so every generated file
      in this package references v5. This suppression is intentionally not scoped with where: because
      the finding applies to every common-types reference in the file (ApiVersionParameter,
      SubscriptionIdParameter, ResourceGroupNameParameter and systemData) rather than to any single
      definition. Moving to v6 has to be done for the whole package and all of its already-published
      API versions at once, which is out of scope for this resource.
directive:
  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.ProxyResource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterProxyResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.Resource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.systemData"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterSystemData"
```


### Tag: package-2026-03-01

These settings apply only when `--tag=package-2026-03-01` is specified on the command line.

```yaml $(tag) == 'package-2026-03-01'
input-file:
  - stable/2026-03-01/applicationGateway.json
  - stable/2026-03-01/authenticationPolicy.json
  - stable/2026-03-01/azureWebCategory.json
  - stable/2026-03-01/common.json
  - stable/2026-03-01/expressRoute.json
  - stable/2026-03-01/firewall.json
  - stable/2026-03-01/firewallPolicy.json
  - stable/2026-03-01/firstPartyServiceTag.json
  - stable/2026-03-01/interconnectGroup.json
  - stable/2026-03-01/loadBalancer.json
  - stable/2026-03-01/networkGateway.json
  - stable/2026-03-01/networkingOperations.json
  - stable/2026-03-01/networkManager.json
  - stable/2026-03-01/networkSecurityPerimeter.json
  - stable/2026-03-01/networkWatcher.json
  - stable/2026-03-01/serviceGateway.json
  - stable/2026-03-01/virtualNetwork.json
  - stable/2026-03-01/virtualNetworkAppliance.json
  - stable/2026-03-01/virtualWan.json
  - stable/2026-03-01/vmssNetworkConfiguration.json
  - stable/2026-03-01/vmssPublicIpAddress.json
suppressions:
  # --- VMSS fixed 2018-10-01 compatibility surface ---
  # See "Note: VMSS fixed `2018-10-01` captured-schema exception" at the top of this readme.
  # These are released traits of the VMSS contract and cannot be changed without breaking clients.
  - code: PathResourceProviderMatchNamespace
    from: vmssNetworkConfiguration.json
    reason: The VMSS network APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: PathResourceProviderMatchNamespace
    from: vmssPublicIpAddress.json
    reason: The VMSS public IP APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: ResourceNameRestriction
    from: vmssNetworkConfiguration.json
    reason: virtualMachineScaleSetName, networkInterfaceName and ipConfigurationName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: ResourceNameRestriction
    from: vmssPublicIpAddress.json
    reason: virtualMachineScaleSetName, networkInterfaceName, ipConfigurationName and publicIpAddressName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: OperationIdNounVerb
    from: vmssNetworkConfiguration.json
    reason: The NetworkInterfaces_* operation IDs shipped in 2018-10-01 and are baked into released SDKs for .NET, Python, Java, JavaScript, Go, PowerShell, CLI and Terraform. Renaming these operation IDs would be a breaking change.
  - code: ParametersInPointGet
    from: vmssNetworkConfiguration.json
    reason: The $expand query parameter on the VMSS network interface point GET operations shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: ParametersInPointGet
    from: vmssPublicIpAddress.json
    reason: The $expand query parameter on the VMSS public IP address point GET operation shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: PathResourceProviderNamePascalCase
    from: vmssNetworkConfiguration.json
    reason: The lowercase microsoft.Compute provider spelling on the VMSS IP configuration list route shipped in 2018-10-01. Normalizing the released route is outside this compatibility-only change.
  # --- stable/2026-03-01/networkGateway.json ---
  - code: ResourceNameRestriction
    from: networkGateway.json
    reason: virtualNetworkGatewayName is an existing parent resource path parameter, used consistently across all 36 VirtualNetworkGateways operations in this spec - none of which define a pattern (established in 2025-07-01 and earlier). Adding a pattern only on the new VirtualNetworkGateways_GetEffectiveRoutes operation would be inconsistent with the rest of the resource, and adding it across all operations would be a breaking change to prior API versions.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}/getEffectiveRoutes"]
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: networkVirtualApplianceName is an existing parent resource path parameter established in prior API versions (2025-07-01 and earlier). Adding a pattern constraint would be a breaking change to those versions.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/prepareMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/executeMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/commitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/abortMigration"]
  - code: ParametersInPointGet
    from: loadBalancer.json
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/loadBalancers/{loadBalancerName}"].get.parameters
    reason: '"detailLevel" query parameter approved for GET LoadBalancer to reduce response payload for large resources. Approved in ARM Office Hours by Gary Li on 2/13/2025.'
  - code: ProvisioningStateMustBeReadOnly
    from: networkManager.json
    reason: provisioningState is correctly marked readOnly in CommitProperties definition. The linter does not follow $ref chains to verify readOnly in referenced schemas.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].put.responses["201"].schema
  - code: ProvisioningStateMustBeReadOnly
    from: virtualNetworkAppliance.json
    reason: provisioningState is correctly marked readOnly via @visibility(Lifecycle.Read) on the property itself in TypeSpec (VirtualNetworkApplianceCapabilityProperties.provisioningState references the shared Common.ProvisioningState enum). azure-openapi-validator and oav ignore keywords placed as siblings of a $ref per JSON Schema/OpenAPI semantics, so the emitted "readOnly:true" sibling next to the $ref is dropped before this lint check runs against the referenced enum - it is a documented limitation of the linter's $ref resolution (see https://azure.github.io/typespec-azure/docs/troubleshoot/status-read-only-error/), not a spec defect. The official workaround, use-read-only-status-schema, is a project-wide typespec-autorest emitter flag with no per-model scope; it would restructure the shared Common.ProvisioningState schema used across every resource in this RP (including the pre-existing VirtualNetworkAppliance and its IP configuration, which use this identical pattern), so it is out of scope for this additive PR.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkAppliances/{virtualNetworkApplianceName}/capabilities/{capabilityName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkAppliances/{virtualNetworkApplianceName}/capabilities/{capabilityName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkAppliances/{virtualNetworkApplianceName}/capabilities/{capabilityName}"].put.responses["201"].schema
  - code: PutResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].put
  - code: DeleteResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/linkReferences/{linkReferenceName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/links/{linkName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firstPartyServiceTags/{firstPartyServiceTagName}"].delete
  - code: ProvisioningStateMustBeReadOnly
    from: interconnectGroup.json
    reason: provisioningState is correctly marked readOnly in the referenced schema. The linter does not follow $ref chains to verify readOnly.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].patch.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}/subgroups/{subgroupName}"].get.responses["200"].schema
  - code: ProvisioningStateMustBeReadOnly
    from: virtualNetwork.json
    reason: >-
      provisioningState is correctly marked readOnly as a sibling of $ref in the generated swagger.
      The TypeSpec source uses @visibility(Lifecycle.Read) on provisioningState. The lint rule does
      not follow $ref chains to verify readOnly. See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].put.responses["201"].schema
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: >-
      applicationSecurityGroupName is an existing parent resource path parameter established in prior
      API versions. Adding a pattern constraint would be a breaking change to existing clients.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"]
  - code: ProvisioningStateMustBeReadOnly
    from: expressRoute.json
    reason: The emitted {$ref, readOnly true} shape matches all pre-existing peer resources in expressRoute.json (ExpressRouteCircuit, ExpressRoutePort, etc.). A Network-RP-wide TypeSpec correction is tracked separately.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].patch.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}/members/{memberName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/authorizations/{authorizationName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/authorizations/{authorizationName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/authorizations/{authorizationName}"].get.responses["200"].schema
  - code: ResourceNameRestriction
    from: interconnectGroup.json
    reason: Subgroup is a read-only child resource with no PUT operation. Pattern restriction is not applicable.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}/subgroups/{subgroupName}"]
  - code: RequiredPropertiesMissingInResourceModel
    from: interconnectGroup.json
    reason: name, id and type properties are inherited from the upper level
    where:
      - $.definitions.InterconnectGroup
      - $.definitions.InterconnectGroupListResult
      - $.definitions.Subgroup
      - $.definitions.SubgroupListResult
  - code: PatchIdentityProperty
    reason: False alarm.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}"].patch.parameters[2]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/flowLogs/{flowLogName}"].patch.parameters[3]
  - code: SystemDataDefinitionsCommonTypes
    from: virtualNetwork.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: common.json
    reason: False alarm.
  - code: PutRequestResponseSchemeArm
    from: common.json
    reason: API spec code issue in PutRequestResponseSchemeArm validation.
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayAddressLocationsResult
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayServicesResult
  - code: ProvisioningStateMustBeReadOnly
    from: firewallPolicy.json
    reason: The emitted {$ref, readOnly true} shape matches all pre-existing FirewallPolicy child resources (e.g. FirewallPolicyRuleCollectionGroup) which reference Common.ProvisioningState. A Network-RP-wide TypeSpec correction is tracked separately.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].put.responses["201"].schema
  - code: AvoidAdditionalProperties
    from: firewallPolicy.json
    reason: >-
      KubeLabelSelector.matchLabels intentionally represents an open-ended Kubernetes label map
      (string-to-string dictionary) and therefore requires additionalProperties.
    where:
      - $.definitions.KubeLabelSelector.properties.matchLabels
  - code: ResourceNameRestriction
    from: firewallPolicy.json
    reason: >-
      firewallPolicyName is the name parameter of the parent FirewallPolicy resource, inherited by
      the KubeSelectorGroup child path via @parentResource. The child does not define or own the
      parent's name parameter, so the naming pattern restriction is governed by the FirewallPolicy
      resource and is not applicable on the child path.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"]
  - code: ProvisioningStateMustBeReadOnly
    from: firstPartyServiceTag.json
    reason: >-
      The TypeSpec emitter correctly places readOnly: true as a sibling of $ref, which AutoRest
      supports (along with description, title, nullable, and x-* extensions). The TypeSpec source
      correctly marks provisioningState with @visibility(Lifecycle.Read). The lintdiff rule does
      not recognize readOnly next to $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
  - code: ProvisioningStateMustBeReadOnly
    from: networkWatcher.json
    reason: >-
      The TypeSpec emitter correctly places readOnly: true as a sibling of $ref, which AutoRest
      supports (along with description, title, nullable, and x-* extensions). The TypeSpec source
      correctly marks provisioningState with @visibility(Lifecycle.Read). The lintdiff rule does
      not recognize readOnly next to $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].patch.responses["200"].schema
  - code: XMSSecretInResponse
    from: expressRoute.json
    reason: >-
      activationKey is not a secret value, it is a base64 encoded string used for multi-cloud circuit provisioning.
    where:
      - $.definitions.ExpressRouteCircuit.properties.properties.properties.activationKey
      - $.definitions.ExpressRouteCircuitPropertiesFormat.properties.activationKey
  - code: ResourceNameRestriction
    from: expressRoute.json
    reason: The crossConnectionName parameter is used consistently across all ExpressRoute operations for backward compatibility. Adding a pattern constraint to a brownfield resource parameter would break existing API clients that rely on the current parameter definition.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/validateCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/getCircuitMigrationInfo"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/prepareCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/shutDownBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/restoreBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/migrateCircuit"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/commitCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/rollbackCircuitMigration"]
  - code: LatestVersionOfCommonTypesMustBeUsed
    from: expressRoute.json
    reason: The Network TypeSpec project currently targets ARM common types v5. These actions follow the same project-wide common-types version to avoid unrelated contract churn.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/validateCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/getCircuitMigrationInfo"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/prepareCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/shutDownBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/restoreBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/migrateCircuit"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/commitCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/rollbackCircuitMigration"]
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: The resource name parameter 'virtualNetworkName' is not defined with a 'pattern' restriction. Suppress it to avoid breaking change because it is referenced by all Virtual Network APIs.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/moveIpConfigurations"]
  - code: PostResponseCodes
    from: virtualNetwork.json
    reason: LRO POST operation returns 200 with no schema for completion status and 202 for async acceptance. This is the standard TypeSpec ArmResourceActionAsync pattern for void LRO operations.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/moveIpConfigurations"].post
  # --- stable/2026-03-01/authenticationPolicy.json ---
  # AuthenticationPolicy is generated from TypeSpec and uses the shared Network RP legacy Resource
  # envelope (common.json#/definitions/Resource), the same base type used by every other resource
  # in this package. The findings below are inherent to that shared base or to package-wide
  # configuration, and are scoped with where: wherever the finding applies to specific nodes.
  - code: ProvisioningStateMustBeReadOnly
    from: authenticationPolicy.json
    reason: >-
      provisioningState is marked readOnly in TypeSpec (@visibility(Lifecycle.Read)) but is emitted
      as a $ref to the shared ProvisioningState enum. The linter does not recognize readOnly next to
      $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].patch.responses["200"].schema
  - code: RequiredPropertiesMissingInResourceModel
    from: authenticationPolicy.json
    reason: >-
      AuthenticationPolicy extends the local Network RP Resource base type
      (common.json#/definitions/Resource), the established envelope for all Network RP resources. Its
      id/name/type read-only properties are defined on the shared base and referenced via allOf,
      consistent with every other Network RP resource. AuthenticationPolicyListResult is the paged
      list envelope for that resource, not a resource itself, so id/name/type do not apply to it.
    where:
      - $.definitions.AuthenticationPolicy
      - $.definitions.AuthenticationPolicyListResult
  - code: XMSSecretInResponse
    from: authenticationPolicy.json
    reason: >-
      clientSecret does not hold secret material. It carries only an absolute HTTPS Key Vault secret
      URL (an https-only url in TypeSpec); the secret value itself is never accepted or returned by
      this API and is read from Key Vault at runtime using the resource's user-assigned identity.
      The linter flags the property purely because its name ends in a sensitive keyword. Annotating
      it with x-ms-secret would be incorrect, because that would stop the service returning the Key
      Vault reference on GET, which callers need in order to see how a policy is configured. The
      property name matches the contract implemented by the Network resource provider and so cannot
      be renamed.
    where:
      - $.definitions.AuthenticationProviderProperties.properties.clientSecret
  - code: LatestVersionOfCommonTypesMustBeUsed
    from: authenticationPolicy.json
    reason: >-
      The common-types version is a package-wide setting: arm-types-dir in the Network tspconfig.yaml
      pins the entire Microsoft.Network TypeSpec project to common-types v5, so every generated file
      in this package references v5. This suppression is intentionally not scoped with where: because
      the finding applies to every common-types reference in the file (ApiVersionParameter,
      SubscriptionIdParameter, ResourceGroupNameParameter and systemData) rather than to any single
      definition. Moving to v6 has to be done for the whole package and all of its already-published
      API versions at once, which is out of scope for this resource.
directive:
  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.ProxyResource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterProxyResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.Resource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.systemData"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterSystemData"
```

### Tag: package-2026-01-01

These settings apply only when `--tag=package-2026-01-01` is specified on the command line.

```yaml $(tag) == 'package-2026-01-01'
input-file:
  - stable/2026-01-01/applicationGateway.json
  - stable/2026-01-01/authenticationPolicy.json
  - stable/2026-01-01/azureWebCategory.json
  - stable/2026-01-01/common.json
  - stable/2026-01-01/expressRoute.json
  - stable/2026-01-01/firewall.json
  - stable/2026-01-01/firewallPolicy.json
  - stable/2026-01-01/firstPartyServiceTag.json
  - stable/2026-01-01/interconnectGroup.json
  - stable/2026-01-01/loadBalancer.json
  - stable/2026-01-01/networkGateway.json
  - stable/2026-01-01/networkingOperations.json
  - stable/2026-01-01/networkManager.json
  - stable/2026-01-01/networkSecurityPerimeter.json
  - stable/2026-01-01/networkWatcher.json
  - stable/2026-01-01/serviceGateway.json
  - stable/2026-01-01/virtualNetwork.json
  - stable/2026-01-01/virtualNetworkAppliance.json
  - stable/2026-01-01/virtualWan.json
  - stable/2026-01-01/vmssNetworkConfiguration.json
  - stable/2026-01-01/vmssPublicIpAddress.json
suppressions:
  # --- VMSS fixed 2018-10-01 compatibility surface ---
  # See "Note: VMSS fixed `2018-10-01` captured-schema exception" at the top of this readme.
  - code: PathResourceProviderMatchNamespace
    from: vmssNetworkConfiguration.json
    reason: The VMSS network APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: PathResourceProviderMatchNamespace
    from: vmssPublicIpAddress.json
    reason: The VMSS public IP APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: ResourceNameRestriction
    from: vmssNetworkConfiguration.json
    reason: virtualMachineScaleSetName, networkInterfaceName and ipConfigurationName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: ResourceNameRestriction
    from: vmssPublicIpAddress.json
    reason: virtualMachineScaleSetName, networkInterfaceName, ipConfigurationName and publicIpAddressName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: OperationIdNounVerb
    from: vmssNetworkConfiguration.json
    reason: The NetworkInterfaces_* operation IDs shipped in 2018-10-01 and are baked into released SDKs for .NET, Python, Java, JavaScript, Go, PowerShell, CLI and Terraform. Renaming these operation IDs would be a breaking change.
  - code: ParametersInPointGet
    from: vmssNetworkConfiguration.json
    reason: The $expand query parameter on the VMSS network interface point GET operations shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: ParametersInPointGet
    from: vmssPublicIpAddress.json
    reason: The $expand query parameter on the VMSS public IP address point GET operation shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: PathResourceProviderNamePascalCase
    from: vmssNetworkConfiguration.json
    reason: The lowercase microsoft.Compute provider spelling on the VMSS IP configuration list route shipped in 2018-10-01. Normalizing the released route is outside this compatibility-only change.
  # --- stable/2026-01-01/networkGateway.json ---
  - code: ResourceNameRestriction
    from: networkGateway.json
    reason: virtualNetworkGatewayName is an existing parent resource path parameter, used consistently across all 36 VirtualNetworkGateways operations in this spec - none of which define a pattern (established in 2025-07-01 and earlier). Adding a pattern only on the new VirtualNetworkGateways_GetEffectiveRoutes operation would be inconsistent with the rest of the resource, and adding it across all operations would be a breaking change to prior API versions.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}/getEffectiveRoutes"]
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: networkVirtualApplianceName is an existing parent resource path parameter established in prior API versions (2025-07-01 and earlier). Adding a pattern constraint would be a breaking change to those versions.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/prepareMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/executeMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/commitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/abortMigration"]
  - code: ParametersInPointGet
    from: loadBalancer.json
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/loadBalancers/{loadBalancerName}"].get.parameters
    reason: '"detailLevel" query parameter approved for GET LoadBalancer to reduce response payload for large resources. Approved in ARM Office Hours by Gary Li on 2/13/2025.'
  - code: ProvisioningStateMustBeReadOnly
    from: networkManager.json
    reason: provisioningState is correctly marked readOnly in CommitProperties definition. The linter does not follow $ref chains to verify readOnly in referenced schemas.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].put.responses["201"].schema
  - code: PutResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].put
  - code: DeleteResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/linkReferences/{linkReferenceName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/links/{linkName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firstPartyServiceTags/{firstPartyServiceTagName}"].delete
  - code: ProvisioningStateMustBeReadOnly
    from: interconnectGroup.json
    reason: provisioningState is correctly marked readOnly in the referenced schema. The linter does not follow $ref chains to verify readOnly.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].patch.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}/subgroups/{subgroupName}"].get.responses["200"].schema
  - code: ProvisioningStateMustBeReadOnly
    from: virtualNetwork.json
    reason: >-
      provisioningState is correctly marked readOnly as a sibling of $ref in the generated swagger.
      The TypeSpec source uses @visibility(Lifecycle.Read) on provisioningState. The lint rule does
      not follow $ref chains to verify readOnly. See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].put.responses["201"].schema
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: >-
      applicationSecurityGroupName is an existing parent resource path parameter established in prior
      API versions. Adding a pattern constraint would be a breaking change to existing clients.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"]
  - code: ProvisioningStateMustBeReadOnly
    from: expressRoute.json
    reason: The emitted {$ref, readOnly true} shape matches all pre-existing peer resources in expressRoute.json (ExpressRouteCircuit, ExpressRoutePort, etc.). A Network-RP-wide TypeSpec correction is tracked separately.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].patch.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}/members/{memberName}"].get.responses["200"].schema
  - code: ResourceNameRestriction
    from: interconnectGroup.json
    reason: Subgroup is a read-only child resource with no PUT operation. Pattern restriction is not applicable.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}/subgroups/{subgroupName}"]
  - code: RequiredPropertiesMissingInResourceModel
    from: interconnectGroup.json
    reason: name, id and type properties are inherited from the upper level
    where:
      - $.definitions.InterconnectGroup
      - $.definitions.InterconnectGroupListResult
      - $.definitions.Subgroup
      - $.definitions.SubgroupListResult
  - code: PatchIdentityProperty
    reason: False alarm.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}"].patch.parameters[2]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/flowLogs/{flowLogName}"].patch.parameters[3]
  - code: SystemDataDefinitionsCommonTypes
    from: virtualNetwork.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: common.json
    reason: False alarm.
  - code: PutRequestResponseSchemeArm
    from: common.json
    reason: API spec code issue in PutRequestResponseSchemeArm validation.
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayAddressLocationsResult
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayServicesResult
  - code: ProvisioningStateMustBeReadOnly
    from: firewallPolicy.json
    reason: The emitted {$ref, readOnly true} shape matches all pre-existing FirewallPolicy child resources (e.g. FirewallPolicyRuleCollectionGroup) which reference Common.ProvisioningState. A Network-RP-wide TypeSpec correction is tracked separately.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].put.responses["201"].schema
  - code: AvoidAdditionalProperties
    from: firewallPolicy.json
    reason: >-
      KubeLabelSelector.matchLabels intentionally represents an open-ended Kubernetes label map
      (string-to-string dictionary) and therefore requires additionalProperties.
    where:
      - $.definitions.KubeLabelSelector.properties.matchLabels
  - code: ResourceNameRestriction
    from: firewallPolicy.json
    reason: >-
      firewallPolicyName is the name parameter of the parent FirewallPolicy resource, inherited by
      the KubeSelectorGroup child path via @parentResource. The child does not define or own the
      parent's name parameter, so the naming pattern restriction is governed by the FirewallPolicy
      resource and is not applicable on the child path.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"]
  - code: ProvisioningStateMustBeReadOnly
    from: firstPartyServiceTag.json
    reason: >-
      The TypeSpec emitter correctly places readOnly: true as a sibling of $ref, which AutoRest
      supports (along with description, title, nullable, and x-* extensions). The TypeSpec source
      correctly marks provisioningState with @visibility(Lifecycle.Read). The lintdiff rule does
      not recognize readOnly next to $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
  - code: ProvisioningStateMustBeReadOnly
    from: networkWatcher.json
    reason: >-
      The TypeSpec emitter correctly places readOnly: true as a sibling of $ref, which AutoRest
      supports (along with description, title, nullable, and x-* extensions). The TypeSpec source
      correctly marks provisioningState with @visibility(Lifecycle.Read). The lintdiff rule does
      not recognize readOnly next to $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].patch.responses["200"].schema
  - code: XMSSecretInResponse
    from: expressRoute.json
    reason: >-
      activationKey is not a secret value, it is a base64 encoded string used for multi-cloud circuit provisioning.
    where:
      - $.definitions.ExpressRouteCircuit.properties.properties.properties.activationKey
      - $.definitions.ExpressRouteCircuitPropertiesFormat.properties.activationKey
  - code: ResourceNameRestriction
    from: expressRoute.json
    reason: The crossConnectionName parameter is used consistently across all ExpressRoute operations for backward compatibility. Adding a pattern constraint to a brownfield resource parameter would break existing API clients that rely on the current parameter definition.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/validateCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/getCircuitMigrationInfo"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/prepareCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/shutDownBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/restoreBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/migrateCircuit"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/commitCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/rollbackCircuitMigration"]
  - code: LatestVersionOfCommonTypesMustBeUsed
    from: expressRoute.json
    reason: The Network TypeSpec project currently targets ARM common types v5. These actions follow the same project-wide common-types version to avoid unrelated contract churn.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/validateCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/getCircuitMigrationInfo"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/prepareCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/shutDownBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/restoreBgpForCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/migrateCircuit"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/commitCircuitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCrossConnections/{crossConnectionName}/rollbackCircuitMigration"]
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: The resource name parameter 'virtualNetworkName' is not defined with a 'pattern' restriction. Suppress it to avoid breaking change because it is referenced by all Virtual Network APIs.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/moveIpConfigurations"]
  - code: PostResponseCodes
    from: virtualNetwork.json
    reason: LRO POST operation returns 200 with no schema for completion status and 202 for async acceptance. This is the standard TypeSpec ArmResourceActionAsync pattern for void LRO operations.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/moveIpConfigurations"].post
  # --- stable/2026-01-01/authenticationPolicy.json ---
  # AuthenticationPolicy is generated from TypeSpec and uses the shared Network RP legacy Resource
  # envelope (common.json#/definitions/Resource), the same base type used by every other resource
  # in this package. The findings below are inherent to that shared base or to package-wide
  # configuration, and are scoped with where: wherever the finding applies to specific nodes.
  - code: ProvisioningStateMustBeReadOnly
    from: authenticationPolicy.json
    reason: >-
      provisioningState is marked readOnly in TypeSpec (@visibility(Lifecycle.Read)) but is emitted
      as a $ref to the shared ProvisioningState enum. The linter does not recognize readOnly next to
      $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/authenticationPolicies/{authenticationPolicyName}"].patch.responses["200"].schema
  - code: RequiredPropertiesMissingInResourceModel
    from: authenticationPolicy.json
    reason: >-
      AuthenticationPolicy extends the local Network RP Resource base type
      (common.json#/definitions/Resource), the established envelope for all Network RP resources. Its
      id/name/type read-only properties are defined on the shared base and referenced via allOf,
      consistent with every other Network RP resource. AuthenticationPolicyListResult is the paged
      list envelope for that resource, not a resource itself, so id/name/type do not apply to it.
    where:
      - $.definitions.AuthenticationPolicy
      - $.definitions.AuthenticationPolicyListResult
  - code: XMSSecretInResponse
    from: authenticationPolicy.json
    reason: >-
      clientSecret does not hold secret material. It carries only an absolute HTTPS Key Vault secret
      URL (an https-only url in TypeSpec); the secret value itself is never accepted or returned by
      this API and is read from Key Vault at runtime using the resource's user-assigned identity.
      The linter flags the property purely because its name ends in a sensitive keyword. Annotating
      it with x-ms-secret would be incorrect, because that would stop the service returning the Key
      Vault reference on GET, which callers need in order to see how a policy is configured. The
      property name matches the contract implemented by the Network resource provider and so cannot
      be renamed.
    where:
      - $.definitions.AuthenticationProviderProperties.properties.clientSecret
  - code: LatestVersionOfCommonTypesMustBeUsed
    from: authenticationPolicy.json
    reason: >-
      The common-types version is a package-wide setting: arm-types-dir in the Network tspconfig.yaml
      pins the entire Microsoft.Network TypeSpec project to common-types v5, so every generated file
      in this package references v5. This suppression is intentionally not scoped with where: because
      the finding applies to every common-types reference in the file (ApiVersionParameter,
      SubscriptionIdParameter, ResourceGroupNameParameter and systemData) rather than to any single
      definition. Moving to v6 has to be done for the whole package and all of its already-published
      API versions at once, which is out of scope for this resource.
directive:
  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.ProxyResource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterProxyResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.Resource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.systemData"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterSystemData"
```

### Tag: package-2025-09-01

These settings apply only when `--tag=package-2025-09-01` is specified on the command line.

```yaml $(tag) == 'package-2025-09-01'
input-file:
  - stable/2025-09-01/applicationGateway.json
  - stable/2025-09-01/azureWebCategory.json
  - stable/2025-09-01/common.json
  - stable/2025-09-01/expressRoute.json
  - stable/2025-09-01/firewall.json
  - stable/2025-09-01/firewallPolicy.json
  - stable/2025-09-01/firstPartyServiceTag.json
  - stable/2025-09-01/interconnectGroup.json
  - stable/2025-09-01/loadBalancer.json
  - stable/2025-09-01/networkGateway.json
  - stable/2025-09-01/networkingOperations.json
  - stable/2025-09-01/networkManager.json
  - stable/2025-09-01/networkSecurityPerimeter.json
  - stable/2025-09-01/networkWatcher.json
  - stable/2025-09-01/serviceGateway.json
  - stable/2025-09-01/virtualNetwork.json
  - stable/2025-09-01/virtualNetworkAppliance.json
  - stable/2025-09-01/virtualWan.json
  - stable/2025-09-01/vmssNetworkConfiguration.json
  - stable/2025-09-01/vmssPublicIpAddress.json
suppressions:
  # --- VMSS fixed 2018-10-01 compatibility surface ---
  # See "Note: VMSS fixed `2018-10-01` captured-schema exception" at the top of this readme.
  - code: PathResourceProviderMatchNamespace
    from: vmssNetworkConfiguration.json
    reason: The VMSS network APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: PathResourceProviderMatchNamespace
    from: vmssPublicIpAddress.json
    reason: The VMSS public IP APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: ResourceNameRestriction
    from: vmssNetworkConfiguration.json
    reason: virtualMachineScaleSetName, networkInterfaceName and ipConfigurationName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: ResourceNameRestriction
    from: vmssPublicIpAddress.json
    reason: virtualMachineScaleSetName, networkInterfaceName, ipConfigurationName and publicIpAddressName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: OperationIdNounVerb
    from: vmssNetworkConfiguration.json
    reason: The NetworkInterfaces_* operation IDs shipped in 2018-10-01 and are baked into released SDKs for .NET, Python, Java, JavaScript, Go, PowerShell, CLI and Terraform. Renaming these operation IDs would be a breaking change.
  - code: ParametersInPointGet
    from: vmssNetworkConfiguration.json
    reason: The $expand query parameter on the VMSS network interface point GET operations shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: ParametersInPointGet
    from: vmssPublicIpAddress.json
    reason: The $expand query parameter on the VMSS public IP address point GET operation shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: PathResourceProviderNamePascalCase
    from: vmssNetworkConfiguration.json
    reason: The lowercase microsoft.Compute provider spelling on the VMSS IP configuration list route shipped in 2018-10-01. Normalizing the released route is outside this compatibility-only change.
  # --- stable/2025-09-01/networkGateway.json ---
  - code: ResourceNameRestriction
    from: networkGateway.json
    reason: virtualNetworkGatewayName is an existing parent resource path parameter, used consistently across all 36 VirtualNetworkGateways operations in this spec - none of which define a pattern (established in 2025-07-01 and earlier). Adding a pattern only on the new VirtualNetworkGateways_GetEffectiveRoutes operation would be inconsistent with the rest of the resource, and adding it across all operations would be a breaking change to prior API versions.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}/getEffectiveRoutes"]
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: networkVirtualApplianceName is an existing parent resource path parameter established in prior API versions (2025-07-01 and earlier). Adding a pattern constraint would be a breaking change to those versions.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/prepareMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/executeMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/commitMigration"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/abortMigration"]
  - code: ParametersInPointGet
    from: loadBalancer.json
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/loadBalancers/{loadBalancerName}"].get.parameters
    reason: '"detailLevel" query parameter approved for GET LoadBalancer to reduce response payload for large resources. Approved in ARM Office Hours by Gary Li on 2/13/2025.'
  - code: ProvisioningStateMustBeReadOnly
    from: networkManager.json
    reason: provisioningState is correctly marked readOnly in CommitProperties definition. The linter does not follow $ref chains to verify readOnly in referenced schemas.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].put.responses["201"].schema
  - code: PutResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].put
  - code: DeleteResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/linkReferences/{linkReferenceName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/links/{linkName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firstPartyServiceTags/{firstPartyServiceTagName}"].delete
  - code: ProvisioningStateMustBeReadOnly
    from: interconnectGroup.json
    reason: provisioningState is correctly marked readOnly in the referenced schema. The linter does not follow $ref chains to verify readOnly.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].patch.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}/subgroups/{subgroupName}"].get.responses["200"].schema
  - code: ProvisioningStateMustBeReadOnly
    from: virtualNetwork.json
    reason: >-
      provisioningState is correctly marked readOnly as a sibling of $ref in the generated swagger.
      The TypeSpec source uses @visibility(Lifecycle.Read) on provisioningState. The lint rule does
      not follow $ref chains to verify readOnly. See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].put.responses["201"].schema
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: >-
      applicationSecurityGroupName is an existing parent resource path parameter established in prior
      API versions. Adding a pattern constraint would be a breaking change to existing clients.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"]
  - code: ProvisioningStateMustBeReadOnly
    from: expressRoute.json
    reason: The emitted {$ref, readOnly true} shape matches all pre-existing peer resources in expressRoute.json (ExpressRouteCircuit, ExpressRoutePort, etc.). A Network-RP-wide TypeSpec correction is tracked separately.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}"].patch.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}/members/{memberName}"].get.responses["200"].schema
  - code: ResourceNameRestriction
    from: interconnectGroup.json
    reason: Subgroup is a read-only child resource with no PUT operation. Pattern restriction is not applicable.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}/subgroups/{subgroupName}"]
  - code: RequiredPropertiesMissingInResourceModel
    from: interconnectGroup.json
    reason: name, id and type properties are inherited from the upper level
    where:
      - $.definitions.InterconnectGroup
      - $.definitions.InterconnectGroupListResult
      - $.definitions.Subgroup
      - $.definitions.SubgroupListResult
  - code: PatchIdentityProperty
    reason: False alarm.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}"].patch.parameters[2]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/flowLogs/{flowLogName}"].patch.parameters[3]
  - code: SystemDataDefinitionsCommonTypes
    from: virtualNetwork.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: common.json
    reason: False alarm.
  - code: PutRequestResponseSchemeArm
    from: common.json
    reason: API spec code issue in PutRequestResponseSchemeArm validation.
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayAddressLocationsResult
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayServicesResult
  - code: ProvisioningStateMustBeReadOnly
    from: firewallPolicy.json
    reason: The emitted {$ref, readOnly true} shape matches all pre-existing FirewallPolicy child resources (e.g. FirewallPolicyRuleCollectionGroup) which reference Common.ProvisioningState. A Network-RP-wide TypeSpec correction is tracked separately.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"].put.responses["201"].schema
  - code: AvoidAdditionalProperties
    from: firewallPolicy.json
    reason: >-
      KubeLabelSelector.matchLabels intentionally represents an open-ended Kubernetes label map
      (string-to-string dictionary) and therefore requires additionalProperties.
    where:
      - $.definitions.KubeLabelSelector.properties.matchLabels
  - code: ResourceNameRestriction
    from: firewallPolicy.json
    reason: >-
      firewallPolicyName is the name parameter of the parent FirewallPolicy resource, inherited by
      the KubeSelectorGroup child path via @parentResource. The child does not define or own the
      parent's name parameter, so the naming pattern restriction is governed by the FirewallPolicy
      resource and is not applicable on the child path.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/kubeSelectorGroups/{kubeSelectorGroupName}"]
  - code: ProvisioningStateMustBeReadOnly
    from: firstPartyServiceTag.json
    reason: >-
      The TypeSpec emitter correctly places readOnly: true as a sibling of $ref, which AutoRest
      supports (along with description, title, nullable, and x-* extensions). The TypeSpec source
      correctly marks provisioningState with @visibility(Lifecycle.Read). The lintdiff rule does
      not recognize readOnly next to $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
  - code: ProvisioningStateMustBeReadOnly
    from: networkWatcher.json
    reason: >-
      The TypeSpec emitter correctly places readOnly: true as a sibling of $ref, which AutoRest
      supports (along with description, title, nullable, and x-* extensions). The TypeSpec source
      correctly marks provisioningState with @visibility(Lifecycle.Read). The lintdiff rule does
      not recognize readOnly next to $ref, so this suppression is needed.
      See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}"].patch.responses["200"].schema
  - code: XMSSecretInResponse
    from: expressRoute.json
    reason: >-
      activationKey is not a secret value, it is a base64 encoded string used for multi-cloud circuit provisioning.
    where:
      - $.definitions.ExpressRouteCircuit.properties.properties.properties.activationKey
      - $.definitions.ExpressRouteCircuitPropertiesFormat.properties.activationKey
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: The resource name parameter 'virtualNetworkName' is not defined with a 'pattern' restriction. Suppress it to avoid breaking change because it is referenced by all Virtual Network APIs.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/moveIpConfigurations"]
  - code: PostResponseCodes
    from: virtualNetwork.json
    reason: LRO POST operation returns 200 with no schema for completion status and 202 for async acceptance. This is the standard TypeSpec ArmResourceActionAsync pattern for void LRO operations.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/moveIpConfigurations"].post
directive:
  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.ProxyResource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterProxyResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.Resource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.systemData"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterSystemData"
```

### Tag: package-2025-07-01

These settings apply only when `--tag=package-2025-07-01` is specified on the command line.

```yaml $(tag) == 'package-2025-07-01'
input-file:
  - stable/2025-07-01/applicationGateway.json
  - stable/2025-07-01/azureWebCategory.json
  - stable/2025-07-01/common.json
  - stable/2025-07-01/expressRoute.json
  - stable/2025-07-01/firewall.json
  - stable/2025-07-01/firewallPolicy.json
  - stable/2025-07-01/interconnectGroup.json
  - stable/2025-07-01/loadBalancer.json
  - stable/2025-07-01/networkGateway.json
  - stable/2025-07-01/networkingOperations.json
  - stable/2025-07-01/networkManager.json
  - stable/2025-07-01/networkSecurityPerimeter.json
  - stable/2025-07-01/networkWatcher.json
  - stable/2025-07-01/serviceGateway.json
  - stable/2025-07-01/virtualNetwork.json
  - stable/2025-07-01/virtualNetworkAppliance.json
  - stable/2025-07-01/virtualWan.json
  - stable/2025-07-01/vmssNetworkConfiguration.json
  - stable/2025-07-01/vmssPublicIpAddress.json
suppressions:
  # --- VMSS fixed 2018-10-01 compatibility surface ---
  # See "Note: VMSS fixed `2018-10-01` captured-schema exception" at the top of this readme.
  - code: PathResourceProviderMatchNamespace
    from: vmssNetworkConfiguration.json
    reason: The VMSS network APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: PathResourceProviderMatchNamespace
    from: vmssPublicIpAddress.json
    reason: The VMSS public IP APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: ResourceNameRestriction
    from: vmssNetworkConfiguration.json
    reason: virtualMachineScaleSetName, networkInterfaceName and ipConfigurationName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: ResourceNameRestriction
    from: vmssPublicIpAddress.json
    reason: virtualMachineScaleSetName, networkInterfaceName, ipConfigurationName and publicIpAddressName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: OperationIdNounVerb
    from: vmssNetworkConfiguration.json
    reason: The NetworkInterfaces_* operation IDs shipped in 2018-10-01 and are baked into released SDKs for .NET, Python, Java, JavaScript, Go, PowerShell, CLI and Terraform. Renaming these operation IDs would be a breaking change.
  - code: ParametersInPointGet
    from: vmssNetworkConfiguration.json
    reason: The $expand query parameter on the VMSS network interface point GET operations shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: ParametersInPointGet
    from: vmssPublicIpAddress.json
    reason: The $expand query parameter on the VMSS public IP address point GET operation shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: PathResourceProviderNamePascalCase
    from: vmssNetworkConfiguration.json
    reason: The lowercase microsoft.Compute provider spelling on the VMSS IP configuration list route shipped in 2018-10-01. Normalizing the released route is outside this compatibility-only change.
  - code: ParametersInPointGet
    from: loadBalancer.json
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/loadBalancers/{loadBalancerName}"].get.parameters
    reason: '"detailLevel" query parameter approved for GET LoadBalancer to reduce response payload for large resources. Approved in ARM Office Hours by Gary Li on 2/13/2025.'
  - code: ProvisioningStateMustBeReadOnly
    from: networkManager.json
    reason: provisioningState is correctly marked readOnly in CommitProperties definition. The linter does not follow $ref chains to verify readOnly in referenced schemas.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkManagers/{networkManagerName}/commits/{commitName}"].put.responses["201"].schema
  - code: PutResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].put
  - code: DeleteResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/linkReferences/{linkReferenceName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/links/{linkName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].delete
  - code: ProvisioningStateMustBeReadOnly
    from: interconnectGroup.json
    reason: provisioningState is correctly marked readOnly in the referenced schema. The linter does not follow $ref chains to verify readOnly.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].put.responses["201"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}"].patch.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}/subgroups/{subgroupName}"].get.responses["200"].schema
  - code: ProvisioningStateMustBeReadOnly
    from: virtualNetwork.json
    reason: >-
      provisioningState is correctly marked readOnly as a sibling of $ref in the generated swagger.
      The TypeSpec source uses @visibility(Lifecycle.Read) on provisioningState. The lint rule does
      not follow $ref chains to verify readOnly. See: https://github.com/Azure/typespec-azure/issues/4611
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].get.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].put.responses["200"].schema
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"].put.responses["201"].schema
  - code: ResourceNameRestriction
    from: virtualNetwork.json
    reason: >-
      applicationSecurityGroupName is an existing parent resource path parameter established in prior
      API versions. Adding a pattern constraint would be a breaking change to existing clients.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationSecurityGroups/{applicationSecurityGroupName}/addressPrefixSets/{addressPrefixSetName}"]
  - code: ResourceNameRestriction
    from: interconnectGroup.json
    reason: Subgroup is a read-only child resource with no PUT operation. Pattern restriction is not applicable.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/interconnectGroups/{interconnectGroupName}/subgroups/{subgroupName}"]
  - code: RequiredPropertiesMissingInResourceModel
    from: interconnectGroup.json
    reason: name, id and type properties are inherited from the upper level
    where:
      - $.definitions.InterconnectGroup
      - $.definitions.InterconnectGroupListResult
      - $.definitions.Subgroup
      - $.definitions.SubgroupListResult
  - code: PatchIdentityProperty
    reason: False alarm.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}"].patch.parameters[2]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/flowLogs/{flowLogName}"].patch.parameters[3]
  - code: SystemDataDefinitionsCommonTypes
    from: virtualNetwork.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: common.json
    reason: False alarm.
  - code: PutRequestResponseSchemeArm
    from: common.json
    reason: API spec code issue in PutRequestResponseSchemeArm validation.
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayAddressLocationsResult
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayServicesResult
directive:
  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.ProxyResource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterProxyResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.Resource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.systemData"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterSystemData"
```

### Tag: package-2025-05-01

These settings apply only when `--tag=package-2025-05-01` is specified on the command line.

```yaml $(tag) == 'package-2025-05-01'
input-file:
  - stable/2025-05-01/applicationGateway.json
  - stable/2025-05-01/azureWebCategory.json
  - stable/2025-05-01/common.json
  - stable/2025-05-01/expressRoute.json
  - stable/2025-05-01/firewall.json
  - stable/2025-05-01/firewallPolicy.json
  - stable/2025-05-01/loadBalancer.json
  - stable/2025-05-01/networkGateway.json
  - stable/2025-05-01/networkingOperations.json
  - stable/2025-05-01/networkManager.json
  - stable/2025-05-01/networkSecurityPerimeter.json
  - stable/2025-05-01/networkWatcher.json
  - stable/2025-05-01/serviceGateway.json
  - stable/2025-05-01/virtualNetwork.json
  - stable/2025-05-01/virtualNetworkAppliance.json
  - stable/2025-05-01/virtualWan.json
  - stable/2025-05-01/vmssNetworkConfiguration.json
  - stable/2025-05-01/vmssPublicIpAddress.json
suppressions:
  # --- VMSS fixed 2018-10-01 compatibility surface ---
  # See "Note: VMSS fixed `2018-10-01` captured-schema exception" at the top of this readme.
  - code: PathResourceProviderMatchNamespace
    from: vmssNetworkConfiguration.json
    reason: The VMSS network APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: PathResourceProviderMatchNamespace
    from: vmssPublicIpAddress.json
    reason: The VMSS public IP APIs are intentionally exposed under Microsoft.Compute paths - they are scale-set sub-resources belonging to the Compute resource manifest, while being served by Microsoft.Network. This path shape shipped in 2018-10-01 and cannot change without breaking existing VMSS network clients.
  - code: ResourceNameRestriction
    from: vmssNetworkConfiguration.json
    reason: virtualMachineScaleSetName, networkInterfaceName and ipConfigurationName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: ResourceNameRestriction
    from: vmssPublicIpAddress.json
    reason: virtualMachineScaleSetName, networkInterfaceName, ipConfigurationName and publicIpAddressName are path parameters of the fixed 2018-10-01 VMSS contract and shipped without pattern constraints. Adding constraints now would be a breaking change for existing clients.
  - code: OperationIdNounVerb
    from: vmssNetworkConfiguration.json
    reason: The NetworkInterfaces_* operation IDs shipped in 2018-10-01 and are baked into released SDKs for .NET, Python, Java, JavaScript, Go, PowerShell, CLI and Terraform. Renaming these operation IDs would be a breaking change.
  - code: ParametersInPointGet
    from: vmssNetworkConfiguration.json
    reason: The $expand query parameter on the VMSS network interface point GET operations shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: ParametersInPointGet
    from: vmssPublicIpAddress.json
    reason: The $expand query parameter on the VMSS public IP address point GET operation shipped in 2018-10-01. Removing it would be a breaking change for existing clients.
  - code: PathResourceProviderNamePascalCase
    from: vmssNetworkConfiguration.json
    reason: The lowercase microsoft.Compute provider spelling on the VMSS IP configuration list route shipped in 2018-10-01. Normalizing the released route is outside this compatibility-only change.
  - code: PutResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].put
  - code: DeleteResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/linkReferences/{linkReferenceName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/links/{linkName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].delete
  - code: PatchIdentityProperty
    reason: False alarm.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}"].patch.parameters[2]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/flowLogs/{flowLogName}"].patch.parameters[3]
  - code: SystemDataDefinitionsCommonTypes
    from: virtualNetwork.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: common.json
    reason: False alarm.
  - code: PutRequestResponseSchemeArm
    from: common.json
    reason: API spec code issue in PutRequestResponseSchemeArm validation.
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayAddressLocationsResult
  - code: RequiredPropertiesMissingInResourceModel
    reason: Not a standard azure resource.
    where:
      - $.definitions.GetServiceGatewayServicesResult
directive:
  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.ProxyResource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterProxyResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.Resource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.systemData"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterSystemData"
```

### Tag: package-2025-03-01

These settings apply only when `--tag=package-2025-03-01` is specified on the command line.

```yaml $(tag) == 'package-2025-03-01'
input-file:
  - stable/2025-03-01/applicationGateway.json
  - stable/2025-03-01/applicationGatewayWafDynamicManifests.json
  - stable/2025-03-01/applicationSecurityGroup.json
  - stable/2025-03-01/availableDelegations.json
  - stable/2025-03-01/availableServiceAliases.json
  - stable/2025-03-01/azureFirewall.json
  - stable/2025-03-01/azureFirewallFqdnTag.json
  - stable/2025-03-01/azureWebCategory.json
  - stable/2025-03-01/bastionHost.json
  - stable/2025-03-01/checkDnsAvailability.json
  - stable/2025-03-01/cloudServiceNetworkInterface.json
  - stable/2025-03-01/cloudServicePublicIpAddress.json
  - stable/2025-03-01/cloudServiceSwap.json
  - stable/2025-03-01/customIpPrefix.json
  - stable/2025-03-01/ddosCustomPolicy.json
  - stable/2025-03-01/ddosProtectionPlan.json
  - stable/2025-03-01/dscpConfiguration.json
  - stable/2025-03-01/endpointService.json
  - stable/2025-03-01/expressRouteCircuit.json
  - stable/2025-03-01/expressRouteCrossConnection.json
  - stable/2025-03-01/expressRoutePort.json
  - stable/2025-03-01/expressRouteProviderPort.json
  - stable/2025-03-01/firewallPolicy.json
  - stable/2025-03-01/ipAddressManager.json
  - stable/2025-03-01/ipAllocation.json
  - stable/2025-03-01/ipGroups.json
  - stable/2025-03-01/loadBalancer.json
  - stable/2025-03-01/natGateway.json
  - stable/2025-03-01/network.json
  - stable/2025-03-01/networkInterface.json
  - stable/2025-03-01/networkManager.json
  - stable/2025-03-01/networkManagerActiveConfiguration.json
  - stable/2025-03-01/networkManagerConnection.json
  - stable/2025-03-01/networkManagerConnectivityConfiguration.json
  - stable/2025-03-01/networkManagerEffectiveConfiguration.json
  - stable/2025-03-01/networkManagerGroup.json
  - stable/2025-03-01/networkManagerRoutingConfiguration.json
  - stable/2025-03-01/networkManagerScopeConnection.json
  - stable/2025-03-01/networkManagerSecurityAdminConfiguration.json
  - stable/2025-03-01/networkManagerSecurityUserConfiguration.json
  - stable/2025-03-01/networkProfile.json
  - stable/2025-03-01/networkSecurityGroup.json
  - stable/2025-03-01/networkSecurityPerimeter.json
  - stable/2025-03-01/networkVerifier.json
  - stable/2025-03-01/networkVirtualAppliance.json
  - stable/2025-03-01/networkWatcher.json
  - stable/2025-03-01/operation.json
  - stable/2025-03-01/privateEndpoint.json
  - stable/2025-03-01/privateLinkService.json
  - stable/2025-03-01/publicIpAddress.json
  - stable/2025-03-01/publicIpPrefix.json
  - stable/2025-03-01/routeFilter.json
  - stable/2025-03-01/routeTable.json
  - stable/2025-03-01/securityPartnerProvider.json
  - stable/2025-03-01/serviceCommunity.json
  - stable/2025-03-01/serviceEndpointPolicy.json
  - stable/2025-03-01/serviceTags.json
  - stable/2025-03-01/usage.json
  - stable/2025-03-01/virtualNetwork.json
  - stable/2025-03-01/virtualNetworkGateway.json
  - stable/2025-03-01/virtualNetworkTap.json
  - stable/2025-03-01/virtualRouter.json
  - stable/2025-03-01/virtualWan.json
  - stable/2025-03-01/vmssNetworkInterface.json
  - stable/2025-03-01/vmssPublicIpAddress.json
  - stable/2025-03-01/webapplicationfirewall.json
suppressions:
  - code: PutResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].put
  - code: DeleteResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/linkReferences/{linkReferenceName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/links/{linkName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].delete
  - code: PatchIdentityProperty
    reason: False alarm.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}"].patch.parameters[2]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/flowLogs/{flowLogName}"].patch.parameters[3]
  - code: SystemDataDefinitionsCommonTypes
    from: networkVerifier.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: network.json
    reason: False alarm.
directive:
  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.ProxyResource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterProxyResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.Resource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.systemData"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterSystemData"
```

### Tag: package-2025-01-01

These settings apply only when `--tag=package-2025-01-01` is specified on the command line.

```yaml $(tag) == 'package-2025-01-01'
input-file:
  - stable/2025-01-01/applicationGateway.json
  - stable/2025-01-01/applicationGatewayWafDynamicManifests.json
  - stable/2025-01-01/applicationSecurityGroup.json
  - stable/2025-01-01/availableDelegations.json
  - stable/2025-01-01/availableServiceAliases.json
  - stable/2025-01-01/azureFirewall.json
  - stable/2025-01-01/azureFirewallFqdnTag.json
  - stable/2025-01-01/azureWebCategory.json
  - stable/2025-01-01/bastionHost.json
  - stable/2025-01-01/checkDnsAvailability.json
  - stable/2025-01-01/cloudServiceNetworkInterface.json
  - stable/2025-01-01/cloudServicePublicIpAddress.json
  - stable/2025-01-01/cloudServiceSwap.json
  - stable/2025-01-01/customIpPrefix.json
  - stable/2025-01-01/ddosCustomPolicy.json
  - stable/2025-01-01/ddosProtectionPlan.json
  - stable/2025-01-01/dscpConfiguration.json
  - stable/2025-01-01/endpointService.json
  - stable/2025-01-01/expressRouteCircuit.json
  - stable/2025-01-01/expressRouteCrossConnection.json
  - stable/2025-01-01/expressRoutePort.json
  - stable/2025-01-01/expressRouteProviderPort.json
  - stable/2025-01-01/firewallPolicy.json
  - stable/2025-01-01/ipAddressManager.json
  - stable/2025-01-01/ipAllocation.json
  - stable/2025-01-01/ipGroups.json
  - stable/2025-01-01/loadBalancer.json
  - stable/2025-01-01/natGateway.json
  - stable/2025-01-01/network.json
  - stable/2025-01-01/networkInterface.json
  - stable/2025-01-01/networkManager.json
  - stable/2025-01-01/networkManagerActiveConfiguration.json
  - stable/2025-01-01/networkManagerConnection.json
  - stable/2025-01-01/networkManagerConnectivityConfiguration.json
  - stable/2025-01-01/networkManagerEffectiveConfiguration.json
  - stable/2025-01-01/networkManagerGroup.json
  - stable/2025-01-01/networkManagerRoutingConfiguration.json
  - stable/2025-01-01/networkManagerScopeConnection.json
  - stable/2025-01-01/networkManagerSecurityAdminConfiguration.json
  - stable/2025-01-01/networkManagerSecurityUserConfiguration.json
  - stable/2025-01-01/networkProfile.json
  - stable/2025-01-01/networkSecurityGroup.json
  - stable/2025-01-01/networkSecurityPerimeter.json
  - stable/2025-01-01/networkVerifier.json
  - stable/2025-01-01/networkVirtualAppliance.json
  - stable/2025-01-01/networkWatcher.json
  - stable/2025-01-01/operation.json
  - stable/2025-01-01/privateEndpoint.json
  - stable/2025-01-01/privateLinkService.json
  - stable/2025-01-01/publicIpAddress.json
  - stable/2025-01-01/publicIpPrefix.json
  - stable/2025-01-01/routeFilter.json
  - stable/2025-01-01/routeTable.json
  - stable/2025-01-01/securityPartnerProvider.json
  - stable/2025-01-01/serviceCommunity.json
  - stable/2025-01-01/serviceEndpointPolicy.json
  - stable/2025-01-01/serviceTags.json
  - stable/2025-01-01/usage.json
  - stable/2025-01-01/virtualNetwork.json
  - stable/2025-01-01/virtualNetworkGateway.json
  - stable/2025-01-01/virtualNetworkTap.json
  - stable/2025-01-01/virtualRouter.json
  - stable/2025-01-01/virtualWan.json
  - stable/2025-01-01/vmssNetworkInterface.json
  - stable/2025-01-01/vmssPublicIpAddress.json
  - stable/2025-01-01/webapplicationfirewall.json
suppressions:
  - code: PutResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].put
  - code: DeleteResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/linkReferences/{linkReferenceName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/links/{linkName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].delete
  - code: PatchIdentityProperty
    reason: False alarm.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}"].patch.parameters[2]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/flowLogs/{flowLogName}"].patch.parameters[3]
  - code: SystemDataDefinitionsCommonTypes
    from: networkVerifier.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: network.json
    reason: False alarm.
directive:
  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.ProxyResource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterProxyResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.Resource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.systemData"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterSystemData"
```

### Tag: package-2024-10-01

These settings apply only when `--tag=package-2024-10-01` is specified on the command line.

```yaml $(tag) == 'package-2024-10-01'
input-file:
  - stable/2024-10-01/applicationGateway.json
  - stable/2024-10-01/applicationGatewayWafDynamicManifests.json
  - stable/2024-10-01/applicationSecurityGroup.json
  - stable/2024-10-01/availableDelegations.json
  - stable/2024-10-01/availableServiceAliases.json
  - stable/2024-10-01/azureFirewall.json
  - stable/2024-10-01/azureFirewallFqdnTag.json
  - stable/2024-10-01/azureWebCategory.json
  - stable/2024-10-01/bastionHost.json
  - stable/2024-10-01/checkDnsAvailability.json
  - stable/2024-10-01/cloudServiceNetworkInterface.json
  - stable/2024-10-01/cloudServicePublicIpAddress.json
  - stable/2024-10-01/cloudServiceSwap.json
  - stable/2024-10-01/customIpPrefix.json
  - stable/2024-10-01/ddosCustomPolicy.json
  - stable/2024-10-01/ddosProtectionPlan.json
  - stable/2024-10-01/dscpConfiguration.json
  - stable/2024-10-01/endpointService.json
  - stable/2024-10-01/expressRouteCircuit.json
  - stable/2024-10-01/expressRouteCrossConnection.json
  - stable/2024-10-01/expressRoutePort.json
  - stable/2024-10-01/expressRouteProviderPort.json
  - stable/2024-10-01/firewallPolicy.json
  - stable/2024-10-01/ipAddressManager.json
  - stable/2024-10-01/ipAllocation.json
  - stable/2024-10-01/ipGroups.json
  - stable/2024-10-01/loadBalancer.json
  - stable/2024-10-01/natGateway.json
  - stable/2024-10-01/network.json
  - stable/2024-10-01/networkInterface.json
  - stable/2024-10-01/networkManager.json
  - stable/2024-10-01/networkManagerActiveConfiguration.json
  - stable/2024-10-01/networkManagerConnection.json
  - stable/2024-10-01/networkManagerConnectivityConfiguration.json
  - stable/2024-10-01/networkManagerEffectiveConfiguration.json
  - stable/2024-10-01/networkManagerGroup.json
  - stable/2024-10-01/networkManagerRoutingConfiguration.json
  - stable/2024-10-01/networkManagerScopeConnection.json
  - stable/2024-10-01/networkManagerSecurityAdminConfiguration.json
  - stable/2024-10-01/networkManagerSecurityUserConfiguration.json
  - stable/2024-10-01/networkProfile.json
  - stable/2024-10-01/networkSecurityGroup.json
  - stable/2024-10-01/networkSecurityPerimeter.json
  - stable/2024-10-01/networkVerifier.json
  - stable/2024-10-01/networkVirtualAppliance.json
  - stable/2024-10-01/networkWatcher.json
  - stable/2024-10-01/operation.json
  - stable/2024-10-01/privateEndpoint.json
  - stable/2024-10-01/privateLinkService.json
  - stable/2024-10-01/publicIpAddress.json
  - stable/2024-10-01/publicIpPrefix.json
  - stable/2024-10-01/routeFilter.json
  - stable/2024-10-01/routeTable.json
  - stable/2024-10-01/securityPartnerProvider.json
  - stable/2024-10-01/serviceCommunity.json
  - stable/2024-10-01/serviceEndpointPolicy.json
  - stable/2024-10-01/serviceTags.json
  - stable/2024-10-01/usage.json
  - stable/2024-10-01/virtualNetwork.json
  - stable/2024-10-01/virtualNetworkGateway.json
  - stable/2024-10-01/virtualNetworkTap.json
  - stable/2024-10-01/virtualRouter.json
  - stable/2024-10-01/virtualWan.json
  - stable/2024-10-01/vmssNetworkInterface.json
  - stable/2024-10-01/vmssPublicIpAddress.json
  - stable/2024-10-01/webapplicationfirewall.json
suppressions:
  - code: PutResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].put
  - code: DeleteResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/linkReferences/{linkReferenceName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/links/{linkName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].delete
  - code: PatchIdentityProperty
    reason: False alarm.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}"].patch.parameters[2]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/flowLogs/{flowLogName}"].patch.parameters[3]
  - code: SystemDataDefinitionsCommonTypes
    from: networkVerifier.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: network.json
    reason: False alarm.
directive:
  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.ProxyResource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterProxyResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.Resource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.systemData"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterSystemData"
```

### Tag: package-2024-09-preview

These settings apply only when `--tag=package-2024-09-preview` is specified on the command line.

```yaml $(tag) == 'package-2024-09-preview'
input-file:
  - preview/2024-09-01-preview/networkManagerRoutingConfiguration.json
  - preview/2024-09-01-preview/network.json
  - stable/2024-07-01/applicationGateway.json
  - stable/2024-07-01/applicationGatewayWafDynamicManifests.json
  - stable/2024-07-01/applicationSecurityGroup.json
  - stable/2024-07-01/availableDelegations.json
  - stable/2024-07-01/availableServiceAliases.json
  - stable/2024-07-01/azureFirewall.json
  - stable/2024-07-01/azureFirewallFqdnTag.json
  - stable/2024-07-01/azureWebCategory.json
  - stable/2024-07-01/bastionHost.json
  - stable/2024-07-01/checkDnsAvailability.json
  - stable/2024-07-01/cloudServiceNetworkInterface.json
  - stable/2024-07-01/cloudServicePublicIpAddress.json
  - stable/2024-07-01/cloudServiceSwap.json
  - stable/2024-07-01/customIpPrefix.json
  - stable/2024-07-01/ddosCustomPolicy.json
  - stable/2024-07-01/ddosProtectionPlan.json
  - stable/2024-07-01/dscpConfiguration.json
  - stable/2024-07-01/endpointService.json
  - stable/2024-07-01/expressRouteCircuit.json
  - stable/2024-07-01/expressRouteCrossConnection.json
  - stable/2024-07-01/expressRoutePort.json
  - stable/2024-07-01/expressRouteProviderPort.json
  - stable/2024-07-01/firewallPolicy.json
  - stable/2024-07-01/ipAddressManager.json
  - stable/2024-07-01/ipAllocation.json
  - stable/2024-07-01/ipGroups.json
  - stable/2024-07-01/loadBalancer.json
  - stable/2024-07-01/natGateway.json
  - stable/2024-07-01/networkInterface.json
  - stable/2024-07-01/networkManager.json
  - stable/2024-07-01/networkManagerActiveConfiguration.json
  - stable/2024-07-01/networkManagerConnection.json
  - stable/2024-07-01/networkManagerConnectivityConfiguration.json
  - stable/2024-07-01/networkManagerEffectiveConfiguration.json
  - stable/2024-07-01/networkManagerGroup.json
  - stable/2024-07-01/networkManagerScopeConnection.json
  - stable/2024-07-01/networkManagerSecurityAdminConfiguration.json
  - stable/2024-07-01/networkManagerSecurityUserConfiguration.json
  - stable/2024-07-01/networkProfile.json
  - stable/2024-07-01/networkSecurityGroup.json
  - stable/2024-07-01/networkSecurityPerimeter.json
  - stable/2024-07-01/networkVerifier.json
  - stable/2024-07-01/networkVirtualAppliance.json
  - stable/2024-07-01/networkWatcher.json
  - stable/2024-07-01/operation.json
  - stable/2024-07-01/privateEndpoint.json
  - stable/2024-07-01/privateLinkService.json
  - stable/2024-07-01/publicIpAddress.json
  - stable/2024-07-01/publicIpPrefix.json
  - stable/2024-07-01/routeFilter.json
  - stable/2024-07-01/routeTable.json
  - stable/2024-07-01/securityPartnerProvider.json
  - stable/2024-07-01/serviceCommunity.json
  - stable/2024-07-01/serviceEndpointPolicy.json
  - stable/2024-07-01/serviceTags.json
  - stable/2024-07-01/usage.json
  - stable/2024-07-01/virtualNetwork.json
  - stable/2024-07-01/virtualNetworkGateway.json
  - stable/2024-07-01/virtualNetworkTap.json
  - stable/2024-07-01/virtualRouter.json
  - stable/2024-07-01/virtualWan.json
  - stable/2024-07-01/vmssNetworkInterface.json
  - stable/2024-07-01/vmssPublicIpAddress.json
  - stable/2024-07-01/webapplicationfirewall.json
suppressions:
  - code: PutResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].put
  - code: DeleteResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/linkReferences/{linkReferenceName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/links/{linkName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].delete
  - code: TrackedResourcePatchOperation
    reason: False alarm.
    where:
      - $.definitions.NspProfile
      - $.definitions.NspAccessRule
      - $.definitions.NspAssociation
  - code: PatchIdentityProperty
    reason: False alarm.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}"].patch.parameters[2]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/flowLogs/{flowLogName}"].patch.parameters[3]
  - code: SystemDataDefinitionsCommonTypes
    from: networkVerifier.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: network.json
    reason: False alarm.
directive:
  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.ProxyResource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterProxyResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.Resource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.systemData"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterSystemData"
```

### Tag: package-2024-07-01

These settings apply only when `--tag=package-2024-07-01` is specified on the command line.

```yaml $(tag) == 'package-2024-07-01'
input-file:
  - stable/2024-07-01/applicationGateway.json
  - stable/2024-07-01/applicationGatewayWafDynamicManifests.json
  - stable/2024-07-01/applicationSecurityGroup.json
  - stable/2024-07-01/availableDelegations.json
  - stable/2024-07-01/availableServiceAliases.json
  - stable/2024-07-01/azureFirewall.json
  - stable/2024-07-01/azureFirewallFqdnTag.json
  - stable/2024-07-01/azureWebCategory.json
  - stable/2024-07-01/bastionHost.json
  - stable/2024-07-01/checkDnsAvailability.json
  - stable/2024-07-01/cloudServiceNetworkInterface.json
  - stable/2024-07-01/cloudServicePublicIpAddress.json
  - stable/2024-07-01/cloudServiceSwap.json
  - stable/2024-07-01/customIpPrefix.json
  - stable/2024-07-01/ddosCustomPolicy.json
  - stable/2024-07-01/ddosProtectionPlan.json
  - stable/2024-07-01/dscpConfiguration.json
  - stable/2024-07-01/endpointService.json
  - stable/2024-07-01/expressRouteCircuit.json
  - stable/2024-07-01/expressRouteCrossConnection.json
  - stable/2024-07-01/expressRoutePort.json
  - stable/2024-07-01/expressRouteProviderPort.json
  - stable/2024-07-01/firewallPolicy.json
  - stable/2024-07-01/ipAddressManager.json
  - stable/2024-07-01/ipAllocation.json
  - stable/2024-07-01/ipGroups.json
  - stable/2024-07-01/loadBalancer.json
  - stable/2024-07-01/natGateway.json
  - stable/2024-07-01/network.json
  - stable/2024-07-01/networkInterface.json
  - stable/2024-07-01/networkManager.json
  - stable/2024-07-01/networkManagerActiveConfiguration.json
  - stable/2024-07-01/networkManagerConnection.json
  - stable/2024-07-01/networkManagerConnectivityConfiguration.json
  - stable/2024-07-01/networkManagerEffectiveConfiguration.json
  - stable/2024-07-01/networkManagerGroup.json
  - stable/2024-07-01/networkManagerRoutingConfiguration.json
  - stable/2024-07-01/networkManagerScopeConnection.json
  - stable/2024-07-01/networkManagerSecurityAdminConfiguration.json
  - stable/2024-07-01/networkManagerSecurityUserConfiguration.json
  - stable/2024-07-01/networkProfile.json
  - stable/2024-07-01/networkSecurityGroup.json
  - stable/2024-07-01/networkSecurityPerimeter.json
  - stable/2024-07-01/networkVerifier.json
  - stable/2024-07-01/networkVirtualAppliance.json
  - stable/2024-07-01/networkWatcher.json
  - stable/2024-07-01/operation.json
  - stable/2024-07-01/privateEndpoint.json
  - stable/2024-07-01/privateLinkService.json
  - stable/2024-07-01/publicIpAddress.json
  - stable/2024-07-01/publicIpPrefix.json
  - stable/2024-07-01/routeFilter.json
  - stable/2024-07-01/routeTable.json
  - stable/2024-07-01/securityPartnerProvider.json
  - stable/2024-07-01/serviceCommunity.json
  - stable/2024-07-01/serviceEndpointPolicy.json
  - stable/2024-07-01/serviceTags.json
  - stable/2024-07-01/usage.json
  - stable/2024-07-01/virtualNetwork.json
  - stable/2024-07-01/virtualNetworkGateway.json
  - stable/2024-07-01/virtualNetworkTap.json
  - stable/2024-07-01/virtualRouter.json
  - stable/2024-07-01/virtualWan.json
  - stable/2024-07-01/vmssNetworkInterface.json
  - stable/2024-07-01/vmssPublicIpAddress.json
  - stable/2024-07-01/webapplicationfirewall.json
suppressions:
  - code: PutResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].put
  - code: DeleteResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/linkReferences/{linkReferenceName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/links/{linkName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].delete
  - code: TrackedResourcePatchOperation
    reason: False alarm.
    where:
      - $.definitions.NspProfile
      - $.definitions.NspAccessRule
      - $.definitions.NspAssociation
  - code: PatchIdentityProperty
    reason: False alarm.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}"].patch.parameters[2]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/flowLogs/{flowLogName}"].patch.parameters[3]
  - code: SystemDataDefinitionsCommonTypes
    from: networkVerifier.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: network.json
    reason: False alarm.
directive:
  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.ProxyResource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterProxyResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.Resource"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterResource"

  - from: specification/common-types/resource-management/v6/types.json
    where: "$.definitions.systemData"
    transform: >
      $["x-ms-client-name"] = "SecurityPerimeterSystemData"
```

### Tag: package-2024-06-preview

These settings apply only when `--tag=package-2024-06-preview` is specified on the command line.

```yaml $(tag) == 'package-2024-06-preview'
input-file:
  - preview/2024-06-01-preview/networkSecurityPerimeter.json
  - preview/2024-06-01-preview/network.json
  - stable/2024-05-01/applicationGateway.json
  - stable/2024-05-01/applicationGatewayWafDynamicManifests.json
  - stable/2024-05-01/applicationSecurityGroup.json
  - stable/2024-05-01/availableDelegations.json
  - stable/2024-05-01/availableServiceAliases.json
  - stable/2024-05-01/azureFirewall.json
  - stable/2024-05-01/azureFirewallFqdnTag.json
  - stable/2024-05-01/azureWebCategory.json
  - stable/2024-05-01/bastionHost.json
  - stable/2024-05-01/checkDnsAvailability.json
  - stable/2024-05-01/cloudServiceNetworkInterface.json
  - stable/2024-05-01/cloudServicePublicIpAddress.json
  - stable/2024-05-01/cloudServiceSwap.json
  - stable/2024-05-01/customIpPrefix.json
  - stable/2024-05-01/ddosCustomPolicy.json
  - stable/2024-05-01/ddosProtectionPlan.json
  - stable/2024-05-01/dscpConfiguration.json
  - stable/2024-05-01/endpointService.json
  - stable/2024-05-01/expressRouteCircuit.json
  - stable/2024-05-01/expressRouteCrossConnection.json
  - stable/2024-05-01/expressRoutePort.json
  - stable/2024-05-01/expressRouteProviderPort.json
  - stable/2024-05-01/firewallPolicy.json
  - stable/2024-05-01/ipAddressManager.json
  - stable/2024-05-01/ipAllocation.json
  - stable/2024-05-01/ipGroups.json
  - stable/2024-05-01/loadBalancer.json
  - stable/2024-05-01/natGateway.json
  - stable/2024-05-01/networkInterface.json
  - stable/2024-05-01/networkManager.json
  - stable/2024-05-01/networkManagerActiveConfiguration.json
  - stable/2024-05-01/networkManagerConnection.json
  - stable/2024-05-01/networkManagerConnectivityConfiguration.json
  - stable/2024-05-01/networkManagerEffectiveConfiguration.json
  - stable/2024-05-01/networkManagerGroup.json
  - stable/2024-05-01/networkManagerRoutingConfiguration.json
  - stable/2024-05-01/networkManagerScopeConnection.json
  - stable/2024-05-01/networkManagerSecurityAdminConfiguration.json
  - stable/2024-05-01/networkManagerSecurityUserConfiguration.json
  - stable/2024-05-01/networkProfile.json
  - stable/2024-05-01/networkSecurityGroup.json
  - stable/2024-05-01/networkVerifier.json
  - stable/2024-05-01/networkVirtualAppliance.json
  - stable/2024-05-01/networkWatcher.json
  - stable/2024-05-01/operation.json
  - stable/2024-05-01/privateEndpoint.json
  - stable/2024-05-01/privateLinkService.json
  - stable/2024-05-01/publicIpAddress.json
  - stable/2024-05-01/publicIpPrefix.json
  - stable/2024-05-01/routeFilter.json
  - stable/2024-05-01/routeTable.json
  - stable/2024-05-01/securityPartnerProvider.json
  - stable/2024-05-01/serviceCommunity.json
  - stable/2024-05-01/serviceEndpointPolicy.json
  - stable/2024-05-01/serviceTags.json
  - stable/2024-05-01/usage.json
  - stable/2024-05-01/virtualNetwork.json
  - stable/2024-05-01/virtualNetworkGateway.json
  - stable/2024-05-01/virtualNetworkTap.json
  - stable/2024-05-01/virtualRouter.json
  - stable/2024-05-01/virtualWan.json
  - stable/2024-05-01/vmssNetworkInterface.json
  - stable/2024-05-01/vmssPublicIpAddress.json
  - stable/2024-05-01/webapplicationfirewall.json
suppressions:
  - code: SystemDataDefinitionsCommonTypes
    from: networkVerifier.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: network.json
    reason: False alarm.
  - code: MissingSegmentsInNestedResourceListOperation
    from: networkVerifier.json
    reason: False alarm.
  - code: MissingSegmentsInNestedResourceListOperation
    from: ipAddressManager.json
    reason: False alarm.
  - code: PatchIdentityProperty
    reason: False alarm.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}"].patch.parameters[2]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/flowLogs/{flowLogName}"].patch.parameters[3]
  - code: PutResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].put
  - code: DeleteResponseCodes
    reason: Required for multiple response codes. Reviewed by ARM team.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/resourceAssociations/{associationName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/linkReferences/{linkReferenceName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}/links/{linkName}"].delete
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkSecurityPerimeters/{networkSecurityPerimeterName}"].delete
  - code: TrackedResourcePatchOperation
    reason: False alarm.
    where:
      - $.definitions.NspProfile
      - $.definitions.NspAccessRule
      - $.definitions.NspAssociation
```

### Tag: package-2024-05

These settings apply only when `--tag=package-2024-05` is specified on the command line.

```yaml $(tag) == 'package-2024-05'
input-file:
  - stable/2024-05-01/applicationGateway.json
  - stable/2024-05-01/applicationGatewayWafDynamicManifests.json
  - stable/2024-05-01/applicationSecurityGroup.json
  - stable/2024-05-01/availableDelegations.json
  - stable/2024-05-01/availableServiceAliases.json
  - stable/2024-05-01/azureFirewall.json
  - stable/2024-05-01/azureFirewallFqdnTag.json
  - stable/2024-05-01/azureWebCategory.json
  - stable/2024-05-01/bastionHost.json
  - stable/2024-05-01/checkDnsAvailability.json
  - stable/2024-05-01/cloudServiceNetworkInterface.json
  - stable/2024-05-01/cloudServicePublicIpAddress.json
  - stable/2024-05-01/cloudServiceSwap.json
  - stable/2024-05-01/customIpPrefix.json
  - stable/2024-05-01/ddosCustomPolicy.json
  - stable/2024-05-01/ddosProtectionPlan.json
  - stable/2024-05-01/dscpConfiguration.json
  - stable/2024-05-01/endpointService.json
  - stable/2024-05-01/expressRouteCircuit.json
  - stable/2024-05-01/expressRouteCrossConnection.json
  - stable/2024-05-01/expressRoutePort.json
  - stable/2024-05-01/expressRouteProviderPort.json
  - stable/2024-05-01/firewallPolicy.json
  - stable/2024-05-01/ipAddressManager.json
  - stable/2024-05-01/ipAllocation.json
  - stable/2024-05-01/ipGroups.json
  - stable/2024-05-01/loadBalancer.json
  - stable/2024-05-01/natGateway.json
  - stable/2024-05-01/network.json
  - stable/2024-05-01/networkInterface.json
  - stable/2024-05-01/networkManager.json
  - stable/2024-05-01/networkManagerActiveConfiguration.json
  - stable/2024-05-01/networkManagerConnection.json
  - stable/2024-05-01/networkManagerConnectivityConfiguration.json
  - stable/2024-05-01/networkManagerEffectiveConfiguration.json
  - stable/2024-05-01/networkManagerGroup.json
  - stable/2024-05-01/networkManagerRoutingConfiguration.json
  - stable/2024-05-01/networkManagerScopeConnection.json
  - stable/2024-05-01/networkManagerSecurityAdminConfiguration.json
  - stable/2024-05-01/networkManagerSecurityUserConfiguration.json
  - stable/2024-05-01/networkProfile.json
  - stable/2024-05-01/networkSecurityGroup.json
  - stable/2024-05-01/networkVerifier.json
  - stable/2024-05-01/networkVirtualAppliance.json
  - stable/2024-05-01/networkWatcher.json
  - stable/2024-05-01/operation.json
  - stable/2024-05-01/privateEndpoint.json
  - stable/2024-05-01/privateLinkService.json
  - stable/2024-05-01/publicIpAddress.json
  - stable/2024-05-01/publicIpPrefix.json
  - stable/2024-05-01/routeFilter.json
  - stable/2024-05-01/routeTable.json
  - stable/2024-05-01/securityPartnerProvider.json
  - stable/2024-05-01/serviceCommunity.json
  - stable/2024-05-01/serviceEndpointPolicy.json
  - stable/2024-05-01/serviceTags.json
  - stable/2024-05-01/usage.json
  - stable/2024-05-01/virtualNetwork.json
  - stable/2024-05-01/virtualNetworkGateway.json
  - stable/2024-05-01/virtualNetworkTap.json
  - stable/2024-05-01/virtualRouter.json
  - stable/2024-05-01/virtualWan.json
  - stable/2024-05-01/vmssNetworkInterface.json
  - stable/2024-05-01/vmssPublicIpAddress.json
  - stable/2024-05-01/webapplicationfirewall.json
suppressions:
  - code: SystemDataDefinitionsCommonTypes
    from: networkVerifier.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: network.json
    reason: False alarm.
  - code: MissingSegmentsInNestedResourceListOperation
    from: networkVerifier.json
    reason: False alarm.
  - code: MissingSegmentsInNestedResourceListOperation
    from: ipAddressManager.json
    reason: False alarm.
  - code: PatchIdentityProperty
    reason: False alarm.
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}"].patch.parameters[2]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/flowLogs/{flowLogName}"].patch.parameters[3]
```

### Tag: package-2024-03

These settings apply only when `--tag=package-2024-03` is specified on the command line.

```yaml $(tag) == 'package-2024-03'
input-file:
  - stable/2024-03-01/applicationGateway.json
  - stable/2024-03-01/applicationGatewayWafDynamicManifests.json
  - stable/2024-03-01/applicationSecurityGroup.json
  - stable/2024-03-01/availableDelegations.json
  - stable/2024-03-01/availableServiceAliases.json
  - stable/2024-03-01/azureFirewall.json
  - stable/2024-03-01/azureFirewallFqdnTag.json
  - stable/2024-03-01/azureWebCategory.json
  - stable/2024-03-01/bastionHost.json
  - stable/2024-03-01/checkDnsAvailability.json
  - stable/2024-03-01/cloudServiceNetworkInterface.json
  - stable/2024-03-01/cloudServicePublicIpAddress.json
  - stable/2024-03-01/cloudServiceSwap.json
  - stable/2024-03-01/customIpPrefix.json
  - stable/2024-03-01/ddosCustomPolicy.json
  - stable/2024-03-01/ddosProtectionPlan.json
  - stable/2024-03-01/dscpConfiguration.json
  - stable/2024-03-01/endpointService.json
  - stable/2024-03-01/expressRouteCircuit.json
  - stable/2024-03-01/expressRouteCrossConnection.json
  - stable/2024-03-01/expressRoutePort.json
  - stable/2024-03-01/expressRouteProviderPort.json
  - stable/2024-03-01/firewallPolicy.json
  - stable/2024-03-01/ipAllocation.json
  - stable/2024-03-01/ipGroups.json
  - stable/2024-03-01/loadBalancer.json
  - stable/2024-03-01/natGateway.json
  - stable/2024-03-01/network.json
  - stable/2024-03-01/networkInterface.json
  - stable/2024-03-01/networkManager.json
  - stable/2024-03-01/networkManagerActiveConfiguration.json
  - stable/2024-03-01/networkManagerConnection.json
  - stable/2024-03-01/networkManagerConnectivityConfiguration.json
  - stable/2024-03-01/networkManagerEffectiveConfiguration.json
  - stable/2024-03-01/networkManagerGroup.json
  - stable/2024-03-01/networkManagerScopeConnection.json
  - stable/2024-03-01/networkManagerSecurityAdminConfiguration.json
  - stable/2024-03-01/networkManagerSecurityUserConfiguration.json
  - stable/2024-03-01/networkManagerRoutingConfiguration.json
  - stable/2024-03-01/networkProfile.json
  - stable/2024-03-01/networkSecurityGroup.json
  - stable/2024-03-01/networkVirtualAppliance.json
  - stable/2024-03-01/networkWatcher.json
  - stable/2024-03-01/operation.json
  - stable/2024-03-01/privateEndpoint.json
  - stable/2024-03-01/privateLinkService.json
  - stable/2024-03-01/publicIpAddress.json
  - stable/2024-03-01/publicIpPrefix.json
  - stable/2024-03-01/routeFilter.json
  - stable/2024-03-01/routeTable.json
  - stable/2024-03-01/securityPartnerProvider.json
  - stable/2024-03-01/serviceCommunity.json
  - stable/2024-03-01/serviceEndpointPolicy.json
  - stable/2024-03-01/serviceTags.json
  - stable/2024-03-01/usage.json
  - stable/2024-03-01/virtualNetwork.json
  - stable/2024-03-01/virtualNetworkGateway.json
  - stable/2024-03-01/virtualNetworkTap.json
  - stable/2024-03-01/virtualRouter.json
  - stable/2024-03-01/virtualWan.json
  - stable/2024-03-01/vmssNetworkInterface.json
  - stable/2024-03-01/vmssPublicIpAddress.json
  - stable/2024-03-01/webapplicationfirewall.json

suppressions:
  - code: PatchIdentityProperty
    from: networkWatcher.json
    reason: False alarm.
  - code: PatchIdentityProperty
    from: virtualNetworkGateway.json
    reason: False alarm.
```

### Tag: package-2024-01-preview

These settings apply only when `--tag=package-2024-01-preview` is specified on the command line.

```yaml $(tag) == 'package-2024-01-preview'
input-file:
  - preview/2024-01-01-preview/networkManagerSecurityAdminConfiguration.json
  - preview/2024-01-01-preview/networkVerifier.json
  - preview/2024-01-01-preview/ipAddressManager.json
  - preview/2024-01-01-preview/network.json
  - preview/2024-01-01-preview/networkManager.json
  - stable/2024-01-01/applicationGateway.json
  - stable/2024-01-01/applicationGatewayWafDynamicManifests.json
  - stable/2024-01-01/applicationSecurityGroup.json
  - stable/2024-01-01/availableDelegations.json
  - stable/2024-01-01/availableServiceAliases.json
  - stable/2024-01-01/azureFirewall.json
  - stable/2024-01-01/azureFirewallFqdnTag.json
  - stable/2024-01-01/azureWebCategory.json
  - stable/2024-01-01/bastionHost.json
  - stable/2024-01-01/checkDnsAvailability.json
  - stable/2024-01-01/cloudServiceNetworkInterface.json
  - stable/2024-01-01/cloudServicePublicIpAddress.json
  - stable/2024-01-01/cloudServiceSwap.json
  - stable/2024-01-01/customIpPrefix.json
  - stable/2024-01-01/ddosCustomPolicy.json
  - stable/2024-01-01/ddosProtectionPlan.json
  - stable/2024-01-01/dscpConfiguration.json
  - stable/2024-01-01/endpointService.json
  - stable/2024-01-01/expressRouteCircuit.json
  - stable/2024-01-01/expressRouteCrossConnection.json
  - stable/2024-01-01/expressRoutePort.json
  - stable/2024-01-01/expressRouteProviderPort.json
  - stable/2024-01-01/firewallPolicy.json
  - stable/2024-01-01/ipAllocation.json
  - stable/2024-01-01/ipGroups.json
  - stable/2024-01-01/loadBalancer.json
  - stable/2024-01-01/natGateway.json
  - stable/2024-01-01/network.json
  - stable/2024-01-01/networkInterface.json
  - stable/2024-01-01/networkManagerActiveConfiguration.json
  - stable/2024-01-01/networkManagerConnection.json
  - stable/2024-01-01/networkManagerConnectivityConfiguration.json
  - stable/2024-01-01/networkManagerEffectiveConfiguration.json
  - stable/2024-01-01/networkManagerGroup.json
  - stable/2024-01-01/networkManagerScopeConnection.json
  - stable/2024-01-01/networkProfile.json
  - stable/2024-01-01/networkSecurityGroup.json
  - stable/2024-01-01/networkVirtualAppliance.json
  - stable/2024-01-01/networkWatcher.json
  - stable/2024-01-01/operation.json
  - stable/2024-01-01/privateEndpoint.json
  - stable/2024-01-01/privateLinkService.json
  - stable/2024-01-01/publicIpAddress.json
  - stable/2024-01-01/publicIpPrefix.json
  - stable/2024-01-01/routeFilter.json
  - stable/2024-01-01/routeTable.json
  - stable/2024-01-01/securityPartnerProvider.json
  - stable/2024-01-01/serviceCommunity.json
  - stable/2024-01-01/serviceEndpointPolicy.json
  - stable/2024-01-01/serviceTags.json
  - stable/2024-01-01/usage.json
  - stable/2024-01-01/virtualNetwork.json
  - stable/2024-01-01/virtualNetworkGateway.json
  - stable/2024-01-01/virtualNetworkTap.json
  - stable/2024-01-01/virtualRouter.json
  - stable/2024-01-01/virtualWan.json
  - stable/2024-01-01/vmssNetworkInterface.json
  - stable/2024-01-01/vmssPublicIpAddress.json
  - stable/2024-01-01/webapplicationfirewall.json

suppressions:
  - code: ImplementPrivateEndpointAPIs
    from: networkVerifier.json
    reason: False alarm.
  - code: ImplementPrivateEndpointAPIs
    from: ipAddressManager.json
    reason: False alarm.
  - code: ImplementPrivateEndpointAPIs
    from: networkManagerSecurityAdminConfiguration.json
    reason: False alarm.
  - code: MissingSegmentsInNestedResourceListOperation
    from: networkVerifier.json
    reason: False alarm.
  - code: MissingSegmentsInNestedResourceListOperation
    from: ipAddressManager.json
    reason: False alarm.
  - code: MissingSegmentsInNestedResourceListOperation
    from: networkManagerSecurityAdminConfiguration.json
    reason: False alarm.
  - code: PatchIdentityProperty
    reason: False alarm.
  - code: BodyTopLevelProperties
    from: networkVerifier.json
    reason: Bug.
  - code: BodyTopLevelProperties
    from: ipAddressManager.json
    reason: Bug.
  - code: BodyTopLevelProperties
    from: networkManagerSecurityAdminConfiguration.json
    reason: Bug.
  - code: SystemDataDefinitionsCommonTypes
    from: networkVerifier.json
    reason: False alarm for common type errors.
  - code: SystemDataDefinitionsCommonTypes
    from: network.json
    reason: False alarm for common type errors.
```

### Tag: package-2024-01

These settings apply only when `--tag=package-2024-01` is specified on the command line.

```yaml $(tag) == 'package-2024-01'
input-file:
  - stable/2024-01-01/applicationGateway.json
  - stable/2024-01-01/applicationGatewayWafDynamicManifests.json
  - stable/2024-01-01/applicationSecurityGroup.json
  - stable/2024-01-01/availableDelegations.json
  - stable/2024-01-01/availableServiceAliases.json
  - stable/2024-01-01/azureFirewall.json
  - stable/2024-01-01/azureFirewallFqdnTag.json
  - stable/2024-01-01/azureWebCategory.json
  - stable/2024-01-01/bastionHost.json
  - stable/2024-01-01/checkDnsAvailability.json
  - stable/2024-01-01/cloudServiceNetworkInterface.json
  - stable/2024-01-01/cloudServicePublicIpAddress.json
  - stable/2024-01-01/cloudServiceSwap.json
  - stable/2024-01-01/customIpPrefix.json
  - stable/2024-01-01/ddosCustomPolicy.json
  - stable/2024-01-01/ddosProtectionPlan.json
  - stable/2024-01-01/dscpConfiguration.json
  - stable/2024-01-01/endpointService.json
  - stable/2024-01-01/expressRouteCircuit.json
  - stable/2024-01-01/expressRouteCrossConnection.json
  - stable/2024-01-01/expressRoutePort.json
  - stable/2024-01-01/expressRouteProviderPort.json
  - stable/2024-01-01/firewallPolicy.json
  - stable/2024-01-01/ipAllocation.json
  - stable/2024-01-01/ipGroups.json
  - stable/2024-01-01/loadBalancer.json
  - stable/2024-01-01/natGateway.json
  - stable/2024-01-01/network.json
  - stable/2024-01-01/networkInterface.json
  - stable/2024-01-01/networkManager.json
  - stable/2024-01-01/networkManagerActiveConfiguration.json
  - stable/2024-01-01/networkManagerConnection.json
  - stable/2024-01-01/networkManagerConnectivityConfiguration.json
  - stable/2024-01-01/networkManagerEffectiveConfiguration.json
  - stable/2024-01-01/networkManagerGroup.json
  - stable/2024-01-01/networkManagerScopeConnection.json
  - stable/2024-01-01/networkManagerSecurityAdminConfiguration.json
  - stable/2024-01-01/networkProfile.json
  - stable/2024-01-01/networkSecurityGroup.json
  - stable/2024-01-01/networkVirtualAppliance.json
  - stable/2024-01-01/networkWatcher.json
  - stable/2024-01-01/operation.json
  - stable/2024-01-01/privateEndpoint.json
  - stable/2024-01-01/privateLinkService.json
  - stable/2024-01-01/publicIpAddress.json
  - stable/2024-01-01/publicIpPrefix.json
  - stable/2024-01-01/routeFilter.json
  - stable/2024-01-01/routeTable.json
  - stable/2024-01-01/securityPartnerProvider.json
  - stable/2024-01-01/serviceCommunity.json
  - stable/2024-01-01/serviceEndpointPolicy.json
  - stable/2024-01-01/serviceTags.json
  - stable/2024-01-01/usage.json
  - stable/2024-01-01/virtualNetwork.json
  - stable/2024-01-01/virtualNetworkGateway.json
  - stable/2024-01-01/virtualNetworkTap.json
  - stable/2024-01-01/virtualRouter.json
  - stable/2024-01-01/virtualWan.json
  - stable/2024-01-01/vmssNetworkInterface.json
  - stable/2024-01-01/vmssPublicIpAddress.json
  - stable/2024-01-01/webapplicationfirewall.json

suppressions:
  - code: ImplementPrivateEndpointAPIs
    reason: False alarm.
  - code: PatchIdentityProperty
    reason: False alarm.
```

### Tag: package-2023-11-preview

These settings apply only when `--tag=package-2023-11-preview` is specified on the command line.

```yaml $(tag) == 'package-2023-11-preview'
input-file:
  - preview/2022-02-01-preview/networkManagerSecurityUserConfiguration.json
  - preview/2023-03-01-preview/networkManagerRoutingConfiguration.json
  - stable/2023-11-01/applicationGateway.json
  - stable/2023-11-01/applicationGatewayWafDynamicManifests.json
  - stable/2023-11-01/applicationSecurityGroup.json
  - stable/2023-11-01/availableDelegations.json
  - stable/2023-11-01/availableServiceAliases.json
  - stable/2023-11-01/azureFirewall.json
  - stable/2023-11-01/azureFirewallFqdnTag.json
  - stable/2023-11-01/azureWebCategory.json
  - stable/2023-11-01/bastionHost.json
  - stable/2023-11-01/checkDnsAvailability.json
  - stable/2023-11-01/cloudServiceNetworkInterface.json
  - stable/2023-11-01/cloudServicePublicIpAddress.json
  - stable/2023-11-01/cloudServiceSwap.json
  - stable/2023-11-01/customIpPrefix.json
  - stable/2023-11-01/ddosCustomPolicy.json
  - stable/2023-11-01/ddosProtectionPlan.json
  - stable/2023-11-01/dscpConfiguration.json
  - stable/2023-11-01/endpointService.json
  - stable/2023-11-01/expressRouteCircuit.json
  - stable/2023-11-01/expressRouteCrossConnection.json
  - stable/2023-11-01/expressRoutePort.json
  - stable/2023-11-01/expressRouteProviderPort.json
  - stable/2023-11-01/firewallPolicy.json
  - stable/2023-11-01/ipAllocation.json
  - stable/2023-11-01/ipGroups.json
  - stable/2023-11-01/loadBalancer.json
  - stable/2023-11-01/natGateway.json
  - stable/2023-11-01/network.json
  - stable/2023-11-01/networkInterface.json
  - stable/2023-11-01/networkManager.json
  - stable/2023-11-01/networkManagerActiveConfiguration.json
  - stable/2023-11-01/networkManagerConnection.json
  - stable/2023-11-01/networkManagerConnectivityConfiguration.json
  - stable/2023-11-01/networkManagerEffectiveConfiguration.json
  - stable/2023-11-01/networkManagerGroup.json
  - stable/2023-11-01/networkManagerScopeConnection.json
  - stable/2023-11-01/networkManagerSecurityAdminConfiguration.json
  - stable/2023-11-01/networkProfile.json
  - stable/2023-11-01/networkSecurityGroup.json
  - stable/2023-11-01/networkVirtualAppliance.json
  - stable/2023-11-01/networkWatcher.json
  - stable/2023-11-01/operation.json
  - stable/2023-11-01/privateEndpoint.json
  - stable/2023-11-01/privateLinkService.json
  - stable/2023-11-01/publicIpAddress.json
  - stable/2023-11-01/publicIpPrefix.json
  - stable/2023-11-01/routeFilter.json
  - stable/2023-11-01/routeTable.json
  - stable/2023-11-01/securityPartnerProvider.json
  - stable/2023-11-01/serviceCommunity.json
  - stable/2023-11-01/serviceEndpointPolicy.json
  - stable/2023-11-01/serviceTags.json
  - stable/2023-11-01/usage.json
  - stable/2023-11-01/virtualNetwork.json
  - stable/2023-11-01/virtualNetworkGateway.json
  - stable/2023-11-01/virtualNetworkTap.json
  - stable/2023-11-01/virtualRouter.json
  - stable/2023-11-01/virtualWan.json
  - stable/2023-11-01/vmssNetworkInterface.json
  - stable/2023-11-01/vmssPublicIpAddress.json
  - stable/2023-11-01/webapplicationfirewall.json
```

### Tag: package-2023-11

These settings apply only when `--tag=package-2023-11` is specified on the command line.

```yaml $(tag) == 'package-2023-11'
input-file:
  - stable/2023-11-01/applicationGateway.json
  - stable/2023-11-01/applicationGatewayWafDynamicManifests.json
  - stable/2023-11-01/applicationSecurityGroup.json
  - stable/2023-11-01/availableDelegations.json
  - stable/2023-11-01/availableServiceAliases.json
  - stable/2023-11-01/azureFirewall.json
  - stable/2023-11-01/azureFirewallFqdnTag.json
  - stable/2023-11-01/azureWebCategory.json
  - stable/2023-11-01/bastionHost.json
  - stable/2023-11-01/checkDnsAvailability.json
  - stable/2023-11-01/cloudServiceNetworkInterface.json
  - stable/2023-11-01/cloudServicePublicIpAddress.json
  - stable/2023-11-01/cloudServiceSwap.json
  - stable/2023-11-01/customIpPrefix.json
  - stable/2023-11-01/ddosCustomPolicy.json
  - stable/2023-11-01/ddosProtectionPlan.json
  - stable/2023-11-01/dscpConfiguration.json
  - stable/2023-11-01/endpointService.json
  - stable/2023-11-01/expressRouteCircuit.json
  - stable/2023-11-01/expressRouteCrossConnection.json
  - stable/2023-11-01/expressRoutePort.json
  - stable/2023-11-01/expressRouteProviderPort.json
  - stable/2023-11-01/firewallPolicy.json
  - stable/2023-11-01/ipAllocation.json
  - stable/2023-11-01/ipGroups.json
  - stable/2023-11-01/loadBalancer.json
  - stable/2023-11-01/natGateway.json
  - stable/2023-11-01/network.json
  - stable/2023-11-01/networkInterface.json
  - stable/2023-11-01/networkManager.json
  - stable/2023-11-01/networkManagerActiveConfiguration.json
  - stable/2023-11-01/networkManagerConnection.json
  - stable/2023-11-01/networkManagerConnectivityConfiguration.json
  - stable/2023-11-01/networkManagerEffectiveConfiguration.json
  - stable/2023-11-01/networkManagerGroup.json
  - stable/2023-11-01/networkManagerScopeConnection.json
  - stable/2023-11-01/networkManagerSecurityAdminConfiguration.json
  - stable/2023-11-01/networkProfile.json
  - stable/2023-11-01/networkSecurityGroup.json
  - stable/2023-11-01/networkVirtualAppliance.json
  - stable/2023-11-01/networkWatcher.json
  - stable/2023-11-01/operation.json
  - stable/2023-11-01/privateEndpoint.json
  - stable/2023-11-01/privateLinkService.json
  - stable/2023-11-01/publicIpAddress.json
  - stable/2023-11-01/publicIpPrefix.json
  - stable/2023-11-01/routeFilter.json
  - stable/2023-11-01/routeTable.json
  - stable/2023-11-01/securityPartnerProvider.json
  - stable/2023-11-01/serviceCommunity.json
  - stable/2023-11-01/serviceEndpointPolicy.json
  - stable/2023-11-01/serviceTags.json
  - stable/2023-11-01/usage.json
  - stable/2023-11-01/virtualNetwork.json
  - stable/2023-11-01/virtualNetworkGateway.json
  - stable/2023-11-01/virtualNetworkTap.json
  - stable/2023-11-01/virtualRouter.json
  - stable/2023-11-01/virtualWan.json
  - stable/2023-11-01/vmssNetworkInterface.json
  - stable/2023-11-01/vmssPublicIpAddress.json
  - stable/2023-11-01/webapplicationfirewall.json
```

### Tag: package-2023-09

These settings apply only when `--tag=package-2023-09` is specified on the command line.

```yaml $(tag) == 'package-2023-09'
input-file:
  - stable/2023-09-01/applicationGateway.json
  - stable/2023-09-01/applicationGatewayWafDynamicManifests.json
  - stable/2023-09-01/applicationSecurityGroup.json
  - stable/2023-09-01/availableDelegations.json
  - stable/2023-09-01/availableServiceAliases.json
  - stable/2023-09-01/azureFirewall.json
  - stable/2023-09-01/azureFirewallFqdnTag.json
  - stable/2023-09-01/azureWebCategory.json
  - stable/2023-09-01/bastionHost.json
  - stable/2023-09-01/checkDnsAvailability.json
  - stable/2023-09-01/cloudServiceNetworkInterface.json
  - stable/2023-09-01/cloudServicePublicIpAddress.json
  - stable/2023-09-01/cloudServiceSwap.json
  - stable/2023-09-01/customIpPrefix.json
  - stable/2023-09-01/ddosCustomPolicy.json
  - stable/2023-09-01/ddosProtectionPlan.json
  - stable/2023-09-01/dscpConfiguration.json
  - stable/2023-09-01/endpointService.json
  - stable/2023-09-01/expressRouteCircuit.json
  - stable/2023-09-01/expressRouteCrossConnection.json
  - stable/2023-09-01/expressRoutePort.json
  - stable/2023-09-01/expressRouteProviderPort.json
  - stable/2023-09-01/firewallPolicy.json
  - stable/2023-09-01/ipAllocation.json
  - stable/2023-09-01/ipGroups.json
  - stable/2023-09-01/loadBalancer.json
  - stable/2023-09-01/natGateway.json
  - stable/2023-09-01/network.json
  - stable/2023-09-01/networkInterface.json
  - stable/2023-09-01/networkManager.json
  - stable/2023-09-01/networkManagerActiveConfiguration.json
  - stable/2023-09-01/networkManagerConnection.json
  - stable/2023-09-01/networkManagerConnectivityConfiguration.json
  - stable/2023-09-01/networkManagerEffectiveConfiguration.json
  - stable/2023-09-01/networkManagerGroup.json
  - stable/2023-09-01/networkManagerScopeConnection.json
  - stable/2023-09-01/networkManagerSecurityAdminConfiguration.json
  - stable/2023-09-01/networkProfile.json
  - stable/2023-09-01/networkSecurityGroup.json
  - stable/2023-09-01/networkVirtualAppliance.json
  - stable/2023-09-01/networkWatcher.json
  - stable/2023-09-01/operation.json
  - stable/2023-09-01/privateEndpoint.json
  - stable/2023-09-01/privateLinkService.json
  - stable/2023-09-01/publicIpAddress.json
  - stable/2023-09-01/publicIpPrefix.json
  - stable/2023-09-01/routeFilter.json
  - stable/2023-09-01/routeTable.json
  - stable/2023-09-01/securityPartnerProvider.json
  - stable/2023-09-01/serviceCommunity.json
  - stable/2023-09-01/serviceEndpointPolicy.json
  - stable/2023-09-01/serviceTags.json
  - stable/2023-09-01/usage.json
  - stable/2023-09-01/virtualNetwork.json
  - stable/2023-09-01/virtualNetworkGateway.json
  - stable/2023-09-01/virtualNetworkTap.json
  - stable/2023-09-01/virtualRouter.json
  - stable/2023-09-01/virtualWan.json
  - stable/2023-09-01/vmssNetworkInterface.json
  - stable/2023-09-01/vmssPublicIpAddress.json
  - stable/2023-09-01/webapplicationfirewall.json
```

### Tag: package-2023-08-preview

These settings apply only when `--tag=package-2023-08-preview` is specified on the command line.

```yaml $(tag) == 'package-2023-08-preview'
input-file:
  - preview/2023-08-01-preview/network.json
  - preview/2023-08-01-preview/networkSecurityPerimeter.json
```

### Tag: package-2023-07-preview

These settings apply only when `--tag=package-2023-07-preview` is specified on the command line.

```yaml $(tag) == 'package-2023-07-preview'
input-file:
  - preview/2023-07-01-preview/network.json
  - preview/2023-07-01-preview/networkSecurityPerimeter.json
```

### Tag: package-2023-06

These settings apply only when `--tag=package-2023-06` is specified on the command line.

```yaml $(tag) == 'package-2023-06'
input-file:
  - stable/2023-06-01/applicationGateway.json
  - stable/2023-06-01/applicationGatewayWafDynamicManifests.json
  - stable/2023-06-01/applicationSecurityGroup.json
  - stable/2023-06-01/availableDelegations.json
  - stable/2023-06-01/availableServiceAliases.json
  - stable/2023-06-01/azureFirewall.json
  - stable/2023-06-01/azureFirewallFqdnTag.json
  - stable/2023-06-01/azureWebCategory.json
  - stable/2023-06-01/bastionHost.json
  - stable/2023-06-01/checkDnsAvailability.json
  - stable/2023-06-01/cloudServiceNetworkInterface.json
  - stable/2023-06-01/cloudServicePublicIpAddress.json
  - stable/2023-06-01/cloudServiceSwap.json
  - stable/2023-06-01/customIpPrefix.json
  - stable/2023-06-01/ddosCustomPolicy.json
  - stable/2023-06-01/ddosProtectionPlan.json
  - stable/2023-06-01/dscpConfiguration.json
  - stable/2023-06-01/endpointService.json
  - stable/2023-06-01/expressRouteCircuit.json
  - stable/2023-06-01/expressRouteCrossConnection.json
  - stable/2023-06-01/expressRoutePort.json
  - stable/2023-06-01/expressRouteProviderPort.json
  - stable/2023-06-01/firewallPolicy.json
  - stable/2023-06-01/ipAllocation.json
  - stable/2023-06-01/ipGroups.json
  - stable/2023-06-01/loadBalancer.json
  - stable/2023-06-01/natGateway.json
  - stable/2023-06-01/network.json
  - stable/2023-06-01/networkInterface.json
  - stable/2023-06-01/networkManager.json
  - stable/2023-06-01/networkManagerActiveConfiguration.json
  - stable/2023-06-01/networkManagerConnection.json
  - stable/2023-06-01/networkManagerConnectivityConfiguration.json
  - stable/2023-06-01/networkManagerEffectiveConfiguration.json
  - stable/2023-06-01/networkManagerGroup.json
  - stable/2023-06-01/networkManagerScopeConnection.json
  - stable/2023-06-01/networkManagerSecurityAdminConfiguration.json
  - stable/2023-06-01/networkProfile.json
  - stable/2023-06-01/networkSecurityGroup.json
  - stable/2023-06-01/networkVirtualAppliance.json
  - stable/2023-06-01/networkWatcher.json
  - stable/2023-06-01/operation.json
  - stable/2023-06-01/privateEndpoint.json
  - stable/2023-06-01/privateLinkService.json
  - stable/2023-06-01/publicIpAddress.json
  - stable/2023-06-01/publicIpPrefix.json
  - stable/2023-06-01/routeFilter.json
  - stable/2023-06-01/routeTable.json
  - stable/2023-06-01/securityPartnerProvider.json
  - stable/2023-06-01/serviceCommunity.json
  - stable/2023-06-01/serviceEndpointPolicy.json
  - stable/2023-06-01/serviceTags.json
  - stable/2023-06-01/usage.json
  - stable/2023-06-01/virtualNetwork.json
  - stable/2023-06-01/virtualNetworkGateway.json
  - stable/2023-06-01/virtualNetworkTap.json
  - stable/2023-06-01/virtualRouter.json
  - stable/2023-06-01/virtualWan.json
  - stable/2023-06-01/vmssNetworkInterface.json
  - stable/2023-06-01/vmssPublicIpAddress.json
  - stable/2023-06-01/webapplicationfirewall.json
```

### Tag: package-2023-05

These settings apply only when `--tag=package-2023-05` is specified on the command line.

```yaml $(tag) == 'package-2023-05'
input-file:
  - stable/2023-05-01/applicationGateway.json
  - stable/2023-05-01/applicationGatewayWafDynamicManifests.json
  - stable/2023-05-01/applicationSecurityGroup.json
  - stable/2023-05-01/availableDelegations.json
  - stable/2023-05-01/availableServiceAliases.json
  - stable/2023-05-01/azureFirewall.json
  - stable/2023-05-01/azureFirewallFqdnTag.json
  - stable/2023-05-01/azureWebCategory.json
  - stable/2023-05-01/bastionHost.json
  - stable/2023-05-01/checkDnsAvailability.json
  - stable/2023-05-01/cloudServiceNetworkInterface.json
  - stable/2023-05-01/cloudServicePublicIpAddress.json
  - stable/2023-05-01/cloudServiceSwap.json
  - stable/2023-05-01/customIpPrefix.json
  - stable/2023-05-01/ddosCustomPolicy.json
  - stable/2023-05-01/ddosProtectionPlan.json
  - stable/2023-05-01/dscpConfiguration.json
  - stable/2023-05-01/endpointService.json
  - stable/2023-05-01/expressRouteCircuit.json
  - stable/2023-05-01/expressRouteCrossConnection.json
  - stable/2023-05-01/expressRoutePort.json
  - stable/2023-05-01/expressRouteProviderPort.json
  - stable/2023-05-01/firewallPolicy.json
  - stable/2023-05-01/ipAllocation.json
  - stable/2023-05-01/ipGroups.json
  - stable/2023-05-01/loadBalancer.json
  - stable/2023-05-01/natGateway.json
  - stable/2023-05-01/network.json
  - stable/2023-05-01/networkInterface.json
  - stable/2023-05-01/networkManager.json
  - stable/2023-05-01/networkManagerActiveConfiguration.json
  - stable/2023-05-01/networkManagerConnection.json
  - stable/2023-05-01/networkManagerConnectivityConfiguration.json
  - stable/2023-05-01/networkManagerEffectiveConfiguration.json
  - stable/2023-05-01/networkManagerGroup.json
  - stable/2023-05-01/networkManagerScopeConnection.json
  - stable/2023-05-01/networkManagerSecurityAdminConfiguration.json
  - stable/2023-05-01/networkProfile.json
  - stable/2023-05-01/networkSecurityGroup.json
  - stable/2023-05-01/networkVirtualAppliance.json
  - stable/2023-05-01/networkWatcher.json
  - stable/2023-05-01/operation.json
  - stable/2023-05-01/privateEndpoint.json
  - stable/2023-05-01/privateLinkService.json
  - stable/2023-05-01/publicIpAddress.json
  - stable/2023-05-01/publicIpPrefix.json
  - stable/2023-05-01/routeFilter.json
  - stable/2023-05-01/routeTable.json
  - stable/2023-05-01/securityPartnerProvider.json
  - stable/2023-05-01/serviceCommunity.json
  - stable/2023-05-01/serviceEndpointPolicy.json
  - stable/2023-05-01/serviceTags.json
  - stable/2023-05-01/usage.json
  - stable/2023-05-01/virtualNetwork.json
  - stable/2023-05-01/virtualNetworkGateway.json
  - stable/2023-05-01/virtualNetworkTap.json
  - stable/2023-05-01/virtualRouter.json
  - stable/2023-05-01/virtualWan.json
  - stable/2023-05-01/vmssNetworkInterface.json
  - stable/2023-05-01/vmssPublicIpAddress.json
  - stable/2023-05-01/webapplicationfirewall.json
```

### Tag: package-2023-03-preview

These settings apply only when `--tag=package-2023-03-preview` is specified on the command line.

```yaml $(tag) == 'package-2023-03-preview'
input-file:
  - preview/2023-03-01-preview/network.json
  - preview/2023-03-01-preview/networkManagerRoutingConfiguration.json
  - stable/2023-04-01/applicationGateway.json
  - stable/2023-04-01/applicationGatewayWafDynamicManifests.json
  - stable/2023-04-01/applicationSecurityGroup.json
  - stable/2023-04-01/availableDelegations.json
  - stable/2023-04-01/availableServiceAliases.json
  - stable/2023-04-01/azureFirewall.json
  - stable/2023-04-01/azureFirewallFqdnTag.json
  - stable/2023-04-01/azureWebCategory.json
  - stable/2023-04-01/bastionHost.json
  - stable/2023-04-01/checkDnsAvailability.json
  - stable/2023-04-01/cloudServiceNetworkInterface.json
  - stable/2023-04-01/cloudServicePublicIpAddress.json
  - stable/2023-04-01/cloudServiceSwap.json
  - stable/2023-04-01/customIpPrefix.json
  - stable/2023-04-01/ddosCustomPolicy.json
  - stable/2023-04-01/ddosProtectionPlan.json
  - stable/2023-04-01/dscpConfiguration.json
  - stable/2023-04-01/endpointService.json
  - stable/2023-04-01/expressRouteCircuit.json
  - stable/2023-04-01/expressRouteCrossConnection.json
  - stable/2023-04-01/expressRoutePort.json
  - stable/2023-04-01/expressRouteProviderPort.json
  - stable/2023-04-01/firewallPolicy.json
  - stable/2023-04-01/ipAllocation.json
  - stable/2023-04-01/ipGroups.json
  - stable/2023-04-01/loadBalancer.json
  - stable/2023-04-01/natGateway.json
  - stable/2023-04-01/networkInterface.json
  - stable/2023-04-01/networkManager.json
  - stable/2023-04-01/networkManagerActiveConfiguration.json
  - stable/2023-04-01/networkManagerConnection.json
  - stable/2023-04-01/networkManagerConnectivityConfiguration.json
  - stable/2023-04-01/networkManagerEffectiveConfiguration.json
  - stable/2023-04-01/networkManagerGroup.json
  - stable/2023-04-01/networkManagerScopeConnection.json
  - stable/2023-04-01/networkManagerSecurityAdminConfiguration.json
  - stable/2023-04-01/networkProfile.json
  - stable/2023-04-01/networkSecurityGroup.json
  - stable/2023-04-01/networkVirtualAppliance.json
  - stable/2023-04-01/networkWatcher.json
  - stable/2023-04-01/operation.json
  - stable/2023-04-01/privateEndpoint.json
  - stable/2023-04-01/privateLinkService.json
  - stable/2023-04-01/publicIpAddress.json
  - stable/2023-04-01/publicIpPrefix.json
  - stable/2023-04-01/routeFilter.json
  - stable/2023-04-01/routeTable.json
  - stable/2023-04-01/securityPartnerProvider.json
  - stable/2023-04-01/serviceCommunity.json
  - stable/2023-04-01/serviceEndpointPolicy.json
  - stable/2023-04-01/serviceTags.json
  - stable/2023-04-01/usage.json
  - stable/2023-04-01/virtualNetwork.json
  - stable/2023-04-01/virtualNetworkGateway.json
  - stable/2023-04-01/virtualNetworkTap.json
  - stable/2023-04-01/virtualRouter.json
  - stable/2023-04-01/virtualWan.json
  - stable/2023-04-01/vmssNetworkInterface.json
  - stable/2023-04-01/vmssPublicIpAddress.json
  - stable/2023-04-01/webapplicationfirewall.json
```

### Tag: package-2023-04

These settings apply only when `--tag=package-2023-04` is specified on the command line.

```yaml $(tag) == 'package-2023-04'
input-file:
  - stable/2023-04-01/applicationGateway.json
  - stable/2023-04-01/applicationGatewayWafDynamicManifests.json
  - stable/2023-04-01/applicationSecurityGroup.json
  - stable/2023-04-01/availableDelegations.json
  - stable/2023-04-01/availableServiceAliases.json
  - stable/2023-04-01/azureFirewall.json
  - stable/2023-04-01/azureFirewallFqdnTag.json
  - stable/2023-04-01/azureWebCategory.json
  - stable/2023-04-01/bastionHost.json
  - stable/2023-04-01/checkDnsAvailability.json
  - stable/2023-04-01/cloudServiceNetworkInterface.json
  - stable/2023-04-01/cloudServicePublicIpAddress.json
  - stable/2023-04-01/cloudServiceSwap.json
  - stable/2023-04-01/customIpPrefix.json
  - stable/2023-04-01/ddosCustomPolicy.json
  - stable/2023-04-01/ddosProtectionPlan.json
  - stable/2023-04-01/dscpConfiguration.json
  - stable/2023-04-01/endpointService.json
  - stable/2023-04-01/expressRouteCircuit.json
  - stable/2023-04-01/expressRouteCrossConnection.json
  - stable/2023-04-01/expressRoutePort.json
  - stable/2023-04-01/expressRouteProviderPort.json
  - stable/2023-04-01/firewallPolicy.json
  - stable/2023-04-01/ipAllocation.json
  - stable/2023-04-01/ipGroups.json
  - stable/2023-04-01/loadBalancer.json
  - stable/2023-04-01/natGateway.json
  - stable/2023-04-01/network.json
  - stable/2023-04-01/networkInterface.json
  - stable/2023-04-01/networkManager.json
  - stable/2023-04-01/networkManagerActiveConfiguration.json
  - stable/2023-04-01/networkManagerConnection.json
  - stable/2023-04-01/networkManagerConnectivityConfiguration.json
  - stable/2023-04-01/networkManagerEffectiveConfiguration.json
  - stable/2023-04-01/networkManagerGroup.json
  - stable/2023-04-01/networkManagerScopeConnection.json
  - stable/2023-04-01/networkManagerSecurityAdminConfiguration.json
  - stable/2023-04-01/networkProfile.json
  - stable/2023-04-01/networkSecurityGroup.json
  - stable/2023-04-01/networkVirtualAppliance.json
  - stable/2023-04-01/networkWatcher.json
  - stable/2023-04-01/operation.json
  - stable/2023-04-01/privateEndpoint.json
  - stable/2023-04-01/privateLinkService.json
  - stable/2023-04-01/publicIpAddress.json
  - stable/2023-04-01/publicIpPrefix.json
  - stable/2023-04-01/routeFilter.json
  - stable/2023-04-01/routeTable.json
  - stable/2023-04-01/securityPartnerProvider.json
  - stable/2023-04-01/serviceCommunity.json
  - stable/2023-04-01/serviceEndpointPolicy.json
  - stable/2023-04-01/serviceTags.json
  - stable/2023-04-01/usage.json
  - stable/2023-04-01/virtualNetwork.json
  - stable/2023-04-01/virtualNetworkGateway.json
  - stable/2023-04-01/virtualNetworkTap.json
  - stable/2023-04-01/virtualRouter.json
  - stable/2023-04-01/virtualWan.json
  - stable/2023-04-01/vmssNetworkInterface.json
  - stable/2023-04-01/vmssPublicIpAddress.json
  - stable/2023-04-01/webapplicationfirewall.json
```

### Tag: package-2023-02

These settings apply only when `--tag=package-2023-02` is specified on the command line.

```yaml $(tag) == 'package-2023-02'
input-file:
  - stable/2023-02-01/applicationGateway.json
  - stable/2023-02-01/applicationGatewayWafDynamicManifests.json
  - stable/2023-02-01/applicationSecurityGroup.json
  - stable/2023-02-01/availableDelegations.json
  - stable/2023-02-01/availableServiceAliases.json
  - stable/2023-02-01/azureFirewall.json
  - stable/2023-02-01/azureFirewallFqdnTag.json
  - stable/2023-02-01/azureWebCategory.json
  - stable/2023-02-01/bastionHost.json
  - stable/2023-02-01/checkDnsAvailability.json
  - stable/2023-02-01/cloudServiceNetworkInterface.json
  - stable/2023-02-01/cloudServicePublicIpAddress.json
  - stable/2023-02-01/cloudServiceSwap.json
  - stable/2023-02-01/customIpPrefix.json
  - stable/2023-02-01/ddosCustomPolicy.json
  - stable/2023-02-01/ddosProtectionPlan.json
  - stable/2023-02-01/dscpConfiguration.json
  - stable/2023-02-01/endpointService.json
  - stable/2023-02-01/expressRouteCircuit.json
  - stable/2023-02-01/expressRouteCrossConnection.json
  - stable/2023-02-01/expressRoutePort.json
  - stable/2023-02-01/expressRouteProviderPort.json
  - stable/2023-02-01/firewallPolicy.json
  - stable/2023-02-01/ipAllocation.json
  - stable/2023-02-01/ipGroups.json
  - stable/2023-02-01/loadBalancer.json
  - stable/2023-02-01/natGateway.json
  - stable/2023-02-01/network.json
  - stable/2023-02-01/networkInterface.json
  - stable/2023-02-01/networkManager.json
  - stable/2023-02-01/networkManagerActiveConfiguration.json
  - stable/2023-02-01/networkManagerConnection.json
  - stable/2023-02-01/networkManagerConnectivityConfiguration.json
  - stable/2023-02-01/networkManagerEffectiveConfiguration.json
  - stable/2023-02-01/networkManagerGroup.json
  - stable/2023-02-01/networkManagerScopeConnection.json
  - stable/2023-02-01/networkManagerSecurityAdminConfiguration.json
  - stable/2023-02-01/networkProfile.json
  - stable/2023-02-01/networkSecurityGroup.json
  - stable/2023-02-01/networkVirtualAppliance.json
  - stable/2023-02-01/networkWatcher.json
  - stable/2023-02-01/operation.json
  - stable/2023-02-01/privateEndpoint.json
  - stable/2023-02-01/privateLinkService.json
  - stable/2023-02-01/publicIpAddress.json
  - stable/2023-02-01/publicIpPrefix.json
  - stable/2023-02-01/routeFilter.json
  - stable/2023-02-01/routeTable.json
  - stable/2023-02-01/securityPartnerProvider.json
  - stable/2023-02-01/serviceCommunity.json
  - stable/2023-02-01/serviceEndpointPolicy.json
  - stable/2023-02-01/serviceTags.json
  - stable/2023-02-01/usage.json
  - stable/2023-02-01/virtualNetwork.json
  - stable/2023-02-01/virtualNetworkGateway.json
  - stable/2023-02-01/virtualNetworkTap.json
  - stable/2023-02-01/virtualRouter.json
  - stable/2023-02-01/virtualWan.json
  - stable/2023-02-01/vmssNetworkInterface.json
  - stable/2023-02-01/vmssPublicIpAddress.json
  - stable/2023-02-01/webapplicationfirewall.json
```

### Tag: package-2022-06-preview

These settings apply only when `--tag=package-2022-06-preview` is specified on the command line.

```yaml $(tag) == 'package-2022-06-preview'
input-file:
  - preview/2022-06-01-preview/network.json
  - preview/2022-06-01-preview/networkManagerGroupMembership.json
  - stable/2022-07-01/applicationGateway.json
  - stable/2022-07-01/applicationGatewayWafDynamicManifests.json
  - stable/2022-07-01/applicationSecurityGroup.json
  - stable/2022-07-01/availableDelegations.json
  - stable/2022-07-01/availableServiceAliases.json
  - stable/2022-07-01/azureFirewall.json
  - stable/2022-07-01/azureFirewallFqdnTag.json
  - stable/2022-07-01/azureWebCategory.json
  - stable/2022-07-01/bastionHost.json
  - stable/2022-07-01/checkDnsAvailability.json
  - stable/2022-07-01/cloudServiceNetworkInterface.json
  - stable/2022-07-01/cloudServicePublicIpAddress.json
  - stable/2022-07-01/cloudServiceSwap.json
  - stable/2022-07-01/customIpPrefix.json
  - stable/2022-07-01/ddosCustomPolicy.json
  - stable/2022-07-01/ddosProtectionPlan.json
  - stable/2022-07-01/dscpConfiguration.json
  - stable/2022-07-01/endpointService.json
  - stable/2022-07-01/expressRouteCircuit.json
  - stable/2022-07-01/expressRouteCrossConnection.json
  - stable/2022-07-01/expressRoutePort.json
  - stable/2022-07-01/expressRouteProviderPort.json
  - stable/2022-07-01/firewallPolicy.json
  - stable/2022-07-01/ipAllocation.json
  - stable/2022-07-01/ipGroups.json
  - stable/2022-07-01/loadBalancer.json
  - stable/2022-07-01/natGateway.json
  - stable/2022-07-01/network.json
  - stable/2022-07-01/networkInterface.json
  - stable/2022-07-01/networkManager.json
  - stable/2022-07-01/networkManagerActiveConfiguration.json
  - stable/2022-07-01/networkManagerConnection.json
  - stable/2022-07-01/networkManagerConnectivityConfiguration.json
  - stable/2022-07-01/networkManagerEffectiveConfiguration.json
  - stable/2022-07-01/networkManagerGroup.json
  - stable/2022-07-01/networkManagerScopeConnection.json
  - stable/2022-07-01/networkManagerSecurityAdminConfiguration.json
  - stable/2022-07-01/networkProfile.json
  - stable/2022-07-01/networkSecurityGroup.json
  - stable/2022-07-01/networkVirtualAppliance.json
  - stable/2022-07-01/networkWatcher.json
  - stable/2022-07-01/operation.json
  - stable/2022-07-01/privateEndpoint.json
  - stable/2022-07-01/privateLinkService.json
  - stable/2022-07-01/publicIpAddress.json
  - stable/2022-07-01/publicIpPrefix.json
  - stable/2022-07-01/routeFilter.json
  - stable/2022-07-01/routeTable.json
  - stable/2022-07-01/securityPartnerProvider.json
  - stable/2022-07-01/serviceCommunity.json
  - stable/2022-07-01/serviceEndpointPolicy.json
  - stable/2022-07-01/serviceTags.json
  - stable/2022-07-01/usage.json
  - stable/2022-07-01/virtualNetwork.json
  - stable/2022-07-01/virtualNetworkGateway.json
  - stable/2022-07-01/virtualNetworkTap.json
  - stable/2022-07-01/virtualRouter.json
  - stable/2022-07-01/virtualWan.json
  - stable/2022-07-01/vmssNetworkInterface.json
  - stable/2022-07-01/vmssPublicIpAddress.json
  - stable/2022-07-01/webapplicationfirewall.json
```

### Tag: package-2022-11

These settings apply only when `--tag=package-2022-11` is specified on the command line.

```yaml $(tag) == 'package-2022-11'
input-file:
  - stable/2022-11-01/applicationGateway.json
  - stable/2022-11-01/applicationGatewayWafDynamicManifests.json
  - stable/2022-11-01/applicationSecurityGroup.json
  - stable/2022-11-01/availableDelegations.json
  - stable/2022-11-01/availableServiceAliases.json
  - stable/2022-11-01/azureFirewall.json
  - stable/2022-11-01/azureFirewallFqdnTag.json
  - stable/2022-11-01/azureWebCategory.json
  - stable/2022-11-01/bastionHost.json
  - stable/2022-11-01/checkDnsAvailability.json
  - stable/2022-11-01/cloudServiceNetworkInterface.json
  - stable/2022-11-01/cloudServicePublicIpAddress.json
  - stable/2022-11-01/cloudServiceSwap.json
  - stable/2022-11-01/customIpPrefix.json
  - stable/2022-11-01/ddosCustomPolicy.json
  - stable/2022-11-01/ddosProtectionPlan.json
  - stable/2022-11-01/dscpConfiguration.json
  - stable/2022-11-01/endpointService.json
  - stable/2022-11-01/expressRouteCircuit.json
  - stable/2022-11-01/expressRouteCrossConnection.json
  - stable/2022-11-01/expressRoutePort.json
  - stable/2022-11-01/expressRouteProviderPort.json
  - stable/2022-11-01/firewallPolicy.json
  - stable/2022-11-01/ipAllocation.json
  - stable/2022-11-01/ipGroups.json
  - stable/2022-11-01/loadBalancer.json
  - stable/2022-11-01/natGateway.json
  - stable/2022-11-01/network.json
  - stable/2022-11-01/networkInterface.json
  - stable/2022-11-01/networkManager.json
  - stable/2022-11-01/networkManagerActiveConfiguration.json
  - stable/2022-11-01/networkManagerConnection.json
  - stable/2022-11-01/networkManagerConnectivityConfiguration.json
  - stable/2022-11-01/networkManagerEffectiveConfiguration.json
  - stable/2022-11-01/networkManagerGroup.json
  - stable/2022-11-01/networkManagerScopeConnection.json
  - stable/2022-11-01/networkManagerSecurityAdminConfiguration.json
  - stable/2022-11-01/networkProfile.json
  - stable/2022-11-01/networkSecurityGroup.json
  - stable/2022-11-01/networkVirtualAppliance.json
  - stable/2022-11-01/networkWatcher.json
  - stable/2022-11-01/operation.json
  - stable/2022-11-01/privateEndpoint.json
  - stable/2022-11-01/privateLinkService.json
  - stable/2022-11-01/publicIpAddress.json
  - stable/2022-11-01/publicIpPrefix.json
  - stable/2022-11-01/routeFilter.json
  - stable/2022-11-01/routeTable.json
  - stable/2022-11-01/securityPartnerProvider.json
  - stable/2022-11-01/serviceCommunity.json
  - stable/2022-11-01/serviceEndpointPolicy.json
  - stable/2022-11-01/serviceTags.json
  - stable/2022-11-01/usage.json
  - stable/2022-11-01/virtualNetwork.json
  - stable/2022-11-01/virtualNetworkGateway.json
  - stable/2022-11-01/virtualNetworkTap.json
  - stable/2022-11-01/virtualRouter.json
  - stable/2022-11-01/virtualWan.json
  - stable/2022-11-01/vmssNetworkInterface.json
  - stable/2022-11-01/vmssPublicIpAddress.json
  - stable/2022-11-01/webapplicationfirewall.json
```

### Tag: package-2022-09

These settings apply only when `--tag=package-2022-09` is specified on the command line.

```yaml $(tag) == 'package-2022-09'
input-file:
  - stable/2022-09-01/applicationGateway.json
  - stable/2022-09-01/applicationGatewayWafDynamicManifests.json
  - stable/2022-09-01/applicationSecurityGroup.json
  - stable/2022-09-01/availableDelegations.json
  - stable/2022-09-01/availableServiceAliases.json
  - stable/2022-09-01/azureFirewall.json
  - stable/2022-09-01/azureFirewallFqdnTag.json
  - stable/2022-09-01/azureWebCategory.json
  - stable/2022-09-01/bastionHost.json
  - stable/2022-09-01/checkDnsAvailability.json
  - stable/2022-09-01/cloudServiceNetworkInterface.json
  - stable/2022-09-01/cloudServicePublicIpAddress.json
  - stable/2022-09-01/cloudServiceSwap.json
  - stable/2022-09-01/customIpPrefix.json
  - stable/2022-09-01/ddosCustomPolicy.json
  - stable/2022-09-01/ddosProtectionPlan.json
  - stable/2022-09-01/dscpConfiguration.json
  - stable/2022-09-01/endpointService.json
  - stable/2022-09-01/expressRouteCircuit.json
  - stable/2022-09-01/expressRouteCrossConnection.json
  - stable/2022-09-01/expressRoutePort.json
  - stable/2022-09-01/expressRouteProviderPort.json
  - stable/2022-09-01/firewallPolicy.json
  - stable/2022-09-01/ipAllocation.json
  - stable/2022-09-01/ipGroups.json
  - stable/2022-09-01/loadBalancer.json
  - stable/2022-09-01/natGateway.json
  - stable/2022-09-01/network.json
  - stable/2022-09-01/networkInterface.json
  - stable/2022-09-01/networkManager.json
  - stable/2022-09-01/networkManagerActiveConfiguration.json
  - stable/2022-09-01/networkManagerConnection.json
  - stable/2022-09-01/networkManagerConnectivityConfiguration.json
  - stable/2022-09-01/networkManagerEffectiveConfiguration.json
  - stable/2022-09-01/networkManagerGroup.json
  - stable/2022-09-01/networkManagerScopeConnection.json
  - stable/2022-09-01/networkManagerSecurityAdminConfiguration.json
  - stable/2022-09-01/networkProfile.json
  - stable/2022-09-01/networkSecurityGroup.json
  - stable/2022-09-01/networkVirtualAppliance.json
  - stable/2022-09-01/networkWatcher.json
  - stable/2022-09-01/operation.json
  - stable/2022-09-01/privateEndpoint.json
  - stable/2022-09-01/privateLinkService.json
  - stable/2022-09-01/publicIpAddress.json
  - stable/2022-09-01/publicIpPrefix.json
  - stable/2022-09-01/routeFilter.json
  - stable/2022-09-01/routeTable.json
  - stable/2022-09-01/securityPartnerProvider.json
  - stable/2022-09-01/serviceCommunity.json
  - stable/2022-09-01/serviceEndpointPolicy.json
  - stable/2022-09-01/serviceTags.json
  - stable/2022-09-01/usage.json
  - stable/2022-09-01/virtualNetwork.json
  - stable/2022-09-01/virtualNetworkGateway.json
  - stable/2022-09-01/virtualNetworkTap.json
  - stable/2022-09-01/virtualRouter.json
  - stable/2022-09-01/virtualWan.json
  - stable/2022-09-01/vmssNetworkInterface.json
  - stable/2022-09-01/vmssPublicIpAddress.json
  - stable/2022-09-01/webapplicationfirewall.json
```

### Tag: package-2022-07

These settings apply only when `--tag=package-2022-07` is specified on the command line.

```yaml $(tag) == 'package-2022-07'
input-file:
  - stable/2022-07-01/applicationGateway.json
  - stable/2022-07-01/applicationGatewayWafDynamicManifests.json
  - stable/2022-07-01/applicationSecurityGroup.json
  - stable/2022-07-01/availableDelegations.json
  - stable/2022-07-01/availableServiceAliases.json
  - stable/2022-07-01/azureFirewall.json
  - stable/2022-07-01/azureFirewallFqdnTag.json
  - stable/2022-07-01/azureWebCategory.json
  - stable/2022-07-01/bastionHost.json
  - stable/2022-07-01/checkDnsAvailability.json
  - stable/2022-07-01/cloudServiceNetworkInterface.json
  - stable/2022-07-01/cloudServicePublicIpAddress.json
  - stable/2022-07-01/cloudServiceSwap.json
  - stable/2022-07-01/customIpPrefix.json
  - stable/2022-07-01/ddosCustomPolicy.json
  - stable/2022-07-01/ddosProtectionPlan.json
  - stable/2022-07-01/dscpConfiguration.json
  - stable/2022-07-01/endpointService.json
  - stable/2022-07-01/expressRouteCircuit.json
  - stable/2022-07-01/expressRouteCrossConnection.json
  - stable/2022-07-01/expressRoutePort.json
  - stable/2022-07-01/expressRouteProviderPort.json
  - stable/2022-07-01/firewallPolicy.json
  - stable/2022-07-01/ipAllocation.json
  - stable/2022-07-01/ipGroups.json
  - stable/2022-07-01/loadBalancer.json
  - stable/2022-07-01/natGateway.json
  - stable/2022-07-01/network.json
  - stable/2022-07-01/networkInterface.json
  - stable/2022-07-01/networkManager.json
  - stable/2022-07-01/networkManagerActiveConfiguration.json
  - stable/2022-07-01/networkManagerConnection.json
  - stable/2022-07-01/networkManagerConnectivityConfiguration.json
  - stable/2022-07-01/networkManagerEffectiveConfiguration.json
  - stable/2022-07-01/networkManagerGroup.json
  - stable/2022-07-01/networkManagerScopeConnection.json
  - stable/2022-07-01/networkManagerSecurityAdminConfiguration.json
  - stable/2022-07-01/networkProfile.json
  - stable/2022-07-01/networkSecurityGroup.json
  - stable/2022-07-01/networkVirtualAppliance.json
  - stable/2022-07-01/networkWatcher.json
  - stable/2022-07-01/operation.json
  - stable/2022-07-01/privateEndpoint.json
  - stable/2022-07-01/privateLinkService.json
  - stable/2022-07-01/publicIpAddress.json
  - stable/2022-07-01/publicIpPrefix.json
  - stable/2022-07-01/routeFilter.json
  - stable/2022-07-01/routeTable.json
  - stable/2022-07-01/securityPartnerProvider.json
  - stable/2022-07-01/serviceCommunity.json
  - stable/2022-07-01/serviceEndpointPolicy.json
  - stable/2022-07-01/serviceTags.json
  - stable/2022-07-01/usage.json
  - stable/2022-07-01/virtualNetwork.json
  - stable/2022-07-01/virtualNetworkGateway.json
  - stable/2022-07-01/virtualNetworkTap.json
  - stable/2022-07-01/virtualRouter.json
  - stable/2022-07-01/virtualWan.json
  - stable/2022-07-01/vmssNetworkInterface.json
  - stable/2022-07-01/vmssPublicIpAddress.json
  - stable/2022-07-01/webapplicationfirewall.json
```

### Tag: package-2022-05

These settings apply only when `--tag=package-2022-05` is specified on the command line.

```yaml $(tag) == 'package-2022-05'
input-file:
  - stable/2022-05-01/applicationGateway.json
  - stable/2022-05-01/applicationGatewayWafDynamicManifests.json
  - stable/2022-05-01/applicationSecurityGroup.json
  - stable/2022-05-01/availableDelegations.json
  - stable/2022-05-01/availableServiceAliases.json
  - stable/2022-05-01/azureFirewall.json
  - stable/2022-05-01/azureFirewallFqdnTag.json
  - stable/2022-05-01/azureWebCategory.json
  - stable/2022-05-01/bastionHost.json
  - stable/2022-05-01/checkDnsAvailability.json
  - stable/2022-05-01/cloudServiceNetworkInterface.json
  - stable/2022-05-01/cloudServicePublicIpAddress.json
  - stable/2022-05-01/customIpPrefix.json
  - stable/2022-05-01/ddosCustomPolicy.json
  - stable/2022-05-01/ddosProtectionPlan.json
  - stable/2022-05-01/dscpConfiguration.json
  - stable/2022-05-01/endpointService.json
  - stable/2022-05-01/expressRouteCircuit.json
  - stable/2022-05-01/expressRouteCrossConnection.json
  - stable/2022-05-01/expressRoutePort.json
  - stable/2022-05-01/expressRouteProviderPort.json
  - stable/2022-05-01/firewallPolicy.json
  - stable/2022-05-01/ipAllocation.json
  - stable/2022-05-01/ipGroups.json
  - stable/2022-05-01/loadBalancer.json
  - stable/2022-05-01/natGateway.json
  - stable/2022-05-01/network.json
  - stable/2022-05-01/networkInterface.json
  - stable/2022-05-01/networkManager.json
  - stable/2022-05-01/networkManagerActiveConfiguration.json
  - stable/2022-05-01/networkManagerConnection.json
  - stable/2022-05-01/networkManagerConnectivityConfiguration.json
  - stable/2022-05-01/networkManagerEffectiveConfiguration.json
  - stable/2022-05-01/networkManagerGroup.json
  - stable/2022-05-01/networkManagerScopeConnection.json
  - stable/2022-05-01/networkManagerSecurityAdminConfiguration.json
  - stable/2022-05-01/networkProfile.json
  - stable/2022-05-01/networkSecurityGroup.json
  - stable/2022-05-01/networkVirtualAppliance.json
  - stable/2022-05-01/networkWatcher.json
  - stable/2022-05-01/operation.json
  - stable/2022-05-01/privateEndpoint.json
  - stable/2022-05-01/privateLinkService.json
  - stable/2022-05-01/publicIpAddress.json
  - stable/2022-05-01/publicIpPrefix.json
  - stable/2022-05-01/routeFilter.json
  - stable/2022-05-01/routeTable.json
  - stable/2022-05-01/securityPartnerProvider.json
  - stable/2022-05-01/serviceCommunity.json
  - stable/2022-05-01/serviceEndpointPolicy.json
  - stable/2022-05-01/serviceTags.json
  - stable/2022-05-01/usage.json
  - stable/2022-05-01/virtualNetwork.json
  - stable/2022-05-01/virtualNetworkGateway.json
  - stable/2022-05-01/virtualNetworkTap.json
  - stable/2022-05-01/virtualRouter.json
  - stable/2022-05-01/virtualWan.json
  - stable/2022-05-01/vmssNetworkInterface.json
  - stable/2022-05-01/vmssPublicIpAddress.json
  - stable/2022-05-01/webapplicationfirewall.json
  - stable/2022-05-01/cloudServiceSwap.json
```

### Tag: package-2022-01

These settings apply only when `--tag=package-2022-01` is specified on the command line.

```yaml $(tag) == 'package-2022-01'
input-file:
  - stable/2022-01-01/applicationGateway.json
  - stable/2022-01-01/applicationSecurityGroup.json
  - stable/2022-01-01/availableDelegations.json
  - stable/2022-01-01/availableServiceAliases.json
  - stable/2022-01-01/azureFirewall.json
  - stable/2022-01-01/azureFirewallFqdnTag.json
  - stable/2022-01-01/azureWebCategory.json
  - stable/2022-01-01/bastionHost.json
  - stable/2022-01-01/checkDnsAvailability.json
  - stable/2022-01-01/cloudServiceNetworkInterface.json
  - stable/2022-01-01/cloudServicePublicIpAddress.json
  - stable/2022-01-01/customIpPrefix.json
  - stable/2022-01-01/ddosCustomPolicy.json
  - stable/2022-01-01/ddosProtectionPlan.json
  - stable/2022-01-01/dscpConfiguration.json
  - stable/2022-01-01/endpointService.json
  - stable/2022-01-01/expressRouteCircuit.json
  - stable/2022-01-01/expressRouteCrossConnection.json
  - stable/2022-01-01/expressRoutePort.json
  - stable/2022-01-01/firewallPolicy.json
  - stable/2022-01-01/ipAllocation.json
  - stable/2022-01-01/ipGroups.json
  - stable/2022-01-01/loadBalancer.json
  - stable/2022-01-01/natGateway.json
  - stable/2022-01-01/network.json
  - stable/2022-01-01/networkInterface.json
  - stable/2022-01-01/networkManager.json
  - stable/2022-01-01/networkManagerActiveConfiguration.json
  - stable/2022-01-01/networkManagerConnection.json
  - stable/2022-01-01/networkManagerConnectivityConfiguration.json
  - stable/2022-01-01/networkManagerEffectiveConfiguration.json
  - stable/2022-01-01/networkManagerGroup.json
  - stable/2022-01-01/networkManagerScopeConnection.json
  - stable/2022-01-01/networkManagerSecurityAdminConfiguration.json
  - stable/2022-01-01/networkProfile.json
  - stable/2022-01-01/networkSecurityGroup.json
  - stable/2022-01-01/networkVirtualAppliance.json
  - stable/2022-01-01/networkWatcher.json
  - stable/2022-01-01/operation.json
  - stable/2022-01-01/privateEndpoint.json
  - stable/2022-01-01/privateLinkService.json
  - stable/2022-01-01/publicIpAddress.json
  - stable/2022-01-01/publicIpPrefix.json
  - stable/2022-01-01/routeFilter.json
  - stable/2022-01-01/routeTable.json
  - stable/2022-01-01/securityPartnerProvider.json
  - stable/2022-01-01/serviceCommunity.json
  - stable/2022-01-01/serviceEndpointPolicy.json
  - stable/2022-01-01/serviceTags.json
  - stable/2022-01-01/usage.json
  - stable/2022-01-01/virtualNetwork.json
  - stable/2022-01-01/virtualNetworkGateway.json
  - stable/2022-01-01/virtualNetworkTap.json
  - stable/2022-01-01/virtualRouter.json
  - stable/2022-01-01/virtualWan.json
  - stable/2022-01-01/vmssNetworkInterface.json
  - stable/2022-01-01/vmssPublicIpAddress.json
  - stable/2022-01-01/webapplicationfirewall.json
  - stable/2022-01-01/expressRouteProviderPort.json
```

### Tag: package-2022-04-preview

These settings apply only when `--tag=2022-04-preview` is specified on the command line.

```yaml $(tag) == 'package-2022-04-preview'
input-file:
  - preview/2022-04-01-preview/network.json
  - preview/2022-04-01-preview/networkManager.json
  - preview/2022-04-01-preview/networkManagerActiveConfiguration.json
  - preview/2022-04-01-preview/networkManagerConnectivityConfiguration.json
  - preview/2022-04-01-preview/networkManagerEffectiveConfiguration.json
  - preview/2022-04-01-preview/networkManagerGroup.json
  - preview/2022-04-01-preview/networkManagerSecurityUserConfiguration.json
  - preview/2022-04-01-preview/networkManagerSecurityAdminConfiguration.json
  - preview/2022-04-01-preview/networkManagerConnection.json
  - preview/2022-04-01-preview/networkManagerScopeConnection.json
  - stable/2021-08-01/applicationGateway.json
  - stable/2021-08-01/applicationSecurityGroup.json
  - stable/2021-08-01/availableDelegations.json
  - stable/2021-08-01/availableServiceAliases.json
  - stable/2021-08-01/azureFirewall.json
  - stable/2021-08-01/azureFirewallFqdnTag.json
  - stable/2021-08-01/azureWebCategory.json
  - stable/2021-08-01/bastionHost.json
  - stable/2021-08-01/checkDnsAvailability.json
  - stable/2021-08-01/cloudServiceNetworkInterface.json
  - stable/2021-08-01/cloudServicePublicIpAddress.json
  - stable/2021-08-01/customIpPrefix.json
  - stable/2021-08-01/ddosCustomPolicy.json
  - stable/2021-08-01/ddosProtectionPlan.json
  - stable/2021-08-01/dscpConfiguration.json
  - stable/2021-08-01/endpointService.json
  - stable/2021-08-01/expressRouteCircuit.json
  - stable/2021-08-01/expressRouteCrossConnection.json
  - stable/2021-08-01/expressRoutePort.json
  - stable/2021-08-01/firewallPolicy.json
  - stable/2021-08-01/ipAllocation.json
  - stable/2021-08-01/ipGroups.json
  - stable/2021-08-01/loadBalancer.json
  - stable/2021-08-01/natGateway.json
  - stable/2021-08-01/network.json
  - stable/2021-08-01/networkInterface.json
  - stable/2021-08-01/networkProfile.json
  - stable/2021-08-01/networkSecurityGroup.json
  - stable/2021-08-01/networkVirtualAppliance.json
  - stable/2021-08-01/networkWatcher.json
  - stable/2021-08-01/operation.json
  - stable/2021-08-01/privateEndpoint.json
  - stable/2021-08-01/privateLinkService.json
  - stable/2021-08-01/publicIpAddress.json
  - stable/2021-08-01/publicIpPrefix.json
  - stable/2021-08-01/routeFilter.json
  - stable/2021-08-01/routeTable.json
  - stable/2021-08-01/securityPartnerProvider.json
  - stable/2021-08-01/serviceCommunity.json
  - stable/2021-08-01/serviceEndpointPolicy.json
  - stable/2021-08-01/serviceTags.json
  - stable/2021-08-01/usage.json
  - stable/2021-08-01/virtualNetwork.json
  - stable/2021-08-01/virtualNetworkGateway.json
  - stable/2021-08-01/virtualNetworkTap.json
  - stable/2021-08-01/virtualRouter.json
  - stable/2021-08-01/virtualWan.json
  - stable/2021-08-01/vmssNetworkInterface.json
  - stable/2021-08-01/vmssPublicIpAddress.json
  - stable/2021-08-01/webapplicationfirewall.json
```

### Tag: package-2022-02-preview

These settings apply only when `--tag=2022-02-preview` is specified on the command line.

```yaml $(tag) == 'package-2022-02-preview'
input-file:
  - preview/2022-02-01-preview/network.json
  - preview/2022-02-01-preview/networkManager.json
  - preview/2022-02-01-preview/networkManagerActiveConfiguration.json
  - preview/2022-02-01-preview/networkManagerConnectivityConfiguration.json
  - preview/2022-02-01-preview/networkManagerEffectiveConfiguration.json
  - preview/2022-02-01-preview/networkManagerGroup.json
  - preview/2022-02-01-preview/networkManagerSecurityUserConfiguration.json
  - preview/2022-02-01-preview/networkManagerSecurityAdminConfiguration.json
  - preview/2022-02-01-preview/networkManagerConnection.json
  - preview/2022-02-01-preview/networkManagerScopeConnection.json
  - stable/2021-05-01/applicationGateway.json
  - stable/2021-05-01/applicationSecurityGroup.json
  - stable/2021-05-01/availableDelegations.json
  - stable/2021-05-01/availableServiceAliases.json
  - stable/2021-05-01/azureFirewall.json
  - stable/2021-05-01/azureFirewallFqdnTag.json
  - stable/2021-05-01/azureWebCategory.json
  - stable/2021-05-01/bastionHost.json
  - stable/2021-05-01/checkDnsAvailability.json
  - stable/2021-05-01/cloudServiceNetworkInterface.json
  - stable/2021-05-01/cloudServicePublicIpAddress.json
  - stable/2021-05-01/customIpPrefix.json
  - stable/2021-05-01/ddosCustomPolicy.json
  - stable/2021-05-01/ddosProtectionPlan.json
  - stable/2021-05-01/dscpConfiguration.json
  - stable/2021-05-01/endpointService.json
  - stable/2021-05-01/expressRouteCircuit.json
  - stable/2021-05-01/expressRouteCrossConnection.json
  - stable/2021-05-01/expressRoutePort.json
  - stable/2021-05-01/firewallPolicy.json
  - stable/2021-05-01/ipAllocation.json
  - stable/2021-05-01/ipGroups.json
  - stable/2021-05-01/loadBalancer.json
  - stable/2021-05-01/natGateway.json
  - stable/2021-05-01/network.json
  - stable/2021-05-01/networkInterface.json
  - stable/2021-05-01/networkProfile.json
  - stable/2021-05-01/networkSecurityGroup.json
  - stable/2021-05-01/networkVirtualAppliance.json
  - stable/2021-05-01/networkWatcher.json
  - stable/2021-05-01/operation.json
  - stable/2021-05-01/privateEndpoint.json
  - stable/2021-05-01/privateLinkService.json
  - stable/2021-05-01/publicIpAddress.json
  - stable/2021-05-01/publicIpPrefix.json
  - stable/2021-05-01/routeFilter.json
  - stable/2021-05-01/routeTable.json
  - stable/2021-05-01/securityPartnerProvider.json
  - stable/2021-05-01/serviceCommunity.json
  - stable/2021-05-01/serviceEndpointPolicy.json
  - stable/2021-05-01/serviceTags.json
  - stable/2021-05-01/usage.json
  - stable/2021-05-01/virtualNetwork.json
  - stable/2021-05-01/virtualNetworkGateway.json
  - stable/2021-05-01/virtualNetworkTap.json
  - stable/2021-05-01/virtualRouter.json
  - stable/2021-05-01/virtualWan.json
  - stable/2021-05-01/vmssNetworkInterface.json
  - stable/2021-05-01/vmssPublicIpAddress.json
  - stable/2021-05-01/webapplicationfirewall.json
```

### Tag: package-2021-08

These settings apply only when `--tag=package-2021-08` is specified on the command line.

```yaml $(tag) == 'package-2021-08'
input-file:
  - stable/2021-08-01/applicationGateway.json
  - stable/2021-08-01/applicationSecurityGroup.json
  - stable/2021-08-01/availableDelegations.json
  - stable/2021-08-01/availableServiceAliases.json
  - stable/2021-08-01/azureFirewall.json
  - stable/2021-08-01/azureFirewallFqdnTag.json
  - stable/2021-08-01/azureWebCategory.json
  - stable/2021-08-01/bastionHost.json
  - stable/2021-08-01/checkDnsAvailability.json
  - stable/2021-08-01/cloudServiceNetworkInterface.json
  - stable/2021-08-01/cloudServicePublicIpAddress.json
  - stable/2021-08-01/customIpPrefix.json
  - stable/2021-08-01/ddosCustomPolicy.json
  - stable/2021-08-01/ddosProtectionPlan.json
  - stable/2021-08-01/dscpConfiguration.json
  - stable/2021-08-01/endpointService.json
  - stable/2021-08-01/expressRouteCircuit.json
  - stable/2021-08-01/expressRouteCrossConnection.json
  - stable/2021-08-01/expressRoutePort.json
  - stable/2021-08-01/firewallPolicy.json
  - stable/2021-08-01/ipAllocation.json
  - stable/2021-08-01/ipGroups.json
  - stable/2021-08-01/loadBalancer.json
  - stable/2021-08-01/natGateway.json
  - stable/2021-08-01/network.json
  - stable/2021-08-01/networkInterface.json
  - stable/2021-08-01/networkProfile.json
  - stable/2021-08-01/networkSecurityGroup.json
  - stable/2021-08-01/networkVirtualAppliance.json
  - stable/2021-08-01/networkWatcher.json
  - stable/2021-08-01/operation.json
  - stable/2021-08-01/privateEndpoint.json
  - stable/2021-08-01/privateLinkService.json
  - stable/2021-08-01/publicIpAddress.json
  - stable/2021-08-01/publicIpPrefix.json
  - stable/2021-08-01/routeFilter.json
  - stable/2021-08-01/routeTable.json
  - stable/2021-08-01/securityPartnerProvider.json
  - stable/2021-08-01/serviceCommunity.json
  - stable/2021-08-01/serviceEndpointPolicy.json
  - stable/2021-08-01/serviceTags.json
  - stable/2021-08-01/usage.json
  - stable/2021-08-01/virtualNetwork.json
  - stable/2021-08-01/virtualNetworkGateway.json
  - stable/2021-08-01/virtualNetworkTap.json
  - stable/2021-08-01/virtualRouter.json
  - stable/2021-08-01/virtualWan.json
  - stable/2021-08-01/vmssNetworkInterface.json
  - stable/2021-08-01/vmssPublicIpAddress.json
  - stable/2021-08-01/webapplicationfirewall.json
```

### Tag: package-2021-05-preview

These settings apply only when `--tag=2021-05-preview` is specified on the command line.

```yaml $(tag) == 'package-2021-05-preview'
input-file:
  - preview/2021-05-01-preview/network.json
  - preview/2021-05-01-preview/networkManager.json
  - preview/2021-05-01-preview/networkManagerActiveConfiguration.json
  - preview/2021-05-01-preview/networkManagerConnectivityConfiguration.json
  - preview/2021-05-01-preview/networkManagerEffectiveConfiguration.json
  - preview/2021-05-01-preview/networkManagerGroup.json
  - preview/2021-05-01-preview/networkManagerSecurityUserConfiguration.json
  - preview/2021-05-01-preview/networkManagerSecurityAdminConfiguration.json
  - preview/2021-05-01-preview/networkManagerConnection.json
  - preview/2021-05-01-preview/networkManagerScopeConnection.json
  - stable/2021-05-01/applicationGateway.json
  - stable/2021-05-01/applicationSecurityGroup.json
  - stable/2021-05-01/availableDelegations.json
  - stable/2021-05-01/availableServiceAliases.json
  - stable/2021-05-01/azureFirewall.json
  - stable/2021-05-01/azureFirewallFqdnTag.json
  - stable/2021-05-01/azureWebCategory.json
  - stable/2021-05-01/bastionHost.json
  - stable/2021-05-01/checkDnsAvailability.json
  - stable/2021-05-01/cloudServiceNetworkInterface.json
  - stable/2021-05-01/cloudServicePublicIpAddress.json
  - stable/2021-05-01/customIpPrefix.json
  - stable/2021-05-01/ddosCustomPolicy.json
  - stable/2021-05-01/ddosProtectionPlan.json
  - stable/2021-05-01/dscpConfiguration.json
  - stable/2021-05-01/endpointService.json
  - stable/2021-05-01/expressRouteCircuit.json
  - stable/2021-05-01/expressRouteCrossConnection.json
  - stable/2021-05-01/expressRoutePort.json
  - stable/2021-05-01/firewallPolicy.json
  - stable/2021-05-01/ipAllocation.json
  - stable/2021-05-01/ipGroups.json
  - stable/2021-05-01/loadBalancer.json
  - stable/2021-05-01/natGateway.json
  - stable/2021-05-01/network.json
  - stable/2021-05-01/networkInterface.json
  - stable/2021-05-01/networkProfile.json
  - stable/2021-05-01/networkSecurityGroup.json
  - stable/2021-05-01/networkVirtualAppliance.json
  - stable/2021-05-01/networkWatcher.json
  - stable/2021-05-01/operation.json
  - stable/2021-05-01/privateEndpoint.json
  - stable/2021-05-01/privateLinkService.json
  - stable/2021-05-01/publicIpAddress.json
  - stable/2021-05-01/publicIpPrefix.json
  - stable/2021-05-01/routeFilter.json
  - stable/2021-05-01/routeTable.json
  - stable/2021-05-01/securityPartnerProvider.json
  - stable/2021-05-01/serviceCommunity.json
  - stable/2021-05-01/serviceEndpointPolicy.json
  - stable/2021-05-01/serviceTags.json
  - stable/2021-05-01/usage.json
  - stable/2021-05-01/virtualNetwork.json
  - stable/2021-05-01/virtualNetworkGateway.json
  - stable/2021-05-01/virtualNetworkTap.json
  - stable/2021-05-01/virtualRouter.json
  - stable/2021-05-01/virtualWan.json
  - stable/2021-05-01/vmssNetworkInterface.json
  - stable/2021-05-01/vmssPublicIpAddress.json
  - stable/2021-05-01/webapplicationfirewall.json
```

### Tag: package-2021-05

These settings apply only when `--tag=package-2021-05` is specified on the command line.

```yaml $(tag) == 'package-2021-05'
input-file:
  - stable/2021-05-01/applicationGateway.json
  - stable/2021-05-01/applicationSecurityGroup.json
  - stable/2021-05-01/availableDelegations.json
  - stable/2021-05-01/availableServiceAliases.json
  - stable/2021-05-01/azureFirewall.json
  - stable/2021-05-01/azureFirewallFqdnTag.json
  - stable/2021-05-01/azureWebCategory.json
  - stable/2021-05-01/bastionHost.json
  - stable/2021-05-01/checkDnsAvailability.json
  - stable/2021-05-01/cloudServiceNetworkInterface.json
  - stable/2021-05-01/cloudServicePublicIpAddress.json
  - stable/2021-05-01/customIpPrefix.json
  - stable/2021-05-01/ddosCustomPolicy.json
  - stable/2021-05-01/ddosProtectionPlan.json
  - stable/2021-05-01/dscpConfiguration.json
  - stable/2021-05-01/endpointService.json
  - stable/2021-05-01/expressRouteCircuit.json
  - stable/2021-05-01/expressRouteCrossConnection.json
  - stable/2021-05-01/expressRoutePort.json
  - stable/2021-05-01/firewallPolicy.json
  - stable/2021-05-01/ipAllocation.json
  - stable/2021-05-01/ipGroups.json
  - stable/2021-05-01/loadBalancer.json
  - stable/2021-05-01/natGateway.json
  - stable/2021-05-01/network.json
  - stable/2021-05-01/networkInterface.json
  - stable/2021-05-01/networkProfile.json
  - stable/2021-05-01/networkSecurityGroup.json
  - stable/2021-05-01/networkVirtualAppliance.json
  - stable/2021-05-01/networkWatcher.json
  - stable/2021-05-01/operation.json
  - stable/2021-05-01/privateEndpoint.json
  - stable/2021-05-01/privateLinkService.json
  - stable/2021-05-01/publicIpAddress.json
  - stable/2021-05-01/publicIpPrefix.json
  - stable/2021-05-01/routeFilter.json
  - stable/2021-05-01/routeTable.json
  - stable/2021-05-01/securityPartnerProvider.json
  - stable/2021-05-01/serviceCommunity.json
  - stable/2021-05-01/serviceEndpointPolicy.json
  - stable/2021-05-01/serviceTags.json
  - stable/2021-05-01/usage.json
  - stable/2021-05-01/virtualNetwork.json
  - stable/2021-05-01/virtualNetworkGateway.json
  - stable/2021-05-01/virtualNetworkTap.json
  - stable/2021-05-01/virtualRouter.json
  - stable/2021-05-01/virtualWan.json
  - stable/2021-05-01/vmssNetworkInterface.json
  - stable/2021-05-01/vmssPublicIpAddress.json
  - stable/2021-05-01/webapplicationfirewall.json
```

### Tag: package-2021-03

These settings apply only when `--tag=package-2021-03` is specified on the command line.

```yaml $(tag) == 'package-2021-03'
input-file:
  - stable/2021-03-01/applicationGateway.json
  - stable/2021-03-01/applicationSecurityGroup.json
  - stable/2021-03-01/availableDelegations.json
  - stable/2021-03-01/availableServiceAliases.json
  - stable/2021-03-01/azureFirewall.json
  - stable/2021-03-01/azureFirewallFqdnTag.json
  - stable/2021-03-01/azureWebCategory.json
  - stable/2021-03-01/bastionHost.json
  - stable/2021-03-01/checkDnsAvailability.json
  - stable/2021-03-01/cloudServiceNetworkInterface.json
  - stable/2021-03-01/cloudServicePublicIpAddress.json
  - stable/2021-03-01/customIpPrefix.json
  - stable/2021-03-01/ddosCustomPolicy.json
  - stable/2021-03-01/ddosProtectionPlan.json
  - stable/2021-03-01/dscpConfiguration.json
  - stable/2021-03-01/endpointService.json
  - stable/2021-03-01/expressRouteCircuit.json
  - stable/2021-03-01/expressRouteCrossConnection.json
  - stable/2021-03-01/expressRoutePort.json
  - stable/2021-03-01/firewallPolicy.json
  - stable/2021-03-01/ipAllocation.json
  - stable/2021-03-01/ipGroups.json
  - stable/2021-03-01/loadBalancer.json
  - stable/2021-03-01/natGateway.json
  - stable/2021-03-01/network.json
  - stable/2021-03-01/networkInterface.json
  - stable/2021-03-01/networkProfile.json
  - stable/2021-03-01/networkSecurityGroup.json
  - stable/2021-03-01/networkVirtualAppliance.json
  - stable/2021-03-01/networkWatcher.json
  - stable/2021-03-01/operation.json
  - stable/2021-03-01/privateEndpoint.json
  - stable/2021-03-01/privateLinkService.json
  - stable/2021-03-01/publicIpAddress.json
  - stable/2021-03-01/publicIpPrefix.json
  - stable/2021-03-01/routeFilter.json
  - stable/2021-03-01/routeTable.json
  - stable/2021-03-01/securityPartnerProvider.json
  - stable/2021-03-01/serviceCommunity.json
  - stable/2021-03-01/serviceEndpointPolicy.json
  - stable/2021-03-01/serviceTags.json
  - stable/2021-03-01/usage.json
  - stable/2021-03-01/virtualNetwork.json
  - stable/2021-03-01/virtualNetworkGateway.json
  - stable/2021-03-01/virtualNetworkTap.json
  - stable/2021-03-01/virtualRouter.json
  - stable/2021-03-01/virtualWan.json
  - stable/2021-03-01/vmssNetworkInterface.json
  - stable/2021-03-01/vmssPublicIpAddress.json
  - stable/2021-03-01/webapplicationfirewall.json
```

### Tag: package-2021-02

These settings apply only when `--tag=package-2021-02` is specified on the command line.

```yaml $(tag) == 'package-2021-02'
input-file:
  - stable/2021-02-01/applicationGateway.json
  - stable/2021-02-01/applicationSecurityGroup.json
  - stable/2021-02-01/availableDelegations.json
  - stable/2021-02-01/availableServiceAliases.json
  - stable/2021-02-01/azureFirewall.json
  - stable/2021-02-01/azureFirewallFqdnTag.json
  - stable/2021-02-01/azureWebCategory.json
  - stable/2021-02-01/bastionHost.json
  - stable/2021-02-01/checkDnsAvailability.json
  - stable/2021-02-01/cloudServiceNetworkInterface.json
  - stable/2021-02-01/cloudServicePublicIpAddress.json
  - stable/2021-02-01/customIpPrefix.json
  - stable/2021-02-01/ddosCustomPolicy.json
  - stable/2021-02-01/ddosProtectionPlan.json
  - stable/2021-02-01/dscpConfiguration.json
  - stable/2021-02-01/endpointService.json
  - stable/2021-02-01/expressRouteCircuit.json
  - stable/2021-02-01/expressRouteCrossConnection.json
  - stable/2021-02-01/expressRoutePort.json
  - stable/2021-02-01/firewallPolicy.json
  - stable/2021-02-01/ipAllocation.json
  - stable/2021-02-01/ipGroups.json
  - stable/2021-02-01/loadBalancer.json
  - stable/2021-02-01/natGateway.json
  - stable/2021-02-01/network.json
  - stable/2021-02-01/networkInterface.json
  - stable/2021-02-01/networkProfile.json
  - stable/2021-02-01/networkSecurityGroup.json
  - stable/2021-02-01/networkVirtualAppliance.json
  - stable/2021-02-01/networkWatcher.json
  - stable/2021-02-01/operation.json
  - stable/2021-02-01/privateEndpoint.json
  - stable/2021-02-01/privateLinkService.json
  - stable/2021-02-01/publicIpAddress.json
  - stable/2021-02-01/publicIpPrefix.json
  - stable/2021-02-01/routeFilter.json
  - stable/2021-02-01/routeTable.json
  - stable/2021-02-01/securityPartnerProvider.json
  - stable/2021-02-01/serviceCommunity.json
  - stable/2021-02-01/serviceEndpointPolicy.json
  - stable/2021-02-01/serviceTags.json
  - stable/2021-02-01/usage.json
  - stable/2021-02-01/virtualNetwork.json
  - stable/2021-02-01/virtualNetworkGateway.json
  - stable/2021-02-01/virtualNetworkTap.json
  - stable/2021-02-01/virtualRouter.json
  - stable/2021-02-01/virtualWan.json
  - stable/2021-02-01/vmssNetworkInterface.json
  - stable/2021-02-01/vmssPublicIpAddress.json
  - stable/2021-02-01/webapplicationfirewall.json
```

### Tag: package-2020-11

These settings apply only when `--tag=package-2020-11` is specified on the command line.

```yaml $(tag) == 'package-2020-11'
input-file:
  - stable/2020-11-01/applicationGateway.json
  - stable/2020-11-01/applicationSecurityGroup.json
  - stable/2020-11-01/availableDelegations.json
  - stable/2020-11-01/availableServiceAliases.json
  - stable/2020-11-01/azureFirewall.json
  - stable/2020-11-01/azureFirewallFqdnTag.json
  - stable/2020-11-01/azureWebCategory.json
  - stable/2020-11-01/bastionHost.json
  - stable/2020-11-01/checkDnsAvailability.json
  - stable/2020-11-01/cloudServiceNetworkInterface.json
  - stable/2020-11-01/cloudServicePublicIpAddress.json
  - stable/2020-11-01/customIpPrefix.json
  - stable/2020-11-01/ddosCustomPolicy.json
  - stable/2020-11-01/ddosProtectionPlan.json
  - stable/2020-11-01/dscpConfiguration.json
  - stable/2020-11-01/endpointService.json
  - stable/2020-11-01/expressRouteCircuit.json
  - stable/2020-11-01/expressRouteCrossConnection.json
  - stable/2020-11-01/expressRoutePort.json
  - stable/2020-11-01/firewallPolicy.json
  - stable/2020-11-01/ipAllocation.json
  - stable/2020-11-01/ipGroups.json
  - stable/2020-11-01/loadBalancer.json
  - stable/2020-11-01/natGateway.json
  - stable/2020-11-01/network.json
  - stable/2020-11-01/networkInterface.json
  - stable/2020-11-01/networkProfile.json
  - stable/2020-11-01/networkSecurityGroup.json
  - stable/2020-11-01/networkVirtualAppliance.json
  - stable/2020-11-01/networkWatcher.json
  - stable/2020-11-01/operation.json
  - stable/2020-11-01/privateEndpoint.json
  - stable/2020-11-01/privateLinkService.json
  - stable/2020-11-01/publicIpAddress.json
  - stable/2020-11-01/publicIpPrefix.json
  - stable/2020-11-01/routeFilter.json
  - stable/2020-11-01/routeTable.json
  - stable/2020-11-01/securityPartnerProvider.json
  - stable/2020-11-01/serviceCommunity.json
  - stable/2020-11-01/serviceEndpointPolicy.json
  - stable/2020-11-01/serviceTags.json
  - stable/2020-11-01/usage.json
  - stable/2020-11-01/virtualNetwork.json
  - stable/2020-11-01/virtualNetworkGateway.json
  - stable/2020-11-01/virtualNetworkTap.json
  - stable/2020-11-01/virtualRouter.json
  - stable/2020-11-01/virtualWan.json
  - stable/2020-11-01/vmssNetworkInterface.json
  - stable/2020-11-01/vmssPublicIpAddress.json
  - stable/2020-11-01/webapplicationfirewall.json
```

### Tag: package-2021-02-preview-only

These settings apply only when `--tag=2021-02-preview-only` is specified on the command line.

```yaml $(tag) == 'package-2021-02-preview-only'
input-file:
  - preview/2021-02-01-preview/networkManager.json
  - preview/2021-02-01-preview/networkManagerActiveConfiguration.json
  - preview/2021-02-01-preview/networkManagerConnectivityConfiguration.json
  - preview/2021-02-01-preview/networkManagerEffectiveConfiguration.json
  - preview/2021-02-01-preview/networkManagerGroup.json
  - preview/2021-02-01-preview/networkManagerSecurityUserConfiguration.json
  - preview/2021-02-01-preview/networkManagerSecurityAdminConfiguration.json
  - preview/2021-02-01-preview/networkSecurityPerimeter.json
```

### Tag: package-2021-02-preview

These settings apply only when `--tag=2021-02-preview` is specified on the command line.

```yaml $(tag) == 'package-2021-02-preview'
input-file:
  - preview/2021-02-01-preview/network.json
  - preview/2021-02-01-preview/networkManager.json
  - preview/2021-02-01-preview/networkManagerActiveConfiguration.json
  - preview/2021-02-01-preview/networkManagerConnectivityConfiguration.json
  - preview/2021-02-01-preview/networkManagerEffectiveConfiguration.json
  - preview/2021-02-01-preview/networkManagerGroup.json
  - preview/2021-02-01-preview/networkManagerSecurityUserConfiguration.json
  - preview/2021-02-01-preview/networkManagerSecurityAdminConfiguration.json
  - preview/2021-02-01-preview/networkSecurityPerimeter.json
  - stable/2021-03-01/applicationGateway.json
  - stable/2021-03-01/applicationSecurityGroup.json
  - stable/2021-03-01/availableDelegations.json
  - stable/2021-03-01/availableServiceAliases.json
  - stable/2021-03-01/azureFirewall.json
  - stable/2021-03-01/azureFirewallFqdnTag.json
  - stable/2021-03-01/azureWebCategory.json
  - stable/2021-03-01/bastionHost.json
  - stable/2021-03-01/checkDnsAvailability.json
  - stable/2021-03-01/cloudServiceNetworkInterface.json
  - stable/2021-03-01/cloudServicePublicIpAddress.json
  - stable/2021-03-01/customIpPrefix.json
  - stable/2021-03-01/ddosCustomPolicy.json
  - stable/2021-03-01/ddosProtectionPlan.json
  - stable/2021-03-01/dscpConfiguration.json
  - stable/2021-03-01/endpointService.json
  - stable/2021-03-01/expressRouteCircuit.json
  - stable/2021-03-01/expressRouteCrossConnection.json
  - stable/2021-03-01/expressRoutePort.json
  - stable/2021-03-01/firewallPolicy.json
  - stable/2021-03-01/ipAllocation.json
  - stable/2021-03-01/ipGroups.json
  - stable/2021-03-01/loadBalancer.json
  - stable/2021-03-01/natGateway.json
  - stable/2021-03-01/networkInterface.json
  - stable/2021-03-01/networkProfile.json
  - stable/2021-03-01/networkSecurityGroup.json
  - stable/2021-03-01/networkVirtualAppliance.json
  - stable/2021-03-01/networkWatcher.json
  - stable/2021-03-01/operation.json
  - stable/2021-03-01/privateEndpoint.json
  - stable/2021-03-01/privateLinkService.json
  - stable/2021-03-01/publicIpAddress.json
  - stable/2021-03-01/publicIpPrefix.json
  - stable/2021-03-01/routeFilter.json
  - stable/2021-03-01/routeTable.json
  - stable/2021-03-01/securityPartnerProvider.json
  - stable/2021-03-01/serviceCommunity.json
  - stable/2021-03-01/serviceEndpointPolicy.json
  - stable/2021-03-01/serviceTags.json
  - stable/2021-03-01/usage.json
  - stable/2021-03-01/virtualNetwork.json
  - stable/2021-03-01/virtualNetworkGateway.json
  - stable/2021-03-01/virtualNetworkTap.json
  - stable/2021-03-01/virtualRouter.json
  - stable/2021-03-01/virtualWan.json
  - stable/2021-03-01/vmssNetworkInterface.json
  - stable/2021-03-01/vmssPublicIpAddress.json
  - stable/2021-03-01/webapplicationfirewall.json
```

### Tag: package-2021-03-preview

These settings apply only when `--tag=2021-03-preview` is specified on the command line.

```yaml $(tag) == 'package-2021-03-preview'
input-file:
  - stable/2021-02-01/applicationGateway.json
  - stable/2021-02-01/applicationSecurityGroup.json
  - stable/2021-02-01/availableDelegations.json
  - stable/2021-02-01/availableServiceAliases.json
  - stable/2021-02-01/azureFirewall.json
  - stable/2021-02-01/azureFirewallFqdnTag.json
  - stable/2021-02-01/azureWebCategory.json
  - stable/2021-02-01/bastionHost.json
  - stable/2021-02-01/checkDnsAvailability.json
  - stable/2021-02-01/cloudServiceNetworkInterface.json
  - stable/2021-02-01/cloudServicePublicIpAddress.json
  - stable/2021-02-01/customIpPrefix.json
  - stable/2021-02-01/ddosCustomPolicy.json
  - stable/2021-02-01/ddosProtectionPlan.json
  - stable/2021-02-01/dscpConfiguration.json
  - stable/2021-02-01/endpointService.json
  - stable/2021-02-01/expressRouteCircuit.json
  - stable/2021-02-01/expressRouteCrossConnection.json
  - stable/2021-02-01/expressRoutePort.json
  - stable/2021-02-01/firewallPolicy.json
  - stable/2021-02-01/ipAllocation.json
  - stable/2021-02-01/ipGroups.json
  - stable/2021-02-01/loadBalancer.json
  - stable/2021-02-01/natGateway.json
  - preview/2021-03-01-preview/network.json
  - stable/2021-02-01/networkInterface.json
  - preview/2021-03-01-preview/networkSecurityPerimeter.json
  - stable/2021-02-01/networkProfile.json
  - stable/2021-02-01/networkSecurityGroup.json
  - stable/2021-02-01/networkVirtualAppliance.json
  - stable/2021-02-01/networkWatcher.json
  - stable/2021-02-01/operation.json
  - stable/2021-02-01/privateEndpoint.json
  - stable/2021-02-01/privateLinkService.json
  - stable/2021-02-01/publicIpAddress.json
  - stable/2021-02-01/publicIpPrefix.json
  - stable/2021-02-01/routeFilter.json
  - stable/2021-02-01/routeTable.json
  - stable/2021-02-01/securityPartnerProvider.json
  - stable/2021-02-01/serviceCommunity.json
  - stable/2021-02-01/serviceEndpointPolicy.json
  - stable/2021-02-01/serviceTags.json
  - stable/2021-02-01/usage.json
  - stable/2021-02-01/virtualNetwork.json
  - stable/2021-02-01/virtualNetworkGateway.json
  - stable/2021-02-01/virtualNetworkTap.json
  - stable/2021-02-01/virtualRouter.json
  - stable/2021-02-01/virtualWan.json
  - stable/2021-02-01/vmssNetworkInterface.json
  - stable/2021-02-01/vmssPublicIpAddress.json
  - stable/2021-02-01/webapplicationfirewall.json
```

### Tag: package-2020-08

These settings apply only when `--tag=package-2020-08` is specified on the command line.

```yaml $(tag) == 'package-2020-08'
input-file:
  - stable/2020-08-01/applicationGateway.json
  - stable/2020-08-01/applicationSecurityGroup.json
  - stable/2020-08-01/availableDelegations.json
  - stable/2020-08-01/availableServiceAliases.json
  - stable/2020-08-01/azureFirewall.json
  - stable/2020-08-01/azureFirewallFqdnTag.json
  - stable/2020-08-01/azureWebCategory.json
  - stable/2020-08-01/bastionHost.json
  - stable/2020-08-01/checkDnsAvailability.json
  - stable/2020-08-01/customIpPrefix.json
  - stable/2020-08-01/ddosCustomPolicy.json
  - stable/2020-08-01/ddosProtectionPlan.json
  - stable/2020-08-01/dscpConfiguration.json
  - stable/2020-08-01/endpointService.json
  - stable/2020-08-01/expressRouteCircuit.json
  - stable/2020-08-01/expressRouteCrossConnection.json
  - stable/2020-08-01/expressRoutePort.json
  - stable/2020-08-01/firewallPolicy.json
  - stable/2020-08-01/ipAllocation.json
  - stable/2020-08-01/ipGroups.json
  - stable/2020-08-01/loadBalancer.json
  - stable/2020-08-01/natGateway.json
  - stable/2020-08-01/network.json
  - stable/2020-08-01/networkInterface.json
  - stable/2020-08-01/networkProfile.json
  - stable/2020-08-01/networkSecurityGroup.json
  - stable/2020-08-01/networkVirtualAppliance.json
  - stable/2020-08-01/networkWatcher.json
  - stable/2020-08-01/operation.json
  - stable/2020-08-01/privateEndpoint.json
  - stable/2020-08-01/privateLinkService.json
  - stable/2020-08-01/publicIpAddress.json
  - stable/2020-08-01/publicIpPrefix.json
  - stable/2020-08-01/routeFilter.json
  - stable/2020-08-01/routeTable.json
  - stable/2020-08-01/securityPartnerProvider.json
  - stable/2020-08-01/serviceCommunity.json
  - stable/2020-08-01/serviceEndpointPolicy.json
  - stable/2020-08-01/serviceTags.json
  - stable/2020-08-01/usage.json
  - stable/2020-08-01/virtualNetwork.json
  - stable/2020-08-01/virtualNetworkGateway.json
  - stable/2020-08-01/virtualNetworkTap.json
  - stable/2020-08-01/virtualRouter.json
  - stable/2020-08-01/virtualWan.json
  - stable/2020-08-01/vmssNetworkInterface.json
  - stable/2020-08-01/vmssPublicIpAddress.json
  - stable/2020-08-01/webapplicationfirewall.json
  - stable/2020-08-01/cloudServiceNetworkInterface.json
  - stable/2020-08-01/cloudServicePublicIpAddress.json
```

### Tag: package-2020-07

These settings apply only when `--tag=package-2020-07` is specified on the command line.

```yaml $(tag) == 'package-2020-07'
input-file:
  - stable/2020-07-01/applicationGateway.json
  - stable/2020-07-01/applicationSecurityGroup.json
  - stable/2020-07-01/availableDelegations.json
  - stable/2020-07-01/availableServiceAliases.json
  - stable/2020-07-01/azureFirewall.json
  - stable/2020-07-01/azureFirewallFqdnTag.json
  - stable/2020-07-01/azureWebCategory.json
  - stable/2020-07-01/bastionHost.json
  - stable/2020-07-01/checkDnsAvailability.json
  - stable/2020-07-01/customIpPrefix.json
  - stable/2020-07-01/ddosCustomPolicy.json
  - stable/2020-07-01/ddosProtectionPlan.json
  - stable/2020-07-01/dscpConfiguration.json
  - stable/2020-07-01/endpointService.json
  - stable/2020-07-01/expressRouteCircuit.json
  - stable/2020-07-01/expressRouteCrossConnection.json
  - stable/2020-07-01/expressRoutePort.json
  - stable/2020-07-01/firewallPolicy.json
  - stable/2020-07-01/ipAllocation.json
  - stable/2020-07-01/ipGroups.json
  - stable/2020-07-01/loadBalancer.json
  - stable/2020-07-01/natGateway.json
  - stable/2020-07-01/network.json
  - stable/2020-07-01/networkInterface.json
  - stable/2020-07-01/networkProfile.json
  - stable/2020-07-01/networkSecurityGroup.json
  - stable/2020-07-01/networkVirtualAppliance.json
  - stable/2020-07-01/networkWatcher.json
  - stable/2020-07-01/operation.json
  - stable/2020-07-01/privateEndpoint.json
  - stable/2020-07-01/privateLinkService.json
  - stable/2020-07-01/publicIpAddress.json
  - stable/2020-07-01/publicIpPrefix.json
  - stable/2020-07-01/routeFilter.json
  - stable/2020-07-01/routeTable.json
  - stable/2020-07-01/securityPartnerProvider.json
  - stable/2020-07-01/serviceCommunity.json
  - stable/2020-07-01/serviceEndpointPolicy.json
  - stable/2020-07-01/serviceTags.json
  - stable/2020-07-01/usage.json
  - stable/2020-07-01/virtualNetwork.json
  - stable/2020-07-01/virtualNetworkGateway.json
  - stable/2020-07-01/virtualNetworkTap.json
  - stable/2020-07-01/virtualRouter.json
  - stable/2020-07-01/virtualWan.json
  - stable/2020-07-01/vmssNetworkInterface.json
  - stable/2020-07-01/vmssPublicIpAddress.json
  - stable/2020-07-01/webapplicationfirewall.json
  - stable/2020-07-01/cloudServiceNetworkInterface.json
  - stable/2020-07-01/cloudServicePublicIpAddress.json
```

### Tag: package-2020-06

These settings apply only when `--tag=package-2020-06` is specified on the command line.

```yaml $(tag) == 'package-2020-06'
input-file:
  - stable/2020-06-01/applicationGateway.json
  - stable/2020-06-01/applicationSecurityGroup.json
  - stable/2020-06-01/availableDelegations.json
  - stable/2020-06-01/availableServiceAliases.json
  - stable/2020-06-01/azureFirewall.json
  - stable/2020-06-01/azureFirewallFqdnTag.json
  - stable/2020-06-01/bastionHost.json
  - stable/2020-06-01/checkDnsAvailability.json
  - stable/2020-06-01/customIpPrefix.json
  - stable/2020-06-01/ddosCustomPolicy.json
  - stable/2020-06-01/ddosProtectionPlan.json
  - stable/2020-06-01/dscpConfiguration.json
  - stable/2020-06-01/endpointService.json
  - stable/2020-06-01/expressRouteCircuit.json
  - stable/2020-06-01/expressRouteCrossConnection.json
  - stable/2020-06-01/expressRoutePort.json
  - stable/2020-06-01/firewallPolicy.json
  - stable/2020-06-01/ipAllocation.json
  - stable/2020-06-01/ipGroups.json
  - stable/2020-06-01/loadBalancer.json
  - stable/2020-06-01/natGateway.json
  - stable/2020-06-01/network.json
  - stable/2020-06-01/networkInterface.json
  - stable/2020-06-01/networkProfile.json
  - stable/2020-06-01/networkSecurityGroup.json
  - stable/2020-06-01/networkVirtualAppliance.json
  - stable/2020-06-01/networkWatcher.json
  - stable/2020-06-01/operation.json
  - stable/2020-06-01/privateEndpoint.json
  - stable/2020-06-01/privateLinkService.json
  - stable/2020-06-01/publicIpAddress.json
  - stable/2020-06-01/publicIpPrefix.json
  - stable/2020-06-01/routeFilter.json
  - stable/2020-06-01/routeTable.json
  - stable/2020-06-01/securityPartnerProvider.json
  - stable/2020-06-01/serviceCommunity.json
  - stable/2020-06-01/serviceEndpointPolicy.json
  - stable/2020-06-01/serviceTags.json
  - stable/2020-06-01/usage.json
  - stable/2020-06-01/virtualNetwork.json
  - stable/2020-06-01/virtualNetworkGateway.json
  - stable/2020-06-01/virtualNetworkTap.json
  - stable/2020-06-01/virtualRouter.json
  - stable/2020-06-01/virtualWan.json
  - stable/2020-06-01/vmssNetworkInterface.json
  - stable/2020-06-01/vmssPublicIpAddress.json
  - stable/2020-06-01/webapplicationfirewall.json
```

### Tag: package-2020-05

These settings apply only when `--tag=package-2020-05` is specified on the command line.

```yaml $(tag) == 'package-2020-05'
input-file:
  - stable/2020-05-01/applicationGateway.json
  - stable/2020-05-01/applicationSecurityGroup.json
  - stable/2020-05-01/availableDelegations.json
  - stable/2020-05-01/availableServiceAliases.json
  - stable/2020-05-01/azureFirewall.json
  - stable/2020-05-01/azureFirewallFqdnTag.json
  - stable/2020-05-01/bastionHost.json
  - stable/2020-05-01/checkDnsAvailability.json
  - stable/2020-05-01/ddosCustomPolicy.json
  - stable/2020-05-01/ddosProtectionPlan.json
  - stable/2020-05-01/endpointService.json
  - stable/2020-05-01/expressRouteCircuit.json
  - stable/2020-05-01/expressRouteCrossConnection.json
  - stable/2020-05-01/expressRoutePort.json
  - stable/2020-05-01/firewallPolicy.json
  - stable/2020-05-01/ipAllocation.json
  - stable/2020-05-01/ipGroups.json
  - stable/2020-05-01/loadBalancer.json
  - stable/2020-05-01/natGateway.json
  - stable/2020-05-01/network.json
  - stable/2020-05-01/networkInterface.json
  - stable/2020-05-01/networkProfile.json
  - stable/2020-05-01/networkSecurityGroup.json
  - stable/2020-05-01/networkVirtualAppliance.json
  - stable/2020-05-01/networkWatcher.json
  - stable/2020-05-01/operation.json
  - stable/2020-05-01/privateEndpoint.json
  - stable/2020-05-01/privateLinkService.json
  - stable/2020-05-01/publicIpAddress.json
  - stable/2020-05-01/publicIpPrefix.json
  - stable/2020-05-01/routeFilter.json
  - stable/2020-05-01/routeTable.json
  - stable/2020-05-01/securityPartnerProvider.json
  - stable/2020-05-01/serviceCommunity.json
  - stable/2020-05-01/serviceEndpointPolicy.json
  - stable/2020-05-01/serviceTags.json
  - stable/2020-05-01/usage.json
  - stable/2020-05-01/virtualNetwork.json
  - stable/2020-05-01/virtualNetworkGateway.json
  - stable/2020-05-01/virtualNetworkTap.json
  - stable/2020-05-01/virtualRouter.json
  - stable/2020-05-01/virtualWan.json
  - stable/2020-05-01/vmssNetworkInterface.json
  - stable/2020-05-01/vmssPublicIpAddress.json
  - stable/2020-05-01/webapplicationfirewall.json
```

### Tag: package-2020-04

These settings apply only when `--tag=package-2020-04` is specified on the command line.

```yaml $(tag) == 'package-2020-04'
input-file:
  - stable/2020-04-01/applicationGateway.json
  - stable/2020-04-01/applicationSecurityGroup.json
  - stable/2020-04-01/availableDelegations.json
  - stable/2020-04-01/availableServiceAliases.json
  - stable/2020-04-01/azureFirewall.json
  - stable/2020-04-01/azureFirewallFqdnTag.json
  - stable/2020-04-01/bastionHost.json
  - stable/2020-04-01/checkDnsAvailability.json
  - stable/2020-04-01/ddosCustomPolicy.json
  - stable/2020-04-01/ddosProtectionPlan.json
  - stable/2020-04-01/endpointService.json
  - stable/2020-04-01/expressRouteCircuit.json
  - stable/2020-04-01/expressRouteCrossConnection.json
  - stable/2020-04-01/expressRoutePort.json
  - stable/2020-04-01/firewallPolicy.json
  - stable/2020-04-01/ipAllocation.json
  - stable/2020-04-01/ipGroups.json
  - stable/2020-04-01/loadBalancer.json
  - stable/2020-04-01/natGateway.json
  - stable/2020-04-01/network.json
  - stable/2020-04-01/networkInterface.json
  - stable/2020-04-01/networkProfile.json
  - stable/2020-04-01/networkSecurityGroup.json
  - stable/2020-04-01/networkVirtualAppliance.json
  - stable/2020-04-01/networkWatcher.json
  - stable/2020-04-01/operation.json
  - stable/2020-04-01/privateEndpoint.json
  - stable/2020-04-01/privateLinkService.json
  - stable/2020-04-01/publicIpAddress.json
  - stable/2020-04-01/publicIpPrefix.json
  - stable/2020-04-01/routeFilter.json
  - stable/2020-04-01/routeTable.json
  - stable/2020-04-01/securityPartnerProvider.json
  - stable/2020-04-01/serviceCommunity.json
  - stable/2020-04-01/serviceEndpointPolicy.json
  - stable/2020-04-01/serviceTags.json
  - stable/2020-04-01/usage.json
  - stable/2020-04-01/virtualNetwork.json
  - stable/2020-04-01/virtualNetworkGateway.json
  - stable/2020-04-01/virtualNetworkTap.json
  - stable/2020-04-01/virtualRouter.json
  - stable/2020-04-01/virtualWan.json
  - stable/2020-04-01/vmssNetworkInterface.json
  - stable/2020-04-01/vmssPublicIpAddress.json
  - stable/2020-04-01/webapplicationfirewall.json
```

### Tag: package-2020-03

These settings apply only when `--tag=package-2020-03` is specified on the command line.

```yaml $(tag) == 'package-2020-03'
input-file:
  - stable/2020-03-01/applicationGateway.json
  - stable/2020-03-01/applicationSecurityGroup.json
  - stable/2020-03-01/availableDelegations.json
  - stable/2020-03-01/availableServiceAliases.json
  - stable/2020-03-01/azureFirewall.json
  - stable/2020-03-01/azureFirewallFqdnTag.json
  - stable/2020-03-01/bastionHost.json
  - stable/2020-03-01/checkDnsAvailability.json
  - stable/2020-03-01/ddosCustomPolicy.json
  - stable/2020-03-01/ddosProtectionPlan.json
  - stable/2020-03-01/endpointService.json
  - stable/2020-03-01/expressRouteCircuit.json
  - stable/2020-03-01/expressRouteCrossConnection.json
  - stable/2020-03-01/expressRoutePort.json
  - stable/2020-03-01/firewallPolicy.json
  - stable/2020-03-01/ipAllocation.json
  - stable/2020-03-01/ipGroups.json
  - stable/2020-03-01/loadBalancer.json
  - stable/2020-03-01/natGateway.json
  - stable/2020-03-01/network.json
  - stable/2020-03-01/networkInterface.json
  - stable/2020-03-01/networkProfile.json
  - stable/2020-03-01/networkSecurityGroup.json
  - stable/2020-03-01/networkVirtualAppliance.json
  - stable/2020-03-01/networkWatcher.json
  - stable/2020-03-01/operation.json
  - stable/2020-03-01/privateEndpoint.json
  - stable/2020-03-01/privateLinkService.json
  - stable/2020-03-01/publicIpAddress.json
  - stable/2020-03-01/publicIpPrefix.json
  - stable/2020-03-01/routeFilter.json
  - stable/2020-03-01/routeTable.json
  - stable/2020-03-01/securityPartnerProvider.json
  - stable/2020-03-01/serviceCommunity.json
  - stable/2020-03-01/serviceEndpointPolicy.json
  - stable/2020-03-01/serviceTags.json
  - stable/2020-03-01/usage.json
  - stable/2020-03-01/virtualNetwork.json
  - stable/2020-03-01/virtualNetworkGateway.json
  - stable/2020-03-01/virtualNetworkTap.json
  - stable/2020-03-01/virtualRouter.json
  - stable/2020-03-01/virtualWan.json
  - stable/2020-03-01/vmssNetworkInterface.json
  - stable/2020-03-01/vmssPublicIpAddress.json
  - stable/2020-03-01/webapplicationfirewall.json
```

### Tag: package-2019-12

These settings apply only when `--tag=package-2019-12` is specified on the command line.

```yaml $(tag) == 'package-2019-12'
input-file:
  - stable/2019-12-01/applicationGateway.json
  - stable/2019-12-01/applicationSecurityGroup.json
  - stable/2019-12-01/availableDelegations.json
  - stable/2019-12-01/availableServiceAliases.json
  - stable/2019-12-01/azureFirewall.json
  - stable/2019-12-01/azureFirewallFqdnTag.json
  - stable/2019-12-01/bastionHost.json
  - stable/2019-12-01/checkDnsAvailability.json
  - stable/2019-12-01/ddosCustomPolicy.json
  - stable/2019-12-01/ddosProtectionPlan.json
  - stable/2019-12-01/endpointService.json
  - stable/2019-12-01/expressRouteCircuit.json
  - stable/2019-12-01/expressRouteCrossConnection.json
  - stable/2019-12-01/expressRouteGateway.json
  - stable/2019-12-01/expressRoutePort.json
  - stable/2019-12-01/firewallPolicy.json
  - stable/2019-12-01/ipGroups.json
  - stable/2019-12-01/loadBalancer.json
  - stable/2019-12-01/natGateway.json
  - stable/2019-12-01/network.json
  - stable/2019-12-01/networkInterface.json
  - stable/2019-12-01/networkProfile.json
  - stable/2019-12-01/networkSecurityGroup.json
  - stable/2019-12-01/networkVirtualAppliance.json
  - stable/2019-12-01/networkWatcher.json
  - stable/2019-12-01/operation.json
  - stable/2019-12-01/privateEndpoint.json
  - stable/2019-12-01/privateLinkService.json
  - stable/2019-12-01/publicIpAddress.json
  - stable/2019-12-01/publicIpPrefix.json
  - stable/2019-12-01/routeFilter.json
  - stable/2019-12-01/routeTable.json
  - stable/2019-12-01/serviceCommunity.json
  - stable/2019-12-01/serviceEndpointPolicy.json
  - stable/2019-12-01/serviceTags.json
  - stable/2019-12-01/usage.json
  - stable/2019-12-01/virtualNetwork.json
  - stable/2019-12-01/virtualNetworkGateway.json
  - stable/2019-12-01/virtualNetworkTap.json
  - stable/2019-12-01/virtualRouter.json
  - stable/2019-12-01/virtualWan.json
  - stable/2019-12-01/vmssNetworkInterface.json
  - stable/2019-12-01/vmssPublicIpAddress.json
  - stable/2019-12-01/webapplicationfirewall.json
```

### Tag: package-2019-11

These settings apply only when `--tag=package-2019-11` is specified on the command line.

```yaml $(tag) == 'package-2019-11'
input-file:
  - stable/2019-11-01/applicationGateway.json
  - stable/2019-11-01/applicationSecurityGroup.json
  - stable/2019-11-01/availableDelegations.json
  - stable/2019-11-01/availableServiceAliases.json
  - stable/2019-11-01/azureFirewall.json
  - stable/2019-11-01/azureFirewallFqdnTag.json
  - stable/2019-11-01/bastionHost.json
  - stable/2019-11-01/checkDnsAvailability.json
  - stable/2019-11-01/ddosCustomPolicy.json
  - stable/2019-11-01/ddosProtectionPlan.json
  - stable/2019-11-01/endpointService.json
  - stable/2019-11-01/expressRouteCircuit.json
  - stable/2019-11-01/expressRouteCrossConnection.json
  - stable/2019-11-01/expressRouteGateway.json
  - stable/2019-11-01/expressRoutePort.json
  - stable/2019-11-01/firewallPolicy.json
  - stable/2019-11-01/ipGroups.json
  - stable/2019-11-01/loadBalancer.json
  - stable/2019-11-01/natGateway.json
  - stable/2019-11-01/network.json
  - stable/2019-11-01/networkInterface.json
  - stable/2019-11-01/networkProfile.json
  - stable/2019-11-01/networkSecurityGroup.json
  - stable/2019-11-01/networkWatcher.json
  - stable/2019-11-01/operation.json
  - stable/2019-11-01/privateEndpoint.json
  - stable/2019-11-01/privateLinkService.json
  - stable/2019-11-01/publicIpAddress.json
  - stable/2019-11-01/publicIpPrefix.json
  - stable/2019-11-01/routeFilter.json
  - stable/2019-11-01/routeTable.json
  - stable/2019-11-01/serviceCommunity.json
  - stable/2019-11-01/serviceEndpointPolicy.json
  - stable/2019-11-01/serviceTags.json
  - stable/2019-11-01/usage.json
  - stable/2019-11-01/virtualNetwork.json
  - stable/2019-11-01/virtualNetworkGateway.json
  - stable/2019-11-01/virtualNetworkTap.json
  - stable/2019-11-01/virtualRouter.json
  - stable/2019-11-01/virtualWan.json
  - stable/2019-11-01/vmssNetworkInterface.json
  - stable/2019-11-01/vmssPublicIpAddress.json
  - stable/2019-11-01/webapplicationfirewall.json
```

### Tag: package-2019-09

These settings apply only when `--tag=package-2019-09` is specified on the command line.

```yaml $(tag) == 'package-2019-09'
input-file:
  - stable/2019-09-01/applicationGateway.json
  - stable/2019-09-01/applicationSecurityGroup.json
  - stable/2019-09-01/availableDelegations.json
  - stable/2019-09-01/availableServiceAliases.json
  - stable/2019-09-01/azureFirewall.json
  - stable/2019-09-01/azureFirewallFqdnTag.json
  - stable/2019-09-01/bastionHost.json
  - stable/2019-09-01/checkDnsAvailability.json
  - stable/2019-09-01/ddosCustomPolicy.json
  - stable/2019-09-01/ddosProtectionPlan.json
  - stable/2019-09-01/endpointService.json
  - stable/2019-09-01/expressRouteCircuit.json
  - stable/2019-09-01/expressRouteCrossConnection.json
  - stable/2019-09-01/expressRouteGateway.json
  - stable/2019-09-01/expressRoutePort.json
  - stable/2019-09-01/firewallPolicy.json
  - stable/2019-09-01/ipGroups.json
  - stable/2019-09-01/loadBalancer.json
  - stable/2019-09-01/natGateway.json
  - stable/2019-09-01/network.json
  - stable/2019-09-01/networkInterface.json
  - stable/2019-09-01/networkProfile.json
  - stable/2019-09-01/networkSecurityGroup.json
  - stable/2019-09-01/networkWatcher.json
  - stable/2019-09-01/networkWatcherConnectionMonitorV1.json
  - stable/2019-09-01/operation.json
  - stable/2019-09-01/privateEndpoint.json
  - stable/2019-09-01/privateLinkService.json
  - stable/2019-09-01/publicIpAddress.json
  - stable/2019-09-01/publicIpPrefix.json
  - stable/2019-09-01/routeFilter.json
  - stable/2019-09-01/routeTable.json
  - stable/2019-09-01/serviceCommunity.json
  - stable/2019-09-01/serviceEndpointPolicy.json
  - stable/2019-09-01/serviceTags.json
  - stable/2019-09-01/usage.json
  - stable/2019-09-01/virtualNetwork.json
  - stable/2019-09-01/virtualNetworkGateway.json
  - stable/2019-09-01/virtualNetworkTap.json
  - stable/2019-09-01/virtualRouter.json
  - stable/2019-09-01/virtualWan.json
  - stable/2019-09-01/vmssNetworkInterface.json
  - stable/2019-09-01/vmssPublicIpAddress.json
  - stable/2019-09-01/webapplicationfirewall.json
```

### Tag: package-2019-08

These settings apply only when `--tag=package-2019-08` is specified on the command line.

```yaml $(tag) == 'package-2019-08'
input-file:
  - stable/2019-08-01/applicationGateway.json
  - stable/2019-08-01/applicationSecurityGroup.json
  - stable/2019-08-01/availableDelegations.json
  - stable/2019-08-01/availableServiceAliases.json
  - stable/2019-08-01/azureFirewall.json
  - stable/2019-08-01/azureFirewallFqdnTag.json
  - stable/2019-08-01/bastionHost.json
  - stable/2019-08-01/checkDnsAvailability.json
  - stable/2019-08-01/ddosCustomPolicy.json
  - stable/2019-08-01/ddosProtectionPlan.json
  - stable/2019-08-01/endpointService.json
  - stable/2019-08-01/expressRouteCircuit.json
  - stable/2019-08-01/expressRouteCrossConnection.json
  - stable/2019-08-01/expressRouteGateway.json
  - stable/2019-08-01/expressRoutePort.json
  - stable/2019-08-01/firewallPolicy.json
  - stable/2019-08-01/loadBalancer.json
  - stable/2019-08-01/natGateway.json
  - stable/2019-08-01/network.json
  - stable/2019-08-01/networkInterface.json
  - stable/2019-08-01/networkProfile.json
  - stable/2019-08-01/networkSecurityGroup.json
  - stable/2019-08-01/networkWatcher.json
  - stable/2019-08-01/networkWatcherConnectionMonitorV1.json
  - stable/2019-08-01/operation.json
  - stable/2019-08-01/privateEndpoint.json
  - stable/2019-08-01/privateLinkService.json
  - stable/2019-08-01/publicIpAddress.json
  - stable/2019-08-01/publicIpPrefix.json
  - stable/2019-08-01/routeFilter.json
  - stable/2019-08-01/routeTable.json
  - stable/2019-08-01/serviceCommunity.json
  - stable/2019-08-01/serviceEndpointPolicy.json
  - stable/2019-08-01/serviceTags.json
  - stable/2019-08-01/usage.json
  - stable/2019-08-01/virtualNetwork.json
  - stable/2019-08-01/virtualNetworkGateway.json
  - stable/2019-08-01/virtualNetworkTap.json
  - stable/2019-08-01/virtualRouter.json
  - stable/2019-08-01/virtualWan.json
  - stable/2019-08-01/vmssNetworkInterface.json
  - stable/2019-08-01/vmssPublicIpAddress.json
  - stable/2019-08-01/webapplicationfirewall.json
```

### Tag: package-2019-07

These settings apply only when `--tag=package-2019-07` is specified on the command line.

```yaml $(tag) == 'package-2019-07'
input-file:
  - stable/2019-07-01/applicationGateway.json
  - stable/2019-07-01/applicationSecurityGroup.json
  - stable/2019-07-01/availableDelegations.json
  - stable/2019-07-01/azureFirewall.json
  - stable/2019-07-01/azureFirewallFqdnTag.json
  - stable/2019-07-01/bastionHost.json
  - stable/2019-07-01/checkDnsAvailability.json
  - stable/2019-07-01/ddosCustomPolicy.json
  - stable/2019-07-01/ddosProtectionPlan.json
  - stable/2019-07-01/endpointService.json
  - stable/2019-07-01/expressRouteCircuit.json
  - stable/2019-07-01/expressRouteCrossConnection.json
  - stable/2019-07-01/expressRouteGateway.json
  - stable/2019-07-01/expressRoutePort.json
  - stable/2019-07-01/firewallPolicy.json
  - stable/2019-07-01/loadBalancer.json
  - stable/2019-07-01/natGateway.json
  - stable/2019-07-01/network.json
  - stable/2019-07-01/networkInterface.json
  - stable/2019-07-01/networkProfile.json
  - stable/2019-07-01/networkSecurityGroup.json
  - stable/2019-07-01/networkWatcher.json
  - stable/2019-07-01/networkWatcherConnectionMonitorV1.json
  - stable/2019-07-01/operation.json
  - stable/2019-07-01/privateEndpoint.json
  - stable/2019-07-01/privateLinkService.json
  - stable/2019-07-01/publicIpAddress.json
  - stable/2019-07-01/publicIpPrefix.json
  - stable/2019-07-01/routeFilter.json
  - stable/2019-07-01/routeTable.json
  - stable/2019-07-01/serviceCommunity.json
  - stable/2019-07-01/serviceEndpointPolicy.json
  - stable/2019-07-01/serviceTags.json
  - stable/2019-07-01/usage.json
  - stable/2019-07-01/virtualNetwork.json
  - stable/2019-07-01/virtualNetworkGateway.json
  - stable/2019-07-01/virtualNetworkTap.json
  - stable/2019-07-01/virtualRouter.json
  - stable/2019-07-01/virtualWan.json
  - stable/2019-07-01/vmssNetworkInterface.json
  - stable/2019-07-01/vmssPublicIpAddress.json
  - stable/2019-07-01/webapplicationfirewall.json
```

### Tag: package-2019-06

These settings apply only when `--tag=package-2019-06` is specified on the command line.

```yaml $(tag) == 'package-2019-06'
input-file:
  - stable/2019-06-01/applicationGateway.json
  - stable/2019-06-01/applicationSecurityGroup.json
  - stable/2019-06-01/availableDelegations.json
  - stable/2019-06-01/azureFirewall.json
  - stable/2019-06-01/azureFirewallFqdnTag.json
  - stable/2019-06-01/bastionHost.json
  - stable/2019-06-01/checkDnsAvailability.json
  - stable/2019-06-01/ddosCustomPolicy.json
  - stable/2019-06-01/ddosProtectionPlan.json
  - stable/2019-06-01/endpointService.json
  - stable/2019-06-01/expressRouteCircuit.json
  - stable/2019-06-01/expressRouteCrossConnection.json
  - stable/2019-06-01/expressRouteGateway.json
  - stable/2019-06-01/expressRoutePort.json
  - stable/2019-06-01/firewallPolicy.json
  - stable/2019-06-01/loadBalancer.json
  - stable/2019-06-01/natGateway.json
  - stable/2019-06-01/network.json
  - stable/2019-06-01/networkInterface.json
  - stable/2019-06-01/networkProfile.json
  - stable/2019-06-01/networkSecurityGroup.json
  - stable/2019-06-01/networkWatcher.json
  - stable/2019-06-01/networkWatcherConnectionMonitorV1.json
  - stable/2019-06-01/operation.json
  - stable/2019-06-01/privateEndpoint.json
  - stable/2019-06-01/privateLinkService.json
  - stable/2019-06-01/publicIpAddress.json
  - stable/2019-06-01/publicIpPrefix.json
  - stable/2019-06-01/routeFilter.json
  - stable/2019-06-01/routeTable.json
  - stable/2019-06-01/serviceCommunity.json
  - stable/2019-06-01/serviceEndpointPolicy.json
  - stable/2019-06-01/serviceTags.json
  - stable/2019-06-01/usage.json
  - stable/2019-06-01/virtualNetwork.json
  - stable/2019-06-01/virtualNetworkGateway.json
  - stable/2019-06-01/virtualNetworkTap.json
  - stable/2019-06-01/virtualWan.json
  - stable/2019-06-01/vmssNetworkInterface.json
  - stable/2019-06-01/vmssPublicIpAddress.json
  - stable/2019-06-01/webapplicationfirewall.json
```

### Tag: package-2019-04

These settings apply only when `--tag=package-2019-04` is specified on the command line.

```yaml $(tag) == 'package-2019-04'
input-file:
  - stable/2019-04-01/applicationGateway.json
  - stable/2019-04-01/applicationSecurityGroup.json
  - stable/2019-04-01/availableDelegations.json
  - stable/2019-04-01/azureFirewall.json
  - stable/2019-04-01/azureFirewallFqdnTag.json
  - stable/2019-04-01/bastionHost.json
  - stable/2019-04-01/checkDnsAvailability.json
  - stable/2019-04-01/ddosCustomPolicy.json
  - stable/2019-04-01/ddosProtectionPlan.json
  - stable/2019-04-01/endpointService.json
  - stable/2019-04-01/expressRouteCircuit.json
  - stable/2019-04-01/expressRouteCrossConnection.json
  - stable/2019-04-01/expressRouteGateway.json
  - stable/2019-04-01/expressRoutePort.json
  - stable/2019-04-01/privateEndpoint.json
  - stable/2019-04-01/privateLinkService.json
  - stable/2019-04-01/loadBalancer.json
  - stable/2019-04-01/natGateway.json
  - stable/2019-04-01/network.json
  - stable/2019-04-01/networkInterface.json
  - stable/2019-04-01/networkProfile.json
  - stable/2019-04-01/networkSecurityGroup.json
  - stable/2019-04-01/networkWatcher.json
  - stable/2019-04-01/operation.json
  - stable/2019-04-01/publicIpAddress.json
  - stable/2019-04-01/publicIpPrefix.json
  - stable/2019-04-01/routeFilter.json
  - stable/2019-04-01/routeTable.json
  - stable/2019-04-01/serviceCommunity.json
  - stable/2019-04-01/serviceEndpointPolicy.json
  - stable/2019-04-01/serviceTags.json
  - stable/2019-04-01/usage.json
  - stable/2019-04-01/virtualNetwork.json
  - stable/2019-04-01/virtualNetworkGateway.json
  - stable/2019-04-01/virtualNetworkTap.json
  - stable/2019-04-01/virtualWan.json
  - stable/2019-04-01/vmssNetworkInterface.json
  - stable/2019-04-01/vmssPublicIpAddress.json
  - stable/2019-04-01/webapplicationfirewall.json
```

### Tag: package-2019-02

These settings apply only when `--tag=package-2019-02` is specified on the command line.

```yaml $(tag) == 'package-2019-02'
input-file:
  - stable/2019-02-01/applicationGateway.json
  - stable/2019-02-01/applicationSecurityGroup.json
  - stable/2019-02-01/availableDelegations.json
  - stable/2019-02-01/azureFirewall.json
  - stable/2019-02-01/azureFirewallFqdnTag.json
  - stable/2019-02-01/checkDnsAvailability.json
  - stable/2019-02-01/ddosCustomPolicy.json
  - stable/2019-02-01/ddosProtectionPlan.json
  - stable/2019-02-01/endpointService.json
  - stable/2019-02-01/expressRouteCircuit.json
  - stable/2019-02-01/expressRouteCrossConnection.json
  - stable/2019-02-01/expressRouteGateway.json
  - stable/2019-02-01/expressRoutePort.json
  - stable/2019-02-01/interfaceEndpoint.json
  - stable/2019-02-01/loadBalancer.json
  - stable/2019-02-01/natGateway.json
  - stable/2019-02-01/network.json
  - stable/2019-02-01/networkInterface.json
  - stable/2019-02-01/networkProfile.json
  - stable/2019-02-01/networkSecurityGroup.json
  - stable/2019-02-01/networkWatcher.json
  - stable/2019-02-01/operation.json
  - stable/2019-02-01/publicIpAddress.json
  - stable/2019-02-01/publicIpPrefix.json
  - stable/2019-02-01/routeFilter.json
  - stable/2019-02-01/routeTable.json
  - stable/2019-02-01/serviceCommunity.json
  - stable/2019-02-01/serviceEndpointPolicy.json
  - stable/2019-02-01/usage.json
  - stable/2019-02-01/virtualNetwork.json
  - stable/2019-02-01/virtualNetworkGateway.json
  - stable/2019-02-01/virtualNetworkTap.json
  - stable/2019-02-01/virtualWan.json
  - stable/2019-02-01/vmssNetworkInterface.json
  - stable/2019-02-01/vmssPublicIpAddress.json
  - stable/2019-02-01/webapplicationfirewall.json
```

### Tag: package-2018-12

These settings apply only when `--tag=package-2018-12` is specified on the command line.

```yaml $(tag) == 'package-2018-12'
input-file:
  - stable/2018-12-01/applicationGateway.json
  - stable/2018-12-01/applicationSecurityGroup.json
  - stable/2018-12-01/availableDelegations.json
  - stable/2018-12-01/azureFirewall.json
  - stable/2018-12-01/azureFirewallFqdnTag.json
  - stable/2018-12-01/checkDnsAvailability.json
  - stable/2018-12-01/ddosCustomPolicy.json
  - stable/2018-12-01/ddosProtectionPlan.json
  - stable/2018-12-01/endpointService.json
  - stable/2018-12-01/expressRouteCircuit.json
  - stable/2018-12-01/expressRouteCrossConnection.json
  - stable/2018-12-01/expressRouteGateway.json
  - stable/2018-12-01/expressRoutePort.json
  - stable/2018-12-01/interfaceEndpoint.json
  - stable/2018-12-01/loadBalancer.json
  - stable/2018-12-01/network.json
  - stable/2018-12-01/networkInterface.json
  - stable/2018-12-01/networkProfile.json
  - stable/2018-12-01/networkSecurityGroup.json
  - stable/2018-12-01/networkWatcher.json
  - stable/2018-12-01/operation.json
  - stable/2018-12-01/publicIpAddress.json
  - stable/2018-12-01/publicIpPrefix.json
  - stable/2018-12-01/routeFilter.json
  - stable/2018-12-01/routeTable.json
  - stable/2018-12-01/serviceCommunity.json
  - stable/2018-12-01/serviceEndpointPolicy.json
  - stable/2018-12-01/usage.json
  - stable/2018-12-01/virtualNetwork.json
  - stable/2018-12-01/virtualNetworkGateway.json
  - stable/2018-12-01/virtualNetworkTap.json
  - stable/2018-12-01/virtualWan.json
  - stable/2018-12-01/vmssNetworkInterface.json
  - stable/2018-12-01/vmssPublicIpAddress.json
  - stable/2018-12-01/webapplicationfirewall.json
```

### Tag: package-2018-12-only

These settings apply only when `--tag=package-2018-12-only` is specified on the command line.

```yaml $(tag) == 'package-2018-12-only'
input-file:
  - stable/2018-12-01/applicationGateway.json
  - stable/2018-12-01/applicationSecurityGroup.json
  - stable/2018-12-01/availableDelegations.json
  - stable/2018-12-01/azureFirewall.json
  - stable/2018-12-01/azureFirewallFqdnTag.json
  - stable/2018-12-01/checkDnsAvailability.json
  - stable/2018-12-01/ddosCustomPolicy.json
  - stable/2018-12-01/ddosProtectionPlan.json
  - stable/2018-12-01/endpointService.json
  - stable/2018-12-01/expressRouteCircuit.json
  - stable/2018-12-01/expressRouteCrossConnection.json
  - stable/2018-12-01/expressRouteGateway.json
  - stable/2018-12-01/expressRoutePort.json
  - stable/2018-12-01/interfaceEndpoint.json
  - stable/2018-12-01/loadBalancer.json
  - stable/2018-12-01/network.json
  - stable/2018-12-01/networkInterface.json
  - stable/2018-12-01/networkProfile.json
  - stable/2018-12-01/networkSecurityGroup.json
  - stable/2018-12-01/networkWatcher.json
  - stable/2018-12-01/operation.json
  - stable/2018-12-01/publicIpAddress.json
  - stable/2018-12-01/publicIpPrefix.json
  - stable/2018-12-01/routeFilter.json
  - stable/2018-12-01/routeTable.json
  - stable/2018-12-01/serviceCommunity.json
  - stable/2018-12-01/serviceEndpointPolicy.json
  - stable/2018-12-01/usage.json
  - stable/2018-12-01/virtualNetwork.json
  - stable/2018-12-01/virtualNetworkGateway.json
  - stable/2018-12-01/virtualNetworkTap.json
  - stable/2018-12-01/virtualWan.json
```

### Tag: package-2018-11

These settings apply only when `--tag=package-2018-11` is specified on the command line.

```yaml $(tag) == 'package-2018-11'
input-file:
  - stable/2018-11-01/applicationGateway.json
  - stable/2018-11-01/applicationSecurityGroup.json
  - stable/2018-11-01/availableDelegations.json
  - stable/2018-11-01/azureFirewall.json
  - stable/2018-11-01/azureFirewallFqdnTag.json
  - stable/2018-11-01/checkDnsAvailability.json
  - stable/2018-11-01/ddosCustomPolicy.json
  - stable/2018-11-01/ddosProtectionPlan.json
  - stable/2018-11-01/endpointService.json
  - stable/2018-11-01/expressRouteCircuit.json
  - stable/2018-11-01/expressRouteCrossConnection.json
  - stable/2018-11-01/expressRouteGateway.json
  - stable/2018-11-01/expressRoutePort.json
  - stable/2018-11-01/interfaceEndpoint.json
  - stable/2018-11-01/loadBalancer.json
  - stable/2018-11-01/network.json
  - stable/2018-11-01/networkInterface.json
  - stable/2018-11-01/networkProfile.json
  - stable/2018-11-01/networkSecurityGroup.json
  - stable/2018-11-01/networkWatcher.json
  - stable/2018-11-01/operation.json
  - stable/2018-11-01/publicIpAddress.json
  - stable/2018-11-01/publicIpPrefix.json
  - stable/2018-11-01/routeFilter.json
  - stable/2018-11-01/routeTable.json
  - stable/2018-11-01/serviceCommunity.json
  - stable/2018-11-01/serviceEndpointPolicy.json
  - stable/2018-11-01/usage.json
  - stable/2018-11-01/virtualNetwork.json
  - stable/2018-11-01/virtualNetworkGateway.json
  - stable/2018-11-01/virtualNetworkTap.json
  - stable/2018-11-01/virtualWan.json
  - stable/2018-11-01/vmssNetworkInterface.json
  - stable/2018-11-01/vmssPublicIpAddress.json
```

### Tag: package-2018-10

These settings apply only when `--tag=package-2018-10` is specified on the command line.

```yaml $(tag) == 'package-2018-10'
input-file:
  - stable/2018-10-01/applicationGateway.json
  - stable/2018-10-01/applicationSecurityGroup.json
  - stable/2018-10-01/availableDelegations.json
  - stable/2018-10-01/azureFirewall.json
  - stable/2018-10-01/azureFirewallFqdnTag.json
  - stable/2018-10-01/checkDnsAvailability.json
  - stable/2018-10-01/ddosProtectionPlan.json
  - stable/2018-10-01/endpointService.json
  - stable/2018-10-01/expressRouteCircuit.json
  - stable/2018-10-01/expressRouteCrossConnection.json
  - stable/2018-10-01/expressRouteGateway.json
  - stable/2018-10-01/expressRoutePort.json
  - stable/2018-10-01/interfaceEndpoint.json
  - stable/2018-10-01/loadBalancer.json
  - stable/2018-10-01/network.json
  - stable/2018-10-01/networkInterface.json
  - stable/2018-10-01/networkProfile.json
  - stable/2018-10-01/networkSecurityGroup.json
  - stable/2018-10-01/networkWatcher.json
  - stable/2018-10-01/operation.json
  - stable/2018-10-01/publicIpAddress.json
  - stable/2018-10-01/publicIpPrefix.json
  - stable/2018-10-01/routeFilter.json
  - stable/2018-10-01/routeTable.json
  - stable/2018-10-01/serviceCommunity.json
  - stable/2018-10-01/serviceEndpointPolicy.json
  - stable/2018-10-01/usage.json
  - stable/2018-10-01/virtualNetwork.json
  - stable/2018-10-01/virtualNetworkGateway.json
  - stable/2018-10-01/virtualNetworkTap.json
  - stable/2018-10-01/virtualWan.json
  - stable/2018-10-01/vmssNetworkInterface.json
  - stable/2018-10-01/vmssPublicIpAddress.json
```

### Tag: package-2018-08

These settings apply only when `--tag=package-2018-08` is specified on the command line.

```yaml $(tag) == 'package-2018-08'
input-file:
  - stable/2018-08-01/applicationGateway.json
  - stable/2018-08-01/applicationSecurityGroup.json
  - stable/2018-08-01/availableDelegations.json
  - stable/2018-08-01/azureFirewall.json
  - stable/2018-08-01/azureFirewallFqdnTag.json
  - stable/2018-08-01/checkDnsAvailability.json
  - stable/2018-08-01/ddosProtectionPlan.json
  - stable/2018-08-01/endpointService.json
  - stable/2018-08-01/expressRouteCircuit.json
  - stable/2018-08-01/expressRouteCrossConnection.json
  - stable/2018-08-01/expressRouteGateway.json
  - stable/2018-08-01/expressRoutePort.json
  - stable/2018-08-01/interfaceEndpoint.json
  - stable/2018-08-01/loadBalancer.json
  - stable/2018-08-01/network.json
  - stable/2018-08-01/networkInterface.json
  - stable/2018-08-01/networkProfile.json
  - stable/2018-08-01/networkSecurityGroup.json
  - stable/2018-08-01/networkWatcher.json
  - stable/2018-08-01/operation.json
  - stable/2018-08-01/publicIpAddress.json
  - stable/2018-08-01/publicIpPrefix.json
  - stable/2018-08-01/routeFilter.json
  - stable/2018-08-01/routeTable.json
  - stable/2018-08-01/serviceCommunity.json
  - stable/2018-08-01/serviceEndpointPolicy.json
  - stable/2018-08-01/usage.json
  - stable/2018-08-01/virtualNetwork.json
  - stable/2018-08-01/virtualNetworkTap.json
  - stable/2018-08-01/virtualNetworkGateway.json
  - stable/2018-08-01/virtualWan.json
  - stable/2018-08-01/vmssNetworkInterface.json
  - stable/2018-08-01/vmssPublicIpAddress.json
```

### Tag: package-2018-07

These settings apply only when `--tag=package-2018-07` is specified on the command line.

```yaml $(tag) == 'package-2018-07'
input-file:
  - stable/2018-07-01/azureFirewall.json
  - stable/2018-07-01/applicationGateway.json
  - stable/2018-07-01/applicationSecurityGroup.json
  - stable/2018-07-01/checkDnsAvailability.json
  - stable/2018-07-01/ddosProtectionPlan.json
  - stable/2018-07-01/endpointService.json
  - stable/2018-07-01/expressRouteCircuit.json
  - stable/2018-07-01/expressRouteCrossConnection.json
  - stable/2018-07-01/loadBalancer.json
  - stable/2018-07-01/network.json
  - stable/2018-07-01/networkInterface.json
  - stable/2018-07-01/networkSecurityGroup.json
  - stable/2018-07-01/networkWatcher.json
  - stable/2018-07-01/operation.json
  - stable/2018-07-01/publicIpAddress.json
  - stable/2018-07-01/publicIpPrefix.json
  - stable/2018-07-01/routeFilter.json
  - stable/2018-07-01/routeTable.json
  - stable/2018-07-01/serviceCommunity.json
  - stable/2018-07-01/usage.json
  - stable/2018-07-01/virtualNetwork.json
  - stable/2018-07-01/virtualNetworkGateway.json
  - stable/2018-07-01/virtualWan.json
  - stable/2018-07-01/vmssNetworkInterface.json
  - stable/2018-07-01/vmssPublicIpAddress.json
  - stable/2018-07-01/serviceEndpointPolicy.json
```

### Tag: package-2018-06

These settings apply only when `--tag=package-2018-06` is specified on the command line.

```yaml $(tag) == 'package-2018-06'
input-file:
  - stable/2018-06-01/azureFirewall.json
  - stable/2018-06-01/applicationGateway.json
  - stable/2018-06-01/applicationSecurityGroup.json
  - stable/2018-06-01/checkDnsAvailability.json
  - stable/2018-06-01/ddosProtectionPlan.json
  - stable/2018-06-01/endpointService.json
  - stable/2018-06-01/expressRouteCircuit.json
  - stable/2018-06-01/expressRouteCrossConnection.json
  - stable/2018-06-01/loadBalancer.json
  - stable/2018-06-01/network.json
  - stable/2018-06-01/networkInterface.json
  - stable/2018-06-01/networkSecurityGroup.json
  - stable/2018-06-01/networkWatcher.json
  - stable/2018-06-01/operation.json
  - stable/2018-06-01/publicIpAddress.json
  - stable/2018-06-01/routeFilter.json
  - stable/2018-06-01/routeTable.json
  - stable/2018-06-01/serviceCommunity.json
  - stable/2018-06-01/usage.json
  - stable/2018-06-01/virtualNetwork.json
  - stable/2018-06-01/virtualNetworkGateway.json
  - stable/2018-06-01/virtualWan.json
  - stable/2018-06-01/vmssNetworkInterface.json
  - stable/2018-06-01/vmssPublicIpAddress.json
```

### Tag: package-2018-04

These settings apply only when `--tag=package-2018-04` is specified on the command line.

```yaml $(tag) == 'package-2018-04'
input-file:
  - stable/2018-04-01/azureFirewall.json
  - stable/2018-04-01/applicationGateway.json
  - stable/2018-04-01/applicationSecurityGroup.json
  - stable/2018-04-01/checkDnsAvailability.json
  - stable/2018-04-01/ddosProtectionPlan.json
  - stable/2018-04-01/endpointService.json
  - stable/2018-04-01/expressRouteCircuit.json
  - stable/2018-04-01/expressRouteCrossConnection.json
  - stable/2018-04-01/loadBalancer.json
  - stable/2018-04-01/network.json
  - stable/2018-04-01/networkInterface.json
  - stable/2018-04-01/networkSecurityGroup.json
  - stable/2018-04-01/networkWatcher.json
  - stable/2018-04-01/operation.json
  - stable/2018-04-01/publicIpAddress.json
  - stable/2018-04-01/routeFilter.json
  - stable/2018-04-01/routeTable.json
  - stable/2018-04-01/serviceCommunity.json
  - stable/2018-04-01/usage.json
  - stable/2018-04-01/virtualNetwork.json
  - stable/2018-04-01/virtualNetworkGateway.json
  - stable/2018-04-01/virtualWan.json
  - stable/2018-04-01/vmssNetworkInterface.json
  - stable/2018-04-01/vmssPublicIpAddress.json
```

### Tag: package-2018-02

These settings apply only when `--tag=package-2018-02` is specified on the command line.

```yaml $(tag) == 'package-2018-02'
input-file:
  - stable/2018-02-01/applicationGateway.json
  - stable/2018-02-01/applicationSecurityGroup.json
  - stable/2018-02-01/checkDnsAvailability.json
  - stable/2018-02-01/ddosProtectionPlan.json
  - stable/2018-02-01/endpointService.json
  - stable/2018-02-01/expressRouteCircuit.json
  - stable/2018-02-01/expressRouteCrossConnection.json
  - stable/2018-02-01/loadBalancer.json
  - stable/2018-02-01/network.json
  - stable/2018-02-01/networkInterface.json
  - stable/2018-02-01/networkSecurityGroup.json
  - stable/2018-02-01/networkWatcher.json
  - stable/2018-02-01/operation.json
  - stable/2018-02-01/publicIpAddress.json
  - stable/2018-02-01/routeFilter.json
  - stable/2018-02-01/routeTable.json
  - stable/2018-02-01/serviceCommunity.json
  - stable/2018-02-01/usage.json
  - stable/2018-02-01/virtualNetwork.json
  - stable/2018-02-01/virtualNetworkGateway.json
  - stable/2018-02-01/vmssNetworkInterface.json
  - stable/2018-02-01/vmssPublicIpAddress.json
```

### Tag: package-2018-01

These settings apply only when `--tag=package-2018-01` is specified on the command line.

```yaml $(tag) == 'package-2018-01'
input-file:
  - stable/2018-01-01/applicationGateway.json
  - stable/2018-01-01/applicationSecurityGroup.json
  - stable/2018-01-01/checkDnsAvailability.json
  - stable/2018-01-01/endpointService.json
  - stable/2018-01-01/expressRouteCircuit.json
  - stable/2018-01-01/loadBalancer.json
  - stable/2018-01-01/network.json
  - stable/2018-01-01/networkInterface.json
  - stable/2018-01-01/networkSecurityGroup.json
  - stable/2018-01-01/networkWatcher.json
  - stable/2018-01-01/operation.json
  - stable/2018-01-01/publicIpAddress.json
  - stable/2018-01-01/routeFilter.json
  - stable/2018-01-01/routeTable.json
  - stable/2018-01-01/serviceCommunity.json
  - stable/2018-01-01/usage.json
  - stable/2018-01-01/virtualNetwork.json
  - stable/2018-01-01/virtualNetworkGateway.json
  - stable/2018-01-01/vmssNetworkInterface.json
  - stable/2018-01-01/vmssPublicIpAddress.json
```

### Tag: package-2018-01-only

These settings apply only when `--tag=package-2018-01` is specified on the command line.

```yaml $(tag) == 'package-2018-01-only'
input-file:
  - stable/2018-01-01/applicationGateway.json
  - stable/2018-01-01/applicationSecurityGroup.json
  - stable/2018-01-01/checkDnsAvailability.json
  - stable/2018-01-01/endpointService.json
  - stable/2018-01-01/expressRouteCircuit.json
  - stable/2018-01-01/loadBalancer.json
  - stable/2018-01-01/network.json
  - stable/2018-01-01/networkInterface.json
  - stable/2018-01-01/networkSecurityGroup.json
  - stable/2018-01-01/networkWatcher.json
  - stable/2018-01-01/operation.json
  - stable/2018-01-01/publicIpAddress.json
  - stable/2018-01-01/routeFilter.json
  - stable/2018-01-01/routeTable.json
  - stable/2018-01-01/serviceCommunity.json
  - stable/2018-01-01/usage.json
  - stable/2018-01-01/virtualNetwork.json
  - stable/2018-01-01/virtualNetworkGateway.json
```

### Tag: package-2017-11

These settings apply only when `--tag=package-2017-11` is specified on the command line.

```yaml $(tag) == 'package-2017-11'
input-file:
  - stable/2017-11-01/applicationGateway.json
  - stable/2017-11-01/applicationSecurityGroup.json
  - stable/2017-11-01/checkDnsAvailability.json
  - stable/2017-11-01/endpointService.json
  - stable/2017-11-01/expressRouteCircuit.json
  - stable/2017-11-01/loadBalancer.json
  - stable/2017-11-01/network.json
  - stable/2017-11-01/networkInterface.json
  - stable/2017-11-01/networkSecurityGroup.json
  - stable/2017-11-01/networkWatcher.json
  - stable/2017-11-01/operation.json
  - stable/2017-11-01/publicIpAddress.json
  - stable/2017-11-01/routeFilter.json
  - stable/2017-11-01/routeTable.json
  - stable/2017-11-01/serviceCommunity.json
  - stable/2017-11-01/usage.json
  - stable/2017-11-01/virtualNetwork.json
  - stable/2017-11-01/virtualNetworkGateway.json
  - stable/2017-11-01/vmssNetworkInterface.json
  - stable/2017-11-01/vmssPublicIpAddress.json
```

### Tag: package-2017-11-only

These settings apply only when `--tag=package-2017-11-only` is specified on the command line.

```yaml $(tag) == 'package-2017-11-only'
input-file:
  - stable/2017-11-01/applicationGateway.json
  - stable/2017-11-01/applicationSecurityGroup.json
  - stable/2017-11-01/checkDnsAvailability.json
  - stable/2017-11-01/endpointService.json
  - stable/2017-11-01/expressRouteCircuit.json
  - stable/2017-11-01/loadBalancer.json
  - stable/2017-11-01/network.json
  - stable/2017-11-01/networkInterface.json
  - stable/2017-11-01/networkSecurityGroup.json
  - stable/2017-11-01/networkWatcher.json
  - stable/2017-11-01/operation.json
  - stable/2017-11-01/publicIpAddress.json
  - stable/2017-11-01/routeFilter.json
  - stable/2017-11-01/routeTable.json
  - stable/2017-11-01/serviceCommunity.json
  - stable/2017-11-01/usage.json
  - stable/2017-11-01/virtualNetwork.json
  - stable/2017-11-01/virtualNetworkGateway.json
```

### Tag: package-2017-10

These settings apply only when `--tag=package-2017-10` is specified on the command line.

```yaml $(tag) == 'package-2017-10'
input-file:
  - stable/2017-10-01/applicationGateway.json
  - stable/2017-10-01/applicationSecurityGroup.json
  - stable/2017-10-01/checkDnsAvailability.json
  - stable/2017-10-01/endpointService.json
  - stable/2017-10-01/expressRouteCircuit.json
  - stable/2017-10-01/loadBalancer.json
  - stable/2017-10-01/network.json
  - stable/2017-10-01/networkInterface.json
  - stable/2017-10-01/networkSecurityGroup.json
  - stable/2017-10-01/networkWatcher.json
  - stable/2017-10-01/operation.json
  - stable/2017-10-01/publicIpAddress.json
  - stable/2017-10-01/routeFilter.json
  - stable/2017-10-01/routeTable.json
  - stable/2017-10-01/serviceCommunity.json
  - stable/2017-10-01/usage.json
  - stable/2017-10-01/virtualNetwork.json
  - stable/2017-10-01/virtualNetworkGateway.json
  - stable/2017-10-01/vmssNetworkInterface.json
  - stable/2017-10-01/vmssPublicIpAddress.json
```

### Tag: package-2017-10-only

These settings apply only when `--tag=package-2017-10-only` is specified on the command line.

```yaml $(tag) == 'package-2017-10-only'
input-file:
  - stable/2017-10-01/applicationGateway.json
  - stable/2017-10-01/applicationSecurityGroup.json
  - stable/2017-10-01/checkDnsAvailability.json
  - stable/2017-10-01/endpointService.json
  - stable/2017-10-01/expressRouteCircuit.json
  - stable/2017-10-01/loadBalancer.json
  - stable/2017-10-01/network.json
  - stable/2017-10-01/networkInterface.json
  - stable/2017-10-01/networkSecurityGroup.json
  - stable/2017-10-01/networkWatcher.json
  - stable/2017-10-01/operation.json
  - stable/2017-10-01/publicIpAddress.json
  - stable/2017-10-01/routeFilter.json
  - stable/2017-10-01/routeTable.json
  - stable/2017-10-01/serviceCommunity.json
  - stable/2017-10-01/usage.json
  - stable/2017-10-01/virtualNetwork.json
  - stable/2017-10-01/virtualNetworkGateway.json
```

### Tag: package-2017-09

These settings apply only when `--tag=package-2017-09` is specified on the command line.

```yaml $(tag) == 'package-2017-09'
input-file:
  - stable/2017-09-01/applicationGateway.json
  - stable/2017-09-01/applicationSecurityGroup.json
  - stable/2017-09-01/checkDnsAvailability.json
  - stable/2017-09-01/endpointService.json
  - stable/2017-09-01/expressRouteCircuit.json
  - stable/2017-09-01/loadBalancer.json
  - stable/2017-09-01/network.json
  - stable/2017-09-01/networkInterface.json
  - stable/2017-09-01/networkSecurityGroup.json
  - stable/2017-09-01/networkWatcher.json
  - stable/2017-09-01/operation.json
  - stable/2017-09-01/publicIpAddress.json
  - stable/2017-09-01/routeFilter.json
  - stable/2017-09-01/routeTable.json
  - stable/2017-09-01/serviceCommunity.json
  - stable/2017-09-01/usage.json
  - stable/2017-09-01/virtualNetwork.json
  - stable/2017-09-01/virtualNetworkGateway.json
  - stable/2017-09-01/vmssNetworkInterface.json
  - stable/2017-09-01/vmssPublicIpAddress.json
```

### Tag: package-2017-09-only

These settings apply only when `--tag=package-2017-09-only` is specified on the command line.

```yaml $(tag) == 'package-2017-09-only'
input-file:
  - stable/2017-09-01/applicationGateway.json
  - stable/2017-09-01/applicationSecurityGroup.json
  - stable/2017-09-01/checkDnsAvailability.json
  - stable/2017-09-01/endpointService.json
  - stable/2017-09-01/expressRouteCircuit.json
  - stable/2017-09-01/loadBalancer.json
  - stable/2017-09-01/network.json
  - stable/2017-09-01/networkInterface.json
  - stable/2017-09-01/networkSecurityGroup.json
  - stable/2017-09-01/networkWatcher.json
  - stable/2017-09-01/operation.json
  - stable/2017-09-01/publicIpAddress.json
  - stable/2017-09-01/routeFilter.json
  - stable/2017-09-01/routeTable.json
  - stable/2017-09-01/serviceCommunity.json
  - stable/2017-09-01/usage.json
  - stable/2017-09-01/virtualNetwork.json
  - stable/2017-09-01/virtualNetworkGateway.json
```

### Tag: package-2017-08

These settings apply only when `--tag=package-2017-08` is specified on the command line.

```yaml $(tag) == 'package-2017-08'
input-file:
  - stable/2017-08-01/applicationGateway.json
  - stable/2017-08-01/checkDnsAvailability.json
  - stable/2017-08-01/endpointService.json
  - stable/2017-08-01/expressRouteCircuit.json
  - stable/2017-08-01/loadBalancer.json
  - stable/2017-08-01/network.json
  - stable/2017-08-01/networkInterface.json
  - stable/2017-08-01/networkSecurityGroup.json
  - stable/2017-08-01/networkWatcher.json
  - stable/2017-08-01/publicIpAddress.json
  - stable/2017-08-01/routeFilter.json
  - stable/2017-08-01/routeTable.json
  - stable/2017-08-01/serviceCommunity.json
  - stable/2017-08-01/usage.json
  - stable/2017-08-01/virtualNetwork.json
  - stable/2017-08-01/virtualNetworkGateway.json
  - stable/2017-08-01/vmssNetworkInterface.json
  - stable/2017-08-01/vmssPublicIpAddress.json
```

### Tag: package-2017-06

These settings apply only when `--tag=package-2017-06` is specified on the command line.

```yaml $(tag) == 'package-2017-06'
input-file:
  - stable/2017-06-01/applicationGateway.json
  - stable/2017-06-01/checkDnsAvailability.json
  - stable/2017-06-01/endpointService.json
  - stable/2017-06-01/expressRouteCircuit.json
  - stable/2017-06-01/loadBalancer.json
  - stable/2017-06-01/network.json
  - stable/2017-06-01/networkInterface.json
  - stable/2017-06-01/networkSecurityGroup.json
  - stable/2017-06-01/networkWatcher.json
  - stable/2017-06-01/publicIpAddress.json
  - stable/2017-06-01/routeFilter.json
  - stable/2017-06-01/routeTable.json
  - stable/2017-06-01/serviceCommunity.json
  - stable/2017-06-01/usage.json
  - stable/2017-06-01/virtualNetwork.json
  - stable/2017-06-01/virtualNetworkGateway.json
  - stable/2017-06-01/vmssNetworkInterface.json
  - stable/2017-06-01/vmssPublicIpAddress.json
```

### Tag: package-2017-03

These settings apply only when `--tag=package-2017-03` is specified on the command line.

```yaml $(tag) == 'package-2017-03'
input-file:
  - stable/2017-03-01/applicationGateway.json
  - stable/2017-03-01/checkDnsAvailability.json
  - stable/2017-03-01/expressRouteCircuit.json
  - stable/2017-03-01/loadBalancer.json
  - stable/2017-03-01/network.json
  - stable/2017-03-01/networkInterface.json
  - stable/2017-03-01/networkSecurityGroup.json
  - stable/2017-03-01/networkWatcher.json
  - stable/2017-03-01/publicIpAddress.json
  - stable/2017-03-01/routeFilter.json
  - stable/2017-03-01/routeTable.json
  - stable/2017-03-01/serviceCommunity.json
  - stable/2017-03-01/usage.json
  - stable/2017-03-01/virtualNetwork.json
  - stable/2017-03-01/virtualNetworkGateway.json
  - stable/2017-03-01/vmssNetworkInterface.json
  - stable/2017-03-01/vmssPublicIpAddress.json
```

### Tag: package-2017-03-only

These settings apply only when `--tag=package-2017-03-only` is specified on the command line.

```yaml $(tag) == 'package-2017-03-only'
input-file:
  - stable/2017-03-01/applicationGateway.json
  - stable/2017-03-01/checkDnsAvailability.json
  - stable/2017-03-01/expressRouteCircuit.json
  - stable/2017-03-01/loadBalancer.json
  - stable/2017-03-01/network.json
  - stable/2017-03-01/networkInterface.json
  - stable/2017-03-01/networkSecurityGroup.json
  - stable/2017-03-01/networkWatcher.json
  - stable/2017-03-01/publicIpAddress.json
  - stable/2017-03-01/routeFilter.json
  - stable/2017-03-01/routeTable.json
  - stable/2017-03-01/serviceCommunity.json
  - stable/2017-03-01/usage.json
  - stable/2017-03-01/virtualNetwork.json
  - stable/2017-03-01/virtualNetworkGateway.json
```

### Tag: package-2017-03-30-only

These settings apply only when `--tag=package-2017-03-30-only` is specified on the command line.

```yaml $(tag) == 'package-2017-03-30-only'
input-file:
  - stable/2017-09-01/vmssNetworkInterface.json
  - stable/2017-09-01/vmssPublicIpAddress.json
```

### Tag: package-2016-12

These settings apply only when `--tag=package-2016-12` is specified on the command line.

```yaml $(tag) == 'package-2016-12'
input-file:
  - stable/2016-12-01/vmssNetworkInterface.json
  - stable/2016-12-01/applicationGateway.json
  - stable/2016-12-01/checkDnsAvailability.json
  - stable/2016-12-01/expressRouteCircuit.json
  - stable/2016-12-01/loadBalancer.json
  - stable/2016-12-01/network.json
  - stable/2016-12-01/networkInterface.json
  - stable/2016-12-01/networkSecurityGroup.json
  - stable/2016-12-01/networkWatcher.json
  - stable/2016-12-01/publicIpAddress.json
  - stable/2016-12-01/routeFilter.json
  - stable/2016-12-01/routeTable.json
  - stable/2016-12-01/serviceCommunity.json
  - stable/2016-12-01/usage.json
  - stable/2016-12-01/virtualNetwork.json
  - stable/2016-12-01/virtualNetworkGateway.json
```

### Tag: package-2016-09

These settings apply only when `--tag=package-2016-09` is specified on the command line.

```yaml $(tag) == 'package-2016-09'
input-file:
  - stable/2016-09-01/vmssNetworkInterface.json
  - stable/2016-09-01/applicationGateway.json
  - stable/2016-09-01/checkDnsAvailability.json
  - stable/2016-09-01/expressRouteCircuit.json
  - stable/2016-09-01/loadBalancer.json
  - stable/2016-09-01/network.json
  - stable/2016-09-01/networkInterface.json
  - stable/2016-09-01/networkSecurityGroup.json
  - stable/2016-09-01/networkWatcher.json
  - stable/2016-09-01/publicIpAddress.json
  - stable/2016-09-01/routeTable.json
  - stable/2016-09-01/usage.json
  - stable/2016-09-01/virtualNetwork.json
  - stable/2016-09-01/virtualNetworkGateway.json
```

### Tag: package-2016-06

These settings apply only when `--tag=package-2016-06` is specified on the command line.

```yaml $(tag) == 'package-2016-06'
input-file:
  - stable/2016-06-01/network.json
```

### Tag: package-2016-03

These settings apply only when `--tag=package-2016-03` is specified on the command line.

```yaml $(tag) == 'package-2016-03'
input-file:
  - stable/2016-03-30/network.json
```

### Tag: package-2015-06split

These settings apply only when `--tag=package-2015-06split` is specified on the command line.

```yaml $(tag) == 'package-2015-06split'
input-file:
  - stable/2015-06-15/applicationGateway.json
  - stable/2015-06-15/checkDnsAvailability.json
  - stable/2015-06-15/expressRouteCircuit.json
  - stable/2015-06-15/loadBalancer.json
  - stable/2015-06-15/network.json
  - stable/2015-06-15/networkInterface.json
  - stable/2015-06-15/networkSecurityGroup.json
  - stable/2015-06-15/publicIpAddress.json
  - stable/2015-06-15/routeTable.json
  - stable/2015-06-15/usage.json
  - stable/2015-06-15/virtualNetwork.json
  - stable/2015-06-15/virtualNetworkGateway.json
  - stable/2015-06-15/vmssNetworkInterface.json
```

### Tag: package-2015-05-preview

These settings apply only when `--tag=package-2015-05-preview` is specified on the command line.

```yaml $(tag) == 'package-2015-05-preview'
input-file:
  - preview/2015-05-01-preview/network.json
```

### Tag: profile-hybrid-2020-09-01

These settings apply only when `--tag=profile-hybrid-2020-09-01` is specified on the command line.

```yaml $(tag) == 'profile-hybrid-2020-09-01'
input-file:
  - stable/2018-11-01/virtualNetworkGateway.json
  - stable/2018-11-01/loadBalancer.json
  - stable/2018-11-01/network.json
  - stable/2018-11-01/networkInterface.json
  - stable/2018-11-01/networkSecurityGroup.json
  - stable/2018-11-01/operation.json
  - stable/2018-11-01/publicIpAddress.json
  - stable/2018-11-01/routeTable.json
  - stable/2018-11-01/virtualNetwork.json
```

## Suppression

```yaml
directive:
  - suppress: ResourceNameRestriction
    from: virtualWan.json
    reason: virtualHubName is an existing parent resource path parameter established in prior API versions. Adding a pattern constraint would be a breaking change to 2025-05-01 and earlier versions.
  - suppress: ProvisioningStateMustBeReadOnly
    from: virtualWan.json
    reason: The Common.ProvisioningState type is marked readOnly in TypeSpec via @visibility(Lifecycle.Read), but the autorest emitter places readOnly as a sibling of $ref rather than in the type definition itself. The linter does not follow $ref siblings per OpenAPI 2.0 spec. Known issue https://github.com/Azure/azure-openapi-validator/issues/637
  - suppress: PutRequestResponseSchemeArm
    from: virtualNetworkAppliance.json
    reason: Known issue. Github link https://github.com/Azure/azure-openapi-validator/issues/752
  - suppress: RequiredPropertiesMissingInResourceModel
    from: virtualNetworkAppliance.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: networkManagerConnectivityConfiguration.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: networkManagerSecurityUserConfiguration.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: networkManagerSecurityAdminConfiguration.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: networkManager.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: networkManagerGroup.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: networkManagerEffectiveConfiguration.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: networkManagerActiveConfiguration.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: DeleteResponseCodes
    from: networkManagerRoutingConfiguration.json
    reason: support response code 200 for delete operations
  - suppress: DeleteResponseCodes
    from: networkManagerSecurityUserConfiguration.json
    reason: support response code 200 for delete operations
  - suppress: BodyTopLevelProperties
    from: networkManagerSecurityUserConfiguration.json
    reason: This is a false alarm for a list response. Arm documentation states 'Collection Get calls must only have "value" and "nextLink" as top level properties in its model.'
  - suppress: BodyTopLevelProperties
    from: networkManagerRoutingConfiguration.json
    reason: This is a false alarm for a list response. Arm documentation states 'Collection Get calls must only have "value" and "nextLink" as top level properties in its model.'
  - suppress: SystemDataDefinitionsCommonTypes
    from: networkManagerSecurityUserConfiguration.json
    reason: All microsoft.network specs reference a seperate systemData defined in networking file. If we use the common type, it causes duplicate schema error in dotnet sdk generation.
  - suppress: SystemDataDefinitionsCommonTypes
    from: networkManagerRoutingConfiguration.json
    reason: All microsoft.network specs reference a seperate systemData defined in networking file. If we use the common type, it causes duplicate schema error in dotnet sdk generation.
  - suppress: RequiredPropertiesMissingInResourceModel
    from: applicationGateway.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: applicationSecurityGroup.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: azureFirewall.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: azureFirewallFqdnTag.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: bastionHost.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: checkDnsAvailability.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: customIpPrefix.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: ddosCustomPolicy.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: ddosProtectionPlan.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: endpointService.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: expressRouteCircuit.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: expressRouteCrossConnection.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: expressRouteGateway.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: expressRoutePort.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: firewallPolicy.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: ipGroups.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: loadBalancer.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: masterCustomIpPrefix.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: natGateway.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: networkInterface.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: networkSecurityGroup.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: networkVirtualAppliance.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: networkWatcher.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: operation.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: publicIpAddress.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: publicIpPrefix.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: routeFilter.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: routeTable.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: securityPartnerProvider.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: serviceCommunity.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: AvoidNestedProperties
    where: $.definitions.ServiceTagInformation.properties.properties
    reason: No x-ms-client-flatten by design
  - suppress: RequiredPropertiesMissingInResourceModel
    from: usage.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: virtualNetwork.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: serviceEndpointPolicy.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: virtualNetworkTap.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: virtualRouter.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: virtualNetworkGateway.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: privateEndpoint.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: privateLinkService.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: networkProfile.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: availableDelegations.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: TrackedResourceListByImmediateParent
    reason: Another list APIs naming approach is used over the specs
  - suppress: EnumInsteadOfBoolean
    reason: Booleans are used by networking APIs
  - suppress: GetInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Network/locations/{location}/CheckDnsNameAvailability"].get.operationId
    reason: Customized verb is used for API
  - suppress: GetInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/CheckIPAddressAvailability"].get.operationId
    reason: Customized verb is used for API
  - suppress: PutInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/ExpressRoutePorts/{expressRoutePortName}/links/{linkName}"].put.operationId
    reason: Child resource is auto-created when top-level resource is created.
  - suppress: PutInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/connections/{virtualNetworkGatewayConnectionName}/sharedkey"].put.operationId
    reason: Customized verb is used for API
  - suppress: PostOperationIdContainsUrlVerb
    from: networkWatcher.json
    reason: Customized verbs are used for API
  - suppress: PostOperationIdContainsUrlVerb
    from: expressRouteCircuit.json
    reason: Customized verbs are used for API
  - suppress: PostOperationIdContainsUrlVerb
    from: expressRouteCrossConnection.json
    reason: Customized verbs are used for API
  - suppress: OperationIdNounVerb
    from: vmssPublicIpAddress.json
    reason: VMSS specs have custom naming
  - suppress: OperationIdNounVerb
    from: vmssNetworkInterface.json
    reason: VMSS specs have custom naming
  - suppress: BodyTopLevelProperties
    from: virtualNetworkGateway.json
    reason: shipped. fixing this causes breaking change in resource
  - suppress: RequiredPropertiesMissingInResourceModel
    from: webapplicationfirewall.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: PostOperationIdContainsUrlVerb
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationGateways/{applicationGatewayName}/getBackendHealthOnDemand"].post.operationId
    reason: Customized verb is used for API
  - suppress: PostOperationIdContainsUrlVerb
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualWans/{virtualWANName}/vpnConfiguration"].post.operationId
    reason: Customized verb is used for API
  - suppress: ListInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/applicationGateways/{applicationGatewayName}/backendhealth"].post.operationId
    reason: Customized verb is used for API
  - suppress: ListInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkInterfaces/{networkInterfaceName}/effectiveRouteTable"].post.operationId
    reason: Customized verb is used for API
  - suppress: ListInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/securityGroupView"].post.operationId
    reason: Customized verb is used for API
  - suppress: ListInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionMonitors/{connectionMonitorName}/query"].post.operationId
    reason: Customized verb is used for API
  - suppress: ListInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/networkConfigurationDiagnostic"].post.operationId
    reason: Customized verb is used for API
  - suppress: ListInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/CheckIPAddressAvailability"].get.operationId
    reason: Customized verb is used for API
  - suppress: ListInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}/getBgpPeerStatus"].post.operationId
    reason: Customized verb is used for API
  - suppress: ListInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}/getLearnedRoutes"].post.operationId
    reason: Customized verb is used for API
  - suppress: ListInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}/getAdvertisedRoutes"].post.operationId
    reason: Customized verb is used for API
  - suppress: ListInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworkGateways/{virtualNetworkGatewayName}/getVpnClientConnectionHealth"].post.operationId
    reason: Customized verb is used for API
  - suppress: ListInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualWans/{virtualWANName}/supportedSecurityProviders"].get.operationId
    reason: Customized verb is used for API
  - suppress: GetInOperationName
    where: $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualWans/{virtualWANName}/supportedSecurityProviders"].get.operationId
    reason: Customized verb is used for API
  - suppress: RequiredPropertiesMissingInResourceModel
    from: ipAllocation.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: dscpConfiguration.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: R3023
    from: networkManagerGroupMembership.json
    reason: Extension Resource, not new RP.
  - suppress: XmsIdentifierValidation
    from: networkManagerGroupMembership.json
    reason: By design, no id is needed for groupmembership resources.
  - suppress: ResourceNameRestriction
    from: virtualNetworkGateway.json
    reason: The resource name parameter 'virtualNetworkGatewayName' is not defined with a 'pattern' restriction. Suppress it to avoid breaking change because it is referenced by all Virtual Network Gateway APIs.
  - suppress: ResourceNameRestriction
    from: expressRoute.json
    where:
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCircuits/{circuitName}/authorizations/{authorizationName}/listKeys"]
      - $.paths["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRoutePorts/{expressRoutePortName}/authorizations/{authorizationName}/listKeys"]
    reason: The resource name parameters 'circuitName', 'authorizationName' and 'expressRoutePortName' are existing parent/resource path parameters shipped in prior API versions without a 'pattern' restriction. Adding a pattern constraint now would be a breaking change, and these same parameters are referenced by all existing ExpressRoute circuit/port authorization APIs.
  - suppress: ParametersInPost
    from: virtualNetworkGateway.json
    reason: There are existing APIs in the file using the same format. Suppress it to avoid breaking change because it is referenced by all Virtual Network Gateway APIs.
  - suppress: ParametersInPost
    from: expressRoute.json
    reason: Backend APIs require these as query parameters for consistency with existing VirtualNetworkGateway failover APIs.
  - suppress: ParametersInPost
    from: virtualWan.json
    reason: Backend APIs require these as query parameters for consistency with existing VirtualNetworkGateway failover and insights APIs.
  - suppress: AvoidAdditionalProperties
    from: virtualNetworkGateway.json
    reason: We are using Dictionaries in the NRP APIs which are already rolled out. Suppress it since this is used by the Gateway Resiliency APIs.
    where:
      - $.definitions.GatewayRouteSet.properties.details
      - $.definitions.GatewayRouteSetsInformation.properties.circuitsMetadataMap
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
  - repo: azure-sdk-for-node
  - repo: azure-sdk-for-ruby
    after_scripts:
      - bundle install && rake arm:regen_all_profiles['azure_mgmt_network']
  - repo: azure-resource-manager-schemas
  - repo: azure-powershell
```

## Suppression

```yaml
directive:
  - suppress: RequiredPropertiesMissingInResourceModel
    from: virtualWan.json
    reason: name, id and type properties are inherited from the upper level
  - suppress: RequiredPropertiesMissingInResourceModel
    from: networkwatcher.json
    where: $.definitions.PacketCaptureResult
    reason: Packet capture is a non tracked child resource. It has 'name' and 'id' but does not have a 'type'
  - suppress: RequiredPropertiesMissingInResourceModel
    from: networkwatcher.json
    where: $.definitions.NetworkWatcher
    reason: Network watcher has reference on resource in network.json which contain 'name, 'id' and 'type'
  - suppress: DefinitionsPropertiesNamesCamelCase
    from: networkwatcher.json
    where: $.definitions.ProtocolConfiguration.properties.HTTPConfiguration
    reason: Accidentally shipped with wrong casing - however fixing the casing is introducing a breaking change which is worse than living with the naming violation
  - suppress: DefinitionsPropertiesNamesCamelCase
    from: networkwatcher.json
    where: $.definitions.ConnectionMonitorHttpConfiguration.properties.preferHTTPS
    reason: Accidentally shipped with wrong casing - however fixing the casing is introducing a breaking change which is worse than living with the naming violation
  - suppress: RequiredPropertiesMissingInResourceModel
    from: ipAllocation.json
    reason: name, id and type properties are inherited from the upper level

suppressions:
  - code: ResourceNameRestriction
    from: expressRoute.json
    reason: The resource name parameter 'circuitName' is not defined with a 'pattern' restriction. Suppress it for now to avoid breaking change because it is referenced by all ExpressRoute circuit link failover APIs.
    where:
      - $.paths.["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCircuits/{circuitName}/getCircuitLinkFailoverAllTestsDetails"]
      - $.paths.["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCircuits/{circuitName}/getCircuitLinkFailoverSingleTestDetails"]
      - $.paths.["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCircuits/{circuitName}/startCircuitLinkFailoverTest"]
      - $.paths.["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteCircuits/{circuitName}/stopCircuitLinkFailoverTest"]
  - code: ParametersInPost
    from: expressRoute.json
    reason: Backend APIs require these as query parameters for consistency with existing VirtualNetworkGateway failover APIs.
  - code: ResourceNameRestriction
    from: virtualWan.json
    reason: The resource name parameter 'expressRouteGatewayName' is not defined with a 'pattern' restriction. Suppress it for now to avoid breaking change because it is referenced by all ExpressRoute gateway failover and insights APIs.
    where:
      - $.paths.["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteGateways/{expressRouteGatewayName}/getFailoverAllTestsDetails"]
      - $.paths.["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteGateways/{expressRouteGatewayName}/getFailoverSingleTestDetails"]
      - $.paths.["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteGateways/{expressRouteGatewayName}/startSiteFailoverTest"]
      - $.paths.["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteGateways/{expressRouteGatewayName}/stopSiteFailoverTest"]
      - $.paths.["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteGateways/{expressRouteGatewayName}/getRoutesInformation"]
      - $.paths.["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteGateways/{expressRouteGatewayName}/getResiliencyInformation"]
  - code: ParametersInPost
    from: virtualWan.json
    reason: Backend APIs require these as query parameters for consistency with existing VirtualNetworkGateway failover and insights APIs.
  - code: ResourceNameRestriction
    from: bastionhost.json
    reason: The resource name parameter 'bastionHostName' is not defined with a 'pattern' restriction. Suppress it for now to avoid breaking change because it is referenced by all Bastion APIs.
  - code: LroErrorContent
    reason: CloudError does not follow required error schema. Suppress it for now to avoid breaking change because it is referenced by many files.
  - code: ResourceNameRestriction
    from: virtualWan.json
    reason: The resource name parameter 'gatewayName', 'connectionName', 'linkConnectionName' is not defined with a 'pattern' restriction. Suppress it for now to avoid breaking change because it is referenced by all vpn link connection APIs.
    where:
      - $.paths.["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/vpnGateways/{gatewayName}/vpnConnections/{connectionName}/vpnLinkConnections/{linkConnectionName}/sharedKeys"]
      - $.paths.["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/vpnGateways/{gatewayName}/vpnConnections/{connectionName}/vpnLinkConnections/{linkConnectionName}/sharedKeys/default"]
      - $.paths.["/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/vpnGateways/{gatewayName}/vpnConnections/{connectionName}/vpnLinkConnections/{linkConnectionName}/sharedKeys/default/listSharedKey"]
  - code: BodyTopLevelProperties
    from: virtualWan.json
    reason: False alarm.
    where:
      - $.definitions.ConnectionSharedKeyResultList
```


## Java

See configuration in [readme.java.md](./readme.java.md)
