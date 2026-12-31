import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.EventHub;

@@clientName(
  Microsoft.EventHub,
  "EventHubManagementClient",
  "python,javascript,java"
);

// Fix TLS version naming changes for Go SDK backward compatibility
@@clientName(TlsVersion.`1.0`, "One0", "go");
@@clientName(TlsVersion.`1.1`, "One1", "go");
@@clientName(TlsVersion.`1.2`, "One2", "go");
@@clientName(TlsVersion.`1.3`, "One3", "go");

// Fix field naming changes for Go SDK backward compatibility
@@clientName(
  RetentionDescription.minCompactionLagTimeInMinutes,
  "MinCompactionLagInMins",
  "go"
);

// csharp configuration
@@clientName(
  Microsoft.EventHub.EventHubs,
  "EventHubAuthorizationRule",
  "csharp"
);
@@clientName(
  AuthorizationRules,
  "EventHubsNamespaceAuthorizationRule",
  "csharp"
);
@@clientName(
  DisasterRecoveryConfigs,
  "EventHubsDisasterRecoveryAuthorizationRule",
  "csharp"
);
@@clientName(
  PrivateEndpointConnection,
  "EventHubsPrivateEndpointConnection",
  "csharp"
);
@@clientName(Clusters.configurationGet, "GetConfiguration", "csharp");
@@clientName(
  EHNamespaces.privateLinkResourcesGet,
  "GetPrivateLinkResources",
  "csharp"
);
@@clientName(NetworkRuleSets.getNetworkRuleSet, "GetNetworkRuleSet", "csharp");
@@clientName(
  NetworkRuleSets.listNetworkRuleSet,
  "ListNetworkRuleSets",
  "csharp"
);
@@clientName(EHNamespaces.failover, "FailOver", "csharp");
@@clientName(
  EHNamespaces.checkNameAvailability,
  "CheckEventHubsDisasterRecoveryNameAvailability",
  "csharp"
);
@@clientName(
  NamespacesOperationGroup.checkNameAvailability,
  "CheckEventHubsNamespaceNameAvailability",
  "csharp"
);
@@clientName(
  ClustersOperationGroup.listAvailableClusterRegion,
  "GetAvailableClusterRegionClusters",
  "csharp"
);
@@clientName(Clusters.patch, "PatchConfiguration", "csharp");
@@clientName(CaptureIdentity.type, "IdentityType", "csharp");
@@clientName(NWRuleSetIpRules.ipMask, "IPMask", "csharp");
@@clientName(
  PrivateEndpointConnectionProperties.privateLinkServiceConnectionState,
  "ConnectionState",
  "csharp"
);
@@clientName(Encryption.keySource, "KeySource", "csharp");
@@clientName(SchemaType, "EventHubsSchemaType", "csharp");
@@clientName(SchemaCompatibility, "EventHubsSchemaCompatibility", "csharp");
@@clientName(ClusterProperties.createdAt, "CreatedOn", "csharp");
@@alternateType(ClusterProperties.createdAt, utcDateTime, "csharp");
@@clientName(ClusterProperties.updatedAt, "UpdatedOn", "csharp");
@@alternateType(ClusterProperties.updatedAt, utcDateTime, "csharp");
@@alternateType(
  EHNamespaceProperties.clusterArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@clientName(DefaultAction, "EventHubsNetworkRuleSetDefaultAction", "csharp");
@@clientName(
  PublicNetworkAccessFlag,
  "EventHubsPublicNetworkAccessFlag",
  "csharp"
);
@@clientName(NWRuleSetIpRules, "EventHubsNetworkRuleSetIPRules", "csharp");
@@clientName(NetworkRuleIPAction, "EventHubsNetworkRuleIPAction", "csharp");
@@clientName(
  NWRuleSetVirtualNetworkRules,
  "EventHubsNetworkRuleSetVirtualNetworkRules",
  "csharp"
);
@@clientName(
  EndPointProvisioningState,
  "EventHubsPrivateEndpointConnectionProvisioningState",
  "csharp"
);
@@clientName(
  ConnectionState,
  "EventHubsPrivateLinkServiceConnectionState",
  "csharp"
);
@@clientName(
  PrivateLinkConnectionStatus,
  "EventHubsPrivateLinkConnectionStatus",
  "csharp"
);
@@clientName(ProvisioningState, "EventHubsClusterProvisioningState", "csharp");
@@clientName(CleanupPolicyRetentionDescription.Compact, "Compaction", "csharp");
@@alternateType(
  NetworkSecurityPerimeterConfigurationProperties.sourceResourceId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@clientName(
  ApplicationGroupPolicy,
  "EventHubsApplicationGroupPolicy",
  "csharp"
);
@@clientName(
  ApplicationGroupPolicy.type,
  "ApplicationGroupPolicyType",
  "csharp"
);
@@clientName(
  RegenerateAccessKeyParameters,
  "EventHubsRegenerateAccessKeyContent",
  "csharp"
);
@@clientName(KeyType, "EventHubsAccessKeyType", "csharp");
@@clientName(ArmDisasterRecovery, "EventHubsDisasterRecovery", "csharp");
@@clientName(
  ProvisioningStateDR,
  "EventHubsDisasterRecoveryProvisioningState",
  "csharp"
);
@@clientName(RoleDisasterRecovery, "EventHubsDisasterRecoveryRole", "csharp");
@@clientName(Eventhub, "EventHub", "csharp");
@@clientName(Destination, "EventHubDestination", "csharp");
@@alternateType(
  DestinationProperties.storageAccountResourceId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@clientName(
  CheckNameAvailabilityParameter,
  "EventHubsNameAvailabilityContent",
  "csharp"
);
@@clientName(
  CheckNameAvailabilityResult,
  "EventHubsNameAvailabilityResult",
  "csharp"
);
@@clientName(UnavailableReason, "EventHubsNameUnavailableReason", "csharp");
@@clientName(FailOver, "EventHubsNamespaceFailover", "csharp");
@@clientName(
  GeoDataReplicationProperties,
  "EventHubsNamespaceGeoDataReplicationProperties",
  "csharp"
);
@@clientName(GeoDRRoleType, "EventHubsNamespaceGeoDrRoleType", "csharp");
@@alternateType(
  NamespaceReplicaLocation.clusterArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@clientName(Mode, "EventHubsConfidentialComputeMode", "csharp");
@@clientName(TimestampType, "EventHubsTimestampType", "csharp");
@@clientName(
  NamespaceReplicaLocation,
  "EventHubsNamespaceReplicaLocation",
  "csharp"
);
@@clientName(
  NetworkRuleSetListResult,
  "EventHubsNetworkRuleSetListResult",
  "csharp"
);
@@clientName(ErrorDetail, "EventHubsErrorDetail", "csharp");
@@clientName(ErrorDetail, "EventHubsErrorDetail", "java");
@@clientName(ErrorAdditionalInfo, "EventHubsErrorAdditionalInfo", "csharp");
@@clientName(ErrorAdditionalInfo, "EventHubsErrorAdditionalInfo", "java");
@@clientName(ErrorResponse, "EventHubsErrorResponse", "csharp");
@@clientName(ErrorResponse, "EventHubsErrorResponse", "java");

// java naming mitigations
@@clientName(NetworkRuleIPAction, "NetworkRuleIpAction", "java");
@@clientName(SchemaGroupProperties.eTag, "etag", "java");
@@clientLocation(
  NetworkSecurityPerimeterConfigurations.list,
  "NetworkSecurityPerimeterConfigurations",
  "java"
);

@@alternateType(
  DestinationProperties.dataLakeSubscriptionId,
  Azure.Core.uuid,
  "java"
);

@@clientName(TlsVersion, "EventHubsTlsVersion", "csharp");
@@clientName(
  TlsVersion.`1.0`,
  Azure.ClientGenerator.Core.exact("Tls1_0"),
  "csharp"
);
@@clientName(
  TlsVersion.`1.1`,
  Azure.ClientGenerator.Core.exact("Tls1_1"),
  "csharp"
);
@@clientName(
  TlsVersion.`1.2`,
  Azure.ClientGenerator.Core.exact("Tls1_2"),
  "csharp"
);
@@clientName(
  TlsVersion.`1.3`,
  Azure.ClientGenerator.Core.exact("Tls1_3"),
  "csharp"
);
@@clientName(PublicNetworkAccess, "EventHubsPublicNetworkAccess", "csharp");
@@clientName(
  ProvisioningIssueProperties,
  "EventHubsProvisioningIssueProperties",
  "csharp"
);
@@clientName(ProvisioningIssue, "EventHubsProvisioningIssue", "csharp");
@@usage(ProvisioningIssue, Usage.input, "csharp");
@@clientName(MetricId, "EventHubsMetricId", "csharp");
@@clientName(
  NetworkSecurityPerimeter,
  "EventHubsNetworkSecurityPerimeter",
  "csharp"
);
@@clientName(
  NetworkSecurityPerimeterConfiguration,
  "EventHubsNetworkSecurityPerimeterConfiguration",
  "csharp"
);
@@clientName(
  NetworkSecurityPerimeterConfigurationPropertiesProfile,
  "EventHubsNetworkSecurityPerimeterConfigurationPropertiesProfile",
  "csharp"
);
@@clientName(
  NetworkSecurityPerimeterConfigurationPropertiesResourceAssociation,
  "EventHubsNetworkSecurityPerimeterConfigurationPropertiesResourceAssociation",
  "csharp"
);
@@clientName(
  NetworkSecurityPerimeterConfigurationProvisioningState,
  "EventHubsNetworkSecurityPerimeterConfigurationProvisioningState",
  "csharp"
);
@@clientName(
  NspAccessRuleDirection,
  "EventHubsNspAccessRuleDirection",
  "csharp"
);
@@clientName(
  NspAccessRuleProperties,
  "EventHubsNspAccessRuleProperties",
  "csharp"
);
@@clientName(
  ResourceAssociationAccessMode,
  "EventHubsResourceAssociationAccessMode",
  "csharp"
);
@@clientName(ClusterSku, "EventHubsClusterSku", "csharp");
@@clientName(ClusterSkuName, "EventHubsClusterSkuName", "csharp");
@@clientName(NetworkRuleSet, "EventHubsNetworkRuleSet", "csharp");
@@clientName(Encryption, "EventHubsEncryption", "csharp");
@@clientName(KeyVaultProperties, "EventHubsKeyVaultProperties", "csharp");
@@clientName(CaptureIdentity, "EventHubsCaptureIdentity", "csharp");
@@clientName(CaptureIdentityType, "EventHubsCaptureIdentityType", "csharp");
@@clientName(ThrottlingPolicy, "EventHubsThrottlingPolicy", "csharp");
@@clientName(ApplicationGroup, "EventHubsApplicationGroup", "csharp");
@@clientName(AuthorizationRule, "EventHubsAuthorizationRule", "csharp");
@@clientName(AccessKeys, "EventHubsAccessKeys", "csharp");
@@clientName(AccessRights, "EventHubsAccessRight", "csharp");
@@clientName(ConsumerGroup, "EventHubsConsumerGroup", "csharp");
@@clientName(SchemaGroup, "EventHubsSchemaGroup", "csharp");

// 2026-07-01-preview: align the Fabric shortcut and upgrade preference types with the
// "EventHubs" prefix used by every other public model in this package.
@@clientName(FabricShortcut, "EventHubsFabricShortcut", "csharp");
@@clientName(
  FabricShortcutProperties,
  "EventHubsFabricShortcutProperties",
  "csharp"
);
@@clientName(
  FabricShortcutConfiguration,
  "EventHubsFabricShortcutConfiguration",
  "csharp"
);
@@clientName(FabricShortcutStatus, "EventHubsFabricShortcutStatus", "csharp");
@@clientName(FabricShortcutType, "EventHubsFabricShortcutType", "csharp");
@@clientName(UpgradePreferences, "EventHubsUpgradePreferences", "csharp");
@@clientName(
  UpgradePreferencesProperties,
  "EventHubsUpgradePreferencesProperties",
  "csharp"
);
@@clientName(
  UpgradePreferenceDayOfWeek,
  "EventHubsUpgradePreferenceDayOfWeek",
  "csharp"
);
@@clientName(MaintenanceWindow, "EventHubsMaintenanceWindow", "csharp");
@@clientName(ExceptionWindow, "EventHubsExceptionWindow", "csharp");
@@clientName(ExceptionWindowAction, "EventHubsExceptionWindowAction", "csharp");
@@clientName(UpgradeStatus, "EventHubsUpgradeStatus", "csharp");
@@clientName(ExceptionWindow.date, "DateOn", "csharp");
@@clientName(UpgradeStatus.pendingUpgrade, "HasPendingUpgrade", "csharp");
@@clientName(UpgradeStatus.inProgress, "IsInProgress", "csharp");
@@clientName(FailOverProperties.force, "IsForced", "csharp");
@@usage(ClusterQuotaConfigurationProperties, Usage.input, "csharp");
@@usage(CheckNameAvailabilityParameter, Usage.input | Usage.output, "csharp");
@@usage(FailOver, Usage.input | Usage.output, "csharp");
@@usage(
  NspAccessRulePropertiesSubscriptionsItem,
  Usage.input | Usage.output,
  "csharp"
);

// Preserve the resource name constraints emitted by the reflection-based provisioning generator.
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Name constraints for provisioning compatibility"
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "Name constraints for provisioning compatibility"
@@clientOption(
  EventHubsCluster,
  "resource-name-constraint",
  #{ minLength: 6, maxLength: 50, pattern: "^[a-zA-Z0-9-]+$" },
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Name constraints for provisioning compatibility"
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "Name constraints for provisioning compatibility"
@@clientOption(
  EventHubsNamespace,
  "resource-name-constraint",
  #{ minLength: 1, maxLength: 256, pattern: "^[a-zA-Z0-9._-]+$" },
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Name constraints for provisioning compatibility"
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "Name constraints for provisioning compatibility"
@@clientOption(
  AuthorizationRule,
  "resource-name-constraint",
  #{ minLength: 1, maxLength: 50, pattern: "^[a-zA-Z0-9._-]+$" },
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Name constraints for provisioning compatibility"
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "Name constraints for provisioning compatibility"
@@clientOption(
  ConsumerGroup,
  "resource-name-constraint",
  #{ minLength: 1, maxLength: 50, pattern: "^[a-zA-Z0-9._-]+$" },
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Name constraints for provisioning compatibility"
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "Name constraints for provisioning compatibility"
@@clientOption(
  ArmDisasterRecovery,
  "resource-name-constraint",
  #{ minLength: 6, maxLength: 50, pattern: "^[a-zA-Z0-9-]+$" },
  "csharp"
);

// Mark list operations as pageable for C# backward compatibility
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility with pageable list operations"
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  Clusters.listNamespaces,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility with pageable list operations"
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  ClustersOperationGroup.listAvailableClusterRegion,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility with pageable list operations"
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  EHNamespaces.privateLinkResourcesGet,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility with pageable list operations"
@@Azure.ClientGenerator.Core.Legacy.markAsPageable(
  NetworkSecurityPerimeterConfigurations.list,
  "csharp"
);
@@clientLocation(
  AuthorizationRules.getAuthorizationRule,
  AuthorizationRules,
  "csharp"
);
@@clientLocation(
  AuthorizationRules.createOrUpdateAuthorizationRule,
  AuthorizationRules,
  "csharp"
);
@@clientLocation(
  AuthorizationRules.deleteAuthorizationRule,
  AuthorizationRules,
  "csharp"
);
@@clientLocation(
  AuthorizationRules.listAuthorizationRules,
  AuthorizationRules,
  "csharp"
);
@@clientLocation(AuthorizationRules.listKeys, AuthorizationRules, "csharp");
@@clientLocation(
  AuthorizationRules.regenerateKeys,
  AuthorizationRules,
  "csharp"
);
@@alternateType(AuthorizationRule.location, Azure.Core.azureLocation, "csharp");
@@alternateType(Cluster.location, Azure.Core.azureLocation, "csharp");
@@alternateType(EHNamespace.location, Azure.Core.azureLocation, "csharp");
@@alternateType(Eventhub.location, Azure.Core.azureLocation, "csharp");
@@alternateType(FabricShortcut.location, Azure.Core.azureLocation, "csharp");
@@alternateType(ConsumerGroup.location, Azure.Core.azureLocation, "csharp");
@@alternateType(ApplicationGroup.location, Azure.Core.azureLocation, "csharp");
@@alternateType(SchemaGroup.location, Azure.Core.azureLocation, "csharp");
@@alternateType(NetworkRuleSet.location, Azure.Core.azureLocation, "csharp");
@@alternateType(
  PrivateEndpointConnection.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  NetworkSecurityPerimeterConfiguration.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(AvailableCluster.location, Azure.Core.azureLocation, "csharp");
@@alternateType(
  NetworkSecurityPerimeter.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  ArmDisasterRecovery.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  EHNamespace.identity,
  Azure.ResourceManager.CommonTypes.ManagedServiceIdentity,
  "csharp"
);
@@alternateType(KeyVaultProperties.keyVaultUri, url, "csharp");
@@alternateType(
  DestinationProperties.dataLakeSubscriptionId,
  Azure.Core.uuid,
  "csharp"
);
@@alternateType(SchemaGroupProperties.eTag, Azure.Core.eTag, "csharp");
@@alternateType(
  FailOverProperties.primaryLocation,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  EHNamespaceIdListResult.value,
  Azure.ResourceManager.Models.SubResource[],
  "csharp"
);
@@clientName(NetworkRuleSetProperties.ipRules, "IPRules", "csharp");
@@clientName(IpAddressType, "EventHubsIPAddressType", "csharp");
@@clientName(EHNamespaceProperties.ipAddressType, "IPAddressType", "csharp");
@@clientName(NamespaceReplicaLocation.roleType, "RoleType", "csharp");
@@clientName(
  NspAccessRulePropertiesSubscriptionsItem,
  "EventHubsNspAccessRulePropertiesSubscriptionsItem",
  "csharp"
);
@@clientName(
  NspAccessRulePropertiesSubscriptionsItem.id,
  "SubscriptionId",
  "csharp"
);
@@alternateType(
  Azure.ResourceManager.CommonTypes.Resource.id,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(PrivateEndpoint.id, Azure.Core.armResourceIdentifier, "csharp");
@@alternateType(Subnet.id, Azure.Core.armResourceIdentifier, "csharp");
@@alternateType(
  NspAccessRuleProperties.subscriptions,
  Azure.ResourceManager.Models.SubResource[],
  "csharp"
);
@@alternateType(Cluster, EventHubsCluster, "csharp");
@@alternateType(EHNamespace, EventHubsNamespace, "csharp");
@@alternateType(EntityStatus, EventHubEntityStatus, "csharp");
@@alternateType(NspAccessRule, EventHubsNspAccessRule, "csharp");
@@alternateType(
  PrivateLinkResource,
  EventHubsPrivateLinkResourceData,
  "csharp"
);
@@alternateType(Encryption.keySource, EventHubsKeySource, "csharp");

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility - flatten properties for C# SDK"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  EventHubsCluster.properties,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility - flatten properties for C# SDK"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  EventHubsNamespace.properties,
  "csharp"
);

// Custom models to ensure C# resource classes inherit TrackedResourceData
namespace Microsoft.EventHub {
  /**
   * Single Event Hubs Cluster resource in List or Get operations.
   */
  model EventHubsCluster
    is Azure.ResourceManager.TrackedResource<ClusterProperties> {
    ...Azure.ResourceManager.ResourceNameParameter<
      Resource = Cluster,
      KeyName = "clusterName",
      SegmentName = "clusters",
      NamePattern = ""
    >;
    ...OmitProperties<
      Cluster,
      "id" | "name" | "type" | "properties" | "location"
    >;
  }

  /**
   * Single Namespace item in List or Get Operation
   */
  model EventHubsNamespace
    is Azure.ResourceManager.TrackedResource<EHNamespaceProperties> {
    ...Azure.ResourceManager.ResourceNameParameter<
      Resource = EHNamespace,
      KeyName = "namespaceName",
      SegmentName = "namespaces",
      NamePattern = "^[a-zA-Z][a-zA-Z0-9-]{6,50}[a-zA-Z0-9]$"
    >;
    ...OmitProperties<
      Cluster,
      "id" | "name" | "type" | "properties" | "location" | "identity" | "sku"
    >;

    /**
     * Properties of sku resource
     */
    #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "This property is an existing envelope property from the original OpenAPI specification and cannot be changed without breaking compatibility."
    sku?: Sku;

    /**
     * Properties of BYOK Identity description
     */
    #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "This property is an existing envelope property from the original OpenAPI specification and cannot be changed without breaking compatibility."
    identity?: Azure.ResourceManager.CommonTypes.ManagedServiceIdentity;
  }

  /**
   * Information of Access Rule in Network Profile
   */
  #suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "Maintaining inheritance structure from the original OpenAPI specification to preserve backward compatibility."
  model EventHubsNspAccessRule
    extends Azure.ResourceManager.CommonTypes.Resource {
    ...OmitProperties<NspAccessRule, "id" | "name" | "type">;
  }

  /**
   * Information of the private link resource.
   */
  #suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "Maintaining inheritance structure from the original OpenAPI specification to preserve backward compatibility."
  model EventHubsPrivateLinkResourceData
    extends Azure.ResourceManager.CommonTypes.Resource {
    ...OmitProperties<PrivateLinkResource, "id" | "name" | "type">;
  }

  /**
   * Enumerates the possible values for the status of the Event Hub.
   */
  #suppress "@azure-tools/typespec-azure-core/no-enum" "This is a fixed enum from the original OpenAPI specification. Changing to an extensible union would be a breaking change for existing clients."
  enum EventHubEntityStatus {
    /**
     * Unknown
     */
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
    Unknown,

    /**
     * Active
     */
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
    Active,

    /**
     * Disabled
     */
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
    Disabled,

    /**
     * Restoring
     */
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
    Restoring,

    /**
     * SendDisabled
     */
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
    SendDisabled,

    /**
     * ReceiveDisabled
     */
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
    ReceiveDisabled,

    /**
     * Creating
     */
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
    Creating,

    /**
     * Deleting
     */
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
    Deleting,

    /**
     * Renaming
     */
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
    Renaming,
  }

  /**
   * Enumerates the possible value of keySource for Encryption
   */
  union EventHubsKeySource {
    string,
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "The enum value name is self-descriptive and does not require additional documentation."
    `Microsoft.KeyVault`: "Microsoft.KeyVault",
  }
}

#suppress "@azure-tools/typespec-client-generator-core/client-option" "RBAC roles for provisioning"
@@clientOption(
  EventHubsCluster,
  "resource-rbac-roles",
  #{
    AzureEventHubsDataOwner: "f526a384-b230-433a-b45c-95f59c4a2dec",
    AzureEventHubsDataReceiver: "a638d3c7-ab3a-418d-83e6-5f17a39d4fde",
    AzureEventHubsDataSender: "2b629674-e913-4c01-ae53-ef4638d8f975",
    SchemaRegistryContributor: "5dffeca3-4936-4216-b2bc-10343a5abb25",
    SchemaRegistryReader: "2c56ea50-c6b3-40a6-83c0-9d98858bc7d2",
  },
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "RBAC roles for provisioning"
@@clientOption(
  EventHubsNamespace,
  "resource-rbac-roles",
  #{
    AzureEventHubsDataOwner: "f526a384-b230-433a-b45c-95f59c4a2dec",
    AzureEventHubsDataReceiver: "a638d3c7-ab3a-418d-83e6-5f17a39d4fde",
    AzureEventHubsDataSender: "2b629674-e913-4c01-ae53-ef4638d8f975",
    SchemaRegistryContributor: "5dffeca3-4936-4216-b2bc-10343a5abb25",
    SchemaRegistryReader: "2c56ea50-c6b3-40a6-83c0-9d98858bc7d2",
  },
  "csharp"
);

// We add this model in this namespace in order to replace some models with this model via alternateType decorator
namespace Azure.ResourceManager.Models {
  /** Represents a reference to an existing resource by its id. */
  model SubResource {
    /** The resource id. */
    id?: Azure.Core.armResourceIdentifier;
  }
}
