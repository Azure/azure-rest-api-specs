import "@azure-tools/typespec-client-generator-core";
import "./main.tsp";

using Azure.ClientGenerator.Core;
using Azure.ClientGenerator.Core.Legacy;
using Azure.ResourceManager.Foundations;
using Microsoft.ManagedNetworkFabric;

// Go
@@clientName(ControllerType.ciscoAci, "CiscoACI", "go");
@@clientName(NetworkFabricRefreshDeviceTypes.ToR, "TOR", "go");

@@clientName(AccessControlList, "NetworkFabricAccessControlList", "csharp");
@@clientName(ExternalNetwork, "NetworkFabricExternalNetwork", "csharp");
@@clientName(InternalNetwork, "NetworkFabricInternalNetwork", "csharp");
@@clientName(InternetGateway, "NetworkFabricInternetGateway", "csharp");
@@clientName(InternetGatewayRule, "NetworkFabricInternetGatewayRule", "csharp");
@@clientName(IpCommunity, "NetworkFabricIPCommunity", "csharp");
@@clientName(IpExtendedCommunity, "NetworkFabricIPExtendedCommunity", "csharp");
@@clientName(IpPrefix, "NetworkFabricIPPrefix", "csharp");
@@clientName(L2IsolationDomain, "NetworkFabricL2IsolationDomain", "csharp");
@@clientName(L3IsolationDomain, "NetworkFabricL3IsolationDomain", "csharp");
@@clientName(NeighborGroup, "NetworkFabricNeighborGroup", "csharp");
@@clientName(NetworkInterface, "NetworkDeviceInterface", "csharp");
@@clientName(RoutePolicy, "NetworkFabricRoutePolicy", "csharp");
@@clientName(AdministrativeState, "NetworkFabricAdministrativeState", "csharp");
@@clientName(BooleanEnumProperty, "NetworkFabricBooleanValue", "csharp");
@@clientName(CommunityActionTypes, "CommunityActionType", "csharp");
@@clientName(ConfigurationState, "NetworkFabricConfigurationState", "csharp");
@@clientName(ConfigurationType, "NetworkFabricConfigurationType", "csharp");
@@clientName(ControllerServices, "NetworkFabricControllerServices", "csharp");
@@clientName(OperationType, "NetworkFabricOperationType", "csharp");
@@clientName(OperationStatus, "NetworkFabricOperationStatus", "csharp");
@@clientName(ValidationType, "NetworkFabricValidationType", "csharp");
@@clientName(ValidationResult, "NetworkFabricValidationResult", "csharp");
@@clientName(ConnectionState, "FabricControllerConnectionState", "csharp");
@@clientName(ConnectivityState, "EdgeConnectorConnectivityState", "csharp");
@@clientName(ManagementPolicy, "NetworkFabricManagementPolicy", "csharp");
@@clientName(
  AuthorizationState,
  "FabricDelegationAuthorizationState",
  "csharp"
);
@@clientName(AttachmentState, "ServicePeerAttachmentState", "csharp");
@@clientName(
  OperationAcknowledged,
  "ServicePeerOperationAcknowledgedResult",
  "csharp"
);
@@clientName(
  RunDiagnosticsRequest,
  "NetworkFabricRunDiagnosticsContent",
  "csharp"
);
@@clientName(
  RunDiagnosticsResponse,
  "NetworkFabricRunDiagnosticsResult",
  "csharp"
);
@@clientName(
  NetworkFabricRunValidationResponseProperties.validationTime,
  "ValidatedOn",
  "csharp"
);
@@clientName(
  NetworkDeviceRunValidationResponseProperties.validationTime,
  "ValidatedOn",
  "csharp"
);
@@clientName(HydrationSource.lastSyncTime, "LastSyncedOn", "csharp");
@@clientName(NetworkOperationalState, "VrfNetworkOperationalState", "csharp");
@@clientName(NetworkBgpConfiguration, "VrfNetworkBgpConfiguration", "csharp");
@@clientName(
  NetworkBgpConfigurationPatch,
  "VrfNetworkBgpConfigurationPatch",
  "csharp"
);
@@clientName(
  NetworkStaticRouteConfiguration,
  "VrfNetworkStaticRouteConfiguration",
  "csharp"
);
@@clientName(
  DiagnosticsOperationType,
  "NetworkFabricDiagnosticsOperationType",
  "csharp"
);
@@clientName(PeeringType, "PublicConnectivityPeeringType", "csharp");
@@clientName(TunnelType, "EdgeConnectorTunnelType", "csharp");
@@clientName(CiscoAciConfig.tenant, "tenantName", "csharp");
@@clientName(CiscoAciConfig.appProfile, "applicationProfileName", "csharp");
@@clientName(PatchCiscoAciConfig.tenant, "tenantName", "csharp");
@@clientName(
  PatchCiscoAciConfig.appProfile,
  "applicationProfileName",
  "csharp"
);
@@clientName(
  MultihopLabeledVpnConfig.remotePeAddress,
  "remotePEAddress",
  "csharp"
);
@@clientName(MultihopLabeledVpnConfig.remotePeAsn, "remotePEAsn", "csharp");
@@clientName(
  MultihopLabeledVpnConfigPatch.remotePeAddress,
  "remotePEAddress",
  "csharp"
);
@@clientName(
  MultihopLabeledVpnConfigPatch.remotePeAsn,
  "remotePEAsn",
  "csharp"
);
@@clientName(UpdateAdministrativeState.force, "isForced", "csharp");
@@clientName(RevokeServicePeerAttachmentRequest.force, "isForced", "csharp");
@@clientName(NetworkBgpConfiguration.bfdEnabled, "isBfdEnabled", "csharp");
@@clientName(NetworkBgpConfigurationPatch.bfdEnabled, "isBfdEnabled", "csharp");
@@clientName(PeeringProperties.bfdEnabled, "isBfdEnabled", "csharp");
@@clientName(PeeringPatchableProperties.bfdEnabled, "isBfdEnabled", "csharp");
@@clientName(ServicePeerProperties.bfdEnabled, "isBfdEnabled", "csharp");
@@clientName(ServicePeerProperties.systemManaged, "isSystemManaged", "csharp");
@@clientName(VlanProperties.systemManaged, "isSystemManaged", "csharp");
@@clientName(NetworkProperties.systemManaged, "isSystemManaged", "csharp");
@@clientName(
  RoutingDomainGrantLimits.managedNatEnabled,
  "isManagedNatEnabled",
  "csharp"
);
@@clientName(
  PatchRoutingDomainGrantLimits.managedNatEnabled,
  "isManagedNatEnabled",
  "csharp"
);
@@clientName(NetworkDefinition.useDhcp, "isDhcpEnabled", "csharp");
@@clientName(PatchNetworkDefinition.useDhcp, "isDhcpEnabled", "csharp");
@@clientName(
  AristaCloudVisionConfig.autoApproveChangeControls,
  "isChangeControlAutoApprovalEnabled",
  "csharp"
);
@@clientName(
  PatchAristaCloudVisionConfig.autoApproveChangeControls,
  "isChangeControlAutoApprovalEnabled",
  "csharp"
);
@@clientName(Vlan, "NetworkFabricVlan", "csharp");
@@clientName(VlanPatch, "NetworkFabricVlanPatch", "csharp");
@@clientName(ControllerKind, "FabricControllerKind", "csharp");
@@clientName(ControllerEndpoint, "FabricControllerEndpoint", "csharp");
@@clientName(ControllerStatus, "FabricControllerStatus", "csharp");
@@clientName(
  FabricProperties.infrastructure,
  "infrastructureConfiguration",
  "csharp"
);
@@clientName(FabricProperties.tenant, "tenantConfiguration", "csharp");
@@clientName(
  FabricPatchableProperties.infrastructure,
  "infrastructureConfiguration",
  "csharp"
);
@@clientName(FabricPatchableProperties.tenant, "tenantConfiguration", "csharp");
@@clientName(Network, "VrfNetwork", "csharp");
@@clientName(NetworkPatch, "VrfNetworkPatch", "csharp");
@@clientName(NetworkProperties, "VrfNetworkProperties", "csharp");
@@clientName(
  NetworkPatchableProperties,
  "VrfNetworkPatchableProperties",
  "csharp"
);
@@clientName(
  NetworkDeviceRunDiagnosticsResponse.properties,
  "diagnostics",
  "csharp"
);
@@clientName(RunDiagnosticsResponse.properties, "diagnostics", "csharp");
@@clientName(ServicePeers.revoke, "revokeAttachment", "csharp");
@@clientName(
  ControllerManagedConfig.credentialSecretRef,
  "credentialSecret",
  "csharp"
);
@@clientName(
  PatchControllerManagedConfig.credentialSecretRef,
  "credentialSecret",
  "csharp"
);
@@clientName(
  RunValidationRequest.metricsConfiguration,
  "metricValidationRules",
  "csharp"
);
@@clientName(
  NetworkFabricRunValidationRequest.deviceFilter,
  "deviceIds",
  "csharp"
);
@@clientName(
  PublicConnectivity,
  "NetworkFabricControllerPublicConnectivity",
  "csharp"
);
@@clientName(RoutePolicyReference.routePolicyResourceId, "Id", "csharp");
@@clientName(ValidationOperator.Equals, "EqualsValue", "csharp");
@@clientName(NetworkDefinition, "FabricInfrastructureNetwork", "csharp");
@@clientName(
  PatchNetworkDefinition,
  "FabricInfrastructureNetworkPatch",
  "csharp"
);
@@clientName(TenantNetworkDefinition, "FabricTenantNetwork", "csharp");
@@clientName(
  PatchTenantNetworkDefinition,
  "FabricTenantNetworkPatch",
  "csharp"
);
@@clientName(Vrf, "NetworkFabricVrfInstance", "csharp");
@@clientName(Peering, "NetworkFabricPeering", "csharp");
@@clientName(PeeringPatch, "NetworkFabricPeeringPatch", "csharp");
@@clientName(PeeringKind, "VrfPeeringKind", "csharp");
@@clientName(StaticRoute, "VrfNetworkStaticRoute", "csharp");
@@clientName(NetworkDefinition.ipv4StartAddr, "IPv4StartAddress", "csharp");
@@clientName(NetworkDefinition.ipv4EndAddr, "IPv4EndAddress", "csharp");
@@clientName(NetworkDefinition.ipv6StartAddr, "IPv6StartAddress", "csharp");
@@clientName(NetworkDefinition.ipv6EndAddr, "IPv6EndAddress", "csharp");
@@clientName(
  PatchNetworkDefinition.ipv4StartAddr,
  "IPv4StartAddress",
  "csharp"
);
@@clientName(PatchNetworkDefinition.ipv4EndAddr, "IPv4EndAddress", "csharp");
@@clientName(
  PatchNetworkDefinition.ipv6StartAddr,
  "IPv6StartAddress",
  "csharp"
);
@@clientName(PatchNetworkDefinition.ipv6EndAddr, "IPv6EndAddress", "csharp");
@@clientName(
  TenantNetworkDefinition.ipv4StartAddr,
  "IPv4StartAddress",
  "csharp"
);
@@clientName(TenantNetworkDefinition.ipv4EndAddr, "IPv4EndAddress", "csharp");
@@clientName(
  TenantNetworkDefinition.ipv6StartAddr,
  "IPv6StartAddress",
  "csharp"
);
@@clientName(TenantNetworkDefinition.ipv6EndAddr, "IPv6EndAddress", "csharp");
@@clientName(
  PatchTenantNetworkDefinition.ipv4StartAddr,
  "IPv4StartAddress",
  "csharp"
);
@@clientName(
  PatchTenantNetworkDefinition.ipv4EndAddr,
  "IPv4EndAddress",
  "csharp"
);
@@clientName(
  PatchTenantNetworkDefinition.ipv6StartAddr,
  "IPv6StartAddress",
  "csharp"
);
@@clientName(
  PatchTenantNetworkDefinition.ipv6EndAddr,
  "IPv6EndAddress",
  "csharp"
);
@@clientName(NetworkPurpose.storageMgmt, "StorageManagement", "csharp");
@@clientName(
  NetworkFabricPublicConnectivity.infraVpnTunnels,
  "InfrastructureVpnTunnels",
  "csharp"
);
@@clientName(
  ConnectivityConfig,
  "EdgeConnectorConnectivityConfiguration",
  "csharp"
);
@@clientName(
  PatchConnectivityConfig,
  "EdgeConnectorConnectivityConfigurationPatch",
  "csharp"
);
@@clientName(
  ControllerManagedConfig,
  "ControllerManagedConfiguration",
  "csharp"
);
@@clientName(CiscoAciConfig, "CiscoAciConfiguration", "csharp");
@@clientName(AciVlanPoolConfig, "AciVlanPoolConfiguration", "csharp");
@@clientName(
  AristaCloudVisionConfig,
  "AristaCloudVisionConfiguration",
  "csharp"
);
@@clientName(
  PatchControllerManagedConfig,
  "ControllerManagedConfigurationPatch",
  "csharp"
);
@@clientName(PatchCiscoAciConfig, "CiscoAciConfigurationPatch", "csharp");
@@clientName(PatchAciVlanPoolConfig, "AciVlanPoolConfigurationPatch", "csharp");
@@clientName(
  PatchAristaCloudVisionConfig,
  "AristaCloudVisionConfigurationPatch",
  "csharp"
);
@@clientName(ProxyConfigEntry, "ProxyConfigurationEntry", "csharp");
@@clientName(TenantProxyConfig, "FabricTenantProxyConfiguration", "csharp");
@@clientName(
  InfrastructureConfig,
  "FabricInfrastructureConfiguration",
  "csharp"
);
@@clientName(TenantConfig, "FabricTenantConfiguration", "csharp");
@@clientName(PatchProxyConfigEntry, "ProxyConfigurationEntryPatch", "csharp");
@@clientName(
  PatchInfrastructureConfig,
  "FabricInfrastructureConfigurationPatch",
  "csharp"
);
@@clientName(
  PatchTenantProxyConfig,
  "FabricTenantProxyConfigurationPatch",
  "csharp"
);
@@clientName(PatchTenantConfig, "FabricTenantConfigurationPatch", "csharp");
@@clientName(
  PatchRoutingDomainGrantLimits,
  "RoutingDomainGrantLimitsPatch",
  "csharp"
);
@@clientName(
  NetworkPlatformManagedConfig,
  "VrfNetworkPlatformManagedConfiguration",
  "csharp"
);
@@clientName(
  NetworkPlatformManagedConfigPatch,
  "VrfNetworkPlatformManagedConfigurationPatch",
  "csharp"
);
@@clientName(
  NetworkUserManagedConfig,
  "VrfNetworkUserManagedConfiguration",
  "csharp"
);
@@clientName(
  NetworkCiscoAciConfig,
  "VrfNetworkCiscoAciConfiguration",
  "csharp"
);
@@clientName(
  NetworkAristaCloudVisionConfig,
  "VrfNetworkAristaCloudVisionConfiguration",
  "csharp"
);
@@clientName(
  NetworkAristaCloudVisionConfigPatch,
  "VrfNetworkAristaCloudVisionConfigurationPatch",
  "csharp"
);
@@clientName(
  PeeringPlatformManagedConfig,
  "PeeringPlatformManagedConfiguration",
  "csharp"
);
@@clientName(
  PeeringPlatformManagedConfigPatch,
  "PeeringPlatformManagedConfigurationPatch",
  "csharp"
);
@@clientName(PeeringCiscoAciConfig, "PeeringCiscoAciConfiguration", "csharp");
@@clientName(
  PeeringAristaCloudVisionConfig,
  "PeeringAristaCloudVisionConfiguration",
  "csharp"
);
@@clientName(
  PeeringAristaCloudVisionConfigPatch,
  "PeeringAristaCloudVisionConfigurationPatch",
  "csharp"
);
@@clientName(VrfToVrfConfig, "VrfToVrfConfiguration", "csharp");
@@clientName(VrfToVrfConfigPatch, "VrfToVrfConfigurationPatch", "csharp");
@@clientName(LabeledVpnConfig, "LabeledVpnConfiguration", "csharp");
@@clientName(
  MultihopLabeledVpnConfig,
  "MultihopLabeledVpnConfiguration",
  "csharp"
);
@@clientName(
  MultihopLabeledVpnConfigPatch,
  "MultihopLabeledVpnConfigurationPatch",
  "csharp"
);
@@clientName(
  ControllerManagedConfig.ciscoAciConfig,
  "CiscoAciConfiguration",
  "csharp"
);
@@clientName(
  ControllerManagedConfig.aristaCloudVisionConfig,
  "AristaCloudVisionConfiguration",
  "csharp"
);
@@clientName(
  PatchControllerManagedConfig.ciscoAciConfig,
  "CiscoAciConfiguration",
  "csharp"
);
@@clientName(
  PatchControllerManagedConfig.aristaCloudVisionConfig,
  "AristaCloudVisionConfiguration",
  "csharp"
);
@@clientName(
  InfrastructureConfig.proxyConfigs,
  "ProxyConfigurations",
  "csharp"
);
@@clientName(
  PatchInfrastructureConfig.proxyConfigs,
  "ProxyConfigurations",
  "csharp"
);
@@clientName(TenantConfig.proxyConfig, "ProxyConfiguration", "csharp");
@@clientName(PatchTenantConfig.proxyConfig, "ProxyConfiguration", "csharp");
@@clientName(
  FabricProperties.controllerManagedConfig,
  "ControllerManagedConfiguration",
  "csharp"
);
@@clientName(
  FabricPatchableProperties.controllerManagedConfig,
  "ControllerManagedConfiguration",
  "csharp"
);
@@clientName(
  NetworkProperties.platformManagedConfig,
  "PlatformManagedConfiguration",
  "csharp"
);
@@clientName(
  NetworkProperties.userManagedConfig,
  "UserManagedConfiguration",
  "csharp"
);
@@clientName(
  NetworkProperties.ciscoAciConfig,
  "CiscoAciConfiguration",
  "csharp"
);
@@clientName(
  NetworkProperties.aristaCloudVisionConfig,
  "AristaCloudVisionConfiguration",
  "csharp"
);
@@clientName(
  NetworkPatchableProperties.platformManagedConfig,
  "PlatformManagedConfiguration",
  "csharp"
);
@@clientName(
  NetworkPatchableProperties.userManagedConfig,
  "UserManagedConfiguration",
  "csharp"
);
@@clientName(
  NetworkPatchableProperties.ciscoAciConfig,
  "CiscoAciConfiguration",
  "csharp"
);
@@clientName(
  NetworkPatchableProperties.aristaCloudVisionConfig,
  "AristaCloudVisionConfiguration",
  "csharp"
);
@@clientName(
  PeeringProperties.platformManagedConfig,
  "PlatformManagedConfiguration",
  "csharp"
);
@@clientName(
  PeeringProperties.ciscoAciConfig,
  "CiscoAciConfiguration",
  "csharp"
);
@@clientName(
  PeeringProperties.aristaCloudVisionConfig,
  "AristaCloudVisionConfiguration",
  "csharp"
);
@@clientName(
  PeeringPatchableProperties.platformManagedConfig,
  "PlatformManagedConfiguration",
  "csharp"
);
@@clientName(
  PeeringPatchableProperties.ciscoAciConfig,
  "CiscoAciConfiguration",
  "csharp"
);
@@clientName(
  PeeringPatchableProperties.aristaCloudVisionConfig,
  "AristaCloudVisionConfiguration",
  "csharp"
);
@@clientName(
  PeeringPlatformManagedConfig.vrfToVrfConfig,
  "VrfToVrfConfiguration",
  "csharp"
);
@@clientName(
  PeeringPlatformManagedConfig.labeledVpnConfig,
  "LabeledVpnConfiguration",
  "csharp"
);
@@clientName(
  PeeringPlatformManagedConfig.multihopLabeledVpnConfig,
  "MultihopLabeledVpnConfiguration",
  "csharp"
);
@@clientName(
  PeeringPlatformManagedConfigPatch.vrfToVrfConfig,
  "VrfToVrfConfiguration",
  "csharp"
);
@@clientName(
  PeeringPlatformManagedConfigPatch.labeledVpnConfig,
  "LabeledVpnConfiguration",
  "csharp"
);
@@clientName(
  PeeringPlatformManagedConfigPatch.multihopLabeledVpnConfig,
  "MultihopLabeledVpnConfiguration",
  "csharp"
);
@@clientName(
  PeeringAristaCloudVisionConfig.vrfToVrfConfig,
  "VrfToVrfConfiguration",
  "csharp"
);
@@clientName(
  PeeringAristaCloudVisionConfig.labeledVpnConfig,
  "LabeledVpnConfiguration",
  "csharp"
);
@@clientName(
  PeeringAristaCloudVisionConfig.multihopLabeledVpnConfig,
  "MultihopLabeledVpnConfiguration",
  "csharp"
);
@@clientName(
  PeeringAristaCloudVisionConfigPatch.vrfToVrfConfig,
  "VrfToVrfConfiguration",
  "csharp"
);
@@clientName(
  PeeringAristaCloudVisionConfigPatch.labeledVpnConfig,
  "LabeledVpnConfiguration",
  "csharp"
);
@@clientName(
  PeeringAristaCloudVisionConfigPatch.multihopLabeledVpnConfig,
  "MultihopLabeledVpnConfiguration",
  "csharp"
);
@@clientName(LastOperationProperties.details, "LastOperationDetails", "csharp");
@@clientName(
  LastOperationProperties.operationType,
  "LastOperationType",
  "csharp"
);
@@clientName(LastOperationProperties.status, "LastOperationStatus", "csharp");
@@clientName(
  LastOperationProperties.startedAt,
  "LastOperationStartedOn",
  "csharp"
);
@@clientName(
  LastOperationProperties.completedAt,
  "LastOperationCompletedOn",
  "csharp"
);
@@clientName(
  LastOperationProperties.resultBlobUrl,
  "LastOperationResultBlobUri",
  "csharp"
);
@@clientName(
  LastOperationProperties.correlationId,
  "LastOperationCorrelationId",
  "csharp"
);

// Preserve the GA .NET LastOperationDetails property while exposing the new fields.
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(AccessControlListProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(ExternalNetworkProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(InternalNetworkProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(InternetGatewayProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(InternetGatewayRuleProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(IpCommunityProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(IpExtendedCommunityProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(IpPrefixProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(L2IsolationDomainProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(L3IsolationDomainProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(NeighborGroupProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(NetworkDeviceProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(NetworkFabricProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(NetworkFabricControllerProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(NetworkInterfaceProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(NetworkMonitorProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(NetworkPacketBrokerProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(NetworkRackProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(NetworkTapProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(NetworkTapRuleProperties.lastOperation, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(
  NetworkToNetworkInterconnectProperties.lastOperation,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Keeps the GA .NET LastOperationDetails property."
@@flattenProperty(RoutePolicyProperties.lastOperation, "csharp");
@@clientName(
  DestinationProperties,
  "NetworkTapDestinationProperties",
  "csharp"
);
@@clientName(
  DestinationPatchProperties,
  "NetworkTapDestinationPatchProperties",
  "csharp"
);
@@clientName(Encapsulation, "IsolationDomainEncapsulationType", "csharp");
@@clientName(Encapsulation.GRE, "Gre", "csharp");
@@clientName(EncapsulationType, "NetworkTapEncapsulationType", "csharp");
@@clientName(Extension, "StaticRouteConfigurationExtension", "csharp");
@@clientName(
  ExternalNetworkPropertiesOptionAProperties,
  "ExternalNetworkOptionAProperties",
  "csharp"
);
@@clientName(FabricSkuType, "NetworkFabricSkuType", "csharp");
@@clientName(GatewayType, "InternetGatewayType", "csharp");
@@clientName(Action, "InternetGatewayRuleAction", "csharp");
@@clientName(IpCommunityRule, "IPCommunityRule", "csharp");
@@clientName(IpExtendedCommunityRule, "IPExtendedCommunityRule", "csharp");
@@clientName(IpPrefixRule, "IPPrefixRule", "csharp");
@@clientName(IpGroupPatchProperties, "IPGroupPatchProperties", "csharp");
@@clientName(IpMatchConditionPatch, "IPMatchConditionPatch", "csharp");
@@clientName(
  ActionIpCommunityPatchProperties,
  "ActionIPCommunityPatchProperties",
  "csharp"
);
@@clientName(
  ActionIpExtendedCommunityPatchProperties,
  "ActionIPExtendedCommunityPatchProperties",
  "csharp"
);
@@clientName(Condition, "IPPrefixRuleCondition", "csharp");
@@clientName(WellKnownCommunities, "WellKnownCommunity", "csharp");
@@clientName(InterfaceType, "NetworkDeviceInterfaceType", "csharp");
@@clientName(NfcSku, "NetworkFabricControllerSKU", "csharp");
@@clientName(PollingIntervalInSeconds, "PollingIntervalInSecond", "csharp");
@@clientName(PollingType, "NetworkTapPollingType", "csharp");
@@clientName(PortCondition, "NetworkFabricPortCondition", "csharp");
@@clientName(PortConditionPatch, "NetworkFabricPortConditionPatch", "csharp");
@@clientName(PortType, "NetworkFabricPortType", "csharp");
@@clientName(ProvisioningState, "NetworkFabricProvisioningState", "csharp");
@@clientName(
  RedistributeConnectedSubnets,
  "RedistributeConnectedSubnet",
  "csharp"
);
@@clientName(RedistributeStaticRoutes, "RedistributeStaticRoute", "csharp");
@@clientName(RuleProperties, "InternetGatewayRules", "csharp");
@@clientName(StaticRouteConfiguration, "StaticRouteConfiguration", "csharp");
@@clientName(TagsUpdate, "ManagedNetworkFabricResourcePatch", "csharp");
@@clientName(VpnOptionBProperties, "OptionBProperties", "csharp");
@@clientName(AdministrativeState.MAT, "Mat", "csharp");
@@clientName(AdministrativeState.RMA, "Rma", "csharp");
@@clientName(BfdAdministrativeState.MAT, "Mat", "csharp");
@@clientName(BfdAdministrativeState.RMA, "Rma", "csharp");
@@clientName(DeviceAdministrativeState.RMA, "Rma", "csharp");
@@clientName(
  DeviceAdministrativeState.UngracefulRMA,
  "UngracefulRma",
  "csharp"
);
@@clientName(
  RebootType.GracefulRebootWithZTP,
  "GracefulRebootWithZtp",
  "csharp"
);
@@clientName(
  RebootType.GracefulRebootWithoutZTP,
  "GracefulRebootWithoutZtp",
  "csharp"
);
@@clientName(
  RebootType.UngracefulRebootWithZTP,
  "UngracefulRebootWithZtp",
  "csharp"
);
@@clientName(
  RebootType.UngracefulRebootWithoutZTP,
  "UngracefulRebootWithoutZtp",
  "csharp"
);
@@clientName(NetworkDeviceRole.NPB, "Npb", "csharp");
@@clientName(NetworkDeviceRoleName.NPB, "Npb", "csharp");
@@clientName(DeviceRole.NPB, "Npb", "csharp");
@@clientName(PollingIntervalInSeconds.OneTwenty, "OneHundredTwenty", "csharp");
@@clientName(BmpMonitoredAddressFamily.ipv4Unicast, "IPv4Unicast", "csharp");
@@clientName(BmpMonitoredAddressFamily.ipv6Unicast, "IPv6Unicast", "csharp");
@@clientName(BmpMonitoredAddressFamily.vpnIpv4, "VpnIPv4", "csharp");
@@clientName(BmpMonitoredAddressFamily.vpnIpv6, "VpnIPv6", "csharp");
@@clientName(Layer4Protocol.TCP, "Tcp", "csharp");
@@clientName(Layer4Protocol.UDP, "Udp", "csharp");
@@clientName(Layer4Protocol.SCTP, "Sctp", "csharp");
@@clientName(
  Microsoft.ManagedNetworkFabric.AclType,
  "NetworkFabricAclType",
  "csharp"
);
@@clientName(BitRate, "NetworkFabricBitRate", "csharp");
@@clientName(BitRateUnit, "NetworkFabricBitRateUnit", "csharp");
@@clientName(BurstSize, "NetworkFabricBurstSize", "csharp");
@@clientName(BurstSizeUnit, "NetworkFabricBurstSizeUnit", "csharp");
@@clientName(
  ControlPlaneAclTtlMatchCondition,
  "ControlPlaneAclTimeToLiveMatchCondition",
  "csharp"
);
@@clientName(
  ControlPlaneAclTtlMatchConditionPatch,
  "ControlPlaneAclTimeToLiveMatchConditionPatch",
  "csharp"
);
@@clientName(
  ControlPlaneAclTtlMatchType,
  "ControlPlaneAclTimeToLiveMatchType",
  "csharp"
);
@@clientName(ControlPlaneAclPortMatchType.Equals, "EqualsValue", "csharp");
@@clientName(ControlPlaneAclTtlMatchType.Equals, "EqualsValue", "csharp");
@@clientName(CommitBatchState, "NetworkFabricCommitBatchState", "csharp");
@@clientName(
  CommitConfigurationPolicy,
  "NetworkFabricCommitConfigurationPolicy",
  "csharp"
);
@@clientName(CommitStage, "NetworkFabricCommitStage", "csharp");
@@clientName(
  Microsoft.ManagedNetworkFabric.DeviceRole,
  "NetworkFabricDeviceRole",
  "csharp"
);
@@clientName(DeviceRoCommand, "NetworkFabricDeviceReadOnlyCommand", "csharp");
@@clientName(DeviceRwCommand, "NetworkFabricDeviceReadWriteCommand", "csharp");
@@clientName(ExtendedVlan, "NetworkFabricExtendedVlan", "csharp");
@@clientName(FabricLockProperties, "NetworkFabricLock", "csharp");
@@clientName(FeatureFlagProperties, "NetworkFabricFeatureFlag", "csharp");
@@clientName(HeaderAddressProperties, "NetworkFabricHeaderAddress", "csharp");
@@clientName(
  Microsoft.ManagedNetworkFabric.IdentitySelector,
  "NetworkFabricIdentitySelector",
  "csharp"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.IdentitySelectorPatch,
  "NetworkFabricIdentitySelectorPatch",
  "csharp"
);
@@clientName(
  LockConfigurationState,
  "NetworkFabricLockConfigurationState",
  "csharp"
);
@@clientName(
  ManagedServiceIdentityPatch,
  "NetworkFabricManagedServiceIdentityPatch",
  "csharp"
);
@@clientName(ManagedServiceIdentity.type, "IdentityType", "csharp");
@@clientName(
  ManagedServiceIdentitySelectorType,
  "NetworkFabricManagedIdentitySelectorType",
  "csharp"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.MicroBfdState,
  "NetworkFabricMicroBfdState",
  "csharp"
);
@@clientName(
  QosConfigurationState,
  "NetworkFabricQosConfigurationState",
  "csharp"
);
@@clientName(RouteType, "NetworkFabricRouteType", "csharp");
@@clientName(RuleCondition, "NetworkFabricRuleCondition", "csharp");
@@clientName(
  NNIDerivedUniqueRouteDistinguisherConfigurationState,
  "NniDerivedUniqueRouteDistinguisherConfigurationState",
  "csharp"
);
@@clientName(
  StationConfigurationState,
  "NetworkFabricStationConfigurationState",
  "csharp"
);
@@clientName(
  StationConnectionMode,
  "NetworkFabricStationConnectionMode",
  "csharp"
);
@@clientName(
  SynchronizationStatus,
  "NetworkFabricSynchronizationStatus",
  "csharp"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.SecretRotationStatus,
  "NetworkFabricSecretRotationStatus",
  "csharp"
);
@@clientName(
  SecretArchiveReference,
  "NetworkFabricSecretArchiveReference",
  "csharp"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.CertificateRotationStatus,
  "NetworkFabricCertificateRotationStatus",
  "csharp"
);
@@clientName(
  CertificateArchiveReference,
  "NetworkFabricCertificateArchiveReference",
  "csharp"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.V4OverV6BgpSessionState,
  "NetworkFabricV4OverV6BgpSessionState",
  "csharp"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.V6OverV4BgpSessionState,
  "NetworkFabricV6OverV4BgpSessionState",
  "csharp"
);
@@clientName(
  ActionIpCommunityProperties,
  "ActionIPCommunityProperties",
  "csharp"
);
@@clientName(
  ActionIpExtendedCommunityProperties,
  "ActionIPExtendedCommunityProperties",
  "csharp"
);
@@clientName(AnnotationResource, "AnnotationResourceProperties", "csharp");
@@clientName(BgpConfiguration, "BgpConfiguration", "csharp");
@@clientName(
  CommonPostActionResponseForDeviceUpdate,
  "DeviceUpdateCommonPostActionResult",
  "csharp"
);
@@clientName(
  CommonPostActionResponseForStateUpdate,
  "StateUpdateCommonPostActionResult",
  "csharp"
);
@@clientName(DestinationType, "NetworkTapDestinationType", "csharp");
@@clientName(
  EnableDisableOnResources,
  "UpdateAdministrativeStateOnResources",
  "csharp"
);
@@clientName(EnableDisableState, "AdministrativeEnableState", "csharp");
@@clientName(
  ExternalNetworkPatchPropertiesOptionAProperties,
  "ExternalNetworkPatchOptionAProperties",
  "csharp"
);
@@clientName(IPAddressType, "NetworkFabricIPAddressType", "csharp");
@@clientName(IpCommunityIdList, "IPCommunityIdList", "csharp");
@@clientName(IpExtendedCommunityIdList, "IPExtendedCommunityIdList", "csharp");
@@clientName(
  IpGroupProperties,
  "MatchConfigurationIPGroupProperties",
  "csharp"
);
@@clientName(IpMatchCondition, "IPMatchCondition", "csharp");
@@clientName(IpMatchCondition.type, "SourceDestinationType", "csharp");
@@clientName(PrefixType, "IPMatchConditionPrefixType", "csharp");
@@clientName(AccessControlListAction.type, "AclActionType", "csharp");
@@clientName(
  AccessControlListPatch,
  "NetworkFabricAccessControlListPatchContent",
  "csharp"
);
@@clientName(
  InternetGatewayPatch,
  "NetworkFabricInternetGatewayPatchContent",
  "csharp"
);
@@clientName(
  InternetGatewayRulePatch,
  "NetworkFabricInternetGatewayRulePatchContent",
  "csharp"
);
@@clientName(
  IpCommunityPatch,
  "NetworkFabricIPCommunityPatchContent",
  "csharp"
);
@@clientName(
  IpExtendedCommunityPatch,
  "NetworkFabricIPExtendedCommunityPatchContent",
  "csharp"
);
@@clientName(IpPrefixPatch, "NetworkFabricIPPrefixPatchContent", "csharp");
@@clientName(
  L2IsolationDomainPatch,
  "NetworkFabricL2IsolationDomainPatchContent",
  "csharp"
);
@@clientName(
  L3IsolationDomainPatch,
  "NetworkFabricL3IsolationDomainPatchContent",
  "csharp"
);
@@clientName(
  NeighborGroupPatch,
  "NetworkFabricNeighborGroupPatchContent",
  "csharp"
);
@@clientName(
  NetworkDevicePatchParameters,
  "NetworkDevicePatchContent",
  "csharp"
);
@@clientName(
  NetworkBootstrapDevicePatch,
  "NetworkBootstrapDevicePatchContent",
  "csharp"
);
@@clientName(NetworkFabricPatch, "NetworkFabricPatchContent", "csharp");
@@clientName(
  NetworkFabricControllerPatch,
  "NetworkFabricControllerPatchContent",
  "csharp"
);
@@clientName(NetworkMonitorPatch, "NetworkMonitorPatchContent", "csharp");
@@clientName(
  NetworkPacketBrokerPatch,
  "NetworkPacketBrokerPatchContent",
  "csharp"
);
@@clientName(NetworkTapPatch, "NetworkTapPatchContent", "csharp");
@@clientName(NetworkTapRulePatch, "NetworkTapRulePatchContent", "csharp");
@@clientName(
  RoutePolicyPatch,
  "NetworkFabricRoutePolicyPatchContent",
  "csharp"
);
@@clientName(Layer3IpPrefixProperties, "Layer3IPPrefixProperties", "csharp");
@@clientName(
  Layer3IpPrefixProperties.primaryIpv4Prefix,
  "PrimaryIPv4Prefix",
  "csharp"
);
@@clientName(
  Layer3IpPrefixProperties.primaryIpv6Prefix,
  "PrimaryIPv6Prefix",
  "csharp"
);
@@clientName(
  Layer3IpPrefixProperties.secondaryIpv4Prefix,
  "SecondaryIPv4Prefix",
  "csharp"
);
@@clientName(
  Layer3IpPrefixProperties.secondaryIpv6Prefix,
  "SecondaryIPv6Prefix",
  "csharp"
);
@@clientName(
  Layer3IpPrefixPatchProperties,
  "Layer3IPPrefixPatchProperties",
  "csharp"
);
@@clientName(
  Layer3IpPrefixPatchProperties.primaryIpv4Prefix,
  "PrimaryIPv4Prefix",
  "csharp"
);
@@clientName(
  Layer3IpPrefixPatchProperties.primaryIpv6Prefix,
  "PrimaryIPv6Prefix",
  "csharp"
);
@@clientName(
  Layer3IpPrefixPatchProperties.secondaryIpv4Prefix,
  "SecondaryIPv4Prefix",
  "csharp"
);
@@clientName(
  Layer3IpPrefixPatchProperties.secondaryIpv6Prefix,
  "SecondaryIPv6Prefix",
  "csharp"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.ManagementNetworkConfigurationProperties,
  "ManagementNetworkConfigurationProperties",
  "csharp"
);
@@clientName(
  ManagementNetworkPatchConfiguration,
  "ManagementNetworkConfigurationPatchableProperties",
  "csharp"
);
@@clientName(
  DeviceAdministrativeState,
  "NetworkDeviceAdministrativeState",
  "csharp"
);
@@clientName(
  DeviceInterfaceProperties,
  "NetworkDeviceInterfaceProperties",
  "csharp"
);
@@clientName(RebootProperties, "NetworkDeviceRebootContent", "csharp");
@@clientName(RebootType, "NetworkDeviceRebootType", "csharp");
@@clientName(
  TerminalServerConfiguration,
  "NetworkFabricTerminalServerConfiguration",
  "csharp"
);
@@clientName(
  TerminalServerPatchConfiguration,
  "NetworkFabricTerminalServerPatchConfiguration",
  "csharp"
);
@@clientName(
  UpdateAdministrativeState,
  "UpdateAdministrativeStateContent",
  "csharp"
);
@@clientName(
  UpdateDeviceAdministrativeState,
  "UpdateDeviceAdministrativeStateContent",
  "csharp"
);
@@clientName(UpdateVersion, "NetworkFabricUpdateVersionContent", "csharp");
@@clientName(ValidateAction, "NetworkFabricValidateAction", "csharp");
@@clientName(
  ValidateConfigurationProperties,
  "ValidateConfigurationContent",
  "csharp"
);
// Replacement models preserve paired base/derived C# model names from the shipped SDK.
@@clientName(
  InternalNetworkProperties.bgpConfiguration,
  "BgpSettings",
  "csharp"
);

@@clientName(
  InternalNetworkProperties.staticRouteConfiguration,
  "StaticRouteSettings",
  "csharp"
);

@@clientName(
  NetworkToNetworkInterconnectProperties.optionBLayer3Configuration,
  "OptionBLayer3Settings",
  "csharp"
);

@@clientName(
  NetworkFabricProperties.terminalServerConfiguration,
  "TerminalServerSettings",
  "csharp"
);

@@clientName(
  NetworkTapProperties.destinations,
  "DestinationSettings",
  "csharp"
);

@@clientName(
  NetworkTapPatchProperties.destinations,
  "DestinationSettings",
  "csharp"
);

@@clientName(
  NetworkFabricPatchableProperties.terminalServerConfiguration,
  "TerminalServerSettings",
  "csharp"
);

@@clientName(
  VpnConfigurationProperties.optionAProperties,
  "OptionASettings",
  "csharp"
);

@@clientName(
  VpnConfigurationPatchableProperties.optionAProperties,
  "OptionASettings",
  "csharp"
);

@@clientName(
  InternalNetworkPatchProperties.bgpConfiguration,
  "BgpSettings",
  "csharp"
);
@@clientName(
  InternalNetworkPatchProperties.staticRouteConfiguration,
  "StaticRouteSettings",
  "csharp"
);
@@clientName(
  InternalNetworkPatchProperties.connectedIPv4Subnets,
  "ConnectedIPv4SubnetSettings",
  "csharp"
);
@@clientName(
  InternalNetworkPatchProperties.connectedIPv6Subnets,
  "ConnectedIPv6SubnetSettings",
  "csharp"
);
@@clientName(
  ConnectedSubnetPatch,
  "NetworkFabricConnectedSubnetPatch",
  "csharp"
);
@@clientName(
  NetworkToNetworkInterconnectPatchProperties.layer2Configuration,
  "Layer2Settings",
  "csharp"
);
@@clientName(
  NetworkToNetworkInterconnectPatchProperties.optionBLayer3Configuration,
  "OptionBLayer3Settings",
  "csharp"
);
@@clientName(
  NetworkToNetworkInterconnectPatchProperties.npbStaticRouteConfiguration,
  "NpbStaticRouteSettings",
  "csharp"
);
@@clientName(
  NetworkToNetworkInterconnectPatchProperties.importRoutePolicy,
  "ImportRoutePolicySettings",
  "csharp"
);
@@clientName(
  NetworkToNetworkInterconnectPatchProperties.exportRoutePolicy,
  "ExportRoutePolicySettings",
  "csharp"
);
@@clientName(
  ExternalNetworkPatchProperties.optionBProperties,
  "OptionBSettings",
  "csharp"
);
@@clientName(
  ExternalNetworkPatchProperties.importRoutePolicy,
  "ImportRoutePolicySettings",
  "csharp"
);
@@clientName(
  ExternalNetworkPatchProperties.exportRoutePolicy,
  "ExportRoutePolicySettings",
  "csharp"
);
@@clientName(
  L3IsolationDomainPatchProperties.aggregateRouteConfiguration,
  "AggregateRouteSettings",
  "csharp"
);
@@clientName(
  L3IsolationDomainPatchProperties.connectedSubnetRoutePolicy,
  "ConnectedSubnetRoutePolicySettings",
  "csharp"
);
@@clientName(
  NeighborGroupPatchProperties.destination,
  "DestinationSettings",
  "csharp"
);
@@clientName(
  AccessControlListPatchProperties.matchConfigurations,
  "MatchConfigurationSettings",
  "csharp"
);
@@clientName(
  AccessControlListPatchProperties.dynamicMatchConfigurations,
  "DynamicMatchConfigurationSettings",
  "csharp"
);
@@clientName(
  NetworkTapRulePatchProperties.matchConfigurations,
  "MatchConfigurationSettings",
  "csharp"
);
@@clientName(
  NetworkTapRulePatchProperties.dynamicMatchConfigurations,
  "DynamicMatchConfigurationSettings",
  "csharp"
);
@@alternateType(
  FabricDelegationProperties.customerTenantId,
  Azure.Core.uuid,
  "csharp"
);
@@alternateType(
  NetworkTapRuleProperties.networkTapId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@clientName(
  NetworkTapRuleProperties.pollingIntervalInSeconds,
  "PollingIntervalInSecond",
  "csharp"
);
@@clientName(
  RoutePolicyPatchableProperties.statements,
  "StatementSettings",
  "csharp"
);
@@alternateType(
  TerminalServerConfiguration.networkDeviceId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  IpCommunityIdList.ipCommunityIds,
  Azure.Core.armResourceIdentifier[],
  "csharp"
);
@@alternateType(
  IpExtendedCommunityIdList.ipExtendedCommunityIds,
  Azure.Core.armResourceIdentifier[],
  "csharp"
);
@@alternateType(
  StatementConditionProperties.ipCommunityIds,
  Azure.Core.armResourceIdentifier[],
  "csharp"
);
@@alternateType(
  StatementConditionProperties.ipPrefixId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  StatementConditionProperties.ipExtendedCommunityIds,
  Azure.Core.armResourceIdentifier[],
  "csharp"
);
@@alternateType(
  NetworkDeviceProperties.managementIpv4Address,
  Azure.Core.ipV4Address,
  "csharp"
);
@@alternateType(
  NetworkDeviceProperties.networkRackId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  NetworkInterfaceProperties.ipv4Address,
  Azure.Core.ipV4Address,
  "csharp"
);
@@alternateType(
  NeighborGroupDestination.ipv4Addresses,
  Azure.Core.ipV4Address[],
  "csharp"
);
@@alternateType(
  CommonPostActionResponseForDeviceROCommands.outputUrl,
  url,
  "csharp"
);
@@alternateType(
  CommonPostActionResponseForDeviceRWCommands.outputUrl,
  url,
  "csharp"
);
@@alternateType(
  ArmConfigurationDiffResponseProperties.configurationDiffUrl,
  url,
  "csharp"
);
@@alternateType(
  ViewDeviceConfigurationResponseProperties.deviceConfigurationUrl,
  url,
  "csharp"
);
@@clientName(
  CommonPostActionResponseForDeviceROCommands.outputUrl,
  "OutputUri",
  "csharp"
);
@@clientName(
  CommonPostActionResponseForDeviceRWCommands.outputUrl,
  "OutputUri",
  "csharp"
);
@@clientName(
  ArmConfigurationDiffResponseProperties.configurationDiffUrl,
  "ConfigurationDiffUri",
  "csharp"
);
@@clientName(
  ViewDeviceConfigurationResponseProperties.deviceConfigurationUrl,
  "DeviceConfigurationUri",
  "csharp"
);
@@clientName(
  StatementActionProperties.ipCommunityProperties,
  "IPCommunityProperties",
  "csharp"
);
@@clientName(
  StatementActionProperties.ipExtendedCommunityProperties,
  "IPExtendedCommunityProperties",
  "csharp"
);
@@clientName(ControlPlaneAclAction.type, "ActionType", "csharp");
@@clientName(ControlPlaneAclActionPatch.type, "ActionType", "csharp");
@@clientName(
  ControlPlaneAclMatchCondition.ttlMatchCondition,
  "TimeToLiveMatchCondition",
  "csharp"
);
@@clientName(
  ControlPlaneAclMatchConditionPatch.ttlMatchCondition,
  "TimeToLiveMatchCondition",
  "csharp"
);
@@clientName(
  ControlPlaneAclTtlMatchCondition.ttlValue,
  "TimeToLiveInHops",
  "csharp"
);
@@clientName(
  ControlPlaneAclTtlMatchCondition.ttlMatchType,
  "TimeToLiveMatchType",
  "csharp"
);
@@clientName(
  ControlPlaneAclTtlMatchConditionPatch.ttlValue,
  "TimeToLiveInHops",
  "csharp"
);
@@clientName(
  ControlPlaneAclTtlMatchConditionPatch.ttlMatchType,
  "TimeToLiveMatchType",
  "csharp"
);
@@clientName(
  StatementConditionProperties.type,
  "RoutePolicyConditionType",
  "csharp"
);
@@clientName(NniType.NPB, "Npb", "csharp");
@@clientName(Extension.NPB, "Npb", "csharp");
@@clientName(
  SupportedVersionProperties.vendorOsVersion,
  "VendorOSVersion",
  "csharp"
);
@@clientName(
  BgpConfiguration.ipv4ListenRangePrefixes,
  "IPv4ListenRangePrefixes",
  "csharp"
);
@@clientName(
  BgpConfiguration.ipv6ListenRangePrefixes,
  "IPv6ListenRangePrefixes",
  "csharp"
);
@@clientName(
  BgpConfiguration.ipv4NeighborAddress,
  "IPv4NeighborAddress",
  "csharp"
);
@@clientName(
  BgpConfiguration.ipv6NeighborAddress,
  "IPv6NeighborAddress",
  "csharp"
);
@@clientName(StaticRouteConfiguration.ipv4Routes, "IPv4Routes", "csharp");
@@clientName(StaticRouteConfiguration.ipv6Routes, "IPv6Routes", "csharp");
@@clientName(NpbStaticRouteConfiguration.ipv4Routes, "IPv4Routes", "csharp");
@@clientName(NpbStaticRouteConfiguration.ipv6Routes, "IPv6Routes", "csharp");
@@clientName(
  NpbStaticRouteConfigurationPatch.ipv4Routes,
  "IPv4Routes",
  "csharp"
);
@@clientName(
  NpbStaticRouteConfigurationPatch.ipv6Routes,
  "IPv6Routes",
  "csharp"
);
@@clientName(
  RouteTargetInformation.exportIpv4RouteTargets,
  "ExportIPv4RouteTargets",
  "csharp"
);
@@clientName(
  RouteTargetInformation.exportIpv6RouteTargets,
  "ExportIPv6RouteTargets",
  "csharp"
);
@@clientName(
  RouteTargetInformation.importIpv4RouteTargets,
  "ImportIPv4RouteTargets",
  "csharp"
);
@@clientName(
  RouteTargetInformation.importIpv6RouteTargets,
  "ImportIPv6RouteTargets",
  "csharp"
);
@@clientName(
  RouteTargetPatchInformation.exportIpv4RouteTargets,
  "ExportIPv4RouteTargets",
  "csharp"
);
@@clientName(
  RouteTargetPatchInformation.exportIpv6RouteTargets,
  "ExportIPv6RouteTargets",
  "csharp"
);
@@clientName(
  RouteTargetPatchInformation.importIpv4RouteTargets,
  "ImportIPv4RouteTargets",
  "csharp"
);
@@clientName(
  RouteTargetPatchInformation.importIpv6RouteTargets,
  "ImportIPv6RouteTargets",
  "csharp"
);
@@clientName(
  NetworkTapRuleMatchConfiguration.ipAddressType,
  "IPAddressType",
  "csharp"
);
@@clientName(NetworkTapRuleAction.type, "TapRuleActionType", "csharp");
@@clientName(BgpConfiguration.fabricASN, "FabricAsn", "csharp");
@@clientName(BgpConfiguration.peerASN, "PeerAsn", "csharp");
@@clientName(BgpPatchConfiguration.fabricASN, "FabricAsn", "csharp");
@@clientName(BgpPatchConfiguration.peerASN, "PeerAsn", "csharp");
@@clientName(
  ConditionalDefaultRouteProperties.ipv4Routes,
  "IPv4Routes",
  "csharp"
);
@@clientName(
  ConditionalDefaultRouteProperties.ipv6Routes,
  "IPv6Routes",
  "csharp"
);
@@clientName(AggregateRouteConfiguration.ipv4Routes, "IPv4Routes", "csharp");
@@clientName(AggregateRouteConfiguration.ipv6Routes, "IPv6Routes", "csharp");
@@clientName(
  AggregateRoutePatchConfiguration.ipv4Routes,
  "IPv4Routes",
  "csharp"
);
@@clientName(
  AggregateRoutePatchConfiguration.ipv6Routes,
  "IPv6Routes",
  "csharp"
);
@@clientName(
  ControllerServices.ipv4AddressSpaces,
  "IPv4AddressSpaces",
  "csharp"
);
@@clientName(
  ControllerServices.ipv6AddressSpaces,
  "IPv6AddressSpaces",
  "csharp"
);
@@clientName(
  NetworkFabricControllerProperties.ipv4AddressSpace,
  "IPv4AddressSpace",
  "csharp"
);
@@clientName(
  NetworkFabricControllerProperties.ipv6AddressSpace,
  "IPv6AddressSpace",
  "csharp"
);
@@clientName(
  NetworkFabricControllerProperties.workloadManagementNetwork,
  "IsWorkloadManagementNetwork",
  "csharp"
);
@@clientName(NniStaticRouteConfiguration.ipv4Routes, "IPv4Routes", "csharp");
@@clientName(NniStaticRouteConfiguration.ipv6Routes, "IPv6Routes", "csharp");
@@clientName(
  NniStaticRoutePatchConfiguration.ipv4Routes,
  "IPv4Routes",
  "csharp"
);
@@clientName(
  NniStaticRoutePatchConfiguration.ipv6Routes,
  "IPv6Routes",
  "csharp"
);
@@clientName(StaticRoutePatchConfiguration.ipv4Routes, "IPv4Routes", "csharp");
@@clientName(StaticRoutePatchConfiguration.ipv6Routes, "IPv6Routes", "csharp");
@@clientName(
  ExternalNetworkStaticRouteConfiguration.ipv4Routes,
  "IPv4Routes",
  "csharp"
);
@@clientName(
  ExternalNetworkStaticRouteConfiguration.ipv6Routes,
  "IPv6Routes",
  "csharp"
);
@@clientName(
  ExternalNetworkStaticRoutePatchConfiguration.ipv4Routes,
  "IPv4Routes",
  "csharp"
);
@@clientName(
  ExternalNetworkStaticRoutePatchConfiguration.ipv6Routes,
  "IPv6Routes",
  "csharp"
);
@@clientName(
  ExternalNetworkPropertiesOptionAProperties.fabricASN,
  "FabricAsn",
  "csharp"
);
@@clientName(
  ExternalNetworkPropertiesOptionAProperties.peerASN,
  "PeerAsn",
  "csharp"
);
@@clientName(
  ExternalNetworkPropertiesOptionAProperties.nativeIpv4PrefixLimit,
  "NativeIPv4PrefixLimit",
  "csharp"
);
@@clientName(
  ExternalNetworkPropertiesOptionAProperties.nativeIpv6PrefixLimit,
  "NativeIPv6PrefixLimit",
  "csharp"
);
@@clientName(
  ExternalNetworkPatchPropertiesOptionAProperties.fabricASN,
  "FabricAsn",
  "csharp"
);
@@clientName(
  ExternalNetworkPatchPropertiesOptionAProperties.peerASN,
  "PeerAsn",
  "csharp"
);
@@clientName(
  ExternalNetworkPatchPropertiesOptionAProperties.nativeIpv4PrefixLimit,
  "NativeIPv4PrefixLimit",
  "csharp"
);
@@clientName(
  ExternalNetworkPatchPropertiesOptionAProperties.nativeIpv6PrefixLimit,
  "NativeIPv6PrefixLimit",
  "csharp"
);
@@clientName(L3OptionAProperties.peerASN, "PeerAsn", "csharp");
@@clientName(VpnOptionAProperties.peerASN, "PeerAsn", "csharp");
@@clientName(VpnOptionAPatchProperties.peerASN, "PeerAsn", "csharp");
@@clientName(OptionBLayer3Configuration.fabricASN, "FabricAsn", "csharp");
@@clientName(OptionBLayer3Configuration.peerASN, "PeerAsn", "csharp");
@@clientName(
  OptionBLayer3ConfigurationPatchProperties.fabricASN,
  "FabricAsn",
  "csharp"
);
@@clientName(
  OptionBLayer3ConfigurationPatchProperties.peerASN,
  "PeerAsn",
  "csharp"
);
@@clientName(
  OptionBLayer3Configuration.peLoopbackIpAddress,
  "PeLoopbackIPAddress",
  "csharp"
);
@@clientName(
  OptionBLayer3ConfigurationPatchProperties.peLoopbackIpAddress,
  "PeLoopbackIPAddress",
  "csharp"
);
@@clientName(
  ImportRoutePolicy.importIpv4RoutePolicyId,
  "ImportIPv4RoutePolicyId",
  "csharp"
);
@@clientName(
  ImportRoutePolicy.importIpv6RoutePolicyId,
  "ImportIPv6RoutePolicyId",
  "csharp"
);
@@clientName(
  ImportRoutePolicyInformation.importIpv4RoutePolicyId,
  "ImportIPv4RoutePolicyId",
  "csharp"
);
@@clientName(
  ImportRoutePolicyInformation.importIpv6RoutePolicyId,
  "ImportIPv6RoutePolicyId",
  "csharp"
);
@@clientName(
  ImportRoutePolicyPatch.importIpv4RoutePolicyId,
  "ImportIPv4RoutePolicyId",
  "csharp"
);
@@clientName(
  ImportRoutePolicyPatch.importIpv6RoutePolicyId,
  "ImportIPv6RoutePolicyId",
  "csharp"
);
@@clientName(
  ImportRoutePolicyInformationPatch.importIpv4RoutePolicyId,
  "ImportIPv4RoutePolicyId",
  "csharp"
);
@@clientName(
  ImportRoutePolicyInformationPatch.importIpv6RoutePolicyId,
  "ImportIPv6RoutePolicyId",
  "csharp"
);
@@clientName(
  ExportRoutePolicy.exportIpv4RoutePolicyId,
  "ExportIPv4RoutePolicyId",
  "csharp"
);
@@clientName(
  ExportRoutePolicy.exportIpv6RoutePolicyId,
  "ExportIPv6RoutePolicyId",
  "csharp"
);
@@clientName(
  ExportRoutePolicyInformation.exportIpv4RoutePolicyId,
  "ExportIPv4RoutePolicyId",
  "csharp"
);
@@clientName(
  ExportRoutePolicyInformation.exportIpv6RoutePolicyId,
  "ExportIPv6RoutePolicyId",
  "csharp"
);
@@clientName(
  ExportRoutePolicyPatch.exportIpv4RoutePolicyId,
  "ExportIPv4RoutePolicyId",
  "csharp"
);
@@clientName(
  ExportRoutePolicyPatch.exportIpv6RoutePolicyId,
  "ExportIPv6RoutePolicyId",
  "csharp"
);
@@clientName(
  ExportRoutePolicyInformationPatch.exportIpv4RoutePolicyId,
  "ExportIPv4RoutePolicyId",
  "csharp"
);
@@clientName(
  ExportRoutePolicyInformationPatch.exportIpv6RoutePolicyId,
  "ExportIPv6RoutePolicyId",
  "csharp"
);
@@clientName(
  L3ExportRoutePolicy.exportIpv4RoutePolicyId,
  "ExportIPv4RoutePolicyId",
  "csharp"
);
@@clientName(
  L3ExportRoutePolicy.exportIpv6RoutePolicyId,
  "ExportIPv6RoutePolicyId",
  "csharp"
);
@@clientName(
  L3ExportRoutePolicyPatch.exportIpv4RoutePolicyId,
  "ExportIPv4RoutePolicyId",
  "csharp"
);
@@clientName(
  L3ExportRoutePolicyPatch.exportIpv6RoutePolicyId,
  "ExportIPv6RoutePolicyId",
  "csharp"
);
@@clientName(
  L3IsolationDomainProperties.v4routePrefixLimit,
  "V4RoutePrefixLimit",
  "csharp"
);
@@clientName(
  L3IsolationDomainProperties.v6routePrefixLimit,
  "V6RoutePrefixLimit",
  "csharp"
);
@@clientName(
  L3IsolationDomainPatchProperties.v4routePrefixLimit,
  "V4RoutePrefixLimit",
  "csharp"
);
@@clientName(
  L3IsolationDomainPatchProperties.v6routePrefixLimit,
  "V6RoutePrefixLimit",
  "csharp"
);
@@clientName(
  StaticRouteRoutePolicy.exportRoutePolicy,
  "StaticRouteExportRoutePolicy",
  "csharp"
);
@@clientName(
  StaticRouteRoutePolicyPatch.exportRoutePolicy,
  "StaticRouteExportRoutePolicy",
  "csharp"
);
@@clientName(
  StatementConditionProperties.ipCommunityIds,
  "IPCommunityIds",
  "csharp"
);
@@clientName(
  StatementConditionProperties.ipExtendedCommunityIds,
  "IPExtendedCommunityIds",
  "csharp"
);
@@clientName(StatementConditionProperties.ipPrefixId, "IPPrefixId", "csharp");
@@clientName(
  StatementConditionPatchProperties.ipPrefixId,
  "IPPrefixId",
  "csharp"
);
@@clientName(
  StatementConditionPatchProperties.ipCommunityIds,
  "IPCommunityIds",
  "csharp"
);
@@clientName(
  StatementConditionPatchProperties.ipExtendedCommunityIds,
  "IPExtendedCommunityIds",
  "csharp"
);
@@clientName(IpCommunityIdList.ipCommunityIds, "IPCommunityIds", "csharp");
@@clientName(
  IpExtendedCommunityIdList.ipExtendedCommunityIds,
  "IPExtendedCommunityIds",
  "csharp"
);
@@clientName(IpMatchCondition.ipGroupNames, "IPGroupNames", "csharp");
@@clientName(IpMatchCondition.ipPrefixValues, "IPPrefixValues", "csharp");
@@clientName(IpMatchConditionPatch.ipGroupNames, "IPGroupNames", "csharp");
@@clientName(IpMatchConditionPatch.ipPrefixValues, "IPPrefixValues", "csharp");
@@clientName(CommonDynamicMatchConfiguration.ipGroups, "IPGroups", "csharp");
@@clientName(
  CommonDynamicMatchConfigurationPatch.ipGroups,
  "IPGroups",
  "csharp"
);
@@clientName(CommonMatchConditions.ipCondition, "IPCondition", "csharp");
@@clientName(CommonMatchConditionsPatch.ipCondition, "IPCondition", "csharp");
@@clientName(
  AccessControlListMatchConfiguration.ipAddressType,
  "IPAddressType",
  "csharp"
);
@@clientName(
  AccessControlListMatchConfigurationPatch.ipAddressType,
  "IPAddressType",
  "csharp"
);
@@clientName(AccessControlListMatchCondition.ipLengths, "IPLengths", "csharp");
@@clientName(
  AccessControlListMatchConditionPatch.ipLengths,
  "IPLengths",
  "csharp"
);
@@clientName(
  ControlPlaneAclProperties.ipAddressType,
  "IPAddressType",
  "csharp"
);
@@clientName(
  ControlPlaneAclPatchProperties.ipAddressType,
  "IPAddressType",
  "csharp"
);
@@clientName(
  ControlPlaneAclMatchCondition.ipCondition,
  "IPCondition",
  "csharp"
);
@@clientName(
  ControlPlaneAclMatchConditionPatch.ipCondition,
  "IPCondition",
  "csharp"
);
@@clientName(
  ControlPlanAclIpMatchCondition,
  "ControlPlanAclIPMatchCondition",
  "csharp"
);
@@clientName(
  ControlPlaneAclIpMatchConditionPatch,
  "ControlPlaneAclIPMatchConditionPatch",
  "csharp"
);
@@clientName(
  ControlPlanAclIpMatchCondition.sourceIpPrefix,
  "SourceIPPrefix",
  "csharp"
);
@@clientName(
  ControlPlanAclIpMatchCondition.destinationIpPrefix,
  "DestinationIPPrefix",
  "csharp"
);
@@clientName(
  ControlPlaneAclIpMatchConditionPatch.sourceIpPrefix,
  "SourceIPPrefix",
  "csharp"
);
@@clientName(
  ControlPlaneAclIpMatchConditionPatch.destinationIpPrefix,
  "DestinationIPPrefix",
  "csharp"
);
@@clientName(IpGroupProperties.ipAddressType, "IPAddressType", "csharp");
@@clientName(IpGroupProperties.ipPrefixes, "IPPrefixes", "csharp");
@@clientName(IpGroupPatchProperties.ipAddressType, "IPAddressType", "csharp");
@@clientName(IpGroupPatchProperties.ipPrefixes, "IPPrefixes", "csharp");
@@clientName(NetworkFabricProperties.fabricASN, "FabricAsn", "csharp");
@@clientName(NetworkFabricProperties.ipv4Prefix, "IPv4Prefix", "csharp");
@@clientName(NetworkFabricProperties.ipv6Prefix, "IPv6Prefix", "csharp");
@@clientName(
  NetworkFabricProperties.trustedIpPrefixes,
  "TrustedIPPrefixes",
  "csharp"
);
@@clientName(NetworkFabricPatchableProperties.fabricASN, "FabricAsn", "csharp");
@@clientName(
  NetworkFabricPatchableProperties.ipv4Prefix,
  "IPv4Prefix",
  "csharp"
);
@@clientName(
  NetworkFabricPatchableProperties.ipv6Prefix,
  "IPv6Prefix",
  "csharp"
);
@@clientName(
  NetworkFabricPatchProperties.trustedIpPrefixes,
  "TrustedIPPrefixes",
  "csharp"
);
@@clientName(
  TerminalServerConfiguration.primaryIpv4Prefix,
  "PrimaryIPv4Prefix",
  "csharp"
);
@@clientName(
  TerminalServerConfiguration.primaryIpv6Prefix,
  "PrimaryIPv6Prefix",
  "csharp"
);
@@clientName(
  TerminalServerConfiguration.secondaryIpv4Prefix,
  "SecondaryIPv4Prefix",
  "csharp"
);
@@clientName(
  TerminalServerConfiguration.secondaryIpv6Prefix,
  "SecondaryIPv6Prefix",
  "csharp"
);
@@clientName(
  TerminalServerPatchConfiguration.primaryIpv4Prefix,
  "PrimaryIPv4Prefix",
  "csharp"
);
@@clientName(
  TerminalServerPatchConfiguration.primaryIpv6Prefix,
  "PrimaryIPv6Prefix",
  "csharp"
);
@@clientName(
  TerminalServerPatchConfiguration.secondaryIpv4Prefix,
  "SecondaryIPv4Prefix",
  "csharp"
);
@@clientName(
  TerminalServerPatchConfiguration.secondaryIpv6Prefix,
  "SecondaryIPv6Prefix",
  "csharp"
);
@@clientName(
  IpCommunityProperties.ipCommunityRules,
  "IPCommunityRules",
  "csharp"
);
@@clientName(
  IpCommunityPatchableProperties.ipCommunityRules,
  "IPCommunityRules",
  "csharp"
);
@@clientName(NetworkFabricSkuProperties.type, "TypePropertiesType", "csharp");
@@clientName(
  IpExtendedCommunityPatchableProperties.ipExtendedCommunityRules,
  "IPExtendedCommunityRules",
  "csharp"
);
@@clientName(
  IpExtendedCommunityPatchProperties.ipExtendedCommunityRules,
  "IPExtendedCommunityRules",
  "csharp"
);
@@clientName(
  StatementActionPatchProperties.ipCommunityProperties,
  "IPCommunityProperties",
  "csharp"
);
@@clientName(
  StatementActionPatchProperties.ipExtendedCommunityProperties,
  "IPExtendedCommunityProperties",
  "csharp"
);
@@clientName(IpPrefixProperties.ipPrefixRules, "IPPrefixRules", "csharp");
@@clientName(
  IpPrefixPatchableProperties.ipPrefixRules,
  "IPPrefixRules",
  "csharp"
);
@@clientName(
  NetworkTapRuleMatchConfigurationPatch.ipAddressType,
  "IPAddressType",
  "csharp"
);
@@clientName(
  InternalNetworkProperties.nativeIpv4PrefixLimit,
  "NativeIPv4PrefixLimit",
  "csharp"
);
@@clientName(
  InternalNetworkProperties.nativeIpv6PrefixLimit,
  "NativeIPv6PrefixLimit",
  "csharp"
);
@@clientName(
  InternalNetworkPatchProperties.nativeIpv4PrefixLimit,
  "NativeIPv4PrefixLimit",
  "csharp"
);
@@clientName(
  InternalNetworkPatchProperties.nativeIpv6PrefixLimit,
  "NativeIPv6PrefixLimit",
  "csharp"
);
@@clientName(
  InternalNetworkBmpProperties.neighborIpExclusions,
  "NeighborIPExclusions",
  "csharp"
);
@@clientName(
  InternalNetworkBmpPatchProperties.neighborIpExclusions,
  "NeighborIPExclusions",
  "csharp"
);
@@clientName(
  NetworkBootstrapDeviceProperties.dhcpV4ServerIpAddress,
  "DhcpV4ServerIPAddress",
  "csharp"
);
@@clientName(
  NetworkBootstrapDeviceProperties.primaryManagementIpv4Address,
  "PrimaryManagementIPv4Address",
  "csharp"
);
@@clientName(
  NetworkBootstrapDeviceProperties.primaryManagementIpv6Address,
  "PrimaryManagementIPv6Address",
  "csharp"
);
@@clientName(
  NetworkBootstrapDeviceProperties.secondaryManagementIpv4Address,
  "SecondaryManagementIPv4Address",
  "csharp"
);
@@clientName(
  NetworkBootstrapDeviceProperties.secondaryManagementIpv6Address,
  "SecondaryManagementIPv6Address",
  "csharp"
);
@@clientName(
  NetworkBootstrapInterfaceProperties.ipv4Address,
  "IPv4Address",
  "csharp"
);
@@clientName(
  NetworkBootstrapInterfaceProperties.ipv6Address,
  "IPv6Address",
  "csharp"
);
@@clientName(
  NetworkDeviceProperties.managementIpv4Address,
  "ManagementIPv4Address",
  "csharp"
);
@@clientName(
  NetworkDeviceProperties.managementIpv6Address,
  "ManagementIPv6Address",
  "csharp"
);
@@clientName(NetworkInterfaceProperties.ipv4Address, "IPv4Address", "csharp");
@@clientName(NetworkInterfaceProperties.ipv6Address, "IPv6Address", "csharp");
@@clientName(InternetGatewayProperties.ipv4Address, "IPV4Address", "csharp");
@@clientName(NeighborGroupDestination.ipv4Addresses, "IPv4Addresses", "csharp");
@@clientName(NeighborGroupDestination.ipv6Addresses, "IPv6Addresses", "csharp");
@@clientName(BmpConfigurationProperties.stationIp, "StationIP", "csharp");
@@clientName(BmpConfigurationPatchProperties.stationIp, "StationIP", "csharp");
@@usage(DeviceInterfaceProperties, Usage.input, "csharp");
@@usage(NetworkFabricSku, Usage.input, "csharp");
@@usage(NetworkDeviceSku, Usage.input, "csharp");
@@usage(SupportedConnectorProperties, Usage.input, "csharp");
@@usage(SupportedVersionProperties, Usage.input, "csharp");
@@usage(BgpConfiguration, Usage.input | Usage.output | Usage.json, "csharp");
@@usage(
  StaticRouteConfiguration,
  Usage.input | Usage.output | Usage.json,
  "csharp"
);
@@usage(
  DestinationProperties,
  Usage.input | Usage.output | Usage.json,
  "csharp"
);
@@usage(
  VpnConfigurationProperties,
  Usage.input | Usage.output | Usage.json,
  "csharp"
);
@@usage(IpCommunityIdList, Usage.input | Usage.output | Usage.json, "csharp");
// These compatibility base models preserve the shipped C# hierarchy where the
// action models derive from add-operation models exposing Add*CommunityIds.
@doc("IP community add operation properties.")
model IpCommunityAddOperationProperties {
  @doc("List of IP community resource IDs to add.")
  add?: IpCommunityIdList;
}
@doc("IP extended community add operation properties.")
model IpExtendedCommunityAddOperationProperties {
  @doc("List of IP extended community resource IDs to add.")
  add?: IpExtendedCommunityIdList;
}
@@usage(
  IpCommunityAddOperationProperties,
  Usage.input | Usage.output | Usage.json,
  "csharp"
);
@@usage(
  IpExtendedCommunityAddOperationProperties,
  Usage.input | Usage.output | Usage.json,
  "csharp"
);
@@clientName(
  IpCommunityAddOperationProperties,
  "IPCommunityAddOperationProperties",
  "csharp"
);
@@clientName(
  IpExtendedCommunityAddOperationProperties,
  "IPExtendedCommunityAddOperationProperties",
  "csharp"
);
// Preserve the shipped C# inheritance hierarchy from the swagger-generated SDK.
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  StatementConditionProperties,
  IpCommunityIdList,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  NetworkDevicePatchParameters,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve shipped base type for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  ActionIpCommunityProperties,
  IpCommunityAddOperationProperties,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve shipped base type for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  ActionIpExtendedCommunityProperties,
  IpExtendedCommunityAddOperationProperties,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  AccessControlListPatch,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  NetworkFabricControllerPatch,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  InternetGatewayPatch,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  InternetGatewayRulePatch,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  IpCommunityPatch,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  IpExtendedCommunityPatch,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  IpPrefixPatch,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  L2IsolationDomainPatch,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  L3IsolationDomainPatch,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  NeighborGroupPatch,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  NetworkFabricPatch,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  RoutePolicyPatch,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  NetworkPacketBrokerPatch,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  NetworkTapPatch,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  NetworkTapRulePatch,
  NetworkRackPatch,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve ResourceData base type for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  NetworkToNetworkInterconnectPatch,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  ExternalNetworkPropertiesOptionAProperties,
  Layer3IpPrefixProperties,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# inheritance hierarchy for migration compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  ExternalNetworkPatchPropertiesOptionAProperties,
  Layer3IpPrefixProperties,
  "csharp"
);
@@clientName(
  ArmConfigurationDiffOperationResponse,
  "ArmConfigurationDiffOperationResult",
  "csharp"
);
@@clientName(
  CommitBatchStatusOperationResponse,
  "CommitBatchStatusOperationResult",
  "csharp"
);
@@clientName(CommitBatchStatusRequest, "CommitBatchStatusContent", "csharp");
@@clientName(
  CommitConfigurationRequest,
  "CommitConfigurationContent",
  "csharp"
);
@@clientName(
  CommitConfigurationResponse,
  "CommitConfigurationResult",
  "csharp"
);
@@clientName(CommonErrorResponse, "NetworkFabricErrorResult", "csharp");
@@clientName(
  DiscardCommitBatchOperationResponse,
  "DiscardCommitBatchOperationResult",
  "csharp"
);
@@clientName(DiscardCommitBatchRequest, "DiscardCommitBatchContent", "csharp");
@@clientName(
  ExternalNetworkUpdateBfdAdministrativeStateRequest,
  "ExternalNetworkUpdateBfdAdministrativeStateContent",
  "csharp"
);
@@clientName(
  ExternalNetworkUpdateBfdAdministrativeStateResponse,
  "ExternalNetworkUpdateBfdAdministrativeStateResult",
  "csharp"
);
@@clientName(GetTopologyResponse, "NetworkFabricTopologyResult", "csharp");
@@clientName(
  InternalNetworkUpdateBfdAdministrativeStateRequest,
  "InternalNetworkUpdateBfdAdministrativeStateContent",
  "csharp"
);
@@clientName(
  InternalNetworkUpdateBfdAdministrativeStateResponse,
  "InternalNetworkUpdateBfdAdministrativeStateResult",
  "csharp"
);
@@clientName(
  InternalNetworkUpdateBgpAdministrativeStateRequest,
  "InternalNetworkUpdateBgpAdministrativeStateContent",
  "csharp"
);
@@clientName(
  InternalNetworkUpdateBgpAdministrativeStateResponse,
  "InternalNetworkUpdateBgpAdministrativeStateResult",
  "csharp"
);
@@clientName(
  NeighborGroupResyncResponse,
  "NeighborGroupResyncResult",
  "csharp"
);
@@clientName(
  NetworkBootstrapDeviceRebootResponse,
  "NetworkBootstrapDeviceRebootResult",
  "csharp"
);
@@clientName(
  NetworkBootstrapDeviceRefreshConfigurationResponse,
  "NetworkBootstrapDeviceRefreshConfigurationResult",
  "csharp"
);
@@clientName(
  NetworkBootstrapDeviceResyncPasswordsResponse,
  "NetworkBootstrapDeviceResyncPasswordsResult",
  "csharp"
);
@@clientName(
  NetworkBootstrapDeviceUpdateAdministrativeStateResponse,
  "NetworkBootstrapDeviceUpdateAdministrativeStateResult",
  "csharp"
);
@@clientName(
  NetworkBootstrapDeviceUpgradeResponse,
  "NetworkBootstrapDeviceUpgradeResult",
  "csharp"
);
@@clientName(
  NetworkDeviceRefreshConfigurationResponse,
  "NetworkDeviceRefreshConfigurationResult",
  "csharp"
);
@@clientName(
  NetworkDeviceResyncPasswordsResponse,
  "NetworkDeviceResyncPasswordsResult",
  "csharp"
);
@@clientName(
  NetworkDeviceRunRwCommandResponse,
  "NetworkDeviceRunRwCommandResult",
  "csharp"
);
@@clientName(
  NetworkDeviceUpdateAdministrativeStateResponse,
  "NetworkDeviceUpdateAdministrativeStateResult",
  "csharp"
);
@@clientName(
  NetworkDeviceUpgradeRequest,
  "NetworkDeviceUpgradeContent",
  "csharp"
);
@@clientName(
  NetworkDeviceUpgradeResponse,
  "NetworkDeviceUpgradeResult",
  "csharp"
);
@@clientName(NetworkFabricLockRequest, "NetworkFabricLockContent", "csharp");
@@clientName(
  NetworkFabricResyncCertificatesResponse,
  "NetworkFabricResyncCertificatesResult",
  "csharp"
);
@@clientName(
  NetworkFabricResyncPasswordsResponse,
  "NetworkFabricResyncPasswordsResult",
  "csharp"
);
@@clientName(
  NetworkFabricRotateCertificatesResponse,
  "NetworkFabricRotateCertificatesResult",
  "csharp"
);
@@clientName(
  NetworkFabricRotatePasswordsResponse,
  "NetworkFabricRotatePasswordsResult",
  "csharp"
);
@@clientName(NetworkTapResyncResponse, "NetworkTapResyncResult", "csharp");
@@clientName(
  NetworkTapRuleResyncResponse,
  "NetworkTapRuleResyncResult",
  "csharp"
);
@@clientName(
  NniUpdateBfdAdministrativeStateRequest,
  "NniUpdateBfdAdministrativeStateContent",
  "csharp"
);
@@clientName(
  NniUpdateBfdAdministrativeStateResponse,
  "NniUpdateBfdAdministrativeStateResult",
  "csharp"
);
@@clientName(
  UpdateAdministrativeStateResponse,
  "UpdateAdministrativeStateResult",
  "csharp"
);
@@clientName(
  ValidateConfigurationResponse,
  "ValidateConfigurationResult",
  "csharp"
);
@@clientName(
  ViewDeviceConfigurationOperationResponse,
  "ViewDeviceConfigurationOperationResult",
  "csharp"
);

// Preserve shipped C# operation method names and compatibility return types.
@@clientName(
  NetworkInterfaces.updateAdministrativeState,
  "SetAdministrativeState",
  "csharp"
);
@@clientName(
  NetworkDevices.updateAdministrativeState,
  "SetAdministrativeState",
  "csharp"
);
@@clientName(NetworkDevices.reboot, "Restart", "csharp");
@@clientName(
  NetworkDevices.refreshConfiguration,
  "ReloadConfiguration",
  "csharp"
);
@@clientName(NetworkDevices.upgrade, "Upgrade", "csharp");
@@clientName(
  AccessControlLists.updateAdministrativeState,
  "SetAdministrativeState",
  "csharp"
);
@@clientName(
  ExternalNetworks.updateAdministrativeState,
  "SetAdministrativeState",
  "csharp"
);
@@clientName(
  ExternalNetworks.updateStaticRouteBfdAdministrativeState,
  "SetStaticRouteBfdAdministrativeState",
  "csharp"
);
@@clientName(
  InternalNetworks.updateAdministrativeState,
  "SetAdministrativeState",
  "csharp"
);
@@clientName(
  InternalNetworks.updateBgpAdministrativeState,
  "SetBgpAdministrativeState",
  "csharp"
);
@@clientName(
  InternalNetworks.updateStaticRouteBfdAdministrativeState,
  "SetStaticRouteBfdAdministrativeState",
  "csharp"
);
@@clientName(
  L2IsolationDomains.updateAdministrativeState,
  "SetAdministrativeState",
  "csharp"
);
@@clientName(
  L3IsolationDomains.updateAdministrativeState,
  "SetAdministrativeState",
  "csharp"
);
@@clientName(
  NetworkToNetworkInterconnects.updateNpbStaticRouteBfdAdministrativeState,
  "SetNpbStaticRouteBfdAdministrativeState",
  "csharp"
);
@@clientName(
  NetworkToNetworkInterconnects.updateAdministrativeState,
  "SetAdministrativeState",
  "csharp"
);
@@clientName(
  NetworkFabrics.commitConfiguration,
  "ApplyConfiguration",
  "csharp"
);
@@clientName(NetworkFabrics.deprovision, "Deactivate", "csharp");
@@clientName(NetworkFabrics.provision, "Activate", "csharp");
@@clientName(
  NetworkFabrics.refreshConfiguration,
  "ReloadConfiguration",
  "csharp"
);
@@clientName(NetworkFabrics.upgrade, "Upgrade", "csharp");
@@clientName(
  NetworkFabrics.updateInfraManagementBfdConfiguration,
  "SetInfraManagementBfdConfiguration",
  "csharp"
);
@@clientName(
  NetworkFabrics.updateWorkloadManagementBfdConfiguration,
  "SetWorkloadManagementBfdConfiguration",
  "csharp"
);
@@clientName(NetworkFabrics.getTopology, "RetrieveTopology", "csharp");
@@clientName(GetTopologyResponse, "NetworkFabricTopologyResult", "csharp");

// Keep integer-second wire encoding while exposing upgrade timeouts as TimeSpan in C#.
@encode(DurationKnownEncoding.seconds, int32)
scalar NetworkFabricTimeoutDuration extends duration;

// Disambiguate new 2026-01-15-preview resource, model, enum, and property names for C#.
@@clientName(Fabric, "PhysicalNetworkFabric", "csharp");
@@clientName(FabricProperties, "PhysicalNetworkFabricProperties", "csharp");
@@clientName(FabricPatch, "PhysicalNetworkFabricPatch", "csharp");
@@clientName(
  FabricPatchableProperties,
  "PhysicalNetworkFabricPatchProperties",
  "csharp"
);
@@alternateType(FabricProperties.controllerEndpoint, url, "csharp");
@@alternateType(FabricPatchableProperties.controllerEndpoint, url, "csharp");
@@clientName(
  FabricProperties.controllerCredentialRef,
  "ControllerCredentialId",
  "csharp"
);
@@clientName(
  FabricPatchableProperties.controllerCredentialRef,
  "ControllerCredentialId",
  "csharp"
);
@@clientName(
  FabricProperties.customerVnetId,
  "CustomerVirtualNetworkId",
  "csharp"
);
@@clientName(
  ConfigurationRegenerationType,
  "NetworkFabricConfigurationRegenerationType",
  "csharp"
);
@@clientName(ConnectivityModel, "EdgeConnectorConnectivityModel", "csharp");
@@clientName(ControllerType, "NetworkFabricControllerType", "csharp");
@@clientName(
  GenerateBaseConfiguration,
  "NetworkFabricBaseConfigurationGenerationState",
  "csharp"
);
@@clientName(ManagementMode, "NetworkFabricManagementMode", "csharp");
@@clientName(
  NetworkFabricRefreshDeviceTypes,
  "NetworkFabricRefreshDeviceType",
  "csharp"
);
@@clientName(NetworkFabricRefreshDeviceTypes.NPB, "Npb", "csharp");
@@clientName(OperationalState, "NetworkFabricOperationalState", "csharp");
@@clientName(OperationPolicy, "NetworkFabricOperationPolicy", "csharp");
@@clientName(
  PostUpgradeProfileProperties,
  "NetworkFabricDevicePostUpgradeProfile",
  "csharp"
);
@@clientName(
  PostUpgradeProfilePatchProperties,
  "NetworkFabricDevicePostUpgradeProfilePatch",
  "csharp"
);
@@clientName(
  RefreshConfigurationRequestProperties,
  "NetworkFabricRefreshConfigurationContent",
  "csharp"
);
@@clientName(
  RefreshConfigurationRequestProperties.generateBaseConfiguration,
  "BaseConfigurationGenerationState",
  "csharp"
);
@@clientName(
  UpgradeProfileProperties,
  "NetworkFabricDeviceUpgradeProfile",
  "csharp"
);
@@clientName(
  UpgradeProfilePropertiesPatchProperties,
  "NetworkFabricDeviceUpgradeProfilePatch",
  "csharp"
);
@@clientName(
  NetworkFabricProperties.upgradeProfile,
  "UpgradeProfiles",
  "csharp"
);
@@clientName(
  NetworkFabricPatchProperties.upgradeProfile,
  "UpgradeProfiles",
  "csharp"
);
@@clientName(InfraNetwork, "InfrastructureNetwork", "csharp");
@@clientName(
  InfraNetworkOptionalIp,
  "InfrastructureNetworkOptionalIP",
  "csharp"
);
@@clientName(PatchInfraNetwork, "InfrastructureNetworkPatch", "csharp");
@@clientName(
  PatchInfrastructureNetworks,
  "InfrastructureNetworksPatch",
  "csharp"
);
@@clientName(
  PatchInfrastructureServices,
  "InfrastructureServicesPatch",
  "csharp"
);
@@clientName(PatchPlatformProxy, "PlatformProxyPatch", "csharp");
@@clientName(InfrastructureNetworks.storageMgmt, "StorageManagement", "csharp");
@@clientName(
  PatchInfrastructureNetworks.storageMgmt,
  "StorageManagement",
  "csharp"
);
@@clientName(InfraNetwork.ipv4StartAddr, "IPv4StartAddress", "csharp");
@@clientName(InfraNetwork.ipv4EndAddr, "IPv4EndAddress", "csharp");
@@clientName(
  InfraNetworkOptionalIp.ipv4StartAddr,
  "IPv4StartAddress",
  "csharp"
);
@@clientName(InfraNetworkOptionalIp.ipv4EndAddr, "IPv4EndAddress", "csharp");
@@clientName(PatchInfraNetwork.ipv4StartAddr, "IPv4StartAddress", "csharp");
@@clientName(PatchInfraNetwork.ipv4EndAddr, "IPv4EndAddress", "csharp");
@@alternateType(
  PreUpgradeProfileProperties.maxEnteringMaintenanceTimeoutInSeconds,
  NetworkFabricTimeoutDuration,
  "csharp"
);
@@clientName(
  PreUpgradeProfileProperties.maxEnteringMaintenanceTimeoutInSeconds,
  "MaxEnteringMaintenanceTimeout",
  "csharp"
);
@@alternateType(
  PreUpgradeProfilePatchProperties.maxEnteringMaintenanceTimeoutInSeconds,
  NetworkFabricTimeoutDuration,
  "csharp"
);
@@clientName(
  PreUpgradeProfilePatchProperties.maxEnteringMaintenanceTimeoutInSeconds,
  "MaxEnteringMaintenanceTimeout",
  "csharp"
);
@@alternateType(
  PostUpgradeProfileProperties.maxExitingMaintenanceTimeoutInSeconds,
  NetworkFabricTimeoutDuration,
  "csharp"
);
@@clientName(
  PostUpgradeProfileProperties.maxExitingMaintenanceTimeoutInSeconds,
  "MaxExitingMaintenanceTimeout",
  "csharp"
);
@@alternateType(
  PostUpgradeProfileProperties.mlagReloadDelayTimeoutInSeconds,
  NetworkFabricTimeoutDuration,
  "csharp"
);
@@clientName(
  PostUpgradeProfileProperties.mlagReloadDelayTimeoutInSeconds,
  "MlagReloadDelayTimeout",
  "csharp"
);
@@alternateType(
  PostUpgradeProfilePatchProperties.maxExitingMaintenanceTimeoutInSeconds,
  NetworkFabricTimeoutDuration,
  "csharp"
);
@@clientName(
  PostUpgradeProfilePatchProperties.maxExitingMaintenanceTimeoutInSeconds,
  "MaxExitingMaintenanceTimeout",
  "csharp"
);
@@alternateType(
  PostUpgradeProfilePatchProperties.mlagReloadDelayTimeoutInSeconds,
  NetworkFabricTimeoutDuration,
  "csharp"
);
@@clientName(
  PostUpgradeProfilePatchProperties.mlagReloadDelayTimeoutInSeconds,
  "MlagReloadDelayTimeout",
  "csharp"
);
@@clientName(
  RoutePolicies.updateAdministrativeState,
  "SetAdministrativeState",
  "csharp"
);
@@clientName(NetworkTapRules.resync, "StartResync", "csharp");
@@clientName(NetworkTaps.resync, "StartResync", "csharp");
@@clientName(
  NetworkTaps.updateAdministrativeState,
  "SetAdministrativeState",
  "csharp"
);

@@clientName(
  Microsoft.ManagedNetworkFabric.IPAddressType,
  "IpAddressType",
  "java"
);

@@clientName(
  Microsoft.ManagedNetworkFabric.NetworkFabricProperties.fabricASN,
  "fabricAsn",
  "java"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.NetworkFabricPatchProperties.fabricASN,
  "fabricAsn",
  "java"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.BgpConfiguration.fabricASN,
  "fabricAsn",
  "java"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.BgpPatchConfiguration.fabricASN,
  "fabricAsn",
  "java"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.ExternalNetworkPropertiesOptionAProperties.fabricASN,
  "fabricAsn",
  "java"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.ExternalNetworkPatchPropertiesOptionAProperties.fabricASN,
  "fabricAsn",
  "java"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.OptionBLayer3Configuration.fabricASN,
  "fabricAsn",
  "java"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.OptionBLayer3ConfigurationPatchProperties.fabricASN,
  "fabricAsn",
  "java"
);

@@clientName(
  Microsoft.ManagedNetworkFabric.BgpConfiguration.peerASN,
  "peerAsn",
  "java"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.BgpPatchConfiguration.peerASN,
  "peerAsn",
  "java"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.ExternalNetworkPropertiesOptionAProperties.peerASN,
  "peerAsn",
  "java"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.ExternalNetworkPatchPropertiesOptionAProperties.peerASN,
  "peerAsn",
  "java"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.OptionBLayer3Configuration.peerASN,
  "peerAsn",
  "java"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.OptionBLayer3ConfigurationPatchProperties.peerASN,
  "peerAsn",
  "java"
);

@@clientName(
  Microsoft.ManagedNetworkFabric.NetworkDeviceProperties.hostName,
  "hostname",
  "java"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.NetworkDevicePatchableProperties.hostName,
  "hostname",
  "java"
);

@@clientName(
  Microsoft.ManagedNetworkFabric,
  "ManagedNetworkFabricMgmtClient",
  "python"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.StaticRouteRoutePolicy,
  "StaticRoutePolicy",
  "python"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.StaticRouteRoutePolicyPatch,
  "StaticRoutePolicyPatch",
  "python"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.L3IsolationDomainProperties.staticRouteRoutePolicy,
  "staticRoutePolicy",
  "python"
);
@@clientName(
  Microsoft.ManagedNetworkFabric.L3IsolationDomainPatchProperties.staticRouteRoutePolicy,
  "staticRoutePolicy",
  "python"
);
