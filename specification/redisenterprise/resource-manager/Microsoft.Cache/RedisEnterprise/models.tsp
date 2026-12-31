import "@typespec/rest";
import "@typespec/http";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using TypeSpec.Rest;
using TypeSpec.Http;
using TypeSpec.Versioning;
using Azure.ResourceManager;
using Azure.ResourceManager.Foundations;
using Azure.Core;

namespace Microsoft.Cache;

/**
 * The intended executor of the operation; as in Resource Based Access Control (RBAC) and audit logs UX. Default value is "user,system"
 */
union Origin {
  string,

  /**
   * user
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  User: "user",

  /**
   * system
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  System: "system",

  /**
   * user,system
   */
  UserSystem: "user,system",
}

/**
 * Enum. Indicates the action type. "Internal" refers to actions that are for internal only APIs.
 */
union ActionType {
  string,

  /**
   * Internal
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Internal: "Internal",
}

/**
 * Distinguishes the kind of cluster. Read-only.
 */
union Kind {
  string,

  /**
   * v1
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  V1: "v1",

  /**
   * v2
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  V2: "v2",
}

/**
 * The level of Redis Enterprise cluster to deploy. Possible values: ('Balanced_B5', 'MemoryOptimized_M10', 'ComputeOptimized_X5', etc.). For more information on SKUs see the latest pricing documentation. Note that additional SKUs may become supported in the future.
 */
union SkuName {
  string,

  /**
   * Enterprise_E1
   */
  EnterpriseE1: "Enterprise_E1",

  /**
   * Enterprise_E5
   */
  EnterpriseE5: "Enterprise_E5",

  /**
   * Enterprise_E10
   */
  EnterpriseE10: "Enterprise_E10",

  /**
   * Enterprise_E20
   */
  EnterpriseE20: "Enterprise_E20",

  /**
   * Enterprise_E50
   */
  EnterpriseE50: "Enterprise_E50",

  /**
   * Enterprise_E100
   */
  EnterpriseE100: "Enterprise_E100",

  /**
   * Enterprise_E200
   */
  EnterpriseE200: "Enterprise_E200",

  /**
   * Enterprise_E400
   */
  EnterpriseE400: "Enterprise_E400",

  /**
   * EnterpriseFlash_F300
   */
  EnterpriseFlashF300: "EnterpriseFlash_F300",

  /**
   * EnterpriseFlash_F700
   */
  EnterpriseFlashF700: "EnterpriseFlash_F700",

  /**
   * EnterpriseFlash_F1500
   */
  EnterpriseFlashF1500: "EnterpriseFlash_F1500",

  /**
   * Balanced_B0
   */
  BalancedB0: "Balanced_B0",

  /**
   * Balanced_B1
   */
  BalancedB1: "Balanced_B1",

  /**
   * Balanced_B3
   */
  BalancedB3: "Balanced_B3",

  /**
   * Balanced_B5
   */
  BalancedB5: "Balanced_B5",

  /**
   * Balanced_B10
   */
  BalancedB10: "Balanced_B10",

  /**
   * Balanced_B20
   */
  BalancedB20: "Balanced_B20",

  /**
   * Balanced_B50
   */
  BalancedB50: "Balanced_B50",

  /**
   * Balanced_B100
   */
  BalancedB100: "Balanced_B100",

  /**
   * Balanced_B150
   */
  BalancedB150: "Balanced_B150",

  /**
   * Balanced_B250
   */
  BalancedB250: "Balanced_B250",

  /**
   * Balanced_B350
   */
  BalancedB350: "Balanced_B350",

  /**
   * Balanced_B500
   */
  BalancedB500: "Balanced_B500",

  /**
   * Balanced_B700
   */
  BalancedB700: "Balanced_B700",

  /**
   * Balanced_B1000
   */
  BalancedB1000: "Balanced_B1000",

  /**
   * MemoryOptimized_M10
   */
  MemoryOptimizedM10: "MemoryOptimized_M10",

  /**
   * MemoryOptimized_M20
   */
  MemoryOptimizedM20: "MemoryOptimized_M20",

  /**
   * MemoryOptimized_M50
   */
  MemoryOptimizedM50: "MemoryOptimized_M50",

  /**
   * MemoryOptimized_M100
   */
  MemoryOptimizedM100: "MemoryOptimized_M100",

  /**
   * MemoryOptimized_M150
   */
  MemoryOptimizedM150: "MemoryOptimized_M150",

  /**
   * MemoryOptimized_M250
   */
  MemoryOptimizedM250: "MemoryOptimized_M250",

  /**
   * MemoryOptimized_M350
   */
  MemoryOptimizedM350: "MemoryOptimized_M350",

  /**
   * MemoryOptimized_M500
   */
  MemoryOptimizedM500: "MemoryOptimized_M500",

  /**
   * MemoryOptimized_M700
   */
  MemoryOptimizedM700: "MemoryOptimized_M700",

  /**
   * MemoryOptimized_M1000
   */
  MemoryOptimizedM1000: "MemoryOptimized_M1000",

  /**
   * MemoryOptimized_M1500
   */
  MemoryOptimizedM1500: "MemoryOptimized_M1500",

  /**
   * MemoryOptimized_M2000
   */
  MemoryOptimizedM2000: "MemoryOptimized_M2000",

  /**
   * ComputeOptimized_X3
   */
  ComputeOptimizedX3: "ComputeOptimized_X3",

  /**
   * ComputeOptimized_X5
   */
  ComputeOptimizedX5: "ComputeOptimized_X5",

  /**
   * ComputeOptimized_X10
   */
  ComputeOptimizedX10: "ComputeOptimized_X10",

  /**
   * ComputeOptimized_X20
   */
  ComputeOptimizedX20: "ComputeOptimized_X20",

  /**
   * ComputeOptimized_X50
   */
  ComputeOptimizedX50: "ComputeOptimized_X50",

  /**
   * ComputeOptimized_X100
   */
  ComputeOptimizedX100: "ComputeOptimized_X100",

  /**
   * ComputeOptimized_X150
   */
  ComputeOptimizedX150: "ComputeOptimized_X150",

  /**
   * ComputeOptimized_X250
   */
  ComputeOptimizedX250: "ComputeOptimized_X250",

  /**
   * ComputeOptimized_X350
   */
  ComputeOptimizedX350: "ComputeOptimized_X350",

  /**
   * ComputeOptimized_X500
   */
  ComputeOptimizedX500: "ComputeOptimized_X500",

  /**
   * ComputeOptimized_X700
   */
  ComputeOptimizedX700: "ComputeOptimized_X700",

  /**
   * FlashOptimized_A250
   */
  FlashOptimizedA250: "FlashOptimized_A250",

  /**
   * FlashOptimized_A500
   */
  FlashOptimizedA500: "FlashOptimized_A500",

  /**
   * FlashOptimized_A700
   */
  FlashOptimizedA700: "FlashOptimized_A700",

  /**
   * FlashOptimized_A1000
   */
  FlashOptimizedA1000: "FlashOptimized_A1000",

  /**
   * FlashOptimized_A1500
   */
  FlashOptimizedA1500: "FlashOptimized_A1500",

  /**
   * FlashOptimized_A2000
   */
  FlashOptimizedA2000: "FlashOptimized_A2000",

  /**
   * FlashOptimized_A4500
   */
  FlashOptimizedA4500: "FlashOptimized_A4500",
}

/**
 * Whether or not public network traffic can access the Redis cluster. Only 'Enabled' or 'Disabled' can be set. null is returned only for clusters created using an old API version which do not have this property and cannot be set.
 */
union PublicNetworkAccess {
  string,

  /**
   * Enabled
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Enabled: "Enabled",

  /**
   * Disabled
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Disabled: "Disabled",
}

/**
 * Enabled by default. If highAvailability is disabled, the data set is not replicated. This affects the availability SLA, and increases the risk of data loss.
 */
union HighAvailability {
  string,

  /**
   * Enabled
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Enabled: "Enabled",

  /**
   * Disabled
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Disabled: "Disabled",
}

/**
 * The minimum TLS version for the cluster to support, e.g. '1.2'. Newer versions can be added in the future. Note that TLS 1.0 and TLS 1.1 are now completely obsolete -- you cannot use them. They are mentioned only for the sake of consistency with old API versions.
 */
union TlsVersion {
  string,

  /**
   * 1.0
   */
  One0: "1.0",

  /**
   * 1.1
   */
  One1: "1.1",

  /**
   * 1.2
   */
  One2: "1.2",
}

/**
 * Only userAssignedIdentity is supported in this API version; other types may be supported in the future
 */
union CmkIdentityType {
  string,

  /**
   * systemAssignedIdentity
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  SystemAssignedIdentity: "systemAssignedIdentity",

  /**
   * userAssignedIdentity
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  UserAssignedIdentity: "userAssignedIdentity",
}

/**
 * Current provisioning status
 */
union ProvisioningState {
  string,

  /**
   * Succeeded
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Succeeded: "Succeeded",

  /**
   * Failed
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Failed: "Failed",

  /**
   * Canceled
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Canceled: "Canceled",

  /**
   * Creating
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Creating: "Creating",

  /**
   * Updating
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Updating: "Updating",

  /**
   * Deleting
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Deleting: "Deleting",
}

/**
 * Explains the current redundancy strategy of the cluster, which affects the expected SLA.
 */
union RedundancyMode {
  string,

  /**
   * No redundancy. Availability loss will occur.
   */
  None: "None",

  /**
   * Local redundancy with high availability.
   */
  LR: "LR",

  /**
   * Zone redundant. Higher availability.
   */
  ZR: "ZR",
}

/**
 * Current resource status
 */
union ResourceState {
  string,

  /**
   * Running
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Running: "Running",

  /**
   * Creating
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Creating: "Creating",

  /**
   * CreateFailed
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  CreateFailed: "CreateFailed",

  /**
   * Updating
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Updating: "Updating",

  /**
   * UpdateFailed
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  UpdateFailed: "UpdateFailed",

  /**
   * Deleting
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Deleting: "Deleting",

  /**
   * DeleteFailed
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  DeleteFailed: "DeleteFailed",

  /**
   * Enabling
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Enabling: "Enabling",

  /**
   * EnableFailed
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  EnableFailed: "EnableFailed",

  /**
   * Disabling
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Disabling: "Disabling",

  /**
   * DisableFailed
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  DisableFailed: "DisableFailed",

  /**
   * Disabled
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Disabled: "Disabled",

  /**
   * Scaling
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Scaling: "Scaling",

  /**
   * ScalingFailed
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  ScalingFailed: "ScalingFailed",

  /**
   * Moving
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Moving: "Moving",
}

/**
 * Specifies whether redis clients can connect using TLS-encrypted or plaintext redis protocols. Default is TLS-encrypted.
 */
union Protocol {
  string,

  /**
   * Encrypted
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Encrypted: "Encrypted",

  /**
   * Plaintext
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Plaintext: "Plaintext",
}

/**
 * Clustering policy - default is OSSCluster. This property can be updated only if the current value is NoCluster. If the value is OSSCluster or EnterpriseCluster, it cannot be updated without deleting the database.
 */
union ClusteringPolicy {
  string,

  /**
   * Enterprise clustering policy uses only the classic redis protocol, which does not support redis cluster commands.
   */
  EnterpriseCluster: "EnterpriseCluster",

  /**
   * OSS clustering policy follows the redis cluster specification, and requires all clients to support redis clustering.
   */
  OSSCluster: "OSSCluster",

  /**
   * The NoCluster policy is used for non-clustered Redis instances that do not require clustering features.
   */
  NoCluster: "NoCluster",
}

/**
 * Redis eviction policy - default is VolatileLRU
 */
union EvictionPolicy {
  string,

  /**
   * AllKeysLFU
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  AllKeysLFU: "AllKeysLFU",

  /**
   * AllKeysLRU
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  AllKeysLRU: "AllKeysLRU",

  /**
   * AllKeysRandom
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  AllKeysRandom: "AllKeysRandom",

  /**
   * VolatileLRU
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  VolatileLRU: "VolatileLRU",

  /**
   * VolatileLFU
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  VolatileLFU: "VolatileLFU",

  /**
   * VolatileTTL
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  VolatileTTL: "VolatileTTL",

  /**
   * VolatileRandom
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  VolatileRandom: "VolatileRandom",

  /**
   * NoEviction
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  NoEviction: "NoEviction",
}

/**
 * Sets the frequency at which data is written to disk. Defaults to '1s', meaning 'every second'. Note that the 'always' setting is deprecated, because of its performance impact.
 */
union AofFrequency {
  string,

  /**
   * 1s
   */
  OneS: "1s",

  /**
   * always
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Always: "always",
}

/**
 * Sets the frequency at which a snapshot of the database is created.
 */
union RdbFrequency {
  string,

  /**
   * 1h
   */
  OneH: "1h",

  /**
   * 6h
   */
  SixH: "6h",

  /**
   * 12h
   */
  TwelveH: "12h",
}

/**
 * State of the link between the database resources.
 */
union LinkState {
  string,

  /**
   * Linked
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Linked: "Linked",

  /**
   * Linking
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Linking: "Linking",

  /**
   * Unlinking
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Unlinking: "Unlinking",

  /**
   * LinkFailed
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  LinkFailed: "LinkFailed",

  /**
   * UnlinkFailed
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  UnlinkFailed: "UnlinkFailed",
}

/**
 * Option to defer upgrade when newest version is released - default is NotDeferred. Learn more: https://aka.ms/redisversionupgrade
 */
union DeferUpgradeSetting {
  string,

  /**
   * Deferred
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Deferred: "Deferred",

  /**
   * NotDeferred
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  NotDeferred: "NotDeferred",
}

/**
 * This property can be Enabled/Disabled to allow or deny access with the current access keys. Can be updated even after database is created.
 */
union AccessKeysAuthentication {
  string,

  /**
   * Disabled
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Disabled: "Disabled",

  /**
   * Enabled
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Enabled: "Enabled",
}

/**
 * The type of identity that created the resource.
 */
union CreatedByType {
  string,

  /**
   * User
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  User: "User",

  /**
   * Application
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Application: "Application",

  /**
   * ManagedIdentity
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  ManagedIdentity: "ManagedIdentity",

  /**
   * Key
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Key: "Key",
}

/**
 * Describes the source of the migration operation.
 */
union SourceType {
  string,

  /**
   * Migration from Azure Cache for Redis to Redis Enterprise.
   */
  AzureCacheForRedis: "AzureCacheForRedis",
}

/**
 * Current provisioning status
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Migration is an operation-tracking proxy resource whose provisioningState intentionally exposes the RP's migration lifecycle, including intermediate cancellation and endpoint-unlinking states. Changing this existing property or its values would break the RP payload and previously released clients."
union MigrationProvisioningState {
  string,

  /**
   * The request has been accepted and the migration operation is being initialized.
   */
  Accepted: "Accepted",

  /**
   * The migration operation is in progress.
   */
  InProgress: "InProgress",

  /**
   * The migration operation has completed transferring data and is ready for DNS switch.
   */
  ReadyForDnsSwitch: "ReadyForDnsSwitch",

  /**
   * The migration operation has completed successfully.
   */
  Succeeded: "Succeeded",

  /**
   * The migration operation has failed.
   */
  Failed: "Failed",

  /**
   * The migration operation is being cancelled.
   */
  Cancelling: "Cancelling",

  /**
   * The migration operation has been cancelled.
   */
  Cancelled: "Cancelled",

  /**
   * The migration operation cancellation has failed.
   */
  CancellationFailed: "CancellationFailed",

  /**
   * The migrated endpoint is being unlinked from the cluster.
   */
  @added(Versions.v2026_09_01)
  Unlinking: "Unlinking",

  /**
   * The migrated endpoint has been unlinked from the cluster.
   */
  @added(Versions.v2026_09_01)
  Unlinked: "Unlinked",

  /**
   * Unlinking the migrated endpoint from the cluster has failed.
   */
  @added(Versions.v2026_09_01)
  UnlinkFailed: "UnlinkFailed",
}

/**
 * Which access key to regenerate.
 */
#suppress "@azure-tools/typespec-azure-core/no-enum" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
enum AccessKeyType {
  /**
   * Primary
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Primary,

  /**
   * Secondary
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Secondary,
}

/**
 * Localized display information for this particular operation.
 */
model OperationDisplay {
  /**
   * The localized friendly form of the resource provider name, e.g. "Microsoft Monitoring Insights" or "Microsoft Compute".
   */
  @visibility(Lifecycle.Read)
  provider?: string;

  /**
   * The localized friendly name of the resource type related to this operation. E.g. "Virtual Machines" or "Job Schedule Collections".
   */
  @visibility(Lifecycle.Read)
  resource?: string;

  /**
   * The concise, localized friendly name for the operation; suitable for dropdowns. E.g. "Create or Update Virtual Machine", "Restart Virtual Machine".
   */
  @visibility(Lifecycle.Read)
  operation?: string;

  /**
   * The short, localized friendly description of the operation; suitable for tool tips and detailed views.
   */
  @visibility(Lifecycle.Read)
  description?: string;
}

/**
 * The status of a long-running operation.
 */
model OperationStatus {
  /**
   * The operation's unique id.
   */
  id?: string;

  /**
   * The operation's name.
   */
  name?: string;

  /**
   * The start time of the operation.
   */
  startTime?: string;

  /**
   * The end time of the operation.
   */
  endTime?: string;

  /**
   * The current status of the operation.
   */
  status?: string;

  /**
   * Error response describing why the operation failed.
   */
  error?: Azure.ResourceManager.CommonTypes.ErrorResponse;
}

/**
 * SKU parameters supplied to the create Redis Enterprise cluster operation.
 */
model Sku {
  /**
   * The level of Redis Enterprise cluster to deploy. Possible values: ('Balanced_B5', 'MemoryOptimized_M10', 'ComputeOptimized_X5', etc.). For more information on SKUs see the latest pricing documentation. Note that additional SKUs may become supported in the future.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  name: SkuName;

  /**
   * This property is only used with Enterprise and EnterpriseFlash SKUs. Determines the size of the cluster. Valid values are (2, 4, 6, ...) for Enterprise SKUs and (3, 9, 15, ...) for EnterpriseFlash SKUs.
   */
  capacity?: int32;
}

/**
 * Properties of Redis Enterprise clusters for create operations
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
model ClusterCreateProperties extends ClusterProperties {
  /**
   * Whether or not public network traffic can access the Redis cluster. Only 'Enabled' or 'Disabled' can be set. null is returned only for clusters created using an old API version which do not have this property and cannot be set.
   */
  #suppress "@azure-tools/typespec-azure-core/no-nullable" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
  publicNetworkAccess: PublicNetworkAccess | null;
}

/**
 * Properties of Redis Enterprise clusters, as opposed to general resource properties like location, tags
 */
model ClusterProperties {
  /**
   * Enabled by default. If highAvailability is disabled, the data set is not replicated. This affects the availability SLA, and increases the risk of data loss.
   */
  highAvailability?: HighAvailability;

  /**
   * The minimum TLS version for the cluster to support, e.g. '1.2'. Newer versions can be added in the future. Note that TLS 1.0 and TLS 1.1 are now completely obsolete -- you cannot use them. They are mentioned only for the sake of consistency with old API versions.
   */
  minimumTlsVersion?: TlsVersion;

  /**
   * Encryption-at-rest configuration for the cluster.
   */
  encryption?: ClusterPropertiesEncryption;

  /**
   * Cluster-level maintenance configuration.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  maintenanceConfiguration?: MaintenanceConfiguration;

  /**
   * The complete set of firewall rules for an Azure Managed Redis (AMR) cluster. At most 250 rules are supported, and non-empty rules require publicNetworkAccess to be Enabled.
   *
   * On PUT, the supplied array replaces all existing rules. Omitting this property or supplying an empty array clears all rules.
   *
   * On PATCH, omitting this property preserves existing rules. A supplied array replaces all existing rules; rules absent from it are deleted. Supplying an empty array clears all rules.
   *
   * Disabling publicNetworkAccess also clears existing rules. With publicNetworkAccess Enabled, an empty rule set allows all public traffic; it does not deny all traffic.
   *
   * Firewall rule changes cannot be combined with scaling or encryption changes in the same update request.
   */
  @added(Versions.v2026_10_01_preview)
  @identifiers(#["name"])
  firewallRules?: FirewallRule[];

  /**
   * DNS name of the cluster endpoint
   */
  @visibility(Lifecycle.Read)
  hostName?: string;

  /**
   * Current provisioning status of the cluster
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Explains the current redundancy strategy of the cluster, which affects the expected SLA.
   */
  @visibility(Lifecycle.Read)
  redundancyMode?: RedundancyMode;

  /**
   * Current resource status of the cluster
   */
  @visibility(Lifecycle.Read)
  resourceState?: ResourceState;

  /**
   * Version of redis the cluster supports, e.g. '6'
   */
  @visibility(Lifecycle.Read)
  redisVersion?: string;

  /**
   * List of private endpoint connections associated with the specified Redis Enterprise cluster
   */
  @visibility(Lifecycle.Read)
  privateEndpointConnections?: PrivateEndpointConnection[];

  /**
   * The endpoint of the source resource that is currently pointing to this resource as a result of an ACR/ACRE to AMR migration.
   */
  @visibility(Lifecycle.Read)
  @added(Versions.v2025_08_01_preview)
  migratedEndpoint?: string;
}

/** A firewall rule associated with the cluster. */
@added(Versions.v2026_10_01_preview)
model FirewallRule {
  /** The name of the firewall rule, unique within the cluster ignoring case. Must be 1-80 characters and contain only letters, numbers, hyphens, or underscores. */
  name: string;

  /** An IPv4 address (for example, "203.0.113.1"), IPv4 CIDR prefix (for example, "203.0.113.0/24"), or Azure service tag (for example, "AzureCloud"). IPv6 addresses are not supported. */
  sourceAddressPrefix: string;
}

/** Cluster-level maintenance configuration. */
model MaintenanceConfiguration {
  /** Custom maintenance windows that apply to the cluster. */
  @identifiers(#[])
  maintenanceWindows?: MaintenanceWindow[];
}

/** A single custom maintenance window. */
model MaintenanceWindow {
  /** Maintenance window type. */
  type: MaintenanceWindowType;

  /** Duration in ISO-8601 format, for example 'PT5H'. */
  duration: string;

  /** Start hour (0-23) in UTC when the maintenance window begins. */
  @minValue(0)
  @maxValue(23)
  startHourUtc: int32;

  /** Recurring schedule for the maintenance window. */
  schedule: MaintenanceWindowSchedule;
}

/** Maintenance window type. */
union MaintenanceWindowType {
  string,

  /** Weekly maintenance window. */
  Weekly: "Weekly",
}

/** Schedule details for a maintenance window. */
model MaintenanceWindowSchedule {
  /** Day of week. Required when the maintenance window type is 'Weekly'. */
  dayOfWeek?: MaintenanceDayOfWeek;
}

/** Day of week. Required when the maintenance window type is 'Weekly'. */
union MaintenanceDayOfWeek {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
  Sunday: "Sunday",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
  Monday: "Monday",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
  Tuesday: "Tuesday",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
  Wednesday: "Wednesday",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
  Thursday: "Thursday",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
  Friday: "Friday",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
  Saturday: "Saturday",
}

/**
 * Encryption-at-rest configuration for the cluster.
 */
model ClusterPropertiesEncryption {
  /**
   * All Customer-managed key encryption properties for the resource. Set this to an empty object to use Microsoft-managed key encryption.
   */
  customerManagedKeyEncryption?: ClusterPropertiesEncryptionCustomerManagedKeyEncryption;
}

/**
 * All Customer-managed key encryption properties for the resource. Set this to an empty object to use Microsoft-managed key encryption.
 */
model ClusterPropertiesEncryptionCustomerManagedKeyEncryption {
  /**
   * All identity configuration for Customer-managed key settings defining which identity should be used to auth to Key Vault.
   */
  keyEncryptionKeyIdentity?: ClusterPropertiesEncryptionCustomerManagedKeyEncryptionKeyIdentity;

  /**
   * Key encryption key Url, versioned only. Ex: https://contosovault.vault.azure.net/keys/contosokek/562a4bb76b524a1493a6afe8e536ee78
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
  keyEncryptionKeyUrl?: string;
}

/**
 * All identity configuration for Customer-managed key settings defining which identity should be used to auth to Key Vault.
 */
model ClusterPropertiesEncryptionCustomerManagedKeyEncryptionKeyIdentity {
  /**
   * User assigned identity to use for accessing key encryption key Url. Ex: /subscriptions/<sub uuid>/resourceGroups/<resource group>/providers/Microsoft.ManagedIdentity/userAssignedIdentities/myId.
   */
  userAssignedIdentityResourceId?: string;

  /**
   * Only userAssignedIdentity is supported in this API version; other types may be supported in the future
   */
  identityType?: CmkIdentityType;
}

/**
 * A partial update to the Redis Enterprise cluster
 */
model ClusterUpdate {
  /**
   * The SKU to create, which affects price, performance, and features.
   */
  sku?: Sku;

  /**
   * Other properties of the cluster.
   */
  properties?: ClusterUpdateProperties;

  /**
   * The identity of the resource.
   */
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Existing usage of legacy type"
  ...Azure.ResourceManager.Legacy.ManagedServiceIdentityV4Property;

  /**
   * Resource tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  tags?: Record<string>;
}

/**
 * Properties of Redis Enterprise clusters for update operations
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
model ClusterUpdateProperties extends ClusterProperties {
  /**
   * Whether or not public network traffic can access the Redis cluster. Only 'Enabled' or 'Disabled' can be set. null is returned only for clusters created using an old API version which do not have this property and cannot be set.
   */
  #suppress "@azure-tools/typespec-azure-core/no-nullable" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
  publicNetworkAccess?: PublicNetworkAccess | null;
}

/**
 * The response of a list-all operation.
 */
model ClusterList is Azure.Core.Page<Cluster>;

/**
 * The response of a list-all operation.
 */
model DatabaseList is Azure.Core.Page<Database>;

/**
 * Properties for creating Redis Enterprise databases
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
model DatabaseCreateProperties extends DatabaseProperties {
  /**
   * This property can be Enabled/Disabled to allow or deny access with the current access keys. Can be updated even after database is created. Default is Disabled.
   */
  accessKeysAuthentication?: AccessKeysAuthentication = AccessKeysAuthentication.Disabled;
}

/**
 * Properties of Redis Enterprise databases, as opposed to general resource properties like location, tags
 */
model DatabaseProperties {
  /**
   * Specifies whether redis clients can connect using TLS-encrypted or plaintext redis protocols. Default is TLS-encrypted.
   */
  clientProtocol?: Protocol;

  /**
   * TCP port of the database endpoint. Specified at create time. Defaults to an available port.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  port?: int32;

  /**
   * Current provisioning status of the database
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Current resource status of the database
   */
  @visibility(Lifecycle.Read)
  resourceState?: ResourceState;

  /**
   * Clustering policy - default is OSSCluster. This property can be updated only if the current value is NoCluster. If the value is OSSCluster or EnterpriseCluster, it cannot be updated without deleting the database.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  clusteringPolicy?: ClusteringPolicy;

  /**
   * Redis eviction policy - default is VolatileLRU
   */
  evictionPolicy?: EvictionPolicy;

  /**
   * Default lifetime, in seconds, for newly written cache keys that do not specify an expiration. When omitted, no default expiration is applied.
   */
  @added(Versions.v2026_10_01_preview)
  @minValue(1)
  ttl?: int32;

  /**
   * Persistence settings
   */
  persistence?: Persistence;

  /**
   * Optional set of redis modules to enable in this database - modules can only be added at creation time.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  @identifiers(#["name"])
  modules?: Module[];

  /**
   * Optional set of properties to configure geo replication for this database.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  geoReplication?: DatabasePropertiesGeoReplication;

  /**
   * Version of Redis the database is running on, e.g. '6.0'
   */
  @visibility(Lifecycle.Read)
  redisVersion?: string;

  /**
   * Option to defer upgrade when newest version is released - default is NotDeferred. Learn more: https://aka.ms/redisversionupgrade
   */
  deferUpgrade?: DeferUpgradeSetting;

  /**
   * This property can be Enabled/Disabled to allow or deny access with the current access keys. Can be updated even after database is created.
   */
  accessKeysAuthentication?: AccessKeysAuthentication;

  /**
   * Specifies which keyspace events should trigger notifications. Default is an empty string, meaning this feature is disabled. When enabled, at least 'K' (keyspace events) or 'E' (keyevent events) must be present. For example, 'AKE' enables all standard events. See https://redis.io/docs/latest/develop/use/keyspace-notifications/ for the complete list of event types.
   */
  @added(Versions.v2026_02_01_preview)
  notifyKeyspaceEvents?: string;
}

/**
 * Persistence-related configuration for the Redis Enterprise database
 */
model Persistence {
  /**
   * Sets whether AOF is enabled. Note that at most one of AOF or RDB persistence may be enabled.
   */
  aofEnabled?: boolean;

  /**
   * Sets whether RDB is enabled. Note that at most one of AOF or RDB persistence may be enabled.
   */
  rdbEnabled?: boolean;

  /**
   * Sets the frequency at which data is written to disk. Defaults to '1s', meaning 'every second'. Note that the 'always' setting is deprecated, because of its performance impact.
   */
  aofFrequency?: AofFrequency;

  /**
   * Sets the frequency at which a snapshot of the database is created.
   */
  rdbFrequency?: RdbFrequency;
}

/**
 * Specifies configuration of a redis module
 */
model Module {
  /**
   * The name of the module, e.g. 'RedisBloom', 'RediSearch', 'RedisTimeSeries'
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  name: string;

  /**
   * Configuration options for the module, e.g. 'ERROR_RATE 0.01 INITIAL_SIZE 400'.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  args?: string;

  /**
   * The version of the module, e.g. '1.0'.
   */
  @visibility(Lifecycle.Read)
  version?: string;
}

/**
 * Optional set of properties to configure geo replication for this database.
 */
model DatabasePropertiesGeoReplication {
  /**
   * Name for the group of linked database resources
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  groupNickname?: string;

  /**
   * List of database resources to link with this database
   */
  linkedDatabases?: LinkedDatabase[];
}

/**
 * Specifies details of a linked database resource.
 */
model LinkedDatabase {
  /**
   * Resource ID of a database resource to link with this database.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  id?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Cache/redisEnterprise/databases";
    }
  ]>;

  /**
   * State of the link between the database resources.
   */
  @visibility(Lifecycle.Read)
  state?: LinkState;
}

/**
 * Common fields that are returned in the response for all Azure Resource Manager resources
 */
model ResourceAutoGenerated {
  /**
   * Fully qualified resource ID for the resource. Ex - /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/{resourceProviderNamespace}/{resourceType}/{resourceName}
   */
  @visibility(Lifecycle.Read)
  id?: string;

  /**
   * The name of the resource
   */
  @visibility(Lifecycle.Read)
  name?: string;

  /**
   * The type of the resource. E.g. "Microsoft.Compute/virtualMachines" or "Microsoft.Storage/storageAccounts"
   */
  @visibility(Lifecycle.Read)
  type?: string;

  /**
   * Azure Resource Manager metadata containing createdBy and modifiedBy information.
   */
  @visibility(Lifecycle.Read)
  systemData?: SystemData;
}

/**
 * A partial update to the Redis Enterprise database
 */
model DatabaseUpdate {
  /**
   * Properties of the database.
   */
  properties?: DatabaseUpdateProperties;
}

/**
 * Properties for updating Redis Enterprise databases
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
model DatabaseUpdateProperties extends DatabaseProperties {
  /**
   * This property can be Enabled/Disabled to allow or deny access with the current access keys. Can be updated even after database is created. Default is Disabled.
   */
  accessKeysAuthentication?: AccessKeysAuthentication;
}

/**
 * The secret access keys used for authenticating connections to redis
 */
model AccessKeys {
  /**
   * The current primary key that clients can use to authenticate
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/secret-prop" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  primaryKey?: string;

  /**
   * The current secondary key that clients can use to authenticate
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/secret-prop" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  secondaryKey?: string;
}

/**
 * Specifies which access keys to reset to a new random value.
 */
model RegenerateKeyParameters {
  /**
   * Which access key to regenerate.
   */
  keyType: AccessKeyType;
}

/**
 * Parameters for a Redis Enterprise import operation.
 */
model ImportClusterParameters {
  /**
   * SAS URIs for the target blobs to import from
   */
  sasUris: SecretUri[];
}

@secret
scalar SecretUri extends string;

/**
 * Parameters for a Redis Enterprise export operation.
 */
model ExportClusterParameters {
  /**
   * SAS URI for the target directory to export to
   */
  @secret
  sasUri: string;
}

/**
 * Properties of Redis Enterprise database access policy assignment.
 */
model AccessPolicyAssignmentProperties {
  /**
   * Current provisioning status of the access policy assignment.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * **Deprecated.** This property always returns "default". Use `accessString` to configure custom Redis ACL permissions instead.
   */
  @removed(Versions.v2026_05_01_preview)
  @renamedFrom(Versions.v2026_05_01_preview, "accessPolicyName")
  @pattern("^([a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9]|[a-zA-Z0-9])$")
  accessPolicyNameBeforeCustomAccessString: string;

  /**
   * **Deprecated.** This property always returns "default". Use `accessString` to configure custom Redis ACL permissions instead.
   */
  #deprecated "`accessPolicyName` is being deprecated. Use `accessString` to configure custom Redis ACL permissions instead."
  @added(Versions.v2026_05_01_preview)
  @removed(Versions.v2026_09_01)
  @renamedFrom(Versions.v2026_09_01, "accessPolicyName")
  @pattern("^([a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9]|[a-zA-Z0-9])$")
  accessPolicyNameWithCustomAccessString?: string;

  /**
   * Name of access policy under specific access policy assignment. Only "default" policy is supported for now.
   */
  @added(Versions.v2026_09_01)
  @removed(Versions.v2026_10_01_preview)
  @renamedFrom(Versions.v2026_10_01_preview, "accessPolicyName")
  @pattern("^([a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9]|[a-zA-Z0-9])$")
  accessPolicyNameBeforeCustomAccessStringReintroduction: string;

  /**
   * **Deprecated.** This property always returns "default". Use `accessString` to configure custom Redis ACL permissions instead.
   */
  #deprecated "`accessPolicyName` is being deprecated. Use `accessString` to configure custom Redis ACL permissions instead."
  @added(Versions.v2026_10_01_preview)
  @pattern("^([a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9]|[a-zA-Z0-9])$")
  accessPolicyName?: string;

  /**
   * The Redis ACL permissions string applied to this assignment, for example `+@read ~cache:*`. Defaults to `+@all ~*` if not specified.
   */
  @added(Versions.v2026_05_01_preview)
  @removed(Versions.v2026_09_01)
  @renamedFrom(Versions.v2026_09_01, "accessString")
  accessStringPreviousPreview?: string;

  /**
   * The Redis ACL permissions string applied to this assignment, for example `+@read ~cache:*`. Defaults to `+@all ~*` if not specified.
   */
  @added(Versions.v2026_10_01_preview)
  accessString?: string;

  /**
   * Provisioning error details when the access string failed to apply (e.g., invalid ACL syntax). Null when provisioning succeeded.
   */
  @visibility(Lifecycle.Read)
  @added(Versions.v2026_05_01_preview)
  @removed(Versions.v2026_09_01)
  @renamedFrom(Versions.v2026_09_01, "provisioningError")
  provisioningErrorPreviousPreview?: AccessPolicyAssignmentProvisioningErrorPreviousPreview;

  /**
   * Provisioning error details when the access string failed to apply (e.g., invalid ACL syntax). Null when provisioning succeeded.
   */
  @visibility(Lifecycle.Read)
  @added(Versions.v2026_10_01_preview)
  provisioningError?: AccessPolicyAssignmentProvisioningError;

  /**
   * The user associated with the access policy.
   */
  user: AccessPolicyAssignmentPropertiesUser;
}

/**
 * The user associated with the access policy.
 */
model AccessPolicyAssignmentPropertiesUser {
  /**
   * The object ID of the user.
   */
  objectId?: string;
}

/**
 * Error details for access policy assignment provisioning failures.
 */
@added(Versions.v2026_05_01_preview)
@removed(Versions.v2026_09_01)
@renamedFrom(Versions.v2026_09_01, "AccessPolicyAssignmentProvisioningError")
model AccessPolicyAssignmentProvisioningErrorPreviousPreview {
  /**
   * Machine-readable error code (e.g., "InvalidAccessString").
   */
  code: string;

  /**
   * Human-readable error message describing the failure.
   */
  message: string;

  /**
   * The property that caused the error (e.g., "properties.accessString").
   */
  target?: string;
}

/**
 * Error details for access policy assignment provisioning failures.
 */
@added(Versions.v2026_10_01_preview)
model AccessPolicyAssignmentProvisioningError {
  /**
   * Machine-readable error code (e.g., "InvalidAccessString").
   */
  code: string;

  /**
   * Human-readable error message describing the failure.
   */
  message: string;

  /**
   * The property that caused the error (e.g., "properties.accessString").
   */
  target?: string;
}

/**
 * The response of a list-all operation.
 */
model AccessPolicyAssignmentList is Azure.Core.Page<AccessPolicyAssignment>;

/**
 * The response of a listSkusForScaling operation.
 */
model SkuDetailsList {
  /**
   * List of SKUS available to scale up or scale down.
   */
  skus?: SkuDetails[];
}

/**
 * Details of a Redis Enterprise cluster SKU.
 */
model SkuDetails {
  /**
   * The name of the SKU.
   */
  @visibility(Lifecycle.Read)
  name?: string;

  /**
   * The cache size in GB.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
  @visibility(Lifecycle.Read)
  sizeInGB?: float32;
}

/**
 * Parameters for a Redis Enterprise Active Geo Replication Force Unlink operation.
 */
model ForceUnlinkParameters {
  /**
   * The resource IDs of the database resources to be unlinked.
   */
  ids: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Cache/redisEnterprise/databases";
    }
  ]>[];
}

/**
 * Parameters for reconfiguring active geo-replication, of an existing database that was previously unlinked from a replication group.
 */
model ForceLinkParameters {
  /**
   * Properties to configure geo replication for this database.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  geoReplication: ForceLinkParametersGeoReplication;
}

/**
 * Properties to configure geo replication for this database.
 */
model ForceLinkParametersGeoReplication {
  /**
   * The name of the group of linked database resources. This should match the existing replication group name.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  groupNickname?: string;

  /**
   * The resource IDs of the databases that are expected to be linked and included in the replication group. This parameter is used to validate that the linking is to the expected (unlinked) part of the replication group, if it is splintered.
   */
  linkedDatabases?: LinkedDatabase[];
}

/**
 * Common error response for all Azure Resource Manager APIs to return error details for failed operations. (This also follows the OData error response format.).
 */
@error
model ErrorResponseAutoGenerated {
  /**
   * The error object.
   */
  error?: ErrorDetailAutoGenerated;
}

/**
 * The error detail.
 */
model ErrorDetailAutoGenerated {
  /**
   * The error code.
   */
  @visibility(Lifecycle.Read)
  code?: string;

  /**
   * The error message.
   */
  @visibility(Lifecycle.Read)
  message?: string;

  /**
   * The error target.
   */
  @visibility(Lifecycle.Read)
  target?: string;

  /**
   * The error details.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["message", "target"])
  details?: ErrorDetailAutoGenerated[];

  /**
   * The error additional info.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  additionalInfo?: ErrorAdditionalInfo[];
}

/**
 * Parameters for a Redis Enterprise active geo-replication flush operation
 */
model FlushParameters {
  /**
   * The identifiers of all the other database resources in the georeplication group to be flushed.
   */
  ids?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Cache/redisEnterprise/databases";
    }
  ]>[];
}

/**
 * The response of a list-all migrations.
 */
model MigrationList is Azure.Core.Page<Migration>;

/**
 * Properties for Redis Enterprise migration operation.
 */
@discriminator("sourceType")
model MigrationProperties {
  /**
   * Describes the source of the migration operation.
   */
  sourceType: SourceType;

  /**
   * The Azure resource ID of the Azure Managed Redis destination cache to migrate.
   */
  @visibility(Lifecycle.Read)
  targetResourceId?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Cache/redisEnterprise";
    }
  ]>;

  /**
   * Current provisioning status of the migration
   */
  @visibility(Lifecycle.Read)
  provisioningState?: MigrationProvisioningState;

  /**
   * Additional details about the migration operation's status in free text format.
   */
  #suppress "@azure-tools/typespec-azure-core/no-nullable" "The service serializes this read-only property as explicit null when no status details are present, so nullability is distinct from optionality."
  @typeChangedFrom(Versions.v2026_09_01, string)
  @visibility(Lifecycle.Read)
  statusDetails?: string | null;

  /**
   * The timestamp when the migration operation was created.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  creationTime?: utcDateTime;

  /**
   * The timestamp when the migration operation was last updated.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastModifiedTime?: utcDateTime;

  /**
   * The timestamp until which a successful migration remains eligible to be undone (rolled back) to the source cache. This property is only returned while the migration is in the Succeeded state, and is calculated from the time the migration succeeded plus the rollback window. After this time the source cache is released and the migration can no longer be undone.
   */
  @added(Versions.v2026_09_01)
  @visibility(Lifecycle.Read)
  rollbackEligibleUntil?: utcDateTime;
}

/**
 * Parameters supplied to the undo migration operation.
 */
model MigrationUndoRequest {
  /**
   * The reason for undoing (rolling back) the migration. Choose the value that best describes why the rollback is needed. This information helps us improve the migration experience and does not change how the rollback is performed.
   */
  rollbackReason?: MigrationRollbackReason;
}

/**
 * The reason a migration operation is being undone (rolled back).
 */
#suppress "@azure-tools/typespec-azure-core/no-enum" "Closed set: `Other` is the catch-all, and the property is request-only, so clients are never handed a value they cannot parse."
enum MigrationRollbackReason {
  /**
   * The target cache did not meet the expected performance characteristics.
   */
  Performance: "performance",

  /**
   * The target cache was not compatible with the client application or workload.
   */
  Compatibility: "compatibility",

  /**
   * The client application was unable to connect to the target cache.
   */
  ClientConnection: "clientConnection",

  /**
   * The target cache did not meet the expected cost characteristics.
   */
  Cost: "cost",

  /**
   * The migration was performed as a test and is being reverted.
   */
  Testing: "testing",

  /**
   * The target cache did not meet the expected stability characteristics.
   */
  Stability: "stability",

  /**
   * Data was lost during or after the migration.
   */
  DataLoss: "dataLoss",

  /**
   * The migration is being undone for a reason not covered by the other values.
   */
  Other: "other",
}

/**
 * Properties for Redis Enterprise migration operation for Azure Cache for Redis.
 */
model AzureCacheForRedisMigrationProperties extends MigrationProperties {
  /**
   * The source resource ID to migrate from. This is the resource ID of the Azure Cache for Redis.
   */
  sourceResourceId: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Cache/redis";
    }
  ]>;

  /**
   * Sets whether the DNS is switched automatically after the data is transferred from the source cache to the target cache. This property must be true during the preview.
   */
  switchDns: boolean;

  /**
   * Sets whether the data is migrated from source to target or not. This property must be true during the preview.
   */
  @removed(Versions.v2026_09_01)
  @renamedFrom(Versions.v2026_09_01, "skipDataMigration")
  skipDataMigrationPreview: boolean;

  /**
   * Sets whether the data is migrated from source to target or not. Set this property to true to skip data migration.
   */
  @added(Versions.v2026_09_01)
  skipDataMigration: boolean;

  /**
   * Sets whether to ignore warnings when performing validation of the migration request. If this property is true, warning-level disparities between the source and target resources will be ignored, and the request will only fail validation if there are error-level disparities. The default value is false.
   */
  forceMigrate?: boolean;

  /**
   * Describes the source of the migration operation.
   */
  sourceType: "AzureCacheForRedis";
}

/**
 * Properties for validating migration from Azure Cache for Redis to Redis Enterprise.
 */
model MigrationValidationRequest {
  /**
   * The source resource ID to validate migration from. This is the resource ID of the Azure Cache for Redis.
   */
  sourceResourceId: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Cache/redis";
    }
  ]>;

  /**
   * Sets whether the data is migrated from source to target or not. The default value is true.
   */
  skipDataMigration?: boolean;

  /**
   * Sets whether to ignore warnings when validating if the source cache can be migrated to the target cache. If this property is true, the isValid property in the response will ignore warning-level disparities between the source and target resource. The default value is false.
   */
  @removed(Versions.v2026_09_01)
  forceMigrate?: boolean;
}

/**
 * Response for migration validation operation.
 */
model MigrationValidationResponse {
  /**
   * Indicates whether the migration validation passed.
   */
  isValid: boolean;

  /**
   * List of validation errors that prevent migration.
   */
  @identifiers(#[])
  errors?: MigrationValidationError[];

  /**
   * List of validation warnings that may impact migration.
   */
  @identifiers(#[])
  warnings?: MigrationValidationWarning[];
}

/**
 * Represents a validation error that prevents migration.
 */
model MigrationValidationError {
  /**
   * List of specific disparities that cause this error.
   */
  @identifiers(#[])
  disparities: MigrationValidationDisparity[];
}

/**
 * Represents a validation warning that may impact migration.
 */
model MigrationValidationWarning {
  /**
   * List of specific disparities that cause this warning.
   */
  @identifiers(#[])
  disparities: MigrationValidationDisparity[];
}

/**
 * Represents a specific validation issue found during migration validation.
 */
model MigrationValidationDisparity {
  /**
   * A localized string denoting the category of the validation issue. Examples are "Region", "Data", "Identity", "Clustering Mode", and "TLS".
   */
  category: string;

  /**
   * Detailed message describing the validation issue.
   */
  message: string;
}
