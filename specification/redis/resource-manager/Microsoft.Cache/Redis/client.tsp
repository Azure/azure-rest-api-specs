import "@azure-tools/typespec-client-generator-core";
import "./main.tsp";
using Azure.ClientGenerator.Core;
using Microsoft.Cache;

@@clientName(Microsoft.Cache, "RedisManagementClient", "python");
@@clientName(Microsoft.Cache, "RedisManagementClient", "javascript");
@@clientName(Microsoft.Cache.TlsVersion.`1.0`, "One0", "javascript");
@@clientName(Microsoft.Cache.TlsVersion.`1.1`, "One1", "javascript");
@@clientName(Microsoft.Cache.TlsVersion.`1.2`, "One2", "javascript");

// Go SDK specific customizations to resolve breaking changes
// Fix TLS version naming (Pattern: Naming Changes with Numbers)
@@clientName(Microsoft.Cache.TlsVersion.`1.0`, "One0", "go");
@@clientName(Microsoft.Cache.TlsVersion.`1.1`, "One1", "go");
@@clientName(Microsoft.Cache.TlsVersion.`1.2`, "One2", "go");
@@clientName(Microsoft.Cache.RedisResource, "ResourceInfo", "go");

// Python SDK specific customizations to resolve breaking changes
@@clientName(Microsoft.Cache.TlsVersion.`1.0`, "ONE0", "python");
@@clientName(Microsoft.Cache.TlsVersion.`1.1`, "ONE1", "python");
@@clientName(Microsoft.Cache.TlsVersion.`1.2`, "ONE2", "python");

// Service definition is wrong
@@alternateType(
  Microsoft.Cache.RedisCommonPropertiesRedisConfiguration,
  RedisCommonPropertiesRedisConfigurationRecordString,
  "java"
);
/**
 * All Redis Settings. Few possible keys: rdb-backup-enabled,rdb-storage-connection-string,rdb-backup-frequency,maxmemory-delta, maxmemory-policy,notify-keyspace-events, aof-backup-enabled, aof-storage-connection-string-0, aof-storage-connection-string-1 etc.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Preserve the existing RedisCommonPropertiesRedisConfigurationRecordString additional-properties contract for backward compatibility."
model RedisCommonPropertiesRedisConfigurationRecordString {
  ...Record<string>;
  ...RedisCommonPropertiesRedisConfigurationProperties;
}

// Java SDK specific customizations to resolve breaking changes
@@clientName(
  RedisCommonPropertiesRedisConfiguration,
  "RedisConfiguration",
  "java"
);
@@clientName(
  RedisCommonPropertiesRedisConfigurationRecordString,
  "RedisConfiguration",
  "java"
);
@@clientName(RedisCreateProperties.staticIP, "staticIp", "java");
@@clientName(RedisProperties.hostName, "hostname", "java");
@@clientName(ImportRDBParameters, "ImportRdbParameters", "java");
@@clientName(ExportRDBParameters, "ExportRdbParameters", "java");
@@clientName(RedisFirewallRuleProperties.startIP, "startIp", "java");
@@clientName(RedisFirewallRuleProperties.endIP, "endIp", "java");
@@clientName(
  RedisLinkedServerCreateProperties.primaryHostName,
  "primaryHostname",
  "java"
);
@@clientName(
  RedisLinkedServerCreateProperties.geoReplicatedPrimaryHostName,
  "geoReplicatedPrimaryHostname",
  "java"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FORNOW: using flattened 'properties' for SDK backwards compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Azure.ResourceManager.CommonTypes.PrivateLinkResource.properties,
  "java,javascript"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Back compatibility for C# SDK"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Azure.ResourceManager.CommonTypes.PrivateLinkResource.properties,
  "csharp"
);
// Fix Java SDK handwritten code
@@usage(RedisResource, Usage.input | Usage.output, "java");
@@usage(RedisFirewallRuleCreateParameters, Usage.input, "java");
@@alternateType(
  Azure.ResourceManager.CommonTypes.OperationStatusResult.percentComplete,
  float32,
  "java"
);

@@clientName(
  RedisCommonPropertiesRedisConfiguration,
  "RedisCommonConfiguration",
  "csharp"
);

@@clientName(
  RedisCommonPropertiesRedisConfiguration.`rdb-backup-enabled`,
  "IsRdbBackupEnabled",
  "csharp"
);
@@alternateType(
  RedisCommonPropertiesRedisConfiguration.`rdb-backup-enabled`,
  boolean,
  "csharp"
);
@@clientName(
  RedisCommonPropertiesRedisConfiguration.`aof-backup-enabled`,
  "IsAofBackupEnabled",
  "csharp"
);
@@alternateType(
  RedisCommonPropertiesRedisConfiguration.`aof-backup-enabled`,
  boolean,
  "csharp"
);
@@alternateType(
  RedisCommonPropertiesRedisConfiguration.`rdb-backup-max-snapshot-count`,
  int32,
  "csharp"
);
@@clientName(
  RedisCommonPropertiesRedisConfiguration.`aad-enabled`,
  "IsAadEnabled",
  "csharp"
);
@@clientName(
  RedisCommonPropertiesRedisConfiguration.authnotrequired,
  "AuthNotRequired",
  "csharp"
);
@@clientName(
  RedisCommonPropertiesRedisConfiguration.maxclients,
  "MaxClients",
  "csharp"
);
@@clientName(
  RedisCommonPropertiesRedisConfiguration.`maxmemory-delta`,
  "MaxMemoryDelta",
  "csharp"
);
@@clientName(
  RedisCommonPropertiesRedisConfiguration.`maxmemory-reserved`,
  "MaxMemoryReserved",
  "csharp"
);
@@clientName(
  RedisCommonPropertiesRedisConfiguration.`maxmemory-policy`,
  "MaxMemoryPolicy",
  "csharp"
);
@@clientName(
  RedisCommonPropertiesRedisConfiguration.`maxfragmentationmemory-reserved`,
  "MaxFragmentationMemoryReserved",
  "csharp"
);
@@clientName(
  RedisCommonProperties.disableAccessKeyAuthentication,
  "IsAccessKeyAuthenticationDisabled",
  "csharp"
);
@@clientName(ScheduleEntries, "RedisPatchScheduleSettings", "csharp");
@@clientName(ScheduleEntry, "RedisPatchScheduleSetting", "csharp");
@@clientName(DefaultName, "RedisPatchScheduleDefaultName", "csharp");
@@clientName(UpgradeNotification, "RedisUpgradeNotification", "csharp");
@@clientName(
  NotificationListResponse,
  "RedisUpgradeNotificationListResponse",
  "csharp"
);
@@clientName(RedisKeyType, "RedisRegenerateKeyType", "csharp");
@@clientName(ReplicationRole, "RedisLinkedServerRole", "csharp");
@@clientName(RedisForceRebootResponse, "RedisForceRebootResult", "csharp");
@@clientName(SkuFamily.C, "BasicOrStandard", "csharp");
@@clientName(SkuFamily.P, "Premium", "csharp");
@@clientName(
  CheckNameAvailabilityParameters,
  "RedisNameAvailabilityContent",
  "csharp"
);
@@clientName(CheckNameAvailabilityParameters.type, "resourceType", "csharp");
@@alternateType(
  CheckNameAvailabilityParameters.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@alternateType(
  RedisCacheAccessPolicyAssignmentProperties.objectId,
  Azure.Core.uuid | null,
  "csharp"
);
@@clientName(OperationStatus, "RedisOperationStatus", "csharp");
@@clientName(ProvisioningState, "RedisProvisioningState", "csharp");
@@clientName(PublicNetworkAccess, "RedisPublicNetworkAccess", "csharp");
@@clientName(RebootType, "RedisRebootType", "csharp");
@@clientName(DayOfWeek, "RedisDayOfWeek", "csharp");
@@clientName(
  Azure.ResourceManager.CommonTypes.PrivateEndpointConnectionProperties.privateLinkServiceConnectionState,
  "RedisPrivateLinkServiceConnectionState",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.PrivateEndpointConnectionProperties.provisioningState,
  "RedisProvisioningState",
  "csharp"
);
@@scope(Operations.list, "!csharp");
@@clientName(RedisResource, "Redis", "csharp");
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Name constraints for provisioning"
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "Name constraints for provisioning"
@@clientOption(
  RedisResource,
  "resource-name-constraint",
  #{
    minLength: 1,
    maxLength: 63,
    pattern: "^([a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9]|[a-zA-Z0-9])$",
  },
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Name constraints for provisioning"
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "Name constraints for provisioning"
@@clientOption(
  RedisFirewallRule,
  "resource-name-constraint",
  #{ minLength: 1, maxLength: 256, pattern: "^[a-zA-Z0-9]+$" },
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "RBAC roles for provisioning"
@@clientOption(
  RedisResource,
  "resource-rbac-roles",
  #{ RedisCacheContributor: "e0f68234-74aa-48ed-b826-c38b57376e17" },
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.PrivateLinkResource,
  "RedisPrivateLinkResource",
  "csharp"
);
@@clientName(ExportRDBParameters, "ExportRdbContent", "csharp");
@@clientName(ImportRDBParameters, "ImportRdbContent", "csharp");

@@clientName(
  RedisLinkedServerCreateParameters,
  "RedisLinkedServerWithPropertyCreateOrUpdateContent",
  "csharp"
);
@@clientName(RedisCreateParameters, "RedisCreateOrUpdateContent", "csharp");
@@clientName(RedisRebootParameters, "RedisRebootContent", "csharp");
@@clientName(
  RedisRegenerateKeyParameters,
  "RedisRegenerateKeyContent",
  "csharp"
);
@@alternateType(
  RedisCreateProperties.staticIP,
  Azure.Core.ipV4Address,
  "csharp"
);
@@alternateType(
  RedisFirewallRuleProperties.startIP,
  Azure.Core.ipV4Address,
  "csharp"
);
@@alternateType(
  RedisFirewallRuleProperties.endIP,
  Azure.Core.ipV4Address,
  "csharp"
);
@@alternateType(
  RedisCreateProperties.subnetId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  RedisLinkedServerCreateProperties.linkedRedisCacheId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  RedisLinkedServerCreateProperties.linkedRedisCacheLocation,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  RedisCreateParameters.location,
  Azure.Core.azureLocation,
  "csharp"
);

@@clientName(
  RedisCacheAccessPolicyProperties.type,
  "TypePropertiesType",
  "csharp"
);
@@clientName(
  RedisOperationGroup.checkNameAvailability,
  "checkRedisNameAvailability",
  "csharp"
);
@@clientName(
  RedisLinkedServerWithProperties,
  "RedisLinkedServerWithProperty",
  "csharp"
);
@@clientName(
  AsyncOperationStatusOperationGroup.get,
  "getAsyncOperationStatus",
  "csharp"
);
@@clientName(
  PrivateEndpointConnection,
  "RedisPrivateEndpointConnection",
  "csharp"
);

@@usage(RedisCreateParameters, Usage.input | Usage.output, "csharp");
@@usage(RedisCreateProperties, Usage.input | Usage.output, "csharp");
@@usage(RedisProperties, Usage.input | Usage.output, "csharp");
@@usage(RedisResource, Usage.input | Usage.output, "csharp");
@@usage(RedisLinkedServerWithProperties, Usage.input | Usage.output, "csharp");
@@usage(RedisLinkedServerProperties, Usage.input | Usage.output, "csharp");
@@usage(
  RedisLinkedServerCreateProperties,
  Usage.input | Usage.output,
  "csharp"
);

@@clientName(RedisResources.listBySubscription, "getAllRedis", "csharp");
@@clientName(
  RedisResources.listByRedisCache,
  "getPrivateLinkResourcesByRedisCache",
  "csharp"
);
@@alternateType(
  AsyncOperationStatusOperationGroup.get::parameters.location,
  Azure.Core.azureLocation,
  "csharp"
);

@@clientName(RedisPatchSchedule.name, "defaultName", "csharp");
@@alternateType(
  RedisPatchSchedule.location,
  Azure.Core.azureLocation,
  "csharp"
);

@@usage(RedisLinkedServer, Usage.output, "csharp");

@@clientName(TlsVersion, "RedisTlsVersion", "csharp");
@@clientName(
  Microsoft.Cache.TlsVersion.`1.0`,
  Azure.ClientGenerator.Core.exact("Tls1_0"),
  "csharp"
);
@@clientName(
  Microsoft.Cache.TlsVersion.`1.1`,
  Azure.ClientGenerator.Core.exact("Tls1_1"),
  "csharp"
);
@@clientName(
  Microsoft.Cache.TlsVersion.`1.2`,
  Azure.ClientGenerator.Core.exact("Tls1_2"),
  "csharp"
);

// we add this model in this namespace in order to replace some models with this model via alternateType decorator
namespace Azure.ResourceManager.Models {
  /** represents a reference to an existing resource by its id */
  model SubResource {
    /** the id */
    id?: Azure.Core.armResourceIdentifier;
  }
}

@@alternateType(
  RedisLinkedServer,
  Azure.ResourceManager.Models.SubResource,
  "csharp"
);
