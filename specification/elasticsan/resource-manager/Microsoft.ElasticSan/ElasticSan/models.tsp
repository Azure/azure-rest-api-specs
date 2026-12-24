import "@typespec/rest";
import "@typespec/http";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/versioning";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.Core;
using Azure.ResourceManager;
using Azure.ResourceManager.Foundations;
using TypeSpec.Versioning;

namespace Microsoft.ElasticSan;

/**
 * The sku name.
 */
union SkuName {
  string,

  /**
   * Premium locally redundant storage
   */
  Premium_LRS: "Premium_LRS",

  /**
   * Premium zone redundant storage
   */
  Premium_ZRS: "Premium_ZRS",

  /**
   * Locally redundant storage. Supported only for ElasticSanVersion V2.
   */
  @added(Versions.v2026_05_01_preview)
  ElasticSAN_LRS: "ElasticSAN_LRS",
}

/**
 * Provisioning state of the iSCSI Target.
 */
union ProvisioningStates {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Invalid: "Invalid",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Succeeded: "Succeeded",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Failed: "Failed",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Canceled: "Canceled",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Pending: "Pending",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Creating: "Creating",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Updating: "Updating",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Deleting: "Deleting",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Deleted: "Deleted",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Restoring: "Restoring",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @added(Versions.v2026_05_01_preview)
  SoftDeleting: "SoftDeleting",
}

/**
 * Elastic San appliance version.
 */
@added(Versions.v2026_05_01_preview)
union ElasticSanVersion {
  string,

  /**
   * Version 1 of the Elastic San appliance.
   */
  V1: "V1",

  /**
   * Version 2 of the Elastic San appliance.
   */
  V2: "V2",
}

/**
 * The private endpoint connection status.
 */
union PrivateEndpointServiceConnectionStatus {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Pending: "Pending",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Approved: "Approved",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Failed: "Failed",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Rejected: "Rejected",
}

/**
 * Allow or disallow public network access to ElasticSan. Value is optional but if passed in, must be 'Enabled' or 'Disabled'.
 */
union PublicNetworkAccess {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Enabled: "Enabled",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Disabled: "Disabled",
}

/**
 * Enable or Disable scale up setting on Elastic San Appliance.
 */
union AutoScalePolicyEnforcement {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  None: "None",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Enabled: "Enabled",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Disabled: "Disabled",
}

/**
 * Quality of Service tier for the volume group, applicable for ElasticSanVersion V2 only.
 */
@added(Versions.v2026_05_01_preview)
union QualityOfService {
  string,

  /**
   * General purpose tier.
   */
  GeneralPurpose: "GeneralPurpose",

  /**
   * Performance critical tier.
   */
  PerformanceCritical: "PerformanceCritical",
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@added(Versions.v2026_05_01_preview)
union `x-ms-access-soft-deleted-resources` {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  `true`: "true",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  `false`: "false",
}

/**
 * The identity type.
 */
union IdentityType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  None: "None",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  SystemAssigned: "SystemAssigned",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  UserAssigned: "UserAssigned",
}

/**
 * Storage Target type.
 */
union StorageTargetType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Iscsi: "Iscsi",

  /**
   * Direct attach storage target type.
   */
  @added(Versions.v2026_05_01_preview)
  DirectAttach: "DirectAttach",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  None: "None",
}

/**
 * The type of key used to encrypt the data of the disk.
 */
union EncryptionType {
  string,

  /**
   * Volume is encrypted at rest with Platform managed key. It is the default encryption type.
   */
  EncryptionAtRestWithPlatformKey: "EncryptionAtRestWithPlatformKey",

  /**
   * Volume is encrypted at rest with Customer managed key that can be changed and revoked by a customer.
   */
  EncryptionAtRestWithCustomerManagedKey: "EncryptionAtRestWithCustomerManagedKey",
}

/**
 * The action of virtual network rule.
 */
union Action {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Allow: "Allow",
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
union PolicyState {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Enabled: "Enabled",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Disabled: "Disabled",
}

/**
 * This enumerates the possible sources of a volume creation.
 */
union VolumeCreateOption {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  None: "None",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  VolumeSnapshot: "VolumeSnapshot",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  DiskSnapshot: "DiskSnapshot",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Disk: "Disk",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  DiskRestorePoint: "DiskRestorePoint",

  /**
   * Create a clone of an existing Elastic SAN volume. The source must be in the same volume group, which must be a Performance Critical volume group with the DirectAttach protocol. cloneDetails.replicaType selects a Thin or Full clone, and sizeGiB must equal the source volume's size. Clones and instant-access snapshots of a source volume count against one shared per-volume limit. A volume that is itself a clone can be used as a source only once its dataCopyStatus is Completed.
   */
  @added(Versions.v2027_02_01_preview)
  Volume: "Volume",
}

/**
 * Operational status of the resource.
 */
union OperationalStatus {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Invalid: "Invalid",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Unknown: "Unknown",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Healthy: "Healthy",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Unhealthy: "Unhealthy",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Updating: "Updating",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Running: "Running",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Stopped: "Stopped",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  `Stopped (deallocated)`: "Stopped (deallocated)",
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
union `x-ms-delete-snapshots` {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  `true`: "true",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  `false`: "false",
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
union `x-ms-force-delete` {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  `true`: "true",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  `false`: "false",
}

/**
 * Whether deleting a source volume also deletes its dependent clones.
 */
@added(Versions.v2027_02_01_preview)
union `x-ms-delete-clones` {
  string,

  /**
   * Delete the dependent clones together with the source volume.
   */
  `true`: "true",

  /**
   * Do not delete dependent clones. The delete is rejected while the volume has dependent clones.
   */
  `false`: "false",
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@added(Versions.v2026_05_01_preview)
union DeleteType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  permanent: "permanent",
}

/**
 * The state of snapshot which determines the access availability of the snapshot.
 */
@added(Versions.v2026_05_01_preview)
union SnapshotAccessState {
  string,

  /**
   * Default value.
   */
  Unknown: "Unknown",

  /**
   * The snapshot cannot be used for restore, copy or download to offline.
   */
  Pending: "Pending",

  /**
   * The snapshot can be used for restore, copy to different region, and download to offline.
   */
  Available: "Available",

  /**
   * The snapshot can be used for restoring volumes with fast performance but cannot be copied or downloaded.
   */
  InstantAccess: "InstantAccess",

  /**
   * The snapshot can be used for restoring volumes with fast performance, copied and downloaded.
   */
  AvailableWithInstantAccess: "AvailableWithInstantAccess",
}

/**
 * List of SKU Information objects
 */
model SkuInformationList is Azure.Core.Page<SkuInformation>;
@@visibility(SkuInformationList.value, Lifecycle.Read);

/**
 * ElasticSAN SKU and its properties
 */
model SkuInformation {
  /**
   * Sku Name
   */
  name: SkuName;

  /**
   * Sku Tier
   */
  tier?: SkuTier;

  /**
   * The type of the resource.
   */
  @visibility(Lifecycle.Read)
  resourceType?: string;

  /**
   * The set of locations that the SKU is available. This will be supported and registered Azure Geo Regions (e.g. West US, East US, Southeast Asia, etc.).
   */
  @visibility(Lifecycle.Read)
  locations?: string[];

  /**
   * Availability of the SKU for the location/zone
   */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  locationInfo?: SkuLocationInfo[];

  /**
   * The capability information in the specified SKU.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  capabilities?: SKUCapability[];
}

/**
 * The location info.
 */
model SkuLocationInfo {
  /**
   * The location.
   */
  @visibility(Lifecycle.Read)
  location?: string;

  /**
   * The zones.
   */
  @visibility(Lifecycle.Read)
  zones?: string[];

  /**
   * Details of capabilities available in each zone.
   */
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  zoneDetails?: SkuZoneDetails[];
}

/**
 * Details of capabilities available in each zone.
 */
@added(Versions.v2026_05_01_preview)
model SkuZoneDetails {
  /**
   * The zone(s).
   */
  @visibility(Lifecycle.Read)
  name?: string[];

  /**
   * The capabilities supported in the zone(s).
   */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  capabilities?: SKUCapability[];
}

/**
 * The capability information in the specified SKU.
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model SKUCapability {
  /**
   * The name of capability.
   */
  @visibility(Lifecycle.Read)
  name?: string;

  /**
   * A string value to indicate states of given capability.
   */
  @visibility(Lifecycle.Read)
  value?: string;
}

/**
 * List of Elastic Sans
 */
model ElasticSanList is Azure.Core.Page<ElasticSan>;

/**
 * Elastic San response properties.
 */
model ElasticSanProperties {
  /**
   * resource sku
   */
  sku: Sku;

  /**
   * Logical zone for Elastic San resource; example: ["1"].
   */
  availabilityZones?: string[];

  /**
   * State of the operation on the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningStates;

  /**
   * Base size of the Elastic San appliance in TiB.
   */
  @madeOptional(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  baseSizeTiB?: int64;

  /**
   * Extended size of the Elastic San appliance in TiB.
   */
  @madeOptional(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  extendedCapacitySizeTiB?: int64;

  /**
   * Total size of the provisioned Volumes in GiB.
   */
  @visibility(Lifecycle.Read)
  totalVolumeSizeGiB?: int64;

  /**
   * Total number of volume groups in this Elastic San appliance.
   */
  @visibility(Lifecycle.Read)
  volumeGroupCount?: int64;

  /**
   * Total Provisioned IOPS of the Elastic San appliance.
   */
  @removed(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read)
  @renamedFrom(Versions.v2026_05_01_preview, "totalIops")
  oldTotalIops?: int64;

  /**
   * Total Provisioned IOPS of the Elastic San appliance. Settable only for ElasticSanVersion V2, where it is required; read-only for V1.
   */
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  totalIops?: int64;

  /**
   * Total Provisioned MBps Elastic San appliance.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @removed(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read)
  @renamedFrom(Versions.v2026_05_01_preview, "totalMBps")
  oldTotalMBps?: int64;

  /**
   * Total Provisioned MBps Elastic San appliance. Settable only for ElasticSanVersion V2, where it is required; read-only for V1.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  totalMBps?: int64;

  /**
   * Total size of the Elastic San appliance in TB.
   */
  @removed(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read)
  @renamedFrom(Versions.v2026_05_01_preview, "totalSizeTiB")
  oldTotalSizeTiB?: int64;

  /**
   * Total size of the Elastic San appliance in TB. Settable only for ElasticSanVersion V2, where it is required; read-only for V1.
   */
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  totalSizeTiB?: int64;

  /**
   * The list of Private Endpoint Connections.
   */
  @visibility(Lifecycle.Read)
  privateEndpointConnections?: PrivateEndpointConnection[];

  /**
   * Allow or disallow public network access to ElasticSan. Value is optional but if passed in, must be 'Enabled' or 'Disabled'.
   */
  publicNetworkAccess?: PublicNetworkAccess;

  /**
   * Auto Scale Properties for Elastic San Appliance.
   */
  autoScaleProperties?: AutoScaleProperties;

  /**
   * Elastic San appliance version. Defaults to V1 if not specified.
   */
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  version?: ElasticSanVersion;

  /**
   * Used capacity in GiB.
   */
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read)
  usedCapacityGiB?: int64;

  /**
   * Total IOPS reserved by all the volume groups under an ElasticSan
   */
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read)
  @minValue(0)
  totalReservedIops?: int32;

  /**
   * Total MBps reserved by all the volume groups under an ElasticSan
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read)
  @minValue(0)
  totalReservedMBps?: int32;
}

/**
 * The SKU name. Required for account creation; optional for update.
 */
model Sku {
  /**
   * The sku name.
   */
  name: SkuName;

  /**
   * The sku tier.
   */
  tier?: SkuTier;
}

/**
 *  Response for PrivateEndpoint connection properties
 */
model PrivateEndpointConnectionProperties {
  /**
   * Provisioning State of Private Endpoint connection resource
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningStates;

  /**
   * Private Endpoint resource
   */
  privateEndpoint?: PrivateEndpoint;

  /**
   * Private Link Service Connection State.
   */
  privateLinkServiceConnectionState: PrivateLinkServiceConnectionState;

  /**
   *  List of resources private endpoint is mapped
   */
  groupIds?: string[];
}

/**
 * Response for PrivateEndpoint
 */
model PrivateEndpoint {
  /**
   * The ARM identifier for Private Endpoint
   */
  @visibility(Lifecycle.Read)
  id?: string;
}

/**
 * Response for Private Link Service Connection state
 */
model PrivateLinkServiceConnectionState {
  /**
   * Indicates whether the connection has been Approved/Rejected/Removed by the owner of the service.
   */
  status?: PrivateEndpointServiceConnectionStatus;

  /**
   * The reason for approval/rejection of the connection.
   */
  description?: string;

  /**
   * A message indicating if changes on the service provider require any updates on the consumer.
   */
  actionsRequired?: string;
}

/**
 * The auto scale settings on Elastic San Appliance.
 */
model AutoScaleProperties {
  /**
   * Scale up settings on Elastic San Appliance.
   */
  scaleUpProperties?: ScaleUpProperties;
}

/**
 * Scale up properties on Elastic San Appliance.
 */
model ScaleUpProperties {
  /**
   * Unused size on Elastic San appliance in TiB.
   */
  unusedSizeTiB?: int64;

  /**
   * Unit to increase Capacity Unit on Elastic San appliance in TiB.
   */
  increaseCapacityUnitByTiB?: int64;

  /**
   * Maximum scale up size on Elastic San appliance in TiB.
   */
  capacityUnitScaleUpLimitTiB?: int64;

  /**
   * Enable or Disable scale up setting on Elastic San Appliance.
   */
  autoScalePolicyEnforcement?: AutoScalePolicyEnforcement;
}

/**
 * Response for ElasticSan update request.
 */
model ElasticSanUpdate {
  /**
   * Properties of ElasticSan.
   */
  #suppress "@azure-tools/typespec-azure-core/no-private-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  properties?: ElasticSanUpdateProperties;

  /**
   * Update tags
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  tags?: Record<string>;
}

/**
 * Elastic San update properties.
 */
model ElasticSanUpdateProperties {
  /**
   * Base size of the Elastic San appliance in TiB.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  @visibility(Lifecycle.Update)
  baseSizeTiB?: int64;

  /**
   * Extended size of the Elastic San appliance in TiB.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  @visibility(Lifecycle.Update)
  extendedCapacitySizeTiB?: int64;

  /**
   * Allow or disallow public network access to ElasticSan Account. Value is optional but if passed in, must be 'Enabled' or 'Disabled'.
   */
  publicNetworkAccess?: PublicNetworkAccess;

  /**
   * Auto Scale Properties for Elastic San Appliance.
   */
  autoScaleProperties?: AutoScaleProperties;

  /**
   * Total Provisioned IOPS of the Elastic San appliance. Supported only for ElasticSanVersion V2.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Update)
  totalIops?: int64;

  /**
   * Total Provisioned MBps Elastic San appliance. Supported only for ElasticSanVersion V2.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Update)
  totalMBps?: int64;

  /**
   * Total size of the Elastic San appliance in TB. Supported only for ElasticSanVersion V2.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Update)
  totalSizeTiB?: int64;
}

/**
 * List of Volume Groups
 */
model VolumeGroupList is Azure.Core.Page<VolumeGroup>;

/**
 * Identity for the resource.
 */
model Identity {
  /**
   * The principal ID of resource identity.
   */
  @visibility(Lifecycle.Read)
  principalId?: string;

  /**
   * The tenant ID of resource.
   */
  @visibility(Lifecycle.Read)
  tenantId?: string;

  /**
   * The identity type.
   */
  type: IdentityType;

  /**
   * Gets or sets a list of key value pairs that describe the set of User Assigned identities that will be used with this volume group. The key is the ARM resource identifier of the identity.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  userAssignedIdentities?: Record<UserAssignedIdentity>;
}

/**
 * UserAssignedIdentity for the resource.
 */
model UserAssignedIdentity {
  /**
   * The principal ID of the identity.
   */
  @visibility(Lifecycle.Read)
  principalId?: string;

  /**
   * The client ID of the identity.
   */
  @visibility(Lifecycle.Read)
  clientId?: string;
}

/**
 * The sku tier.
 */
union SkuTier {
  string,

  /**
   * Premium Tier
   */
  Premium: "Premium",
}

/**
 * VolumeGroup response properties.
 */
model VolumeGroupProperties {
  /**
   * State of the operation on the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningStates;

  /**
   * Type of storage target
   */
  protocolType?: StorageTargetType;

  /**
   * Type of encryption
   */
  encryption?: EncryptionType;

  /**
   * Encryption Properties describing Key Vault and Identity information
   */
  encryptionProperties?: EncryptionProperties;

  /**
   * A collection of rules governing the accessibility from specific network locations.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  networkAcls?: NetworkRuleSet;

  /**
   * The list of Private Endpoint Connections.
   */
  @visibility(Lifecycle.Read)
  privateEndpointConnections?: PrivateEndpointConnection[];

  /**
   * A boolean indicating whether or not Data Integrity Check is enabled
   */
  enforceDataIntegrityCheckForIscsi?: boolean;

  /**
   * A boolean indicating whether or not Encryption in Transit is enabled, supported only for ISCSI protocol.
   */
  @added(Versions.v2026_05_01_preview)
  encryptionInTransit?: boolean;

  /**
   * Reserved IOPS allocated for this volume group, applicable for QualityOfService PerformanceCritical only.
   */
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  @minValue(0)
  reservedIops?: int32;

  /**
   * Reserved MBps allocated for this volume group, applicable for QualityOfService PerformanceCritical only.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  @minValue(0)
  reservedMBps?: int32;

  /**
   * Quality of Service tier for the volume group, applicable for ElasticSanVersion V2 only.
   */
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  qualityOfService?: QualityOfService;

  /**
   * The retention policy for the soft deleted volume group and its associated resources.
   */
  @added(Versions.v2026_05_01_preview)
  deleteRetentionPolicy?: DeleteRetentionPolicy;
}

/**
 * The encryption settings on the volume group.
 */
model EncryptionProperties {
  /**
   * Properties provided by key vault.
   */
  keyVaultProperties?: KeyVaultProperties;

  /**
   * The identity to be used with service-side encryption at rest.
   */
  identity?: EncryptionIdentity;
}

/**
 * Properties of key vault.
 */
model KeyVaultProperties {
  /**
   * The name of KeyVault key.
   */
  keyName?: string;

  /**
   * The version of KeyVault key.
   */
  keyVersion?: string;

  /**
   * The Uri of KeyVault.
   */
  keyVaultUri?: url;

  /**
   * The object identifier of the current versioned Key Vault Key in use.
   */
  @visibility(Lifecycle.Read)
  currentVersionedKeyIdentifier?: string;

  /**
   * Timestamp of last rotation of the Key Vault Key.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastKeyRotationTimestamp?: utcDateTime;

  /**
   * This is a read only property that represents the expiration time of the current version of the customer managed key used for encryption.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  currentVersionedKeyExpirationTimestamp?: utcDateTime;
}

/**
 * Encryption identity for the volume group.
 */
model EncryptionIdentity {
  /**
   * Resource identifier of the UserAssigned identity to be associated with server-side encryption on the volume group.
   */
  userAssignedIdentity?: string;
}

/**
 * A set of rules governing the network accessibility.
 */
model NetworkRuleSet {
  /**
   * The list of virtual network rules.
   */
  virtualNetworkRules?: VirtualNetworkRule[];
}

/**
 * Virtual Network rule.
 */
model VirtualNetworkRule {
  /**
   * Resource ID of a subnet, for example: /subscriptions/{subscriptionId}/resourceGroups/{groupName}/providers/Microsoft.Network/virtualNetworks/{vnetName}/subnets/{subnetName}.
   */
  id: string;

  /**
   * The action of virtual network rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  action?: Action = Action.Allow;
}

/**
 * Response for Delete Retention Policy object
 */
@added(Versions.v2026_05_01_preview)
model DeleteRetentionPolicy {
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  policyState?: PolicyState;

  /**
   * The number of days to retain the resources after deletion.
   */
  @minValue(0)
  retentionPeriodDays?: int32;
}

/**
 * Volume Group request.
 */
model VolumeGroupUpdate {
  /**
   * The identity of the resource.
   */
  identity?: Identity;

  /**
   * Properties of VolumeGroup.
   */
  #suppress "@azure-tools/typespec-azure-core/no-private-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  properties?: VolumeGroupUpdateProperties;
}

/**
 * VolumeGroup response properties.
 */
model VolumeGroupUpdateProperties {
  /**
   * Type of storage target
   */
  protocolType?: StorageTargetType;

  /**
   * Type of encryption
   */
  encryption?: EncryptionType;

  /**
   * Encryption Properties describing Key Vault and Identity information
   */
  encryptionProperties?: EncryptionProperties;

  /**
   * A collection of rules governing the accessibility from specific network locations.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  @visibility(Lifecycle.Update)
  networkAcls?: NetworkRuleSet;

  /**
   * A boolean indicating whether or not Data Integrity Check is enabled
   */
  enforceDataIntegrityCheckForIscsi?: boolean;

  /**
   * Reserved IOPS allocated for this volume group, applicable for QualityOfService PerformanceCritical only.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Update)
  @minValue(0)
  reservedIops?: int32;

  /**
   * Reserved MBps allocated for this volume group, applicable for QualityOfService PerformanceCritical only.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Update)
  @minValue(0)
  reservedMBps?: int32;

  /**
   * The retention policy for the soft deleted volume group and its associated resources
   */
  @added(Versions.v2026_05_01_preview)
  deleteRetentionPolicy?: DeleteRetentionPolicy;
}

/**
 * The replica type of a volume clone. Thin shares blocks with the source; Full is an independent copy.
 */
@added(Versions.v2027_02_01_preview)
union ReplicaType {
  string,

  /**
   * The clone shares data blocks with its source volume and remains dependent on it. A Thin clone is promoted to Full automatically after a service-defined period; replicaType then changes to Full without a request from the caller.
   */
  Thin: "Thin",

  /**
   * The clone copies all data from its source volume and becomes independent of it once dataCopyStatus is Completed.
   */
  Full: "Full",
}

/**
 * The data copy status of a volume clone.
 */
@added(Versions.v2027_02_01_preview)
union DataCopyStatus {
  string,

  /**
   * The data copy has not been started.
   */
  NotStarted: "NotStarted",

  /**
   * The data copy from the source volume is in progress.
   */
  InProgress: "InProgress",

  /**
   * The data copy has finished and the clone is fully independent of its source volume.
   */
  Completed: "Completed",
}

/**
 * Clone details for a volume. Present only for clone volumes (createSource == Volume). Clone volumes and the volumes they are cloned from are never soft-deleted: deleting them is permanent and they cannot be restored.
 */
@added(Versions.v2027_02_01_preview)
model CloneDetails {
  /**
   * Required when createSource is Volume: specify Thin or Full. On an existing clone, through either PUT or PATCH: omit this property for ordinary changes; repeating the clone's current value is accepted and changes nothing; Full promotes a Thin clone; Thin on a Full clone is rejected because promotion is one-way. A Thin clone may also become Full automatically (see ReplicaType). A promotion must be the only change in the request: sizeGiB and managedBy cannot change at the same time.
   */
  replicaType?: ReplicaType;

  /**
   * The data copy status of the clone. The clone is independent of its source when this is Completed.
   */
  @visibility(Lifecycle.Read)
  dataCopyStatus?: DataCopyStatus;

  /**
   * The time the data copy started. Null before promote, and may remain
   * null briefly after a promote is accepted until the underlying data copy begins.
   */
  @visibility(Lifecycle.Read)
  dataCopyStartTime?: utcDateTime;

  /**
   * The time the data copy completed. Null until dataCopyStatus is Completed.
   */
  @visibility(Lifecycle.Read)
  dataCopyEndTime?: utcDateTime;

  /**
   * The percentage of the data copy completed so far (0-100). Null until the data copy reports progress.
   */
  @visibility(Lifecycle.Read)
  dataCopyPercentComplete?: float64;
}

/**
 * Volume response properties.
 */
model VolumeProperties {
  /**
   * Unique Id of the volume in GUID format
   */
  @visibility(Lifecycle.Read)
  volumeId?: string;

  /**
   * State of the operation on the resource.
   */
  creationData?: SourceCreationData;

  /**
   * Volume size.
   */
  sizeGiB: int64;

  /**
   * Storage target information
   */
  @visibility(Lifecycle.Read)
  storageTarget?: IscsiTargetInfo;

  /**
   * Parent resource information.
   */
  @removed(Versions.v2026_05_01_preview)
  @renamedFrom(Versions.v2026_05_01_preview, "managedBy")
  oldManagedBy?: ManagedByInfo;

  /**
   * Information about Azure services owning the ElasticSan volume resource.
   */
  @added(Versions.v2026_05_01_preview)
  @renamedFrom(Versions.v2026_05_01_preview, "managedBy")
  @identifiers(#[])
  managedBy?: ManagedByResources[];

  /**
   * Clone details for the volume. Present only for clone volumes (createSource == Volume).
   */
  @added(Versions.v2027_02_01_preview)
  cloneDetails?: CloneDetails;

  /**
   * The number of clones of this volume that still depend on it: Thin clones, and Full clones whose data copy has not completed. Together with the volume's instant-access snapshots this counts against the per-volume clone limit. While this is non-zero, deleting the volume requires the x-ms-delete-clones header. Reported on GET and List; omitted when cloning is not enabled for the subscription.
   */
  @added(Versions.v2027_02_01_preview)
  @visibility(Lifecycle.Read)
  activeCloneCount?: int32;

  /**
   * State of the operation on the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningStates;

  /**
   * The maximum number of compute instances that can concurrently attach to the volume.
   */
  @added(Versions.v2027_02_01_preview)
  @minValue(0)
  maxShares?: int32;
}

/**
 * Data source used when creating the volume.
 */
model SourceCreationData {
  /**
   * This enumerates the possible sources of a volume creation.
   */
  createSource?: VolumeCreateOption;

  /**
   * Fully qualified resource ID for the resource. E.g. "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/{resourceProviderNamespace}/{resourceType}/{resourceName}"
   */
  sourceId?: string;
}

/**
 * Iscsi target information
 */
model IscsiTargetInfo {
  /**
   * iSCSI Target IQN (iSCSI Qualified Name); example: "iqn.2005-03.org.iscsi:server".
   */
  @visibility(Lifecycle.Read)
  targetIqn?: string;

  /**
   * iSCSI Target Portal Host Name
   */
  @visibility(Lifecycle.Read)
  targetPortalHostname?: string;

  /**
   * iSCSI Target Portal Port
   */
  @visibility(Lifecycle.Read)
  targetPortalPort?: int32;

  /**
   * State of the operation on the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningStates;

  /**
   * Operational status of the iSCSI Target.
   */
  status?: OperationalStatus;
}

/**
 * Parent resource information.
 */
@removed(Versions.v2026_05_01_preview)
model ManagedByInfo {
  /**
   * Resource ID of the resource managing the volume, this is a restricted field and can only be set for internal use.
   */
  resourceId?: string;
}

/**
 * Information about Azure services owning the ElasticSan volume resource.
 */
@added(Versions.v2026_05_01_preview)
model ManagedByResources {
  /**
   * ClientId of the application managing the resource
   */
  clientId?: string;

  /**
   * Version number to keep track of resources using the Volume
   */
  @minValue(0)
  version?: int32;

  /**
   * ARM Resource IDs of the resources managing the volume
   */
  resourceIds?: Azure.Core.armResourceIdentifier[];
}

/**
 * Response for Volume request.
 */
model VolumeUpdate {
  /**
   * Properties of Volume.
   */
  #suppress "@azure-tools/typespec-azure-core/no-private-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  properties?: VolumeUpdateProperties;
}

/**
 * Volume response properties.
 */
model VolumeUpdateProperties {
  /**
   * Volume size.
   */
  sizeGiB?: int64;

  /**
   * Parent resource information.
   */
  @removed(Versions.v2026_05_01_preview)
  @renamedFrom(Versions.v2026_05_01_preview, "managedBy")
  oldManagedBy?: ManagedByInfo;

  /**
   * Information about Azure services owning the ElasticSan volume resource.
   */
  @added(Versions.v2026_05_01_preview)
  @renamedFrom(Versions.v2026_05_01_preview, "managedBy")
  @identifiers(#[])
  managedBy?: ManagedByResources[];

  /**
   * Clone details for the volume. Set replicaType to Full to promote a Thin clone; repeating the clone's current replicaType is accepted and changes nothing, and Thin on a Full clone is rejected. A promotion must be the only change in the request: sizeGiB and managedBy cannot change at the same time.
   */
  @added(Versions.v2027_02_01_preview)
  cloneDetails?: CloneDetails;

  /**
   * The maximum number of compute instances that can concurrently attach to the volume.
   */
  @added(Versions.v2027_02_01_preview)
  @minValue(0)
  maxShares?: int32;
}

/**
 * List of Volumes
 */
model VolumeList is Azure.Core.Page<Volume>;

/**
 * A list of private link resources
 */
model PrivateLinkResourceListResult {
  /**
   * Array of private link resources
   */
  @pageItems
  value: PrivateLinkResource[];

  /**
   * URI to fetch the next section of the paginated response.
   */
  @visibility(Lifecycle.Read)
  nextLink?: string;
}

/**
 * A private link resource
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model PrivateLinkResource extends Azure.ResourceManager.Foundations.Resource {
  /**
   * Resource properties.
   */
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @Azure.ClientGenerator.Core.Legacy.flattenProperty
  properties?: PrivateLinkResourceProperties;
}

/**
 * Properties of a private link resource.
 */
model PrivateLinkResourceProperties {
  /**
   * The private link resource group id.
   */
  @visibility(Lifecycle.Read)
  groupId?: string;

  /**
   * The private link resource required member names.
   */
  @visibility(Lifecycle.Read)
  requiredMembers?: string[];

  /**
   * The private link resource Private link DNS zone name.
   */
  requiredZoneNames?: string[];
}

/**
 * List of Snapshots
 */
model SnapshotList is Azure.Core.Page<Snapshot>;

/**
 * Properties for Snapshot.
 */
model SnapshotProperties {
  /**
   * Data used when creating a volume snapshot.
   */
  creationData: SnapshotCreationData;

  /**
   * State of the operation on the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningStates;

  /**
   * Size of Source Volume
   */
  @visibility(Lifecycle.Read)
  sourceVolumeSizeGiB?: int64;

  /**
   * Source Volume Name of a snapshot
   */
  @visibility(Lifecycle.Read)
  volumeName?: string;

  /**
   * The state of snapshot which determines the access availability of the snapshot.
   */
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read)
  snapshotAccessState?: SnapshotAccessState;

  /**
   * Percentage complete for the background copy of the snapshot when a snapshot is in InstantAccess state.
   */
  @added(Versions.v2026_05_01_preview)
  @visibility(Lifecycle.Read)
  completionPercent?: float32;

  /**
   * Duration, in minutes, for which the snapshot is available in InstantAccess state.
   */
  @added(Versions.v2027_02_01_preview)
  @minValue(1)
  instantAccessDurationMinutes?: int32;
}

/**
 * Data used when creating a volume snapshot.
 */
model SnapshotCreationData {
  /**
   * Fully qualified resource ID of the volume. E.g. "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.ElasticSan/elasticSans/{elasticSanName}/volumegroups/{volumeGroupName}/volumes/{volumeName}"
   */
  sourceId: string;
}

/**
 * object to hold array of volume names
 */
model VolumeNameList {
  /**
   * array of volume names
   */
  volumeNames: string[];
}

/**
 * response object for pre validation api
 */
model PreValidationResponse {
  /**
   * a status value indicating success or failure of validation
   */
  validationStatus?: string;
}

/**
 * object to hold array of Disk Snapshot ARM IDs
 */
model DiskSnapshotList {
  /**
   * array of DiskSnapshot ARM IDs
   */
  diskSnapshotIds: Azure.Core.armResourceIdentifier[];
}
