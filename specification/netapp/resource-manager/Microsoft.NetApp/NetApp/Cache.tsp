import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Volume.tsp";

using Rest;
using Azure.Core;
using Azure.ResourceManager;
using Http;
using Versioning;

namespace Microsoft.NetApp;
/**
 * Cache resource
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
@parentResource(CapacityPool)
model Cache is Azure.ResourceManager.TrackedResource<CacheProperties, false> {
  ...ResourceNameParameter<
    Resource = Cache,
    KeyName = "cacheName",
    SegmentName = "caches",
    NamePattern = "^[a-zA-Z][a-zA-Z0-9\\-_]{0,63}$"
  >;
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy EntityTagProperty for back compatibility"
  ...Azure.ResourceManager.Legacy.EntityTagProperty;
  ...Azure.ResourceManager.AvailabilityZonesProperty;
}

/**
 * List of Cache resources
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
model CacheList is Azure.Core.Page<Cache>;

/**
 * Cache resource properties
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
model CacheProperties {
  /**
   * The file path of the Cache.
   */
  @maxLength(80)
  @minLength(1)
  @pattern("^[a-zA-Z][a-zA-Z0-9\\-]{0,79}$")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  filePath: string;

  /**
   * Maximum storage quota allowed for a file system in bytes. Valid values are in the range 50GiB to 1PiB. Values expressed in bytes as multiples of 1GiB.
   */
  @minValue(53687091200)
  @maxValue(1125899906842624)
  size: int64;

  /**
   * Set of export policy rules
   */
  exportPolicy?: CachePropertiesExportPolicy;

  /**
   * Set of supported protocol types, which include NFSv3, NFSv4 and SMB protocol
   */
  protocolTypes?: ProtocolTypes[];

  /**
   * Azure lifecycle management
   */
  @visibility(Lifecycle.Read)
  provisioningState?: CacheProvisioningState;

  /**
   * Azure NetApp Files Cache lifecycle management
   */
  @visibility(Lifecycle.Read)
  cacheState?: CacheLifeCycleState;

  /**
   * The Azure Resource URI for a delegated cache subnet that will be used to allocate data IPs.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  cacheSubnetResourceId: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Network/virtualNetworks/subnets";
    }
  ]>;

  /**
   * The Azure Resource URI for a delegated subnet that will be used for ANF Intercluster Interface IP addresses.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  peeringSubnetResourceId: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Network/virtualNetworks/subnets";
    }
  ]>;

  /**
   * List of mount targets that can be used to mount this cache
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["mountTargetId"])
  mountTargets?: CacheMountTargetProperties[];

  /**
   * Describe if a cache is Kerberos enabled.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  kerberos?: KerberosState;

  /**
   * SMB information for the cache
   */
  smbSettings?: SmbSettings;

  /**
   * Maximum throughput in MiB/s that can be achieved by this cache volume and this will be accepted as input only for manual qosType cache
   */
  throughputMibps?: float32;

  /**
   * Actual throughput in MiB/s for auto qosType volumes calculated based on size and serviceLevel
   */
  @visibility(Lifecycle.Read)
  actualThroughputMibps?: float32;

  /**
   * Source of key used to encrypt data in the cache. Applicable if NetApp account has encryption.keySource = 'Microsoft.KeyVault'. Possible values (case-insensitive) are: 'Microsoft.NetApp, Microsoft.KeyVault'
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  encryptionKeySource: EncryptionKeySource;

  /**
   * The resource ID of private endpoint for KeyVault. It must reside in the same VNET as the volume. Only applicable if encryptionKeySource = 'Microsoft.KeyVault'.
   */
  keyVaultPrivateEndpointResourceId?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Network/privateEndpoints";
    }
  ]>;

  /**
   * Maximum number of files allowed.
   */
  @visibility(Lifecycle.Read)
  maximumNumberOfFiles?: int64;

  /**
   * Specifies if the cache is encryption or not.
   */
  @visibility(Lifecycle.Read)
  encryption?: EncryptionState;

  /**
   * Language supported for volume.
   */
  @visibility(Lifecycle.Read)
  language?: VolumeLanguage;

  /**
   * Specifies whether LDAP is enabled or not for flexcache volume.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  ldap?: LdapState;

  /**
   * Specifies the type of LDAP server for flexcache volume.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  ldapServerType?: LdapServerType;

  /**
   * Origin cluster information
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  originClusterInformation: OriginClusterInformation;

  /**
   * Flag indicating whether a CIFS change notification is enabled for the cache.
   */
  cifsChangeNotifications?: CifsChangeNotifyState;

  /**
   * Flag indicating whether the global file lock is enabled for the cache.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  globalFileLocking?: GlobalFileLockingState;

  /**
   * Flag indicating whether writeback is enabled for the cache.
   */
  writeBack?: EnableWriteBackState;

  /**
   * Flag indicating whether file access logs are enabled for the Cache, based on active diagnostic settings present on the Cache.
   */
  @added(Versions.v2026_04_01)
  @visibility(Lifecycle.Read)
  fileAccessLogs?: CacheFileAccessLogs;
}

/**
 * SMB settings for the cache
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
model SmbSettings {
  /**
   * Enables encryption for in-flight smb3 data. Only applicable for SMB/DualProtocol cache.
   */
  smbEncryption?: SmbEncryptionState;

  /**
   * Enables access-based enumeration share property for SMB Shares. Only applicable for SMB/DualProtocol volume
   */
  @removed(Versions.v2026_07_01)
  @renamedFrom(Versions.v2026_07_01, "smbAccessBasedEnumeration")
  smbAccessBasedEnumerationOld?: SmbAccessBasedEnumeration;

  /**
   * Enables access-based enumeration share property for SMB Shares. Only applicable for SMB/DualProtocol cache
   */
  @added(Versions.v2026_07_01)
  smbAccessBasedEnumeration?: SmbAccessBasedEnumeration;

  /**
   * Enables non-browsable property for SMB Shares. Only applicable for SMB/DualProtocol cache
   */
  smbNonBrowsable?: SmbNonBrowsable;

  /**
   * Enables or disables SMB opportunistic lock property for SMB Shares. Only applicable for SMB/DualProtocol cache
   */
  @added(Versions.v2026_07_15_preview)
  @removed(Versions.v2026_08_01)
  @added(Versions.v2026_08_15_preview)
  @added(Versions.v2026_09_01)
  smbOplocks?: SmbOplocks;
}

/**
 * Stores the origin cluster information associated to a cache.
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
model OriginClusterInformation {
  /**
   * ONTAP cluster name of external cluster hosting the origin volume. Must match the exact cluster name.
   */
  peerClusterName: string;

  /**
   * ONTAP Intercluster LIF IP addresses. One IP address per cluster node is required
   */
  @minItems(1)
  peerAddresses: string[];

  /**
   * External Vserver (SVM) name  name of the SVM hosting the origin volume
   */
  peerVserverName: string;

  /**
   * External origin volume name associated to this cache
   */
  peerVolumeName: string;
}

/**
 * The response containing peering passphrases and commands for cluster and vserver peering.
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
model PeeringPassphrases {
  /**
   * The cluster peering command.
   */
  clusterPeeringCommand: string;

  /**
   * The cluster peering passphrase.
   */
  @removed(Versions.v2026_07_01)
  @renamedFrom(Versions.v2026_07_01, "clusterPeeringPassphrase")
  clusterPeeringPassphraseOld: string;

  /**
   * The cluster peering passphrase.
   */
  @added(Versions.v2026_07_01)
  @secret
  clusterPeeringPassphrase: string;

  /**
   * The vserver peering command.
   */
  vserverPeeringCommand: string;

  /**
   * Warnings that are critical for the cluster peering and vserver peering processes.
   */
  @added(Versions.v2025_12_15_preview)
  @added(Versions.v2026_01_01)
  @visibility(Lifecycle.Read)
  criticalWarning?: string;
}

/**
 * Contains all the information needed to mount a cache
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
model CacheMountTargetProperties {
  /**
   * UUID v4 used to identify the MountTarget
   */
  @visibility(Lifecycle.Read)
  @maxLength(36)
  @minLength(36)
  @pattern("^[a-fA-F0-9]{8}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{12}$")
  mountTargetId?: string;

  /**
   * The mount target's IPv4 address, used to mount the cache.
   */
  @visibility(Lifecycle.Read)
  ipAddress?: ipV4Address;

  /**
   * The SMB server's Fully Qualified Domain Name, FQDN
   */
  @visibility(Lifecycle.Read)
  smbServerFqdn?: string;
}

/**
 * Flag indicating whether writeback is enabled for the cache.
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
union EnableWriteBackState {
  string,

  /**
   * Writeback cache is disabled
   */
  Disabled: "Disabled",

  /**
   * Writeback cache is enabled
   */
  Enabled: "Enabled",
}

/**
 * Specifies whether LDAP is enabled or not.
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
union LdapState {
  string,

  /**
   * ldap is disabled.
   */
  Disabled: "Disabled",

  /**
   * ldap is enabled
   */
  Enabled: "Enabled",
}

/**
 * Set of export policy rules
 */
model CachePropertiesExportPolicy {
  /**
   * Export policy rule
   */
  @identifiers(#["ruleIndex"])
  rules?: ExportPolicyRule[];
}

/**
 * Flag indicating whether the global file lock is enabled for the cache.
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
union GlobalFileLockingState {
  string,

  /**
   * Global file locking is disabled
   */
  Disabled: "Disabled",

  /**
   * Global file locking is enabled
   */
  Enabled: "Enabled",
}

/**
 * Flag indicating whether a CIFS change notification is enabled for the cache.
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
union CifsChangeNotifyState {
  string,

  /**
   * CIFS change notification is disabled
   */
  Disabled: "Disabled",

  /**
   * CIFS change notification is enabled
   */
  Enabled: "Enabled",
}

/**
 * Specifies if the cache is encryption or not.
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
union EncryptionState {
  string,

  /**
   * Encryption is disabled
   */
  Disabled: "Disabled",

  /**
   * Encryption is enabled
   */
  Enabled: "Enabled",
}

/**
 * Describe if a cache is Kerberos enabled.
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
union KerberosState {
  string,

  /**
   * Kerberos is disabled
   */
  Disabled: "Disabled",

  /**
   * Kerberos is enabled
   */
  Enabled: "Enabled",
}

/**
 * Azure NetApp Files Cache lifecycle management
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
union CacheLifeCycleState {
  string,

  /**
   * Cluster peering offer has been sent.
   */
  ClusterPeeringOfferSent: "ClusterPeeringOfferSent",

  /**
   * VServer peering offer has been sent.
   */
  VserverPeeringOfferSent: "VserverPeeringOfferSent",

  /**
   * Cache creation in progress.
   */
  Creating: "Creating",

  /**
   * Cache creation succeeded and is available for use.
   */
  Succeeded: "Succeeded",

  /**
   * Cache is in a failed state
   */
  Failed: "Failed",
}

/**
 * Enables encryption for in-flight smb3 data. Only applicable for SMB/DualProtocol cache
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
union SmbEncryptionState {
  string,

  /**
   * SMB encryption is disabled
   */
  Disabled: "Disabled",

  /**
   * SMB encryption is enabled
   */
  Enabled: "Enabled",
}

/**
 * Set of supported protocol types, which include NFSv3, NFSv4 and SMB protocol
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
union ProtocolTypes {
  string,

  /**
   * NFSv3 protocol type
   */
  NFSv3: "NFSv3",

  /**
   * NFSv4 protocol type
   */
  NFSv4: "NFSv4",

  /**
   * SMB protocol type
   */
  SMB: "SMB",
}

/**
 * Azure lifecycle management
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
union CacheProvisioningState {
  string,

  /**
   * The resource is being created.
   */
  Creating: "Creating",

  /**
   * The resource is being updated.
   */
  Updating: "Updating",

  /**
   * The resource is being deleted.
   */
  Deleting: "Deleting",

  /**
   * The resource is in a failed state.
   */
  Failed: "Failed",

  /**
   * The resource is succeeded.
   */
  Succeeded: "Succeeded",

  /**
   * Resource creation was canceled.
   */
  Canceled: "Canceled",
}

/**
 * Flag indicating whether file access logs are enabled for the Cache, based on active diagnostic settings present on the Cache.
 */
@added(Versions.v2026_04_01)
union CacheFileAccessLogs {
  string,

  /**
   * fileAccessLogs are enabled
   */
  Enabled: "Enabled",

  /**
   * fileAccessLogs are not enabled
   */
  Disabled: "Disabled",
}

@armResourceOperations
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
interface Caches {
  /**
   * Get the details of the specified Cache
   */
  get is ArmResourceRead<Cache>;

  /**
   * Create or update the specified Cache within the Capacity Pool
   */
  createOrUpdate is ArmResourceCreateOrReplaceAsync<Cache>;

  /**
   * Patch the specified Cache
   */
  update is ArmCustomPatchAsync<
    Cache,
    CacheUpdate,
    LroHeaders = ArmCombinedLroHeaders<FinalResult = Cache> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * Delete the specified cache
   */
  delete is ArmResourceDeleteWithoutOkAsync<Cache>;

  /**
   * List all Caches within the Capacity Pool
   */
  @removed(Versions.v2026_01_01)
  @sharedRoute
  listByCapacityPools is ArmResourceListByParent<
    Cache,
    Response = ArmResponse<CacheList>
  >;

  /**
   * List all Caches within the Capacity Pool
   */
  @added(Versions.v2026_01_01)
  @sharedRoute
  list is ArmResourceListByParent<Cache, Response = ArmResponse<CacheList>>;

  /**
   * This operation will list the cluster peering command, cluster peering passphrase and the vserver peering command
   */
  listPeeringPassphrases is ArmResourceActionSync<
    Cache,
    void,
    ArmResponse<PeeringPassphrases>
  >;

  /**
   * Moves Cache  to another Capacity Pool
   */
  poolChange is ArmResourceActionAsync<
    Cache,
    PoolChangeRequest,
    Cache,
    LroHeaders = ArmLroLocationHeader<FinalResult = Cache> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * Resets the SMB password for the cache
   */
  @added(Versions.v2025_12_15_preview)
  @added(Versions.v2026_01_01)
  resetSmbPassword is ArmResourceActionAsync<
    Resource = Cache,
    Request = void,
    Response = Cache,
    LroHeaders = ArmLroLocationHeader<FinalResult = Cache> &
      Azure.Core.Foundations.RetryAfterHeader
  >;
}

@@doc(
  Caches.poolChange::parameters.body,
  "Move cache to the pool supplied in the body of the operation."
);

@@maxLength(Cache.name, 64);
@@minLength(Cache.name, 3);
@@doc(Cache.name, "The name of the cache resource.");
@@doc(Cache.properties, "Cache properties");

/**
 * The updatable properties of the Cache.
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
model CacheUpdateProperties is Azure.ResourceManager.Foundations.ResourceUpdateModelProperties<
  Cache,
  CacheProperties
>;

/**
 * The type used for update operations of the Cache.
 */
@added(Versions.v2025_12_15_preview)
@added(Versions.v2026_01_01)
model CacheUpdate
  is OptionalProperties<UpdateableProperties<OmitProperties<
    Cache,
    "Name" | "name" | "properties"
  >>> {
  /**
   * The resource-specific properties for this resource.
   */
  properties?: CacheUpdateProperties;
}
