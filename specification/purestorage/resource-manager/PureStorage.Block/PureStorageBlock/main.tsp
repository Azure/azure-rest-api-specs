import "./LiftrBase.Storage/main.tsp";
import "./back-compatible.tsp";
import "./client.tsp";
import "@typespec/openapi";

@armProviderNamespace
@armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v5)
@useLibraryNamespace(LiftrBase.Storage)
@service(#{ title: "PureStorage.Block" })
@versioned(PureStorage.Block.Versions)
namespace PureStorage.Block;

using Azure.ResourceManager;
using LiftrBase;
using LiftrBase.Storage;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Rest;
using TypeSpec.Versioning;

@doc("Supported versions for PureStorage.Block.")
enum Versions {
  @doc("Version 1 preview.")
  @useDependency(LiftrBase.Versions.v1_preview)
  @useDependency(LiftrBase.Storage.Versions.v1_preview)
  v1_preview: "2024-10-01-preview",

  @doc("Version 2 preview.")
  @useDependency(LiftrBase.Versions.v2_preview)
  @useDependency(LiftrBase.Storage.Versions.v1_preview)
  v2_preview: "2024-11-01-preview",

  #suppress "@azure-tools/typespec-azure-resource-manager/version-progression" "LEGACY"
  @doc("Version 1 stable")
  @useDependency(LiftrBase.Versions.v1_stable)
  @useDependency(LiftrBase.Storage.Versions.v1_preview)
  v1_stable: "2024-11-01",

  @doc("Version 3 preview with Azure native VM support.")
  @useDependency(LiftrBase.Versions.v2026_01_01_preview)
  @useDependency(LiftrBase.Storage.Versions.v1_preview)
  v2026_01_01_preview: "2026-01-01-preview",

  @doc("Version 4 preview with ActivateSaas support.")
  @useDependency(LiftrBase.Versions.v2026_03_01_preview)
  @useDependency(LiftrBase.Storage.Versions.v1_preview)
  v2026_03_01_preview: "2026-03-01-preview",

  @doc("Version 5 preview with Volume Group Snapshot support.")
  v2026_05_01_preview: "2026-05-01-preview",

  @doc("Version 6 stable.")
  @useDependency(LiftrBase.Versions.v2026_10_01)
  @useDependency(LiftrBase.Storage.Versions.v1_preview)
  v2026_10_01: "2026-10-01",

  @doc("Preview version with customer-managed key encryption and telemetry support.")
  v2026_11_01_preview: "2026-11-01-preview",
}

interface Operations extends Azure.ResourceManager.Operations {}

alias BaseResourceProperties = LiftrBase.BaseResourceProperties;
alias ReservationProperties = LiftrBase.Storage.ReservationProperties<BaseResourceProperties>;
alias Reservation = LiftrBase.Storage.Reservation<ReservationProperties>;

@armResourceOperations
interface Reservations
  extends LiftrBase.Storage.Reservations<
      Reservation,
      ReservationProperties,
      ReservationUpdate
    > {
  @doc("Limits constraining certain resource properties.")
  @armResourceAction(Reservation)
  @action("getResourceLimits")
  @post
  getResourceLimits(...ResourceInstanceParameters<Reservation>):
    | ArmResponse<LimitDetails>
    | ErrorResponse;

  @added(Versions.v2_preview)
  @doc("Provides various statistics about resources billed via given reservation.")
  @armResourceAction(Reservation)
  @action("getBillingStatus")
  @post
  getBillingStatus(...ResourceInstanceParameters<Reservation>):
    | ArmResponse<ReservationBillingStatus>
    | ErrorResponse;

  @added(Versions.v2_preview)
  @doc("Provides a summarized report along with actions for resources billed via given reservation")
  @armResourceAction(Reservation)
  @action("getBillingReport")
  @post
  getBillingReport(...ResourceInstanceParameters<Reservation>):
    | ArmResponse<ReservationBillingUsageReport>
    | ErrorResponse;

  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "Following Azure async operation pattern for long-running resource actions"
  @added(Versions.v2026_03_01_preview)
  @summary("Links a new SaaS to the reservation.")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  @doc("A long-running resource action.")
  linkSaaS is ArmResourceActionAsync<
    Reservation,
    LinkSaaSRequest,
    ArmResponse<Reservation>,
    LroHeaders = ArmCombinedLroHeaders<FinalResult = Reservation> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  @added(Versions.v2026_03_01_preview)
  @doc("Returns the latest SaaS linked to the reservation.")
  latestLinkedSaaS is ArmResourceActionSync<
    Reservation,
    void,
    ArmResponse<LatestLinkedSaaSResponse>
  >;
}

@added(Versions.v2_preview)
@doc("Represents a billing usage report, including overall status and detailed properties")
model ReservationBillingUsageReport {
  @doc("Latest formatted billing report for this reservation")
  timestamp: string;

  @doc("A list of detailed billing usage properties")
  @identifiers(#[])
  billingUsageProperties: BillingUsageProperty[];

  @doc("Overall status message of the billing usage report")
  overallStatusMessage: string;
}

@added(Versions.v2_preview)
@doc("Represents an individual billing usage property")
model BillingUsageProperty {
  @doc("Unique identifier for the billing usage property")
  propertyId: string;

  @doc("Name of the billing usage property")
  propertyName: string;

  @doc("Current value of the billing usage property")
  currentValue: string;

  @doc("Previous value of the billing usage property")
  previousValue?: string;

  @doc("Severity level of the usage")
  severity: UsageSeverity;

  @doc("Status message for the billing usage against a property")
  statusMessage?: string;

  @doc("Optional list of sub-properties providing additional details")
  @identifiers(#[])
  subProperties?: BillingUsageProperty[];
}

@added(Versions.v2_preview)
@doc("Severity levels for billing usage properties")
union UsageSeverity {
  @doc("Indicates an alert condition")
  ALERT: "alert",

  @doc("Provides informational details")
  INFORMATION: "information",

  @doc("Indicates a warning condition")
  WARNING: "warning",

  @doc("Indicates no severity")
  NONE: "none",

  string,
}

@added(Versions.v2_preview)
@doc("Latest billing status for this reservation")
model ReservationBillingStatus {
  @doc("Timestamp for the latest update of this billing status, in RFC 3339 format")
  timestamp: string;

  @doc("Total used capacity as reported by associated storage pools. In bytes")
  totalUsedCapacityReported: int64;

  @doc("How many associated storage pools reported low data reduction ratio (DRR)")
  lowDrrPoolCount: int32;

  @doc("Weighted average of the data-reduction ratio for all associated pools")
  drrWeightedAverage: float64;

  @doc("The sum of total used capacity for all pools with low DRR, if the DRR penalty applies. In bytes")
  totalNonReducibleReported: int64;

  @doc("Extra capacity added because of low DRR storage pools; In bytes")
  extraUsedCapacityNonReducible: int64;

  @doc("Extra capacity added when rounding up low-usage pools to 30TiB. In bytes")
  extraUsedCapacityLowUsageRounding: int64;

  @doc("Extra capacity discounted due to plan forgiving some low-DRR usage. In bytes")
  extraUsedCapacityNonReduciblePlanDiscount: int64;

  @doc("Total used capacity actually billed. In bytes")
  totalUsedCapacityBilled: int64;

  @doc("Total used capacity included in plan. In bytes")
  totalUsedCapacityIncludedPlan: int64;

  @doc("Total used capacity reported at on-demand price. In bytes")
  totalUsedCapacityOverage: int64;

  @doc("The sum of all performance settings across the pools under this reservation. In MB per second")
  totalPerformanceReported: int64;

  @doc("Total performance amount included in plan. In bytes per second")
  totalPerformanceIncludedPlan: int64;

  @doc("Total performance amount reported at on-demand price. In MB per second")
  totalPerformanceOverage: int64;
}

@doc("Storage pool resource")
model StoragePool is TrackedResource<StoragePoolProperties> {
  @doc("Name of the storage pool")
  @segment("storagePools")
  @key("storagePoolName")
  @visibility(Lifecycle.Read)
  @path
  @minLength(1)
  @maxLength(127)
  @pattern("^[a-zA-Z0-9\\-_]{1,127}$")
  name: string;

  ...ManagedServiceIdentityProperty;
}

@doc("Properties of a storage pool")
model StoragePoolProperties {
  @doc("Pure Storage's internal ID of the storage pool")
  @visibility(Lifecycle.Read)
  storagePoolInternalId?: string;

  @doc("Azure Availability Zone the Pool is located in")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  availabilityZone: string;

  @doc("Network properties of the storage pool")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  vnetInjection: VnetInjection;

  @doc("How long a destroyed object is kept before being eradicated, in seconds")
  @visibility(Lifecycle.Read)
  dataRetentionPeriod?: int64;

  @doc("Total bandwidth provisioned for the pool, in MB/s")
  provisionedBandwidthMbPerSec: int64;

  @doc("Total I/O operations per second (IOPS) provisioned for the pool")
  @visibility(Lifecycle.Read)
  provisionedIops?: int64;

  @doc("AVS connection state summary")
  @visibility(Lifecycle.Read)
  avs?: AzureVmwareService;

  @doc("Provisioning state of the resource")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  @doc("Azure resource ID of the Pure Storage Cloud service (reservation resource) this storage pool belongs to")
  @visibility(Lifecycle.Create, Lifecycle.Read)
  reservationResourceId: string;

  @added(Versions.v2026_05_01_preview)
  @doc("Platform console access settings for the storage pool")
  platformConsoleSettings?: PlatformConsoleSettings;

  @added(Versions.v2026_11_01_preview)
  @doc("Encryption settings for the storage pool. On creation (PUT), omit this property to use MicrosoftManaged keys. Creating a pool with CustomerManaged encryption requires keyUrl and exactly one user-assigned managed identity on the storage pool with permission to access the key. PUT requests targeting an existing storage pool are rejected; use PATCH to update it. In PATCH requests, omitting encryption or identity preserves its existing configuration. For a pool already using CustomerManaged encryption, keyUrl and the managed identity can be updated separately or together. Requests to change CustomerManaged encryption to MicrosoftManaged or remove the managed identity while CustomerManaged encryption is configured are rejected.")
  encryption?: StoragePoolEncryption;
}

@doc("A telemetry export target managed independently of its storage pool.")
@added(Versions.v2026_11_01_preview)
@parentResource(StoragePool)
model TelemetryTarget is ProxyResource<TelemetryTargetProperties> {
  ...ResourceNameParameter<
    TelemetryTarget,
    "telemetryTargetName",
    "telemetryTargets",
    NamePattern = "^[a-zA-Z0-9\\-_]{1,127}$"
  >;
}
@@minLength(TelemetryTarget.name, 1);
@@maxLength(TelemetryTarget.name, 127);
@@doc(TelemetryTarget.name, "The name of the telemetry target.");

@doc("Configuration and service-reported state of a telemetry export target.")
@added(Versions.v2026_11_01_preview)
model TelemetryTargetProperties {
  @doc("The Azure resource ID of the destination. For ApplicationInsights, this must identify a Microsoft.Insights/components resource.")
  @visibility(Lifecycle.Create, Lifecycle.Read, Lifecycle.Update)
  telemetryTargetResourceId: Azure.Core.armResourceIdentifier;

  @doc("The destination technology used to receive telemetry from the storage pool.")
  @visibility(Lifecycle.Create, Lifecycle.Read, Lifecycle.Update)
  targetType: TelemetryTargetType;

  @doc("The client-provided HTTPS endpoint to which the storage pool exports logs.")
  @visibility(Lifecycle.Create, Lifecycle.Read, Lifecycle.Update)
  @pattern("^https://")
  logIngestionUrl: url;

  @doc("The client-provided HTTPS endpoint to which the storage pool exports metrics.")
  @visibility(Lifecycle.Create, Lifecycle.Read, Lifecycle.Update)
  @pattern("^https://")
  metricIngestionUrl: url;

  @doc("The service-reported health of telemetry export, when available. This is separate from provisioning state.")
  @visibility(Lifecycle.Read)
  status?: TelemetryTargetStatus;

  @doc("The state of the latest provisioning operation on the telemetry target.")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

@doc("Destination technologies supported by telemetry export targets.")
@added(Versions.v2026_11_01_preview)
union TelemetryTargetType {
  @doc("Export telemetry to Azure Application Insights.")
  ApplicationInsights: "ApplicationInsights",

  string,
}

@doc("Service-reported health states of telemetry export.")
@added(Versions.v2026_11_01_preview)
union TelemetryTargetStatus {
  @doc("Telemetry export is operating successfully.")
  Healthy: "Healthy",

  @doc("The service has detected a failure in telemetry export.")
  Unhealthy: "Unhealthy",

  @doc("Telemetry export is inactive while the target is being provisioned, deprovisioned, or updated.")
  Inactive: "Inactive",

  string,
}

@doc("Operations for managing storage pool telemetry export targets.")
@added(Versions.v2026_11_01_preview)
@armResourceOperations
interface TelemetryTargets {
  @doc("Creates or replaces a telemetry target.")
  create is ArmResourceCreateOrReplaceAsync<TelemetryTarget>;

  @doc("Updates a telemetry target. Omitted properties retain their existing values.")
  update is ArmCustomPatchAsync<
    TelemetryTarget,
    Azure.ResourceManager.Foundations.ResourceUpdateModel<
      TelemetryTarget,
      TelemetryTargetProperties
    >
  >;

  @doc("Gets a telemetry target and its service-reported state.")
  get is ArmResourceRead<TelemetryTarget>;

  @doc("Lists the telemetry targets belonging to a storage pool.")
  listByStoragePool is ArmResourceListByParent<TelemetryTarget>;

  @doc("Deletes a telemetry target and stops its telemetry export without deleting the destination resource.")
  delete is ArmResourceDeleteWithoutOkAsync<TelemetryTarget>;
}

@added(Versions.v2026_11_01_preview)
@doc("Encryption settings for a storage pool")
model StoragePoolEncryption {
  @doc("The type of key management used to encrypt the storage pool. In PATCH requests for a pool already using CustomerManaged encryption, omit this property to retain the existing encryption type when updating keyUrl. Changing CustomerManaged to MicrosoftManaged is not supported.")
  encryptionType: StoragePoolEncryptionType;

  @doc("Versioned Azure Key Vault key URL. Required when creating a storage pool with CustomerManaged encryption. In PATCH requests for a pool already using CustomerManaged encryption, omit this property to retain the existing key. A keyUrl-only PATCH updates the key without changing the encryption type or managed identity.")
  keyUrl?: url;
}

@added(Versions.v2026_11_01_preview)
@doc("Supported key management types for storage pool encryption")
union StoragePoolEncryptionType {
  @doc("Encrypt using Microsoft-managed keys")
  MicrosoftManaged: "MicrosoftManaged",

  @doc("Encrypt using a customer-managed Azure Key Vault key")
  CustomerManaged: "CustomerManaged",

  string,
}

@added(Versions.v2026_05_01_preview)
@doc("Settings for platform console access to the storage pool")
model PlatformConsoleSettings {
  @doc("Whether platform console access is enabled for the storage pool or not.When enabled is false, all console access is disabled regardless of individual interface settings.")
  enabled?: boolean;

  @doc("GUI access settings")
  gui?: PlatformConsoleAccessSettings;

  @doc("API access settings")
  api?: PlatformConsoleAccessSettings;

  @doc("CLI access settings")
  cli?: PlatformConsoleAccessSettings;

  @doc("Subnets configured for platform console access")
  subnets?: PlatformConsoleSubnet[];

  @doc("Default username for console access (system-populated)")
  @visibility(Lifecycle.Read)
  defaultUsername?: string;
}

@added(Versions.v2026_05_01_preview)
@doc("Access settings for a platform console interface")
model PlatformConsoleAccessSettings {
  @doc("Whether this console interface access is enabled")
  enabled: boolean;
}

@added(Versions.v2026_05_01_preview)
@doc("Subnet configuration for platform console access")
model PlatformConsoleSubnet {
  @doc("Azure resource ID of the subnet")
  id: Azure.Core.armResourceIdentifier;

  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  @doc("Management IP address assigned to the subnet (system-populated)")
  @visibility(Lifecycle.Read)
  managementIpAddress?: string;

  @doc("Service backend IP addresses assigned to the subnet (system-populated)")
  @visibility(Lifecycle.Read)
  serviceBackendIps?: string[];
}

@doc("Network in which the storage pool will be made available")
model VnetInjection {
  @doc("Azure resource ID of the Virtual Network subnet where the storage pool will be connected")
  subnetId: string;

  @doc("Azure resource ID of the Virtual Network in which the subnet is located")
  vnetId: string;
}

@doc("Connected AVS status")
model AzureVmwareService {
  @doc("If true, an AVS SDDC is successfully connected to the storage pool")
  avsEnabled: boolean;

  @doc("Azure resource ID of the AVS SDDC the storage pool is connected to")
  sddcResourceId?: string;

  #suppress "@azure-tools/typespec-azure-resource-manager/secret-prop" "TODO: Check if this is a secret and add @secret or update reason"
  @removed(Versions.v1_preview)
  @doc("Immutable identifier for the vSpherePlugin provided by Pure Storage. The value is available if the vSpherePlugin has been enabled for the storage pool.")
  vSpherePluginKey?: string;
}

@armResourceOperations
interface StoragePools {
  @doc("Get a storage pool")
  get is ArmResourceRead<StoragePool>;
  @doc("Create a storage pool")
  create is ArmResourceCreateOrUpdateAsync<StoragePool>;
  #suppress "@typespec/http/deprecated-implicit-optionality" "Legacy implicit optionality - DO NOT COPY"
  @doc("Update a storage pool")
  @patch(#{ implicitOptionality: true })
  update is ArmCustomPatchAsync<StoragePool, StoragePoolUpdate>;
  @doc("Delete a storage pool")
  delete is ArmResourceDeleteWithoutOkAsync<StoragePool>;
  @doc("List storage pools by resource group")
  listByResourceGroup is ArmResourceListByParent<StoragePool>;
  @doc("List storage pools by Azure subscription ID")
  listBySubscription is ArmListBySubscription<StoragePool>;

  @doc("Retrieve health metrics of a storage pool")
  @armResourceAction(StoragePool)
  @action("getHealthStatus")
  @post
  getHealthStatus(...ResourceInstanceParameters<StoragePool>):
    | ArmResponse<HealthResponse>
    | ErrorResponse;

  @doc("Returns current information about an on-going connection to an AVS instance")
  @armResourceAction(StoragePool)
  @action("getAvsConnection")
  @post
  getAvsConnection(...ResourceInstanceParameters<StoragePool>):
    | ArmResponse<AvsConnection>
    | ErrorResponse;

  @doc("Returns the status of the storage pool connection to AVS")
  @armResourceAction(StoragePool)
  @action("getAvsStatus")
  @post
  getAvsStatus(...ResourceInstanceParameters<StoragePool>):
    | ArmResponse<AvsStatus>
    | ErrorResponse;

  @doc("Initiate a connection between the storage pool and a specified AVS SDDC resource")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  enableAvsConnection is ArmResourceActionAsyncBase<
    StoragePool,
    StoragePoolEnableAvsConnectionPost,
    ArmAcceptedLroResponse<
      "Resource Operation accepted",
      ArmCombinedLroHeaders & Azure.Core.Foundations.RetryAfterHeader
    >,
    Azure.ResourceManager.Foundations.DefaultBaseParameters<StoragePool>
  >;

  @doc("Disable the existing AVS connection")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  disableAvsConnection is ArmResourceActionAsyncBase<
    StoragePool,
    void,
    ArmAcceptedLroResponse<
      "Resource Operation accepted",
      ArmCombinedLroHeaders & Azure.Core.Foundations.RetryAfterHeader
    >,
    Azure.ResourceManager.Foundations.DefaultBaseParameters<StoragePool>
  >;

  @doc("Finalize an already started AVS connection to a specific AVS SDDC")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  finalizeAvsConnection is ArmResourceActionAsyncBase<
    StoragePool,
    StoragePoolFinalizeAvsConnectionPost,
    ArmAcceptedLroResponse<
      "Resource Operation accepted",
      ArmCombinedLroHeaders & Azure.Core.Foundations.RetryAfterHeader
    >,
    Azure.ResourceManager.Foundations.DefaultBaseParameters<StoragePool>
  >;

  @doc("Test and repair, if needed, all configuration elements of the storage pool connection to the AVS instance")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  repairAvsConnection is ArmResourceActionAsyncBase<
    StoragePool,
    void,
    ArmAcceptedLroResponse<
      "Resource Operation accepted",
      ArmCombinedLroHeaders & Azure.Core.Foundations.RetryAfterHeader
    >,
    Azure.ResourceManager.Foundations.DefaultBaseParameters<StoragePool>
  >;

  @added(Versions.v2026_05_01_preview)
  @doc("Returns a one-time activation code for platform console access to the storage pool")
  @armResourceAction(StoragePool)
  @action("listPlatformConsoleActivationCode")
  @post
  listPlatformConsoleActivationCode(
    ...ResourceInstanceParameters<StoragePool>,
  ): ArmResponse<PlatformConsoleActivationCode> | ErrorResponse;

  @added(Versions.v2026_05_01_preview)
  @doc("Configure authentication settings for platform console access to the storage pool")
  @armResourceAction(StoragePool)
  @action("configurePlatformConsoleAuth")
  @post
  configurePlatformConsoleAuth(
    ...ResourceInstanceParameters<StoragePool>,

    @doc("Platform console authentication configuration")
    @body
    config: PlatformConsoleAuthConfig,
  ): ArmResponse<PlatformConsoleAuthResult> | ErrorResponse;
}

@added(Versions.v2026_05_01_preview)
@doc("One-time activation code for platform console access")
model PlatformConsoleActivationCode {
  @doc("Username to use when activating the console session")
  username: string;

  @doc("One-time activation code for platform console access")
  @secret
  activationCode: string;

  @doc("Expiry time of the activation code in RFC3339 format")
  expiresAt: utcDateTime;
}

@added(Versions.v2026_05_01_preview)
@doc("Role assigned to a user on the platform console")
union PlatformConsoleRole {
  @doc("Full administrative access to the array")
  arrayAdmin: "array_admin",

  @doc("Administrative access to storage resources")
  storageAdmin: "storage_admin",

  @doc("Read-only access to the platform console")
  readOnly: "read_only",

  string,
}

@added(Versions.v2026_05_01_preview)
@doc("Discriminator values for platform console authentication types. Extensible to support new auth mechanisms without API changes.")
union PlatformConsoleAuthType {
  @doc("SSH public key authentication")
  ssh: "ssh",

  string,
}

@added(Versions.v2026_05_01_preview)
@discriminator("authType")
@doc("Base model for platform console authentication configuration. Extend with a type-specific subtype for each auth mechanism.")
model PlatformConsoleAuthConfig {
  @doc("Authentication type discriminator")
  authType: PlatformConsoleAuthType;
}

@added(Versions.v2026_05_01_preview)
@doc("SSH-based platform console authentication configuration")
model SshPlatformConsoleAuthConfig extends PlatformConsoleAuthConfig {
  authType: "ssh";

  @doc("Username to associate with the SSH public key")
  username: string;

  @doc("SSH public key in OpenSSH authorized_keys format")
  publicKey: string;

  @doc("Role to assign to the user on the platform console")
  role: PlatformConsoleRole;
}

@added(Versions.v2026_05_01_preview)
@discriminator("authType")
@doc("Base model for platform console authentication result. Actual type depends on the authType used in the request.")
model PlatformConsoleAuthResult {
  @doc("Authentication type discriminator")
  authType: PlatformConsoleAuthType;
}

@added(Versions.v2026_05_01_preview)
@doc("SSH-based platform console authentication result")
model SshPlatformConsoleAuthResult extends PlatformConsoleAuthResult {
  authType: "ssh";

  @doc("Username that was configured for the console session")
  username: string;

  @doc("Role assigned to the user on the platform console")
  role: PlatformConsoleRole;
}

@doc("Limits constraining certain resource properties")
model LimitDetails {
  @doc("Limits used for storage pool resources")
  storagePool: StoragePoolLimits;

  @doc("Limits used for volume resources")
  volume: VolumeLimits;

  @doc("internal")
  protectionPolicy: ProtectionPolicyLimits;

  @doc("internal")
  performancePolicy: PerformancePolicyLimits;
}

@doc("Limits used for storage pool creation")
model StoragePoolLimits {
  @doc("Allowed provisioned bandwidth range for a storage pool, in MB/s")
  provisionedBandwidthMbPerSec: RangeLimits;

  @doc("Allowed provisioned IOPS range for a storage pool, as a number of operations")
  provisionedIops: RangeLimits;

  @doc("List of physical availability zones in the region in which storage pools can be deployed; some Azure regions do not support the necessary resources in all availability zones")
  physicalAvailabilityZones: string[];
}
@doc("Limits used for volumes")
model VolumeLimits {
  @doc("Provisioned size limits for a volume, in bytes")
  provisionedSize: RangeLimits;
}

@doc("internal")
model ProtectionPolicyLimits {
  @doc("internal")
  frequency: RangeLimits;

  @doc("internal")
  retention: RangeLimits;
}

@doc("internal")
model PerformancePolicyLimits {
  @doc("internal")
  iopsLimit: RangeLimits;

  @doc("internal")
  bandwidthLimit: RangeLimits;
}

@doc("Minimum and maximum values for a property")
model RangeLimits {
  @doc("Minimum value of the property")
  min: int64;

  @doc("Maximum value of the property")
  max: int64;
}

@doc("Health information for a storage pool")
model HealthResponse {
  @doc("Health metrics")
  health: HealthDetails;

  @doc("List of health alerts")
  @identifiers(#[])
  alerts: Alert[];
}

@doc("Health metrics for a storage pool")
model HealthDetails {
  @doc("How full the pool is right now, in %, compared to the maximum size it can grow to; estimated based on current usage and data reduction ratio")
  usedCapacityPercentage: float64;

  @doc("Bandwidth usage metrics")
  bandwidthUsage: BandwidthUsage;

  @doc("IOPS usage metrics")
  iopsUsage: IopsUsage;

  @doc("Storage space usage")
  space: Space;

  @doc("Data reduction ratio achieved on this pool")
  dataReductionRatio: float64;

  @doc("Estimated maximum capacity of the pool, in bytes, based on current usage and data reduction ratio")
  estimatedMaxCapacity: int64;
}

@doc("Bandwidth usage metrics")
model BandwidthUsage {
  @doc("Number of bytes written and read per second (maximum value over the last 10 minutes)")
  current: int64;

  @doc("Bandwidth value currently provisioned for the storage pool, in MB/s")
  provisioned: int64;

  @doc("Maximum bandwidth value that can be provisioned for the storage pool")
  max: int64;
}

@doc("IOPS usage metrics")
model IopsUsage {
  @doc("Current number of IOPS (maximum value over the last 10 minutes)")
  current: int64;

  @doc("IOPS value currently provisioned for the storage pool")
  provisioned: int64;

  @doc("Maximum IOPS value that can be provisioned for the storage pool")
  max: int64;
}

@doc("Health alerts")
model Alert {
  @doc("Severity level")
  level: AlertLevel;

  @doc("A short description of the alert")
  message: string;
}

@doc("Severity level of the alert")
union AlertLevel {
  /** Information level */
  Info: "info",

  /** Warning level */
  Warning: "warning",

  /** Error level */
  Error: "error",

  string,
}

@doc("Initialization handle used to configure the AVS SDDC to communicate with the storage pool")
model ServiceInitializationHandle {
  @doc("Azure resource ID of the AVS SDDC the pool is connecting to")
  sddcResourceId?: string;

  @doc("Requested service account username")
  serviceAccountUsername?: string;
}

@doc("Transient information about an on-going connection to an AVS instance")
model AvsConnection {
  @doc("Indicates whether service initialization is complete")
  serviceInitializationCompleted: boolean;

  @doc("Encoded service account credentials alongside connection information")
  @secret
  serviceInitializationHandleEnc?: string;

  @doc("Explicit service account credentials")
  serviceInitializationHandle?: ServiceInitializationHandle;
}

@doc("Status of storage pool / AVS connection")
model AvsStatus {
  @doc("If true, an AVS connection has been successfully completed")
  avsEnabled: boolean;

  @doc("Human-readable current AVS connection status")
  currentConnectionStatus: string;

  @doc("Azure resource ID of the AVS SDDC the pool is connected to")
  sddcResourceId?: string;
}

@doc("EnableAvsConnection payload information")
model StoragePoolEnableAvsConnectionPost {
  @doc("Azure resource ID of the AVS SDDC to connect to")
  sddcResourceId: string;
}

@doc("Explicit service initialization data")
model ServiceInitializationData {
  @doc("Service account username")
  serviceAccountUsername?: string;

  @doc("Service account password")
  @secret
  serviceAccountPassword?: string;

  @doc("AVS instance's vSphere IP address")
  vSphereIp?: string;

  @doc("AVS instance's vSphere certificate")
  vSphereCertificate?: string;
}

@doc("FinalizeAvsConnection payload information, either encoded or explicit")
model StoragePoolFinalizeAvsConnectionPost {
  @doc("Encoded AVS connection information")
  serviceInitializationDataEnc?: string;

  @doc("Explicit AVS connection information")
  serviceInitializationData?: ServiceInitializationData;
}

@doc("AVS storage container resource type, representing a VMware storage container in a storage pool, which can be associated to and mounted as a datastore")
@parentResource(StoragePool)
model AvsStorageContainer is ProxyResource<AvsStorageContainerProperties> {
  @doc("Name of the storage container")
  @segment("avsStorageContainers")
  @key("storageContainerName")
  @visibility(Lifecycle.Read)
  @path
  @pattern("^[a-zA-Z][a-zA-Z0-9\\-]{0,62}[a-zA-Z0-9]$")
  name: string;
}

@doc("AVS storage container properties")
model AvsStorageContainerProperties {
  @doc("Storage space usage")
  @visibility(Lifecycle.Read)
  space?: Space;

  @doc("Name of the storage used.")
  @pattern("^[a-zA-Z][a-zA-Z0-9\\-]{0,62}[a-zA-Z0-9]$")
  @visibility(Lifecycle.Read)
  @removed(Versions.v2_preview)
  storageName?: string;

  @doc("Name of the storage container")
  @pattern("^[a-zA-Z][a-zA-Z0-9\\-]{0,62}[a-zA-Z0-9]$")
  @visibility(Lifecycle.Read)
  resourceName: string;

  @doc("Maximum amount of bytes that can be provisioned in this storage container; it must be a multiple of 512; each time a volume is provisioned in this container, its provisionedSize will be counted against the provisionLimit and the provisioning will fail if it goes over (minimum: 1048576 (1MiB), maximum: 4503599627370496 (4PiB)); by default it is unrestricted")
  @visibility(Lifecycle.Create, Lifecycle.Update, Lifecycle.Read)
  provisionedLimit?: int64;

  @doc("VMware datastore associated with this storage container (if any)")
  @pattern("(^[a-zA-Z][a-zA-Z0-9\\-]{0,62}[a-zA-Z0-9])?$")
  @visibility(Lifecycle.Read)
  datastore?: string;

  @doc("Whether the datastore is mounted in VMware or not")
  @visibility(Lifecycle.Read)
  mounted?: boolean;

  @removed(Versions.v1_preview)
  @doc("Provisioning state of the resource")
  @visibility(Lifecycle.Read)
  provisioningState?: ResourceProvisioningState; // TODO: the type of this property should be changed to `ProvisioningState`
}

@armResourceOperations
interface AvsStorageContainers {
  @doc("Get an AVS storage container")
  get is ArmResourceRead<AvsStorageContainer>;
  @doc("Delete an AVS storage container")
  delete is ArmResourceDeleteWithoutOkAsync<AvsStorageContainer>;
  @doc("List AVS storage containers by storage pool")
  listByStoragePool is ArmResourceListByParent<AvsStorageContainer>;
}

@doc("A volume contained in an AVS storage container")
@parentResource(AvsStorageContainer)
model AvsStorageContainerVolume is ProxyResource<VolumeProperties> {
  /** Id of Storage Container Volume */
  ...ResourceNameParameter<
    AvsStorageContainerVolume,
    "volumeId",
    "volumes",
    NamePattern = "^[a-fA-F0-9\\-]{1,64}$"
  >;
}
@@doc(
  AvsStorageContainerVolume.name,
  "ID of the volume in the storage container"
);

@doc("Volume properties")
model VolumeProperties {
  @doc("Pure Storage's internal ID for the storage pool containing the volume")
  @visibility(Lifecycle.Read)
  storagePoolInternalId?: string;

  @doc("Azure Resource ID of the storage pool containing this volume")
  @visibility(Lifecycle.Read)
  storagePoolResourceId?: string;

  @doc("Pure Storage's internal ID for the volume")
  @visibility(Lifecycle.Read)
  volumeInternalId?: string;

  @doc("Human-readable name of the volume")
  @visibility(Lifecycle.Read)
  displayName?: string;

  @doc("Storage space usage")
  @visibility(Lifecycle.Read)
  space?: Space;

  @doc("Volume's soft-deletion state")
  @visibility(Lifecycle.Read, Lifecycle.Update)
  softDeletion: SoftDeletion;

  @doc("Volume creation date, as an RFC 3339 timestamp")
  @visibility(Lifecycle.Read)
  createdTimestamp?: string;

  @doc("Currently provisioned size of the volume, in bytes")
  @visibility(Lifecycle.Read)
  provisionedSize?: int64;

  @doc("Specify which control plane handles the lifecycle of the volume")
  @visibility(Lifecycle.Read)
  volumeType?: VolumeType;

  @doc("AVS-specific volume information")
  @visibility(Lifecycle.Read)
  avs?: AvsDiskDetails;

  @doc("Provisioning state of the resource")
  @visibility(Lifecycle.Read)
  provisioningState?: ResourceProvisioningState; // TODO: the type of this property should be changed to `ProvisioningState`
}

@doc("Soft-deletion state")
model SoftDeletion {
  @doc("If false, the resource is active; if true, the resource has been destroyed; resources can be soft-deleted by setting destroyed to true, and recovered by setting it to false")
  @visibility(Lifecycle.Read, Lifecycle.Update)
  destroyed: boolean;

  @doc("Date at which the resource will be eradicated and impossible to recover, as an RFC 3339 timestamp; invalid if destroyed is false;")
  @visibility(Lifecycle.Read)
  eradicationTimestamp?: string;
}

@doc("Specify which control plane handles the lifecycle of the volume")
union VolumeType {
  /** AVS/VMware */
  AVS: "avs",

  string,
}

@doc("AVS disk/volume information")
model AvsDiskDetails {
  @doc("VMware ID of the disk/volume")
  diskId: string;

  @doc("VMware name of the disk/volume")
  diskName: string;

  @doc("Name of the top-level folder in the datastore that contains the disk/volume")
  folder: string;

  @doc("VMware ID assigned to the disk/volume")
  avsVmInternalId: string;

  @doc("Azure resource ID of the AVS VM connected to this disk/volume")
  avsVmResourceId: string;

  @doc("Name of the AVS VM connected to this disk/volume")
  avsVmName: string;

  @doc("Azure resource ID of the AVS storage container containing this disk/volume")
  avsStorageContainerResourceId: string;
}

@armResourceOperations
interface AvsStorageContainerVolumes {
  #suppress "@typespec/http/deprecated-implicit-optionality" "Legacy implicit optionality - DO NOT COPY"
  @doc("Update a volume in an AVS storage container")
  @patch(#{ implicitOptionality: true })
  update is ArmCustomPatchAsync<
    AvsStorageContainerVolume,
    AvsStorageContainerVolumeUpdate
  >;
  @doc("Get a volume in an AVS storage container")
  get is ArmResourceRead<AvsStorageContainerVolume>;
  @doc("Delete a volume in an AVS storage container")
  delete is ArmResourceDeleteWithoutOkAsync<AvsStorageContainerVolume>;
  @doc("List volumes in an AVS storage container")
  listByAvsStorageContainer is ArmResourceListByParent<AvsStorageContainerVolume>;
}

@parentResource(StoragePool)
@doc("AVS VM resource type, representing all the volumes associated to an AVS VM as defined by VMware")
model AvsVm is ProxyResource<AvsVmProperties> {
  /** Id of AVS VM */
  ...ResourceNameParameter<
    AvsVm,
    "avsVmId",
    "avsVms",
    NamePattern = "^[a-fA-F0-9\\-]{1,64}$"
  >;
}
@@doc(AvsVm.name, "ID of the AVS VM");

@doc("AVS VM properties")
model AvsVmProperties {
  @doc("Pure Storage's internal ID for the storage pool")
  @visibility(Lifecycle.Read)
  storagePoolInternalId?: string;

  @doc("Azure resource ID of the storage pool")
  @visibility(Lifecycle.Read)
  storagePoolResourceId?: string;

  @doc("Human-readable name of the AVS VM")
  @visibility(Lifecycle.Read)
  displayName?: string;

  @doc("Date at which the AVS VM was created, as an RFC 3339 timestamp")
  @visibility(Lifecycle.Read)
  createdTimestamp?: string;

  @doc("AVS VM's soft-deletion state")
  @visibility(Lifecycle.Read, Lifecycle.Update)
  softDeletion?: SoftDeletion;

  @doc("Specify which control plane handles the lifecycle of the volume container")
  @visibility(Lifecycle.Read)
  volumeContainerType?: VolumeContainerType;

  @doc("AVS VM details")
  @visibility(Lifecycle.Read)
  avs?: AvsVmDetails;

  @doc("Contains properties related to used Flash space")
  @visibility(Lifecycle.Read)
  space?: Space;

  @doc("Provisioning state of the resource.")
  @visibility(Lifecycle.Read)
  provisioningState?: ResourceProvisioningState; // TODO: the type of this property should be changed to `ProvisioningState`
}

@doc("Storage space usage")
model Space {
  @doc("Total space occupied by customer data (i.e., being billed for), in bytes")
  totalUsed: int64;

  @doc("Unique space occupied by customer data, in bytes; for a volume, this is the amount of storage that would be freed by deleting the volume, since snapshot and shared data would be kept")
  unique: int64;

  @doc("Space occupied by data unique to one or more snapshots, in bytes")
  snapshots: int64;

  @doc("Space occupied by duplicated data, meaning data shared with other volumes and snapshots as a result of data deduplication, in bytes")
  shared: int64;
}

@doc("AVS VM details")
model AvsVmDetails {
  @doc("ID of the AVS VM using this set of volumes")
  vmId: string;

  @doc("Name of the VMware VM using this set of volumes")
  vmName: string;

  @doc("Type of the VMware VM using this set of volumes")
  vmType: VmType;

  @doc("Pure Storage's internal ID for this AVS VM")
  avsVmInternalId: string;
}

@doc("AVS VM storage types")
union VmType {
  /** VM using vVols as underlying storage */
  vVol: "vvol",

  string,
}

@doc("Specify which control plane handles the lifecycle of the volume container")
union VolumeContainerType {
  /** AVS/VMware */
  AVS: "avs",

  string,
}

@armResourceOperations
interface AvsVms {
  #suppress "@typespec/http/deprecated-implicit-optionality" "Legacy implicit optionality - DO NOT COPY"
  @doc("Update an AVS VM")
  @patch(#{ implicitOptionality: true })
  update is ArmCustomPatchAsync<AvsVm, AvsVmUpdate>;
  @doc("Get an AVS VM")
  get is ArmResourceRead<AvsVm>;
  @doc("Delete an AVS VM")
  delete is ArmResourceDeleteWithoutOkAsync<AvsVm>;
  @doc("List AVS VMs by storage pool")
  listByStoragePool is ArmResourceListByParent<AvsVm>;
}

@doc("Any volume associated to a particular AVS VM")
@parentResource(AvsVm)
model AvsVmVolume is ProxyResource<VolumeProperties> {
  /** Id of AVS VM Volume */
  ...ResourceNameParameter<
    AvsVmVolume,
    "volumeId",
    "avsVmVolumes",
    NamePattern = "^[a-fA-F0-9\\-]{1,64}$"
  >;
}
@@doc(AvsVmVolume.name, "ID of the volume in the AVS VM");

@armResourceOperations
interface AvsVmVolumes {
  #suppress "@typespec/http/deprecated-implicit-optionality" "Legacy implicit optionality - DO NOT COPY"
  @doc("Update a volume in an AVS VM")
  @patch(#{ implicitOptionality: true })
  update is ArmCustomPatchAsync<AvsVmVolume, AvsVmVolumeUpdate>;
  @doc("Get a volume in an AVS VM")
  get is ArmResourceRead<AvsVmVolume>;
  @doc("Delete a volume in an AVS VM")
  delete is ArmResourceDeleteWithoutOkAsync<AvsVmVolume>;
  @doc("List volumes in an AVS VM")
  listByAvsVm is ArmResourceListByParent<AvsVmVolume>;
}

@removed(Versions.v2_preview)
@doc("Azure Volume Group assigned to the volume.")
model AzureProperties {
  @doc("Azure Volume Group ID assigned to the volume.")
  volumeGroupInternalId: string;
}

@added(Versions.v2026_01_01_preview)
@doc("Volume Group resource")
@parentResource(StoragePool)
model VolumeGroup is TrackedResource<VolumeGroupProperties> {
  @doc("Name of the volume group")
  @segment("volumeGroups")
  @key("volumeGroupName")
  @visibility(Lifecycle.Read)
  @path
  @minLength(2)
  @maxLength(40)
  @pattern("^[A-Za-z][A-Za-z0-9-]{0,38}[A-Za-z0-9]$")
  name: string;
}

@added(Versions.v2026_01_01_preview)
@doc("Properties of a volume group")
model VolumeGroupProperties {
  @doc("Pure Storage's internal ID of the storage pool")
  @visibility(Lifecycle.Read)
  storagePoolInternalId?: string;

  @doc("Pure Storage's internal ID of the volume group")
  @visibility(Lifecycle.Read)
  volumeGroupInternalId?: string;

  @doc("Azure resource ID of the source volume group for cloning")
  @visibility(Lifecycle.Create)
  sourceVolumeGroupResourceId?: Azure.Core.armResourceIdentifier;

  @added(Versions.v2026_05_01_preview)
  @doc("Indicates the source type for volume group creation")
  @visibility(Lifecycle.Create)
  sourceType?: VolumeGroupSourceType;

  @added(Versions.v2026_05_01_preview)
  @doc("Azure resource ID of the volume group snapshot to restore from")
  @visibility(Lifecycle.Create)
  sourceSnapshotResourceId?: Azure.Core.armResourceIdentifier;

  @added(Versions.v2026_05_01_preview)
  @doc("Azure resource ID of the soft-deleted volume group to recover")
  @visibility(Lifecycle.Create)
  sourceRecoverableVolumeGroupResourceId?: Azure.Core.armResourceIdentifier;

  @doc("Performance parameters for the volume group")
  performanceParameters?: PerformanceParameters;

  @doc("Protection parameters for the volume group")
  protectionParameters?: ProtectionParameters;

  @doc("Provisioning state of the resource")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

@added(Versions.v2026_01_01_preview)
@doc("Performance parameters for volume group")
model PerformanceParameters {
  @doc("Bandwidth limit in MB per second")
  bandwidthLimitMbPerSec?: int64;

  @doc("IOPS limit")
  iopsLimit?: int64;
}

@added(Versions.v2026_01_01_preview)
@doc("Protection parameters for volume group")
model ProtectionParameters {
  @doc("Retention period for snapshots in ISO 8601 duration format")
  retention?: duration;

  @doc("Snapshot frequency in ISO 8601 duration format")
  frequency?: duration;
}

@added(Versions.v2026_01_01_preview)
@doc("ISCSI connection endpoint details")
model IscsiEndpoint {
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  @doc("IP address of the endpoint")
  ip: string;

  @doc("Port number of the endpoint")
  port: int32;

  @doc("IQN (iSCSI Qualified Name) of the endpoint")
  iqn: string;
}

@added(Versions.v2026_01_01_preview)
@doc("ISCSI connection parameters")
model IscsiConnectionParameters {
  @doc("List of ISCSI endpoints for connection")
  @identifiers(#[])
  endpoints: IscsiEndpoint[];
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@added(Versions.v2026_01_01_preview)
@doc("Connection parameters response")
model ConnectionParametersResponse {
  @doc("ISCSI connection parameters")
  iscsi: IscsiConnectionParameters;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@added(Versions.v2026_05_01_preview)
@doc("Request to overwrite all volumes in a volume group from a snapshot")
model VolumeGroupOverwriteRequest {
  @doc("Azure resource ID of the volume group snapshot to restore from")
  sourceSnapshotResourceId: Azure.Core.armResourceIdentifier;

  @doc("Azure resource ID of the source volume group")
  sourceVolumeGroupResourceId: Azure.Core.armResourceIdentifier;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@added(Versions.v2026_05_01_preview)
@doc("Request to overwrite a volume's content from another volume or a snapshot")
model VolumeOverwriteRequest {
  @doc("Source type for the overwrite operation")
  sourceType: VolumeSourceType;

  @doc("Azure resource ID of the source volume group. Required when sourceType is 'snapshot' or when the source volume belongs to a different volume group than the target.")
  sourceVolumeGroupResourceId?: Azure.Core.armResourceIdentifier;

  @doc("Source volume group snapshot and volume snapshot name to restore from. Used when sourceType is 'snapshot'.")
  sourceVolumeSnapshot?: VolumeSnapshotSource;

  @doc("Serial number of the source volume to overwrite from. Used when sourceType is 'serialNumber'.")
  sourceSerialNumber?: string;

  @doc("Azure resource ID of the source volume to clone from. Used when sourceType is 'volume'.")
  sourceVolumeResourceId?: Azure.Core.armResourceIdentifier;
}

@added(Versions.v2026_01_01_preview)
@doc("Volume group status information")
model VolumeGroupStatus {
  @doc("Storage space usage for the volume group")
  space: Space;

  @doc("Number of hosts currently connected to the volume group")
  connectedHostCount: int32;
}

@added(Versions.v2026_01_01_preview)
@armResourceOperations
interface VolumeGroups {
  @doc("Get a volume group")
  get is ArmResourceRead<VolumeGroup>;
  @doc("Create a volume group")
  create is ArmResourceCreateOrUpdateAsync<VolumeGroup>;
  #suppress "@typespec/http/deprecated-implicit-optionality" "Legacy implicit optionality - DO NOT COPY"
  @doc("Update a volume group")
  @patch(#{ implicitOptionality: true })
  update is ArmCustomPatchAsync<
    VolumeGroup,
    Azure.ResourceManager.Foundations.ResourceUpdateModel<
      VolumeGroup,
      VolumeGroupProperties
    >
  >;
  @doc("Delete a volume group")
  delete is ArmResourceDeleteWithoutOkAsync<VolumeGroup>;
  @doc("List volume groups by storage pool")
  listByStoragePool is ArmResourceListByParent<VolumeGroup>;

  @doc("Get connection parameters for ISCSI connection to the volume group")
  @armResourceAction(VolumeGroup)
  @action("listConnectionParameters")
  @post
  listConnectionParameters(...ResourceInstanceParameters<VolumeGroup>):
    | ArmResponse<ConnectionParametersResponse>
    | ErrorResponse;

  @doc("Get current status and space information of the volume group")
  @armResourceAction(VolumeGroup)
  @action("getStatus")
  @post
  getStatus(...ResourceInstanceParameters<VolumeGroup>):
    | ArmResponse<VolumeGroupStatus>
    | ErrorResponse;

  @added(Versions.v2026_05_01_preview)
  @doc("Restores a volume group to a specific snapshot state, including volume structure and data")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  overwrite is ArmResourceActionNoResponseContentAsync<
    VolumeGroup,
    VolumeGroupOverwriteRequest,
    LroHeaders = ArmCombinedLroHeaders & Azure.Core.Foundations.RetryAfterHeader
  >;
}

@added(Versions.v2026_01_01_preview)
@doc("Azure Volume resource")
@parentResource(VolumeGroup)
model Volume is ProxyResource<AzureVolumeProperties> {
  @doc("Name of the volume. Maximum length is 40 characters during creation; names up to 64 characters may appear in list and get responses for system-generated volumes.")
  @segment("volumes")
  @key("volumeName")
  @visibility(Lifecycle.Read)
  @path
  @minLength(2)
  @pattern("^[A-Za-z][A-Za-z0-9-]*[A-Za-z0-9]$")
  name: string;
}

@added(Versions.v2026_05_01_preview)
@doc("Source type for volume creation")
union VolumeSourceType {
  @doc("No source; create an empty volume with the specified provisioned size")
  none: "none",

  @doc("Clone from an existing volume")
  volume: "volume",

  @doc("Import a volume by its serial number")
  serialNumber: "serialNumber",

  @doc("Restore from a volume group snapshot")
  snapshot: "snapshot",

  @doc("Recover a soft-deleted volume within the same volume group")
  recoverableVolume: "recoverableVolume",

  string,
}

@added(Versions.v2026_05_01_preview)
@doc("Source type for volume group creation")
union VolumeGroupSourceType {
  @doc("No source; create an empty volume group")
  none: "none",

  @doc("Clone from an existing volume group")
  volumeGroup: "volumeGroup",

  @doc("Restore from a volume group snapshot")
  snapshot: "snapshot",

  @doc("Recover a soft-deleted volume group")
  recoverableVolumeGroup: "recoverableVolumeGroup",

  string,
}

@added(Versions.v2026_05_01_preview)
@doc("Identifies the specific volume snapshot within a volume group snapshot to restore from")
model VolumeSnapshotSource {
  @doc("Azure resource ID of the volume group snapshot containing the desired volume snapshot")
  @visibility(Lifecycle.Create)
  volumeGroupSnapshotResourceId: Azure.Core.armResourceIdentifier;

  @doc("Name of the volume snapshot within the volume group snapshot")
  @visibility(Lifecycle.Create)
  volumeSnapshotName: string;
}

@added(Versions.v2026_01_01_preview)
@doc("Properties of an Azure volume")
model AzureVolumeProperties {
  @doc("Storage space usage for the volume")
  @visibility(Lifecycle.Read)
  space?: Space;

  @doc("Currently provisioned size of the volume, in bytes")
  @minValue(1048576)
  provisionedSize?: int64;

  @doc("Serial number of the volume")
  @visibility(Lifecycle.Read)
  serialNumber?: string;

  @doc("Volume creation date, as an RFC 3339 timestamp")
  @visibility(Lifecycle.Read)
  createdAt?: utcDateTime;

  @doc("Azure resource ID of the source volume for cloning")
  @visibility(Lifecycle.Create)
  sourceVolumeResourceId?: Azure.Core.armResourceIdentifier;

  @doc("Azure Resource ID of the source volume group to clone from.")
  @visibility(Lifecycle.Create)
  sourceVolumeGroupResourceId?: Azure.Core.armResourceIdentifier;

  @added(Versions.v2026_05_01_preview)
  @doc("Indicates the source type for volume creation")
  @visibility(Lifecycle.Create)
  sourceType?: VolumeSourceType;

  @added(Versions.v2026_05_01_preview)
  @doc("Source volume group snapshot and volume snapshot name to restore from")
  @visibility(Lifecycle.Create)
  sourceVolumeSnapshot?: VolumeSnapshotSource;

  @added(Versions.v2026_05_01_preview)
  @doc("Serial number of the source volume to import")
  @visibility(Lifecycle.Create)
  sourceSerialNumber?: string;

  @added(Versions.v2026_05_01_preview)
  @doc("Azure resource ID of the soft-deleted volume to recover within the same volume group")
  @visibility(Lifecycle.Create)
  sourceRecoverableVolumeResourceId?: Azure.Core.armResourceIdentifier;

  @added(Versions.v2026_05_01_preview)
  @doc("Soft-deletion state of the volume")
  @visibility(Lifecycle.Read)
  softDeletion?: DestroyedStateProperties;

  @doc("Provisioning state of the resource")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

@added(Versions.v2026_01_01_preview)
@armResourceOperations
interface Volumes {
  @doc("Get a volume")
  get is ArmResourceRead<Volume>;
  @doc("Create a volume")
  create is ArmResourceCreateOrUpdateAsync<Volume>;
  #suppress "@typespec/http/deprecated-implicit-optionality" "Legacy implicit optionality - DO NOT COPY"
  @doc("Update a volume")
  @patch(#{ implicitOptionality: true })
  update is ArmCustomPatchAsync<
    Volume,
    Azure.ResourceManager.Foundations.ResourceUpdateModel<
      Volume,
      AzureVolumeProperties
    >
  >;
  @doc("Delete a volume")
  delete is ArmResourceDeleteWithoutOkAsync<Volume>;
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Volumes.listByVolumeGroup; renaming it would change the client API."
  @doc("List volumes by volume group")
  listByVolumeGroup is ArmResourceListByParent<Volume>;

  @added(Versions.v2026_05_01_preview)
  @doc("Overwrites the content of a volume from another volume or a snapshot")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  overwrite is ArmResourceActionNoResponseContentAsync<
    Volume,
    VolumeOverwriteRequest,
    LroHeaders = ArmCombinedLroHeaders & Azure.Core.Foundations.RetryAfterHeader
  >;
}

@added(Versions.v2026_05_01_preview)
@doc("Properties of a recoverable volume group")
model RecoverableVolumeGroupProperties {
  @doc("Date and time at which the volume group was created, as an RFC 3339 timestamp")
  @visibility(Lifecycle.Read)
  createdAt?: utcDateTime;

  @doc("Soft-deletion state of the recoverable volume group")
  @visibility(Lifecycle.Read)
  softDeletion?: DestroyedStateProperties;

  @doc("Performance parameters of the volume group")
  @visibility(Lifecycle.Read)
  performanceParameters?: PerformanceParameters;

  @doc("Protection parameters of the volume group")
  @visibility(Lifecycle.Read)
  protectionParameters?: ProtectionParameters;

  @doc("Storage space usage of the volume group")
  @visibility(Lifecycle.Read)
  space?: Space;

  @doc("Provisioning state of the resource")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

@added(Versions.v2026_05_01_preview)
@doc("A destroyed volume group that is pending eradication")
@parentResource(StoragePool)
model RecoverableVolumeGroup
  is ProxyResource<RecoverableVolumeGroupProperties> {
  @doc("Name of the recoverable volume group")
  @segment("recoverableVolumeGroups")
  @key("recoverableVolumeGroupName")
  @visibility(Lifecycle.Read)
  @path
  @minLength(2)
  @maxLength(64)
  @pattern("^[A-Za-z][A-Za-z0-9-]{0,62}[A-Za-z0-9]$")
  name: string;
}

@added(Versions.v2026_05_01_preview)
@armResourceOperations
interface RecoverableVolumeGroups {
  @added(Versions.v2026_05_01_preview)
  @doc("Get a recoverable volume group")
  get is ArmResourceRead<RecoverableVolumeGroup>;

  @added(Versions.v2026_05_01_preview)
  @doc("List all recoverable volume groups in a storage pool")
  listByStoragePool is ArmResourceListByParent<RecoverableVolumeGroup>;

  @added(Versions.v2026_05_01_preview)
  @doc("Eradicate a recoverable volume group")
  delete is ArmResourceDeleteWithoutOkAsync<RecoverableVolumeGroup>;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
#suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the correct casing for Software as a Service"
@added(Versions.v2026_03_01_preview)
@doc("SaaS guid for Activate SaaS Resource")
model ActivateSaaSRequest {
  @doc("SaaS guid for Activate SaaS Resource")
  saasGuid: string;

  @doc("Publisher Id for PureStorage resource")
  publisherId?: string;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "Response model extending ProxyResource for consistency with Azure patterns"
#suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the correct casing for Software as a Service"
@added(Versions.v2026_03_01_preview)
@doc("Marketplace SaaS resource details.")
model SaaSResourceDetailsResponse
  extends Azure.ResourceManager.CommonTypes.ProxyResource {
  @doc("Id of the Marketplace SaaS Resource")
  saasId?: string;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
#suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the correct casing for Software as a Service"
@added(Versions.v2026_03_01_preview)
@doc("SaaS details for linking to a reservation.")
model LinkSaaSRequest {
  #suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the correct casing for Software as a Service"
  @doc("SaaS resource id")
  saaSResourceId: string;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
#suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the correct casing for Software as a Service"
@added(Versions.v2026_03_01_preview)
@doc("Response of get latest linked SaaS resource operation.")
model LatestLinkedSaaSResponse {
  #suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the correct casing for Software as a Service"
  @doc("SaaS resource id")
  saaSResourceId?: string;

  @doc("Flag indicating if the SaaS resource is hidden")
  isHiddenSaaS?: boolean;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "Subscription-scoped operation group for SaaS activation"
#suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the correct casing for Software as a Service"
@added(Versions.v2026_03_01_preview)
interface SaaSOperationGroup {
  @doc("Activate the SaaS resource")
  @autoRoute
  @action("activateSaaS")
  activateResource is ArmProviderActionAsync<
    Request = ActivateSaaSRequest,
    Response = SaaSResourceDetailsResponse,
    Scope = SubscriptionActionScope,
    Parameters = {}
  >;
}

@added(Versions.v2026_05_01_preview)
@doc("Soft-deletion (destroyed) state of a resource")
model DestroyedStateProperties {
  @doc("If false, the resource is active; if true, the resource has been destroyed")
  @visibility(Lifecycle.Read)
  destroyed: boolean;

  @doc("Date and time at which the resource was destroyed, as an RFC 3339 timestamp")
  @visibility(Lifecycle.Read)
  destroyedAt?: utcDateTime;

  @doc("Name of the resource before it was destroyed")
  @visibility(Lifecycle.Read)
  previousName?: string;

  @doc("Date at which the resource will be eradicated and impossible to recover, as an RFC 3339 timestamp")
  @visibility(Lifecycle.Read)
  eradicationTimestamp?: utcDateTime;
}

@added(Versions.v2026_05_01_preview)
@doc("Information about an individual volume snapshot within a volume group snapshot")
model VolumeSnapshotInfo {
  @doc("Name of the volume snapshot")
  @visibility(Lifecycle.Read)
  name: string;

  @doc("Storage space usage of the volume snapshot")
  @visibility(Lifecycle.Read)
  space?: Space;

  @doc("Provisioned size of the volume, in bytes")
  @visibility(Lifecycle.Read)
  provisionedSize?: int64;

  @doc("Serial number of the volume")
  @visibility(Lifecycle.Read)
  serialNumber?: string;
}

@added(Versions.v2026_05_01_preview)
@doc("Properties of a volume group snapshot")
model VolumeGroupSnapshotProperties {
  @doc("Azure resource ID of the source snapshot to recover from; omit for a new manual snapshot")
  @visibility(Lifecycle.Create)
  sourceSnapshotResourceId?: Azure.Core.armResourceIdentifier;

  @doc("Date and time at which the snapshot was created, as an RFC 3339 timestamp")
  @visibility(Lifecycle.Read)
  createdAt?: utcDateTime;

  @doc("Whether the snapshot was created by a protection policy")
  @visibility(Lifecycle.Read)
  createdByPolicy?: boolean;

  @doc("Soft-deletion state of the snapshot")
  @visibility(Lifecycle.Read)
  softDeletion?: DestroyedStateProperties;

  @doc("Storage space usage of the snapshot")
  @visibility(Lifecycle.Read)
  space?: Space;

  @doc("List of individual volume snapshots included in this volume group snapshot; populated on single-get, empty or omitted on list for performance")
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  volumeSnapshots?: VolumeSnapshotInfo[];

  @doc("Provisioning state of the resource")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

@added(Versions.v2026_05_01_preview)
@doc("A snapshot of a volume group")
@parentResource(VolumeGroup)
model VolumeGroupSnapshot is ProxyResource<VolumeGroupSnapshotProperties> {
  @doc("Name of the volume group snapshot")
  @segment("snapshots")
  @key("snapshotName")
  @visibility(Lifecycle.Read)
  @path
  @minLength(1)
  @maxLength(64)
  @pattern("^[A-Za-z0-9]([A-Za-z0-9-]{0,62}[A-Za-z0-9])?$")
  name: string;
}

@added(Versions.v2026_05_01_preview)
@doc("Paged list result for volume group snapshots")
model VolumeGroupSnapshotListResult {
  @pageItems
  @doc("Array of volume group snapshots")
  value: VolumeGroupSnapshot[];

  @doc("URL to fetch the next page of results")
  @nextLink
  nextLink?: url;
}

@added(Versions.v2026_05_01_preview)
@doc("List result for volume group snapshots returned by the listSnapshots POST action")
model VolumeGroupSnapshotPostListResult {
  @doc("Array of volume group snapshots")
  value: VolumeGroupSnapshot[];

  @doc("Number of snapshots in this response page")
  count?: int32;

  @doc("Total number of snapshots")
  totalCount?: int32;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@added(Versions.v2026_05_01_preview)
@doc("Request payload for listing volume group snapshots")
model VolumeGroupSnapshotListRequest {
  @doc("OData filter expression (e.g. filter=substringof('sna', name) and space/unique gt 1000)")
  filter?: string;

  @doc("OData order-by expression (e.g. orderby=name asc)")
  orderby?: string;

  @doc("Maximum number of results to return per page")
  top?: int32;

  @doc("Number of results to skip (page offset)")
  skip?: int32;
}

alias VolumeGroupSnapshotsListParameters = {
  @doc("OData filter expression (e.g. $filter=substringof('sna', name) and space/unique gt 1000)")
  @query("$filter")
  filter?: string;

  @doc("OData order-by expression (e.g. $orderby=name asc)")
  @query("$orderby")
  orderby?: string;

  @doc("Maximum number of results to return per page")
  @query("$top")
  top?: int32;

  @doc("Number of results to skip (page offset)")
  @query("$skip")
  skip?: int32;
};

@added(Versions.v2026_05_01_preview)
@armResourceOperations
interface VolumeGroupSnapshots {
  @added(Versions.v2026_05_01_preview)
  @doc("Get a volume group snapshot")
  get is ArmResourceRead<VolumeGroupSnapshot>;

  @added(Versions.v2026_05_01_preview)
  @doc("Create a manual snapshot of a volume group, or recover from an existing snapshot by providing sourceSnapshotResourceId")
  create is ArmResourceCreateOrUpdateAsync<VolumeGroupSnapshot>;

  @added(Versions.v2026_05_01_preview)
  @doc("Delete a volume group snapshot")
  delete is ArmResourceDeleteWithoutOkAsync<VolumeGroupSnapshot>;

  @added(Versions.v2026_05_01_preview)
  @doc("List all snapshots for a given volume group")
  listByVolumeGroup is ArmResourceListByParent<
    VolumeGroupSnapshot,
    Parameters = VolumeGroupSnapshotsListParameters,
    Response = ArmResponse<VolumeGroupSnapshotListResult>
  >;

  @added(Versions.v2026_05_01_preview)
  @doc("List all snapshots for a given volume group using POST with the same request and response contract")
  @armResourceAction(VolumeGroup)
  @action("listSnapshots")
  @post
  listSnapshots(
    ...ResourceInstanceParameters<VolumeGroup>,

    @doc("Snapshot list request payload")
    @body
    properties: VolumeGroupSnapshotListRequest,
  ): ArmResponse<VolumeGroupSnapshotPostListResult> | ErrorResponse;
}

/**
 * The updatable properties of the StoragePool.
 */
model StoragePoolUpdateProperties is Azure.ResourceManager.Foundations.ResourceUpdateModelProperties<
  StoragePool,
  StoragePoolProperties
>;

/**
 * The type used for update operations of the StoragePool.
 */
model StoragePoolUpdate
  is OptionalProperties<UpdateableProperties<OmitProperties<
    StoragePool,
    "Name" | "name" | "properties"
  >>> {
  /**
   * The resource-specific properties for this resource.
   */
  properties?: StoragePoolUpdateProperties;
}

/**
 * The updatable properties of the AvsStorageContainerVolume.
 */
model AvsStorageContainerVolumeUpdateProperties is Azure.ResourceManager.Foundations.ResourceUpdateModelProperties<
  AvsStorageContainerVolume,
  VolumeProperties
>;

/**
 * The type used for update operations of the AvsStorageContainerVolume.
 */
model AvsStorageContainerVolumeUpdate
  is OptionalProperties<UpdateableProperties<OmitProperties<
    AvsStorageContainerVolume,
    "Name" | "name" | "properties"
  >>> {
  /**
   * The resource-specific properties for this resource.
   */
  properties?: AvsStorageContainerVolumeUpdateProperties;
}

/**
 * The updatable properties of the AvsVm.
 */
model AvsVmUpdateProperties is Azure.ResourceManager.Foundations.ResourceUpdateModelProperties<
  AvsVm,
  AvsVmProperties
>;

/**
 * The type used for update operations of the AvsVm.
 */
model AvsVmUpdate
  is OptionalProperties<UpdateableProperties<OmitProperties<
    AvsVm,
    "Name" | "name" | "properties"
  >>> {
  /**
   * The resource-specific properties for this resource.
   */
  properties?: AvsVmUpdateProperties;
}

/**
 * The updatable properties of the AvsVmVolume.
 */
model AvsVmVolumeUpdateProperties is Azure.ResourceManager.Foundations.ResourceUpdateModelProperties<
  AvsVmVolume,
  VolumeProperties
>;

/**
 * The type used for update operations of the AvsVmVolume.
 */
model AvsVmVolumeUpdate
  is OptionalProperties<UpdateableProperties<OmitProperties<
    AvsVmVolume,
    "Name" | "name" | "properties"
  >>> {
  /**
   * The resource-specific properties for this resource.
   */
  properties?: AvsVmVolumeUpdateProperties;
}

/**
 * The updatable properties of the Reservation.
 */
model ReservationUpdateProperties is Azure.ResourceManager.Foundations.ResourceUpdateModelProperties<
  Reservation,
  ReservationProperties
>;

/**
 * The type used for update operations of the Reservation.
 */
model ReservationUpdate
  is OptionalProperties<UpdateableProperties<OmitProperties<
    Reservation,
    "Name" | "name" | "properties"
  >>> {
  /**
   * The resource-specific properties for this resource.
   */
  properties?: ReservationUpdateProperties;
}
