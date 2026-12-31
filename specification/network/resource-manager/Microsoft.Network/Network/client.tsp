import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";
import "@typespec/versioning";

using Azure.ClientGenerator.Core;
using TypeSpec.Versioning;
using TypeSpec.Http;
using TypeSpec.Rest;
using Azure.ResourceManager;
using Azure.Core;
using Microsoft.Network;

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Generate the IDPS signature override list as a C# pageable resource operation."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  Microsoft.Network.FirewallPolicyIdpsSignaturesOverrides.list,
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicyIdpsSignaturesOverrides.list,
  "GetIdpsSignatureOverrides",
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicyIdpsSignaturesOverrides.patch,
  "Update",
  "csharp"
);
@@clientName(
  Microsoft.Network.LoadBalancers.loadBalancerNetworkInterfacesList,
  "GetNetworkInterfaces",
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# pageable CloudServiceSwap list contract."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  Microsoft.Network.SwapResources.list,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# pageable ExpressRoute connection collection."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  Microsoft.Network.ExpressRouteGateways.list,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# pageable ExpressRoute gateway collection."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  Microsoft.Network.ExpressRouteGateways.listByResourceGroup,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# pageable ExpressRoute subscription listing."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  Microsoft.Network.ExpressRouteGateways.listBySubscription,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# pageable ExpressRoute provider-port collection."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  Microsoft.Network.ExpressRouteProviderPorts.list,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# pageable application gateway WAF rule-set listing."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  Microsoft.Network.ApplicationGatewaysOperationGroup.listAvailableWafRuleSets,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaysOperationGroup.listAvailableWafRuleSets,
  "GetAppGatewayAvailableWafRuleSets",
  "csharp"
);

// The health endpoint returns a string ID; the released object-valued property is a custom convenience wrapper.
@@clientName(
  Microsoft.Network.LoadBalancerHealthPerRulePerBackendAddress.networkInterfaceIPConfigurationId,
  "NetworkInterfaceIPConfigurationResourceId",
  "csharp"
);

// Preserve the released C# operation names on their existing service endpoints.
@@clientName(
  Microsoft.Network.ExpressRouteCircuitPeerings.listArpTable,
  "GetArpTableExpressRouteCircuit",
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteCircuitPeerings.listRoutesTable,
  "GetRoutesTableExpressRouteCircuit",
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteCircuitPeerings.listRoutesTableSummary,
  "GetRoutesTableSummaryExpressRouteCircuit",
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteCircuitPeerings.getPeeringStats,
  "GetPeeringStatsExpressRouteCircuit",
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteCrossConnections.listArpTable,
  "GetArpTableExpressRouteCrossConnection",
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteCrossConnections.listRoutesTable,
  "GetRoutesTableExpressRouteCrossConnection",
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteCrossConnections.listRoutesTableSummary,
  "GetRoutesTableSummaryExpressRouteCrossConnection",
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicies.firewallPolicyIdpsSignaturesList,
  "GetFirewallPolicyIdpsSignature",
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicies.firewallPolicyIdpsSignaturesFilterValuesList,
  "GetFirewallPolicyIdpsSignaturesFilterValue",
  "csharp"
);
@@clientName(
  Microsoft.Network.NetworkInterfaceOperationGroup.networkInterfaceLoadBalancersList,
  "GetNetworkInterfaceLoadBalancers",
  "csharp"
);

// Preserve the released C# property names on their original wire fields.
@@clientName(
  Microsoft.Network.ApplicationGateway.zones,
  "AvailabilityZones",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayPrivateEndpointConnectionProperties.privateLinkServiceConnectionState,
  "ConnectionState",
  "csharp"
);
@@clientName(
  Microsoft.Network.PrivateEndpointConnectionProperties.privateLinkServiceConnectionState,
  "ConnectionState",
  "csharp"
);
@@clientName(
  Microsoft.Network.SwapResourceProperties.slotType,
  "CloudServiceSwapSlotType",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayOnDemandProbe.enableProbeProxyProtocolHeader,
  "IsProbeProxyProtocolHeaderEnabled",
  "csharp"
);
@@clientName(
  Microsoft.Network.ConnectivityInformation.connectionStatus,
  "NetworkConnectionStatus",
  "csharp"
);
@@clientName(
  Microsoft.Network.NetworkManagerDeploymentStatus.deploymentStatus,
  "DeploymentState",
  "csharp"
);
@@clientName(
  Microsoft.Network.PrivateLinkServiceConnectionProperties.privateLinkServiceConnectionState,
  "ConnectionState",
  "csharp"
);
@@clientName(
  Microsoft.Network.NvaInterfaceConfigurationsProperties.type,
  "PropertiesType",
  "csharp"
);
@@clientName(
  Microsoft.Network.TunnelConnectionHealth.lastConnectionEstablishedUtcTime,
  "LastConnectionEstablishedOn",
  "csharp"
);

// In 1.15.0 FlowLogProperties is the format object, not the FlowLogInformation property bag.
@@clientName(
  Microsoft.Network.FlowLogFormatParameters,
  "FlowLogProperties",
  "csharp"
);
@@clientName(
  Microsoft.Network.FlowLogFormatParameters.type,
  "FormatType",
  "csharp"
);
@@clientName(
  Microsoft.Network.FlowLogProperties,
  "FlowLogInformationProperties",
  "csharp"
);
// Both flow-log entry points expose the released active name on the same nested wire field.
@@clientName(
  Microsoft.Network.TrafficAnalyticsProperties.networkWatcherFlowAnalyticsConfiguration,
  "TrafficAnalyticsConfiguration",
  "csharp"
);

// Keep the native connection routing field distinct from the released custom NFV compatibility member.
@@clientName(
  Microsoft.Network.NetworkVirtualApplianceConnectionProperties.routingConfiguration,
  "ConnectionRoutingConfiguration",
  "csharp"
);

// Restore the released C# native date contracts and original security-provider name.
@@alternateType(
  Microsoft.Network.ExpressRouteFailoverConnectionResourceDetails.lastUpdatedTime,
  utcDateTime,
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteFailoverConnectionResourceDetails.lastUpdatedTime,
  "LastUpdatedOn",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteFailoverTestDetails.endTime,
  utcDateTime,
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteFailoverTestDetails.endTime,
  "EndOn",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteFailoverTestDetails.startTime,
  utcDateTime,
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteFailoverTestDetails.startTime,
  "StartOn",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualWanSecurityProvider.type,
  "ProviderType",
  "csharp"
);
@@clientName(
  Microsoft.Network.EffectiveNetworkSecurityGroup.tagMap,
  "TagToIPAddresses",
  "csharp"
);

// Preserve the released C# names without SDK-side type-renaming customizations.
@@clientName(Microsoft.Network.IsRollback, "UndoReservationType", "csharp");

// Preserve the naming requirements used by the released C# provisioning library.
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Preserve C# provisioning resource naming compatibility."
@@clientOption(
  Microsoft.Network.NetworkSecurityGroup,
  "resource-name-constraint",
  #{ minLength: 1, maxLength: 80, pattern: "^[a-zA-Z0-9_.-]+$" },
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Preserve C# provisioning resource naming compatibility."
@@clientOption(
  Microsoft.Network.VirtualNetwork,
  "resource-name-constraint",
  #{ minLength: 2, maxLength: 64, pattern: "^[a-zA-Z0-9_.-]+$" },
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Preserve C# provisioning resource naming compatibility."
@@clientOption(
  Microsoft.Network.NetworkInterface,
  "resource-name-constraint",
  #{ minLength: 1, maxLength: 80, pattern: "^[a-zA-Z0-9_.-]+$" },
  "csharp"
);

@@scope(
  Microsoft.Network.NetworkSecurityPerimeterOperationStatusesOperationGroup.get,
  "!csharp"
);
@@scope(Microsoft.Network.NspAccessRules.reconcile, "!csharp");
@@scope(Microsoft.Network.NspAssociations.reconcile, "!csharp");

// Cloud Services is deprecated and no longer represented by the current C# Compute SDK.
@@scope(
  Microsoft.Network.NetworkInterfaces.getCloudServiceNetworkInterface,
  "!csharp"
);
@@scope(
  Microsoft.Network.NetworkInterfaces.listCloudServiceRoleInstanceNetworkInterfaces,
  "!csharp"
);
@@scope(
  Microsoft.Network.NetworkInterfacesOperationGroup.listCloudServiceNetworkInterfaces,
  "!csharp"
);
@@scope(
  Microsoft.Network.PublicIPAddresses.getCloudServicePublicIPAddress,
  "!csharp"
);
@@scope(
  Microsoft.Network.PublicIPAddresses.listCloudServiceRoleInstancePublicIPAddresses,
  "!csharp"
);
@@scope(
  Microsoft.Network.PublicIPAddressesOperationGroup.listCloudServicePublicIPAddresses,
  "!csharp"
);

@@clientName(
  Microsoft.Network.HubVirtualNetworkConnectionProperties.enableOnlyIPv6Peering,
  "IsOnlyIPv6PeeringEnabled",
  "csharp"
);

// This empty namespace is the SDK client target used by later client
// customizations such as @@clientName and @@clientLocation.
@client({
  name: "CombineClient",
  service: Microsoft.Network,
  autoMergeService: true,
})
namespace CombineClient {

}

// Define WritableSubResource in the ARM namespace for C# collection compatibility.
namespace Azure.ResourceManager.Models {
  model WritableSubResource {
    id?: armResourceIdentifier;
  }

  model SubResource {
    @visibility(Lifecycle.Read)
    id?: armResourceIdentifier;
  }
}

// Keep the lists generated in the released C# SDK bound to their original wire fields and element types.
@@clientName(
  Microsoft.Network.ExpressRouteGatewayProperties.expressRouteConnections,
  "ExpressRouteConnectionList",
  "csharp"
);
@@alternateType(
  Microsoft.Network.NatGatewayPropertiesFormat.publicIpAddresses,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);
@@alternateType(
  Microsoft.Network.NatGatewayPropertiesFormat.publicIpAddressesV6,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);
@@alternateType(
  Microsoft.Network.NatGatewayPropertiesFormat.publicIpPrefixes,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);
@@alternateType(
  Microsoft.Network.NatGatewayPropertiesFormat.publicIpPrefixesV6,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);
@@alternateType(
  Microsoft.Network.NetworkVirtualAppliancePropertiesFormat.internetIngressPublicIps,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);
// Restore released element types while keeping native property storage and wire serialization.
@@alternateType(
  Microsoft.Network.SubnetPropertiesFormat.ipAllocations,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);
@@alternateType(
  Microsoft.Network.PublicIPPrefixPropertiesFormat.publicIPAddresses,
  Azure.ResourceManager.Models.SubResource[],
  "csharp"
);
// Retain the released public model and compatibility factory signatures after replacing its collection usage.
@@usage(
  Microsoft.Network.InternetIngressPublicIpsProperties,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@clientLocation(
  Microsoft.Network.VmssNetworkInterfaceIPConfigurations.getVirtualMachineScaleSetIpConfiguration,
  Microsoft.Network.NetworkInterfaces,
  "java,javascript,python,go"
);

@@clientLocation(
  Microsoft.Network.VmssNetworkInterfaceIPConfigurations.listVirtualMachineScaleSetIpConfigurations,
  Microsoft.Network.NetworkInterfaces,
  "java,javascript,python,go"
);

@@clientLocation(
  Microsoft.Network.VmssNetworkInterfacesOperationGroup.listVirtualMachineScaleSetNetworkInterfaces,
  Microsoft.Network.NetworkInterfaces,
  "java,javascript,python,go"
);

@@clientLocation(
  Microsoft.Network.VmssNetworkInterfaces.getVirtualMachineScaleSetNetworkInterface,
  Microsoft.Network.NetworkInterfaces,
  "java,javascript,go,python"
);

@@clientLocation(
  Microsoft.Network.VmssNetworkInterfaces.listVirtualMachineScaleSetVMNetworkInterfaces,
  Microsoft.Network.NetworkInterfaces,
  "java,javascript,go,python"
);

@@clientLocation(
  Microsoft.Network.VmssPublicIPAddressesOperationGroup.listVirtualMachineScaleSetPublicIPAddresses,
  Microsoft.Network.PublicIPAddresses,
  "java,javascript,python,go"
);

@@clientName(CombineClient, "NetworkManagementClient", "javascript,python");
@@clientName(
  Azure.ResourceManager.CommonTypes.ErrorResponse,
  "ArmErrorResponse",
  "javascript,python"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.ProxyResource,
  "ArmProxyResource",
  "javascript,python"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.Resource,
  "ArmResource",
  "javascript,python"
);

// Java naming mitigations
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendHttpSettingsPropertiesFormat.hostName,
  "hostname",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendSettingsPropertiesFormat.hostName,
  "hostname",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayHttpListenerPropertiesFormat.hostName,
  "hostname",
  "java"
);
@@clientName(
  Microsoft.Network.BastionActiveSession.userName,
  "username",
  "java"
);
@@clientName(
  Microsoft.Network.AzureReachabilityReportLatencyInfo.timeStamp,
  "timestamp",
  "java"
);
@@clientName(Microsoft.Network.QosIpRange.startIP, "startIp", "java");
@@clientName(Microsoft.Network.QosIpRange.endIP, "endIp", "java");
// Mitigate ProvisioningState split: create unified union with all values
@@clientName(
  Microsoft.Network.ProvisioningState,
  "CommonProvisioningState",
  "java,javascript"
);

// Fix definition error on required property. Only "matchVariable" property is required.
@@alternateType(
  ApplicationGatewayFirewallExclusion,
  ApplicationGatewayFirewallExclusionRequireMatchVariable,
  "java"
);
@@clientName(
  ApplicationGatewayFirewallExclusion,
  "ApplicationGatewayFirewallExclusionRequireAll",
  "java"
);
/**
 * Allow to exclude some variable satisfy the condition for the WAF check.
 */
@clientName("ApplicationGatewayFirewallExclusion", "java")
model ApplicationGatewayFirewallExclusionRequireMatchVariable {
  /**
   * The variable to be excluded.
   */
  matchVariable: string;

  /**
   * When matchVariable is a collection, operate on the selector to specify which elements in the collection this exclusion applies to.
   */
  selectorMatchOperator?: string;

  /**
   * When matchVariable is a collection, operator used to specify which elements in the collection this exclusion applies to.
   */
  selector?: string;
}
// Fix ProvisioningState
#suppress "@azure-tools/typespec-azure-core/no-enum" "Backward compatibility for Java SDK by merging ProvisioningState values"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "Mirror union for backward compatibility"
union ProvisioningStateUnion {
  string,
  Succeeded: "Succeeded",
  Updating: "Updating",
  Deleting: "Deleting",
  Failed: "Failed",
  Canceled: "Canceled",
  Creating: "Creating",
}

@@clientName(ProvisioningStateUnion, "ProvisioningState", "java");

@@alternateType(
  Microsoft.Network.AdminPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.AdminRuleCollectionPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayAuthenticationCertificatePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayBackendAddressPoolPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayBackendHttpSettingsPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayBackendSettingsPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayEntraJWTValidationConfigPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayFirewallRuleSetPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayFrontendIPConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayFrontendPortPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayHttpListenerPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayIPConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayListenerPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayLoadDistributionPolicyPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayPathRulePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayPrivateEndpointConnectionProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayPrivateLinkConfigurationProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayPrivateLinkIpConfigurationProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayProbePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayRequestRoutingRulePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayRewriteRuleSetPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayRoutingRulePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewaySslCertificatePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewaySslProfilePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayTrustedClientCertificatePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayTrustedRootCertificatePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayUrlPathMapPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ApplicationSecurityGroupPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.AuthorizationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.AzureFirewallApplicationRuleCollectionPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.AzureFirewallFqdnTagPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.AzureFirewallIPConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.AzureFirewallNatRuleCollectionProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.AzureFirewallNetworkRuleCollectionPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.AzureFirewallPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.BackendAddressPoolPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.BastionHostIPConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.BastionHostPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.BgpConnectionProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ConnectionMonitorResultProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ConnectivityConfigurationProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ContainerNetworkInterfaceConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ContainerNetworkInterfaceIpConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ContainerNetworkInterfacePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.CustomIpPrefixPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.DdosCustomPolicyPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.DdosDetectionRulePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.DdosProtectionPlanPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.DefaultAdminPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.DelegationProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.DscpConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ExpressRouteCircuitConnectionPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ExpressRouteCircuitPeeringPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ExpressRouteCircuitPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ExpressRouteConnectionProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ExpressRouteCrossConnectionPeeringProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ExpressRouteCrossConnectionProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ExpressRouteGatewayProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ExpressRouteLinkPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ExpressRoutePortAuthorizationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ExpressRoutePortPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ExpressRoutePortsLocationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ExpressRouteServiceProviderPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.FirewallPolicyPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.FirewallPolicyRuleCollectionGroupProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.FlowLogPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.FrontendIPConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.HubIPConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.HubRouteTableProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.HubVirtualNetworkConnectionProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.InboundNatPoolPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.InboundNatRulePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.InboundSecurityRuleProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.IpamPoolProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.IPConfigurationProfilePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.IPConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.IpGroupPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.LoadBalancerPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.LoadBalancingRulePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.LocalNetworkGatewayPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.NatGatewayPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.NetworkGroupProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.NetworkInterfaceIPConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.NetworkInterfacePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.NetworkInterfaceTapConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.NetworkManagerProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.NetworkManagerRoutingConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.NetworkProfilePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.NetworkSecurityGroupPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.NetworkVirtualApplianceConnectionProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.NetworkVirtualAppliancePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.NetworkWatcherPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.OutboundRulePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.P2SConnectionConfigurationProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.P2SVpnGatewayProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.PacketCaptureResultProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.PeerExpressRouteCircuitConnectionPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.PrivateDnsZoneGroupPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.PrivateEndpointConnectionProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.PrivateEndpointProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.PrivateLinkServiceConnectionProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.PrivateLinkServiceIpConfigurationProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.PrivateLinkServiceProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ProbePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.PublicIPAddressPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.PublicIPPrefixPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ReachabilityAnalysisIntentProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ReachabilityAnalysisRunProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.RecordSet.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ResourceNavigationLinkFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.RouteFilterPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.RouteFilterRulePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.RouteMapProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.RoutePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.RouteTablePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.RoutingIntentProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.RoutingRuleCollectionPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.RoutingRulePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.SecurityAdminConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.SecurityPartnerProviderPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.SecurityRulePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.SecurityUserConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.SecurityUserRuleCollectionPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.SecurityUserRulePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ServiceAssociationLinkPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ServiceDelegationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ServiceEndpointPolicyDefinitionPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ServiceEndpointPolicyPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ServiceEndpointPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.ServiceGatewayPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.SharedKeyProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.StaticCidrProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.StaticMemberProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.SubnetPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VerifierWorkspaceProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualApplianceSiteProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualHubProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualHubRouteTableV2Properties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkApplianceIpConfigurationProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkAppliancePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayConnectionListEntityPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayConnectionPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayIPConfigurationPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayNatRuleProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayPolicyGroupProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkPeeringPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkTapPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualRouterPeeringProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualRouterPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VirtualWanProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VngClientConnectionConfigurationProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VpnClientRevokedCertificatePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VpnClientRootCertificatePropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VpnConnectionProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VpnGatewayNatRuleProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VpnGatewayProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VpnServerConfigurationPolicyGroupProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VpnSiteLinkConnectionProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VpnSiteLinkProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.VpnSiteProperties.provisioningState,
  ProvisioningStateUnion,
  "java"
);
@@alternateType(
  Microsoft.Network.WebApplicationFirewallPolicyPropertiesFormat.provisioningState,
  ProvisioningStateUnion,
  "java"
);

@@clientName(Microsoft.Network.ErrorResponse, "NetworkErrorResponse", "java");

// IP → Ip naming mitigations for backward compatibility with hand-written wrapper code
@@clientName(Microsoft.Network.PublicIPAddress, "PublicIpAddress", "java");
@@clientName(Microsoft.Network.PublicIPPrefix, "PublicIpPrefix", "java");
@@clientName(
  Microsoft.Network.FrontendIPConfiguration,
  "FrontendIpConfiguration",
  "java"
);
@@clientName(Microsoft.Network.IPConfiguration, "IpConfiguration", "java");
@@clientName(
  Microsoft.Network.IPConfigurationProfile,
  "IpConfigurationProfile",
  "java"
);
@@clientName(
  Microsoft.Network.NetworkInterfaceIPConfiguration,
  "NetworkInterfaceIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.IPAddressAvailabilityResult,
  "IpAddressAvailabilityResult",
  "java"
);
@@clientName(
  Microsoft.Network.VerificationIPFlowResult,
  "VerificationIpFlowResult",
  "java"
);
@@clientName(
  Microsoft.Network.VerificationIPFlowParameters,
  "VerificationIpFlowParameters",
  "java"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayIPConfiguration,
  "VirtualNetworkGatewayIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayIPConfiguration,
  "ApplicationGatewayIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayFrontendIPConfiguration,
  "ApplicationGatewayFrontendIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.IPAllocationMethod,
  "IpAllocationMethod",
  "java"
);
@@clientName(Microsoft.Network.IPVersion, "IpVersion", "java");
@@clientName(
  Microsoft.Network.PublicIPAddressSku,
  "PublicIpAddressSku",
  "java"
);
@@clientName(
  Microsoft.Network.PublicIPAddressSkuName,
  "PublicIpAddressSkuName",
  "java"
);
@@clientName(Microsoft.Network.PublicIPPrefixSku, "PublicIpPrefixSku", "java");
@@clientName(
  Microsoft.Network.PublicIPAddressDnsSettings,
  "PublicIpAddressDnsSettings",
  "java"
);

// Interface/client IP → Ip renames
@@clientName(Microsoft.Network.PublicIPAddresses, "PublicIpAddresses", "java");
@@clientName(Microsoft.Network.PublicIPPrefixes, "PublicIpPrefixes", "java");
@@clientName(
  Microsoft.Network.PublicIPAddressOperationGroup,
  "PublicIpAddressOperationGroup",
  "java"
);

// Property-level IP → Ip renames on PropertiesFormat models (Common)
@@clientName(
  Microsoft.Network.IPConfigurationPropertiesFormat.privateIPAddress,
  "privateIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.IPConfigurationPropertiesFormat.publicIPAddress,
  "publicIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.NetworkInterfaceIPConfigurationPropertiesFormat.privateIPAddress,
  "privateIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.NetworkInterfaceIPConfigurationPropertiesFormat.publicIPAddress,
  "publicIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.FrontendIPConfigurationPropertiesFormat.privateIPAddress,
  "privateIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.FrontendIPConfigurationPropertiesFormat.publicIPAddress,
  "publicIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendAddressPoolPropertiesFormat.backendIPConfigurations,
  "backendIpConfigurations",
  "java"
);
@@clientName(
  Microsoft.Network.BackendAddressPoolPropertiesFormat.backendIPConfigurations,
  "backendIpConfigurations",
  "java"
);
@@clientName(
  Microsoft.Network.InboundNatRulePropertiesFormat.frontendIPConfiguration,
  "frontendIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.InboundNatPoolPropertiesFormat.frontendIPConfiguration,
  "frontendIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.LoadBalancingRulePropertiesFormat.frontendIPConfiguration,
  "frontendIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.OutboundRulePropertiesFormat.frontendIPConfigurations,
  "frontendIpConfigurations",
  "java"
);
@@clientName(
  Microsoft.Network.LoadBalancerPropertiesFormat.frontendIPConfigurations,
  "frontendIpConfigurations",
  "java"
);
@@clientName(
  Microsoft.Network.PrivateEndpointIPConfigurationProperties.privateIPAddress,
  "privateIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.PrivateLinkServiceIpConfigurationProperties.privateIPAddress,
  "privateIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.PrivateLinkServiceProperties.destinationIPAddress,
  "destinationIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayIPConfigurationPropertiesFormat.subnet,
  "subnet",
  "java"
);

// Property-level IP → Ip renames on models (Network)
@@clientName(
  Microsoft.Network.ApplicationGatewayPropertiesFormat.gatewayIPConfigurations,
  "gatewayIpConfigurations",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayPropertiesFormat.frontendIPConfigurations,
  "frontendIpConfigurations",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayFrontendIPConfigurationPropertiesFormat.privateIPAddress,
  "privateIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayFrontendIPConfigurationPropertiesFormat.publicIPAddress,
  "publicIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayHttpListenerPropertiesFormat.frontendIPConfiguration,
  "frontendIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayListenerPropertiesFormat.frontendIPConfiguration,
  "frontendIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.AzureFirewallIPConfigurationPropertiesFormat.privateIPAddress,
  "privateIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.AzureFirewallIPConfigurationPropertiesFormat.publicIPAddress,
  "publicIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.BastionHostIPConfigurationPropertiesFormat.publicIPAddress,
  "publicIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.HubIPAddresses.privateIPAddress,
  "privateIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.HubIPConfigurationPropertiesFormat.privateIPAddress,
  "privateIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.HubIPConfigurationPropertiesFormat.publicIPAddress,
  "publicIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayIPConfigurationPropertiesFormat.privateIPAddress,
  "privateIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayIPConfigurationPropertiesFormat.publicIPAddress,
  "publicIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.PacketCaptureFilter.localIPAddress,
  "localIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.PacketCaptureFilter.remoteIPAddress,
  "remoteIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.VerificationIPFlowParameters.localIPAddress,
  "localIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.VerificationIPFlowParameters.remoteIPAddress,
  "remoteIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.NextHopParameters.destinationIPAddress,
  "destinationIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.NextHopParameters.sourceIPAddress,
  "sourceIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.LoadBalancerVipSwapRequest.frontendIPConfigurations,
  "frontendIpConfigurations",
  "java"
);
@@clientName(
  Microsoft.Network.LoadBalancerVipSwapRequestFrontendIPConfigurationProperties.publicIPAddress,
  "publicIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.PublicIPAddressPropertiesFormat.servicePublicIPAddress,
  "servicePublicIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.PublicIPAddressPropertiesFormat.linkedPublicIPAddress,
  "linkedPublicIpAddress",
  "java"
);

// pickHostName → pickHostname renames
@@clientName(
  Microsoft.Network.ApplicationGatewayProbePropertiesFormat.pickHostNameFromBackendHttpSettings,
  "pickHostnameFromBackendHttpSettings",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayProbePropertiesFormat.pickHostNameFromBackendSettings,
  "pickHostnameFromBackendSettings",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendHttpSettingsPropertiesFormat.pickHostNameFromBackendAddress,
  "pickHostnameFromBackendAddress",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendSettingsPropertiesFormat.pickHostNameFromBackendAddress,
  "pickHostnameFromBackendAddress",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayOnDemandProbe.pickHostNameFromBackendHttpSettings,
  "pickHostnameFromBackendHttpSettings",
  "java"
);

// ASN → Asn renames
@@clientName(
  Microsoft.Network.ExpressRouteCircuitPeeringPropertiesFormat.azureASN,
  "azureAsn",
  "java"
);
@@clientName(
  Microsoft.Network.ExpressRouteCircuitPeeringPropertiesFormat.peerASN,
  "peerAsn",
  "java"
);
@@clientName(
  Microsoft.Network.ExpressRouteCircuitPeeringConfig.customerASN,
  "customerAsn",
  "java"
);
@@clientName(
  Microsoft.Network.ExpressRouteCrossConnectionPeeringProperties.azureASN,
  "azureAsn",
  "java"
);
@@clientName(
  Microsoft.Network.ExpressRouteCrossConnectionPeeringProperties.peerASN,
  "peerAsn",
  "java"
);

// sTag → stag rename
@@clientName(
  Microsoft.Network.ExpressRouteCrossConnectionProperties.sTag,
  "stag",
  "java"
);

// Preserve released C# constructors and writable leaves in output-only model graphs.
// Do not change HTTP operations or properties explicitly marked Read.
@@usage(
  Microsoft.Network.IPConfiguration,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.Network.ResourceNavigationLink,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.Network.ServiceAssociationLink,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.Network.ContainerNetworkInterface,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.Network.VirtualNetworkApplianceIpConfiguration,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.Network.BgpServiceCommunity,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.Network.ExpressRouteServiceProvider,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.Network.ApplicationGatewayFirewallRuleSet,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.Network.ApplicationGatewaySslPredefinedPolicy,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.Network.PeerExpressRouteCircuitConnection,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.Network.ExpressRouteProviderPort,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.Network.VirtualNetworkGatewayConnectionListEntity,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.Network.ApplicationGatewayPrivateLinkResource,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.Network.AzureFirewallFqdnTag,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.Network.ExpressRoutePortsLocation,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.Network.NetworkVirtualApplianceSku,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);

// Make read-only ExpressRoute models input for backward compat
@@usage(
  Microsoft.Network.ExpressRouteCrossConnectionPeeringProperties,
  Azure.ClientGenerator.Core.Usage.input,
  "java"
);

// Make read-only models input for backward compat with hand-written wrapper code
@@usage(
  Microsoft.Network.PacketCaptureResult,
  Azure.ClientGenerator.Core.Usage.input,
  "java"
);
@@usage(
  Microsoft.Network.ConnectionMonitorResult,
  Azure.ClientGenerator.Core.Usage.input,
  "java"
);

// More property-level IP → Ip renames
@@clientName(
  Microsoft.Network.NetworkInterfacePropertiesFormat.enableIPForwarding,
  "enableIpForwarding",
  "java"
);
@@clientName(
  Microsoft.Network.InboundNatRulePropertiesFormat.enableFloatingIP,
  "enableFloatingIp",
  "java"
);
@@clientName(
  Microsoft.Network.InboundNatRulePropertiesFormat.backendIPConfiguration,
  "backendIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.LoadBalancingRulePropertiesFormat.enableFloatingIP,
  "enableFloatingIp",
  "java"
);
@@clientName(
  Microsoft.Network.InboundNatPoolPropertiesFormat.enableFloatingIP,
  "enableFloatingIp",
  "java"
);
@@clientName(
  Microsoft.Network.IPConfigurationPropertiesFormat.privateIPAllocationMethod,
  "privateIpAllocationMethod",
  "java"
);
@@clientName(
  Microsoft.Network.PublicIPAddressPropertiesFormat.publicIPAllocationMethod,
  "publicIpAllocationMethod",
  "java"
);
@@clientName(
  Microsoft.Network.PublicIPAddressPropertiesFormat.publicIPAddressVersion,
  "publicIpAddressVersion",
  "java"
);
@@clientName(
  Microsoft.Network.NetworkInterfaceIPConfigurationPropertiesFormat.privateIPAllocationMethod,
  "privateIpAllocationMethod",
  "java"
);
@@clientName(
  Microsoft.Network.NetworkInterfaceIPConfigurationPropertiesFormat.privateIPAddressVersion,
  "privateIpAddressVersion",
  "java"
);
@@clientName(
  Microsoft.Network.FrontendIPConfigurationPropertiesFormat.privateIPAllocationMethod,
  "privateIpAllocationMethod",
  "java"
);
@@clientName(
  Microsoft.Network.FrontendIPConfigurationPropertiesFormat.privateIPAddressVersion,
  "privateIpAddressVersion",
  "java"
);
@@clientName(
  Microsoft.Network.PrivateLinkServiceIpConfigurationProperties.privateIPAllocationMethod,
  "privateIpAllocationMethod",
  "java"
);
@@clientName(
  Microsoft.Network.PrivateLinkServiceIpConfigurationProperties.privateIPAddressVersion,
  "privateIpAddressVersion",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayFrontendIPConfigurationPropertiesFormat.privateIPAllocationMethod,
  "privateIpAllocationMethod",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayPrivateLinkIpConfigurationProperties.privateIPAllocationMethod,
  "privateIpAllocationMethod",
  "java"
);
@@clientName(
  Microsoft.Network.BastionHostIPConfigurationPropertiesFormat.privateIPAllocationMethod,
  "privateIpAllocationMethod",
  "java"
);
@@clientName(
  Microsoft.Network.HubIPConfigurationPropertiesFormat.privateIPAllocationMethod,
  "privateIpAllocationMethod",
  "java"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayIPConfigurationPropertiesFormat.privateIPAllocationMethod,
  "privateIpAllocationMethod",
  "java"
);
@@clientName(
  Microsoft.Network.RouteTargetAddressPropertiesFormat.privateIPAllocationMethod,
  "privateIpAllocationMethod",
  "java"
);
@@clientName(
  Microsoft.Network.VirtualNetworkApplianceIpConfigurationProperties.privateIPAllocationMethod,
  "privateIpAllocationMethod",
  "java"
);
@@clientName(
  Microsoft.Network.VirtualNetworkApplianceIpConfigurationProperties.privateIPAddressVersion,
  "privateIpAddressVersion",
  "java"
);
@@clientName(
  Microsoft.Network.PublicIPPrefixPropertiesFormat.publicIPAddressVersion,
  "publicIpAddressVersion",
  "java"
);
@@clientName(
  Microsoft.Network.IPAddressAvailabilityResult.availableIPAddresses,
  "availableIpAddresses",
  "java"
);
@@clientName(
  Microsoft.Network.DdosProtectionPlanPropertiesFormat.publicIPAddresses,
  "publicIpAddresses",
  "java"
);
@@clientName(
  Microsoft.Network.PublicIPPrefixPropertiesFormat.publicIPAddresses,
  "publicIpAddresses",
  "java"
);

// activeActive → active rename
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayPropertiesFormat.activeActive,
  "active",
  "java,javascript,go"
);

// Operation renames IP → Ip
@@clientName(
  Microsoft.Network.NetworkWatchers.verifyIPFlow,
  "verifyIpFlow",
  "java"
);
@@clientName(
  Microsoft.Network.VirtualNetworks.checkIPAddressAvailability,
  "checkIpAddressAvailability",
  "java"
);

// HTTP → Http casing overrides for Java checkstyle compliance
@@clientName(Microsoft.Network.HttpConfiguration, "HttpConfiguration", "java");
@@clientName(
  Microsoft.Network.HTTPConfigurationMethod,
  "HttpConfigurationMethod",
  "java"
);
@@clientName(Microsoft.Network.HttpHeader, "HttpHeader", "java");
@@clientName(Microsoft.Network.HTTPMethod, "HttpMethod", "java");
@@clientName(
  Microsoft.Network.ConnectionMonitorHttpConfiguration.preferHTTPS,
  "preferHttps",
  "java"
);
@@clientName(
  Microsoft.Network.ProtocolConfiguration.HTTPConfiguration,
  "httpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.BastionHostIPConfiguration,
  "BastionHostIpConfiguration",
  "java"
);

// Operation renames for Java (from readme.java.md)
@@clientLocation(
  Microsoft.Network.BgpConnections.get,
  "VirtualHubBgpConnections",
  "java"
);
@@clientLocation(
  Microsoft.Network.BgpConnections.createOrUpdate,
  "VirtualHubBgpConnections",
  "java"
);
@@clientLocation(
  Microsoft.Network.BgpConnections.delete,
  "VirtualHubBgpConnections",
  "java"
);
@@clientLocation(
  Microsoft.Network.InboundSecurityRuleOperationGroup.get,
  "InboundSecurityRuleOperation",
  "java"
);
@@clientLocation(
  Microsoft.Network.InboundSecurityRuleOperationGroup.createOrUpdate,
  "InboundSecurityRuleOperation",
  "java"
);

// Move operations back to top-level NetworkManagementClient for Java
@@clientLocation(BastionHosts.putBastionShareableLink, CombineClient, "java");
@@clientLocation(
  BastionHosts.deleteBastionShareableLink,
  CombineClient,
  "java"
);
@@clientLocation(
  BastionHosts.deleteBastionShareableLinkByToken,
  CombineClient,
  "java"
);
@@clientLocation(BastionHosts.getBastionShareableLink, CombineClient, "java");
@@clientLocation(BastionHosts.getActiveSessions, CombineClient, "java");
@@clientLocation(BastionHosts.disconnectActiveSessions, CombineClient, "java");
@@clientLocation(
  CheckDnsNameAvailability.checkDnsNameAvailability,
  CombineClient,
  "java"
);
@@clientLocation(
  ExpressRouteProviderPorts.expressRouteProviderPort,
  CombineClient,
  "java"
);
@@clientLocation(
  NetworkManagers.listActiveConnectivityConfigurations,
  CombineClient,
  "java"
);
@@clientLocation(
  NetworkManagers.listActiveSecurityAdminRules,
  CombineClient,
  "java"
);
@@clientLocation(
  EffectiveConfigurations.listNetworkManagerEffectiveConnectivityConfigurations,
  CombineClient,
  "java"
);
@@clientLocation(
  EffectiveConfigurations.listNetworkManagerEffectiveSecurityAdminRules,
  CombineClient,
  "java"
);
@@clientLocation(VirtualWans.supportedSecurityProviders, CombineClient, "java");
@@clientLocation(
  VirtualWans.generatevirtualwanvpnserverconfigurationvpnprofile,
  CombineClient,
  "java"
);

// Move VMSS listVirtualMachineScaleSetNetworkInterfaces to NetworkInterfaces client for Java
@@clientLocation(
  Microsoft.Network.VmssNetworkInterfacesOperationGroup.listVirtualMachineScaleSetNetworkInterfaces,
  Microsoft.Network.NetworkInterfaces,
  "java"
);

@@clientName(FirewallPolicyIDPSSignatureDirection.`0`, "Zero", "go,csharp");
@@clientName(FirewallPolicyIDPSSignatureDirection.`1`, "One", "go,csharp");
@@clientName(FirewallPolicyIDPSSignatureDirection.`2`, "Two", "go,csharp");
@@clientName(FirewallPolicyIDPSSignatureDirection.`3`, "Three", "go,csharp");
@@clientName(FirewallPolicyIDPSSignatureDirection.`4`, "Four", "go,csharp");
@@clientName(FirewallPolicyIDPSSignatureDirection.`5`, "Five", "go,csharp");

@@clientName(FirewallPolicyIDPSSignatureMode.`0`, "Zero", "go,csharp");
@@clientName(FirewallPolicyIDPSSignatureMode.`1`, "One", "go,csharp");
@@clientName(FirewallPolicyIDPSSignatureMode.`2`, "Two", "go,csharp");

@@clientName(FirewallPolicyIDPSSignatureSeverity.`1`, "One", "go,csharp");
@@clientName(FirewallPolicyIDPSSignatureSeverity.`2`, "Two", "go,csharp");
@@clientName(FirewallPolicyIDPSSignatureSeverity.`3`, "Three", "go,csharp");

@@clientLocation(
  BastionHosts.deleteBastionShareableLink,
  "ManagementClient",
  "go"
);
@@clientLocation(
  BastionHosts.deleteBastionShareableLinkByToken,
  "ManagementClient",
  "go"
);
@@clientLocation(
  BastionHosts.disconnectActiveSessions,
  "ManagementClient",
  "go"
);

@@clientLocation(
  ExpressRouteProviderPorts.expressRouteProviderPort,
  "ManagementClient",
  "go"
);
@@clientLocation(
  VirtualWans.generatevirtualwanvpnserverconfigurationvpnprofile,
  "ManagementClient",
  "go"
);
@@clientLocation(BastionHosts.getActiveSessions, "ManagementClient", "go");
@@clientLocation(
  BastionHosts.getBastionShareableLink,
  "ManagementClient",
  "go"
);
@@clientLocation(
  NetworkManagers.listActiveConnectivityConfigurations,
  "ManagementClient",
  "go"
);

@@clientLocation(
  NetworkManagers.listActiveSecurityAdminRules,
  "ManagementClient",
  "go"
);

@@clientLocation(
  EffectiveConfigurations.listNetworkManagerEffectiveConnectivityConfigurations,
  "ManagementClient",
  "go"
);
@@clientLocation(
  EffectiveConfigurations.listNetworkManagerEffectiveSecurityAdminRules,
  "ManagementClient",
  "go"
);
@@clientLocation(
  BastionHosts.putBastionShareableLink,
  "ManagementClient",
  "go"
);

@@clientLocation(
  BastionHosts.putBastionShareableLink,
  "ManagementClient",
  "go"
);
@@clientLocation(
  CheckDnsNameAvailability.checkDnsNameAvailability,
  "ManagementClient",
  "go"
);
@@clientLocation(
  VirtualWans.supportedSecurityProviders,
  "ManagementClient",
  "go"
);
@@clientName(AzureFirewallSkuName.AZFW_VNet, "AzfwVnet", "javascript");
@@clientName(VM, "Vm", "javascript");
@@clientName(AzureFirewallSkuName.AZFW_VNet, "AZFWVnet", "go");

// C# management-plane migration naming compatibility.
@@clientName(
  Microsoft.Network.ConnectionAnalyzer.type,
  "ResourceType",
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicyPropertiesFormat.afcManaged,
  "IsAfcManaged",
  "csharp"
);
@@clientName(
  Microsoft.Network.PublicIPAddressPropertiesFormat.upgradedToV2,
  "IsUpgradedToV2",
  "csharp"
);
@@clientName(
  Microsoft.Network.PublicIPPrefixPropertiesFormat.upgradedToV2,
  "IsUpgradedToV2",
  "csharp"
);
@@clientName(
  Microsoft.Network.ConnectivityCheckSettings.generatePath,
  "ShouldGeneratePath",
  "csharp"
);
@@clientName(
  Microsoft.Network.MoveIpConfigurationsRequest,
  "MoveIpConfigurationsContent",
  "csharp"
);
@@clientName(
  Microsoft.Network.NetworkVirtualApplianceCommitMigrationRequest,
  "NetworkVirtualApplianceCommitMigrationContent",
  "csharp"
);
@@clientName(
  Microsoft.Network.NetworkVirtualAppliancePrepareMigrationRequest,
  "NetworkVirtualAppliancePrepareMigrationContent",
  "csharp"
);
@@clientName(
  Microsoft.Network.NetworkVirtualApplianceExecuteMigrationRequest,
  "NetworkVirtualApplianceExecuteMigrationContent",
  "csharp"
);
@@clientName(
  Microsoft.Network.GenerateExpressRouteLagsLOARequest,
  "GenerateExpressRouteLagsLoaContent",
  "csharp"
);
@@clientName(
  Microsoft.Network.GenerateExpressRouteLagsLOAResult,
  "GenerateExpressRouteLagsLoaResult",
  "csharp"
);
@@clientName(
  Microsoft.Network.ConnectionAnalyzerQueryStatusResult.expiryInUtc,
  "ExpiresOn",
  "csharp"
);
@@clientName(
  Microsoft.Network.DiagnosticOperation,
  "ConnectionAnalyzerDiagnosticOperation",
  "csharp"
);
@@clientName(
  Microsoft.Network.DiagnosticOperationResult,
  "ConnectionAnalyzerDiagnosticOperationResult",
  "csharp"
);
@@clientName(
  Microsoft.Network.DiagnosticOperationsSettings,
  "ConnectionAnalyzerDiagnosticOperationsSettings",
  "csharp"
);
@@clientName(
  Microsoft.Network.ProtocolSettings,
  "ConnectionAnalyzerProtocolSettings",
  "csharp"
);
@@clientName(
  Microsoft.Network.StorageAccountSettings,
  "ConnectionAnalyzerStorageAccountSettings",
  "csharp"
);
@@clientName(
  Microsoft.Network.KubeLabelSelector,
  "FirewallPolicyKubeLabelSelector",
  "csharp"
);
@@clientName(
  Microsoft.Network.LabelSelectorExpression,
  "FirewallPolicyLabelSelectorExpression",
  "csharp"
);
@@clientName(
  Microsoft.Network.LabelSelectorOperator,
  "FirewallPolicyLabelSelectorOperator",
  "csharp"
);
@@clientName(
  Microsoft.Network.MigrationType,
  "NetworkVirtualApplianceMigrationType",
  "csharp"
);
@@clientName(
  Microsoft.Network.ResiliencyLevel,
  "ExpressRouteCircuitResiliencyLevel",
  "csharp"
);
@@clientName(
  Microsoft.Network.ServiceGatewayActionOkResponseBody,
  "ServiceGatewayActionResult",
  "csharp"
);
@@clientName(Commit, "NetworkManagerConfigurationCommit", "csharp");
@@clientName(Subgroup, "InterconnectGroupSubgroup", "csharp");
@@clientName(VM, "BastionShareableLinkVirtualMachine", "csharp");
@@clientName(Geo, "CidrAdvertisingGeoCode", "csharp");
@@clientName(Geo.GLOBAL, "Global", "csharp");
@@clientName(Geo.AFRI, "Afri", "csharp");
@@clientName(Geo.APAC, "Apac", "csharp");
@@clientName(Geo.EURO, "Euro", "csharp");
@@clientName(Geo.LATAM, "Latam", "csharp");
@@clientName(Geo.NAM, "Nam", "csharp");
@@clientName(Geo.OCEANIA, "Oceania", "csharp");
@@clientName(
  BastionShareableLinkListRequest,
  "BastionShareableLinkListContent",
  "csharp"
);
@@clientName(
  ExpressRouteLinkFailoverStopApiParameters,
  "ExpressRouteLinkFailoverStopContent",
  "csharp"
);
@@clientName(ChildResource, "NetworkChildResourceData", "csharp");
@@clientName(
  Microsoft.Network.ProxyResource,
  "NetworkProxyResourceData",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ProxyResourceWithReadOnlyID,
  Azure.ResourceManager.CommonTypes.ProxyResource,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendHttpSettingsPropertiesFormat.requestTimeout,
  "RequestTimeoutInSeconds",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendHttpSettingsPropertiesFormat.dedicatedBackendConnection,
  "IsDedicatedBackendConnectionEnabled",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendHttpSettingsPropertiesFormat.validateCertChainAndExpiry,
  "IsValidateCertChainAndExpiryEnabled",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendHttpSettingsPropertiesFormat.validateSNI,
  "IsValidateSniEnabled",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendSettingsPropertiesFormat.validateCertChainAndExpiry,
  "IsValidateCertChainAndExpiryEnabled",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendSettingsPropertiesFormat.validateSNI,
  "IsValidateSniEnabled",
  "csharp"
);
@@clientName(
  Microsoft.Network.ConnectionMonitorHttpConfiguration.preferHTTPS,
  "PreferHttps",
  "csharp"
);
@@clientName(
  Microsoft.Network.GatewayCustomBgpIpAddressIpConfiguration.customBgpIpAddress,
  "CustomBgpIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.GatewayCustomBgpIpAddressIpConfiguration.ipConfigurationId,
  "IPConfigurationId",
  "csharp"
);
@@clientName(
  Microsoft.Network.IPConfigurationBgpPeeringAddress.customBgpIpAddresses,
  "CustomBgpIPAddresses",
  "csharp"
);
@@clientName(
  Microsoft.Network.IPConfigurationBgpPeeringAddress.defaultBgpIpAddresses,
  "DefaultBgpIPAddresses",
  "csharp"
);
@@clientName(
  Microsoft.Network.IPConfigurationBgpPeeringAddress.ipconfigurationId,
  "IPConfigurationId",
  "csharp"
);
@@clientName(
  Microsoft.Network.IPConfigurationBgpPeeringAddress.tunnelIpAddresses,
  "TunnelIPAddresses",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayConnectionDraining.drainTimeoutInSec,
  "DrainTimeoutInSeconds",
  "csharp"
);
@@clientName(
  Microsoft.Network.TrafficAnalyticsConfigurationProperties.trafficAnalyticsInterval,
  "TrafficAnalyticsIntervalInMinutes",
  "csharp"
);
// Preserve previous GA C# acronym casing for Network properties migrated from Swagger.
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendAddress.ipAddress,
  "IPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.CustomDnsConfigPropertiesFormat.ipAddresses,
  "IPAddresses",
  "csharp"
);
@@clientName(Microsoft.Network.IpTag.ipTagType, "IPTagType", "csharp");
@@clientName(
  Microsoft.Network.IpamPoolPrefixAllocation.numberOfIpAddresses,
  "NumberOfIPAddresses",
  "csharp"
);
@@clientName(
  Microsoft.Network.LoadBalancerBackendAddressPropertiesFormat.ipAddress,
  "IPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.NatGatewayPropertiesFormat.publicIpAddresses,
  "PublicIPAddresses",
  "csharp"
);
@@clientName(
  Microsoft.Network.NatGatewayPropertiesFormat.publicIpAddressesV6,
  "PublicIPAddressesV6",
  "csharp"
);
@@clientName(
  Microsoft.Network.NatGatewayPropertiesFormat.publicIpPrefixes,
  "PublicIPPrefixes",
  "csharp"
);
@@clientName(
  Microsoft.Network.NatGatewayPropertiesFormat.publicIpPrefixesV6,
  "PublicIPPrefixesV6",
  "csharp"
);
@@clientName(
  Microsoft.Network.NetworkInterfacePropertiesFormat.ipConfigurations,
  "IPConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.PrivateEndpointProperties.ipConfigurations,
  "IPConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.PrivateEndpointProperties.ipVersionType,
  "IPVersionType",
  "csharp"
);
@@clientName(
  Microsoft.Network.PrivateLinkServiceProperties.ipConfigurations,
  "IPConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.PrivateLinkServiceProperties.loadBalancerFrontendIpConfigurations,
  "LoadBalancerFrontendIPConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.PublicIPAddressPropertiesFormat.ipAddress,
  "IPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.PublicIPAddressPropertiesFormat.ipConfiguration,
  "IPConfiguration",
  "csharp"
);
@@clientName(
  Microsoft.Network.PublicIPAddressPropertiesFormat.ipTags,
  "IPTags",
  "csharp"
);
@@clientName(
  Microsoft.Network.RoutePropertiesFormat.nextHopIpAddress,
  "NextHopIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.SubnetPropertiesFormat.ipAllocations,
  "IPAllocations",
  "csharp"
);
@@clientName(
  Microsoft.Network.SubnetPropertiesFormat.ipConfigurationProfiles,
  "IPConfigurationProfiles",
  "csharp"
);
@@clientName(
  Microsoft.Network.SubnetPropertiesFormat.ipConfigurations,
  "IPConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkPropertiesFormat.ipAllocations,
  "IPAllocations",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendHealthServer.ipConfiguration,
  "IPConfiguration",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayPrivateLinkConfigurationProperties.ipConfigurations,
  "IPConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationRule.sourceIpGroups,
  "SourceIPGroups",
  "csharp"
);
@@clientName(
  Microsoft.Network.AzureFirewallApplicationRule.sourceIpGroups,
  "SourceIPGroups",
  "csharp"
);
@@clientName(
  Microsoft.Network.AzureFirewallNatRule.sourceIpGroups,
  "SourceIPGroups",
  "csharp"
);
@@clientName(
  Microsoft.Network.AzureFirewallNetworkRule.destinationIpGroups,
  "DestinationIPGroups",
  "csharp"
);
@@clientName(
  Microsoft.Network.AzureFirewallNetworkRule.sourceIpGroups,
  "SourceIPGroups",
  "csharp"
);
@@clientName(
  Microsoft.Network.AzureFirewallPropertiesFormat.ipConfigurations,
  "IPConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.AzureFirewallPropertiesFormat.ipGroups,
  "IPGroups",
  "csharp"
);
@@clientName(
  Microsoft.Network.AzureFirewallPropertiesFormat.managementIpConfiguration,
  "ManagementIPConfiguration",
  "csharp"
);
@@clientName(
  Microsoft.Network.BastionHostPropertiesFormat.enableIpConnect,
  "EnableIPConnect",
  "csharp"
);
@@clientName(
  Microsoft.Network.BastionHostPropertiesFormat.ipConfigurations,
  "IPConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.BastionHostPropertiesFormatNetworkAcls.ipRules,
  "IPRules",
  "csharp"
);
@@clientName(
  Microsoft.Network.BgpConnectionProperties.peerIp,
  "PeerIP",
  "csharp"
);
@@clientName(
  Microsoft.Network.ContainerNetworkInterfaceConfigurationPropertiesFormat.ipConfigurations,
  "IPConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.ContainerNetworkInterfacePropertiesFormat.ipConfigurations,
  "IPConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.CustomIpPrefixPropertiesFormat.customIpPrefixParent,
  "ParentCustomIPPrefix",
  "csharp"
);
@@clientName(
  Microsoft.Network.CustomIpPrefixPropertiesFormat.childCustomIpPrefixes,
  "ChildCustomIPPrefixes",
  "csharp"
);
@@clientName(
  Microsoft.Network.CustomIpPrefixPropertiesFormat.publicIpPrefixes,
  "PublicIPPrefixes",
  "csharp"
);
@@clientName(
  Microsoft.Network.DdosCustomPolicyPropertiesFormat.frontEndIpConfiguration,
  "FrontEndIPConfiguration",
  "csharp"
);
// Retain legacy element identity; WritableSubResource intentionally keeps only the modeled ID.
@@alternateType(
  Microsoft.Network.DdosCustomPolicyPropertiesFormat.frontEndIpConfiguration,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);
@@clientName(
  Microsoft.Network.DisassociateCloudServicePublicIpRequest.publicIpArmId,
  "PublicIPArmId",
  "csharp"
);
@@clientName(
  Microsoft.Network.DscpConfigurationPropertiesFormat.destinationIpRanges,
  "DestinationIPRanges",
  "csharp"
);
@@clientName(
  Microsoft.Network.DscpConfigurationPropertiesFormat.sourceIpRanges,
  "SourceIPRanges",
  "csharp"
);
@@clientName(
  Microsoft.Network.EffectiveRoute.nextHopIpAddress,
  "NextHopIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteCircuitArpTable.ipAddress,
  "IPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteCircuitConnectionPropertiesFormat.ipv6CircuitConnectionConfig,
  "IPv6CircuitConnectionConfig",
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteCircuitPeeringPropertiesFormat.ipv6PeeringConfig,
  "IPv6PeeringConfig",
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteCrossConnectionPeeringProperties.ipv6PeeringConfig,
  "IPv6PeeringConfig",
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicyIntrusionDetectionBypassTrafficSpecifications.destinationIpGroups,
  "DestinationIPGroups",
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicyIntrusionDetectionBypassTrafficSpecifications.sourceIpGroups,
  "SourceIPGroups",
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicyThreatIntelWhitelist.ipAddresses,
  "IPAddresses",
  "csharp"
);
@@clientName(
  Microsoft.Network.IPPrefixesList.ipPrefixes,
  "IPPrefixes",
  "csharp"
);
@@clientName(
  Microsoft.Network.IPTraffic.destinationIps,
  "DestinationIPs",
  "csharp"
);
@@clientName(Microsoft.Network.IPTraffic.sourceIps, "SourceIPs", "csharp");
@@clientName(Microsoft.Network.IntentContent.ipTraffic, "IPTraffic", "csharp");
@@clientName(
  Microsoft.Network.IpGroupPropertiesFormat.ipAddresses,
  "IPAddresses",
  "csharp"
);
@@clientName(
  Microsoft.Network.IpamPoolProperties.ipAddressType,
  "IPAddressType",
  "csharp"
);
@@clientName(
  Microsoft.Network.IpsecPolicy.ipsecEncryption,
  "IPsecEncryption",
  "csharp"
);
@@clientName(
  Microsoft.Network.IpsecPolicy.ipsecIntegrity,
  "IPsecIntegrity",
  "csharp"
);
@@clientName(
  Microsoft.Network.LoadBalancerHealthPerRulePerBackendAddress.ipAddress,
  "IPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.LocalNetworkGatewayPropertiesFormat.gatewayIpAddress,
  "GatewayIPAddress",
  "csharp"
);
@@clientName(Microsoft.Network.NatRule.ipProtocols, "IPProtocols", "csharp");
@@clientName(
  Microsoft.Network.NatRule.sourceIpGroups,
  "SourceIPGroups",
  "csharp"
);
@@clientName(
  Microsoft.Network.NetworkRule.destinationIpGroups,
  "DestinationIPGroups",
  "csharp"
);
@@clientName(
  Microsoft.Network.NetworkRule.ipProtocols,
  "IPProtocols",
  "csharp"
);
@@clientName(
  Microsoft.Network.NetworkRule.sourceIpGroups,
  "SourceIPGroups",
  "csharp"
);
@@clientName(
  Microsoft.Network.NetworkVirtualAppliancePropertiesFormat.internetIngressPublicIps,
  "InternetIngressPublicIPs",
  "csharp"
);
@@clientName(
  Microsoft.Network.NetworkVirtualAppliancePropertiesFormat.privateIpAddress,
  "PrivateIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.NextHopResult.nextHopIpAddress,
  "NextHopIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.PublicIPPrefixPropertiesFormat.ipPrefix,
  "IPPrefix",
  "csharp"
);
@@clientName(
  Microsoft.Network.PublicIPPrefixPropertiesFormat.ipTags,
  "IPTags",
  "csharp"
);
@@clientName(
  Microsoft.Network.PublicIPPrefixPropertiesFormat.loadBalancerFrontendIpConfiguration,
  "LoadBalancerFrontendIPConfiguration",
  "csharp"
);
@@clientName(
  Microsoft.Network.PublicIpDdosProtectionStatusResult.publicIpAddress,
  "PublicIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.PublicIpDdosProtectionStatusResult.publicIpAddressId,
  "PublicIPAddressId",
  "csharp"
);
@@clientName(
  Microsoft.Network.QosDefinition.destinationIpRanges,
  "DestinationIPRanges",
  "csharp"
);
@@clientName(
  Microsoft.Network.QosDefinition.sourceIpRanges,
  "SourceIPRanges",
  "csharp"
);
@@clientName(
  Microsoft.Network.QueryInboundNatRulePortMappingRequest.ipAddress,
  "IPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.ReachabilityAnalysisIntentProperties.ipTraffic,
  "IPTraffic",
  "csharp"
);
@@clientName(Microsoft.Network.RecordSet.ipAddresses, "IPAddresses", "csharp");
@@clientName(
  Microsoft.Network.RouteFilterPropertiesFormat.ipv6Peerings,
  "IPv6Peerings",
  "csharp"
);
@@clientName(
  Microsoft.Network.StaticRoute.nextHopIpAddress,
  "NextHopIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualApplianceAdditionalNicProperties.hasPublicIp,
  "HasPublicIP",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualApplianceNetworkInterfaceConfigurationProperties.ipConfigurations,
  "VirtualApplianceNetworkInterfaceIPConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualApplianceNicProperties.privateIpAddress,
  "PrivateIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualApplianceNicProperties.publicIpAddress,
  "PublicIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualHubProperties.ipConfigurations,
  "IPConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualHubProperties.virtualRouterIps,
  "VirtualRouterIPs",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualHubRoute.nextHopIpAddress,
  "NextHopIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkAppliancePropertiesFormat.ipConfigurations,
  "IPConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayConnectionListEntityPropertiesFormat.gatewayCustomBgpIpAddresses,
  "GatewayCustomBgpIPAddresses",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayConnectionListEntityPropertiesFormat.ipsecPolicies,
  "IPsecPolicies",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayConnectionPropertiesFormat.gatewayCustomBgpIpAddresses,
  "GatewayCustomBgpIPAddresses",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayConnectionPropertiesFormat.ipsecPolicies,
  "IPsecPolicies",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayConnectionPropertiesFormat.useLocalAzureIpAddress,
  "UseLocalAzureIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayConnectionTunnelProperties.tunnelIpAddress,
  "TunnelIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayNatRuleProperties.ipConfigurationId,
  "IPConfigurationId",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayPropertiesFormat.enablePrivateIpAddress,
  "EnablePrivateIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayPropertiesFormat.ipConfigurations,
  "IPConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualRouterPeeringProperties.peerIp,
  "PeerIP",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualRouterPropertiesFormat.virtualRouterIps,
  "VirtualRouterIPs",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnClientConfiguration.vpnClientIpsecPolicies,
  "VpnClientIPsecPolicies",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnClientConnectionHealth.allocatedIpAddresses,
  "AllocatedIPAddresses",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnClientIPsecParameters.ipsecEncryption,
  "IPsecEncryption",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnClientIPsecParameters.ipsecIntegrity,
  "IPsecIntegrity",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnConnectionProperties.ipsecPolicies,
  "IPsecPolicies",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnConnectionProperties.useLocalAzureIpAddress,
  "UseLocalAzureIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnGatewayIpConfiguration.privateIpAddress,
  "PrivateIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnGatewayIpConfiguration.publicIpAddress,
  "PublicIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnGatewayNatRuleProperties.ipConfigurationId,
  "IPConfigurationId",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnGatewayProperties.ipConfigurations,
  "IPConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnServerConfigurationProperties.vpnClientIpsecPolicies,
  "VpnClientIPsecPolicies",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnSiteLinkConnectionProperties.ipsecPolicies,
  "IPsecPolicies",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnSiteLinkConnectionProperties.useLocalAzureIpAddress,
  "UseLocalAzureIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnSiteLinkProperties.ipAddress,
  "IPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnSiteProperties.ipAddress,
  "IPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayPropertiesFormat.entraJWTValidationConfigs,
  "EntraJwtValidationConfigs",
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteCircuitPropertiesFormat.gatewayManagerEtag,
  "GatewayManagerETag",
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteCircuitPropertiesFormat.stag,
  "STag",
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteCircuitPeeringPropertiesFormat.gatewayManagerEtag,
  "GatewayManagerETag",
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteCrossConnectionPeeringProperties.gatewayManagerEtag,
  "GatewayManagerETag",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualHubProperties.virtualHubRouteTableV2s,
  "VirtualHubRouteTableV2S",
  "csharp"
);
@@clientName(ExpressRoutePorts.generateLOA, "GenerateLoa", "csharp");
@@clientName(LoadBalancers.migrateToIpBased, "MigrateToIPBased", "csharp");
@@clientName(
  NetworkWatchers.getVMSecurityRules,
  "GetVmSecurityRules",
  "csharp"
);
@@clientName(
  P2SVpnGateways.disconnectP2sVpnConnections,
  "DisconnectP2SVpnConnections",
  "csharp"
);
@@clientName(
  P2SVpnGateways.getP2sVpnConnectionHealth,
  "GetP2SVpnConnectionHealth",
  "csharp"
);
@@clientName(
  P2SVpnGateways.getP2sVpnConnectionHealthDetailed,
  "GetP2SVpnConnectionHealthDetailed",
  "csharp"
);
@@clientName(
  PublicIPAddressOperationGroup.disassociateCloudServiceReservedPublicIp,
  "DisassociateCloudServiceReservedPublicIP",
  "csharp"
);
@@clientName(
  PublicIPAddressOperationGroup.reserveCloudServicePublicIpAddress,
  "ReserveCloudServicePublicIPAddress",
  "csharp"
);
@@clientName(
  VirtualNetworkGateways.getVpnclientIpsecParameters,
  "GetVpnclientIPsecParameters",
  "csharp"
);
@@clientName(
  VirtualNetworkGateways.setVpnclientIpsecParameters,
  "SetVpnclientIPsecParameters",
  "csharp"
);
// Preserve previous GA C# enum member casing for Network TypeSpec migration.
@@clientName(
  Microsoft.Network.ApplicationGatewayClientRevocationOptions.OCSP,
  Azure.ClientGenerator.Core.exact("Ocsp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayLoadDistributionAlgorithm.IpHash,
  Azure.ClientGenerator.Core.exact("IPHash"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_ECDHE_RSA_WITH_AES_256_CBC_SHA384,
  Azure.ClientGenerator.Core.exact("TlsECDiffieHellmanRsaWithAes256CbcSha384"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_ECDHE_RSA_WITH_AES_128_CBC_SHA256,
  Azure.ClientGenerator.Core.exact("TlsECDiffieHellmanRsaWithAes128CbcSha256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_ECDHE_RSA_WITH_AES_256_CBC_SHA,
  Azure.ClientGenerator.Core.exact("TlsECDiffieHellmanRsaWithAes256CbcSha"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_ECDHE_RSA_WITH_AES_128_CBC_SHA,
  Azure.ClientGenerator.Core.exact("TlsECDiffieHellmanRsaWithAes128CbcSha"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,
  Azure.ClientGenerator.Core.exact("TlsECDiffieHellmanECDsaWithAes256GcmSha384"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,
  Azure.ClientGenerator.Core.exact("TlsECDiffieHellmanECDsaWithAes128GcmSha256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_ECDHE_ECDSA_WITH_AES_256_CBC_SHA384,
  Azure.ClientGenerator.Core.exact("TlsECDiffieHellmanECDsaWithAes256CbcSha384"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_ECDHE_ECDSA_WITH_AES_128_CBC_SHA256,
  Azure.ClientGenerator.Core.exact("TlsECDiffieHellmanECDsaWithAes128CbcSha256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_ECDHE_ECDSA_WITH_AES_256_CBC_SHA,
  Azure.ClientGenerator.Core.exact("TlsECDiffieHellmanECDsaWithAes256CbcSha"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_ECDHE_ECDSA_WITH_AES_128_CBC_SHA,
  Azure.ClientGenerator.Core.exact("TlsECDiffieHellmanECDsaWithAes128CbcSha"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256,
  Azure.ClientGenerator.Core.exact("TlsECDiffieHellmanRsaWithAes128GcmSha256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384,
  Azure.ClientGenerator.Core.exact("TlsECDiffieHellmanRsaWithAes256GcmSha384"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_DHE_DSS_WITH_3DES_EDE_CBC_SHA,
  Azure.ClientGenerator.Core.exact("TlsDheDssWith3DesEdeCbcSha"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_DHE_DSS_WITH_AES_128_CBC_SHA,
  Azure.ClientGenerator.Core.exact("TlsDheDssWithAes128CbcSha"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_DHE_DSS_WITH_AES_128_CBC_SHA256,
  Azure.ClientGenerator.Core.exact("TlsDheDssWithAes128CbcSha256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_DHE_DSS_WITH_AES_256_CBC_SHA,
  Azure.ClientGenerator.Core.exact("TlsDheDssWithAes256CbcSha"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_DHE_DSS_WITH_AES_256_CBC_SHA256,
  Azure.ClientGenerator.Core.exact("TlsDheDssWithAes256CbcSha256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_DHE_RSA_WITH_AES_128_CBC_SHA,
  Azure.ClientGenerator.Core.exact("TlsDHERsaWithAes128CbcSha"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_DHE_RSA_WITH_AES_128_GCM_SHA256,
  Azure.ClientGenerator.Core.exact("TlsDHERsaWithAes128GcmSha256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_DHE_RSA_WITH_AES_256_CBC_SHA,
  Azure.ClientGenerator.Core.exact("TlsDHERsaWithAes256CbcSha"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_DHE_RSA_WITH_AES_256_GCM_SHA384,
  Azure.ClientGenerator.Core.exact("TlsDHERsaWithAes256GcmSha384"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_RSA_WITH_3DES_EDE_CBC_SHA,
  Azure.ClientGenerator.Core.exact("TlsRsaWith3DesEdeCbcSha"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_RSA_WITH_AES_128_CBC_SHA,
  Azure.ClientGenerator.Core.exact("TlsRsaWithAes128CbcSha"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_RSA_WITH_AES_128_CBC_SHA256,
  Azure.ClientGenerator.Core.exact("TlsRsaWithAes128CbcSha256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_RSA_WITH_AES_128_GCM_SHA256,
  Azure.ClientGenerator.Core.exact("TlsRsaWithAes128GcmSha256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_RSA_WITH_AES_256_CBC_SHA,
  Azure.ClientGenerator.Core.exact("TlsRsaWithAes256CbcSha"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_RSA_WITH_AES_256_CBC_SHA256,
  Azure.ClientGenerator.Core.exact("TlsRsaWithAes256CbcSha256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCipherSuite.TLS_RSA_WITH_AES_256_GCM_SHA384,
  Azure.ClientGenerator.Core.exact("TlsRsaWithAes256GcmSha384"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslProtocol.TLSv1_0,
  Azure.ClientGenerator.Core.exact("Tls1_0"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslProtocol.TLSv1_1,
  Azure.ClientGenerator.Core.exact("Tls1_1"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslProtocol.TLSv1_2,
  Azure.ClientGenerator.Core.exact("Tls1_2"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslProtocol.TLSv1_3,
  Azure.ClientGenerator.Core.exact("Tls1_3"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayTierTypes.WAF,
  Azure.ClientGenerator.Core.exact("Waf"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayTierTypes.WAF_v2,
  Azure.ClientGenerator.Core.exact("WafV2"),
  "csharp"
);
@@clientName(
  Microsoft.Network.AzureFirewallNetworkRuleProtocol.ICMP,
  Azure.ClientGenerator.Core.exact("Icmp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.AzureFirewallNetworkRuleProtocol.TCP,
  Azure.ClientGenerator.Core.exact("Tcp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.AzureFirewallNetworkRuleProtocol.UDP,
  Azure.ClientGenerator.Core.exact("Udp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.AzureFirewallSkuName.AZFW_Hub,
  Azure.ClientGenerator.Core.exact("AzfwHub"),
  "csharp"
);
@@clientName(
  Microsoft.Network.AzureFirewallSkuName.AZFW_VNet,
  Azure.ClientGenerator.Core.exact("AzfwVnet"),
  "csharp"
);
@@clientName(
  Microsoft.Network.DhGroup.ECP256,
  Azure.ClientGenerator.Core.exact("Ecp256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.DhGroup.ECP384,
  Azure.ClientGenerator.Core.exact("Ecp384"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ExceptionEntryMatchVariable.RequestURI,
  Azure.ClientGenerator.Core.exact("RequestUri"),
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicyIntrusionDetectionProtocol.ANY,
  Azure.ClientGenerator.Core.exact("Any"),
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicyIntrusionDetectionProtocol.ICMP,
  Azure.ClientGenerator.Core.exact("Icmp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicyIntrusionDetectionProtocol.TCP,
  Azure.ClientGenerator.Core.exact("Tcp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicyIntrusionDetectionProtocol.UDP,
  Azure.ClientGenerator.Core.exact("Udp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicyNatRuleCollectionActionType.DNAT,
  Azure.ClientGenerator.Core.exact("Dnat"),
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicyRuleNetworkProtocol.ICMP,
  Azure.ClientGenerator.Core.exact("Icmp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicyRuleNetworkProtocol.TCP,
  Azure.ClientGenerator.Core.exact("Tcp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.FirewallPolicyRuleNetworkProtocol.UDP,
  Azure.ClientGenerator.Core.exact("Udp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.FlowLogFormatType.JSON,
  Azure.ClientGenerator.Core.exact("Json"),
  "csharp"
);
@@clientName(
  Microsoft.Network.GatewayLoadBalancerTunnelProtocol.VXLAN,
  Azure.ClientGenerator.Core.exact("Vxlan"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IpFlowProtocol.TCP,
  Azure.ClientGenerator.Core.exact("Tcp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IpFlowProtocol.UDP,
  Azure.ClientGenerator.Core.exact("Udp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IpsecEncryption.AES128,
  Azure.ClientGenerator.Core.exact("Aes128"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IpsecEncryption.AES192,
  Azure.ClientGenerator.Core.exact("Aes192"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IpsecEncryption.AES256,
  Azure.ClientGenerator.Core.exact("Aes256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IpsecEncryption.DES,
  Azure.ClientGenerator.Core.exact("Des"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IpsecEncryption.DES3,
  Azure.ClientGenerator.Core.exact("Des3"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IpsecEncryption.GCMAES128,
  Azure.ClientGenerator.Core.exact("GcmAes128"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IpsecEncryption.GCMAES192,
  Azure.ClientGenerator.Core.exact("GcmAes192"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IpsecEncryption.GCMAES256,
  Azure.ClientGenerator.Core.exact("GcmAes256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IpsecIntegrity.GCMAES128,
  Azure.ClientGenerator.Core.exact("GcmAes128"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IpsecIntegrity.GCMAES192,
  Azure.ClientGenerator.Core.exact("GcmAes192"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IpsecIntegrity.GCMAES256,
  Azure.ClientGenerator.Core.exact("GcmAes256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IpsecIntegrity.SHA1,
  Azure.ClientGenerator.Core.exact("Sha1"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IpsecIntegrity.SHA256,
  Azure.ClientGenerator.Core.exact("Sha256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IkeEncryption.AES128,
  Azure.ClientGenerator.Core.exact("Aes128"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IkeEncryption.AES192,
  Azure.ClientGenerator.Core.exact("Aes192"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IkeEncryption.AES256,
  Azure.ClientGenerator.Core.exact("Aes256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IkeEncryption.DES,
  Azure.ClientGenerator.Core.exact("Des"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IkeEncryption.DES3,
  Azure.ClientGenerator.Core.exact("Des3"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IkeEncryption.GCMAES128,
  Azure.ClientGenerator.Core.exact("GcmAes128"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IkeEncryption.GCMAES256,
  Azure.ClientGenerator.Core.exact("GcmAes256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IkeIntegrity.GCMAES128,
  Azure.ClientGenerator.Core.exact("GcmAes128"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IkeIntegrity.GCMAES256,
  Azure.ClientGenerator.Core.exact("GcmAes256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IkeIntegrity.SHA1,
  Azure.ClientGenerator.Core.exact("Sha1"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IkeIntegrity.SHA256,
  Azure.ClientGenerator.Core.exact("Sha256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.IkeIntegrity.SHA384,
  Azure.ClientGenerator.Core.exact("Sha384"),
  "csharp"
);
@@clientName(
  Microsoft.Network.InboundSecurityRulesProtocol.TCP,
  Azure.ClientGenerator.Core.exact("Tcp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.InboundSecurityRulesProtocol.UDP,
  Azure.ClientGenerator.Core.exact("Udp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.AuthenticationMethod.EAPMSCHAPv2,
  Azure.ClientGenerator.Core.exact("EapmschaPv2"),
  "csharp"
);
@@clientName(
  Microsoft.Network.AuthenticationMethod.EAPTLS,
  Azure.ClientGenerator.Core.exact("Eaptls"),
  "csharp"
);
@@clientName(
  Microsoft.Network.NetworkProtocol.ICMP,
  Azure.ClientGenerator.Core.exact("Icmp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.NetworkProtocol.TCP,
  Azure.ClientGenerator.Core.exact("Tcp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.NetworkProtocol.UDP,
  Azure.ClientGenerator.Core.exact("Udp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.PcProtocol.TCP,
  Azure.ClientGenerator.Core.exact("Tcp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.PcProtocol.UDP,
  Azure.ClientGenerator.Core.exact("Udp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.PfsGroup.ECP256,
  Azure.ClientGenerator.Core.exact("Ecp256"),
  "csharp"
);
@@clientName(
  Microsoft.Network.PfsGroup.ECP384,
  Azure.ClientGenerator.Core.exact("Ecp384"),
  "csharp"
);
@@clientName(
  Microsoft.Network.PfsGroup.PFS1,
  Azure.ClientGenerator.Core.exact("Pfs1"),
  "csharp"
);
@@clientName(
  Microsoft.Network.PfsGroup.PFS14,
  Azure.ClientGenerator.Core.exact("Pfs14"),
  "csharp"
);
@@clientName(
  Microsoft.Network.PfsGroup.PFS2,
  Azure.ClientGenerator.Core.exact("Pfs2"),
  "csharp"
);
@@clientName(
  Microsoft.Network.PfsGroup.PFS2048,
  Azure.ClientGenerator.Core.exact("Pfs2048"),
  "csharp"
);
@@clientName(
  Microsoft.Network.PfsGroup.PFS24,
  Azure.ClientGenerator.Core.exact("Pfs24"),
  "csharp"
);
@@clientName(
  Microsoft.Network.PfsGroup.PFSMM,
  Azure.ClientGenerator.Core.exact("Pfs"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ActionType.CAPTCHA,
  Azure.ClientGenerator.Core.exact("Captcha"),
  "csharp"
);
@@clientName(
  Microsoft.Network.ScrubbingRuleEntryMatchVariable.RequestJSONArgNames,
  Azure.ClientGenerator.Core.exact("RequestJsonArgNames"),
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayConnectionProtocol.IKEv1,
  Azure.ClientGenerator.Core.exact("IkeV1"),
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayConnectionProtocol.IKEv2,
  Azure.ClientGenerator.Core.exact("IkeV2"),
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayConnectionType.VPNClient,
  Azure.ClientGenerator.Core.exact("VpnClient"),
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnClientProtocol.OpenVPN,
  Azure.ClientGenerator.Core.exact("OpenVpn"),
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnClientProtocol.SSTP,
  Azure.ClientGenerator.Core.exact("Sstp"),
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnGatewayTunnelingProtocol.OpenVPN,
  Azure.ClientGenerator.Core.exact("OpenVpn"),
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnAuthenticationType.AAD,
  Azure.ClientGenerator.Core.exact("Aad"),
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnPolicyMemberAttributeType.AADGroupId,
  Azure.ClientGenerator.Core.exact("AadGroupId"),
  "csharp"
);
@@clientName(
  Microsoft.Network.WebApplicationFirewallAction.CAPTCHA,
  Azure.ClientGenerator.Core.exact("Captcha"),
  "csharp"
);

@@clientName(
  Microsoft.Network.VpnClientConnectionHealthDetail.privateIpAddress,
  "PrivateIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnClientConnectionHealthDetail.publicIpAddress,
  "PublicIPAddress",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnClientConnectionHealthDetail.vpnConnectionDuration,
  "VpnConnectionDurationInSeconds",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnClientConnectionHealthDetail.vpnConnectionTime,
  "VpnConnectionOn",
  "csharp"
);
@@alternateType(
  Microsoft.Network.NetworkManagerConnectionProperties.networkManagerId,
  armResourceIdentifier,
  "csharp"
);

// Preserve the released C# tracked-resource contract without making location required in the REST model.
// The native hierarchy supplies the location constructor and inherited ARM-field serialization.
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# TrackedResourceData hierarchy for DdosProtectionPlan."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.DdosProtectionPlan,
  Azure.ResourceManager.Foundations.TrackedResource,
  "csharp"
);

// Replace the remaining SDK-only tracked-resource bases and serialization shims with the native C# hierarchy.
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the C# TrackedResourceData hierarchy for ConnectionAnalyzer."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.ConnectionAnalyzer,
  Azure.ResourceManager.Foundations.TrackedResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# TrackedResourceData hierarchy for ExpressRouteProviderPort."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.ExpressRouteProviderPort,
  Azure.ResourceManager.Foundations.TrackedResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# TrackedResourceData hierarchy for IpamPool."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.IpamPool,
  Azure.ResourceManager.Foundations.TrackedResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# TrackedResourceData hierarchy for NetworkSecurityPerimeter."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.NetworkSecurityPerimeter,
  Azure.ResourceManager.Foundations.TrackedResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# TrackedResourceData hierarchy for VerifierWorkspace."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.VerifierWorkspace,
  Azure.ResourceManager.Foundations.TrackedResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# TrackedResourceData hierarchy for ServiceGateway."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.ServiceGateway,
  Azure.ResourceManager.Foundations.TrackedResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy while retaining the complete NetworkManagerConnection wire model."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.NetworkManagerConnection,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy while retaining the complete AdminRuleCollection wire model."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.AdminRuleCollection,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for BaseAdminRule."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.BaseAdminRule,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for ConnectivityConfiguration."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.ConnectivityConfiguration,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for NetworkGroup."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.NetworkGroup,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for StaticMember."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.StaticMember,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for NetworkManagerRoutingConfiguration."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.NetworkManagerRoutingConfiguration,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for RoutingRule."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.RoutingRule,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for RoutingRuleCollection."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.RoutingRuleCollection,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for SecurityUserConfiguration."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.SecurityUserConfiguration,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for SecurityUserRule."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.SecurityUserRule,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for SecurityUserRuleCollection."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.SecurityUserRuleCollection,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for ReachabilityAnalysisIntent."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.ReachabilityAnalysisIntent,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for ReachabilityAnalysisRun."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.ReachabilityAnalysisRun,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for ScopeConnection."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.ScopeConnection,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for SecurityAdminConfiguration."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.SecurityAdminConfiguration,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for AvailableDelegation."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.AvailableDelegation,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for AvailablePrivateEndpointType."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.AvailablePrivateEndpointType,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for AvailableServiceAlias."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.AvailableServiceAlias,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for PerimeterAssociableResource."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.PerimeterAssociableResource,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for ServiceTagsListResult."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.ServiceTagsListResult,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for ApplicationGatewayWafDynamicManifestResult."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.ApplicationGatewayWafDynamicManifestResult,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for AzureWebCategory."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.AzureWebCategory,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for ConnectionMonitorResult."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.ConnectionMonitorResult,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for SwapResource."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.SwapResource,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for NspAccessRule."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.NspAccessRule,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for NspAssociation."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.NspAssociation,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for NspLink."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.NspLink,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for NspLinkReference."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.NspLinkReference,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for NspLoggingConfiguration."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.NspLoggingConfiguration,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for NspProfile."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.NspProfile,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for PacketCaptureResult."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.PacketCaptureResult,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for RouteMap."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.RouteMap,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# ResourceData hierarchy for StaticCidr."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.StaticCidr,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Experiment with retaining ARM resource generation through the shared legacy hierarchy target."
#suppress "@azure-tools/typespec-azure-core/no-private-usage" "Experiment with retaining ARM resource generation through the shared legacy hierarchy target."
@@Azure.ResourceManager.Legacy.customAzureResource(
  Azure.ResourceManager.Foundations.ProxyResource,
  #{ isAzureResource: true }
);

// Match ProxyResource: mark the shared hierarchy target, not the service model, to avoid changing Swagger metadata.
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Retain ARM resource detection through the shared C# tracked-resource hierarchy target."
#suppress "@azure-tools/typespec-azure-core/no-private-usage" "Retain ARM resource detection through the shared C# tracked-resource hierarchy target."
@@Azure.ResourceManager.Legacy.customAzureResource(
  Azure.ResourceManager.Foundations.TrackedResource,
  #{ isAzureResource: true }
);

@@clientName(
  FirewallPolicyPropertiesFormat.explicitProxy,
  "ExplicitProxySettings",
  "go"
);
@@clientName(ExplicitProxy, "ExplicitProxySettings", "go");

#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "This client-generation override target intentionally does not define a separate service operation decorator."
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "The SDK override operation reuses the existing ApiVersionParameter spread to preserve the released operation signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "This standalone operation is an SDK override target and is not part of the service operation interface."
#suppress "@azure-tools/typespec-azure-core/documentation-required" "This operation exists only as an SDK override target; public documentation is retained on the overridden service operation."
op availablePrivateEndpointTypesOperationGroupListByResourceGroup(
  /**
   * The location of the domain name.
   */
  @path
  @segment("locations")
  location: string,

  /**
   * The name of the resource group.
   */
  @path
  @segment("resourceGroups")
  resourceGroupName: string,

  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  @body
  body: void,
): ArmResponse<AvailablePrivateEndpointTypesResult> | CloudError;

@@override(
  AvailablePrivateEndpointTypesOperationGroup.listByResourceGroup,
  availablePrivateEndpointTypesOperationGroupListByResourceGroup,
  "go,python,java"
);

#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "This client-generation override target intentionally does not define a separate service operation decorator."
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "The SDK override operation reuses the existing ApiVersionParameter spread to preserve the released operation signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "This standalone operation is an SDK override target and is not part of the service operation interface."
#suppress "@azure-tools/typespec-azure-core/documentation-required" "This operation exists only as an SDK override target; public documentation is retained on the overridden service operation."
op availablePrivateEndpointTypesOperationGroupList(
  /**
   * The location of the domain name.
   */
  @path
  @segment("locations")
  location: string,

  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...SubscriptionActionScope,
  ...Azure.ResourceManager.Legacy.Provider,

  @body
  body: void,
): ArmResponse<AvailablePrivateEndpointTypesResult> | CloudError;

@@override(
  AvailablePrivateEndpointTypesOperationGroup.list,
  availablePrivateEndpointTypesOperationGroupList,
  "go,java"
);

#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "This client-generation override target intentionally does not define a separate service operation decorator."
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "The SDK override operation reuses the existing ApiVersionParameter spread to preserve the released operation signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "This standalone operation is an SDK override target and is not part of the service operation interface."
#suppress "@azure-tools/typespec-azure-core/documentation-required" "This operation exists only as an SDK override target; public documentation is retained on the overridden service operation."
op privateLinkServicesCheckPrivateLinkServiceVisibilityByResourceGroup(
  /**
   * The location of the domain name.
   */
  @path
  @segment("locations")
  location: string,

  /**
   * The name of the resource group.
   */
  @path
  @segment("resourceGroups")
  resourceGroupName: string,

  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /**
   * The request body of CheckPrivateLinkService API call.
   */
  @body
  @clientName("parameters")
  body: CheckPrivateLinkServiceVisibilityRequest,
):
  | ArmResponse<AvailablePrivateEndpointTypesResult>
  | ArmAcceptedLroResponse<
      "Accepted and the operation will complete asynchronously.",
      ArmLroLocationHeader<FinalResult = PrivateLinkServiceVisibility>
    >
  | CloudError;

@@override(
  PrivateLinkServicesOperationGroup.checkPrivateLinkServiceVisibilityByResourceGroup,
  privateLinkServicesCheckPrivateLinkServiceVisibilityByResourceGroup,
  "go,python,java"
);

#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "This client-generation override target intentionally does not define a separate service operation decorator."
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "The SDK override operation reuses the existing ApiVersionParameter spread to preserve the released operation signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "This standalone operation is an SDK override target and is not part of the service operation interface."
#suppress "@azure-tools/typespec-azure-core/documentation-required" "This operation exists only as an SDK override target; public documentation is retained on the overridden service operation."
op privateLinkServicesOperationGrouplistAutoApprovedPrivateLinkServicesByResourceGroup(
  /**
   * The location of the domain name.
   */
  @path
  @segment("locations")
  location: string,

  /**
   * The name of the resource group.
   */
  @path
  @segment("resourceGroups")
  resourceGroupName: string,

  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  @body
  body: void,
): ArmResponse<AutoApprovedPrivateLinkServicesResult> | CloudError;

@@override(
  PrivateLinkServicesOperationGroup.listAutoApprovedPrivateLinkServicesByResourceGroup,
  privateLinkServicesOperationGrouplistAutoApprovedPrivateLinkServicesByResourceGroup,
  "go,python,java"
);

#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "This client-generation override target intentionally does not define a separate service operation decorator."
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "The SDK override operation reuses the existing ApiVersionParameter spread to preserve the released operation signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "This standalone operation is an SDK override target and is not part of the service operation interface."
#suppress "@azure-tools/typespec-azure-core/documentation-required" "This operation exists only as an SDK override target; public documentation is retained on the overridden service operation."
op replaceAvailableResourceGroupDelegationsOperationGroupList(
  /**
   * The location of the domain name.
   */
  @path
  @segment("locations")
  location: string,

  /**
   * The name of the resource group.
   */
  @path
  @segment("resourceGroups")
  resourceGroupName: string,

  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  @body
  body: void,
): Microsoft.Network.AvailableDelegationsResult | Microsoft.Network.CloudError;

@@override(
  AvailableResourceGroupDelegationsOperationGroup.list,
  replaceAvailableResourceGroupDelegationsOperationGroupList,
  "go,python,java"
);

#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "This client-generation override target intentionally does not define a separate service operation decorator."
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "The SDK override operation reuses the existing ApiVersionParameter spread to preserve the released operation signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "This standalone operation is an SDK override target and is not part of the service operation interface."
#suppress "@azure-tools/typespec-azure-core/documentation-required" "This operation exists only as an SDK override target; public documentation is retained on the overridden service operation."
op replaceprivateDnsZoneGroupsList(
  /**
   * The name of the private endpoint.
   */
  @path
  @segment("privateEndpoints")
  privateEndpointName: string,

  /**
   * The name of the resource group.
   */
  @path
  @segment("resourceGroups")
  resourceGroupName: string,

  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  @body
  body: void,
):
  | Azure.ResourceManager.ArmResponse<Microsoft.Network.PrivateDnsZoneGroupListResult>
  | Microsoft.Network.CloudError;

@@override(
  Microsoft.Network.PrivateEndpoints.privateDnsZoneGroupsList,
  replaceprivateDnsZoneGroupsList,
  "go,python,java"
);

// Java: restore Ip casing for model names (TypeSpec uses uppercase IP)
@@clientName(Microsoft.Network.HubIPAddresses, "HubIpAddresses", "java");
@@clientName(
  Microsoft.Network.HubPublicIPAddresses,
  "HubPublicIpAddresses",
  "java"
);
@@clientName(
  Microsoft.Network.IPConfigurationBgpPeeringAddress,
  "IpConfigurationBgpPeeringAddress",
  "java"
);
@@clientName(Microsoft.Network.IPRule, "IpRule", "java");
@@clientName(Microsoft.Network.IPTraffic, "IpTraffic", "java");
@@clientName(
  Microsoft.Network.AzureFirewallPublicIPAddress,
  "AzureFirewallPublicIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.AzureFirewallIPConfiguration,
  "AzureFirewallIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.PrivateEndpointIPConfiguration,
  "PrivateEndpointIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.PrivateEndpointIPVersionType,
  "PrivateEndpointIpVersionType",
  "java"
);
@@clientName(
  Microsoft.Network.LoadBalancerVipSwapRequestFrontendIPConfiguration,
  "LoadBalancerVipSwapRequestFrontendIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.NetworkInterfaceIPConfigurationPrivateLinkConnectionProperties,
  "NetworkInterfaceIpConfigurationPrivateLinkConnectionProperties",
  "java"
);
@@clientName(
  Microsoft.Network.VirtualApplianceIPConfiguration,
  "VirtualApplianceIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.VirtualApplianceIPConfigurationProperties,
  "VirtualApplianceIpConfigurationProperties",
  "java"
);
@@clientName(
  Microsoft.Network.PreferredIPVersion,
  "PreferredIpVersion",
  "java"
);
@@clientName(
  Microsoft.Network.PublicIPAddressMigrationPhase,
  "PublicIpAddressMigrationPhase",
  "java"
);
@@clientName(
  Microsoft.Network.PublicIPAddressSkuTier,
  "PublicIpAddressSkuTier",
  "java"
);
@@clientName(
  Microsoft.Network.PublicIPPrefixSkuName,
  "PublicIpPrefixSkuName",
  "java"
);
@@clientName(
  Microsoft.Network.PublicIPPrefixSkuTier,
  "PublicIpPrefixSkuTier",
  "java"
);

// Java: restore casing for BGP, JWT, IDPS, SNAT, SQL, LOA model names
@@clientName(Microsoft.Network.BGPCommunity, "BgpCommunity", "java");
@@clientName(
  Microsoft.Network.ApplicationGatewayEntraJWTValidationConfig,
  "ApplicationGatewayEntraJwtValidationConfig",
  "java"
);
@@clientName(
  FirewallPolicyIDPSQuerySortOrder,
  "FirewallPolicyIdpsQuerySortOrder",
  "java"
);
@@clientName(
  FirewallPolicyIDPSQuerySortOrder,
  "FirewallPolicyIdpsQuerySortOrder",
  "csharp"
);
@@clientName(
  FirewallPolicyIDPSSignatureDirection,
  "FirewallPolicyIdpsSignatureDirection",
  "java"
);
@@clientName(
  FirewallPolicyIDPSSignatureDirection,
  "FirewallPolicyIdpsSignatureDirection",
  "csharp"
);
@@clientName(
  FirewallPolicyIDPSSignatureMode,
  "FirewallPolicyIdpsSignatureMode",
  "java"
);
@@clientName(
  FirewallPolicyIDPSSignatureMode,
  "FirewallPolicyIdpsSignatureMode",
  "csharp"
);
@@clientName(
  FirewallPolicyIDPSSignatureSeverity,
  "FirewallPolicyIdpsSignatureSeverity",
  "java"
);
@@clientName(
  FirewallPolicyIDPSSignatureSeverity,
  "FirewallPolicyIdpsSignatureSeverity",
  "csharp"
);
@@clientName(Microsoft.Network.IdpsQueryObject, "IdpsQueryObject", "java");
@@clientName(
  Microsoft.Network.FirewallPolicySnat,
  "FirewallPolicySnat",
  "java"
);
@@clientName(Microsoft.Network.FirewallPolicySQL, "FirewallPolicySql", "java");
@@clientName(
  Microsoft.Network.GenerateExpressRoutePortsLOARequest,
  "GenerateExpressRoutePortsLoaRequest",
  "java"
);

// Java: restore property name casing
@@clientName(
  Microsoft.Network.StaticCidrProperties.numberOfIPAddressesToAllocate,
  "numberOfIpAddressesToAllocate",
  "java"
);
@@clientName(
  Microsoft.Network.StaticCidrProperties.totalNumberOfIPAddresses,
  "totalNumberOfIpAddresses",
  "java"
);
@@clientName(
  Microsoft.Network.VpnClientConnectionHealthDetail.vpnUserName,
  "vpnUsername",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationRule.terminateTLS,
  "terminateTls",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendHttpSettingsPropertiesFormat.validateSNI,
  "validateSni",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendSettingsPropertiesFormat.validateSNI,
  "validateSni",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayPrivateLinkIpConfigurationProperties.privateIPAddress,
  "privateIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.ConnectionMonitorTestConfiguration.preferredIPVersion,
  "preferredIpVersion",
  "java"
);
@@clientName(
  Microsoft.Network.ConnectivityParameters.preferredIPVersion,
  "preferredIpVersion",
  "java"
);
@@clientName(
  Microsoft.Network.LoadBalancerBackendAddressPropertiesFormat.loadBalancerFrontendIPConfiguration,
  "loadBalancerFrontendIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.LoadBalancerBackendAddressPropertiesFormat.networkInterfaceIPConfiguration,
  "networkInterfaceIpConfiguration",
  "java"
);
@@clientName(
  Microsoft.Network.LoadBalancerHealthPerRulePerBackendAddress.networkInterfaceIPConfigurationId,
  "networkInterfaceIpConfigurationId",
  "java"
);
@@clientName(
  Microsoft.Network.VirtualNetworkApplianceIpConfigurationProperties.privateIPAddress,
  "privateIpAddress",
  "java"
);
// Fluent model renames (IP→Ip, JWT→Jwt, LOA→Loa)
@@clientName(
  Microsoft.Network.ApplicationGatewayIPConfigurationPropertiesFormat,
  "ApplicationGatewayIpConfigurationPropertiesFormat",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayFrontendIPConfigurationPropertiesFormat,
  "ApplicationGatewayFrontendIpConfigurationPropertiesFormat",
  "java"
);
@@clientName(
  Microsoft.Network.AzureFirewallIPConfigurationPropertiesFormat,
  "AzureFirewallIpConfigurationPropertiesFormat",
  "java"
);
@@clientName(
  Microsoft.Network.BastionHostIPConfigurationPropertiesFormat,
  "BastionHostIpConfigurationPropertiesFormat",
  "java"
);
@@clientName(
  Microsoft.Network.FrontendIPConfigurationPropertiesFormat,
  "FrontendIpConfigurationPropertiesFormat",
  "java"
);
@@clientName(
  Microsoft.Network.HubIPConfigurationPropertiesFormat,
  "HubIpConfigurationPropertiesFormat",
  "java"
);
@@clientName(
  Microsoft.Network.IPConfigurationProfilePropertiesFormat,
  "IpConfigurationProfilePropertiesFormat",
  "java"
);
@@clientName(
  Microsoft.Network.IPConfigurationPropertiesFormat,
  "IpConfigurationPropertiesFormat",
  "java"
);
@@clientName(Microsoft.Network.IPPrefixesList, "IpPrefixesList", "java");
@@clientName(
  Microsoft.Network.LoadBalancerVipSwapRequestFrontendIPConfigurationProperties,
  "LoadBalancerVipSwapRequestFrontendIpConfigurationProperties",
  "java"
);
@@clientName(
  Microsoft.Network.NetworkInterfaceIPConfigurationPropertiesFormat,
  "NetworkInterfaceIpConfigurationPropertiesFormat",
  "java"
);
@@clientName(
  Microsoft.Network.PrivateEndpointIPConfigurationProperties,
  "PrivateEndpointIpConfigurationProperties",
  "java"
);
@@clientName(
  Microsoft.Network.PublicIPAddressPropertiesFormat,
  "PublicIpAddressPropertiesFormat",
  "java"
);
@@clientName(
  Microsoft.Network.PublicIPPrefixPropertiesFormat,
  "PublicIpPrefixPropertiesFormat",
  "java"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayIPConfigurationPropertiesFormat,
  "VirtualNetworkGatewayIpConfigurationPropertiesFormat",
  "java"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayEntraJWTValidationConfigPropertiesFormat,
  "ApplicationGatewayEntraJwtValidationConfigPropertiesFormat",
  "java"
);
@@clientName(
  Microsoft.Network.GenerateExpressRoutePortsLOAResult,
  "GenerateExpressRoutePortsLoaResult",
  "java"
);
@@clientName(Microsoft.Network.VirtualWAN, "VirtualWan", "java");
// Interface/operation group renames
@@clientName(
  Microsoft.Network.FrontendIPConfigurations,
  "FrontendIpConfigurations",
  "java"
);
@@clientName(
  Microsoft.Network.NetworkInterfaceIPConfigurations,
  "NetworkInterfaceIpConfigurations",
  "java"
);
// etag header
@@clientName(NetworkGroupCreateOrUpdateEtagHeader.eTag, "etag", "java");

// python

// Preserve legacy Python enum member names.
@@clientName(
  ApplicationGatewaySkuFamily.Generation_1,
  exact("GENERATION1"),
  "python"
);
@@clientName(
  ApplicationGatewaySkuFamily.Generation_2,
  exact("GENERATION2"),
  "python"
);

@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_ECDHE_RSA_WITH_AES_256_CBC_SHA384,
  "TLS_ECDHE_RSA_WITH_AES256_CBC_SHA384",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_DHE_DSS_WITH_3DES_EDE_CBC_SHA,
  "TLS_DHE_DSS_WITH3_DES_EDE_CBC_SHA",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_DHE_DSS_WITH_AES_128_CBC_SHA,
  "TLS_DHE_DSS_WITH_AES128_CBC_SHA",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_DHE_DSS_WITH_AES_128_CBC_SHA256,
  "TLS_DHE_DSS_WITH_AES128_CBC_SHA256",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_DHE_DSS_WITH_AES_256_CBC_SHA,
  "TLS_DHE_DSS_WITH_AES256_CBC_SHA",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_DHE_DSS_WITH_AES_256_CBC_SHA256,
  "TLS_DHE_DSS_WITH_AES256_CBC_SHA256",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_DHE_RSA_WITH_AES_128_CBC_SHA,
  "TLS_DHE_RSA_WITH_AES128_CBC_SHA",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_DHE_RSA_WITH_AES_128_GCM_SHA256,
  "TLS_DHE_RSA_WITH_AES128_GCM_SHA256",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_DHE_RSA_WITH_AES_256_CBC_SHA,
  "TLS_DHE_RSA_WITH_AES256_CBC_SHA",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_DHE_RSA_WITH_AES_256_GCM_SHA384,
  "TLS_DHE_RSA_WITH_AES256_GCM_SHA384",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_ECDHE_ECDSA_WITH_AES_128_CBC_SHA,
  "TLS_ECDHE_ECDSA_WITH_AES128_CBC_SHA",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_ECDHE_ECDSA_WITH_AES_128_CBC_SHA256,
  "TLS_ECDHE_ECDSA_WITH_AES128_CBC_SHA256",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,
  "TLS_ECDHE_ECDSA_WITH_AES128_GCM_SHA256",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_ECDHE_ECDSA_WITH_AES_256_CBC_SHA,
  "TLS_ECDHE_ECDSA_WITH_AES256_CBC_SHA",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_ECDHE_ECDSA_WITH_AES_256_CBC_SHA384,
  "TLS_ECDHE_ECDSA_WITH_AES256_CBC_SHA384",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,
  "TLS_ECDHE_ECDSA_WITH_AES256_GCM_SHA384",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_ECDHE_RSA_WITH_AES_128_CBC_SHA,
  "TLS_ECDHE_RSA_WITH_AES128_CBC_SHA",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_ECDHE_RSA_WITH_AES_128_CBC_SHA256,
  "TLS_ECDHE_RSA_WITH_AES128_CBC_SHA256",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256,
  "TLS_ECDHE_RSA_WITH_AES128_GCM_SHA256",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_ECDHE_RSA_WITH_AES_256_CBC_SHA,
  "TLS_ECDHE_RSA_WITH_AES256_CBC_SHA",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384,
  "TLS_ECDHE_RSA_WITH_AES256_GCM_SHA384",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_RSA_WITH_3DES_EDE_CBC_SHA,
  "TLS_RSA_WITH3_DES_EDE_CBC_SHA",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_RSA_WITH_AES_128_CBC_SHA,
  "TLS_RSA_WITH_AES128_CBC_SHA",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_RSA_WITH_AES_128_CBC_SHA256,
  "TLS_RSA_WITH_AES128_CBC_SHA256",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_RSA_WITH_AES_128_GCM_SHA256,
  "TLS_RSA_WITH_AES128_GCM_SHA256",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_RSA_WITH_AES_256_CBC_SHA,
  "TLS_RSA_WITH_AES256_CBC_SHA",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_RSA_WITH_AES_256_CBC_SHA256,
  "TLS_RSA_WITH_AES256_CBC_SHA256",
  "python"
);
@@clientName(
  ApplicationGatewaySslCipherSuite.TLS_RSA_WITH_AES_256_GCM_SHA384,
  "TLS_RSA_WITH_AES256_GCM_SHA384",
  "python"
);
@@clientName(FirewallPolicyIDPSSignatureDirection.`0`, "ZERO", "python");
@@clientName(FirewallPolicyIDPSSignatureDirection.`1`, "ONE", "python");
@@clientName(FirewallPolicyIDPSSignatureDirection.`2`, "TWO", "python");
@@clientName(FirewallPolicyIDPSSignatureDirection.`3`, "THREE", "python");
@@clientName(FirewallPolicyIDPSSignatureDirection.`4`, "FOUR", "python");
@@clientName(FirewallPolicyIDPSSignatureDirection.`5`, "FIVE", "python");
@@clientName(FirewallPolicyIDPSSignatureMode.`0`, "ZERO", "python");
@@clientName(FirewallPolicyIDPSSignatureMode.`1`, "ONE", "python");
@@clientName(FirewallPolicyIDPSSignatureMode.`2`, "TWO", "python");
@@clientName(FirewallPolicyIDPSSignatureSeverity.`1`, "ONE", "python");
@@clientName(FirewallPolicyIDPSSignatureSeverity.`2`, "TWO", "python");
@@clientName(FirewallPolicyIDPSSignatureSeverity.`3`, "THREE", "python");

@@clientLocation(
  VirtualHubs.virtualHubRouteTableV2sGet,
  "VirtualHubRouteTableV2S",
  "python"
);
@@clientLocation(
  VirtualHubs.virtualHubRouteTableV2sCreateOrUpdate,
  "VirtualHubRouteTableV2S",
  "python"
);
@@clientLocation(
  VirtualHubs.virtualHubRouteTableV2sDelete,
  "VirtualHubRouteTableV2S",
  "python"
);
@@clientLocation(
  VirtualHubs.virtualHubRouteTableV2sList,
  "VirtualHubRouteTableV2S",
  "python"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  IpamPoolsListParameters.skip,
  0,
  "python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  IpamPoolsListParameters.top,
  50,
  "python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  ReachabilityAnalysisIntentsListParameters.skip,
  0,
  "python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  ReachabilityAnalysisIntentsListParameters.top,
  50,
  "python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  ReachabilityAnalysisRunsListParameters.skip,
  0,
  "python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  ReachabilityAnalysisRunsListParameters.top,
  50,
  "python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  StaticCidrsListParameters.skip,
  0,
  "python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  StaticCidrsListParameters.top,
  50,
  "python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  VerifierWorkspacesListParameters.skip,
  0,
  "python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  VerifierWorkspacesListParameters.top,
  50,
  "python"
);
@@alternateType(
  Microsoft.Network.EffectiveNetworkSecurityGroup.tagMap,
  string,
  "javascript"
);
@@clientLocation(
  BastionHosts.putBastionShareableLink,
  CombineClient,
  "python,javascript"
);
@@clientLocation(
  BastionHosts.deleteBastionShareableLink,
  CombineClient,
  "python,javascript"
);
@@clientLocation(
  BastionHosts.deleteBastionShareableLinkByToken,
  CombineClient,
  "python,javascript"
);
@@clientLocation(
  BastionHosts.getBastionShareableLink,
  CombineClient,
  "python,javascript"
);
@@clientLocation(
  BastionHosts.getActiveSessions,
  CombineClient,
  "python,javascript"
);
@@clientLocation(
  BastionHosts.disconnectActiveSessions,
  CombineClient,
  "python,javascript"
);
@@clientLocation(
  CheckDnsNameAvailability.checkDnsNameAvailability,
  CombineClient,
  "python,javascript"
);
@@clientLocation(
  ExpressRouteProviderPorts.expressRouteProviderPort,
  CombineClient,
  "python,javascript"
);
@@clientLocation(
  NetworkManagers.listActiveConnectivityConfigurations,
  CombineClient,
  "python,javascript"
);
@@clientLocation(
  NetworkManagers.listActiveSecurityAdminRules,
  CombineClient,
  "python,javascript"
);
@@clientLocation(
  EffectiveConfigurations.listNetworkManagerEffectiveConnectivityConfigurations,
  CombineClient,
  "python,javascript"
);
@@clientLocation(
  EffectiveConfigurations.listNetworkManagerEffectiveSecurityAdminRules,
  CombineClient,
  "python,javascript"
);
@@clientLocation(
  VirtualWans.supportedSecurityProviders,
  CombineClient,
  "python,javascript"
);
@@clientLocation(
  VirtualWans.generatevirtualwanvpnserverconfigurationvpnprofile,
  CombineClient,
  "python,javascript"
);
@@clientName(
  ConnectionSharedKeyResults.getAllSharedKeys,
  "listAllSharedKeys",
  "javascript"
);
@@clientName(
  ServiceGateways.getAddressLocations,
  "listAddressLocations",
  "javascript"
);
@@clientName(ServiceGateways.getServices, "listServices", "javascript");
@@clientName(
  ApplicationGatewayWafDynamicManifestResults.applicationGatewayWafDynamicManifestsGet,
  "list",
  "javascript"
);
@@clientName(
  Azure.ResourceManager.ResourceProvisioningState,
  "ArmResourceProvisioningState",
  "python,javascript"
);

// Move Microsoft.Network.VmssPublicIPAddresses operations to Microsoft.Network.PublicIPAddresses for Java
@@clientLocation(
  Microsoft.Network.VmssPublicIPAddresses.getVirtualMachineScaleSetPublicIPAddress,
  Microsoft.Network.PublicIPAddresses,
  "java,javascript,go,python"
);
@@clientLocation(
  Microsoft.Network.VmssPublicIPAddresses.listVirtualMachineScaleSetVMPublicIPAddresses,
  Microsoft.Network.PublicIPAddresses,
  "java,javascript,go,python"
);

// Method renames to maintain backward compatibility for Java
@@clientName(ExpressRoutePorts.generateLOA, "generateLoa", "java");
@@clientName(
  P2SVpnGateways.getP2sVpnConnectionHealth,
  "getP2SVpnConnectionHealth",
  "java"
);
@@clientName(
  P2SVpnGateways.getP2sVpnConnectionHealthDetailed,
  "getP2SVpnConnectionHealthDetailed",
  "java"
);
@@clientName(
  P2SVpnGateways.disconnectP2sVpnConnections,
  "disconnectP2SVpnConnections",
  "java"
);

// PublicIPAddress → PublicIpAddress method renames for Java
@@clientName(
  Microsoft.Network.PublicIPAddresses.getCloudServicePublicIPAddress,
  "getCloudServicePublicIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.PublicIPAddresses.listCloudServiceRoleInstancePublicIPAddresses,
  "listCloudServiceRoleInstancePublicIpAddresses",
  "java"
);
@@clientName(
  Microsoft.Network.PublicIPAddressesOperationGroup.listCloudServicePublicIPAddresses,
  "listCloudServicePublicIpAddresses",
  "java"
);
@@clientName(
  Microsoft.Network.VmssPublicIPAddresses.getVirtualMachineScaleSetPublicIPAddress,
  "getVirtualMachineScaleSetPublicIpAddress",
  "java"
);
@@clientName(
  Microsoft.Network.VmssPublicIPAddresses.listVirtualMachineScaleSetVMPublicIPAddresses,
  "listVirtualMachineScaleSetVMPublicIpAddresses",
  "java"
);
@@clientName(
  Microsoft.Network.VmssPublicIPAddressesOperationGroup.listVirtualMachineScaleSetPublicIPAddresses,
  "listVirtualMachineScaleSetPublicIpAddresses",
  "java"
);

// Sub-client name fixes (override back-compatible.tsp for Java)
@@clientLocation(
  FrontendIPConfigurations.get,
  "LoadBalancerFrontendIpConfigurations",
  "java"
);
@@clientLocation(
  FrontendIPConfigurations.list,
  "LoadBalancerFrontendIpConfigurations",
  "java"
);
@@clientLocation(
  VirtualHubs.virtualHubRouteTableV2sGet,
  "VirtualHubRouteTableV2S",
  "java"
);
@@clientLocation(
  VirtualHubs.virtualHubRouteTableV2sCreateOrUpdate,
  "VirtualHubRouteTableV2S",
  "java"
);
@@clientLocation(
  VirtualHubs.virtualHubRouteTableV2sDelete,
  "VirtualHubRouteTableV2S",
  "java"
);
@@clientLocation(
  VirtualHubs.virtualHubRouteTableV2sList,
  "VirtualHubRouteTableV2S",
  "java"
);
@@clientName(CommonTypes.ProxyResource, "ProxyResourceAutoGenerated", "java");
@@clientName(CommonTypes.Resource, "ResourceAutoGenerated", "java");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  ChildResource,
  Microsoft.Network.ProxyResource,
  "java"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  CommonResource,
  CommonTypes.ProxyResource,
  "java"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  SecurityPerimeterResource,
  CommonTypes.ProxyResource,
  "java"
);

// C# customizations for Azure.ResourceManager.Network MPG migration.
// C# naming mitigations for brownfield Network acronyms and shared model names.
@@clientName(
  Microsoft.Network.ProvisioningState,
  "NetworkProvisioningState",
  "csharp"
);

@@clientName(
  Microsoft.Network.IPAllocationMethod,
  "NetworkIPAllocationMethod",
  "csharp"
);

@@clientName(Microsoft.Network.IPVersion, "NetworkIPVersion", "csharp");

@@clientName(
  Microsoft.Network.ServiceEndpointPropertiesFormat,
  "ServiceEndpointProperties",
  "csharp"
);

@@clientName(
  Microsoft.Network.IPConfiguration,
  "NetworkIPConfiguration",
  "csharp"
);

@@clientName(
  Microsoft.Network.IPConfigurationProfile,
  "NetworkIPConfigurationProfile",
  "csharp"
);

@@clientName(
  Microsoft.Network.PrivateLinkServiceConnection,
  "NetworkPrivateLinkServiceConnection",
  "csharp"
);

@@clientName(
  Microsoft.Network.CustomDnsConfigPropertiesFormat,
  "CustomDnsConfigProperties",
  "csharp"
);

@@clientName(
  Microsoft.Network.PrivateLinkServiceIpConfiguration,
  "PrivateLinkServiceIPConfiguration",
  "csharp"
);

@@clientName(Microsoft.Network.IpTag, "IPTag", "csharp");

@@clientName(
  Microsoft.Network.LoadBalancingRulePropertiesFormat,
  "LoadBalancingRuleProperties",
  "csharp"
);

/** Properties of the load balancer. */
@clientName("LoadBalancingRuleProperties", "csharp")
model LoadBalancingRulePropertiesWithAdditionalProperties {
  ...Microsoft.Network.LoadBalancingRulePropertiesFormat;
  ...Record<unknown>;
}

@@alternateType(
  Microsoft.Network.LoadBalancingRulePropertiesFormat,
  LoadBalancingRulePropertiesWithAdditionalProperties,
  "csharp"
);

@@clientName(
  Microsoft.Network.AzureFirewallPropertiesFormat.aiSecurityAddOn,
  "IsAISecurityAddOnEnabled",
  "csharp"
);

@@clientName(
  Microsoft.Network.OnUnauthenticatedRequest,
  "UnauthenticatedRequestAction",
  "csharp"
);

@@clientName(
  Microsoft.Network.AuthenticationPolicy,
  "IdentityIntegrationAuthenticationPolicy",
  "csharp"
);

// Reuse the shared identity model for every reference, including FlowLog.identity.
@@alternateType(
  Microsoft.Network.ManagedServiceIdentity,
  Azure.ResourceManager.CommonTypes.ManagedServiceIdentity,
  "csharp"
);

@@clientName(Microsoft.Network.Metric, "ExpressRoutePeeringMetric", "csharp");

@@clientName(
  Microsoft.Network.PeeringHealth,
  "ExpressRouteCircuitPeeringHealth",
  "csharp"
);

@@clientName(
  Microsoft.Network.PeeringStats,
  "ExpressRouteCircuitPeeringStats",
  "csharp"
);

@@clientName(Microsoft.Network.PeeringStats.timestamp, "CapturedOn", "csharp");

@@clientName(
  Microsoft.Network.PortMapping,
  "ExpressRouteCircuitPortMapping",
  "csharp"
);

@@alternateType(
  Microsoft.Network.MigrateExpressRouteCircuitRequest.targetPeeringLocation,
  Azure.Core.azureLocation,
  "csharp"
);

@@alternateType(
  Microsoft.Network.MigrateExpressRouteCircuitValidateAndHealthCheckRequest.targetPeeringLocation,
  Azure.Core.azureLocation,
  "csharp"
);

@@clientName(
  Microsoft.Network.PublicIpAddressDnsSettingsDomainNameLabelScope,
  "PublicIPAddressDnsSettingsDomainNameLabelScope",
  "csharp"
);

@@clientName(
  Microsoft.Network.AddressSpace,
  "VirtualNetworkAddressSpace",
  "csharp"
);

@@clientName(
  Microsoft.Network.TransportProtocol,
  "LoadBalancingTransportProtocol",
  "csharp"
);

@@clientName(Microsoft.Network.Delegation, "ServiceDelegation", "csharp");

@@clientName(
  Microsoft.Network.VirtualNetworkPrivateEndpointNetworkPolicies,
  "VirtualNetworkPrivateEndpointNetworkPolicy",
  "csharp"
);

@@clientName(
  Microsoft.Network.VirtualNetworkPrivateLinkServiceNetworkPolicies,
  "VirtualNetworkPrivateLinkServiceNetworkPolicy",
  "csharp"
);

@@clientName(
  Microsoft.Network.AccessMode,
  "PrivateLinkServiceAccessMode",
  "csharp"
);

@@clientName(Microsoft.Network.SyncMode, "BackendAddressSyncMode", "csharp");

@@clientName(
  Microsoft.Network.InboundNatPool,
  "LoadBalancerInboundNatPool",
  "csharp"
);

@@clientName(Microsoft.Network.CustomIpPrefix, "CustomIPPrefix", "csharp");

@@clientName(
  Microsoft.Network.HubIpConfiguration,
  "HubIPConfiguration",
  "csharp"
);

@@clientName(Microsoft.Network.IpAllocation, "IPAllocation", "csharp");

@@clientName(Microsoft.Network.IpGroup, "IPGroup", "csharp");

@@clientName(Microsoft.Network.VirtualWAN, "VirtualWan", "csharp");

@@clientName(
  Microsoft.Network.ActiveConfigurationParameter,
  "ActiveConfigurationContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.ApplicationGatewayAvailableSslOptions,
  "ApplicationGatewayAvailableSslOptionsInfo",
  "csharp"
);

@@clientName(
  Microsoft.Network.AzureFirewallPacketCaptureResponse,
  "AzureFirewallPacketCaptureResult",
  "csharp"
);

@@clientName(
  Microsoft.Network.AzureFirewallPacketCaptureResponseCode,
  "AzureFirewallPacketCaptureResultCode",
  "csharp"
);

@@clientName(
  Microsoft.Network.AvailableProvidersListParameters,
  "AvailableProvidersListContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.AzureReachabilityReportParameters,
  "AzureReachabilityReportContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.BastionShareableLinkTokenListRequest,
  "BastionShareableLinkTokenListContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.EndpointType,
  "ConnectionMonitorEndpointType",
  "csharp"
);

@@clientName(
  Microsoft.Network.ConnectionMonitorEndpoint.type,
  "endpointType",
  "csharp"
);

// Keep the original .NET acronym casing on generated endpoint values. These
// client names do not change the service's AzureVM, AzureArcVM, or AzureVMSS strings.
@@clientName(Microsoft.Network.EndpointType.AzureVM, "AzureVm", "csharp");
@@clientName(Microsoft.Network.EndpointType.AzureArcVM, "AzureArcVm", "csharp");
@@clientName(Microsoft.Network.EndpointType.AzureVMSS, "AzureVmss", "csharp");

@@clientName(
  Microsoft.Network.ConnectivityParameters,
  "ConnectivityContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.CustomIpPrefixType,
  "CustomIPPrefixType",
  "csharp"
);

@@clientName(
  Microsoft.Network.DisassociateCloudServicePublicIpRequest,
  "DisassociateCloudServicePublicIPContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.EffectiveRoutesParameters,
  "EffectiveRoutesContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.ExpressRouteFailoverStopApiParameters,
  "ExpressRouteFailoverStopApiContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.FirewallPacketCaptureParameters,
  "FirewallPacketCaptureRequestContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.FirewallPolicyFilterRuleCollection,
  "FirewallPolicyFilterRuleCollectionInfo",
  "csharp"
);

@@clientName(
  Microsoft.Network.FirewallPolicyNatRuleCollection,
  "FirewallPolicyNatRuleCollectionInfo",
  "csharp"
);

@@clientName(
  Microsoft.Network.FlowLogStatusParameters,
  "FlowLogStatusContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.GenerateExpressRoutePortsLOARequest,
  "GenerateExpressRoutePortsLoaContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.GenerateExpressRoutePortsLOAResult,
  "GenerateExpressRoutePortsLoaResult",
  "csharp"
);

@@clientName(
  Microsoft.Network.GetVpnSitesConfigurationRequest,
  "GetVpnSitesConfigurationContent",
  "csharp"
);

@@clientName(Microsoft.Network.IpFlowProtocol, "IPFlowProtocol", "csharp");

@@clientName(Microsoft.Network.IdpsQueryObject, "IdpsQueryContent", "csharp");

@@clientName(Microsoft.Network.FilterItems, "IdpsQueryFilterItems", "csharp");

@@clientName(Microsoft.Network.OrderBy, "IdpsQueryOrderBy", "csharp");

@@clientName(
  Microsoft.Network.QueryResults,
  "IdpsSignatureListResult",
  "csharp"
);

@@clientName(
  Microsoft.Network.SingleQueryResult,
  "IdpsSignatureResult",
  "csharp"
);

@@clientName(
  Microsoft.Network.PoolAssociation,
  "IpamPoolAssociation",
  "csharp"
);

@@clientName(Microsoft.Network.PoolUsage, "IpamPoolUsage", "csharp");

@@clientName(Microsoft.Network.ResourceBasics, "IpamResourceBasics", "csharp");

@@clientName(Microsoft.Network.IpsecEncryption, "IPsecEncryption", "csharp");

@@clientName(Microsoft.Network.IpsecIntegrity, "IPsecIntegrity", "csharp");

@@clientName(
  Microsoft.Network.LoadBalancerVipSwapRequest,
  "LoadBalancerVipSwapContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.MigrateLoadBalancerToIpBasedRequest,
  "MigrateLoadBalancerToIPBasedContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.MigratedPools,
  "MigrateLoadBalancerToIPBasedResult",
  "csharp"
);

@@clientName(Microsoft.Network.AdminRule, "NetworkAdminRule", "csharp");

@@clientName(
  Microsoft.Network.AuthenticationMethod,
  "NetworkAuthenticationMethod",
  "csharp"
);

@@clientName(
  Microsoft.Network.ConnectionState,
  "NetworkConnectionState",
  "csharp"
);

@@clientName(
  Microsoft.Network.DefaultAdminRule,
  "NetworkDefaultAdminRule",
  "csharp"
);

@@clientName(
  Microsoft.Network.HttpConfiguration,
  "NetworkHttpConfiguration",
  "csharp"
);

@@clientName(
  Microsoft.Network.IpAllocationType,
  "NetworkIPAllocationType",
  "csharp"
);

@@clientName(
  Microsoft.Network.IPPrefixesList,
  "LearnedIPPrefixesListResult",
  "csharp"
);

@@clientName(
  Microsoft.Network.NetworkConfigurationDiagnosticParameters,
  "NetworkConfigurationDiagnosticContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.NetworkManagerDeploymentStatusParameter,
  "NetworkManagerDeploymentStatusContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.NetworkVirtualApplianceBootDiagnosticParameters,
  "NetworkVirtualApplianceBootDiagnosticContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.PerimeterAssociableResource,
  "NetworkSecurityPerimeterAssociableResourceType",
  "csharp"
);

@@clientName(
  Microsoft.Network.NspServiceTagsResource,
  "NetworkSecurityPerimeterServiceTags",
  "csharp"
);

@@clientName(Microsoft.Network.TagsObject, "NetworkTagsObject", "csharp");

@@clientName(Microsoft.Network.Topology, "NetworkTopology", "csharp");

@@clientName(
  Microsoft.Network.HTTPMethod,
  "NetworkWatcherHttpMethod",
  "csharp"
);

@@clientName(Microsoft.Network.Protocol, "NetworkWatcherProtocol", "csharp");

@@clientName(Microsoft.Network.NextHopParameters, "NextHopContent", "csharp");

@@clientName(
  Microsoft.Network.PacketCaptureTargetType.AzureVM,
  "AzureVm",
  "csharp"
);

@@clientName(
  Microsoft.Network.PacketCaptureTargetType.AzureVMSS,
  "AzureVmss",
  "csharp"
);

@@clientName(
  Microsoft.Network.P2SVpnProfileParameters,
  "P2SVpnProfileContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.P2SVpnConnectionHealthRequest,
  "P2SVpnConnectionHealthContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.PublicIpDdosProtectionStatusResult,
  "PublicIPDdosProtectionStatusResult",
  "csharp"
);

@@clientName(
  Microsoft.Network.QueryTroubleshootingParameters,
  "QueryTroubleshootingContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.QueryRequestOptions,
  "NetworkManagementQueryContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.QueryInboundNatRulePortMappingRequest,
  "QueryInboundNatRulePortMappingContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.ReserveCloudServicePublicIpAddressRequest,
  "ReserveCloudServicePublicIPAddressContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.SecurityGroupViewParameters,
  "SecurityGroupViewContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.ServiceGatewayUpdateAddressLocationsRequest,
  "ServiceGatewayUpdateAddressLocationsContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.ServiceGatewayUpdateServicesRequest,
  "ServiceGatewayUpdateServicesContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.SignatureOverridesFilterValuesQuery,
  "SignatureOverridesFilterValuesQueryContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.SignatureOverridesFilterValuesResponse,
  "SignatureOverridesFilterValuesResult",
  "csharp"
);

@@clientName(Microsoft.Network.TopologyParameters, "TopologyContent", "csharp");

@@clientName(
  Microsoft.Network.TopologyResource,
  "TopologyResourceInfo",
  "csharp"
);

@@clientName(
  Microsoft.Network.TroubleshootingParameters,
  "TroubleshootingContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.PrepareNetworkPoliciesRequest,
  "PrepareNetworkPoliciesContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.UnprepareNetworkPoliciesRequest,
  "UnprepareNetworkPoliciesContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.VerificationIPFlowParameters,
  "VerificationIPFlowContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.VirtualNetworkGatewayMigrationParameters,
  "VirtualNetworkGatewayMigrationContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.GetInboundRoutesParameters,
  "VirtualHubInboundRoutesContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.GetOutboundRoutesParameters,
  "VirtualHubOutboundRoutesContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.VirtualWanVpnProfileParameters,
  "VirtualWanVpnProfileContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.VpnClientParameters,
  "VpnClientContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.VpnConnectionPacketCaptureStartParameters,
  "VpnConnectionPacketCaptureStartContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.VpnConnectionPacketCaptureStopParameters,
  "VpnConnectionPacketCaptureStopContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.VpnDeviceScriptParameters,
  "VpnDeviceScriptContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.VpnGatewayPacketCaptureStartParameters,
  "VpnGatewayPacketCaptureStartContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.VpnGatewayPacketCaptureStopParameters,
  "VpnGatewayPacketCaptureStopContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.VpnPacketCaptureStartParameters,
  "VpnPacketCaptureStartContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.VpnPacketCaptureStopParameters,
  "VpnPacketCaptureStopContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.IsWorkloadProtected,
  "WorkloadProtectedFlag",
  "csharp"
);

@@clientName(
  Microsoft.Network.ApplicationGatewayEntraJWTValidationConfig,
  "ApplicationGatewayEntraJwtValidationConfig",
  "csharp"
);

@@clientName(
  Microsoft.Network.VerifierWorkspaceProperties,
  "NetworkVerifierWorkspaceProperties",
  "csharp"
);

@@clientName(
  Microsoft.Network.HTTPConfigurationMethod,
  "NetworkHttpConfigurationMethod",
  "csharp"
);

@@clientName(
  Microsoft.Network.ApplicationGatewayPrivateLinkIpConfiguration,
  "ApplicationGatewayPrivateLinkIPConfiguration",
  "csharp"
);

@@clientName(
  Microsoft.Network.AzureFirewallIpGroups,
  "AzureFirewallIPGroups",
  "csharp"
);

@@clientName(
  Microsoft.Network.Ipv6ExpressRouteCircuitPeeringConfig,
  "IPv6ExpressRouteCircuitPeeringConfig",
  "csharp"
);

@@clientName(
  Microsoft.Network.Ipv6CircuitConnectionConfig,
  "IPv6CircuitConnectionConfig",
  "csharp"
);

@@clientName(
  Microsoft.Network.FirewallPolicySnat,
  "FirewallPolicySnat",
  "csharp"
);

@@clientName(Microsoft.Network.DhGroup, "DHGroup", "csharp");

@@clientName(
  Microsoft.Network.GroupMemberType,
  "NetworkGroupMemberType",
  "csharp"
);

@@clientName(
  Microsoft.Network.ContainerNetworkInterfaceIpConfiguration,
  "ContainerNetworkInterfaceIPConfiguration",
  "csharp"
);

@@clientName(Microsoft.Network.Access, "NetworkAccess", "csharp");

@@clientName(
  Microsoft.Network.ConnectionStatus,
  "NetworkConnectionStatus",
  "csharp"
);

@@clientName(
  Microsoft.Network.IPConfigurationBgpPeeringAddress,
  "NetworkIPConfigurationBgpPeeringAddress",
  "csharp"
);

@@clientName(
  Microsoft.Network.GatewayCustomBgpIpAddressIpConfiguration,
  "GatewayCustomBgpIPAddressIPConfiguration",
  "csharp"
);

@@clientName(Microsoft.Network.IpsecPolicy, "IPsecPolicy", "csharp");

@@clientName(
  Microsoft.Network.VpnGatewayIpConfiguration,
  "VpnGatewayIPConfiguration",
  "csharp"
);

@@clientName(
  Microsoft.Network.VirtualNetworkApplianceIpConfiguration,
  "VirtualNetworkApplianceIPConfiguration",
  "csharp"
);

@@clientName(Microsoft.Network.UsageUnit, "NetworkUsageUnit", "csharp");

@@clientName(Microsoft.Network.UsageName, "NetworkUsageName", "csharp");

@@clientName(Microsoft.Network.QosIpRange, "QosIPRange", "csharp");

@@clientName(Microsoft.Network.BGPCommunity, "BgpCommunity", "csharp");

@@clientName(
  Microsoft.Network.ConnectionSharedKeyResult,
  "VpnLinkConnectionSharedKey",
  "csharp"
);

@@clientName(
  Microsoft.Network.SharedKeyProperties,
  "VpnLinkConnectionSharedKeyProperties",
  "csharp"
);

@@clientName(
  Microsoft.Network.ApplicationGatewayTierTypes,
  "ApplicationGatewayTierType",
  "csharp"
);

@@clientName(
  Microsoft.Network.ApplicationGatewayWafRuleStateTypes,
  "ApplicationGatewayWafRuleStateType",
  "csharp"
);

@@clientName(
  Microsoft.Network.ApplicationGatewayWafRuleActionTypes,
  "ApplicationGatewayWafRuleActionType",
  "csharp"
);

@@clientName(
  Microsoft.Network.ApplicationGatewayWafRuleSensitivityTypes,
  "ApplicationGatewayWafRuleSensitivityType",
  "csharp"
);

@@clientName(
  Microsoft.Network.ApplicationGatewayRuleSetStatusOptions,
  "ApplicationGatewayRuleSetStatusOption",
  "csharp"
);

@@clientName(
  Microsoft.Network.ApplicationGatewayClientRevocationOptions,
  "ApplicationGatewayClientRevocationOption",
  "csharp"
);

@@clientName(
  Microsoft.Network.ApplicationGatewayClientAuthVerificationModes,
  "ApplicationGatewayClientAuthVerificationMode",
  "csharp"
);

@@clientName(Microsoft.Network.IPRule, "BastionHostIPRule", "csharp");

@@clientName(
  Microsoft.Network.ExplicitProxy,
  "FirewallPolicyExplicitProxy",
  "csharp"
);

@@clientName(
  Microsoft.Network.IntentContent,
  "AnalysisRunIntentContent",
  "csharp"
);

@@clientName(
  Microsoft.Network.NspProvisioningState,
  "NetworkSecurityPerimeterProvisioningState",
  "csharp"
);

@@clientName(
  Microsoft.Network.NspLinkProvisioningState,
  "NetworkSecurityPerimeterLinkProvisioningState",
  "csharp"
);

@@clientName(
  Microsoft.Network.NspLinkStatus,
  "NetworkSecurityPerimeterLinkStatus",
  "csharp"
);

@@clientName(
  Microsoft.Network.NspCreateMode,
  "NetworkSecurityPerimeterCreateMode",
  "csharp"
);

@@clientName(
  Microsoft.Network.HttpHeader,
  "NetworkWatcherHttpHeader",
  "csharp"
);

@@clientName(
  Microsoft.Network.PreferredIPVersion,
  "TestEvalPreferredIPVersion",
  "csharp"
);

@@clientName(
  Microsoft.Network.AdminState,
  "ExpressRouteGatewayAdminState",
  "csharp"
);

@@clientName(
  Microsoft.Network.ResiliencyModel,
  "ExpressRouteGatewayResiliencyModel",
  "csharp"
);

@@clientName(Microsoft.Network.Direction, "NetworkTrafficDirection", "csharp");

@@clientName(Microsoft.Network.ActionType, "RuleMatchActionType", "csharp");

@@clientName(
  Microsoft.Network.SensitivityType,
  "ManagedRuleSensitivityType",
  "csharp"
);

@@clientName(
  Microsoft.Network.DeleteOptions,
  "IPAddressDeleteOption",
  "csharp"
);

@@clientName(
  Microsoft.Network.ConfigurationType,
  "NetworkConfigurationDeploymentType",
  "csharp"
);

@@clientName(
  Microsoft.Network.DeploymentStatus,
  "NetworkManagerDeploymentState",
  "csharp"
);

@@clientName(Microsoft.Network.UseHubGateway, "HubGatewayUsageFlag", "csharp");

@@clientName(Microsoft.Network.IsGlobal, "GlobalMeshSupportFlag", "csharp");

@@clientName(
  Microsoft.Network.VnetLocalRouteOverrideCriteria,
  "VnetLocalRouteOverrideCriterion",
  "csharp"
);

@@clientName(
  Microsoft.Network.ConnectivityIssue,
  "ConnectivityIssueInfo",
  "csharp"
);

@@clientName(Microsoft.Network.Origin, "IssueOrigin", "csharp");

@@clientName(Microsoft.Network.Severity, "IssueSeverity", "csharp");

@@clientName(Microsoft.Network.IssueType, "ConnectivityIssueType", "csharp");

@@clientName(Microsoft.Network.Hub, "ConnectivityHub", "csharp");

@@clientName(Microsoft.Network.IpType, "IpamIPType", "csharp");

@@clientName(Microsoft.Network.IPTraffic, "NetworkVerifierIPTraffic", "csharp");

@@clientName(
  Microsoft.Network.PrivateEndpointVNetPolicies,
  "PrivateEndpointVnetPolicy",
  "csharp"
);

@@clientName(
  Microsoft.Network.AzureFirewallApplicationRuleCollection,
  "AzureFirewallApplicationRuleCollectionData",
  "csharp"
);

@@clientName(
  Microsoft.Network.AzureFirewallNatRuleCollection,
  "AzureFirewallNatRuleCollectionData",
  "csharp"
);

@@clientName(
  Microsoft.Network.AzureFirewallNetworkRuleCollection,
  "AzureFirewallNetworkRuleCollectionData",
  "csharp"
);

@@clientName(
  Microsoft.Network.FirewallPolicyRuleCollection,
  "FirewallPolicyRuleCollectionInfo",
  "csharp"
);

@@clientName(
  Microsoft.Network.Resource,
  "NetworkTrackedResourceData",
  "csharp"
);

@@clientName(Microsoft.Network.SubResource, "NetworkSubResource", "csharp");
@@alternateType(
  Microsoft.Network.TrackedResourceWithSettableIdOptionalLocation,
  Microsoft.Network.Resource,
  "csharp"
);

@@clientName(Microsoft.Network.Resource.type, "ResourceType", "csharp");
@@clientName(Microsoft.Network.ChildResource.type, "ResourceType", "csharp");
@@alternateType(
  Microsoft.Network.ChildResource.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(Microsoft.Network.ProxyResource.type, "ResourceType", "csharp");
@@alternateType(
  Microsoft.Network.ProxyResource.type,
  Azure.Core.armResourceType,
  "csharp"
);

@@clientName(Microsoft.Network.SubResourceModel.type, "ResourceType", "csharp");

@@clientName(
  Microsoft.Network.SubResourceModel,
  "NetworkResourceData",
  "csharp"
);

@@clientName(
  Microsoft.Network.WritableResource,
  "NetworkWritableResourceData",
  "csharp"
);

@@clientName(Microsoft.Network.WritableResource.type, "ResourceType", "csharp");

@@clientName(
  Microsoft.Network.EndpointServiceResult.type,
  "ResourceType",
  "csharp"
);

@@clientName(
  Microsoft.Network.InboundNatPoolPropertiesFormat,
  "LoadBalancerInboundNatPoolProperties",
  "csharp"
);

@@alternateType(Microsoft.Network.Resource.id, armResourceIdentifier, "csharp");

@@alternateType(
  Microsoft.Network.SubResource.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.WritableResource.type,
  Azure.Core.armResourceType,
  "csharp"
);

/** Properties of Inbound NAT pool. */
@clientName("LoadBalancerInboundNatPoolProperties", "csharp")
model LoadBalancerInboundNatPoolPropertiesWithAdditionalProperties {
  ...Microsoft.Network.InboundNatPoolPropertiesFormat;
  ...Record<unknown>;
}

@@alternateType(
  Microsoft.Network.InboundNatPoolPropertiesFormat,
  LoadBalancerInboundNatPoolPropertiesWithAdditionalProperties,
  "csharp"
);

@@alternateType(
  Microsoft.Network.EndpointServiceResult.type,
  Azure.Core.armResourceType,
  "csharp"
);

@@alternateType(
  Microsoft.Network.WritableResource.type,
  Azure.Core.armResourceType,
  "csharp"
);

// These subresources declare their own metadata rather than inheriting Resource.type.
@@clientName(
  Microsoft.Network.ApplicationGatewayPrivateLinkResource.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayPrivateLinkResource.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendAddressPool.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayBackendAddressPool.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayIPConfiguration.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayIPConfiguration.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(Microsoft.Network.InboundNatPool.type, "ResourceType", "csharp");
@@alternateType(
  Microsoft.Network.InboundNatPool.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.IPConfigurationProfile.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.IPConfigurationProfile.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.PrivateLinkServiceConnection.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.PrivateLinkServiceConnection.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.PrivateLinkServiceIpConfiguration.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.PrivateLinkServiceIpConfiguration.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ResourceNavigationLink.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ResourceNavigationLink.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ServiceAssociationLink.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ServiceAssociationLink.type,
  Azure.Core.armResourceType,
  "csharp"
);

@@clientName(
  Microsoft.Network.ApplicationGatewayAdvancedRoutingConditionSet.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayAdvancedRoutingConditionSet.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayAdvancedRoutingMap.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayAdvancedRoutingMap.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayAdvancedRoutingRule.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayAdvancedRoutingRule.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayAuthenticationCertificate.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayAuthenticationCertificate.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendHttpSettings.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayBackendHttpSettings.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendSettings.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayBackendSettings.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayFrontendIPConfiguration.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayFrontendIPConfiguration.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayFrontendPort.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayFrontendPort.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayHttpListener.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayHttpListener.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayListener.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayListener.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayLoadDistributionPolicy.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayLoadDistributionPolicy.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayLoadDistributionTarget.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayLoadDistributionTarget.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayPathRule.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayPathRule.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayPrivateLinkConfiguration.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayPrivateLinkConfiguration.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayPrivateLinkIpConfiguration.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayPrivateLinkIpConfiguration.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayProbe.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayProbe.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayRedirectConfiguration.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayRedirectConfiguration.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayRequestRoutingRule.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayRequestRoutingRule.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayRoutingRule.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayRoutingRule.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslCertificate.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewaySslCertificate.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaySslProfile.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewaySslProfile.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayTrustedClientCertificate.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayTrustedClientCertificate.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayTrustedRootCertificate.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayTrustedRootCertificate.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayUrlPathMap.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayUrlPathMap.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.AzureFirewallIPConfiguration.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.AzureFirewallIPConfiguration.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.BastionHostIPConfiguration.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.BastionHostIPConfiguration.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ContainerNetworkInterface.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ContainerNetworkInterface.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ContainerNetworkInterfaceConfiguration.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ContainerNetworkInterfaceConfiguration.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.DdosDetectionRule.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.DdosDetectionRule.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteLagLink.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteLagLink.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.ExpressRouteLagMember.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteLagMember.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkApplianceIpConfiguration.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkApplianceIpConfiguration.type,
  Azure.Core.armResourceType,
  "csharp"
);

// Keep numeric wire storage distinct from the released C# string property.
@@clientName(
  Microsoft.Network.VirtualNetworkAppliancePropertiesFormat.bandwidthInGbps,
  "BandwidthGbps",
  "csharp"
);

// Keep numeric rule identifiers distinct from the released C# string collection.
@@clientName(
  Microsoft.Network.ManagedRuleSetRuleGroup.rules,
  "ruleIds",
  "csharp"
);

// Preserve the strong types shared by the released management and provisioning APIs.
@@alternateType(
  Microsoft.Network.ApplicationGatewayCustomError.customErrorPageUrl,
  url,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayProbeHealthResponseMatch.body,
  unknown,
  "csharp"
);
@@alternateType(
  Microsoft.Network.AzureFirewallIpGroups.id,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  Microsoft.Network.BackendAddressPoolPropertiesFormat.location,
  azureLocation,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ConnectionMonitorDestination.resourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ConnectionMonitorEndpoint.resourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ConnectionMonitorEndpoint.subscriptionId,
  uuid,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ConnectionMonitorSource.resourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  Microsoft.Network.Hub.resourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  Microsoft.Network.Hub.resourceType,
  Azure.Core.armResourceType,
  "csharp"
);
@@alternateType(Microsoft.Network.CrossTenantScopes.tenantId, uuid, "csharp");
@@alternateType(
  Microsoft.Network.NetworkManagerSecurityGroupItem.networkGroupId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  Microsoft.Network.PerimeterBasedAccessRule.location,
  azureLocation,
  "csharp"
);
@@alternateType(
  Microsoft.Network.PerimeterBasedAccessRule.perimeterGuid,
  uuid,
  "csharp"
);
@@alternateType(
  Microsoft.Network.NetworkVirtualAppliancePropertiesFormat.privateIpAddress,
  ipV4Address,
  "csharp"
);
@@alternateType(
  Microsoft.Network.PacketCaptureStorageLocation.storageId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  Microsoft.Network.PrivateEndpointIPConfigurationProperties.privateIPAddress,
  ipV4Address,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ResourceNavigationLinkFormat.linkedResourceType,
  Azure.Core.armResourceType,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ServiceAssociationLinkPropertiesFormat.linkedResourceType,
  Azure.Core.armResourceType,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ServiceAssociationLinkPropertiesFormat.locations,
  azureLocation[],
  "csharp"
);
@@alternateType(
  Microsoft.Network.ServiceEndpointPolicyDefinitionPropertiesFormat.serviceResources,
  armResourceIdentifier[],
  "csharp"
);
@@alternateType(
  Microsoft.Network.ServiceEndpointPropertiesFormat.locations,
  azureLocation[],
  "csharp"
);
@@alternateType(
  Microsoft.Network.TrafficAnalyticsConfigurationProperties.workspaceResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VpnGatewayIpConfiguration.id,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  Microsoft.Network.DdosDetectionRule.id,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  Microsoft.Network.DdosMitigationRule.id,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteLagLink.id,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteLagMember.id,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ResourceNavigationLink.id,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VpnServerConfigRadiusServerRootCertificate.publicCertData,
  unknown,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VpnServerConfigVpnClientRootCertificate.publicCertData,
  unknown,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ProxyResource.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ProxyResourceWithReadOnlyID.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ProxyResourceWithSettableId.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ReadOnlySubResourceModel.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.TrackedResourceWithEtag.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.TrackedResourceWithOptionalLocation.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.TrackedResourceWithSettableIdOptionalLocation.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.TrackedResourceWithSettableName.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.WritableResource.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ChildResource.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.EffectiveBaseSecurityAdminRule.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ExpressRouteConnectionId.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ExpressRouteCircuitReference.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ExpressRouteCircuitPeeringId.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualHubId.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.FlowLogPropertiesFormat.targetResourceId,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.FlowLogPropertiesFormat.storageId,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ConnectionMonitorWorkspaceSettings.workspaceResourceId,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.FlowLogInformation.targetResourceId,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.FlowLogProperties.storageId,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.LoadBalancerHealthPerRulePerBackendAddress.networkInterfaceIPConfigurationId,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.PrivateLinkServiceConnectionProperties.privateLinkServiceId,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.PublicIpDdosProtectionStatusResult.publicIpAddressId,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ResourceNavigationLinkFormat.link,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ServiceAssociationLinkPropertiesFormat.link,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.TroubleshootingProperties.storageId,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualNetworkConnectionGatewayReference.id,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.StaticMemberProperties.resourceId,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ScopeConnectionProperties.resourceId,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayPropertiesFormat.vNetExtendedLocationResourceId,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.Network.BgpPeerStatus.connectedDuration,
  duration,
  "csharp"
);

// Keep the C# operation location parameters aligned with the GA AutoRest surface.
// The TypeSpec ARM location parameter is string, but these Network operations shipped as AzureLocation.
@@alternateType(
  Microsoft.Network.AvailableDelegationsOperationGroup.list::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  Microsoft.Network.AvailableResourceGroupDelegationsOperationGroup.list::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  Microsoft.Network.PrivateLinkServicesOperationGroup.listAutoApprovedPrivateLinkServices::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  Microsoft.Network.PrivateLinkServicesOperationGroup.listAutoApprovedPrivateLinkServicesByResourceGroup::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  Microsoft.Network.AvailablePrivateEndpointTypesOperationGroup.list::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  Microsoft.Network.AvailablePrivateEndpointTypesOperationGroup.listByResourceGroup::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  Microsoft.Network.AvailableServiceAliasesOperationGroup.list::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  Microsoft.Network.AvailableServiceAliasesOperationGroup.listByResourceGroup::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  Microsoft.Network.AvailableEndpointServicesOperationGroup.list::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  Microsoft.Network.NetworkSecurityPerimeterAssociableResourceTypesOperationGroup.list::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  Microsoft.Network.NetworkSecurityPerimeterServiceTagsOperationGroup.list::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  Microsoft.Network.UsagesOperationGroup.list::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ServiceTagInformationOperationGroup.list::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);

// Keep both regional WAF manifest paths and the generated resource identifier aligned.
@@alternateType(
  Microsoft.Network.ApplicationGatewayWafDynamicManifestLocationParameter.location,
  Azure.Core.azureLocation,
  "csharp"
);

@@clientName(
  Microsoft.Network.PrivateLinkServicesOperationGroup.listAutoApprovedPrivateLinkServices,
  "GetAutoApprovedPrivateLinkServicesPrivateLinkServices",
  "csharp"
);
@@clientName(
  Microsoft.Network.PrivateLinkServicesOperationGroup.listAutoApprovedPrivateLinkServicesByResourceGroup,
  "GetAutoApprovedPrivateLinkServicesByResourceGroupPrivateLinkServices",
  "csharp"
);

// Preserve the released C# names identifying this metadata as application-gateway-specific.
@@clientName(
  Microsoft.Network.ApplicationGatewaysOperationGroup.listAvailableRequestHeaders,
  "GetAvailableRequestHeadersApplicationGateways",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaysOperationGroup.listAvailableResponseHeaders,
  "GetAvailableResponseHeadersApplicationGateways",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewaysOperationGroup.listAvailableServerVariables,
  "GetAvailableServerVariablesApplicationGateways",
  "csharp"
);

@@alternateType(
  Microsoft.Network.CheckDnsNameAvailability.checkDnsNameAvailability::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);

@@alternateType(
  Microsoft.Network.LoadBalancersOperationGroup.swapPublicIpAddresses::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);

@@alternateType(
  Microsoft.Network.PrivateLinkServicesOperationGroup.checkPrivateLinkServiceVisibility::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);

@@alternateType(
  Microsoft.Network.PrivateLinkServicesOperationGroup.checkPrivateLinkServiceVisibilityByResourceGroup::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);

@@clientName(
  Microsoft.Network.PrivateLinkServicesOperationGroup.checkPrivateLinkServiceVisibilityByResourceGroup,
  "CheckPrivateLinkServiceVisibility",
  "csharp"
);

@@clientName(
  Microsoft.Network.ApplicationGateways.applicationGatewayPrivateLinkResourcesList,
  "GetApplicationGatewayPrivateLinkResources",
  "csharp"
);

@@alternateType(
  Microsoft.Network.ServiceTagsOperationGroup.list::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationSecurityGroupPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.FlowLogPropertiesFormat.targetResourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.LoadBalancerPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.NatGatewayPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.NetworkInterfacePropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.NetworkSecurityGroupPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.PublicIPAddressPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.RouteTablePropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ServiceEndpointPolicyPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualNetworkPeeringPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualNetworkPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualNetworkTapPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.AdminPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.AdminRuleCollectionPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationGatewayEntraJWTValidationConfigPropertiesFormat.tenantId,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationGatewayPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ConnectivityConfigurationProperties.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.CustomIpPrefixPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.DdosCustomPolicyPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.DdosProtectionPlanPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.DefaultAdminPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.DscpConfigurationPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ExpressRoutePortPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.InterconnectGroupPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.LocalNetworkGatewayPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.NetworkGroupProperties.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.NetworkManagerProperties.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.NetworkManagerRoutingConfigurationPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.NetworkProfilePropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.NetworkSecurityPerimeterProperties.perimeterGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.NspLinkProperties.remotePerimeterGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.NspLinkReferenceProperties.remotePerimeterGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.PeerExpressRouteCircuitConnectionPropertiesFormat.authResourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.PublicIPPrefixPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.RoutingRuleCollectionPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.RoutingRulePropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ScopeConnectionProperties.tenantId,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.SecurityAdminConfigurationPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.SecurityUserConfigurationPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.SecurityUserRuleCollectionPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.SecurityUserRulePropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ServiceGatewayPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualNetworkAppliancePropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayConnectionListEntityPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayConnectionPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayPropertiesFormat.resourceGuid,
  uuid,
  "csharp"
);

// BinaryData certificate values in 1.15.0 are raw JSON, not base64-encoded bytes.
// Preserve PEM text and caller-provided JSON strings (azure-sdk-for-net#63346 and #60969).
@@alternateType(
  Microsoft.Network.ApplicationGatewayAuthenticationCertificatePropertiesFormat.data,
  unknown,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationGatewaySslCertificatePropertiesFormat.data,
  unknown,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationGatewaySslCertificatePropertiesFormat.publicCertData,
  unknown,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationGatewayTrustedClientCertificatePropertiesFormat.data,
  unknown,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationGatewayTrustedClientCertificatePropertiesFormat.validatedCertData,
  unknown,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationGatewayTrustedRootCertificatePropertiesFormat.data,
  unknown,
  "csharp"
);

@@alternateType(
  Microsoft.Network.VpnClientRootCertificatePropertiesFormat.publicCertData,
  unknown,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationGatewayRedirectConfigurationPropertiesFormat.targetUrl,
  url,
  "csharp"
);

@@alternateType(
  Microsoft.Network.AuthorizationPropertiesFormat.connectionResourceUri,
  url,
  "csharp"
);

@@alternateType(
  Microsoft.Network.ExpressRoutePortAuthorizationPropertiesFormat.circuitResourceUri,
  url,
  "csharp"
);

@@alternateType(
  Microsoft.Network.LoadBalancer.extendedLocation,
  Azure.ResourceManager.CommonTypes.ExtendedLocation,
  "csharp"
);

@@alternateType(
  Microsoft.Network.NetworkInterface.extendedLocation,
  Azure.ResourceManager.CommonTypes.ExtendedLocation,
  "csharp"
);

@@alternateType(
  Microsoft.Network.PrivateEndpoint.extendedLocation,
  Azure.ResourceManager.CommonTypes.ExtendedLocation,
  "csharp"
);

@@alternateType(
  Microsoft.Network.PrivateLinkService.extendedLocation,
  Azure.ResourceManager.CommonTypes.ExtendedLocation,
  "csharp"
);

@@alternateType(
  Microsoft.Network.PublicIPAddress.extendedLocation,
  Azure.ResourceManager.CommonTypes.ExtendedLocation,
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualNetwork.extendedLocation,
  Azure.ResourceManager.CommonTypes.ExtendedLocation,
  "csharp"
);

@@alternateType(
  Microsoft.Network.AzureFirewall.extendedLocation,
  Azure.ResourceManager.CommonTypes.ExtendedLocation,
  "csharp"
);

@@alternateType(
  Microsoft.Network.CustomIpPrefix.extendedLocation,
  Azure.ResourceManager.CommonTypes.ExtendedLocation,
  "csharp"
);

@@alternateType(
  Microsoft.Network.PublicIPPrefix.extendedLocation,
  Azure.ResourceManager.CommonTypes.ExtendedLocation,
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualNetworkGateway.extendedLocation,
  Azure.ResourceManager.CommonTypes.ExtendedLocation,
  "csharp"
);

// Preserve the old AutoRest-created writable subresource base for C#.
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Back compatibility with the previous Network AutoRest C# hierarchy."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.NetworkInterfaceIPConfiguration,
  Microsoft.Network.WritableResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Back compatibility with the previous Network AutoRest C# hierarchy."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.Route,
  Microsoft.Network.WritableResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Back compatibility with the previous Network AutoRest C# hierarchy."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.SecurityRule,
  Microsoft.Network.WritableResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Back compatibility with the previous Network AutoRest C# hierarchy."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.Subnet,
  Microsoft.Network.WritableResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Back compatibility with the previous Network AutoRest C# hierarchy."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.VirtualNetworkPeering,
  Microsoft.Network.WritableResource,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Back compatibility with the previous Network AutoRest C# hierarchy."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.Delegation,
  Microsoft.Network.WritableResource,
  "csharp"
);

// Preserve WritableSubResource-based collections from the old AutoRest API surface.
@@alternateType(
  Microsoft.Network.BackendAddressPoolPropertiesFormat.inboundNatRules,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.BackendAddressPoolPropertiesFormat.loadBalancingRules,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.BackendAddressPoolPropertiesFormat.outboundRules,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.FrontendIPConfigurationPropertiesFormat.inboundNatPools,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.FrontendIPConfigurationPropertiesFormat.inboundNatRules,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.FrontendIPConfigurationPropertiesFormat.loadBalancingRules,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.FrontendIPConfigurationPropertiesFormat.outboundRules,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.NatGatewayPropertiesFormat.subnets,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.OutboundRulePropertiesFormat.frontendIPConfigurations,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.ProbePropertiesFormat.loadBalancingRules,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationGatewayBackendHttpSettingsPropertiesFormat.authenticationCertificates,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationGatewayBackendHttpSettingsPropertiesFormat.trustedRootCertificates,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationGatewayBackendSettingsPropertiesFormat.trustedRootCertificates,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationGatewayRedirectConfigurationPropertiesFormat.pathRules,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationGatewayRedirectConfigurationPropertiesFormat.requestRoutingRules,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationGatewayRedirectConfigurationPropertiesFormat.urlPathMaps,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.ApplicationGatewaySslProfilePropertiesFormat.trustedClientCertificates,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.ContainerNetworkInterfaceConfigurationPropertiesFormat.containerNetworkInterfaces,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.DdosCustomPolicyPropertiesFormat.publicIPAddresses,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.DdosProtectionPlanPropertiesFormat.publicIPAddresses,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.DdosProtectionPlanPropertiesFormat.virtualNetworks,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.ExpressRoutePortPropertiesFormat.circuits,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.FirewallPolicyPropertiesFormat.childPolicies,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.FirewallPolicyPropertiesFormat.firewalls,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.FirewallPolicyPropertiesFormat.ruleCollectionGroups,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.IpGroupPropertiesFormat.firewallPolicies,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.IpGroupPropertiesFormat.firewalls,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.NetworkVirtualAppliancePropertiesFormat.inboundSecurityRules,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.NetworkVirtualAppliancePropertiesFormat.virtualApplianceConnections,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.NetworkVirtualAppliancePropertiesFormat.virtualApplianceSites,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.NspAccessRuleProperties.subscriptions,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.P2SConnectionConfigurationProperties.configurationPolicyGroupAssociations,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@clientName(
  Microsoft.Network.P2SConnectionConfigurationProperties.configurationPolicyGroupAssociations,
  "ConfigurationPolicyGroups",
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualHubProperties.bgpConnections,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualHubProperties.routeMaps,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayConnectionPropertiesFormat.egressNatRules,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayConnectionPropertiesFormat.ingressNatRules,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayPolicyGroupProperties.vngClientConnectionConfigurations,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualRouterPropertiesFormat.peerings,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualWanProperties.virtualHubs,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.VirtualWanProperties.vpnSites,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.VngClientConnectionConfigurationProperties.virtualNetworkGatewayPolicyGroups,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.VpnGatewayNatRuleProperties.egressVpnSiteLinkConnections,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.VpnGatewayNatRuleProperties.ingressVpnSiteLinkConnections,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.VpnServerConfigurationPolicyGroupProperties.p2SConnectionConfigurations,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.VpnSiteLinkConnectionProperties.egressNatRules,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.VpnSiteLinkConnectionProperties.ingressNatRules,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.WebApplicationFirewallPolicyPropertiesFormat.httpListeners,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@alternateType(
  Microsoft.Network.WebApplicationFirewallPolicyPropertiesFormat.pathBasedRules,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);

@@clientName(Microsoft.Network.Action, "RouteMapAction", "csharp");

@@clientName(Microsoft.Network.Parameter, "RouteMapActionParameter", "csharp");

@@clientName(Microsoft.Network.Action.type, "ActionType", "csharp");

@@clientName(Microsoft.Network.Criterion, "RouteCriterion", "csharp");

@@clientName(Microsoft.Network.NextStep, "RouteMapNextStepBehavior", "csharp");

@@clientName(Microsoft.Network.SlotType, "SwapSlotType", "csharp");

@@clientName(Microsoft.Network.QosDefinition, "DscpQosDefinition", "csharp");

@@clientName(
  Microsoft.Network.AccessRuleDirection,
  "NetworkSecurityPerimeterAccessRuleDirection",
  "csharp"
);

@@clientName(
  Microsoft.Network.PerimeterBasedAccessRule,
  "NetworkSecurityPerimeterBasedAccessRule",
  "csharp"
);

@@clientName(
  Microsoft.Network.AssociationAccessMode,
  "NetworkSecurityPerimeterAssociationAccessMode",
  "csharp"
);

@@clientName(
  Microsoft.Network.DelegationProperties,
  "VirtualApplianceDelegationProperties",
  "csharp"
);

@@clientName(
  Microsoft.Network.ConnectivityHop,
  "ConnectivityHopInfo",
  "csharp"
);

@@clientName(
  Microsoft.Network.ConfigurationGroup,
  "NetworkConfigurationGroup",
  "csharp"
);

@@clientName(
  Microsoft.Network.VirtualNetworkGatewayNatRuleProperties.type,
  "VpnNatRuleType",
  "csharp"
);

@@clientName(
  Microsoft.Network.VpnGatewayNatRuleProperties.type,
  "VpnNatRuleType",
  "csharp"
);

@@clientName(
  Microsoft.Network.IpAllocationPropertiesFormat.type,
  "IPAllocationType",
  "csharp"
);

@@clientName(
  Microsoft.Network.VirtualWanProperties.type,
  "VirtualWanType",
  "csharp"
);

@@clientName(
  Microsoft.Network.VpnServerConfigurationProperties.name,
  "NamePropertiesName",
  "csharp"
);

@@clientName(
  Microsoft.Network.VpnServerConfigurationProperties.etag,
  "PropertiesETag",
  "csharp"
);

@@clientName(
  Microsoft.Network.NetworkVirtualApplianceConnectionProperties.name,
  "NamePropertiesName",
  "csharp"
);

// C# API compatibility: previous GA exposed these ETag fields as Azure.ETag.
@@alternateType(
  Microsoft.Network.NetworkInterfaceIPConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);

@@alternateType(Microsoft.Network.SecurityRule.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.ProxyResource.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.TrackedResourceWithEtag.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteCrossConnectionPeering.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.AzureFirewall.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.BastionHost.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.BgpConnection.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteCircuit.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteCircuitConnection.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.PrivateEndpoint.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.PrivateLinkService.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayNatRule.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VirtualRouterPeering.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.VpnSiteLink.etag, Azure.Core.eTag, "csharp");

// C# management API naming.
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendSettingsPropertiesFormat.enableL4ClientIpPreservation,
  "IsL4ClientIPPreservationEnabled",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayBackendSettingsPropertiesFormat.timeout,
  "TimeoutInSeconds",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayPrivateLinkIpConfigurationProperties.primary,
  "IsPrimary",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayProbePropertiesFormat.interval,
  "IntervalInSeconds",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayProbePropertiesFormat.enableProbeProxyProtocolHeader,
  "IsProbeProxyProtocolHeaderEnabled",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayProbePropertiesFormat.timeout,
  "TimeoutInSeconds",
  "csharp"
);
@@clientName(
  Microsoft.Network.ApplicationGatewayRequestRoutingRulePropertiesFormat.entraJWTValidationConfig,
  "EntraJwtValidationConfig",
  "csharp"
);
@@clientName(
  Microsoft.Network.ConnectionMonitorEndpointFilter.type,
  "FilterType",
  "csharp"
);
@@clientName(
  Microsoft.Network.ConnectionMonitorEndpointFilterItem.type,
  "ItemType",
  "csharp"
);
@@clientName(
  Microsoft.Network.ConnectionMonitorOutput.type,
  "OutputType",
  "csharp"
);
@@clientName(
  Microsoft.Network.ContainerNetworkInterfaceIpConfiguration.type,
  "ContainerNetworkInterfaceIpConfigurationType",
  "csharp"
);
@@clientName(
  Microsoft.Network.GatewayLoadBalancerTunnelInterface.type,
  "InterfaceType",
  "csharp"
);
@@clientName(
  Microsoft.Network.LoadBalancerBackendAddressPropertiesFormat.loadBalancerFrontendIPConfiguration,
  "LoadBalancerFrontendIPConfiguration",
  "csharp"
);
@@clientName(
  Microsoft.Network.PacketCaptureParameters.continuousCapture,
  "IsContinuousCapture",
  "csharp"
);
@@clientName(
  Microsoft.Network.PrivateEndpointIPConfiguration.type,
  "PrivateEndpointIPConfigurationType",
  "csharp"
);
@@clientName(
  Microsoft.Network.RoutingRuleRouteDestination.type,
  "DestinationType",
  "csharp"
);
@@clientName(
  Microsoft.Network.SubnetPropertiesFormat.privateEndpointNetworkPolicies,
  "PrivateEndpointNetworkPolicy",
  "csharp"
);
@@clientName(
  Microsoft.Network.SubnetPropertiesFormat.privateLinkServiceNetworkPolicies,
  "PrivateLinkServiceNetworkPolicy",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualApplianceIPConfigurationProperties.primary,
  "IsPrimary",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkPropertiesFormat.privateEndpointVNetPolicies,
  "PrivateEndpointVnetPolicy",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkEncryption.enabled,
  "IsEnabled",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkPeeringPropertiesFormat.peerCompleteVnets,
  "AreCompleteVnetsPeered",
  "csharp"
);

// C# provisioning API compatibility: retain Azure.ETag for existing ETag properties.
@@alternateType(
  Microsoft.Network.ApplicationGatewayBackendAddressPool.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayIPConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationSecurityGroup.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.BackendAddressPool.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.Delegation.etag, Azure.Core.eTag, "csharp");
@@alternateType(Microsoft.Network.FlowLog.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.FrontendIPConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.IPConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.IPConfigurationProfile.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.InboundNatPool.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.InboundNatRule.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.LoadBalancer.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.LoadBalancingRule.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.NatGateway.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.NetworkInterface.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.NetworkInterfaceTapConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.NetworkSecurityGroup.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.NetworkWatcher.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.OutboundRule.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.PrivateEndpointConnection.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.PrivateEndpointIPConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.PrivateLinkServiceConnection.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.PrivateLinkServiceIpConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.Probe.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.PublicIPAddress.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ResourceNavigationLink.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.Route.etag, Azure.Core.eTag, "csharp");
@@alternateType(Microsoft.Network.RouteTable.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.ServiceAssociationLink.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ServiceEndpointPolicy.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ServiceEndpointPolicyDefinition.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.Subnet.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.VirtualNetwork.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkPeering.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkTap.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGateway.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayAuthenticationCertificate.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayBackendHttpSettings.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayBackendSettings.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayEntraJWTValidationConfig.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayFrontendIPConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayFrontendPort.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayHttpListener.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayListener.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayLoadDistributionPolicy.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayLoadDistributionTarget.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayPathRule.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayPrivateEndpointConnection.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayPrivateLinkConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayPrivateLinkIpConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayProbe.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayRedirectConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayRequestRoutingRule.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayRewriteRuleSet.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayRoutingRule.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewaySslCertificate.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewaySslProfile.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayTrustedClientCertificate.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayTrustedRootCertificate.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ApplicationGatewayUrlPathMap.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.AzureFirewallApplicationRuleCollection.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.AzureFirewallIPConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.AzureFirewallNatRuleCollection.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.AzureFirewallNetworkRuleCollection.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.BastionHostIPConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ChildResource.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ContainerNetworkInterface.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ContainerNetworkInterfaceConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ContainerNetworkInterfaceIpConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.CustomIpPrefix.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.DdosCustomPolicy.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.DdosDetectionRule.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.DdosProtectionPlan.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.DscpConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteCircuitAuthorization.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteCircuitPeering.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteCrossConnection.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteGateway.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRoutePort.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRoutePortAuthorization.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteLagAuthorization.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.DdosMitigationRule.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteLink.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ExpressRouteProviderPort.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.NetworkVirtualApplianceSku.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.PeerExpressRouteCircuitConnection.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VpnSiteLinkConnection.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.FirewallPolicy.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.FirewallPolicyRuleCollectionGroup.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.HubIpConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.HubRouteTable.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.HubVirtualNetworkConnection.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.InboundSecurityRule.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.IpAllocation.etag, Azure.Core.eTag, "csharp");
@@alternateType(Microsoft.Network.IpGroup.etag, Azure.Core.eTag, "csharp");
@@alternateType(Microsoft.Network.IpamPool.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.LocalNetworkGateway.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.NetworkManager.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.NetworkProfile.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.NetworkVirtualAppliance.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.P2SConnectionConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.P2SVpnGateway.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.PacketCaptureResult.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.PrivateDnsZoneGroup.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.PublicIPPrefix.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.RouteFilter.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.RouteFilterRule.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.RouteMap.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.RoutingIntent.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ScopeConnection.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.SecurityPartnerProvider.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.ServiceGateway.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VerifierWorkspace.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VirtualApplianceSite.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.VirtualHub.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.VirtualHubRouteTableV2.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkAppliance.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkApplianceIpConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkGateway.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayConnection.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayIPConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VirtualNetworkGatewayPolicyGroup.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VirtualRouter.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.VirtualWAN.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.VngClientConnectionConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VpnClientRevokedCertificate.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VpnClientRootCertificate.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VpnConnection.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.VpnGateway.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.VpnGatewayNatRule.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VpnServerConfiguration.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.VpnServerConfigurationPolicyGroup.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(Microsoft.Network.VpnSite.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  Microsoft.Network.WebApplicationFirewallCustomRule.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Microsoft.Network.WebApplicationFirewallPolicy.etag,
  Azure.Core.eTag,
  "csharp"
);

// C# naming mitigations for MPG migration hierarchy parity.
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Brownfield C# SDK resource hierarchy compatibility without generated Swagger changes."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.ExpressRouteConnection,
  Microsoft.Network.SubResourceModel,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Brownfield C# SDK resource hierarchy compatibility without generated Swagger changes."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.ExpressRouteCrossConnectionPeering,
  Microsoft.Network.SubResourceModel,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Brownfield C# SDK resource hierarchy compatibility without generated Swagger changes."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.ExpressRouteLink,
  Microsoft.Network.SubResourceModel,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Brownfield C# SDK resource hierarchy compatibility without generated Swagger changes."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.HubVirtualNetworkConnection,
  Microsoft.Network.SubResourceModel,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Brownfield C# SDK resource hierarchy compatibility without generated Swagger changes."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.NetworkVirtualApplianceConnection,
  Microsoft.Network.SubResourceModel,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Brownfield C# SDK resource hierarchy compatibility without generated Swagger changes."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.PrivateDnsZoneGroup,
  Microsoft.Network.SubResourceModel,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Brownfield C# SDK resource hierarchy compatibility without generated Swagger changes."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.RouteFilterRule,
  Microsoft.Network.SubResourceModel,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Brownfield C# SDK resource hierarchy compatibility without generated Swagger changes."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.VirtualHubRouteTableV2,
  Microsoft.Network.SubResourceModel,
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Brownfield C# SDK resource hierarchy compatibility without generated Swagger changes."
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  Microsoft.Network.VpnConnection,
  Microsoft.Network.SubResourceModel,
  "csharp"
);

@@clientLocation(
  Microsoft.Network.VmssNetworkInterfacesOperationGroup.listVirtualMachineScaleSetNetworkInterfaces,
  "VirtualMachineScaleSetNetwork",
  "csharp"
);

@@clientLocation(
  Microsoft.Network.VmssNetworkInterfaces.listVirtualMachineScaleSetVMNetworkInterfaces,
  "VirtualMachineScaleSetNetworkInterfaces",
  "csharp"
);

@@clientLocation(
  Microsoft.Network.VmssNetworkInterfaces.getVirtualMachineScaleSetNetworkInterface,
  "VirtualMachineScaleSetNetworkInterfaces",
  "csharp"
);

@@clientName(
  Microsoft.Network.VmssNetworkInterfaceIPConfigurations,
  "VirtualMachineScaleSetNetworkInterfaceIPConfigurations",
  "csharp"
);

@@clientName(
  Microsoft.Network.VmssPublicIPAddresses,
  "VirtualMachineScaleSetNetworkInterfaceIPConfigurationPublicIPAddresses",
  "csharp"
);

@@clientLocation(P2SVpnGateways.reset, "P2sVpnGateways", "csharp");

@@clientName(
  Microsoft.Network.PrivateEndpoints.privateDnsZoneGroupsDelete,
  "DeletePrivateDnsZoneGroup",
  "csharp"
);

@@clientName(
  Microsoft.Network.PrivateEndpoints.privateDnsZoneGroupsGet,
  "GetPrivateDnsZoneGroup",
  "csharp"
);

@@clientName(
  Microsoft.Network.PrivateEndpoints.privateDnsZoneGroupsCreateOrUpdate,
  "CreateOrUpdatePrivateDnsZoneGroup",
  "csharp"
);

@@clientName(
  Microsoft.Network.PrivateEndpoints.privateDnsZoneGroupsList,
  "GetPrivateDnsZoneGroups",
  "csharp"
);

@@clientName(
  RouteFilters.routeFilterRulesDelete,
  "DeleteRouteFilterRule",
  "csharp"
);

@@clientName(RouteFilters.routeFilterRulesGet, "GetRouteFilterRule", "csharp");

@@clientName(
  RouteFilters.routeFilterRulesCreateOrUpdate,
  "CreateOrUpdateRouteFilterRule",
  "csharp"
);

@@clientName(RouteFilters.listByRouteFilter, "GetRouteFilterRules", "csharp");

@@clientName(
  NetworkVirtualApplianceConnections.networkVirtualApplianceConnectionsDelete,
  "DeleteNetworkVirtualApplianceConnection",
  "csharp"
);

@@clientName(
  NetworkVirtualApplianceConnections.networkVirtualApplianceConnectionsGet,
  "GetNetworkVirtualApplianceConnection",
  "csharp"
);

@@clientName(
  NetworkVirtualApplianceConnections.networkVirtualApplianceConnectionsCreateOrUpdate,
  "CreateOrUpdateNetworkVirtualApplianceConnection",
  "csharp"
);

@@clientName(
  NetworkVirtualApplianceConnections.networkVirtualApplianceConnectionsList,
  "GetNetworkVirtualApplianceConnections",
  "csharp"
);

@@clientName(
  VirtualHubs.hubVirtualNetworkConnectionsDelete,
  "DeleteHubVirtualNetworkConnection",
  "csharp"
);

@@clientName(
  VirtualHubs.hubVirtualNetworkConnectionsGet,
  "GetHubVirtualNetworkConnection",
  "csharp"
);

@@clientName(
  VirtualHubs.hubVirtualNetworkConnectionsCreateOrUpdate,
  "CreateOrUpdateHubVirtualNetworkConnection",
  "csharp"
);

@@clientName(
  VirtualHubs.hubVirtualNetworkConnectionsList,
  "GetHubVirtualNetworkConnections",
  "csharp"
);

@@clientName(
  VirtualHubs.virtualHubRouteTableV2sDelete,
  "DeleteVirtualHubRouteTableV2",
  "csharp"
);

@@clientName(
  VirtualHubs.virtualHubRouteTableV2sGet,
  "GetVirtualHubRouteTableV2",
  "csharp"
);

@@clientName(
  VirtualHubs.virtualHubRouteTableV2sCreateOrUpdate,
  "CreateOrUpdateVirtualHubRouteTableV2",
  "csharp"
);

@@clientName(
  VirtualHubs.virtualHubRouteTableV2sList,
  "GetVirtualHubRouteTableV2s",
  "csharp"
);

@@clientName(
  ExpressRouteGateways.expressRouteConnectionsDelete,
  "DeleteExpressRouteConnection",
  "csharp"
);

@@clientName(
  ExpressRouteGateways.expressRouteConnectionsGet,
  "GetExpressRouteConnection",
  "csharp"
);

@@clientName(
  ExpressRouteGateways.expressRouteConnectionsCreateOrUpdate,
  "CreateOrUpdateExpressRouteConnection",
  "csharp"
);

@@clientName(ExpressRouteGateways.list, "GetExpressRouteConnections", "csharp");

@@clientName(
  Microsoft.Network.ConnectionMonitor,
  "ConnectionMonitorCreateOrUpdateContent",
  "csharp"
);

@@alternateType(
  Microsoft.Network.ConnectionMonitor.location,
  Azure.Core.azureLocation,
  "csharp"
);

@@clientName(
  Microsoft.Network.ConnectionMonitorResult,
  "ConnectionMonitor",
  "csharp"
);

@@clientName(
  Microsoft.Network.PacketCapture,
  "PacketCaptureCreateOrUpdateContent",
  "csharp"
);

@@clientName(Microsoft.Network.PacketCaptureResult, "PacketCapture", "csharp");

@@clientName(Microsoft.Network.AdminRuleCollection, "AdminRuleGroup", "csharp");

@@clientName(
  Microsoft.Network.ActiveConnectivityConfiguration.commitTime,
  "CommittedOn",
  "csharp"
);
@@clientName(
  Microsoft.Network.AzureFirewallPacketCaptureFlags.type,
  "FlagsType",
  "csharp"
);

@@clientName(
  Microsoft.Network.ConnectivityHop.type,
  "ConnectivityHopType",
  "csharp"
);
@@clientName(
  Microsoft.Network.ConnectivityIssue.type,
  "ConnectivityIssueType",
  "csharp"
);
@@clientName(Microsoft.Network.ConnectivityIssue.context, "Contexts", "csharp");

// Normalize the C# acronym; ConnectivityContent customizes the flattened property name.
@@clientName(
  Microsoft.Network.ProtocolConfiguration.HTTPConfiguration,
  "HttpConfiguration",
  "csharp"
);

@@clientName(
  Microsoft.Network.ApplicationGatewayWafDynamicManifestResult,
  "ApplicationGatewayWafDynamicManifest",
  "csharp"
);

@@clientName(Microsoft.Network.SwapResource, "CloudServiceSwap", "csharp");

@@clientName(
  Microsoft.Network.StaticMember,
  "NetworkGroupStaticMember",
  "csharp"
);

@@clientName(
  Microsoft.Network.RoutingRuleCollection,
  "NetworkManagerRoutingRules",
  "csharp"
);

@@clientName(
  Microsoft.Network.RoutingRule,
  "NetworkManagerRoutingRule",
  "csharp"
);

@@clientName(
  Microsoft.Network.SecurityUserConfiguration,
  "NetworkManagerSecurityUserConfiguration",
  "csharp"
);

@@clientName(
  Microsoft.Network.SecurityUserRuleCollection,
  "NetworkManagerSecurityUserRules",
  "csharp"
);

@@clientName(
  Microsoft.Network.SecurityUserRule,
  "NetworkManagerSecurityUserRule",
  "csharp"
);

@@clientName(
  Microsoft.Network.PrivateEndpointConnection,
  "NetworkPrivateEndpointConnection",
  "csharp"
);

@@clientName(
  Microsoft.Network.NspAssociation,
  "NetworkSecurityPerimeterAssociation",
  "csharp"
);

@@clientName(
  Microsoft.Network.NspLinkReference,
  "NetworkSecurityPerimeterLinkReference",
  "csharp"
);

@@clientName(
  Microsoft.Network.NspLink,
  "NetworkSecurityPerimeterLink",
  "csharp"
);

@@clientName(
  Microsoft.Network.NspLoggingConfiguration,
  "NetworkSecurityPerimeterLoggingConfiguration",
  "csharp"
);

@@clientName(
  Microsoft.Network.NspProfile,
  "NetworkSecurityPerimeterProfile",
  "csharp"
);

@@clientName(
  Microsoft.Network.NspAccessRule,
  "NetworkSecurityPerimeterAccessRule",
  "csharp"
);

@@clientName(
  Microsoft.Network.VerifierWorkspace,
  "NetworkVerifierWorkspace",
  "csharp"
);

@@clientName(
  Microsoft.Network.SignaturesOverrides,
  "PolicySignaturesOverridesForIdps",
  "csharp"
);

@@clientName(
  Microsoft.Network.ConnectionSharedKeyResult,
  "VpnLinkConnectionSharedKey",
  "csharp"
);

@@clientName(
  Microsoft.Network.ManagementGroupNetworkManagerConnections,
  "ManagementGroupNetworkManagerConnections",
  "csharp"
);

@@clientName(
  Microsoft.Network.ScrubbingRuleEntryMatchOperator.Equals,
  "EqualsValue",
  "csharp"
);

@@clientName(
  Microsoft.Network.ExceptionEntrySelectorMatchOperator.Equals,
  "EqualsValue",
  "csharp"
);

@@clientName(
  Microsoft.Network.ExceptionEntryValueMatchOperator.Equals,
  "EqualsValue",
  "csharp"
);

@@clientName(
  Microsoft.Network.RouteMapMatchCondition.Equals,
  "EqualsValue",
  "csharp"
);

@@clientName(
  Microsoft.Network.OwaspCrsExclusionEntrySelectorMatchOperator.Equals,
  "EqualsValue",
  "csharp"
);

// The released model exposes ResourceId, not a second facade over Id.
@@clientName(
  Microsoft.Network.EffectiveBaseSecurityAdminRule.id,
  "ResourceId",
  "csharp"
);

// Restore released native reference storage and names instead of disconnected facades.
@@alternateType(
  Microsoft.Network.VirtualNetworkPropertiesFormat.ipAllocations,
  Azure.ResourceManager.Models.WritableSubResource[],
  "csharp"
);
@@alternateType(
  Microsoft.Network.WebApplicationFirewallPolicyPropertiesFormat.applicationGatewayForContainers,
  Azure.ResourceManager.Models.SubResource[],
  "csharp"
);
@@alternateType(
  Microsoft.Network.VirtualHubRouteTableV2.etag,
  Azure.Core.eTag,
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGatewayPropertiesFormat.activeActive,
  "IsActive",
  "csharp"
);

// Preserve Routes through the generator's automatic single-property flattening.
@@clientName(
  Microsoft.Network.VirtualHubProperties.routeTable,
  "Route",
  "csharp"
);

// Restore the released operation names on the existing service actions.
@@clientName(
  Microsoft.Network.VirtualHubs.getEffectiveVirtualHubRoutes,
  "GetVirtualHubEffectiveRoutes",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualHubs.getInboundRoutes,
  "GetVirtualHubInboundRoutes",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualHubs.getOutboundRoutes,
  "GetVirtualHubOutboundRoutes",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGateways.generatevpnclientpackage,
  "GenerateVpnClientPackage",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualWans.download,
  "DownloadVpnSitesConfiguration",
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualWans.generatevirtualwanvpnserverconfigurationvpnprofile,
  "GenerateVirtualWanVpnServerConfigurationVpnProfile",
  "csharp"
);
@@clientLocation(
  Microsoft.Network.VirtualWans.generatevirtualwanvpnserverconfigurationvpnprofile,
  Microsoft.Network.VirtualWans,
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualWans.vpnServerConfigurationsAssociatedWithVirtualWanList,
  "GetVpnServerConfigurationsAssociatedWithVirtualWan",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnSiteLinkConnections.getIkeSas,
  "GetIkeSasVpnLinkConnection",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnSiteLinkConnections.resetConnection,
  "ResetConnectionVpnLinkConnection",
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# pageable Radius secret contract on the existing gateway action."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  Microsoft.Network.VirtualNetworkGateways.listRadiusSecrets,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# pageable Radius secret contract on the existing VPN server configuration action."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  Microsoft.Network.VpnServerConfigurations.listRadiusSecrets,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# pageable effective-connectivity query on the existing service operation."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  Microsoft.Network.EffectiveConfigurations.listNetworkManagerEffectiveConnectivityConfigurations,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# pageable security-admin-rule query on the existing service operation."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  Microsoft.Network.EffectiveConfigurations.listNetworkManagerEffectiveSecurityAdminRules,
  "csharp"
);
@@clientLocation(
  Microsoft.Network.EffectiveConfigurations.listNetworkManagerEffectiveConnectivityConfigurations,
  Microsoft.Network.VirtualNetworks,
  "csharp"
);
@@clientLocation(
  Microsoft.Network.EffectiveConfigurations.listNetworkManagerEffectiveSecurityAdminRules,
  Microsoft.Network.VirtualNetworks,
  "csharp"
);
@@clientName(
  Microsoft.Network.VirtualNetworkGateways.listRadiusSecrets,
  "GetRadiusSecrets",
  "csharp"
);
@@clientName(
  Microsoft.Network.VpnServerConfigurations.listRadiusSecrets,
  "GetRadiusSecrets",
  "csharp"
);
@@clientName(
  Microsoft.Network.EffectiveConfigurations.listNetworkManagerEffectiveConnectivityConfigurations,
  "GetNetworkManagerEffectiveConnectivityConfigurations",
  "csharp"
);
@@clientName(
  Microsoft.Network.EffectiveConfigurations.listNetworkManagerEffectiveSecurityAdminRules,
  "GetNetworkManagerEffectiveSecurityAdminRules",
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# pageable resource-navigation link contract on the existing subnet operation."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  Microsoft.Network.Subnets.resourceNavigationLinksList,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# pageable service-association link contract on the existing subnet operation."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  Microsoft.Network.Subnets.serviceAssociationLinksList,
  "csharp"
);

@@clientLocation(
  Microsoft.Network.Subnets.resourceNavigationLinksList,
  Microsoft.Network.Subnets,
  "csharp"
);
@@clientLocation(
  Microsoft.Network.Subnets.serviceAssociationLinksList,
  Microsoft.Network.Subnets,
  "csharp"
);

@@clientName(
  Microsoft.Network.Subnets.resourceNavigationLinksList,
  "GetResourceNavigationLinks",
  "csharp"
);

@@clientName(
  Microsoft.Network.Subnets.serviceAssociationLinksList,
  "GetServiceAssociationLinks",
  "csharp"
);

@@clientName(
  Microsoft.Network.AvailableDelegationsOperationGroup.list,
  "GetAvailableDelegations",
  "csharp"
);

@@clientName(
  Microsoft.Network.AvailableResourceGroupDelegationsOperationGroup.list,
  "GetAvailableResourceGroupDelegations",
  "csharp"
);

@@clientName(
  Microsoft.Network.AvailableServiceAliasesOperationGroup.list,
  "GetAvailableServiceAliases",
  "csharp"
);

@@clientName(
  Microsoft.Network.AvailableServiceAliasesOperationGroup.listByResourceGroup,
  "GetAvailableServiceAliasesByResourceGroup",
  "csharp"
);

@@clientName(
  Microsoft.Network.AvailablePrivateEndpointTypesOperationGroup.list,
  "GetAvailablePrivateEndpointTypes",
  "csharp"
);

@@clientName(
  Microsoft.Network.AvailablePrivateEndpointTypesOperationGroup.listByResourceGroup,
  "GetAvailablePrivateEndpointTypesByResourceGroup",
  "csharp"
);

@@clientName(
  Microsoft.Network.ExpressRouteProviderPorts.list,
  "GetExpressRouteProviderPorts",
  "csharp"
);

@@clientName(
  Microsoft.Network.AzureFirewallFqdnTagsOperationGroup.listAll,
  "GetAzureFirewallFqdnTags",
  "csharp"
);

@@clientName(
  Microsoft.Network.AvailableEndpointServicesOperationGroup.list,
  "GetAvailableEndpointServices",
  "csharp"
);

@@clientName(
  Microsoft.Network.ExpressRouteServiceProvidersOperationGroup.list,
  "GetExpressRouteServiceProviders",
  "csharp"
);

@@clientName(
  Microsoft.Network.NetworkSecurityPerimeterAssociableResourceTypesOperationGroup.list,
  "GetNetworkSecurityPerimeterAssociableResourceTypes",
  "csharp"
);

@@clientName(
  Microsoft.Network.NetworkSecurityPerimeterServiceTagsOperationGroup.list,
  "GetNetworkSecurityPerimeterServiceTags",
  "csharp"
);

@@clientName(
  Microsoft.Network.BgpServiceCommunitiesOperationGroup.list,
  "GetBgpServiceCommunities",
  "csharp"
);

@@clientName(
  Microsoft.Network.ServiceTagsOperationGroup.list,
  "GetServiceTag",
  "csharp"
);

@@clientName(
  Microsoft.Network.ServiceTagInformationOperationGroup.list,
  "GetAllServiceTagInformation",
  "csharp"
);

@@clientName(
  Microsoft.Network.UsagesOperationGroup.list,
  "GetUsages",
  "csharp"
);

@@clientName(
  Microsoft.Network.ConnectionSharedKeyResults.getDefaultSharedKey,
  "GetSharedKey",
  "csharp"
);

@@clientName(
  Microsoft.Network.ConnectionSharedKeyResults.listDefaultSharedKey,
  "GetDefaultSharedKey",
  "csharp"
);

@@clientName(
  Microsoft.Network.PolicySettings.captchaCookieExpirationInMins,
  "captchaCookieExpirationInMinsRemoved",
  "java"
);

@@clientName(
  Microsoft.Network.PolicySettings.captchaExpirationInMins,
  "captchaCookieExpirationInMins",
  "java"
);

@@clientName(
  HubVirtualNetworkConnectionProperties.enableOnlyIPv6Peering,
  "enableOnlyIpv6Peering",
  "python"
);

@@clientName(
  Microsoft.Network.BgpConnections.listAdvertisedRoutes,
  "GetVirtualHubBgpConnectionAdvertisedRoutes",
  "csharp"
);

@@clientName(
  Microsoft.Network.BgpConnections.listLearnedRoutes,
  "GetVirtualHubBgpConnectionLearnedRoutes",
  "csharp"
);

@@clientName(Nat64Capability, "NAT64Capability", "go");

// Preserve the released C# Network Manager action names and pageable value-array contracts.
@@clientName(NetworkManagers.post, "PostNetworkManagerCommit", "csharp");

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# pageable active connectivity configuration listing."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  NetworkManagers.listActiveConnectivityConfigurations,
  "csharp"
);
@@clientName(
  NetworkManagers.listActiveConnectivityConfigurations,
  "GetActiveConnectivityConfigurations",
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# pageable active security admin rule listing."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  NetworkManagers.listActiveSecurityAdminRules,
  "csharp"
);
@@clientName(
  NetworkManagers.listActiveSecurityAdminRules,
  "GetActiveSecurityAdminRules",
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the released C# pageable deployment status listing."
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  NetworkManagers.networkManagerDeploymentStatusList,
  "csharp"
);
@@clientName(
  NetworkManagers.networkManagerDeploymentStatusList,
  "GetNetworkManagerDeploymentStatus",
  "csharp"
);
@@clientName(
  Microsoft.Network.AdminRuleKind,
  "SecurityAdminRuleKind",
  "csharp"
);
@@clientName(
  Microsoft.Network.EffectiveAdminRuleKind,
  "EffectiveSecurityAdminRuleKind",
  "csharp"
);
