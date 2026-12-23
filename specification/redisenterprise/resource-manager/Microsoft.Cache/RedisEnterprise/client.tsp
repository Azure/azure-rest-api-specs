import "@azure-tools/typespec-client-generator-core";
import "@azure-tools/typespec-azure-resource-manager";

import "./main.tsp";

using Azure.ClientGenerator.Core;
using Microsoft.Cache;

@@clientName(Microsoft.Cache, "RedisEnterpriseManagementClient", "javascript");
@@clientName(Microsoft.Cache, "RedisEnterpriseManagementClient", "python");

@@clientName(
  Azure.ResourceManager.CommonTypes.PrivateEndpointConnection,
  "ArmPrivateEndpointConnection",
  "python"
);

// csharp configurations
@@clientName(AccessKeys, "RedisEnterpriseDataAccessKeys", "csharp");
@@clientName(AccessKeyType, "RedisEnterpriseAccessKeyType", "csharp");
@@clientName(AofFrequency.OneS, "OneSecond", "csharp");
@@clientName(
  AzureCacheForRedisMigrationProperties.switchDns,
  "IsSwitchDns",
  "csharp"
);
@@clientName(
  AzureCacheForRedisMigrationProperties.skipDataMigration,
  "IsSkipDataMigration",
  "csharp"
);
@@clientName(
  AzureCacheForRedisMigrationProperties.forceMigrate,
  "IsForceMigrate",
  "csharp"
);
@@clientName(AofFrequency, "PersistenceSettingAofFrequency", "csharp");
@@clientName(Cluster, "RedisEnterpriseCluster", "csharp");
@@clientName(ClusteringPolicy, "RedisEnterpriseClusteringPolicy", "csharp");
@@clientName(ClusteringPolicy.OSSCluster, "OssCluster", "csharp");
@@clientName(ClusterList, "RedisEnterpriseClusterList", "csharp");
@@clientName(
  ClusterPropertiesEncryptionCustomerManagedKeyEncryption,
  "RedisEnterpriseCustomerManagedKeyEncryption",
  "csharp"
);
@@clientName(
  ClusterPropertiesEncryptionCustomerManagedKeyEncryptionKeyIdentity,
  "RedisEnterpriseCustomerManagedKeyEncryptionKeyIdentity",
  "csharp"
);
@@clientName(
  CmkIdentityType,
  "RedisEnterpriseCustomerManagedKeyIdentityType",
  "csharp"
);
@@clientName(Database, "RedisEnterpriseDatabase", "csharp");
@@clientName(DatabaseList, "RedisEnterpriseDatabaseList", "csharp");
@@clientName(
  DatabasePropertiesGeoReplication,
  "RedisEnterpriseDatabaseGeoReplication",
  "csharp"
);
@@clientName(EvictionPolicy, "RedisEnterpriseEvictionPolicy", "csharp");
@@clientName(EvictionPolicy.AllKeysLFU, "AllKeysLfu", "csharp");
@@clientName(EvictionPolicy.AllKeysLRU, "AllKeysLru", "csharp");
@@clientName(EvictionPolicy.VolatileLRU, "VolatileLru", "csharp");
@@clientName(EvictionPolicy.VolatileLFU, "VolatileLfu", "csharp");
@@clientName(EvictionPolicy.VolatileTTL, "VolatileTtl", "csharp");
@@clientName(
  ExportClusterParameters,
  "ExportRedisEnterpriseDatabaseContent",
  "csharp"
);
@@clientName(FirewallRule, "RedisEnterpriseFirewallRule", "csharp");
@@clientName(FlushParameters, "FlushRedisEnterpriseDatabaseContent", "csharp");
@@clientName(ForceLinkParameters, "ForceLinkContent", "csharp");
@@clientName(
  ForceUnlinkParameters,
  "ForceUnlinkRedisEnterpriseDatabaseContent",
  "csharp"
);
@@clientName(HighAvailability, "RedisEnterpriseHighAvailability", "csharp");
@@clientName(
  ImportClusterParameters,
  "ImportRedisEnterpriseDatabaseContent",
  "csharp"
);
@@clientName(LinkedDatabase, "RedisEnterpriseLinkedDatabase", "csharp");
@@clientName(LinkState, "RedisEnterpriseDatabaseLinkState", "csharp");
@@clientName(Module, "RedisEnterpriseModule", "csharp");
@@clientName(Migration, "RedisEnterpriseMigration", "csharp");
@@clientName(
  MaintenanceDayOfWeek,
  "RedisEnterpriseMaintenanceDayOfWeek",
  "csharp"
);
@@clientName(MaintenanceWindow, "RedisEnterpriseMaintenanceWindow", "csharp");
@@clientName(
  MaintenanceWindowType,
  "RedisEnterpriseMaintenanceWindowType",
  "csharp"
);
@@clientName(
  MigrationProperties,
  "RedisEnterpriseMigrationProperties",
  "csharp"
);
@@clientName(
  MigrationProperties.rollbackEligibleUntil,
  "RollbackEligibilityExpiresOn",
  "csharp"
);
@@clientName(
  MigrationProvisioningState,
  "RedisEnterpriseMigrationProvisioningState",
  "csharp"
);
@@clientName(
  MigrationRollbackReason,
  "RedisEnterpriseMigrationRollbackReason",
  "csharp"
);
@@clientName(
  MigrationValidationRequest,
  "RedisEnterpriseMigrationValidationRequestContent",
  "csharp"
);
@@clientName(
  MigrationUndoRequest,
  "RedisEnterpriseMigrationUndoContent",
  "csharp"
);
@@clientName(
  MigrationValidationResponse,
  "RedisEnterpriseMigrationValidationResponseResult",
  "csharp"
);
@@clientName(
  MigrationValidationRequest.skipDataMigration,
  "IsSkipDataMigration",
  "csharp"
);
@@clientName(
  MigrationValidationRequest.forceMigrate,
  "IsForceMigrate",
  "csharp"
);
@@clientName(
  MigrationValidationDisparity,
  "RedisEnterpriseMigrationValidationDisparity",
  "csharp"
);
@@clientName(
  MigrationValidationError,
  "RedisEnterpriseMigrationValidationError",
  "csharp"
);
@@clientName(
  MigrationValidationWarning,
  "RedisEnterpriseMigrationValidationWarning",
  "csharp"
);
@@clientName(OperationStatus, "RedisEnterpriseOperationStatus", "csharp");
@@clientName(OperationStatus.error, "ErrorResponse", "csharp");
@@clientName(OperationStatus.startTime, "StartOn", "csharp");
@@clientName(OperationStatus.endTime, "EndOn", "csharp");
@@clientName(Persistence.aofEnabled, "IsAofEnabled", "csharp");
@@clientName(Persistence.rdbEnabled, "IsRdbEnabled", "csharp");
@@clientName(Persistence, "RedisPersistenceSettings", "csharp");
@@clientName(
  PrivateEndpointConnection,
  "RedisEnterprisePrivateEndpointConnection",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.PrivateEndpointConnectionProperties.privateLinkServiceConnectionState,
  "ConnectionState",
  "csharp"
);
@@clientName(Protocol.Plaintext, "PlainText", "csharp");
@@clientName(Protocol, "RedisEnterpriseClientProtocol", "csharp");
@@clientName(ProvisioningState, "RedisEnterpriseProvisioningStatus", "csharp");
@@clientName(
  PublicNetworkAccess,
  "RedisEnterprisePublicNetworkAccess",
  "csharp"
);
@@clientName(RdbFrequency.TwelveH, "TwelveHours", "csharp");
@@clientName(RdbFrequency.OneH, "OneHour", "csharp");
@@clientName(RdbFrequency.SixH, "SixHours", "csharp");
@@clientName(RdbFrequency, "PersistenceSettingRdbFrequency", "csharp");
@@clientName(RedundancyMode, "RedisEnterpriseRedundancyMode", "csharp");
@@clientName(
  RegenerateKeyParameters,
  "RedisEnterpriseRegenerateKeyContent",
  "csharp"
);
@@clientName(ResourceState, "RedisEnterpriseClusterResourceState", "csharp");
@@clientName(Sku, "RedisEnterpriseSku", "csharp");
@@clientName(SkuName, "RedisEnterpriseSkuName", "csharp");
@@clientName(SkuDetails, "RedisEnterpriseSkuDetails", "csharp");
@@clientName(SkuDetailsList, "RedisEnterpriseSkuDetailsList", "csharp");
@@clientName(TlsVersion, "RedisEnterpriseTlsVersion", "csharp");
@@clientName(
  TlsVersion.One0,
  Azure.ClientGenerator.Core.exact("Tls1_0"),
  "csharp"
);
@@clientName(
  TlsVersion.One1,
  Azure.ClientGenerator.Core.exact("Tls1_1"),
  "csharp"
);
@@clientName(
  TlsVersion.One2,
  Azure.ClientGenerator.Core.exact("Tls1_2"),
  "csharp"
);
@@clientName(
  OperationsStatusOperationGroup.get,
  "GetRedisEnterpriseOperationsStatus",
  "csharp"
);
@@clientName(
  Clusters.listByCluster,
  "GetPrivateLinkResourcesByCluster",
  "csharp"
);
@@alternateType(MaintenanceWindow.duration, duration, "csharp");
@@alternateType(
  AccessPolicyAssignmentPropertiesUser.objectId,
  Azure.Core.uuid,
  "csharp"
);
@@alternateType(
  ClusterPropertiesEncryptionCustomerManagedKeyEncryptionKeyIdentity.userAssignedIdentityResourceId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(LinkedDatabase.id, Azure.Core.armResourceIdentifier, "csharp");
@@alternateType(
  ForceUnlinkParameters.ids,
  Azure.Core.armResourceIdentifier[],
  "csharp"
);
@@alternateType(OperationStatus.id, Azure.Core.armResourceIdentifier, "csharp");
@@alternateType(OperationStatus.startTime, utcDateTime, "csharp");
@@alternateType(OperationStatus.endTime, utcDateTime, "csharp");
@@alternateType(ExportClusterParameters.sasUri, url, "csharp");
@@alternateType(
  ClusterPropertiesEncryptionCustomerManagedKeyEncryption.keyEncryptionKeyUrl,
  url,
  "csharp"
);
// `RedisEnterprise` configured in `back-compatible` has a namespace name conflict, so it is reconfigured here.
@@clientLocation(Clusters.get, "RedisEnterpriseCluster", "csharp");
@@clientLocation(Clusters.create, "RedisEnterpriseCluster", "csharp");
@@clientLocation(Clusters.update, "RedisEnterpriseCluster", "csharp");
@@clientLocation(Clusters.delete, "RedisEnterpriseCluster", "csharp");
@@clientLocation(
  Clusters.listByResourceGroup,
  "RedisEnterpriseCluster",
  "csharp"
);
@@clientLocation(Clusters.list, "RedisEnterpriseCluster", "csharp");
@@clientLocation(
  Clusters.listSkusForScaling,
  "RedisEnterpriseCluster",
  "csharp"
);

// Preserve provisioning metadata from the reflection-based generator.
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Name constraints for provisioning compatibility"
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "Name constraints for provisioning compatibility"
@@clientOption(
  Cluster,
  "resource-name-constraint",
  #{ minLength: 1, maxLength: 60, pattern: "^[a-zA-Z0-9-]+$" },
  "csharp"
);

#suppress "@azure-tools/typespec-client-generator-core/client-option" "Name constraints for provisioning compatibility"
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "Name constraints for provisioning compatibility"
@@clientOption(
  Database,
  "resource-name-constraint",
  #{ minLength: 1, maxLength: 60, pattern: "^[a-zA-Z0-9-]+$" },
  "csharp"
);

#suppress "@azure-tools/typespec-client-generator-core/client-option" "Name constraints for provisioning compatibility"
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "Name constraints for provisioning compatibility"
@@clientOption(
  AccessPolicyAssignment,
  "resource-name-constraint",
  #{ minLength: 1, maxLength: 60, pattern: "^[a-zA-Z0-9]+$" },
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
@@Legacy.flattenProperty(
  Azure.ResourceManager.CommonTypes.PrivateLinkResource.properties,
  "csharp,javascript"
);
@@clientName(
  DatabasePropertiesGeoReplication,
  "DatabaseCommonPropertiesGeoReplication",
  "javascript"
);
@@clientName(DatabaseProperties, "DatabaseCommonProperties", "javascript");
@@clientName(
  ClusterPropertiesEncryptionCustomerManagedKeyEncryptionKeyIdentity,
  "ClusterCommonPropertiesEncryptionCustomerManagedKeyEncryptionKeyIdentity",
  "javascript"
);
@@clientName(
  ClusterPropertiesEncryptionCustomerManagedKeyEncryption,
  "ClusterCommonPropertiesEncryptionCustomerManagedKeyEncryption",
  "javascript"
);
@@clientName(
  ClusterPropertiesEncryption,
  "ClusterCommonPropertiesEncryption",
  "javascript"
);
@@clientName(ClusterProperties, "ClusterCommonProperties", "javascript");
@@clientName(
  Azure.ResourceManager.Legacy.ManagedServiceIdentityType.SystemAndUserAssigned,
  "SystemAssignedUserAssigned",
  "javascript,go"
);
@@clientName(
  Azure.ResourceManager.Legacy.ManagedServiceIdentityV4,
  "ManagedServiceIdentity",
  "javascript,python,go"
);

// java compatibility mitigations
@@clientName(
  Azure.ResourceManager.Legacy.ManagedServiceIdentityV4,
  "ManagedServiceIdentity",
  "java"
);
@@clientName(ClusterCreateProperties, "ClusterProperties", "java");
@@clientName(ClusterProperties, "ClusterCommonProperties", "java");
@@clientName(DatabaseProperties, "DatabaseCommonProperties", "java");
@@clientName(ClusterProperties.hostName, "hostname", "java");
@@clientName(TlsVersion.One0, "ONE_ZERO", "java");
@@clientName(TlsVersion.One1, "ONE_ONE", "java");
@@clientName(TlsVersion.One2, "ONE_TWO", "java");
@@clientName(RdbFrequency.TwelveH, "ONE_TWOH", "java");
@@clientName(
  Azure.ResourceManager.Legacy.ManagedServiceIdentityType.SystemAndUserAssigned,
  "SYSTEM_ASSIGNED_USER_ASSIGNED",
  "java,python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Existing usage of legacy type"
@@Legacy.flattenProperty(
  Azure.ResourceManager.CommonTypes.PrivateLinkResource.properties,
  "java"
);
@@clientName(
  Microsoft.Cache.SourceType,
  "RedisEnterpriseMigrationSourceType",
  "csharp"
);
