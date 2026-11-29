import "@typespec/rest";
import "@typespec/http";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using Azure.ResourceManager;
using TypeSpec.Versioning;
using Azure.Core;

namespace Microsoft.AzureStackHCI;

/**
 * ClusterJob Type supported.
 */
@added(Versions.v2026_10_01)
union HciJobType {
  string,

  /** Job to add a server to the cluster. */
  AddServer: "AddServer",

  /** Job to repair a server in the cluster. */
  RepairServer: "RepairServer",

  /** Job to synchronize the cluster volumes. */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  SyncVolume: "SyncVolume",

  /** Job to enable AKS Arc deployment during a subsequent solution update. */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  EnableAksArcDeployment: "EnableAksArcDeployment",

  /** Job to configure Arc Gateway for the cluster. */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  ConfigureArcGateway: "ConfigureArcGateway",

  /** Job to create GPU partitions for the cluster. */
  @added(Versions.v2027_01_01)
  GpuCreatePartition: "GpuCreatePartition",

  /** Job to configure the confidential computing mode for the GPUs in the cluster. */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  ConfigureGpuConfidentialComputeMode: "ConfigureGpuConfidentialComputeMode",

  /**
   * Job to CVM  intent for the cluster.
   */
  @added(Versions.v2027_01_01)
  ConfigureCVM: "ConfigureCVM",

  /**
   * Job to configure SDN (Software Defined Networking) integration for the cluster.
   */
  ConfigureSdnIntegration: "ConfigureSdnIntegration",

  /** Job to open port to enable RDP Connection */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  VmConnectProvision: "VmConnectProvision",

  /** Job to close port to disable RDP Connection */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  VmConnectRemove: "VmConnectRemove",

  /** Job to configure local availability zones for the cluster. */
  @added(Versions.v2027_01_01)
  ConfigureLocalAvailabilityZone: "ConfigureLocalAvailabilityZone",
}

/**
 * Provisioning state of the ArcSetting proxy resource.
 */
union ProvisioningState {
  string,

  /**
   * The provisioning state is not specified.
   */
  NotSpecified: "NotSpecified",

  /**
   * An error occurred during provisioning.
   */
  Error: "Error",

  /**
   * Provisioning completed successfully.
   */
  Succeeded: "Succeeded",

  /**
   * Provisioning failed.
   */
  Failed: "Failed",

  /**
   * Provisioning was canceled.
   */
  Canceled: "Canceled",

  /**
   * The resource is connected.
   */
  Connected: "Connected",

  /**
   * The resource is disconnected.
   */
  Disconnected: "Disconnected",

  /**
   * The resource has been deleted.
   */
  Deleted: "Deleted",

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
   * The resource is being moved.
   */
  Moving: "Moving",

  /**
   * Provisioning partially succeeded.
   */
  PartiallySucceeded: "PartiallySucceeded",

  /**
   * The resource is partially connected.
   */
  PartiallyConnected: "PartiallyConnected",

  /**
   * Provisioning is in progress.
   */
  InProgress: "InProgress",

  /**
   * Provisioning request has been accepted.
   */
  Accepted: "Accepted",

  /**
   * The resource is currently provisioning.
   */
  Provisioning: "Provisioning",

  /**
   * The resource is being disabled.
   */
  DisableInProgress: "DisableInProgress",
}

/**
 * Aggregate state of Arc agent across the nodes in this HCI cluster.
 */
union ArcSettingAggregateState {
  string,

  /**
   * The aggregate state is not specified.
   */
  NotSpecified: "NotSpecified",

  /**
   * An error occurred in the aggregate state.
   */
  Error: "Error",

  /**
   * The operation successfully completed across all nodes.
   */
  Succeeded: "Succeeded",

  /**
   * The operation was canceled across the nodes.
   */
  Canceled: "Canceled",

  /**
   * The operation failed on all or most nodes.
   */
  Failed: "Failed",

  /**
   * All nodes are connected.
   */
  Connected: "Connected",

  /**
   * All nodes are disconnected.
   */
  Disconnected: "Disconnected",

  /**
   * The Arc agent has been deleted from all nodes.
   */
  Deleted: "Deleted",

  /**
   * The Arc agent is being created across the nodes.
   */
  Creating: "Creating",

  /**
   * The Arc agent is being updated across the nodes.
   */
  Updating: "Updating",

  /**
   * The Arc agent is being deleted across the nodes.
   */
  Deleting: "Deleting",

  /**
   * The Arc agent is being moved across the nodes.
   */
  Moving: "Moving",

  /**
   * The operation succeeded on some nodes.
   */
  PartiallySucceeded: "PartiallySucceeded",

  /**
   * Some nodes are connected, others are not.
   */
  PartiallyConnected: "PartiallyConnected",

  /**
   * The operation is currently in progress across the nodes.
   */
  InProgress: "InProgress",

  /**
   * The operation has been accepted and is pending execution.
   */
  Accepted: "Accepted",

  /**
   * The Arc agent is being provisioned across the nodes.
   */
  Provisioning: "Provisioning",

  /**
   * The Arc agent is being disabled across the nodes.
   */
  DisableInProgress: "DisableInProgress",
}

/**
 * State of the Arc agent in this node. Indicates the current lifecycle status of the agent, such as whether it's being provisioned, connected, updated, or has encountered an error.
 */
union NodeArcState {
  string,

  /**
   * The state is not specified.
   */
  NotSpecified: "NotSpecified",

  /**
   * An error occurred during the agent's lifecycle.
   */
  Error: "Error",

  /**
   * The operation completed successfully.
   */
  Succeeded: "Succeeded",

  /**
   * The operation was canceled before completion.
   */
  Canceled: "Canceled",

  /**
   * The operation failed.
   */
  Failed: "Failed",

  /**
   * The Arc agent is connected on this node.
   */
  Connected: "Connected",

  /**
   * The Arc agent is disconnected on this node.
   */
  Disconnected: "Disconnected",

  /**
   * The Arc agent has been deleted from this node.
   */
  Deleted: "Deleted",

  /**
   * The Arc agent is being created on this node.
   */
  Creating: "Creating",

  /**
   * The Arc agent is being updated on this node.
   */
  Updating: "Updating",

  /**
   * The Arc agent is being deleted from this node.
   */
  Deleting: "Deleting",

  /**
   * The Arc agent is being moved on this node.
   */
  Moving: "Moving",

  /**
   * The operation partially succeeded.
   */
  PartiallySucceeded: "PartiallySucceeded",

  /**
   * The Arc agent is partially connected on this node.
   */
  PartiallyConnected: "PartiallyConnected",

  /**
   * The operation is currently in progress.
   */
  InProgress: "InProgress",

  /**
   * The operation has been accepted and is pending execution.
   */
  Accepted: "Accepted",

  /**
   * The Arc agent is currently being provisioned on this node.
   */
  Provisioning: "Provisioning",

  /**
   * The Arc agent is in the process of being disabled on this node.
   */
  DisableInProgress: "DisableInProgress",
}

/**
 * Status of the cluster agent. Indicates the current connectivity, validation, and deployment state of the agent within the cluster.
 */
union Status {
  string,

  /**
   * The cluster agent has not yet registered with Azure.
   */
  NotYetRegistered: "NotYetRegistered",

  /**
   * The cluster agent has connected to Azure recently.
   */
  ConnectedRecently: "ConnectedRecently",

  /**
   * The cluster agent has not connected to Azure recently.
   */
  NotConnectedRecently: "NotConnectedRecently",

  /**
   * The cluster agent is currently disconnected from Azure.
   */
  Disconnected: "Disconnected",

  /**
   * An error occurred in the cluster agent's operation.
   */
  Error: "Error",

  /**
   * The status of the cluster agent is not specified.
   */
  NotSpecified: "NotSpecified",

  /**
   * Validation of the cluster agent is currently in progress.
   */
  ValidationInProgress: "ValidationInProgress",

  /**
   * Validation of the cluster agent completed successfully.
   */
  ValidationSuccess: "ValidationSuccess",

  /**
   * Validation of the cluster agent failed.
   */
  ValidationFailed: "ValidationFailed",

  /**
   * Deployment of the cluster agent is currently in progress.
   */
  DeploymentInProgress: "DeploymentInProgress",

  /**
   * Deployment of the cluster agent failed.
   */
  DeploymentFailed: "DeploymentFailed",

  /**
   * Deployment of the cluster agent completed successfully.
   */
  DeploymentSuccess: "DeploymentSuccess",
}

/**
 * Overall connectivity status for the cluster resource. Indicates whether the cluster is connected to Azure, partially connected, or has not recently communicated.
 */
union ConnectivityStatus {
  string,

  /**
   * The cluster has not yet registered with Azure.
   */
  NotYetRegistered: "NotYetRegistered",

  /**
   * The cluster is fully connected to Azure.
   */
  Connected: "Connected",

  /**
   * The cluster has not connected to Azure recently.
   */
  NotConnectedRecently: "NotConnectedRecently",

  /**
   * Some components of the cluster are connected, while others are not.
   */
  PartiallyConnected: "PartiallyConnected",

  /**
   * The cluster is not connected to Azure.
   */
  Disconnected: "Disconnected",

  /**
   * The connectivity status is not specified.
   */
  NotSpecified: "NotSpecified",
}

/**
 * Status of the Azure Arc Gateway on the cluster.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ArcGatewayStatus {
  string,

  /**
   * Azure Arc Gateway is enabled on the cluster.
   */
  Enabled: "Enabled",

  /**
   * Azure Arc Gateway is disabled on the cluster.
   */
  Disabled: "Disabled",
}

/**
 * Status of the Software Assurance for the cluster.
 */
union SoftwareAssuranceStatus {
  string,

  /**
   * Software Assurance is enabled for the cluster.
   */
  Enabled: "Enabled",

  /**
   * Software Assurance is disabled for the cluster.
   */
  Disabled: "Disabled",
}

/**
 * Customer Intent for Software Assurance Benefit.
 */
union SoftwareAssuranceIntent {
  string,

  /**
   * Customer intends to enable the Software Assurance benefit.
   */
  Enable: "Enable",

  /**
   * Customer intends to disable the Software Assurance benefit.
   */
  Disable: "Disable",
}

/**
 * LogCollection status
 */
union LogCollectionStatus {
  string,

  /**
   * No log collection has been initiated.
   */
  None: "None",

  /**
   * Log collection is currently in progress.
   */
  InProgress: "InProgress",

  /**
   * Log collection has failed.
   */
  Failed: "Failed",

  /**
   * Log collection completed successfully.
   */
  Succeeded: "Succeeded",
}

/**
 * Specifies the type of log collection job. Determines whether the logs are collected immediately on demand or as part of a scheduled operation.
 */
union LogCollectionJobType {
  string,

  /**
   * Log collection is triggered manually and executed immediately.
   */
  OnDemand: "OnDemand",

  /**
   * Log collection is scheduled to run at a predefined time or interval.
   */
  Scheduled: "Scheduled",
}

/**
 * Remote Support Access Level
 */
union AccessLevel {
  string,

  /**
   * Allows remote diagnostics operations only.
   */
  Diagnostics: "Diagnostics",

  /**
   * Allows both remote diagnostics and repair operations.
   */
  DiagnosticsAndRepair: "DiagnosticsAndRepair",
}

/**
 * Remote Support Type for cluster
 */
union RemoteSupportType {
  string,

  /**
   * Enable remote support for the cluster.
   */
  Enable: "Enable",

  /**
   * Revoke previously enabled remote support for the cluster.
   */
  Revoke: "Revoke",
}

/**
 * Remote Support Provisioning State
 */
@added(Versions.v2026_04_30)
union RemoteSupportProvisioningState {
  string,

  /**
   * No operation is in progress.
   */
  None: "None",

  /**
   * A Grant (Enable) operation is in progress.
   */
  GrantInProgress: "GrantInProgress",

  /**
   * A Revoke operation is in progress.
   */
  RevokeInProgress: "RevokeInProgress",

  /**
   * The last operation completed successfully.
   */
  Succeeded: "Succeeded",

  /**
   * The last operation succeeded on some nodes but failed on others.
   */
  @added(Versions.v2027_01_01)
  PartiallySucceeded: "PartiallySucceeded",

  /**
   * The last operation failed.
   */
  Failed: "Failed",
}

/**
 * Desired state of Windows Server Subscription.
 */
union WindowsServerSubscription {
  string,

  /**
   * Windows Server Subscription is disabled.
   */
  Disabled: "Disabled",

  /**
   * Windows Server Subscription is enabled.
   */
  Enabled: "Enabled",
}

/**
 * Desired level of diagnostic data emitted by the cluster.
 */
union DiagnosticLevel {
  string,

  /**
   * No diagnostic data will be emitted.
   */
  Off: "Off",

  /**
   * Basic diagnostic data will be emitted, including essential health metrics.
   */
  Basic: "Basic",

  /**
   * Enhanced diagnostic data will be emitted, including detailed performance and usage metrics.
   */
  Enhanced: "Enhanced",
}

/**
 * Specifies the type of hardware vendor for all nodes in the cluster. Indicates whether the nodes are provided by Microsoft or a third-party vendor.
 */
union ClusterNodeType {
  string,

  /**
   * All nodes in the cluster are provided and managed by Microsoft.
   */
  FirstParty: "FirstParty",

  /**
   * All nodes in the cluster are provided and managed by a third-party vendor.
   */
  ThirdParty: "ThirdParty",
}

/**
 * Failover cluster membership state of a node, as reported by the cluster agent. Mirrors the Windows failover cluster node state.
 */
@added(Versions.v2027_01_01)
union ClusterNodeState {
  string,

  /**
   * The cluster agent did not report a state, or reported a state that is not recognized by the service.
   */
  Unknown: "Unknown",

  /**
   * The node is up and participating in the cluster.
   */
  NodeUp: "NodeUp",

  /**
   * The node is down and not participating in the cluster.
   */
  NodeDown: "NodeDown",

  /**
   * The node is paused and is not hosting workloads.
   */
  NodePaused: "NodePaused",

  /**
   * The node is in the process of joining the cluster.
   */
  NodeJoining: "NodeJoining",
}

/**
 * OEM activation status of the cluster.
 */
union OemActivation {
  string,

  /**
   * OEM activation is disabled for the cluster.
   */
  Disabled: "Disabled",

  /**
   * OEM activation is enabled for the cluster.
   */
  Enabled: "Enabled",
}

/**
 * IMDS attestation status of the cluster.
 */
union ImdsAttestation {
  string,

  /**
   * IMDS attestation is disabled for the cluster.
   */
  Disabled: "Disabled",

  /**
   * IMDS attestation is enabled for the cluster.
   */
  Enabled: "Enabled",
}

/**
 * Hardware class of the cluster.
 */
union HardwareClass {
  string,

  /**
   * The hardware class is small.
   */
  Small: "Small",

  /**
   * The hardware class is medium. This corresponds to the default
   */
  Medium: "Medium",

  /**
   * The hardware class is large.
   */
  Large: "Large",
}

/**
 * Witness type for an Azure Stack HCI cluster.
 */
@added(Versions.v2027_01_01)
union WitnessType {
  string,

  /** Cloud witness backed by an Azure Storage account. */
  Cloud: "Cloud",

  /** File-share witness on a local SMB share. */
  FileShare: "FileShare",

  /** Cluster witness disk for RAC SAN clusters. */
  ClusterWitnessDisk: "ClusterWitnessDisk",
}

/**
 * Type of secrets to store
 */
union SecretsType {
  string,

  /**
   * Backup secrets type
   */
  BackupSecrets: "BackupSecrets",
}

/**
 * Supported Storage Pattern for HCI Cluster
 */
union ClusterPattern {
  string,

  /**
   * Standard cluster.
   */
  Standard: "Standard",

  /**
   * RackAware cluster.
   */
  RackAware: "RackAware",
}

/**
 * Identity Provider for the cluster
 */
union IdentityProvider {
  string,

  /**
   * Uses Active Directory as the identity provider, enabling domain-based authentication and centralized identity management. This is the default option.
   */
  ActiveDirectory: "ActiveDirectory",

  /**
   * Uses a local identity system integrated with Azure Key Vault for authentication. Suitable for AD-less environments where Active Directory is not available or required.
   */
  LocalIdentity: "LocalIdentity",
}

/**
 * Deployment mode to trigger job.
 */
union DeploymentMode {
  string,

  /**
   * Validate ECE action deployment for a cluster.
   */
  Validate: "Validate",

  /**
   * Deploy ECE action deployment for a cluster.
   */
  Deploy: "Deploy",
}

/**
 * The intended operation for a cluster.
 */
union OperationType {
  string,

  /**
   * Cluster provisioning operation.
   */
  ClusterProvisioning: "ClusterProvisioning",

  /**
   * Cluster upgrade operation.
   */
  ClusterUpgrade: "ClusterUpgrade",
}

/**
 * Specifies how DNS servers are configured for the infrastructure network. Allowed values are 'UseDnsServer' to use the provided DNS servers, and 'UseForwarder' to use DNS forwarders.
 */
union DnsServerConfig {
  string,

  /**
   * Use the provided DNS servers for the infrastructure network.
   */
  UseDnsServer: "UseDnsServer",

  /**
   * Use DNS forwarders for the infrastructure network.
   */
  UseForwarder: "UseForwarder",
}

/**
 * Secret names allowed for Enterprise Cloud Engine (ECE) deployment.
 */
union EceSecrets {
  string,

  /**
   * AzureStackLCMUserCredential used for LCM operations for AzureStackHCI cluster.
   */
  AzureStackLCMUserCredential: "AzureStackLCMUserCredential",

  /**
   * DefaultARBApplication used to manage Azure Arc resource bridge (ARB) for AzureStackHCI cluster.
   */
  DefaultARBApplication: "DefaultARBApplication",

  /**
   * LocalAdminCredential used for admin operations for AzureStackHCI cluster.
   */
  LocalAdminCredential: "LocalAdminCredential",

  /**
   * WitnessStorageKey used for setting up a cloud witness for AzureStackHCI cluster.
   */
  WitnessStorageKey: "WitnessStorageKey",

  /**
   * chapCredential used for iSCSI CHAP authentication during edge machine node preparation.
   */
  @added(Versions.v2026_10_01)
  chapCredential: "chapCredential",

  /**
   * mutualChapCredential used for iSCSI mutual (bidirectional) CHAP authentication during edge machine node preparation.
   */
  @added(Versions.v2026_10_01)
  mutualChapCredential: "mutualChapCredential",
}

/**
 * Edge device kind.
 */
union EdgeDeviceKind {
  string,

  /**
   * Arc-enabled edge device with HCI OS.
   */
  HCI: "HCI",
}

/**
 * Edge device kind.
 */
union DeviceKind {
  string,

  /**
   * Arc-enabled edge device with HCI OS.
   */
  HCI: "HCI",
}

/**
 * Aggregate state of Arc Extensions across the nodes in this HCI cluster. This reflects the overall status of the extension deployment and operation across all nodes.
 */
union ExtensionAggregateState {
  string,

  /**
   * The aggregate state is not specified.
   */
  NotSpecified: "NotSpecified",

  /**
   * An error occurred in the aggregate state.
   */
  Error: "Error",

  /**
   * The operation succeeded across all nodes.
   */
  Succeeded: "Succeeded",

  /**
   * The operation was canceled across the nodes.
   */
  Canceled: "Canceled",

  /**
   * The operation failed on all or most nodes.
   */
  Failed: "Failed",

  /**
   * All nodes are connected.
   */
  Connected: "Connected",

  /**
   * All nodes are disconnected.
   */
  Disconnected: "Disconnected",

  /**
   * The extension has been deleted from all nodes.
   */
  Deleted: "Deleted",

  /**
   * The extension is being created across the nodes.
   */
  Creating: "Creating",

  /**
   * The extension is being updated across the nodes.
   */
  Updating: "Updating",

  /**
   * The extension is being deleted across the nodes.
   */
  Deleting: "Deleting",

  /**
   * The extension is being moved across the nodes.
   */
  Moving: "Moving",

  /**
   * The operation succeeded on some nodes.
   */
  PartiallySucceeded: "PartiallySucceeded",

  /**
   * Some nodes are connected, others are not.
   */
  PartiallyConnected: "PartiallyConnected",

  /**
   * The operation is currently in progress across the nodes.
   */
  InProgress: "InProgress",

  /**
   * The operation has been accepted and is pending execution.
   */
  Accepted: "Accepted",

  /**
   * The extension is currently being provisioned across the nodes.
   */
  Provisioning: "Provisioning",

  /**
   * Extension upgrade failed, but rollback succeeded across the nodes.
   */
  UpgradeFailedRollbackSucceeded: "UpgradeFailedRollbackSucceeded",
}

/**
 * State of Arc Extension in this node. Reflects the current lifecycle status of the extension on the individual node, such as whether it's being created, updated, deleted, or has encountered an error.
 */
union NodeExtensionState {
  string,

  /**
   * The state is not specified.
   */
  NotSpecified: "NotSpecified",

  /**
   * An error occurred during the extension lifecycle.
   */
  Error: "Error",

  /**
   * The extension operation completed successfully.
   */
  Succeeded: "Succeeded",

  /**
   * The extension operation was canceled.
   */
  Canceled: "Canceled",

  /**
   * The extension operation failed.
   */
  Failed: "Failed",

  /**
   * The extension is connected on the node.
   */
  Connected: "Connected",

  /**
   * The extension is disconnected on the node.
   */
  Disconnected: "Disconnected",

  /**
   * The extension has been deleted from the node.
   */
  Deleted: "Deleted",

  /**
   * The extension is being created on the node.
   */
  Creating: "Creating",

  /**
   * The extension is being updated on the node.
   */
  Updating: "Updating",

  /**
   * The extension is being deleted from the node.
   */
  Deleting: "Deleting",

  /**
   * The extension is being moved on the node.
   */
  Moving: "Moving",

  /**
   * The extension operation partially succeeded.
   */
  PartiallySucceeded: "PartiallySucceeded",

  /**
   * The extension is partially connected on the node.
   */
  PartiallyConnected: "PartiallyConnected",

  /**
   * The extension operation is currently in progress.
   */
  InProgress: "InProgress",

  /**
   * The extension operation has been accepted and is pending execution.
   */
  Accepted: "Accepted",

  /**
   * The extension is currently being provisioned on the node.
   */
  Provisioning: "Provisioning",
}

/**
 * The level code. Indicates the severity or importance of the status message.
 */
union StatusLevelTypes {
  string,

  /**
   * Informational message indicating normal operation.
   */
  Info: "Info",

  /**
   * Warning message indicating a potential issue or non-critical problem.
   */
  Warning: "Warning",

  /**
   * Error message indicating a failure or critical issue.
   */
  Error: "Error",
}

/**
 * Indicates whether the extension is managed by the user or by Azure.
 */
union ExtensionManagedBy {
  string,

  /**
   * The extension is managed by the user.
   */
  User: "User",

  /**
   * The extension is managed by Azure.
   */
  Azure: "Azure",
}

/**
 * Represents the compliance assignment type of a resource.
 */
union ComplianceAssignmentType {
  string,

  /**
   * Report on the state of the machine, but don't make changes.
   */
  Audit: "Audit",

  /**
   * Applied to the machine. If it drifts, the local service inside the machine makes a correction at the next evaluation.
   */
  ApplyAndAutoCorrect: "ApplyAndAutoCorrect",
}

/**
 * Represents the compliance status of a resource.
 */
union ComplianceStatus {
  string,

  /**
   * The resource is compliant
   */
  Compliant: "Compliant",

  /**
   * The resource is non-compliant
   */
  NonCompliant: "NonCompliant",

  /**
   * The resource compliance status is pending
   */
  Pending: "Pending",
}

/**
 * Represents the current state of the update run. Indicates whether the update is in progress, has completed successfully, failed, or is in an unknown state.
 */
union UpdateRunPropertiesState {
  string,

  /**
   * The state of the update run is not known.
   */
  Unknown: "Unknown",

  /**
   * The update run completed successfully.
   */
  Succeeded: "Succeeded",

  /**
   * The update run is currently in progress.
   */
  InProgress: "InProgress",

  /**
   * The update run failed to complete successfully.
   */
  Failed: "Failed",
}

/**
 * Differentiates the purpose of an update run so that clients can represent it correctly.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union UpdateRunType {
  string,

  /**
   * The update run type is unknown.
   */
  Unknown: "Unknown",

  /**
   * Preparation run that will transition into installation if it completes successfully.
   */
  PrepareIntoInstall: "PrepareIntoInstall",

  /**
   * Preparation-only run that will not transition into installation.
   */
  PrepareOnly: "PrepareOnly",

  /**
   * Installation run.
   */
  Install: "Install",
}

/**
 * Represents the current state of the update as it relates to this stamp. This includes phases such as preparation, installation, scanning, and error handling, providing insight into the update's progress and any issues encountered.
 */
union State {
  string,

  /**
   * The update has prerequisites that must be fulfilled before it can proceed.
   */
  HasPrerequisite: "HasPrerequisite",

  /**
   * The update is obsolete and no longer applicable.
   */
  Obsolete: "Obsolete",

  /**
   * The update is ready to be installed.
   */
  Ready: "Ready",

  /**
   * The update cannot be applied because another update is currently in progress.
   */
  NotApplicableBecauseAnotherUpdateIsInProgress: "NotApplicableBecauseAnotherUpdateIsInProgress",

  /**
   * The update is currently in the preparation phase.
   */
  Preparing: "Preparing",

  /**
   * The update is currently being installed.
   */
  Installing: "Installing",

  /**
   * The update has been successfully installed.
   */
  Installed: "Installed",

  /**
   * The update preparation phase failed.
   */
  PreparationFailed: "PreparationFailed",

  /**
   * The update installation failed.
   */
  InstallationFailed: "InstallationFailed",

  /**
   * The update is invalid and cannot be applied.
   */
  Invalid: "Invalid",

  /**
   * The update has been recalled and should not be applied.
   */
  Recalled: "Recalled",

  /**
   * The update is currently being downloaded.
   */
  Downloading: "Downloading",

  /**
   * The update download failed.
   */
  DownloadFailed: "DownloadFailed",

  /**
   * A health check is being performed before applying the update.
   */
  HealthChecking: "HealthChecking",

  /**
   * The health check failed, preventing the update from proceeding.
   */
  HealthCheckFailed: "HealthCheckFailed",

  /**
   * The update is ready to be installed after successful preparation and checks.
   */
  ReadyToInstall: "ReadyToInstall",

  /**
   * The system is scanning for updates.
   */
  ScanInProgress: "ScanInProgress",

  /**
   * The scan for updates failed.
   */
  ScanFailed: "ScanFailed",

  /**
   * Additional content is required to proceed with the update.
   */
  AdditionalContentRequired: "AdditionalContentRequired",

  /**
   * The health check has expired and needs to be redone.
   */
  @added(Versions.v2026_04_30)
  HealthCheckExpired: "HealthCheckExpired",

  /**
   * The update is pending OEM validation before it can proceed.
   */
  @added(Versions.v2026_04_30)
  PendingOEMValidation: "PendingOEMValidation",

  /**
   * The update is scheduled to be installed at a later time.
   */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  ScheduledToInstall: "ScheduledToInstall",

  /**
   * The update is currently being installed as part of a scheduled installation.
   */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  InstallingPerSchedule: "InstallingPerSchedule",
}

/**
 * Indicates whether a reboot is required after the update or operation. Helps determine if a system restart is necessary to complete the process.
 */
union RebootRequirement {
  string,

  /**
   * It is not known whether a reboot is required.
   */
  Unknown: "Unknown",

  /**
   * A reboot is required to complete the operation.
   */
  True: "True",

  /**
   * No reboot is required after the operation.
   */
  False: "False",
}

/**
 * Overall health state for update-specific health checks. Indicates whether the system is functioning correctly, has warnings or errors, or is undergoing a health evaluation.
 */
union HealthState {
  string,

  /**
   * The health state is not known or cannot be determined.
   */
  Unknown: "Unknown",

  /**
   * The health check completed successfully and the system is healthy.
   */
  Success: "Success",

  /**
   * The health check failed, indicating a critical issue.
   */
  Failure: "Failure",

  /**
   * The health check detected a non-critical issue that may require attention.
   */
  Warning: "Warning",

  /**
   * An error occurred during the health check process.
   */
  Error: "Error",

  /**
   * The health check is currently in progress.
   */
  InProgress: "InProgress",
}

/**
 * Indicates the importance or impact level of the result. Determines whether the result is informational, a warning, or a critical issue that may block updates.
 */
union Severity {
  string,

  /**
   * A critical issue that blocks updates and requires immediate attention.
   */
  Critical: "Critical",

  /**
   * A warning that may indicate a potential issue but does not block updates.
   */
  Warning: "Warning",

  /**
   * General information that does not indicate any issue.
   */
  Informational: "Informational",

  /**
   * The result is hidden and not shown in the output.
   */
  Hidden: "Hidden",
}

/**
 * Indicates how the update content is made available for download. This determines whether the update is sourced locally, from an online repository, or requires user notification.
 */
union AvailabilityType {
  string,

  /**
   * The update content is available locally within the environment.
   */
  Local: "Local",

  /**
   * The update content is available from an online source.
   */
  Online: "Online",

  /**
   * The system will notify the user when update content becomes available.
   */
  Notify: "Notify",
}

/**
 * Request body for the check updates action on update summaries.
 */
@added(Versions.v2026_04_30)
model CheckUpdatesRequest {
  /**
   * Name of update
   */
  updateName?: string;
}

/**
 * Overall update state of the stamp. Indicates the current status of update deployment across the stamp, including preparation, application, and any issues encountered.
 */
union UpdateSummariesPropertiesState {
  string,

  /**
   * The update state is not known.
   */
  Unknown: "Unknown",

  /**
   * Updates have been successfully applied to the stamp.
   */
  AppliedSuccessfully: "AppliedSuccessfully",

  /**
   * Updates are available but have not yet been applied.
   */
  UpdateAvailable: "UpdateAvailable",

  /**
   * Updates are currently being applied to the stamp.
   */
  UpdateInProgress: "UpdateInProgress",

  /**
   * The update process failed.
   */
  UpdateFailed: "UpdateFailed",

  /**
   * The update process requires user intervention or has encountered issues needing attention.
   */
  NeedsAttention: "NeedsAttention",

  /**
   * Preparation for the update is currently in progress.
   */
  PreparationInProgress: "PreparationInProgress",

  /**
   * Preparation for the update failed.
   */
  PreparationFailed: "PreparationFailed",
}

/**
 * Specifies the name of the service associated with the update or operation. This helps identify which system component or tool is involved.
 */
union ServiceName {
  string,

  /**
   * Windows Admin Center (WAC) is the service associated with this operation.
   */
  WAC: "WAC",
}

/**
 * Represents the status of a log collection operation.
 */
union DeviceLogCollectionStatus {
  string,

  /**
   * Log collection operation has not been initiated.
   */
  NotStarted: "NotStarted",

  /**
   * Indicates that the log collection operation is currently running.
   */
  Running: "Running",

  /**
   * Indicates that the log collection operation has failed.
   */
  Failed: "Failed",

  /**
   * Indicates that the log collection operation has completed successfully.
   */
  Succeeded: "Succeeded",

  /**
   * Indicates that the log collection operation has completed successfully.
   */
  Canceled: "Canceled",
}

/**
 * Represents the various statuses a job can have throughout its lifecycle.
 */
union JobStatus {
  string,

  /**
   * The job status has not been specified.
   */
  NotSpecified: "NotSpecified",

  /**
   * The job is currently undergoing validation.
   */
  ValidationInProgress: "ValidationInProgress",

  /**
   * The job has successfully passed validation.
   */
  ValidationSuccess: "ValidationSuccess",

  /**
   * The job has failed validation.
   */
  ValidationFailed: "ValidationFailed",

  /**
   * The job's deployment is currently in progress.
   */
  DeploymentInProgress: "DeploymentInProgress",

  /**
   * The job's deployment has failed.
   */
  DeploymentFailed: "DeploymentFailed",

  /**
   * The job has been successfully deployed.
   */
  DeploymentSuccess: "DeploymentSuccess",

  /**
   * The job has succeeded.
   */
  Succeeded: "Succeeded",

  /**
   * The job has failed.
   */
  Failed: "Failed",

  /**
   * The job has been canceled.
   */
  Canceled: "Canceled",

  /**
   * The job is paused.
   */
  Paused: "Paused",

  /**
   * The job is scheduled to run.
   */
  Scheduled: "Scheduled",
}

/**
 * Job Type supported.
 */
union HciEdgeDeviceJobType {
  string,

  /**
   * Job to collect logs from the device.
   */
  CollectLog: "CollectLog",

  /**
   * Job to provide remote support to the device.
   */
  RemoteSupport: "RemoteSupport",
}

/**
 * Defines the level of remote support access granted.
 */
union RemoteSupportAccessLevel {
  string,

  /**
   * No remote support access is granted.
   */
  None: "None",

  /**
   * Access is limited to diagnostics information only.
   */
  Diagnostics: "Diagnostics",

  /**
   * Access includes diagnostics information and the ability to perform repairs.
   */
  DiagnosticsAndRepair: "DiagnosticsAndRepair",
}

/**
 * Arc extension installation state.
 */
union ArcExtensionState {
  string,

  /**
   * Arc extension state is not specified.
   */
  NotSpecified: "NotSpecified",

  /**
   * Arc extension state is Succeeded.
   */
  Succeeded: "Succeeded",

  /**
   * Arc extension state is Failed.
   */
  Failed: "Failed",

  /**
   * Arc extension state is Canceled.
   */
  Canceled: "Canceled",

  /**
   * Arc extension state is Accepted when extension installation triggered.
   */
  Accepted: "Accepted",

  /**
   * Arc extension is in Creating State.
   */
  Creating: "Creating",

  /**
   * Arc extension is in Updating State.
   */
  Updating: "Updating",

  /**
   * Arc extension is in Moving State.
   */
  Moving: "Moving",

  /**
   * Arc extension is in Deleting State.
   */
  Deleting: "Deleting",

  /**
   * Arc extension is in Deleted State.
   */
  Deleted: "Deleted",
}

/**
 * Describes the RDMA capability of the network adapter.
 */
union RdmaCapability {
  string,

  /**
   * Network Adapter on the device is RDMA Capable
   */
  Enabled: "Enabled",

  /**
   * Network Adapter on the device is RDMA Capable
   */
  Disabled: "Disabled",
}

/**
 * The edge device state.
 */
union DeviceState {
  string,

  /**
   * The edge device state is not specified.
   */
  NotSpecified: "NotSpecified",

  /**
   * The edge device state is in connected state.
   */
  Connected: "Connected",

  /**
   * The edge device state is in disconnected state.
   */
  Disconnected: "Disconnected",

  /**
   * The edge device state is in repairing state.
   */
  Repairing: "Repairing",

  /**
   * The edge device state is in draining state.
   */
  Draining: "Draining",

  /**
   * The edge device state is in maintenance state.
   */
  InMaintenance: "InMaintenance",

  /**
   * The edge device state is in resuming state.
   */
  Resuming: "Resuming",

  /**
   * The edge device state is in processing state.
   */
  Processing: "Processing",
}

/**
 * Common Job Types supported.
 */
union EdgeDeviceJobType {
  string,

  /**
   * Job to collect logs from the device.
   */
  CollectLog: "CollectLog",

  /**
   * Job to provide remote support to the device.
   */
  RemoteSupport: "RemoteSupport",
}

/**
 * Edge solution type.
 */
union EdgeSolutionType {
  string,

  /**
   * Edge solution for Windows based edge devices.
   */
  WindowsServer: "WindowsServer",
}

/**
 * Lifecycle status of an Edge Machine.
 */
@added(Versions.v2026_10_01)
union EdgeMachineLifecycleStatus {
  string,

  /** Machine is being created. */
  Creating: "Creating",

  /** Machine is awaiting connection. */
  AwaitingConnection: "AwaitingConnection",

  /** Machine is being provisioned. */
  Provisioning: "Provisioning",

  /** Machine is ready for OS installation. */
  ReadyForOs: "ReadyForOs",

  /** Machine is installing the OS. */
  InstallingOs: "InstallingOs",

  /** Machine has been provisioned. */
  Provisioned: "Provisioned",

  /** Machine OS is being updated. */
  UpdatingOs: "UpdatingOs",

  /** Machine OS is being reset. */
  ResettingOs: "ResettingOs",

  /** Machine is being deleted. */
  Deleting: "Deleting",

  /** Machine is in a failed state. */
  Failed: "Failed",
}

/**
 * Status of an operation. Maps to Steps.Status / SubSteps.Status.
 */
@added(Versions.v2026_10_01)
union LifecycleOperationStatus {
  string,

  /** Operation has not started. */
  NotStarted: "NotStarted",

  /** Operation is in progress. */
  InProgress: "InProgress",

  /** Operation has completed successfully. */
  Completed: "Completed",

  /** Operation was skipped. */
  @added(Versions.v2027_01_01)
  Skipped: "Skipped",

  /** Operation has failed. */
  Failed: "Failed",
}

/**
 * List of ArcSetting proxy resources for the HCI cluster.
 */
model ArcSettingList is Azure.Core.Page<ArcSetting>;

/**
 * ArcSetting properties.
 */
model ArcSettingProperties {
  /**
   * Provisioning state of the ArcSetting proxy resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * The resource group that hosts the Arc agents, ie. Hybrid Compute Machine resources.
   */
  arcInstanceResourceGroup?: string;

  /**
   * App id of arc AAD identity.
   */
  arcApplicationClientId?: string;

  /**
   * Tenant id of arc AAD identity.
   */
  arcApplicationTenantId?: string;

  /**
   * Object id of arc AAD service principal.
   */
  arcServicePrincipalObjectId?: string;

  /**
   * Object id of arc AAD identity.
   */
  arcApplicationObjectId?: string;

  /**
   * Aggregate state of Arc agent across the nodes in this HCI cluster.
   */
  @visibility(Lifecycle.Read)
  aggregateState?: ArcSettingAggregateState;

  /**
   * State of Arc agent in each of the nodes.
   */
  @visibility(Lifecycle.Read)
  perNodeDetails?: PerNodeState[];

  /**
   * contains connectivity related configuration for ARC resources
   */
  connectivityProperties?: ArcConnectivityProperties;

  /**
   * Properties for each of the default extensions category
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["category"])
  defaultExtensions?: DefaultExtensionDetails[];
}

/**
 * Status of Arc agent for a particular node in HCI Cluster.
 */
model PerNodeState {
  /**
   * Name of the Node in HCI Cluster
   */
  @visibility(Lifecycle.Read)
  name?: string;

  /**
   * Fully qualified resource ID for the Arc agent of this node.
   */
  @visibility(Lifecycle.Read)
  arcInstance?: string;

  /**
   * The service principal id of the arc for server node
   */
  @visibility(Lifecycle.Read)
  arcNodeServicePrincipalObjectId?: string;

  /**
   * State of the Arc agent in this node. Indicates the current lifecycle status of the agent, such as whether it's being provisioned, connected, updated, or has encountered an error.
   */
  @visibility(Lifecycle.Read)
  state?: NodeArcState;
}

/**
 * Properties for a particular default extension category.
 */
model DefaultExtensionDetails {
  /**
   * Default extension category
   */
  @visibility(Lifecycle.Read)
  category?: string;

  /**
   * Consent time for extension category
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  consentTime?: utcDateTime;
}

/**
 * ArcSetting details to update.
 */
model ArcSettingsPatch {
  /**
   * Resource tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  tags?: Record<string>;

  /**
   * ArcSettings properties.
   */
  properties?: ArcSettingsPatchProperties;
}

/**
 * ArcSettings properties.
 */
model ArcSettingsPatchProperties {
  /**
   * contains connectivity related configuration for ARC resources
   */
  connectivityProperties?: ArcConnectivityProperties;
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model PasswordCredential {
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  secretText?: string;
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  keyId?: string;

  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  startDateTime?: utcDateTime;

  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  endDateTime?: utcDateTime;
}

/**
 * ArcIdentity details.
 */
model ArcIdentityResponse {
  /**
   * ArcIdentity properties.
   */
  @visibility(Lifecycle.Read)
  properties?: ArcIdentityResponseProperties;
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model ArcIdentityResponseProperties {
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  arcApplicationClientId?: string;
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  arcApplicationTenantId?: string;
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  arcServicePrincipalObjectId?: string;
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  arcApplicationObjectId?: string;
}

/**
 * Request for reconciling Arc Settings.
 */
model ReconcileArcSettingsRequest {
  /**
   * List of Arc Nodes in the cluster
   */
  properties?: ReconcileArcSettingsRequestProperties;
}

/**
 * List of Arc Nodes in the cluster
 */
model ReconcileArcSettingsRequestProperties {
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  clusterNodes?: string[];
}

/**
 * List of clusters.
 */
model ClusterList is Azure.Core.Page<Cluster>;

/** Management cluster type. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ManagementClusterType {
  string,

  /** ALDO management cluster type. */
  ALDO: "ALDO",

  /** ALDOMC management cluster type. */
  ALDOMC: "ALDOMC",
}

/**
 * Cluster properties.
 */
model ClusterProperties {
  /**
   * Provisioning state. Indicates the current lifecycle status of the resource, including creation, update, deletion, connectivity, and error states.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Status of the cluster agent. Indicates the current connectivity, validation, and deployment state of the agent within the cluster.
   */
  @visibility(Lifecycle.Read)
  status?: Status;

  /**
   * Overall connectivity status for the cluster resource. Indicates whether the cluster is connected to Azure, partially connected, or has not recently communicated.
   */
  @visibility(Lifecycle.Read)
  connectivityStatus?: ConnectivityStatus;

  /**
   * Unique, immutable resource id.
   */
  @visibility(Lifecycle.Read)
  cloudId?: string;

  /**
   * The ring to which this cluster belongs to.
   */
  @visibility(Lifecycle.Read)
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  ring?: string;

  /**
   * Endpoint configured for management from the Azure portal.
   */
  cloudManagementEndpoint?: string;

  /**
   * App id of cluster AAD identity.
   */
  aadClientId?: string;

  /**
   * Tenant id of cluster AAD identity.
   */
  aadTenantId?: string;

  /**
   * Object id of cluster AAD identity.
   */
  aadApplicationObjectId?: string;

  /**
   * Id of cluster identity service principal.
   */
  aadServicePrincipalObjectId?: string;

  /**
   * Software Assurance properties of the cluster.
   */
  softwareAssuranceProperties?: SoftwareAssuranceProperties;

  /**
   * Is Management Cluster, when true indicates that the cluster is used for managing other clusters
   */
  @visibility(Lifecycle.Read)
  isManagementCluster?: boolean;

  /** Management cluster type. */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  @visibility(Lifecycle.Read)
  managementClusterType?: ManagementClusterType;

  /**
   * Log Collection properties of the cluster.
   */
  logCollectionProperties?: LogCollectionProperties;

  /**
   * RemoteSupport properties of the cluster.
   */
  remoteSupportProperties?: RemoteSupportProperties;

  /**
   * Desired properties of the cluster.
   */
  desiredProperties?: ClusterDesiredProperties;

  /**
   * Properties reported by cluster agent.
   */
  @visibility(Lifecycle.Read)
  reportedProperties?: ClusterReportedProperties;

  /**
   * Attestation configurations for isolated VM (e.g. TVM, CVM) of the cluster.
   */
  @visibility(Lifecycle.Read)
  isolatedVmAttestationConfiguration?: IsolatedVmAttestationConfiguration;

  /**
   * Number of days remaining in the trial period.
   */
  @visibility(Lifecycle.Read)
  trialDaysRemaining?: float32;

  /**
   * Type of billing applied to the resource.
   */
  @visibility(Lifecycle.Read)
  billingModel?: string;

  /**
   * Billing properties of the cluster, including upcoming billing model details.
   */
  @added(Versions.v2026_04_30)
  @visibility(Lifecycle.Read)
  billingProperties?: ClusterBillingProperties;

  /**
   * First cluster sync timestamp.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  registrationTimestamp?: utcDateTime;

  /**
   * Most recent cluster sync timestamp.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastSyncTimestamp?: utcDateTime;

  /**
   * Most recent billing meter timestamp.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastBillingTimestamp?: utcDateTime;

  /**
   * Region specific DataPath Endpoint of the cluster.
   */
  @visibility(Lifecycle.Read)
  serviceEndpoint?: string;

  /**
   * Object id of RP Service Principal
   */
  @visibility(Lifecycle.Read)
  resourceProviderObjectId?: string;

  /**
   * List of secret locations.
   */
  @identifiers(#[])
  secretsLocations?: SecretsLocationDetails[];

  /**
   * Supported Storage Type for HCI Cluster
   */
  @visibility(Lifecycle.Read)
  clusterPattern?: ClusterPattern;

  /**
   * Represents the Confidential Virtual Machine (CVM) support intent and current status for the cluster resource.
   */
  @added(Versions.v2027_01_01)
  @visibility(Lifecycle.Read)
  confidentialVmProperties?: ConfidentialVmProperties;

  /**
   * Software Defined Networking Properties of the cluster
   */
  @added(Versions.v2026_10_01)
  @visibility(Lifecycle.Read)
  sdnProperties?: ClusterSdnProperties;

  /**
   * Azure Arc Gateway properties of the cluster.
   */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  @visibility(Lifecycle.Read)
  arcGatewayProperties?: ArcGatewayProperties;

  /**
   * Local Availability Zone information for HCI cluster
   */
  @identifiers(#["localAvailabilityZoneName"])
  localAvailabilityZones?: LocalAvailabilityZones[];

  /**
   * Identity Provider for the cluster
   */
  @visibility(Lifecycle.Read)
  identityProvider?: IdentityProvider = IdentityProvider.ActiveDirectory;

  /**
   * Storage type of the cluster. Indicates whether the cluster uses S2D, SAN, or a combination.
   */
  @added(Versions.v2026_04_30)
  @visibility(Lifecycle.Read)
  storageType?: StorageType;

  /**
   * Indicates this cluster uses a managed identity (MSI / passwordless) cloud witness rather than a storage account access key.
   */
  @added(Versions.v2027_01_01)
  @visibility(Lifecycle.Read)
  useManagedIdentityForWitness?: boolean;

  /**
   * Indicates whether to deploy AKS enabled by Azure Arc for the cluster. After an EnableAksArcDeployment job succeeds, this reflects the deployment intent acknowledged by the device, not whether AKS Arc is installed.
   */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  @visibility(Lifecycle.Read)
  deployAksArc?: boolean;
}

/**
 * Azure Arc Gateway properties of the cluster.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ArcGatewayProperties {
  /**
   * Status of the Azure Arc Gateway on the cluster.
   */
  @visibility(Lifecycle.Read)
  arcGatewayStatus?: ArcGatewayStatus = ArcGatewayStatus.Disabled;
}

/**
 * Software Assurance properties of the cluster.
 */
model SoftwareAssuranceProperties {
  /**
   * Status of the Software Assurance for the cluster.
   */
  @visibility(Lifecycle.Read)
  softwareAssuranceStatus?: SoftwareAssuranceStatus;

  /**
   * Customer Intent for Software Assurance Benefit.
   */
  softwareAssuranceIntent?: SoftwareAssuranceIntent;

  /**
   * TimeStamp denoting the latest SA benefit applicability is validated.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastUpdated?: utcDateTime;
}

/**
 * Log Collection properties of the cluster.
 */
model LogCollectionProperties {
  /**
   * From DateTimeStamp from when logs need to be connected
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  fromDate?: utcDateTime;

  /**
   * To DateTimeStamp till when logs need to be connected
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  toDate?: utcDateTime;

  /**
   * Recent DateTimeStamp where logs are successfully generated
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastLogGenerated?: utcDateTime;

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  logCollectionSessionDetails?: LogCollectionSession[];
}

/**
 * Log Collection Session details of the cluster.
 */
model LogCollectionSession {
  /**
   * Start Time of the logs when it was collected
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  logStartTime?: utcDateTime;

  /**
   * End Time of the logs when it was collected
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  logEndTime?: utcDateTime;

  /**
   * Duration of logs collected
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  timeCollected?: utcDateTime;

  /**
   * Size of the logs collected
   */
  @visibility(Lifecycle.Read)
  logSize?: int64;

  /**
   * LogCollection status
   */
  @visibility(Lifecycle.Read)
  logCollectionStatus?: LogCollectionStatus;

  /**
   * CorrelationId of the log collection
   */
  @visibility(Lifecycle.Read)
  correlationId?: string;

  /**
   * Specifies the type of log collection job. Determines whether the logs are collected immediately on demand or as part of a scheduled operation.
   */
  @visibility(Lifecycle.Read)
  logCollectionJobType?: LogCollectionJobType;

  /**
   * End Time of the logs when it was collected
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  endTimeCollected?: utcDateTime;

  /**
   * Log Collection Error details of the cluster.
   */
  @visibility(Lifecycle.Read)
  logCollectionError?: LogCollectionError;
}

/**
 * Log Collection Error details of the cluster.
 */
model LogCollectionError {
  /**
   * Error Code of the log collection
   */
  @visibility(Lifecycle.Read)
  errorCode?: string;

  /**
   * Error Message of the log collection
   */
  @visibility(Lifecycle.Read)
  errorMessage?: string;
}

/**
 * Remote Support properties of the cluster.
 */
model RemoteSupportProperties {
  /**
   * Remote Support Access Level
   */
  @visibility(Lifecycle.Read)
  accessLevel?: AccessLevel;

  /**
   * Expiration DateTimeStamp when Remote Support Access will be expired
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  expirationTimeStamp?: utcDateTime;

  /**
   * Remote Support Type for cluster
   */
  @visibility(Lifecycle.Read)
  remoteSupportType?: RemoteSupportType;

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  remoteSupportNodeSettings?: RemoteSupportNodeSettings[];

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  remoteSupportSessionDetails?: PerNodeRemoteSupportSession[];

  /**
   * Remote Support Provisioning State
   */
  @added(Versions.v2026_04_30)
  @visibility(Lifecycle.Read)
  remoteSupportProvisioningState?: RemoteSupportProvisioningState;
}

/**
 * Remote Support Node Settings of the cluster.
 */
model RemoteSupportNodeSettings {
  /**
   * Arc ResourceId of the Node
   */
  @visibility(Lifecycle.Read)
  arcResourceId?: string;

  /**
   * Remote Support Access Connection State on the Node
   */
  @visibility(Lifecycle.Read)
  state?: string;

  /**
   * Remote Support Enablement Request Created TimeStamp on the Node
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  createdAt?: utcDateTime;

  /**
   * Remote Support Enablement Request Updated TimeStamp on the Node
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  updatedAt?: utcDateTime;

  /**
   * Remote Support Access Connection Status on the Node
   */
  @visibility(Lifecycle.Read)
  connectionStatus?: string;

  /**
   * Remote Support Access Connection Error Message on the Node
   */
  @visibility(Lifecycle.Read)
  connectionErrorMessage?: string;

  /**
   * Remote Support Transcript location on the node
   */
  @visibility(Lifecycle.Read)
  transcriptLocation?: string;
}

/**
 * Remote Support Node Session Details on the Node.
 */
model PerNodeRemoteSupportSession {
  /**
   * Remote Support Session StartTime on the Node
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  sessionStartTime?: utcDateTime;

  /**
   * Remote Support Session EndTime on the Node
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  sessionEndTime?: utcDateTime;

  /**
   * Name of the node
   */
  @visibility(Lifecycle.Read)
  nodeName?: string;

  /**
   * Duration of Remote Support Enablement
   */
  @visibility(Lifecycle.Read)
  duration?: int64;

  /**
   * Remote Support Access Level
   */
  @visibility(Lifecycle.Read)
  accessLevel?: AccessLevel;

  /**
   * The location where the session transcript is stored.
   */
  @added(Versions.v2026_04_30)
  @visibility(Lifecycle.Read)
  transcriptLocation?: string;
}

/**
 * Desired properties of the cluster.
 */
model ClusterDesiredProperties {
  /**
   * Desired state of Windows Server Subscription.
   */
  windowsServerSubscription?: WindowsServerSubscription;

  /**
   * Desired level of diagnostic data emitted by the cluster.
   */
  diagnosticLevel?: DiagnosticLevel;
}

/**
 * Properties reported by cluster agent.
 */
model ClusterReportedProperties {
  /**
   * Name of the on-prem cluster connected to this resource.
   */
  @visibility(Lifecycle.Read)
  clusterName?: string;

  /**
   * Unique id generated by the on-prem cluster.
   */
  @visibility(Lifecycle.Read)
  clusterId?: string;

  /**
   * Version of the cluster software.
   */
  @visibility(Lifecycle.Read)
  clusterVersion?: string;

  /**
   * List of nodes reported by the cluster.
   */
  @visibility(Lifecycle.Read)
  nodes?: ClusterNode[];

  /**
   * Last time the cluster reported the data.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastUpdated?: utcDateTime;

  /**
   * Specifies the expiration timestamp of the cluster's Managed Service Identity (MSI). The value is expressed in Coordinated Universal Time (UTC).
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  msiExpirationTimeStamp?: utcDateTime;

  /**
   * IMDS attestation status of the cluster.
   */
  @visibility(Lifecycle.Read)
  imdsAttestation?: ImdsAttestation;

  /**
   * Level of diagnostic data emitted by the cluster.
   */
  diagnosticLevel?: DiagnosticLevel;

  /**
   * Capabilities supported by the cluster.
   */
  @visibility(Lifecycle.Read)
  supportedCapabilities?: string[];

  /**
   * Specifies the type of hardware vendor for all nodes in the cluster. Indicates whether the nodes are provided by Microsoft or a third-party vendor.
   */
  @visibility(Lifecycle.Read)
  clusterType?: ClusterNodeType;

  /**
   * The manufacturer of all the nodes of the cluster.
   */
  @visibility(Lifecycle.Read)
  manufacturer?: string;

  /**
   * OEM activation status of the cluster.
   */
  @visibility(Lifecycle.Read)
  oemActivation?: OemActivation;

  /**
   * Hardware class of the cluster.
   */
  @visibility(Lifecycle.Read)
  hardwareClass?: HardwareClass = HardwareClass.Medium;

  /**
   * Number of local availability zones configured in the cluster.
   */
  @added(Versions.v2027_01_01)
  @visibility(Lifecycle.Read)
  localAvailabilityZoneCount?: int32;
}

/**
 * Cluster node details.
 */
model ClusterNode {
  /**
   * Name of the cluster node.
   */
  @visibility(Lifecycle.Read)
  name?: string;

  /**
   * Id of the node in the cluster.
   */
  @visibility(Lifecycle.Read)
  id?: float32;

  /**
   * State of Windows Server Subscription.
   */
  @visibility(Lifecycle.Read)
  windowsServerSubscription?: WindowsServerSubscription;

  /**
   * Type of the cluster node hardware.
   */
  @visibility(Lifecycle.Read)
  nodeType?: ClusterNodeType;

  /**
   * Edge Hardware Center Resource Id
   */
  @visibility(Lifecycle.Read)
  ehcResourceId?: string;

  /**
   * Manufacturer of the cluster node hardware.
   */
  @visibility(Lifecycle.Read)
  manufacturer?: string;

  /**
   * Model name of the cluster node hardware.
   */
  @visibility(Lifecycle.Read)
  `model`?: string;

  /**
   * Operating system running on the cluster node.
   */
  @visibility(Lifecycle.Read)
  osName?: string;

  /**
   * Version of the operating system running on the cluster node.
   */
  @visibility(Lifecycle.Read)
  osVersion?: string;

  /**
   * Display version of the operating system running on the cluster node.
   */
  @visibility(Lifecycle.Read)
  osDisplayVersion?: string;

  /**
   * Immutable id of the cluster node.
   */
  @visibility(Lifecycle.Read)
  serialNumber?: string;

  /**
   * Number of physical cores on the cluster node.
   */
  @visibility(Lifecycle.Read)
  coreCount?: float32;

  /**
   * Total available memory on the cluster node (in GiB).
   */
  @visibility(Lifecycle.Read)
  memoryInGiB?: float32;

  /**
   * Most recent licensing timestamp.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastLicensingTimestamp?: utcDateTime;

  /**
   * OEM activation status of the node.
   */
  @visibility(Lifecycle.Read)
  oemActivation?: OemActivation;

  /**
   * Failover cluster membership state of the node, as most recently reported by the cluster agent. This reflects the last reported state and is not a live health probe. The value is `Unknown` when the cluster agent does not report a state or reports an unrecognized state.
   */
  @added(Versions.v2027_01_01)
  @visibility(Lifecycle.Read)
  nodeState?: ClusterNodeState;
}

/**
 * Attestation configurations for isolated VM (e.g. TVM, CVM) of the cluster.
 */
model IsolatedVmAttestationConfiguration {
  /**
   * Fully qualified Azure resource id of the Microsoft Azure attestation resource associated with this cluster.
   */
  @visibility(Lifecycle.Read)
  attestationResourceId?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Attestation/attestationProviders";
      scopes: ["Tenant"];
    }
  ]>;

  /**
   * Region specific endpoint for relying party service.
   */
  @visibility(Lifecycle.Read)
  relyingPartyServiceEndpoint?: string;

  /**
   * Region specific endpoint for Microsoft Azure Attestation service for the cluster
   */
  @visibility(Lifecycle.Read)
  attestationServiceEndpoint?: string;
}

/**
 * Secrets location details
 */
model SecretsLocationDetails {
  /**
   * Type of secrets to store
   */
  secretsType: SecretsType;

  /**
   * secrets location
   */
  secretsLocation: string;
}

/**
 * Local Availability Zone information for HCI cluster
 */
model LocalAvailabilityZones {
  /**
   * Local Availability Zone name for HCI cluster
   */
  localAvailabilityZoneName?: string;

  /**
   * Nodes belonging to a particular zone
   */
  nodes?: string[];
}

/**
 * Cluster details to update.
 */
model ClusterPatch {
  /**
   * Resource tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  tags?: Record<string>;

  /**
   * Identity of Cluster resource
   */
  identity?: Azure.ResourceManager.CommonTypes.ManagedServiceIdentity;

  /**
   * Cluster properties.
   */
  properties?: ClusterPatchProperties;
}

/**
 * Cluster properties.
 */
model ClusterPatchProperties {
  /**
   * Endpoint configured for management from the Azure portal
   */
  cloudManagementEndpoint?: string;

  /**
   * App id of cluster AAD identity.
   */
  aadClientId?: string;

  /**
   * Tenant id of cluster AAD identity.
   */
  aadTenantId?: string;

  /**
   * Desired properties of the cluster.
   */
  desiredProperties?: ClusterDesiredProperties;
}

/**
 * Billing properties of the cluster.
 */
@added(Versions.v2026_04_30)
model ClusterBillingProperties {
  /**
   * The next billing model to be applied to the cluster.
   */
  nextBillingModel?: NextBillingModel;
}

/**
 * Details of the next billing model for the cluster.
 */
@added(Versions.v2026_04_30)
model NextBillingModel {
  /** Type of billing model. */
  billingModel?: string;

  /** Capabilities enabled under this billing model. */
  capabilitiesEnabled?: string[];

  /** Number of days remaining in the trial period. */
  trialDaysRemaining?: float32;
}

/**
 * Update secrets locations change  Request.
 */
model SecretsLocationsChangeRequest {
  /**
   * List of secret locations
   */
  @identifiers(#[])
  properties?: SecretsLocationDetails[];
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model UploadCertificateRequest {
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  properties?: RawCertificateData;
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model RawCertificateData {
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  certificates?: string[];
}

/**
 * Cluster Identity details.
 */
model ClusterIdentityResponse {
  /**
   * Cluster identity properties.
   */
  @visibility(Lifecycle.Read)
  properties?: ClusterIdentityResponseProperties;
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model ClusterIdentityResponseProperties {
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  aadClientId?: string;
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  aadTenantId?: string;
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  aadServicePrincipalObjectId?: string;
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  aadApplicationObjectId?: string;
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model SoftwareAssuranceChangeRequest {
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  properties?: SoftwareAssuranceChangeRequestProperties;
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model SoftwareAssuranceChangeRequestProperties {
  /**
   * Customer Intent for Software Assurance Benefit. This indicates whether the customer wishes to opt in or out of the Software Assurance program, which provides licensing and support benefits.
   */
  softwareAssuranceIntent?: SoftwareAssuranceIntent;
}

/**
 * Request body for the change-ring action on a cluster.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ChangeRingRequest {
  /** Properties of the change-ring request. */
  properties: ChangeRingRequestProperties;
}

/**
 * Properties for the change-ring request.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ChangeRingRequestProperties {
  /**
   * The target ring for the cluster.
   */
  targetRing: string;
}

/**
 * Log Collection Request
 */
model LogCollectionRequest {
  /**
   * Properties for Log Collection Request
   */
  properties?: LogCollectionRequestProperties;
}

/**
 * Properties for Log Collection Request
 */
model LogCollectionRequestProperties {
  /**
   * From DateTimeStamp from when logs need to be connected
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  fromDate: utcDateTime;

  /**
   * To DateTimeStamp till when logs need to be connected
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  toDate: utcDateTime;
}

/**
 * Remote Support Request
 */
model RemoteSupportRequest {
  /**
   * Properties for Remote Support Request
   */
  properties?: RemoteSupportRequestProperties;
}

/**
 * Properties for Remote Support Request
 */
model RemoteSupportRequestProperties {
  /**
   * Remote Support Access Level
   */
  @visibility(Lifecycle.Read)
  accessLevel?: AccessLevel;

  /**
   * Expiration DateTimeStamp when Remote Support Access will be expired
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  expirationTimeStamp?: utcDateTime;

  /**
   * Remote Support Type for cluster
   */
  remoteSupportType?: RemoteSupportType;
}

/**
 * DeploymentSetting properties
 */
model DeploymentSettingsProperties {
  /**
   * DeploymentSetting provisioning state
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Azure resource ids of Arc machines to be part of cluster.
   */
  arcNodeResourceIds: string[];

  /**
   * The deployment mode for cluster deployment.
   */
  deploymentMode: DeploymentMode;

  /**
   * The intended operation for a cluster.
   */
  operationType?: OperationType = OperationType.ClusterProvisioning;

  /**
   * Scale units will contains list of deployment data
   */
  deploymentConfiguration: DeploymentConfiguration;

  /**
   * Deployment Status reported from cluster.
   */
  @visibility(Lifecycle.Read)
  reportedProperties?: EceReportedProperties;
}

/**
 * Deployment Configuration
 */
model DeploymentConfiguration {
  /**
   * deployment template version
   */
  version?: string;

  /**
   * Scale units will contains list of deployment data
   */
  @identifiers(#[])
  scaleUnits: ScaleUnits[];
}

/**
 * Scale units will contains list of deployment data
 */
#suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@OpenAPI.externalDocs(
  "https://learn.microsoft.com/en-us/azure-stack/hci/deploy/deployment-tool-existing-file",
  "Deploy Azure Stack HCI using an existing configuration file"
)
model ScaleUnits {
  /**
   * Deployment Data to deploy AzureStackHCI Cluster.
   */
  deploymentData: DeploymentData;

  /**
   * Solution builder extension (SBE) partner properties
   */
  sbePartnerInfo?: SbePartnerInfo;
}

/**
 * The Deployment data of AzureStackHCI Cluster.
 */
model DeploymentData {
  /**
   * SecuritySettings to deploy AzureStackHCI Cluster.
   */
  securitySettings?: DeploymentSecuritySettings;

  /**
   * Observability config to deploy AzureStackHCI Cluster.
   */
  observability?: Observability;

  /**
   * Observability config to deploy AzureStackHCI Cluster.
   */
  cluster?: DeploymentCluster;

  /**
   * Identity Provider for the cluster
   */
  identityProvider?: IdentityProvider;

  /**
   * Storage config to deploy AzureStackHCI Cluster.
   */
  storage?: Storage;

  /**
   * naming prefix to deploy cluster.
   */
  @pattern("^[a-zA-Z0-9-]{1,8}$")
  namingPrefix?: string;

  /**
   * FQDN to deploy cluster
   */
  domainFqdn?: string;

  /**
   * InfrastructureNetwork config to deploy AzureStackHCI Cluster.
   */
  @identifiers(#[])
  infrastructureNetwork?: InfrastructureNetwork[];

  /**
   * list of physical nodes config to deploy AzureStackHCI Cluster.
   */
  @identifiers(#["name"])
  physicalNodes?: PhysicalNodes[];

  /**
   * HostNetwork config to deploy AzureStackHCI Cluster.
   */
  hostNetwork?: DeploymentSettingHostNetwork;

  /**
   * SDN Integration config to deploy AzureStackHCI Cluster.
   */
  sdnIntegration?: SdnIntegration;

  /**
   * Is Management Cluster, when true indicates that the cluster is used for managing other clusters
   */
  isManagementCluster?: boolean;

  /** Management cluster type. */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  managementClusterType?: ManagementClusterType;

  /**
   * The path to the Active Directory Organizational Unit container object prepared for the deployment.
   */
  adouPath?: string;

  /**
   * Azure key vault endpoint. This property is deprecated from 2023-12-01-preview. Please use secrets property instead.
   */
  secretsLocation?: string;

  /**
   * secrets used for cloud deployment.
   */
  @identifiers(#["secretName"])
  secrets?: EceDeploymentSecrets[];

  /**
   * OptionalServices config to deploy AzureStackHCI Cluster.
   */
  optionalServices?: OptionalServices;

  /**
   * Local Availability Zone information for HCI cluster
   */
  @identifiers(#["localAvailabilityZoneName"])
  localAvailabilityZones?: LocalAvailabilityZones[];

  /**
   * Assembly Package details for Validated Solution Recipe for AzureStackHCI Cluster
   */
  assemblyInfo?: AssemblyInfo;
}

/**
 * The SecuritySettings of AzureStackHCI Cluster.
 */
model DeploymentSecuritySettings {
  /**
   * By default, Hypervisor-protected Code Integrity is enabled on your Azure HCI cluster.
   */
  hvciProtection?: boolean = true;

  /**
   * By default, Secure Boot is enabled on your Azure HCI cluster. This setting is hardware dependent.
   */
  drtmProtection?: boolean = true;

  /**
   * When set to true, the security baseline is re-applied regularly.
   */
  driftControlEnforced?: boolean = true;

  /**
   * When set to true, Credential Guard is enabled.
   */
  credentialGuardEnforced?: boolean = false;

  /**
   * When set to true, the SMB default instance requires sign in for the client and server services.
   */
  smbSigningEnforced?: boolean = true;

  /**
   * When set to true, cluster east-west traffic is encrypted.
   */
  smbClusterEncryption?: boolean = false;

  /**
   * When set to true, all the side channel mitigations are enabled
   */
  sideChannelMitigationEnforced?: boolean = true;

  /**
   * When set to true, BitLocker XTS_AES 256-bit encryption is enabled for all data-at-rest on the OS volume of your Azure Stack HCI cluster. This setting is TPM-hardware dependent.
   */
  bitlockerBootVolume?: boolean = true;

  /**
   * When set to true, BitLocker XTS-AES 256-bit encryption is enabled for all data-at-rest on your Azure Stack HCI cluster shared volumes.
   */
  bitlockerDataVolumes?: boolean = true;

  /**
   * WDAC is enabled by default and limits the applications and the code that you can run on your Azure Stack HCI cluster.
   */
  wdacEnforced?: boolean = true;
}

/**
 * The Observability of AzureStackHCI Cluster.
 */
model Observability {
  /**
   * Enables telemetry data to be sent to Microsoft
   */
  streamingDataClient?: boolean = true;

  /**
   * Location of your cluster. The log and diagnostic data is sent to the appropriate diagnostics servers depending upon where your cluster resides. Setting this to false results in all data sent to Microsoft to be stored outside of the EU.
   */
  euLocation?: boolean = false;

  /**
   * When set to true, collects log data to facilitate quicker issue resolution.
   */
  episodicDataUpload?: boolean = true;
}

/**
 * AzureStackHCI Cluster deployment properties.
 */
model DeploymentCluster {
  /**
   * The cluster name provided when preparing Active Directory.
   */
  name?: string;

  /**
   * Use a cloud witness if you have internet access and if you use an Azure Storage account to provide a vote on cluster quorum. A cloud witness uses Azure Blob Storage to read or write a blob file and then uses it to arbitrate in split-brain resolution. Only allowed values are 'Cloud', 'FileShare'.
   */
  witnessType?: string;

  /**
   * Specify the fileshare path for the local witness for your Azure Stack HCI cluster.
   */
  witnessPath?: string;

  /**
   * Specify the Azure Storage account name for cloud witness for your Azure Stack HCI cluster.
   */
  cloudAccountName?: string;

  /**
   * For Azure blob service endpoint type, select either Default or Custom domain. If you selected **Custom domain, enter the domain for the blob service in this format core.windows.net.
   */
  azureServiceEndpoint?: string;

  /**
   * Hardware class of the cluster.
   */
  @visibility(Lifecycle.Read)
  hardwareClass?: HardwareClass = HardwareClass.Medium;

  /**
   * Cluster Pattern supported.
   */
  clusterPattern?: ClusterPattern;

  /**
   * Witness volume LUN ID (e.g. PURE1234567890ABCDEF). Required when witnessType is ClusterWitnessDisk. Minimum LUN size is 1 GB.
   */
  @added(Versions.v2027_01_01)
  witnessLunId?: string;

  /**
   * Indicates the cluster's cloud witness authenticates using each node's managed identity (MSI) instead of a storage account access key. Set by the resource provider from the Validated Solution Recipe; read by the device to configure the witness in identity (passwordless) mode.
   */
  @added(Versions.v2027_01_01)
  useManagedIdentityForWitness?: boolean;
}

/**
 * Storage type supported for HCI Cluster.
 */
@added(Versions.v2026_04_30)
union StorageType {
  string,

  /** Storage Spaces Direct (S2D) storage type. */
  S2D: "S2D",

  /** Storage Area Network (SAN) storage type. */
  SAN: "SAN",

  /** Combined SAN and Storage Spaces Direct (SANS2D) storage type. */
  SANS2D: "SANS2D",
}

/**
 * Volume provisioning type for S2D storage.
 */
@added(Versions.v2026_04_30)
union VolumeType {
  string,

  /** Fixed provisioning type. */
  Fixed: "Fixed",

  /** Thin provisioned provisioning type. */
  ThinProvisioned: "ThinProvisioned",
}

/**
 * Overprovisioning ratio for S2D storage.
 */
@added(Versions.v2026_04_30)
union OverprovisioningRatio {
  string,

  /** No overprovisioning. */
  Zero: "0",

  /** Overprovisioning ratio of 1. */
  One: "1",

  /** Overprovisioning ratio of 2. */
  Two: "2",
}

/**
 * The S2D (Storage Spaces Direct) configuration for AzureStackHCI Cluster storage.
 */
@added(Versions.v2026_04_30)
model StorageS2dConfig {
  /**
   * Volume provisioning type. Allowed values are 'Fixed', 'ThinProvisioned'.
   */
  volumeType?: VolumeType;

  /**
   * Overprovisioning ratio for S2D storage. Allowed values are '0', '1', '2'.
   */
  overprovisioningRatio?: OverprovisioningRatio;
}

/**
 * The SAN (Storage Area Network) configuration for AzureStackHCI Cluster storage.
 */
@added(Versions.v2026_04_30)
model StorageSanConfig {
  /**
   * Infrastructure volume LUN ID (e.g. PURE1234567890ABCDEF).
   */
  infraVolLunId?: string;

  /**
   * Infrastructure performance LUN ID.
   */
  infraPerfLunId?: string;
}

/**
 * The Storage config of AzureStackHCI Cluster.
 */
model Storage {
  /**
   * By default, this mode is set to Express and your storage is configured as per best practices based on the number of nodes in the cluster. Allowed values are 'Express','InfraOnly', 'KeepStorage'
   */
  configurationMode?: string = "Express";

  /**
   * Storage type for the HCI Cluster. Allowed values are 'S2D', 'SAN', 'SANS2D'.
   */
  @added(Versions.v2026_04_30)
  storageType?: StorageType;

  /**
   * S2D (Storage Spaces Direct) configuration. Applicable when StorageType is 'S2D' or 'SANS2D'.
   */
  @added(Versions.v2026_04_30)
  s2d?: StorageS2dConfig;

  /**
   * SAN (Storage Area Network) configuration. Applicable when StorageType is 'SAN' or 'SANS2D'.
   */
  @added(Versions.v2026_04_30)
  san?: StorageSanConfig;
}

/**
 * The InfrastructureNetwork of a AzureStackHCI Cluster.
 */
model InfrastructureNetwork {
  /**
   * Subnet mask that matches the provided IP address space.
   */
  subnetMask?: string;

  /**
   * Default gateway that should be used for the provided IP address space.
   */
  gateway?: string;

  /**
   * Range of IP addresses from which addresses are allocated for nodes within a subnet.
   */
  @identifiers(#[])
  ipPools?: IpPools[];

  /**
   * Specifies how DNS servers are configured for the infrastructure network. Allowed values are 'UseDnsServer' to use the provided DNS servers, and 'UseForwarder' to use DNS forwarders.
   */
  dnsServerConfig?: DnsServerConfig = DnsServerConfig.UseDnsServer;

  /**
   * Details of the DNS Zones to be configured.
   */
  @identifiers(#["dnsZoneName"])
  dnsZones?: DnsZones[];

  /**
   * IPv4 address of the DNS servers in your environment.
   */
  dnsServers?: string[];

  /**
   * Allows customers to use DHCP for Hosts and Cluster IPs. If not declared, the deployment will default to static IPs. When true, GW and DNS servers are not required
   */
  useDhcp?: boolean;
}

/**
 * The dnsServers of a device.
 */
model IpPools {
  /**
   * Starting IP address for the management network. A minimum of six free, contiguous IPv4 addresses (excluding your host IPs) are needed for infrastructure services such as clustering.
   */
  startingAddress?: string;

  /**
   * Ending IP address for the management network. A minimum of six free, contiguous IPv4 addresses (excluding your host IPs) are needed for infrastructure services such as clustering.
   */
  endingAddress?: string;
}

/**
 * Details of the DNS Zones to be configured.
 */
model DnsZones {
  /**
   * Name of the DNS Zone to be configured.
   */
  dnsZoneName?: string;

  /**
   * Forwarder details of the DNS Zone to be configured.
   */
  dnsForwarder?: string[];
}

/**
 * The PhysicalNodes of a cluster.
 */
model PhysicalNodes {
  /**
   * NETBIOS name of each physical server on your Azure Stack HCI cluster.
   */
  name?: string;

  /**
   * The IPv4 address assigned to each physical server on your Azure Stack HCI cluster.
   */
  ipv4Address?: string;
}

/**
 * The HostNetwork of a cluster.
 */
model DeploymentSettingHostNetwork {
  /**
   * The network intents assigned to the network reference pattern used for the deployment. Each intent will define its own name, traffic type, adapter names, and overrides as recommended by your OEM.
   */
  @identifiers(#["name"])
  intents?: DeploymentSettingIntents[];

  /**
   * List of StorageNetworks config to deploy AzureStackHCI Cluster.
   */
  @identifiers(#["name"])
  storageNetworks?: DeploymentSettingStorageNetworks[];

  /**
   * SAN network configuration for the host network. Applicable when StorageType is 'SAN' or 'SANS2D'.
   */
  @added(Versions.v2026_04_30)
  sanNetworks?: SanNetworks;

  /**
   * Defines how the storage adapters between nodes are connected either switch or switch less..
   */
  storageConnectivitySwitchless?: boolean = false;

  /**
   * Optional parameter required only for 3 Nodes Switchless deployments. This allows users to specify IPs and Mask for Storage NICs when Network ATC is not assigning the IPs for storage automatically.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  enableStorageAutoIp?: boolean = false;
}

/**
 * The Intents of a cluster.
 */
model DeploymentSettingIntents {
  /**
   * Name of the network intent you wish to create.
   */
  name?: string;

  /**
   * List of network traffic types. Only allowed values are 'Compute', 'Storage', 'Management'.
   */
  trafficType?: string[];

  /**
   * Array of network interfaces used for the network intent.
   */
  adapter?: string[];

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  overrideVirtualSwitchConfiguration?: boolean = false;

  /**
   * Set virtualSwitch ConfigurationOverrides for cluster.
   */
  virtualSwitchConfigurationOverrides?: DeploymentSettingVirtualSwitchConfigurationOverrides;

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  overrideQosPolicy?: boolean = false;

  /**
   * Set QoS PolicyOverrides for cluster.
   */
  qosPolicyOverrides?: QosPolicyOverrides;

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  overrideAdapterProperty?: boolean = false;

  /**
   * Set Adapter PropertyOverrides for cluster.
   */
  adapterPropertyOverrides?: DeploymentSettingAdapterPropertyOverrides;
}

/**
 * The VirtualSwitchConfigurationOverrides of a cluster.
 */
model DeploymentSettingVirtualSwitchConfigurationOverrides {
  /**
   * Enable IoV for Virtual Switch
   */
  enableIov?: string;

  /**
   * Load Balancing Algorithm for Virtual Switch
   */
  loadBalancingAlgorithm?: string;
}

/**
 * The QoSPolicyOverrides of a cluster.
 */
model QosPolicyOverrides {
  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  priorityValue8021Action_Cluster?: string;

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  priorityValue8021Action_SMB?: string;

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  bandwidthPercentage_SMB?: string;
}

/**
 * The AdapterPropertyOverrides of a cluster.
 */
model DeploymentSettingAdapterPropertyOverrides {
  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  jumboPacket?: string;

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  networkDirect?: string;

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation. Expected values are 'iWARP', 'RoCEv2', 'RoCE'
   */
  networkDirectTechnology?: string;
}

/**
 * The StorageNetworks of a cluster.
 */
model DeploymentSettingStorageNetworks {
  /**
   * Name of the storage network.
   */
  name?: string;

  /**
   * Name of the storage network adapter.
   */
  networkAdapterName?: string;

  /**
   * ID specified for the VLAN storage network. This setting is applied to the network interfaces that route the storage and VM migration traffic.
   */
  vlanId?: string;

  /**
   * List of Storage adapter physical nodes config to deploy AzureStackHCI Cluster.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @identifiers(#["physicalNode"])
  storageAdapterIPInfo?: DeploymentSettingStorageAdapterIPInfo[];
}

/**
 * The StorageAdapter physical nodes of a cluster.
 */
model DeploymentSettingStorageAdapterIPInfo {
  /**
   * storage adapter physical node name.
   */
  physicalNode?: string;

  /**
   * The IPv4 address assigned to each storage adapter physical node on your Azure Stack HCI cluster.
   */
  ipv4Address?: string;

  /**
   * The SubnetMask address assigned to each storage adapter physical node on your Azure Stack HCI cluster.
   */
  subnetMask?: string;
}

/**
 * SAN network configuration for host network of AzureStackHCI Cluster.
 */
@added(Versions.v2026_04_30)
model SanNetworks {
  /**
   * Cluster (CSV/LiveMig) network configuration for SAN deployments.
   */
  clusterNetworkConfig?: SanClusterNetworkConfig;
}

/**
 * Cluster network configuration for SAN deployments (CSV/LiveMig traffic).
 */
@added(Versions.v2026_04_30)
model SanClusterNetworkConfig {
  /**
   * QoS and adapter overrides for the cluster network.
   */
  adapterProperties?: SanAdapterProperties;

  /**
   * Per-adapter IP configuration for the cluster network.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @identifiers(#["name"])
  adapterIPConfig?: SanAdapterIPConfig[];
}

/**
 * QoS and adapter property overrides for SAN cluster network traffic.
 */
@added(Versions.v2026_04_30)
model SanAdapterProperties {
  /**
   * 802.1p priority value for cluster traffic.
   */
  priorityValue8021ActionCluster?: int32;

  /**
   * 802.1p priority value for SMB traffic.
   */
  priorityValue8021ActionSmb?: int32;

  /**
   * SMB bandwidth percentage (1-97).
   */
  bandwidthPercentageSmb?: int32;

  /**
   * Jumbo frame size in bytes.
   */
  jumboPacket?: int32;
}

/**
 * Per-adapter IP configuration for SAN cluster network.
 */
@added(Versions.v2026_04_30)
model SanAdapterIPConfig {
  /**
   * Logical name of the adapter IP configuration (e.g., clusterNetwork-A).
   */
  name?: string;

  /**
   * Physical NIC name (e.g., ethernet 3).
   */
  networkAdapterName?: string;

  /**
   * VLAN ID (0-4095). Value of 0 or omitted means untagged.
   */
  vlanId?: int32;

  /**
   * Subnet address prefix in CIDR notation (e.g., 10.10.30.0/24).
   */
  addressPrefix?: string;
}

/**
 * SDN Integration config to deploy AzureStackHCI Cluster.
 */
model SdnIntegration {
  /**
   * network controller config for SDN Integration to deploy AzureStackHCI Cluster.
   */
  networkController?: NetworkController;
}

/**
 * network controller config for SDN Integration to deploy AzureStackHCI Cluster.
 */
model NetworkController {
  /**
   * macAddressPoolStart of network controller used for SDN Integration.
   */
  macAddressPoolStart?: string;

  /**
   * macAddressPoolStop of network controller used for SDN Integration.
   */
  macAddressPoolStop?: string;

  /**
   * NetworkVirtualizationEnabled of network controller used for SDN Integration.
   */
  networkVirtualizationEnabled?: boolean;
}

/**
 * Protected parameters list stored in keyvault.
 */
model EceDeploymentSecrets {
  /**
   * Secret name stored in keyvault.
   */
  secretName?: string;

  /**
   * Secret name expected for Enterprise Cloud Engine (ECE) deployment.
   */
  eceSecretName?: EceSecrets;

  /**
   * Secret URI stored in keyvault.
   */
  secretLocation?: url;
}

////////////////////////////////////////////////////////////////
////////// Edge Machine Deployment Setting /////////////////////
////////////////////////////////////////////////////////////////

/**
 * The properties of an Edge Machine Deployment Setting.
 */
@added(Versions.v2026_10_01)
model EdgeMachineDeploymentSettingProperties {
  /**
   * The provisioning state of the deployment setting resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * The deployment configuration for the edge machine.
   */
  deploymentConfiguration: EdgeMachineDeploymentConfiguration;

  /**
   * Deployment status reported from the edge machine.
   */
  @visibility(Lifecycle.Read)
  reportedProperties?: EceReportedProperties;
}

/**
 * Edge Machine Deployment Configuration.
 */
@added(Versions.v2026_10_01)
model EdgeMachineDeploymentConfiguration {
  /**
   * Deployment template version.
   */
  version?: string;

  /**
   * The list of deployment data.
   */
  @identifiers(#[])
  scaleUnits: EdgeMachineScaleUnits[];
}

/**
 * A scale unit containing deployment data.
 */
@added(Versions.v2026_10_01)
model EdgeMachineScaleUnits {
  /**
   * Deployment data to configure the edge machine.
   */
  deploymentData: EdgeMachineDeploymentData;
}

/**
 * The deployment data of an edge machine.
 */
@added(Versions.v2026_10_01)
model EdgeMachineDeploymentData {
  /**
   * Storage type for the edge machine node.
   */
  storageType: NodeStorageType;

  /**
   * iSCSI configuration for the edge machine.
   */
  iScsiConfig?: IscsiConfig;

  /**
   * Protected parameters stored in Key Vault and applied during edge machine node preparation.
   */
  @identifiers(#[])
  secrets?: EceDeploymentSecrets[];
}

/**
 * Node storage type for an edge machine.
 */
@added(Versions.v2026_10_01)
union NodeStorageType {
  string,

  /** Storage Spaces Direct (S2D) storage type. */
  S2D: "S2D",

  /** SAN iSCSI storage type. */
  SanIscsi: "SANISCSI",

  /** SAN Fibre Channel storage type. */
  SanFc: "SANFC",
}

/**
 * iSCSI configuration.
 */
@added(Versions.v2026_10_01)
model IscsiConfig {
  /**
   * iSCSI network configuration.
   */
  iScsiNetworkConfig?: IscsiNetworkConfig;

  /**
   * CHAP authentication settings.
   */
  chapSettings?: IscsiChapSettings;

  /**
   * iSCSI Qualified Name of the initiator.
   */
  initiatorIqn?: string;
}

/**
 * iSCSI network configuration.
 */
@added(Versions.v2026_10_01)
model IscsiNetworkConfig {
  /**
   * Common adapter properties applied to all iSCSI network adapters.
   */
  adapterProperties?: IscsiAdapterProperties;

  /**
   * Per-adapter IP configuration for the iSCSI network adapters.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Property name matches the iSCSI network configuration wire format."
  @identifiers(#["networkAdapterName"])
  adapterIPConfig?: IscsiAdapterIPConfig[];
}

/**
 * Common properties applied to iSCSI network adapters.
 */
@added(Versions.v2026_10_01)
model IscsiAdapterProperties {
  /**
   * 802.1p priority value for iSCSI traffic.
   */
  priorityValue8021ActionIscsi?: int32;

  /**
   * iSCSI bandwidth percentage.
   */
  bandwidthPercentageIscsi?: int32;

  /**
   * Jumbo frame size in bytes.
   */
  jumboPacket?: int32;
}

/**
 * IP configuration for a single iSCSI network adapter.
 */
@added(Versions.v2026_10_01)
model IscsiAdapterIPConfig {
  /**
   * Name of the iSCSI network adapter.
   */
  networkAdapterName?: string;

  /**
   * VLAN ID associated with the iSCSI network adapter.
   */
  vlanId?: int32;

  /**
   * Address prefix in CIDR notation.
   */
  addressPrefix?: string;

  /**
   * Target portal addresses reachable through this adapter.
   */
  @identifiers(#["ipAddress"])
  targetPortalAddresses?: IscsiTargetPortalAddress[];
}

/**
 * iSCSI target portal address.
 */
@added(Versions.v2026_10_01)
model IscsiTargetPortalAddress {
  /**
   * IP address of the iSCSI target portal.
   */
  ipAddress?: string;

  /**
   * Next hop IP address used to reach the target portal.
   */
  nextHop?: string;
}

/**
 * CHAP authentication settings for an iSCSI connection.
 */
@added(Versions.v2026_10_01)
model IscsiChapSettings {
  /**
   * The CHAP authentication mode to use.
   */
  chapType?: IscsiChapType;
}

/**
 * The CHAP authentication mode for an iSCSI connection.
 */
@added(Versions.v2026_10_01)
union IscsiChapType {
  string,

  /** No CHAP authentication is used. */
  NoChap: "NoChap",

  /** The target authenticates the initiator. */
  OneWay: "OneWay",

  /** The initiator and target authenticate each other. */
  Bidirectional: "Bidirectional",
}

/**
 * The OptionalServices of AzureStackHCI Cluster.
 */
model OptionalServices {
  /**
   * The name of custom location.
   */
  customLocation?: string;

  /**
   * Optional Day Zero capacity policy used to seed the cluster's Capacity Settings
   * singleton during deployment. When omitted, the service uses its own defaults.
   */
  @added(Versions.v2027_01_01)
  capacityPolicy?: DeploymentCapacityPolicy;

  /**
   * Captures the customer's intent to enable or disable Confidential VM (CVM) support on the AzureStackHCI Cluster.
   */
  @added(Versions.v2027_01_01)
  confidentialVmIntent?: ConfidentialVmIntent = ConfidentialVmIntent.Disable;

  /**
   * Indicates whether to deploy AKS enabled by Azure Arc for the cluster. After an EnableAksArcDeployment job succeeds, this reflects the deployment intent acknowledged by the device, not whether AKS Arc is installed.
   */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  @visibility(Lifecycle.Read)
  deployAksArc?: boolean;
}

/**
 * Assembly Package details for Validated Solution Recipe for AzureStackHCI Cluster
 */
model AssemblyInfo {
  /**
   * Assembly Package version for Validated Solution Recipe for AzureStackHCI Cluster
   */
  @visibility(Lifecycle.Read)
  packageVersion?: string;

  /**
   * Payload properties for Validated Solution Recipe for AzureStackHCI Cluster
   */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  payload?: AssemblyInfoPayload[];
}

/**
 * Payload properties for Validated Solution Recipe for AzureStackHCI Cluster
 */
model AssemblyInfoPayload {
  /**
   * assembly identifier for Validated Solution Recipe for AzureStackHCI Cluster
   */
  @visibility(Lifecycle.Read)
  identifier?: string;

  /**
   * Hash of assembly package for Validated Solution Recipe for AzureStackHCI Cluster
   */
  @visibility(Lifecycle.Read)
  hash?: string;

  /**
   * File name of assembly package for Validated Solution Recipe for AzureStackHCI Cluster
   */
  @visibility(Lifecycle.Read)
  fileName?: string;

  /**
   * Url of assembly package for Validated Solution Recipe for AzureStackHCI Cluster
   */
  @visibility(Lifecycle.Read)
  url?: string;
}

/**
 * The solution builder extension (SBE) partner deployment info for cluster.
 */
model SbePartnerInfo {
  /**
   * SBE package and manifest information for the solution Builder Extension staged for AzureStackHCI cluster deployment.
   */
  sbeDeploymentInfo?: SbeDeploymentInfo;

  /**
   * List of SBE partner properties for AzureStackHCI cluster deployment.
   */
  @identifiers(#[])
  partnerProperties?: SbePartnerProperties[];

  /**
   * SBE credentials list for AzureStackHCI cluster deployment.
   */
  @identifiers(#["secretName"])
  credentialList?: SbeCredentials[];
}

/**
 * Solution builder extension (SBE) package and manifest information for the solution builder extension staged for AzureStackHCI cluster deployment.
 */
model SbeDeploymentInfo {
  /**
   * SBE package version.
   */
  version?: string;

  /**
   * SBE family name.
   */
  family?: string;

  /**
   * SBE manifest publisher.
   */
  publisher?: string;

  /**
   * SBE Manifest Source.
   */
  sbeManifestSource?: string;

  /**
   * SBE Manifest Creation Date.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  sbeManifestCreationDate?: utcDateTime;
}

/**
 * Solution builder extension (SBE) partner properties object.
 */
model SbePartnerProperties {
  /**
   * SBE partner property name.
   */
  name?: string;

  /**
   * SBE partner property value.
   */
  value?: string;
}

/**
 * secrets used for solution builder extension (SBE) partner extensibility.
 */
model SbeCredentials {
  /**
   * secret name stored in keyvault.
   */
  secretName?: string;

  /**
   * secret name expected for Enterprise Cloud Engine (ECE).
   */
  eceSecretName?: string;

  /**
   * secret URI stored in keyvault.
   */
  secretLocation?: url;
}

/**
 * The DeploymentStatus of AzureStackHCI Cluster.
 */
model EceReportedProperties {
  /**
   * validation status of AzureStackHCI Cluster Deployment.
   */
  @visibility(Lifecycle.Read)
  validationStatus?: EceActionStatus;

  /**
   * Deployment status of AzureStackHCI Cluster Deployment.
   */
  @visibility(Lifecycle.Read)
  deploymentStatus?: EceActionStatus;
}

/**
 * The ECE action plan deployment status for AzureStackHCI Cluster.
 */
model EceActionStatus {
  /**
   * Status of ECE action AzureStackHCI Cluster Deployment.
   */
  @visibility(Lifecycle.Read)
  status?: string;

  /**
   * List of steps of AzureStackHCI Cluster Deployment.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  steps?: DeploymentStep[];
}

/**
 * The Step of AzureStackHCI Cluster.
 */
model DeploymentStep {
  /**
   * Name of step.
   */
  @visibility(Lifecycle.Read)
  name?: string;

  /**
   * Description of step.
   */
  @visibility(Lifecycle.Read)
  description?: string;

  /**
   * FullStepIndex of step.
   */
  @visibility(Lifecycle.Read)
  fullStepIndex?: string;

  /**
   * Start time of step.
   */
  @visibility(Lifecycle.Read)
  startTimeUtc?: string;

  /**
   * End time of step.
   */
  @visibility(Lifecycle.Read)
  endTimeUtc?: string;

  /**
   * Status of step. Allowed values are 'Error', 'Success', 'InProgress'
   */
  @visibility(Lifecycle.Read)
  status?: string;

  /**
   * List of nested steps of AzureStackHCI Cluster Deployment.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  steps?: DeploymentStep[];

  /**
   * List of exceptions in AzureStackHCI Cluster Deployment.
   */
  @visibility(Lifecycle.Read)
  exception?: string[];

  /**
   * error details.
   */
  @added(Versions.v2026_10_01)
  @visibility(Lifecycle.Read)
  error?: Azure.ResourceManager.Foundations.ErrorDetail;

  /**
   * The progress percentage of the step.
   */
  @added(Versions.v2026_10_01)
  @visibility(Lifecycle.Read)
  @minValue(0)
  @maxValue(100)
  percentComplete?: int32;

  /**
   * Additional metadata associated with the step.
   */
  @added(Versions.v2026_10_01)
  @visibility(Lifecycle.Read)
  @identifiers(#["key"])
  additionalData?: Metadata[];

  /**
   * Recommended steps to resolve failures in this step.
   */
  @added(Versions.v2026_10_01)
  @visibility(Lifecycle.Read)
  recommendedSteps?: string[];
}

/**
 * Metadata associated with a deployment step.
 */
@added(Versions.v2026_10_01)
model Metadata {
  /**
   * The key of the metadata entry.
   */
  key: string;

  /**
   * The value of the metadata entry.
   */
  value: string;
}

/**
 * The validate request for Edge Device.
 */
model ValidateRequest {
  /**
   * Node Ids against which, current node has to be validated.
   */
  edgeDeviceIds: string[];

  /**
   * Additional info required for validation.
   */
  additionalInfo?: string;
}

/**
 * An Accepted response with an Operation-Location header.
 */
model ValidateResponse {
  /**
   * edge device validation status
   */
  @visibility(Lifecycle.Read)
  status?: string;
}

/**
 * List of Extensions in HCI cluster.
 */
model ExtensionList is Azure.Core.Page<Extension>;

/**
 * Status of Arc Extension for a particular node in HCI Cluster.
 */
model ExtensionProperties {
  /**
   * Provisioning state of the Extension proxy resource. Indicates the current lifecycle status of the resource, such as whether it's being created, updated, deleted, or has encountered an error.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Parameters specific to this extension type.
   */
  extensionParameters?: ExtensionParameters;

  /**
   * Aggregate state of Arc Extensions across the nodes in this HCI cluster. This reflects the overall status of the extension deployment and operation across all nodes.
   */
  @visibility(Lifecycle.Read)
  aggregateState?: ExtensionAggregateState;

  /**
   * State of Arc Extension in each of the nodes.
   */
  @visibility(Lifecycle.Read)
  perNodeExtensionDetails?: PerNodeExtensionState[];

  /**
   * Indicates if the extension is managed by Azure or the user. This determines who controls the deployment and lifecycle of the extension.
   */
  @visibility(Lifecycle.Read)
  managedBy?: ExtensionManagedBy;
}

/**
 * Describes the properties of a Machine Extension. This object mirrors the definition in HybridCompute.
 */
model ExtensionParameters {
  /**
   * How the extension handler should be forced to update even if the extension configuration has not changed.
   */
  forceUpdateTag?: string;

  /**
   * The name of the extension handler publisher.
   */
  publisher?: string;

  /**
   * Specifies the type of the extension; an example is "CustomScriptExtension".
   */
  type?: string;

  /**
   * Specifies the version of the script handler. Latest version would be used if not specified.
   */
  typeHandlerVersion?: string;

  /**
   * Indicates whether the extension should use a newer minor version if one is available at deployment time. Once deployed, however, the extension will not upgrade minor versions unless redeployed, even with this property set to true.
   */
  autoUpgradeMinorVersion?: boolean;

  /**
   * Json formatted public settings for the extension.
   */
  #suppress "@azure-tools/typespec-azure-core/no-unknown" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  settings?: unknown;

  /**
   * Protected settings (may contain secrets).
   */
  #suppress "@azure-tools/typespec-azure-core/no-unknown" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @secret
  protectedSettings?: unknown;

  /**
   * Indicates whether the extension should be automatically upgraded by the platform if there is a newer version available.
   */
  enableAutomaticUpgrade?: boolean;
}

/**
 * Status of Arc Extension for a particular node in HCI Cluster.
 */
model PerNodeExtensionState {
  /**
   * Name of the node in HCI Cluster.
   */
  @visibility(Lifecycle.Read)
  name?: string;

  /**
   * Fully qualified resource ID for the particular Arc Extension on this node.
   */
  @visibility(Lifecycle.Read)
  extension?: string;

  /**
   * Specifies the version of the script handler.
   */
  @visibility(Lifecycle.Read)
  typeHandlerVersion?: string;

  /**
   * State of Arc Extension in this node. Reflects the current lifecycle status of the extension on the individual node, such as whether it's being created, updated, deleted, or has encountered an error.
   */
  @visibility(Lifecycle.Read)
  state?: NodeExtensionState;

  /**
   * The extension instance view.
   */
  @visibility(Lifecycle.Read)
  instanceView?: ExtensionInstanceView;
}

/**
 * Describes the Extension Instance View.
 */
model ExtensionInstanceView {
  /**
   * The extension name.
   */
  name?: string;

  /**
   * Specifies the type of the extension; an example is "MicrosoftMonitoringAgent".
   */
  type?: string;

  /**
   * Specifies the version of the script handler.
   */
  typeHandlerVersion?: string;

  /**
   * Instance view status.
   */
  status?: ExtensionInstanceViewStatus;
}

/**
 * Instance view status.
 */
model ExtensionInstanceViewStatus {
  /**
   * The status code.
   */
  code?: string;

  /**
   * The level code. Indicates the severity or importance of the status message.
   */
  level?: StatusLevelTypes;

  /**
   * The short localizable label for the status.
   */
  displayStatus?: string;

  /**
   * The detailed status message, including for alerts and error messages.
   */
  message?: string;

  /**
   * The time of the status.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  time?: utcDateTime;
}

/**
 * Extension Details to update
 */
model ExtensionPatch {
  /**
   * Describes Machine Extension Properties that can be updated.
   */
  properties?: ExtensionPatchProperties;
}

/**
 * Describes Machine Extension Properties that can be updated.
 */
model ExtensionPatchProperties {
  /**
   * Describes the properties of a Machine Extension that can be updated.
   */
  extensionParameters?: ExtensionPatchParameters;
}

/**
 * Describes the properties of a Machine Extension that can be updated.
 */
model ExtensionPatchParameters {
  /**
   * Specifies the version of the script handler. Latest version would be used if not specified.
   */
  typeHandlerVersion?: string;

  /**
   * Indicates whether the extension should be automatically upgraded by the platform if there is a newer version available.
   */
  enableAutomaticUpgrade?: boolean;

  /**
   * Json formatted public settings for the extension.
   */
  #suppress "@azure-tools/typespec-azure-core/no-unknown" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  settings?: unknown;

  /**
   * Protected settings (may contain secrets).
   */
  #suppress "@azure-tools/typespec-azure-core/no-unknown" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @secret
  protectedSettings?: unknown;
}

/**
 * Describes the parameters for Extension upgrade.
 */
model ExtensionUpgradeParameters {
  /**
   * Extension Upgrade Target Version.
   */
  targetVersion?: string;
}

/**
 * List of Offer proxy resources for the HCI cluster.
 */
model OfferList is Azure.Core.Page<Offer>;

/**
 * Publisher properties.
 */
model OfferProperties {
  /**
   * Provisioning State
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  provisioningState?: string;

  /**
   * Identifier of the Publisher for the offer
   */
  publisherId?: string;

  /**
   * JSON serialized catalog content of the offer
   */
  content?: string;

  /**
   * The API version of the catalog service used to serve the catalog content
   */
  contentVersion?: string;

  /**
   * Array of SKU mappings
   */
  @identifiers(#[])
  skuMappings?: SkuMappings[];
}

/**
 * SKU Mapping details.
 */
model SkuMappings {
  /**
   * Identifier of the CatalogPlan for the sku
   */
  catalogPlanId?: string;

  /**
   * Identifier for the sku
   */
  marketplaceSkuId?: string;

  /**
   * Array of SKU versions available
   */
  marketplaceSkuVersions?: string[];
}

/**
 * List of Publisher proxy resources for the HCI cluster.
 */
model PublisherList is Azure.Core.Page<Publisher>;

/**
 * Publisher properties.
 */
model PublisherProperties {
  /**
   * Provisioning State
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  provisioningState?: string;
}

/**
 * Security properties of the resource
 */
model SecurityProperties {
  /**
   * Secured Core Compliance Assignment
   */
  securedCoreComplianceAssignment?: ComplianceAssignmentType = ComplianceAssignmentType.Audit;

  /**
   * WDAC Compliance Assignment
   */
  wdacComplianceAssignment?: ComplianceAssignmentType = ComplianceAssignmentType.Audit;

  /**
   * SMB encryption for intra-cluster traffic Compliance Assignment
   */
  smbEncryptionForIntraClusterTrafficComplianceAssignment?: ComplianceAssignmentType = ComplianceAssignmentType.Audit;

  /**
   * Security Compliance Status
   */
  @visibility(Lifecycle.Read)
  securityComplianceStatus?: SecurityComplianceStatus;

  /**
   * The status of the last operation.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/**
 * Security compliance properties of the resource
 */
model SecurityComplianceStatus {
  /**
   * Indicates whether HCI hosts meets secured-core server requirements.
   */
  @visibility(Lifecycle.Read)
  securedCoreCompliance?: ComplianceStatus;

  /**
   * Indicates whether HCI hosts have enforced consistent Windows Defender Application Control.
   */
  @visibility(Lifecycle.Read)
  wdacCompliance?: ComplianceStatus;

  /**
   * Indicates whether data at-rest encryption is enabled on Azure Stack HCI clustered volumes.
   */
  @visibility(Lifecycle.Read)
  dataAtRestEncrypted?: ComplianceStatus;

  /**
   * Indicates whether HCI cluster has data in-transit protection.
   */
  @visibility(Lifecycle.Read)
  dataInTransitProtected?: ComplianceStatus;

  /**
   * Time in UTC when compliance status was last updated.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastUpdated?: utcDateTime;
}

/**
 * List of SKU proxy resources for the HCI cluster.
 */
model SkuList is Azure.Core.Page<Sku>;

/**
 * SKU properties.
 */
model SkuProperties {
  /**
   * Provisioning State
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  provisioningState?: string;

  /**
   * Identifier of the Publisher for the offer
   */
  publisherId?: string;

  /**
   * Identifier of the Offer for the sku
   */
  offerId?: string;

  /**
   * JSON serialized catalog content of the sku offer
   */
  content?: string;

  /**
   * The API version of the catalog service used to serve the catalog content
   */
  contentVersion?: string;

  /**
   * Array of SKU mappings
   */
  @identifiers(#[])
  skuMappings?: SkuMappings[];
}

/**
 * List of Update runs
 */
model UpdateRunList is Azure.Core.Page<UpdateRun>;

/**
 * Details of an Update run
 */
model UpdateRunProperties {
  /**
   * Provisioning state of the UpdateRuns proxy resource. Indicates the current lifecycle status of the update operation, such as whether it has been accepted, is in progress, or has completed.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Timestamp of the update run was started.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  timeStarted?: utcDateTime;

  /**
   * Timestamp of the most recently completed step in the update run.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastUpdatedTime?: utcDateTime;

  /**
   * Duration of the update run.
   */
  duration?: string;

  /**
   * Represents the current state of the update run. Indicates whether the update is in progress, has completed successfully, failed, or is in an unknown state.
   */
  state?: UpdateRunPropertiesState;

  /**
   * Progress representation of the update run steps.
   */
  progress?: Step;

  /**
   * Differentiates the purpose of an update run so that clients can represent it correctly.
   */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  updateRunType?: UpdateRunType;
}

/**
 * Progress representation of the update run steps.
 */
model Step {
  /**
   * Name of the step.
   */
  name?: string;

  /**
   * More detailed description of the step.
   */
  description?: string;

  /**
   * Error message, specified if the step is in a failed state.
   */
  errorMessage?: string;

  /**
   * Status of the step, bubbled up from the ECE action plan for installation attempts. Values are: 'Success', 'Error', 'InProgress', and 'Unknown status'.
   */
  status?: string;

  /**
   * When the step started, or empty if it has not started executing.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  startTimeUtc?: utcDateTime;

  /**
   * When the step reached a terminal state.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  endTimeUtc?: utcDateTime;

  /**
   * Completion time of this step or the last completed sub-step.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastUpdatedTimeUtc?: utcDateTime;

  /**
   * Expected execution time of a given step. This is optionally authored in the update action plan and can be empty.
   */
  expectedExecutionTime?: string;

  /**
   * Recursive model for child steps of this step.
   */
  @identifiers(#["name"])
  steps?: Step[];
}

/**
 * List of Updates
 */
model UpdateList is Azure.Core.Page<Update>;

/**
 * Details of a singular Update in HCI Cluster
 */
model UpdateProperties {
  /**
   * Provisioning state of the Updates proxy resource. Indicates the current lifecycle status of the update operation, such as whether it has been accepted, is in progress, or has completed.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Date that the update was installed.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  installedDate?: utcDateTime;

  /**
   * Description of the update.
   */
  description?: string;

  /**
   * Minimum Sbe Version of the update.
   */
  minSbeVersionRequired?: string;

  /**
   * Represents the current state of the update as it relates to this stamp. This includes phases such as preparation, installation, scanning, and error handling, providing insight into the update's progress and any issues encountered.
   */
  state?: State;

  /**
   * If update State is HasPrerequisite, this property contains an array of objects describing prerequisite updates before installing this update. Otherwise, it is empty.
   */
  @identifiers(#["packageName"])
  prerequisites?: UpdatePrerequisite[];

  /**
   * An array of component versions for a Solution Bundle update, and an empty array otherwise.
   */
  @identifiers(#["version"])
  componentVersions?: PackageVersionInfo[];

  /**
   * Indicates whether a reboot is required after the update or operation. Helps determine if a system restart is necessary to complete the process.
   */
  rebootRequired?: RebootRequirement;

  /**
   * Overall health state for update-specific health checks.
   */
  healthState?: HealthState;

  /**
   * An array of PrecheckResult objects.
   */
  healthCheckResult?: PrecheckResult[];

  /**
   * Last time the package-specific checks were run.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  healthCheckDate?: utcDateTime;

  /**
   * Path where the update package is available.
   */
  packagePath?: string;

  /**
   * Size of the package. This value is a combination of the size from update metadata and size of the payload that results from the live scan operation for OS update content.
   */
  packageSizeInMb?: float32;

  /**
   * Display name of the Update
   */
  displayName?: string;

  /**
   * Version of the update.
   */
  version?: string;

  /**
   * Publisher of the update package.
   */
  publisher?: string;

  /**
   * Link to release notes for the update.
   */
  releaseLink?: string;

  /**
   * Indicates how the update content is made available for download. This determines whether the update is sourced locally, from an online repository, or requires user notification.
   */
  availabilityType?: AvailabilityType;

  /**
   * Customer-visible type of the update.
   */
  packageType?: string;

  /**
   * Extensible KV pairs serialized as a string. This is currently used to report the stamp OEM family and hardware model information when an update is flagged as Invalid for the stamp based on OEM type.
   */
  additionalProperties?: string;

  /**
   * Additional information regarding the state of the update. See definition of UpdateStateProperties type below for more details on this property.
   */
  updateStateProperties?: UpdateStateProperties;
}

/**
 * If update State is HasPrerequisite, this property contains an array of objects describing prerequisite updates before installing this update. Otherwise, it is empty.
 */
model UpdatePrerequisite {
  /**
   * Updatable component type.
   */
  updateType?: string;

  /**
   * Version of the prerequisite.
   */
  version?: string;

  /**
   * Friendly name of the prerequisite.
   */
  packageName?: string;
}

/**
 * Current version of each updatable component.
 */
model PackageVersionInfo {
  /**
   * Package type
   */
  packageType?: string;

  /**
   * Package version
   */
  version?: string;

  /**
   * Last time this component was updated.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastUpdated?: utcDateTime;
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model PrecheckResult {
  /**
   * Name of the individual test/rule/alert that was executed. Unique, not exposed to the customer.
   */
  name?: string;

  /**
   * The health check DisplayName localized of the individual test executed.
   */
  displayName?: string;

  /**
   * Key-value pairs that allow grouping/filtering individual tests.
   */
  tags?: PrecheckResultTags;

  /**
   * Key-value pairs that allow grouping/filtering individual tests.
   */
  #suppress "@azure-tools/typespec-azure-core/no-unknown" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  healthCheckTags?: unknown;

  /**
   * User-facing name; one or more sentences indicating the direct issue.
   */
  title?: string;

  /**
   * Represents the current status of the check being performed. Indicates whether the check has completed successfully, failed, or is still in progress.
   */
  status?: Status;

  /**
   * Indicates the importance or impact level of the result. Determines whether the result is informational, a warning, or a critical issue that may block updates.
   */
  severity?: Severity;

  /**
   * Detailed overview of the issue and what impact the issue has on the stamp.
   */
  description?: string;

  /**
   * Set of steps that can be taken to resolve the issue found.
   */
  remediation?: string;

  /**
   * The unique identifier for the affected resource (such as a node or drive).
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  targetResourceID?: string;

  /**
   * The name of the affected resource.
   */
  targetResourceName?: string;

  /**
   * The type of resource being referred to (well-known set of nouns in infrastructure, aligning with Monitoring).
   */
  targetResourceType?: string;

  /**
   * The time in which the HealthCheck was called.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  timestamp?: utcDateTime;

  /**
   * Property bag of key value pairs for additional information.
   */
  additionalData?: string;

  /**
   * The name of the services called for the HealthCheck (I.E. Test-AzureStack, Test-Cluster).
   */
  healthCheckSource?: string;
}

/**
 * Key-value pairs that allow grouping/filtering individual tests.
 */
model PrecheckResultTags {
  /**
   * Key that allow grouping/filtering individual tests.
   */
  key?: string;

  /**
   * Value of the key that allow grouping/filtering individual tests.
   */
  value?: string;
}

/**
 * Additional information regarding the state of the update. See definition of UpdateStateProperties type below for more details on this property.
 */
model UpdateStateProperties {
  /**
   * Progress percentage of ongoing operation. Currently this property is only valid when the update is in the Downloading state, where it maps to how much of the update content has been downloaded.
   */
  progressPercentage?: float32;

  /**
   * Brief message with instructions for updates of AvailabilityType Notify.
   */
  notifyMessage?: string;
}

/**
 * List of Update Summaries
 */
model UpdateSummariesList is Azure.Core.Page<UpdateSummaries>;

/**
 * Properties of Update summaries
 */
model UpdateSummariesProperties {
  /**
   * Provisioning state of the UpdateSummaries proxy resource. Indicates the current lifecycle status of the update summary operation, such as whether it has been accepted, is in progress, or has completed.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * OEM family name.
   */
  oemFamily?: string;

  /**
   * Current OEM Version.
   */
  currentOemVersion?: string;

  /**
   * Name of the hardware model.
   */
  hardwareModel?: string;

  /**
   * Current version of each updatable component.
   */
  @identifiers(#["version"])
  packageVersions?: PackageVersionInfo[];

  /**
   * Current Solution Bundle version of the stamp.
   */
  currentVersion?: string;

  /**
   * Current Sbe version of the stamp.
   */
  currentSbeVersion?: string;

  /**
   * Last time an update installation completed successfully.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastUpdated?: utcDateTime;

  /**
   * Last time the update service successfully checked for updates
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastChecked?: utcDateTime;

  /**
   * Overall health state for update-specific health checks.
   */
  healthState?: HealthState;

  /**
   * An array of pre-check result objects.
   */
  @identifiers(#["name"])
  healthCheckResult?: PrecheckResult[];

  /**
   * Last time the package-specific checks were run.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  healthCheckDate?: utcDateTime;

  /**
   * Overall update state of the stamp. Indicates the current status of update deployment across the stamp, including preparation, application, and any issues encountered.
   */
  state?: UpdateSummariesPropertiesState;
}

/**
 * Represents properties of a validated solution recipe resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model ValidatedSolutionRecipeProperties {
  /**
   * Represents contents of a validated solution recipe.
   */
  recipeContent: ValidatedSolutionRecipeContent;

  /**
   * Represents the signature of the recipe, to be used for ensuring its integrity.
   */
  signature?: string;
}

/**
 * Represents contents of a validated solution recipe resource.
 */
model ValidatedSolutionRecipeContent {
  /**
   * Represents information about a validated solution recipe.
   */
  info: ValidatedSolutionRecipeInfo;

  /**
   * Represents capabilities available in a validated solution recipe.
   */
  capabilities?: ValidatedSolutionRecipeCapabilities;

  /**
   * Represents components available in a validated solution recipe.
   */
  @identifiers(#[])
  components: ValidatedSolutionRecipeComponent[];
}

/**
 * Represents information about a validated solution recipe.
 */
model ValidatedSolutionRecipeInfo {
  /**
   * Represents the solution type for which this validated solution recipe is applicable.
   */
  solutionType: string;

  /**
   * Represents the version for which this validated solution recipe is applicable.
   */
  version: string;
}

/**
 * Represents capabilities available in a validated solution recipe.
 */
model ValidatedSolutionRecipeCapabilities {
  /**
   * Represents the cluster capabilities.
   */
  @identifiers(#[])
  clusterCapabilities: ValidatedSolutionRecipeCapability[];

  /**
   * Represents the node capabilities.
   */
  @identifiers(#[])
  nodeCapabilities: ValidatedSolutionRecipeCapability[];
}

/**
 * Represents capability available in a validated solution recipe.
 */
model ValidatedSolutionRecipeCapability {
  /**
   * Represents the capability name.
   */
  capabilityName: string;
}

/**
 * Represents component available in a validated solution recipe.
 */
model ValidatedSolutionRecipeComponent {
  /**
   * Represents the component's name.
   */
  name: string;

  /**
   * Represents the component's type.
   */
  type: string;

  /**
   * Represents the component's required version.
   */
  requiredVersion?: string;

  /**
   * Represents the component's install order.
   */
  installOrder?: int64;

  /**
   * Represents the component's tags.
   */
  tags: string[];

  /**
   * Represents the component's payloads.
   */
  @identifiers(#[])
  payloads?: ValidatedSolutionRecipeComponentPayload[];

  /**
   * Represents the component's metadata.
   */
  metadata?: ValidatedSolutionRecipeComponentMetadata;
}

/**
 * Represents payloads associated with a component available in a validated solution recipe.
 */
model ValidatedSolutionRecipeComponentPayload {
  /**
   * Represents the unique identifier of the payload used to query the URL.
   */
  identifier: string;

  /**
   * Represents the cryptographic hash of the payload, ensuring data integrity.
   */
  hash: string;

  /**
   * Represents the name of the file associated with the payload.
   */
  fileName: string;

  /**
   * Represents the URL from which the payload can be downloaded.
   */
  url: string;
}

/**
 * Represents metadata associated with a component available in a validated solution recipe.
 */
model ValidatedSolutionRecipeComponentMetadata {
  /**
   * Represents the type of extension.
   */
  extensionType?: string;

  /**
   * Represents the publisher of the extension.
   */
  publisher?: string;

  /**
   * Indicates whether automatic upgrades of the extension are enabled.
   */
  enableAutomaticUpgrade?: boolean;

  /**
   * Indicates whether the LCM (Lifecycle Management) update of the extension is enabled.
   */
  lcmUpdate?: boolean;

  /**
   * Specifies the catalog to which the extension belongs.
   */
  catalog?: string;

  /**
   * Specifies the ring to which the extension belongs, internally used by component.
   */
  ring?: string;

  /**
   * Specifies the release train to which given component belongs.
   */
  releaseTrain?: string;

  /**
   * Specifies the link associated with the extension.
   */
  link?: string;

  /**
   * Specifies the name of the extension.
   */
  name?: string;

  /**
   * Specifies the expected hash of the extension.
   */
  expectedHash?: string;

  /**
   * Specifies the preview source of the extension.
   */
  previewSource?: string;
}

/**
 * Connectivity related configuration required by arc server.
 */
model ArcConnectivityProperties {
  /**
   * True indicates ARC connectivity is enabled
   */
  enabled?: boolean;

  /**
   * Service configurations associated with the connectivity resource. They are only processed by the server if 'enabled' property is set to 'true'.
   */
  @identifiers(#["serviceName"])
  serviceConfigurations?: ServiceConfiguration[];
}

/**
 * Service configuration details
 */
model ServiceConfiguration {
  /**
   * Specifies the name of the service associated with the update or operation. This helps identify which system component or tool is involved.
   */
  serviceName: ServiceName;

  /**
   * The port on which service is enabled.
   */
  port: int64;
}

/**
 * Represents the properties of a log collection job.
 */
model CollectLogJobProperties {
  /**
   * From date for log collection.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  fromDate: utcDateTime;

  /**
   * To date for log collection.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  toDate: utcDateTime;

  /**
   * To date for log collection.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastLogGenerated?: utcDateTime;

  /**
   * log collection job reported properties.
   */
  @visibility(Lifecycle.Read)
  reportedProperties?: LogCollectionReportedProperties;
}

/**
 * Represents the reported properties of a log collection job.
 */
model LogCollectionReportedProperties {
  /**
   * The percentage of the job that is complete.
   */
  @visibility(Lifecycle.Read)
  percentComplete?: int32;

  /**
   * Validation status of job.
   */
  @visibility(Lifecycle.Read)
  validationStatus?: EceActionStatus;

  /**
   * Deployment status of job.
   */
  @visibility(Lifecycle.Read)
  deploymentStatus?: EceActionStatus;

  /**
   * Details of the log collection session.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["correlationId"])
  logCollectionSessionDetails?: LogCollectionJobSession[];
}

/**
 * Represents a session for collecting logs from an edge device.
 */
model LogCollectionJobSession {
  /**
   * The timestamp when log collection started, in ISO 8601 format.
   */
  @visibility(Lifecycle.Read)
  startTime?: string;

  /**
   * The timestamp when log collection ended, in ISO 8601 format.
   */
  @visibility(Lifecycle.Read)
  endTime?: string;

  /**
   * The total time logs were collected for, in ISO 8601 duration format.
   */
  @visibility(Lifecycle.Read)
  timeCollected?: string;

  /**
   * The size of the collected logs in bytes.
   */
  @visibility(Lifecycle.Read)
  logSize?: int32;

  /**
   * The status of the log collection session.
   */
  @visibility(Lifecycle.Read)
  status?: DeviceLogCollectionStatus;

  /**
   * A unique identifier for correlating this log collection session with other operations or sessions.
   */
  @visibility(Lifecycle.Read)
  correlationId?: string;
}

/**
 * Edge device job properties
 */
model EdgeDeviceJobProperties {
  /**
   * Deployment mode to trigger job.
   */
  deploymentMode?: DeploymentMode;

  /**
   * Job provisioning state
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Unique, immutable job id.
   */
  @visibility(Lifecycle.Read)
  jobId?: string;

  /**
   * The UTC date and time at which the job started.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  startTimeUtc?: utcDateTime;

  /**
   * The UTC date and time at which the job completed.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  endTimeUtc?: utcDateTime;

  /**
   * Status of Edge device job.
   */
  @visibility(Lifecycle.Read)
  status?: JobStatus;
}

/**
 * Represents the properties of an HCI Collect Log job.
 */
model HciCollectLogJobProperties extends HciEdgeDeviceJobProperties {
  /**
   * From date for log collection.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  fromDate: utcDateTime;

  /**
   * To date for log collection.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  toDate: utcDateTime;

  /**
   * To date for log collection.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastLogGenerated?: utcDateTime;

  /**
   * log collection job reported properties.
   */
  @visibility(Lifecycle.Read)
  reportedProperties?: LogCollectionReportedProperties;

  /**
   * Job Type to support polymorphic resource.
   */
  jobType: "CollectLog";
}

/**
 * HCI Edge device job properties
 */
@discriminator("jobType")
model HciEdgeDeviceJobProperties {
  /**
   * Deployment mode to trigger job.
   */
  deploymentMode?: DeploymentMode;

  /**
   * Job provisioning state
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Unique, immutable job id.
   */
  @visibility(Lifecycle.Read)
  jobId?: string;

  /**
   * The UTC date and time at which the job started.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  startTimeUtc?: utcDateTime;

  /**
   * The UTC date and time at which the job completed.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  endTimeUtc?: utcDateTime;

  /**
   * Status of Edge device job.
   */
  @visibility(Lifecycle.Read)
  status?: JobStatus;

  /**
   * Job Type to support polymorphic resource.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  jobType: HciEdgeDeviceJobType;
}

/**
 * Edge device job for Azure Stack HCI solution.
 */
model HciEdgeDeviceJob extends EdgeDeviceJob {
  /**
   * HCI Edge device job properties
   */
  properties: HciEdgeDeviceJobProperties;

  /**
   * Edge Solution type to support polymorphic resource.
   */
  kind: "HCI";
}

/**
 * Represents the properties of a remote support job for HCI.
 */
model HciRemoteSupportJobProperties extends HciEdgeDeviceJobProperties {
  /**
   * Remote support access level.
   */
  accessLevel: RemoteSupportAccessLevel;

  /**
   * Remote support expiration timestamp.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  expirationTimestamp: utcDateTime;

  /**
   * Remote support type.
   */
  type: RemoteSupportType;

  /**
   * log collection job reported properties.
   */
  @visibility(Lifecycle.Read)
  reportedProperties?: RemoteSupportJobReportedProperties;

  /**
   * Job Type to support polymorphic resource.
   */
  jobType: "RemoteSupport";
}

/**
 * Represents the reported properties of a remote support job.
 */
model RemoteSupportJobReportedProperties {
  /**
   * The percentage of the job that is complete.
   */
  @visibility(Lifecycle.Read)
  percentComplete?: int32;

  /**
   * Validation status of job.
   */
  @visibility(Lifecycle.Read)
  validationStatus?: EceActionStatus;

  /**
   * Deployment status of job.
   */
  @visibility(Lifecycle.Read)
  deploymentStatus?: EceActionStatus;

  /**
   * Optional settings for configuring the node for remote support.
   */
  @visibility(Lifecycle.Read)
  nodeSettings?: RemoteSupportJobNodeSettings;

  /**
   * Details of the remote support session.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["sessionId"])
  sessionDetails?: RemoteSupportSession[];
}

/**
 * Represents the settings of a remote support node.
 */
model RemoteSupportJobNodeSettings {
  /**
   * The state of the remote support node.
   */
  @visibility(Lifecycle.Read)
  state?: string;

  /**
   * The timestamp when the node settings were created, in UTC.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  createdAt?: utcDateTime;

  /**
   * The timestamp when the node settings were last updated, in UTC.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  updatedAt?: utcDateTime;

  /**
   * The current connection status of the remote support session.
   */
  @visibility(Lifecycle.Read)
  connectionStatus?: string;

  /**
   * The error message, if any, from the last connection attempt.
   */
  @visibility(Lifecycle.Read)
  connectionErrorMessage?: string;
}

/**
 * Represents a remote support session.
 */
model RemoteSupportSession {
  /**
   * Unique session Id.
   */
  @visibility(Lifecycle.Read)
  sessionId?: string;

  /**
   * The start time of the remote support session, in UTC.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  sessionStartTime?: utcDateTime;

  /**
   * The end time of the remote support session, in UTC.
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  sessionEndTime?: utcDateTime;

  /**
   * The level of access granted during the remote support session.
   */
  @visibility(Lifecycle.Read)
  accessLevel?: RemoteSupportAccessLevel;

  /**
   * The location where the session transcript is stored.
   */
  @visibility(Lifecycle.Read)
  transcriptLocation?: string;
}

/**
 * Reported Properties for job triggered from cloud.
 */
model JobReportedProperties {
  /**
   * The percentage of the job that is complete.
   */
  @visibility(Lifecycle.Read)
  percentComplete?: int32;

  /**
   * Validation status of job.
   */
  @visibility(Lifecycle.Read)
  validationStatus?: EceActionStatus;

  /**
   * Deployment status of job.
   */
  @visibility(Lifecycle.Read)
  deploymentStatus?: EceActionStatus;
}

/**
 * Represents the properties of a remote support job.
 */
model RemoteSupportJobProperties {
  /**
   * Remote support access level.
   */
  accessLevel: RemoteSupportAccessLevel;

  /**
   * Remote support expiration timestamp.
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  expirationTimestamp: utcDateTime;

  /**
   * Remote support type.
   */
  type: RemoteSupportType;

  /**
   * log collection job reported properties.
   */
  @visibility(Lifecycle.Read)
  reportedProperties?: RemoteSupportJobReportedProperties;
}

/**
 * The AdapterPropertyOverrides of a cluster.
 */
model HciEdgeDeviceAdapterPropertyOverrides {
  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  @visibility(Lifecycle.Read)
  jumboPacket?: string;

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  @visibility(Lifecycle.Read)
  networkDirect?: string;

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation. Expected values are 'iWARP', 'RoCEv2', 'RoCE'
   */
  @visibility(Lifecycle.Read)
  networkDirectTechnology?: string;
}

/**
 * The device Configuration for edge device.
 */
model DeviceConfiguration {
  /**
   * NIC Details of device
   */
  @identifiers(#["adapterName"])
  nicDetails?: NicDetail[];

  /**
   * Device metadata details.
   */
  deviceMetadata?: string;
}

/**
 * The NIC Detail of a device.
 */
model NicDetail {
  /**
   * Adapter Name of NIC
   */
  adapterName?: string;

  /**
   * Interface Description of NIC
   */
  interfaceDescription?: string;

  /**
   * Component Id of NIC
   */
  componentId?: string;

  /**
   * Driver Version of NIC
   */
  driverVersion?: string;

  /**
   * Subnet Mask of NIC
   */
  ip4Address?: string;

  /**
   * Subnet Mask of NIC
   */
  subnetMask?: string;

  /**
   * Default Gateway of NIC
   */
  defaultGateway?: string;

  /**
   * DNS Servers for NIC
   */
  dnsServers?: string[];

  /**
   * Default Isolation of Management NIC
   */
  defaultIsolationId?: string;
}

/**
 * Edge Device properties
 */
model EdgeDeviceProperties {
  /**
   * Device Configuration
   */
  deviceConfiguration?: DeviceConfiguration;

  /**
   * Provisioning state of edgeDevice resource
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/**
 * details of validation failure
 */
model HciValidationFailureDetail {
  /**
   * Exception details while installing extension.
   */
  @visibility(Lifecycle.Read)
  exception?: string;
}

/**
 * Arc extension installed on edge device.
 */
model HciEdgeDeviceArcExtension {
  /**
   * Arc extension name installed on edge device.
   */
  @visibility(Lifecycle.Read)
  extensionName?: string;

  /**
   * Arc extension state from arc machine extension.
   */
  @visibility(Lifecycle.Read)
  state?: ArcExtensionState;

  /**
   * Error details while installing Arc extension.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  errorDetails?: HciValidationFailureDetail[];

  /**
   * Arc Extension Azure resource id.
   */
  @visibility(Lifecycle.Read)
  extensionResourceId?: Azure.Core.armResourceIdentifier;

  /**
   * Extension version installed.
   */
  @visibility(Lifecycle.Read)
  typeHandlerVersion?: string;

  /**
   * Indicates whether the extension is managed by the user or by Azure.
   */
  @visibility(Lifecycle.Read)
  managedBy?: ExtensionManagedBy;
}

/**
 * Extensions details for edge device.
 */
model ExtensionProfile {
  /**
   * List of Arc extensions installed on edge device.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["extensionName"])
  extensions?: HciEdgeDeviceArcExtension[];
}

/**
 * Arc-enabled edge device with HCI OS.
 */
model HciEdgeDevice extends EdgeDevice {
  /**
   * properties for Arc-enabled edge device with HCI OS.
   */
  properties?: HciEdgeDeviceProperties;

  /**
   * Device kind to support polymorphic resource.
   */
  kind: "HCI";
}

/**
 * properties for Arc-enabled edge device with HCI OS.
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model HciEdgeDeviceProperties extends EdgeDeviceProperties {
  /**
   * The instance view of all current configurations on HCI device.
   */
  @visibility(Lifecycle.Read)
  reportedProperties?: HciReportedProperties;
}

/**
 * The device Configuration for HCI device.
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model HciReportedProperties extends ReportedProperties {
  /**
   * HCI device network information.
   */
  @visibility(Lifecycle.Read)
  networkProfile?: HciNetworkProfile;

  /**
   * HCI device OS specific information.
   */
  @visibility(Lifecycle.Read)
  osProfile?: HciOsProfile;

  /**
   * Solution builder extension (SBE) deployment package information.
   */
  @visibility(Lifecycle.Read)
  sbeDeploymentPackageInfo?: SbeDeploymentPackageInfo;

  /**
   * Hci device storage specific information.
   */
  @visibility(Lifecycle.Read)
  storageProfile?: HciStorageProfile;

  /**
   * Hci device hardware specific information.
   */
  @visibility(Lifecycle.Read)
  hardwareProfile?: HciHardwareProfile;
}

/**
 * The network profile of a device.
 */
model HciNetworkProfile {
  /**
   * List of NIC Details of device.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["adapterName"])
  nicDetails?: HciNicDetail[];

  /**
   * List of switch details for edge device.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["switchName"])
  switchDetails?: SwitchDetail[];

  /**
   * HostNetwork config to deploy AzureStackHCI Cluster.
   */
  @visibility(Lifecycle.Read)
  hostNetwork?: HciEdgeDeviceHostNetwork;

  /** Software Defined Networking Properties of the device. */
  @visibility(Lifecycle.Read)
  @added(Versions.v2026_10_01)
  sdnProperties?: SdnProperties;
}

/**
 * The NIC Detail of a device.
 */
model HciNicDetail {
  /**
   * Adapter Name of NIC
   */
  @visibility(Lifecycle.Read)
  adapterName?: string;

  /**
   * Interface Description of NIC
   */
  @visibility(Lifecycle.Read)
  interfaceDescription?: string;

  /**
   * Component Id of NIC
   */
  @visibility(Lifecycle.Read)
  componentId?: string;

  /**
   * Driver Version of NIC
   */
  @visibility(Lifecycle.Read)
  driverVersion?: string;

  /**
   * Subnet Mask of NIC
   */
  @visibility(Lifecycle.Read)
  ip4Address?: string;

  /**
   * Subnet Mask of NIC
   */
  @visibility(Lifecycle.Read)
  subnetMask?: string;

  /**
   * Default Gateway of NIC
   */
  @visibility(Lifecycle.Read)
  defaultGateway?: string;

  /**
   * DNS Servers for NIC
   */
  @visibility(Lifecycle.Read)
  dnsServers?: string[];

  /**
   * Default Isolation of Management NIC
   */
  @visibility(Lifecycle.Read)
  defaultIsolationId?: string;

  /**
   * MAC address information of NIC.
   */
  @visibility(Lifecycle.Read)
  macAddress?: string;

  /**
   * The slot attached to the NIC.
   */
  @visibility(Lifecycle.Read)
  slot?: string;

  /**
   * The switch attached to the NIC, if any.
   */
  @visibility(Lifecycle.Read)
  switchName?: string;

  /**
   * The type of NIC, physical, virtual, management.
   */
  @visibility(Lifecycle.Read)
  nicType?: string;

  /**
   * The VLAN ID of the physical NIC.
   */
  @visibility(Lifecycle.Read)
  vlanId?: string;

  /**
   * The status of NIC, up, disconnected.
   */
  @visibility(Lifecycle.Read)
  nicStatus?: string;

  /**
   * Describes the RDMA capability of the network adapter.
   */
  @visibility(Lifecycle.Read)
  rdmaCapability?: RdmaCapability = RdmaCapability.Disabled;
}

/**
 * List of switch details for edge device.
 */
model SwitchDetail {
  /**
   * The name of the switch.
   */
  @visibility(Lifecycle.Read)
  switchName?: string;

  /**
   * The type of the switch. e.g. external, internal.
   */
  @visibility(Lifecycle.Read)
  switchType?: string;

  /**
   * This represents extensions installed on virtualSwitch.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["extensionName"])
  extensions?: SwitchExtension[];
}

/**
 * This represents extensions installed on virtualSwitch.
 */
model SwitchExtension {
  /**
   * Unique identifier for virtualSwitch.
   */
  @visibility(Lifecycle.Read)
  switchId?: string;

  /**
   * This will show extension name for virtualSwitch.
   */
  @visibility(Lifecycle.Read)
  extensionName?: string;

  /**
   * This represents whether extension is enabled on virtualSwitch.
   */
  @visibility(Lifecycle.Read)
  extensionEnabled?: boolean;
}

/**
 * The HostNetwork of a cluster.
 */
model HciEdgeDeviceHostNetwork {
  /**
   * The network intents assigned to the network reference pattern used for the deployment. Each intent will define its own name, traffic type, adapter names, and overrides as recommended by your OEM.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["intentName"])
  intents?: HciEdgeDeviceIntents[];

  /**
   * List of StorageNetworks config to deploy AzureStackHCI Cluster.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["networkAdapterName"])
  storageNetworks?: HciEdgeDeviceStorageNetworks[];

  /**
   * Defines how the storage adapters between nodes are connected either switch or switch less.
   */
  @visibility(Lifecycle.Read)
  storageConnectivitySwitchless?: boolean;

  /**
   * Optional parameter required only for 3 Nodes Switchless deployments. This allows users to specify IPs and Mask for Storage NICs when Network ATC is not assigning the IPs for storage automatically.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  @visibility(Lifecycle.Read)
  enableStorageAutoIp?: boolean = false;
}

/**
 * The Intents of a cluster.
 */
model HciEdgeDeviceIntents {
  /**
   * Scope for host network intent.
   */
  @visibility(Lifecycle.Read)
  scope?: int64;

  /**
   * IntentType for host network intent.
   */
  @visibility(Lifecycle.Read)
  intentType?: int64;

  /**
   * IsComputeIntentSet for host network intent.
   */
  @visibility(Lifecycle.Read)
  isComputeIntentSet?: boolean;

  /**
   * IsStorageIntentSet for host network intent.
   */
  @visibility(Lifecycle.Read)
  isStorageIntentSet?: boolean;

  /**
   * IntentType for host network intent.
   */
  @visibility(Lifecycle.Read)
  isOnlyStorage?: boolean;

  /**
   * IsManagementIntentSet for host network intent.
   */
  @visibility(Lifecycle.Read)
  isManagementIntentSet?: boolean;

  /**
   * IsStretchIntentSet for host network intent.
   */
  @visibility(Lifecycle.Read)
  isStretchIntentSet?: boolean;

  /**
   * IsOnlyStretch for host network intent.
   */
  @visibility(Lifecycle.Read)
  isOnlyStretch?: boolean;

  /**
   * IsNetworkIntentType for host network intent.
   */
  @visibility(Lifecycle.Read)
  isNetworkIntentType?: boolean;

  /**
   * Name of the network intent you wish to create.
   */
  @visibility(Lifecycle.Read)
  intentName?: string;

  /**
   * Array of adapters used for the network intent.
   */
  @visibility(Lifecycle.Read)
  intentAdapters?: string[];

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  @visibility(Lifecycle.Read)
  overrideVirtualSwitchConfiguration?: boolean;

  /**
   * Set virtualSwitch ConfigurationOverrides for cluster.
   */
  @visibility(Lifecycle.Read)
  virtualSwitchConfigurationOverrides?: HciEdgeDeviceVirtualSwitchConfigurationOverrides;

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  @visibility(Lifecycle.Read)
  overrideQosPolicy?: boolean;

  /**
   * Set QoS PolicyOverrides for cluster.
   */
  @visibility(Lifecycle.Read)
  qosPolicyOverrides?: QosPolicyOverrides;

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  @visibility(Lifecycle.Read)
  overrideAdapterProperty?: boolean;

  /**
   * Set Adapter PropertyOverrides for cluster.
   */
  @visibility(Lifecycle.Read)
  adapterPropertyOverrides?: HciEdgeDeviceAdapterPropertyOverrides;
}

/**
 * The VirtualSwitchConfigurationOverrides of a cluster.
 */
model HciEdgeDeviceVirtualSwitchConfigurationOverrides {
  /**
   * Enable IoV for Virtual Switch
   */
  @visibility(Lifecycle.Read)
  enableIov?: string;

  /**
   * Load Balancing Algorithm for Virtual Switch
   */
  @visibility(Lifecycle.Read)
  loadBalancingAlgorithm?: string;
}

/**
 * The StorageNetworks of a cluster.
 */
model HciEdgeDeviceStorageNetworks {
  /**
   * Name of the storage network.
   */
  @visibility(Lifecycle.Read)
  name?: string;

  /**
   * Name of the storage network adapter.
   */
  @visibility(Lifecycle.Read)
  networkAdapterName?: string;

  /**
   * ID specified for the VLAN storage network. This setting is applied to the network interfaces that route the storage and VM migration traffic.
   */
  @visibility(Lifecycle.Read)
  storageVlanId?: string;

  /**
   * List of Storage adapter physical nodes config to deploy AzureStackHCI Cluster.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  @identifiers(#["physicalNode"])
  storageAdapterIPInfo?: HciEdgeDeviceStorageAdapterIPInfo[];
}

/**
 * The StorageAdapter physical nodes of a cluster.
 */
model HciEdgeDeviceStorageAdapterIPInfo {
  /**
   * storage adapter physical node name.
   */
  @visibility(Lifecycle.Read)
  physicalNode?: string;

  /**
   * The IPv4 address assigned to each storage adapter physical node on your Azure Stack HCI cluster.
   */
  @visibility(Lifecycle.Read)
  ipv4Address?: string;

  /**
   * The SubnetMask address assigned to each storage adapter physical node on your Azure Stack HCI cluster.
   */
  @visibility(Lifecycle.Read)
  subnetMask?: string;
}

/**
 * OS configurations for HCI device.
 */
model HciOsProfile {
  /**
   * The boot type of the device. e.g. UEFI, Legacy etc
   */
  @visibility(Lifecycle.Read)
  bootType?: string;

  /**
   * Version of assembly present on device
   */
  @visibility(Lifecycle.Read)
  assemblyVersion?: string;
}

/**
 * Solution builder extension (SBE) deployment package information.
 */
model SbeDeploymentPackageInfo {
  /**
   * SBE deployment validation code.
   */
  @visibility(Lifecycle.Read)
  code?: string;

  /**
   * A detailed message that explains the SBE package validation result.
   */
  @visibility(Lifecycle.Read)
  message?: string;

  /**
   * This represents discovered update results for matching updates and store it as SBE manifest.
   */
  @visibility(Lifecycle.Read)
  sbeManifest?: string;
}

/**
 * Storage configurations for HCI device.
 */
model HciStorageProfile {
  /**
   * Number of storage disks in the device with $CanPool as true.
   */
  @visibility(Lifecycle.Read)
  poolableDisksCount?: int64;

  /**
   * List of storage disks on the device.
   */
  @added(Versions.v2026_04_30)
  @visibility(Lifecycle.Read)
  @identifiers(#["id"])
  disks?: EdgeDeviceDisks[];
}

/**
 * Represents a storage disk on the device.
 */
@added(Versions.v2026_04_30)
model EdgeDeviceDisks {
  /**
   * The unique identifier of the disk.
   */
  @visibility(Lifecycle.Read)
  id: string;

  /**
   * The size of the disk in bytes.
   */
  @visibility(Lifecycle.Read)
  sizeInBytes?: string;

  /**
   * The type of the disk. For example, S2D or SAN.
   */
  @visibility(Lifecycle.Read)
  type?: string;

  /** Model number of the hardware. */
  @added(Versions.v2026_04_30)
  @visibility(Lifecycle.Read)
  `model`?: string;

  /** The manufacturer of the disk. */
  @added(Versions.v2026_04_30)
  @visibility(Lifecycle.Read)
  manufacturer?: string;

  /** Indicates whether the manufacturer is supported. */
  @added(Versions.v2026_04_30)
  @visibility(Lifecycle.Read)
  isSupported?: boolean;
}

/**
 * Hardware configurations for HCI device.
 */
model HciHardwareProfile {
  /**
   * Process type of the device
   */
  @visibility(Lifecycle.Read)
  processorType?: string;
}

/**
 * Reported properties pushed from edge device.
 */
model ReportedProperties {
  /**
   * edge device state.
   */
  @visibility(Lifecycle.Read)
  deviceState?: DeviceState;

  /**
   * Extensions details for edge device.
   */
  @visibility(Lifecycle.Read)
  extensionProfile?: ExtensionProfile;

  /**
   * Most recent edge device sync timestamp in UTC.
   */
  @added(Versions.v2026_04_30)
  @visibility(Lifecycle.Read)
  lastSyncTimestamp?: utcDateTime;

  /**
   * CVM support details for edge device.
   */
  @added(Versions.v2027_01_01)
  @visibility(Lifecycle.Read)
  confidentialVmProfile?: ConfidentialVmProfile;
}

////////////////////////////////////////////////////////////////
//////////////////////Confidential VM //////////////////////
////////////////////////////////////////////////////////////////

/**
 * Represents the Confidential Virtual Machine (CVM) support intent and current status for the cluster resource.
 */
@added(Versions.v2027_01_01)
model ConfidentialVmProperties {
  /**
   * Captures the customer's intent to enable or disable CVM support on the cluster, either during initial deployment (Day-0) or at a later stage (Day-N).
   */
  @visibility(Lifecycle.Read)
  confidentialVmIntent?: ConfidentialVmIntent = ConfidentialVmIntent.Disable;

  /**
   * Captures the current status of CVM support on the cluster.
   */
  @visibility(Lifecycle.Read)
  confidentialVmStatus?: ConfidentialVmStatus = ConfidentialVmStatus.Disabled;

  /**
   * Additional context about CVM support on the cluster, such as reasons for partial enablement or hardware constraints.
   */
  @visibility(Lifecycle.Read)
  confidentialVmStatusSummary?: string;
}

/**
 * Captures the customer's intent to enable or disable Confidential Virtual Machine (CVM) support on the cluster, either during initial deployment (Day-0) or at a later stage (Day-N).
 */
@added(Versions.v2027_01_01)
union ConfidentialVmIntent {
  string,

  /**
   * Indicates that the customer intends to enable CVM support on the cluster.
   */
  Enable: "Enable",

  /**
   * Indicates that the customer intends to disable CVM support on the cluster.
   */
  Disable: "Disable",
}

/**
 * Captures the current status of Confidential Virtual Machine (CVM) support on the cluster.
 */
@added(Versions.v2027_01_01)
union ConfidentialVmStatus {
  string,

  /**
   * CVM support is fully enabled on the cluster. All nodes are CVM capable.
   */
  Enabled: "Enabled",

  /**
   * CVM support is partially enabled. At least one node in the cluster is CVM capable.
   */
  PartiallyEnabled: "PartiallyEnabled",

  /**
   * CVM support is disabled. None of the nodes in the cluster are CVM capable.
   */
  Disabled: "Disabled",
}

/**
 * Represents the Confidential Virtual Machine (CVM) configuration status for an edge device. It includes the current IGVM support state and detailed component-level status information.
 */
@added(Versions.v2027_01_01)
model ConfidentialVmProfile {
  /**
   * Indicates whether Independent Guest Virtual Machine (IGVM) support is available on the device. This will be 'Enabled' if the device supports CVMs, 'Disabled' if not, and 'Unknown' if the status cannot be determined.
   */
  @visibility(Lifecycle.Read)
  igvmStatus?: IgvmStatus;

  /**
   * Provides detailed status entries for IGVM-related components, including deployment status, compatibility checks, and error diagnostics.
   */
  @Azure.ResourceManager.identifiers(#["code"])
  statusDetails?: IgvmStatusDetail[];
}

/**
 * Provides component-level status information related to IGVM enablement on the device.
 */
@added(Versions.v2027_01_01)
model IgvmStatusDetail {
  /**
   * A machine-readable status code indicating the result or condition of a specific IGVM-related check or operation.
   */
  @visibility(Lifecycle.Read)
  code?: string;

  /**
   * A human-readable message providing context or explanation for the associated status code.
   */
  @visibility(Lifecycle.Read)
  message?: string;
}

/**
 * Represents the IGVM support status for the device.
 */
@added(Versions.v2027_01_01)
union IgvmStatus {
  string,

  /**
   * The IGVM status could not be determined due to a query failure or inconsistent system state.
   */
  Unknown: "Unknown",

  /**
   * IGVM support is enabled, indicating that confidential VM features are available on this device.
   */
  Enabled: "Enabled",

  /**
   * IGVM status is disabled, indicating that confidential VM features are not supported on this device.
   */
  Disabled: "Disabled",
}

////////////////////////////////////////////////////////////////
/////////////Software Defined Networking (SDN) Models //////////
////////////////////////////////////////////////////////////////

/**
 * Represents the Software Defined Networking (SDN) configuration state of the Azure Stack HCI cluster.
 */
@added(Versions.v2026_10_01)
model ClusterSdnProperties {
  ...SdnProperties;

  /**
   * Indicates whether Software Defined Networking (SDN) integration should be enabled or disabled for this deployment.
   */
  @visibility(Lifecycle.Read)
  sdnIntegrationIntent?: SdnIntegrationIntent;
}

/**
 * Indicates whether Software Defined Networking (SDN) integration should be enabled or disabled for this deployment.
 */
@added(Versions.v2026_10_01)
union SdnIntegrationIntent {
  string,

  /**
   * Enable SDN integration for the deployment.
   */
  Enable: "Enable",

  /**
   * Disable SDN integration for the deployment.
   */
  Disable: "Disable",
}

/**
 * Represents the Software Defined Networking (SDN) configuration state.
 */
@added(Versions.v2026_10_01)
model SdnProperties {
  /**
   * Indicates the current Software Defined Networking (SDN) status of the resource, which may be an individual device or a cluster.
   */
  @visibility(Lifecycle.Read)
  sdnStatus?: SdnStatus;

  /**
   * The fully qualified domain name (FQDN) associated with the SDN deployment. This value is propagated from the Device Management Extension to the cluster resource. It is typically in the format `<sdnPrefix>-nc.<domain>` when SDN is enabled. May be null or absent in unsupported or disabled states.
   */
  @visibility(Lifecycle.Read)
  sdnDomainName?: string;

  /**
   * Represents the API address for the SDN deployment.
   */
  @visibility(Lifecycle.Read)
  sdnApiAddress?: string;
}

/**
 * Indicates the current Software Defined Networking (SDN) status of the resource, which may be an individual device or a cluster.
 */
@added(Versions.v2026_10_01)
union SdnStatus {
  string,

  /**
   * The SDN status could not be determined due to a failure in querying the SDN API service. This may occur if the query script fails or if the system is in an inconsistent state. The domain name will be null in this case.
   */
  Unknown: "Unknown",

  /**
   * SDN is not enabled on the resource. The domain name will be null. This is the default state when SDN has not been configured.
   */
  Disabled: "Disabled",

  /**
   * SDN is successfully enabled on the resource. The domain name will be populated in the format `<sdnPrefix>-nc.<domain>`. Customers may need to manage DNS settings to ensure proper resolution.
   */
  Enabled: "Enabled",
}

/**
 * Properties for configuring SDN integration intent for the cluster.
 */
@added(Versions.v2026_10_01)
model HciConfigureSdnIntegrationJobProperties extends ClusterJobProperties {
  /** ClusterJob Type to support polymorphic resource. */
  jobType: HciJobType.ConfigureSdnIntegration;

  /**
   * Defines the customer's intent for configuring SDN integration
   */
  sdnIntegrationIntent: SdnIntegrationIntent;

  /**
   * A string identifier used to construct the Network Controller (NC) REST resource name. This prefix helps group and distinguish SDN-managed network components and must follow specific formatting rules.
   */
  @maxLength(8)
  @pattern("^(?!.*--)(?!.*-$)[A-Za-z0-9-]{1,8}$")
  sdnPrefix?: string;
}

/**
 * Defines the customer's intent for updating confidential VM properties
 */
@added(Versions.v2027_01_01)
model HciConfigureCvmJobProperties extends ClusterJobProperties {
  /** ClusterJob Type to support polymorphic resource. */
  jobType: HciJobType.ConfigureCVM;

  /**
   * Defines the customer's intent for updating confidential VM properties
   */
  confidentialVmIntent: ConfidentialVmIntent;
}

////////////////////////////////////////////////////////////////
////////////////////// Add Server Job Models ///////////////////
////////////////////////////////////////////////////////////////

/** Details of servers to be added to the cluster. */
@added(Versions.v2026_10_01)
model AddServerJobServerDetails {
  /** Name of server to be added to cluster. */
  serverName: string;

  /** Ip address of server to be added to cluster. */
  hostIpv4Address: string;

  /** Local availability zone name of server to be added to rack aware cluster. */
  localAvailabilityZoneName?: string;

  /** Azure resource id of machine part of cluster for which job will be triggered. */
  serverResourceId: Azure.Core.armResourceIdentifier;
}

/** Properties for adding a server in the cluster. */
@added(Versions.v2026_10_01)
model HciAddServerJobProperties extends ClusterJobProperties {
  /** ClusterJob Type to support polymorphic resource. */
  jobType: HciJobType.AddServer;

  /** Details of servers to be added to the cluster. */
  @Azure.ResourceManager.identifiers(#[])
  addServerJobServerDetails: AddServerJobServerDetails[];

  /** List of protected parameters to pass to trigger the job for the cluster. */
  @Azure.ResourceManager.identifiers(#["secretName"])
  secrets?: EceDeploymentSecrets[];
}

////////////////////////////////////////////////////////////////
////////////////////// Repair Server Job Models ////////////////
////////////////////////////////////////////////////////////////

/** Details of servers to be repaired in the cluster. */
@added(Versions.v2026_10_01)
model RepairServerJobServerDetails {
  /** Name of server to be repaired in cluster. */
  serverName: string;

  /** Azure resource id of Arc machine part of cluster for which job will be triggered. */
  serverResourceId: Azure.Core.armResourceIdentifier;
}

/** Properties for repairing a server in the cluster. */
@added(Versions.v2026_10_01)
model HciRepairServerJobProperties extends ClusterJobProperties {
  /** ClusterJob Type to support polymorphic resource. */
  jobType: HciJobType.RepairServer;

  /** Details of servers to be repaired in the cluster. */
  @Azure.ResourceManager.identifiers(#[])
  repairServerJobServerDetails: RepairServerJobServerDetails[];

  /** List of protected parameters to pass to trigger job for cluster. */
  @Azure.ResourceManager.identifiers(#["secretName"])
  secrets?: EceDeploymentSecrets[];
}

/** Properties for synchronizing the cluster volumes. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model HciSyncVolumeJobProperties extends ClusterJobProperties {
  /** Cluster job type for synchronizing the cluster volumes. */
  jobType: HciJobType.SyncVolume;
}

////////////////////////////////////////////////////////////////
////////////////////// Device Pool Models //////////////////////
////////////////////////////////////////////////////////////////

/**
 * Request for Add/Remove Devices to the pool.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ListOfDevicesRequest {
  /**
   * List of resource ids of the devices to be modified
   */
  devices: Azure.Core.armResourceIdentifier[];
}

/**
 * Request for claiming devices of the pool.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ClaimDeviceRequest {
  /**
   * List of resource ids of the devices to be modified
   */
  devices: Azure.Core.armResourceIdentifier[];

  /**
   * Identifier of the group the device belongs to.
   */
  claimedBy?: string;
}

/**
 * Request for releasing devices of the pool.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ReleaseDeviceRequest {
  /**
   * List of resource ids of the devices to be modified
   */
  devices: Azure.Core.armResourceIdentifier[];
}

/**
 * Properties for device pool.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model DevicePoolProperties {
  /**
   * The provisioning state of a resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Unique, immutable resource id.
   */
  @visibility(Lifecycle.Read)
  cloudId?: string;

  /**
   * List of machines in device pool.
   */
  @Azure.ResourceManager.identifiers(#[])
  devices?: DeviceDetail[];

  /**
   * Custom Location Resource Id for the pool
   */
  @visibility(Lifecycle.Read)
  customLocationResourceId?: Azure.Core.armResourceIdentifier;

  /**
   * Custom Location Name for the pool, default: <DevicePoolName>-CL
   */
  customLocationName?: string;

  /**
   * Managed resource group name for the pool
   */
  managedResourceGroup?: string;

  /**
   * operation status details for device pool.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  operationDetails?: OperationDetail[];
}

/**
 * Properties for patching Device Pool.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model DevicePoolPatch {
  ...Azure.ResourceManager.Foundations.ArmTagsProperty;
  ...Azure.ResourceManager.ManagedServiceIdentityProperty;
}

/**
 * Device details.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model DeviceDetail {
  /**
   * Resource Id of the device.
   */
  deviceResourceId?: Azure.Core.armResourceIdentifier;

  /**
   * Identifier of the group the device belongs to.
   */
  @visibility(Lifecycle.Read)
  claimedBy?: string;
}

////////////////////////////////////////////////////////////////
////////////////////// Edge machine Models //////////////////////
////////////////////////////////////////////////////////////////

/**
 * Edge Machine Kind.
 */
@added(Versions.v2026_10_01)
union EdgeMachineKind {
  string,

  /**
   * EdgeMachine resource created using Zero-touch provisioning.
   */
  Standard: "Standard",

  /**
   * EdgeMachine resource created for brownfield HCI customers without zero touch provisioning.
   */
  Dedicated: "Dedicated",
}

/**
 * Properties for edge machine.
 */
@added(Versions.v2026_10_01)
model EdgeMachineProperties {
  /**
   * Edge Machine type.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  edgeMachineKind?: EdgeMachineKind;

  /**
   * The provisioning state of a resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Unique, immutable resource id.
   */
  @visibility(Lifecycle.Read)
  cloudId?: string;

  /**
   * Optional property to create arc machine in custom resource group.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  arcMachineResourceGroupId?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Resources/resourceGroups";
    }
  ]>;

  /**
   * Arc machine instance resource id.
   */
  arcMachineResourceId?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.HybridCompute/machines";
    }
  ]>;

  /**
   * Lifecycle details of the resource
   */
  @visibility(Lifecycle.Read)
  lifecycleDetails?: LifecycleDetails;

  /**
   * Link to Arc Gateway ARM resource Id
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  arcGatewayResourceId?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.HybridCompute/gateways";
    }
  ]>;

  /**
   * Service fetches common configuration from site.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  siteDetails?: SiteDetails;

  /**
   * Ownership voucher details for provisioned machine.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  ownershipVoucherDetails?: OwnershipVoucherDetails;

  /**
   * Details for device provisioning.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  provisioningDetails?: ProvisioningDetails;

  /**
   * A machine can only be assigned to single device pool
   */
  @visibility(Lifecycle.Read)
  devicePoolResourceId?: string;

  /**
   * OS configuration status details
   */
  @visibility(Lifecycle.Read)
  machineState?: EdgeMachineState;

  /**
   * machine connectivity status
   */
  @visibility(Lifecycle.Read)
  connectivityStatus?: EdgeMachineConnectivityStatus;

  /**
   * Tracks the ID of the consuming resource, setting the machine as in-use.
   */
  @visibility(Lifecycle.Read)
  claimedBy?: string;

  /**
   * Reported properties for edge machine.
   */
  @visibility(Lifecycle.Read)
  reportedProperties?: EdgeMachineReportedProperties;

  /**
   * operation status details for edge machine.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  operationDetails?: OperationDetail[];

  /**
   * Last time data updated to service.
   */
  @visibility(Lifecycle.Read)
  lastSyncTimestamp?: utcDateTime;
}

/**
 * Model for patching edge machine.
 */
@added(Versions.v2026_10_01)
model EdgeMachinePatch {
  ...Azure.ResourceManager.Foundations.ArmTagsProperty;
  ...Azure.ResourceManager.ManagedServiceIdentityProperty;
}

/**
 * The validate request for Edge Machine.
 */
@added(Versions.v2026_10_01)
model EdgeMachineValidateRequest {
  /**
   * Machine Ids against which, current machine has to be validated.
   */
  edgeMachineIds: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.AzureStackHCI/edgeMachines";
    }
  ]>[];

  /**
   * Additional info required for validation.
   */
  additionalInfo?: string;
}

/**
 * The validate response for Edge Machine.
 */
@added(Versions.v2026_10_01)
model EdgeMachineValidateResponse {
  /**
   * Edge machine validation status.
   */
  @visibility(Lifecycle.Read)
  status?: string;
}

/**
 * Details for device provisioning.
 */
@added(Versions.v2026_10_01)
model ProvisioningDetails {
  /**
   * Operating system profile.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  osProfile: OsProvisionProfile;

  /**
   * User configuration.
   */
  @minItems(1)
  @Azure.ResourceManager.identifiers(#["userName"])
  userDetails?: UserDetails[];
}

////////////////////////////////////////////////////////////////
//////////////// Edge Machine SSH Certificate Models ////////////
////////////////////////////////////////////////////////////////

/**
 * Shared request for the role-specific SSH actions. The endpoint selects the role.
 * The current placeholder implementation validates only the required nonblank public
 * key and the duration range; username derivation and validity defaults describe
 * intended issuance behavior and are not implemented yet.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model EdgeMachineSshCertificateRequest {
  /** Required nonblank SSH public key in OpenSSH format. */
  userPublicKey: string;

  /**
   * Requested SSH username. Intended to be derived from the public-key comment
   * when omitted; derivation is not implemented in the placeholder endpoints.
   */
  username?: string;

  /** Requested validity duration in hours. */
  @minValue(1)
  @maxValue(8)
  durationInHours: int32;

  /**
   * Requested validity start. Intended to default to current UTC time when omitted;
   * this default is not implemented in the placeholder endpoints.
   */
  validFrom?: utcDateTime;

  /**
   * Requested expiry. Intended to be derived from durationInHours when omitted;
   * this default is not implemented in the placeholder endpoints.
   */
  validTo?: utcDateTime;
}

/**
 * Intended success response for the role-specific SSH certificate actions.
 * Issuance is not implemented; the current endpoints return HTTP 501 without a body.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model EdgeMachineSshCertificateResponse {
  /** SSH username authorized by the signatures. */
  @visibility(Lifecycle.Read)
  username: string;

  /** SSH role selected by the certificate action. */
  @visibility(Lifecycle.Read)
  role: string;

  /** Start of the issued authorization validity period. */
  @visibility(Lifecycle.Read)
  validFrom: utcDateTime;

  /** Expiry of the issued authorization validity period. */
  @visibility(Lifecycle.Read)
  validTo: utcDateTime;

  /** User SSH authorization signatures in JSON Web Signature format. */
  @secret
  @visibility(Lifecycle.Read)
  userSshJsonWebSignature: string[];
}

////////////////////////////////////////////////////////////////
//////////// Edge Machine SSH Trust Anchor Models ///////////////
////////////////////////////////////////////////////////////////

/** SSH trust anchor public keys for an edge machine. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model EdgeMachineSshTrustAnchorResponse {
  /** SSH public keys in OpenSSH public-key format. Multiple key algorithms are supported. */
  @visibility(Lifecycle.Read)
  publicKeys: string[];
}

/**
 * Details for ownership voucher.
 */
@added(Versions.v2026_10_01)
model OwnershipVoucherDetails {
  /**
   * Ownership voucher in base64 encoded format
   */
  @secret
  ownershipVoucher: string;

  /**
   * Owner key type
   */
  ownerKeyType: OwnerKeyType;

  /**
   * Ownership Voucher Validation Details
   */
  @visibility(Lifecycle.Read)
  validationDetails?: OwnershipVoucherValidationDetails;
}

/**
 * Type of owner key in the voucher
 */
@added(Versions.v2026_10_01)
union OwnerKeyType {
  string,

  /**
   * Owner is Microsoft managed key
   */
  MicrosoftManaged: "MicrosoftManaged",
}

/**
 * operation detail.
 */
@added(Versions.v2026_10_01)
model OperationDetail {
  /**
   * operation name.
   */
  @visibility(Lifecycle.Read)
  name?: string;

  /**
   * operation id.
   */
  @visibility(Lifecycle.Read)
  id?: string;

  /**
   * operation type.
   */
  @visibility(Lifecycle.Read)
  type?: string;

  /**
   * operation resource id.
   */
  @visibility(Lifecycle.Read)
  resourceId?: armResourceIdentifier;

  /**
   * operation description.
   */
  @visibility(Lifecycle.Read)
  description?: string;

  /**
   * operation status.
   */
  @visibility(Lifecycle.Read)
  status?: string;

  /**
   * error details.
   */
  @visibility(Lifecycle.Read)
  error?: Azure.ResourceManager.Foundations.ErrorDetail;
}

/**
 * Overall connectivity status for the machine resource.
 */
@added(Versions.v2026_10_01)
union EdgeMachineConnectivityStatus {
  string,

  /**
   * The connectivity status of the machine resource is not specified.
   */
  NotSpecified: "NotSpecified",

  /**
   * The machine resource is disconnected.
   */
  Disconnected: "Disconnected",

  /**
   * The machine resource is connected.
   */
  Connected: "Connected",
}

/**
 * Summary lifecycle status for a resource.
 */
@added(Versions.v2026_10_01)
model LifecycleStatus {
  /**
   * Overall lifecycle status of the edge machine.
   */
  @visibility(Lifecycle.Read)
  status: EdgeMachineLifecycleStatus;

  /**
   * Depicts what is the current ongoing stage.
   */
  @visibility(Lifecycle.Read)
  stage?: string;

  /**
   * Last time the lifecycle status was updated.
   */
  @visibility(Lifecycle.Read)
  lastUpdatedUtc: utcDateTime;

  /**
   * Message to provide more details on lifecycle status, especially in case of failures.
   */
  @visibility(Lifecycle.Read)
  message?: string;

  /**
   * Recommended steps to resolve failures.
   */
  @visibility(Lifecycle.Read)
  recommendedSteps?: string[];
}

/**
 * Lifecycle stage details for a resource.
 */
@added(Versions.v2026_10_01)
model LifecycleStage {
  /**
   * Name of the stage.
   */
  @visibility(Lifecycle.Read)
  name: string;

  /**
   * Description of the stage.
   */
  @visibility(Lifecycle.Read)
  description: string;

  /**
   * Status of the stage.
   */
  @visibility(Lifecycle.Read)
  status: LifecycleOperationStatus;

  /**
   * Start time of the stage.
   */
  @visibility(Lifecycle.Read)
  startTimeUtc?: utcDateTime;

  /**
   * End time of the stage.
   */
  @visibility(Lifecycle.Read)
  endTimeUtc?: utcDateTime;

  /**
   * Last time the stage was updated.
   */
  @visibility(Lifecycle.Read)
  lastUpdatedUtc?: utcDateTime;

  /**
   * Error details.
   */
  @visibility(Lifecycle.Read)
  error?: Azure.ResourceManager.CommonTypes.ErrorDetail;

  /**
   * Sub-stages for this stage.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["name"])
  subStages?: LifecycleStage[];
}

/**
 * Overall Lifecycle details for a resource.
 */
@added(Versions.v2026_10_01)
model LifecycleDetails {
  /**
   * Overall lifecycle status of the edge machine.
   */
  @visibility(Lifecycle.Read)
  lifecycleStatus?: LifecycleStatus;

  /**
   * List of lifecycle stages for the edge machine.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["name"])
  lifecycleStages: LifecycleStage[];
}

/**
 * Site Details consists of common configurations.
 */
@added(Versions.v2026_10_01)
model SiteDetails {
  /**
   * Site resource Id to be set during Edge Machine resource creation.
   */
  siteResourceId: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Edge/sites";
    }
  ]>;

  /**
   * Edge Device configuration received from site common configuration.
   */
  deviceConfiguration?: TargetDeviceConfiguration;
}

/**
 * OS State
 */
@added(Versions.v2026_10_01)
union EdgeMachineState {
  string,

  /**
   * Created when EdgeMachine resource created
   */
  Created: "Created",

  /**
   * EdgeMachine state during device discovery and registration
   */
  Registering: "Registering",

  /**
   * EdgeMachine state when machine configured with restricted OS and not provisioned to deploy workloads
   */
  Unpurposed: "Unpurposed",

  /**
   * EdgeMachine state when transitioning from initial OS to target OS
   */
  Transitioning: "Transitioning",

  /**
   * EdgeMachine state when machine configured with target OS to deploy workloads
   */
  Purposed: "Purposed",

  /**
   * EdgeMachine state when OS updates are in-progress
   */
  Updating: "Updating",

  /**
   * EdgeMachine state when transitioning from target OS to restricted OS
   */
  Resetting: "Resetting",

  /**
   * EdgeMachine failed state and only option to recover is to re-provisioning machine
   */
  Failed: "Failed",

  /**
   * Preparing EdgeMachine
   */
  Preparing: "Preparing",
}

/**
 * Reported properties for edge machine.
 */
@added(Versions.v2026_10_01)
model EdgeMachineReportedProperties {
  /**
   * Last time data reported.
   */
  @visibility(Lifecycle.Read)
  lastUpdated?: utcDateTime;

  /**
   * Network details for edge machine.
   */
  @visibility(Lifecycle.Read)
  networkProfile?: EdgeMachineNetworkProfile;

  /**
   * OS Properties for edge machine.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  @visibility(Lifecycle.Read)
  osProfile?: OsProfile;

  /**
   * Hardware related information for edge machine.
   */
  @visibility(Lifecycle.Read)
  hardwareProfile?: HardwareProfile;

  /**
   * Storage related information for edge machine.
   */
  @visibility(Lifecycle.Read)
  storageProfile?: StorageProfile;

  /**
   * Solution builder extension (SBE) deployment package information.
   */
  @visibility(Lifecycle.Read)
  sbeDeploymentPackageInfo?: SbeDeploymentPackageInfo;

  /**
   * Extension details for edge machine.
   */
  @visibility(Lifecycle.Read)
  extensionProfile?: ExtensionProfile;

  /**
   * CVM (Confidential VM) support details for the edge machine.
   */
  @added(Versions.v2027_01_01)
  @visibility(Lifecycle.Read)
  confidentialVmProfile?: ConfidentialVmProfile;

  /**
   * Read-only Hyper-V VM inventory reported by the device management extension for VMs visible on this node.
   */
  @visibility(Lifecycle.Read)
  @Azure.ResourceManager.identifiers(#["workloadId"])
  workloadInventory?: EdgeMachineWorkloadInventoryItem[];

  /**
   * Last time the device management extension refreshed the local Hyper-V workload inventory.
   */
  @visibility(Lifecycle.Read)
  workloadInventoryLastUpdated?: utcDateTime;

  /**
   * Storage fabric initiator ports (iSCSI or Fibre Channel) discovered on the edge machine.
   */
  @added(Versions.v2026_10_01)
  @visibility(Lifecycle.Read)
  @Azure.ResourceManager.identifiers(#[])
  storageInitiators?: StorageInitiator[];
}

/**
 * A storage fabric initiator port (iSCSI or Fibre Channel) discovered on the edge machine.
 */
@added(Versions.v2026_10_01)
model StorageInitiator {
  /**
   * Transport type of the initiator port.
   */
  @visibility(Lifecycle.Read)
  initiatorType: StorageInitiatorType;

  /**
   * Node identifier of the initiator. IQN for iSCSI or node WWN (WWNN) for Fibre Channel. Corresponds to the NodeAddress reported by Get-InitiatorPort.
   */
  @visibility(Lifecycle.Read)
  initiatorIdentifier: string;

  /**
   * Fibre Channel port World Wide Name (WWPN). Populated for FibreChannel initiators only; corresponds to the PortAddress reported by Get-InitiatorPort.
   */
  @visibility(Lifecycle.Read)
  portWorldWideName?: string;

  /**
   * Name of the Ethernet adapter the iSCSI initiator is bound to. Populated for iSCSI initiators only; matches EdgeMachineNicDetail.adapterName.
   */
  @visibility(Lifecycle.Read)
  ethernetAdapterName?: string;

  /**
   * MAC address of the Ethernet adapter the iSCSI initiator is bound to. Populated for iSCSI initiators only; matches EdgeMachineNicDetail.macAddress.
   */
  @visibility(Lifecycle.Read)
  ethernetAdapterMacAddress?: string;

  /**
   * Operational status of the initiator port as reported by the host. Corresponds to OperationalStatus from Get-InitiatorPort.
   */
  @visibility(Lifecycle.Read)
  operationalStatus?: string;
}

/**
 * Transport type of a storage fabric initiator port on the edge machine.
 */
@added(Versions.v2026_10_01)
union StorageInitiatorType {
  string,

  /**
   * iSCSI initiator. The initiator identifier is an IQN (iSCSI Qualified Name).
   */
  iSCSI: "iSCSI",

  /**
   * Fibre Channel initiator. The initiator identifier is the node WWN (WWNN); the port is identified by its WWPN.
   */
  FibreChannel: "FibreChannel",

  /**
   * The initiator transport type could not be determined.
   */
  Unknown: "Unknown",
}

/**
 * Represents a single workload (Hyper-V VM) inventory entry reported by the device management extension running on the edge machine.
 */
@added(Versions.v2026_10_01)
model EdgeMachineWorkloadInventoryItem {
  /**
   * Stable device-reported workload identifier, such as the Hyper-V VM ID when available.
   */
  @visibility(Lifecycle.Read)
  workloadId?: string;

  /**
   * Hyper-V VM name.
   */
  @visibility(Lifecycle.Read)
  name?: string;

  /**
   * Optional ARM resource ID when the service can map the local VM to an ARM resource.
   */
  @visibility(Lifecycle.Read)
  resourceId?: Azure.Core.armResourceIdentifier;

  /**
   * Workload type. For v1 this should be VirtualMachine.
   */
  @visibility(Lifecycle.Read)
  workloadType?: string;

  /**
   * Hyper-V VM state reported by the node.
   */
  @visibility(Lifecycle.Read)
  state?: string;

  /**
   * Configured virtual processor count from Hyper-V.
   */
  @visibility(Lifecycle.Read)
  virtualProcessorCount?: string;

  /**
   * Maximum memory the VM can consume, in bytes.
   */
  @visibility(Lifecycle.Read)
  memoryInBytes?: string;
}

/**
 * NetworkProfile of edge machine.
 */
@added(Versions.v2026_10_01)
model EdgeMachineNetworkProfile {
  /**
   * List of Network Interface Card (NIC) Details of edge machine.
   */
  @visibility(Lifecycle.Read)
  @Azure.ResourceManager.identifiers(#["adapterName"])
  nicDetails?: EdgeMachineNicDetail[];

  /**
   * List of switch Details of edge machine.
   */
  @visibility(Lifecycle.Read)
  @Azure.ResourceManager.identifiers(#["switchName"])
  switchDetails?: SwitchDetail[];

  /**
   * HostNetwork configuration reported for the edge machine.
   */
  @visibility(Lifecycle.Read)
  hostNetwork?: EdgeMachineHostNetwork;

  /**
   * Software Defined Networking (SDN) properties reported for the edge machine.
   */
  @visibility(Lifecycle.Read)
  sdnProperties?: SdnProperties;
}

/**
 * Network Interface Card (NIC) Details of edge machine.
 */
@added(Versions.v2026_10_01)
model EdgeMachineNicDetail {
  /**
   * Adapter Name of NIC
   */
  @visibility(Lifecycle.Read)
  adapterName?: string;

  /**
   * Interface Description of NIC
   */
  @visibility(Lifecycle.Read)
  interfaceDescription?: string;

  /**
   * Component Id of NIC
   */
  @visibility(Lifecycle.Read)
  componentId?: string;

  /**
   * Driver Version of NIC
   */
  @visibility(Lifecycle.Read)
  driverVersion?: string;

  /**
   * Subnet Mask of NIC
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  @visibility(Lifecycle.Read)
  ip4Address?: string;

  /**
   * Subnet Mask of NIC
   */
  @visibility(Lifecycle.Read)
  subnetMask?: string;

  /**
   * Default Gateway of NIC
   */
  @visibility(Lifecycle.Read)
  defaultGateway?: string;

  /**
   * DNS Servers for NIC
   */
  @visibility(Lifecycle.Read)
  dnsServers?: string[];

  /**
   * Default Isolation of Management NIC
   */
  @visibility(Lifecycle.Read)
  defaultIsolationId?: string;

  /**
   * MAC address information of NIC.
   */
  @visibility(Lifecycle.Read)
  macAddress?: string;

  /**
   * The slot attached to the NIC.
   */
  @visibility(Lifecycle.Read)
  slot?: string;

  /**
   * The switch attached to the NIC, if any.
   */
  @visibility(Lifecycle.Read)
  switchName?: string;

  /**
   * The type of NIC, physical, virtual, management.
   */
  @visibility(Lifecycle.Read)
  nicType?: string;

  /**
   * The VLAN ID of the physical NIC.
   */
  @visibility(Lifecycle.Read)
  vlanId?: string;

  /**
   * The status of NIC, up, disconnected.
   */
  @visibility(Lifecycle.Read)
  nicStatus?: string;

  /**
   * Describes the RDMA capability of the network adapter.
   */
  @visibility(Lifecycle.Read)
  rdmaCapability?: RdmaCapability = RdmaCapability.Disabled;
}

/**
 * OS configurations for HCI device.
 */
@added(Versions.v2026_10_01)
model OsProfile {
  /**
   * The boot type of the device. e.g. UEFI, Legacy etc
   */
  @visibility(Lifecycle.Read)
  bootType?: string;

  /**
   * Version of assembly present on device
   */
  @visibility(Lifecycle.Read)
  assemblyVersion?: string;

  /**
   * OS type (“windows", “linux”)
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  @visibility(Lifecycle.Read)
  osType?: string;

  /**
   * OS SKU (e.g., “ Microsoft Azure Linux ROE“, “Azure Stack HCI", "Microsoft Azure Linux 3.0")
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  @visibility(Lifecycle.Read)
  osSku?: string;

  /**
   * OS Version
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  @visibility(Lifecycle.Read)
  osVersion?: string;

  /**
   * OS Build Number
   */
  @visibility(Lifecycle.Read)
  buildNumber?: string;

  /**
   * OS Base Image Version
   */
  @visibility(Lifecycle.Read)
  baseImageVersion?: string;

  /**
   * OS Image Version
   */
  @visibility(Lifecycle.Read)
  imageVersion?: string;
}

/**
 * Hardware profile for the machine
 */
@added(Versions.v2026_10_01)
model HardwareProfile {
  /**
   * Number of cpu cores in the machine
   */
  @visibility(Lifecycle.Read)
  cpuCores?: int64;

  /**
   * Number of cpu sockets in the machine
   */
  @visibility(Lifecycle.Read)
  cpuSockets?: int64;

  /**
   * Memory capacity of the machine
   */
  @visibility(Lifecycle.Read)
  memoryCapacityInGb?: int64;

  /**
   * Model info of the machine
   */
  @visibility(Lifecycle.Read)
  `model`?: string;

  /**
   * manufacturer info of the machine
   */
  @visibility(Lifecycle.Read)
  manufacturer?: string;

  /**
   * Serial number of the machine
   */
  @visibility(Lifecycle.Read)
  serialNumber?: string;

  /**
   * Process type of the machine
   */
  @visibility(Lifecycle.Read)
  processorType?: string;

  /**
   * CPU architecture of the machine, for example amd64 or arm64.
   */
  @added(Versions.v2026_10_01)
  @visibility(Lifecycle.Read)
  architecture?: Architecture;

  /**
   * Number of logical (SMT/hyper-threaded) cores in the machine, synchronized from Arc Machine DetectedProperties.
   */
  @added(Versions.v2027_01_01)
  @visibility(Lifecycle.Read)
  logicalCoreCount?: int64;
}

/**
 * StorageProfile of edge machine.
 */
@added(Versions.v2026_10_01)
model StorageProfile {
  /**
   * Number of storage disks in the device with $CanPool as true.
   */
  @visibility(Lifecycle.Read)
  poolableDisksCount?: int64;

  /**
   * Local availability zone name assigned to this edge machine after a ConfigureLocalAvailabilityZone job succeeds.
   */
  @added(Versions.v2027_01_01)
  @visibility(Lifecycle.Read)
  localAvailabilityZoneName?: string;
}

/**
 * HostNetwork configuration reported for the edge machine.
 */
@added(Versions.v2026_10_01)
model EdgeMachineHostNetwork {
  /**
   * The network intents assigned to the network reference pattern used for the deployment. Each intent will define its own name, traffic type, adapter names, and overrides as recommended by your OEM.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["intentName"])
  intents?: EdgeMachineHostNetworkIntent[];

  /**
   * List of StorageNetworks config to deploy AzureStackHCI Cluster.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["networkAdapterName"])
  storageNetworks?: EdgeMachineStorageNetwork[];

  /**
   * Defines how the storage adapters between nodes are connected either switch or switch less.
   */
  @visibility(Lifecycle.Read)
  storageConnectivitySwitchless?: boolean;

  /**
   * Optional parameter required only for 3 Nodes Switchless deployments. This allows users to specify IPs and Mask for Storage NICs when Network ATC is not assigning the IPs for storage automatically.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  @visibility(Lifecycle.Read)
  enableStorageAutoIp?: boolean = false;
}

/**
 * The network intent reported for the edge machine.
 */
@added(Versions.v2026_10_01)
model EdgeMachineHostNetworkIntent {
  /**
   * Scope for host network intent.
   */
  @visibility(Lifecycle.Read)
  scope?: int64;

  /**
   * IntentType for host network intent.
   */
  @visibility(Lifecycle.Read)
  intentType?: int64;

  /**
   * IsComputeIntentSet for host network intent.
   */
  @visibility(Lifecycle.Read)
  isComputeIntentSet?: boolean;

  /**
   * IsStorageIntentSet for host network intent.
   */
  @visibility(Lifecycle.Read)
  isStorageIntentSet?: boolean;

  /**
   * IntentType for host network intent.
   */
  @visibility(Lifecycle.Read)
  isOnlyStorage?: boolean;

  /**
   * IsManagementIntentSet for host network intent.
   */
  @visibility(Lifecycle.Read)
  isManagementIntentSet?: boolean;

  /**
   * IsStretchIntentSet for host network intent.
   */
  @visibility(Lifecycle.Read)
  isStretchIntentSet?: boolean;

  /**
   * IsOnlyStretch for host network intent.
   */
  @visibility(Lifecycle.Read)
  isOnlyStretch?: boolean;

  /**
   * IsNetworkIntentType for host network intent.
   */
  @visibility(Lifecycle.Read)
  isNetworkIntentType?: boolean;

  /**
   * Name of the network intent you wish to create.
   */
  @visibility(Lifecycle.Read)
  intentName?: string;

  /**
   * Array of adapters used for the network intent.
   */
  @visibility(Lifecycle.Read)
  intentAdapters?: string[];

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  @visibility(Lifecycle.Read)
  overrideVirtualSwitchConfiguration?: boolean;

  /**
   * Set virtualSwitch ConfigurationOverrides for cluster.
   */
  @visibility(Lifecycle.Read)
  virtualSwitchConfigurationOverrides?: EdgeMachineVirtualSwitchConfigurationOverrides;

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  @visibility(Lifecycle.Read)
  overrideQosPolicy?: boolean;

  /**
   * Set QoS PolicyOverrides for cluster.
   */
  @visibility(Lifecycle.Read)
  qosPolicyOverrides?: QosPolicyOverrides;

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  @visibility(Lifecycle.Read)
  overrideAdapterProperty?: boolean;

  /**
   * Set Adapter PropertyOverrides for cluster.
   */
  @visibility(Lifecycle.Read)
  adapterPropertyOverrides?: EdgeMachineAdapterPropertyOverrides;
}

/**
 * The VirtualSwitchConfigurationOverrides reported for the edge machine.
 */
@added(Versions.v2026_10_01)
model EdgeMachineVirtualSwitchConfigurationOverrides {
  /**
   * Enable IoV for Virtual Switch
   */
  @visibility(Lifecycle.Read)
  enableIov?: string;

  /**
   * Load Balancing Algorithm for Virtual Switch
   */
  @visibility(Lifecycle.Read)
  loadBalancingAlgorithm?: string;
}

/**
 * The AdapterPropertyOverrides reported for the edge machine.
 */
@added(Versions.v2026_10_01)
model EdgeMachineAdapterPropertyOverrides {
  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  @visibility(Lifecycle.Read)
  jumboPacket?: string;

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation.
   */
  @visibility(Lifecycle.Read)
  networkDirect?: string;

  /**
   * This parameter should only be modified based on your OEM guidance. Do not modify this parameter without OEM validation. Expected values are 'iWARP', 'RoCEv2', 'RoCE'
   */
  @visibility(Lifecycle.Read)
  networkDirectTechnology?: string;
}

/**
 * The StorageNetworks reported for the edge machine.
 */
@added(Versions.v2026_10_01)
model EdgeMachineStorageNetwork {
  /**
   * Name of the storage network.
   */
  @visibility(Lifecycle.Read)
  name?: string;

  /**
   * Name of the storage network adapter.
   */
  @visibility(Lifecycle.Read)
  networkAdapterName?: string;

  /**
   * ID specified for the VLAN storage network. This setting is applied to the network interfaces that route the storage and VM migration traffic.
   */
  @visibility(Lifecycle.Read)
  storageVlanId?: string;

  /**
   * List of Storage adapter physical nodes config to deploy AzureStackHCI Cluster.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  @identifiers(#["physicalNode"])
  storageAdapterIPInfo?: EdgeMachineStorageAdapterIpInfo[];
}

/**
 * The StorageAdapter physical nodes reported for the edge machine.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
@added(Versions.v2026_10_01)
model EdgeMachineStorageAdapterIpInfo {
  /**
   * storage adapter physical node name.
   */
  @visibility(Lifecycle.Read)
  physicalNode?: string;

  /**
   * The IPv4 address assigned to each storage adapter physical node on your Azure Stack HCI cluster.
   */
  @visibility(Lifecycle.Read)
  ipv4Address?: string;

  /**
   * The SubnetMask address assigned to each storage adapter physical node on your Azure Stack HCI cluster.
   */
  @visibility(Lifecycle.Read)
  subnetMask?: string;
}

/**
 * details of validation failure
 */
@added(Versions.v2026_10_01)
model ErrorDetailModel {
  /**
   * Exception details while installing extension.
   */
  @visibility(Lifecycle.Read)
  exception?: string;
}

////////////////////////////////////////////////////////////////
////////////////////// Edge machine Job Models //////////////////////
////////////////////////////////////////////////////////////////

/**
 * EdgeMachine Job properties
 */
@added(Versions.v2026_10_01)
@discriminator("jobType")
model EdgeMachineJobProperties {
  /**
   * Job Type to support polymorphic resource.
   */
  @visibility(Lifecycle.Create, Lifecycle.Read)
  jobType: EdgeMachineJobType;

  /**
   * Deployment mode to trigger job.
   */
  deploymentMode?: DeploymentMode;

  /**
   * Job provisioning state
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Unique, immutable job id.
   */
  @visibility(Lifecycle.Read)
  jobId?: string;

  /**
   * The UTC date and time at which the job started.
   */
  @visibility(Lifecycle.Read)
  startTimeUtc?: utcDateTime;

  /**
   * The UTC date and time at which the job completed.
   */
  @visibility(Lifecycle.Read)
  endTimeUtc?: utcDateTime;

  /**
   * Status of Edge device job.
   */
  @visibility(Lifecycle.Read)
  status?: JobStatus;

  /**
   * error details.
   */
  @visibility(Lifecycle.Read)
  error?: Azure.ResourceManager.Foundations.ErrorDetail;
}

/**
 * Job Type supported.
 */
@added(Versions.v2026_10_01)
union EdgeMachineJobType {
  string,

  /**
   * Job to collect logs from the device.
   */
  CollectLog: "CollectLog",

  /**
   * Job to provide remote support to the device.
   */
  RemoteSupport: "RemoteSupport",

  /**
   * Job to provision operating system in the device.
   */
  ProvisionOs: "ProvisionOs",

  /**
   * Job to download OS packages on to the device
   */
  DownloadOs: "DownloadOs",
}

/**
 * Properties for adding a server in the cluster.
 */
@added(Versions.v2026_10_01)
model EdgeMachineRemoteSupportJobProperties extends EdgeMachineJobProperties {
  /**
   * Job Type to support polymorphic resource.
   */
  jobType: EdgeMachineJobType.RemoteSupport;

  /**
   * Remote support access level.
   */
  accessLevel: RemoteSupportAccessLevel;

  /**
   * Remote support expiration timestamp.
   */
  expirationTimestamp: utcDateTime;

  /**
   * Remote support type.
   */
  type: RemoteSupportType;

  /**
   * log collection job reported properties.
   */
  @visibility(Lifecycle.Read)
  reportedProperties?: EdgeMachineRemoteSupportJobReportedProperties;
}

/**
 * Represents the properties of an Azure Linux restricted operating environment Provision Os job.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
@added(Versions.v2026_10_01)
model ProvisionOsJobProperties extends EdgeMachineJobProperties {
  /**
   * Job Type to support polymorphic resource.
   */
  jobType: EdgeMachineJobType.ProvisionOs;

  /**
   * Os Provisioning request.
   */
  provisioningRequest: ProvisioningRequest;

  /**
   * Reported Properties for Provision Os job
   */
  reportedProperties?: ProvisionOsReportedProperties;
}

/**
 * Download Request properties
 */
@added(Versions.v2026_10_01)
model DownloadRequest {
  /**
   * Target operating system to support polymorphic resource.
   */
  @visibility(Lifecycle.Create, Lifecycle.Read)
  target: ProvisioningOsType;

  /**
   * Operating system profile.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  osProfile: DownloadOsProfile;
}

/**
 * Represents the properties of Download Os job.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
@added(Versions.v2026_10_01)
model DownloadOsJobProperties extends EdgeMachineJobProperties {
  /**
   * Job Type to support polymorphic resource.
   */
  jobType: EdgeMachineJobType.DownloadOs;

  /**
   * Download OS request.
   */
  downloadRequest: DownloadRequest;

  /**
   * Reported Properties for Download Os job
   */
  reportedProperties?: ProvisionOsReportedProperties;
}

/**
 * Reported Properties for Provision Os job
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
@added(Versions.v2026_10_01)
model ProvisionOsReportedProperties {
  ...JobReportedProperties;
}

/**
 * Represents a provisioning request.
 */
@added(Versions.v2026_10_01)
model ProvisioningRequest {
  /**
   * Target operating system to support polymorphic resource.
   */
  @visibility(Lifecycle.Create, Lifecycle.Read)
  target: ProvisioningOsType;

  /**
   * Operating system profile.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  osProfile: OsProvisionProfile;

  /**
   * User configuration.
   */
  @Azure.ResourceManager.identifiers(#["userName"])
  userDetails?: UserDetails[];

  /**
   * Onboarding configuration.
   */
  onboardingConfiguration?: OnboardingConfiguration;

  /**
   * Device configuration.
   */
  deviceConfiguration?: TargetDeviceConfiguration;

  /**
   * Base64 encoded custom configuration for CAPI to use
   */
  customConfiguration?: string;
}

/**
 * Represents the provisioning operating system type.
 */
@added(Versions.v2026_10_01)
union ProvisioningOsType {
  string,

  /**
   * AzureLinux OS.
   */
  AzureLinux: "AzureLinux",

  /**
   * HCI OS.
   */
  HCI: "HCI",
}

/**
 * Represents the reported properties of a remote support job.
 */
@added(Versions.v2026_10_01)
model EdgeMachineRemoteSupportJobReportedProperties {
  ...EdgeMachineJobReportedProperties;

  /**
   * Optional settings for configuring the node for remote support.
   */
  @visibility(Lifecycle.Read)
  nodeSettings?: EdgeMachineRemoteSupportNodeSettings;

  /**
   * Details of the remote support session.
   */
  @visibility(Lifecycle.Read)
  @Azure.ResourceManager.identifiers(#["sessionId"])
  sessionDetails?: RemoteSupportSession[];
}

/**
 * Represents the settings of a remote support node.
 */
@added(Versions.v2026_10_01)
model EdgeMachineRemoteSupportNodeSettings {
  /**
   * The state of the remote support node.
   */
  @visibility(Lifecycle.Read)
  state?: string;

  /**
   * The timestamp when the node settings were created, in UTC.
   */
  @visibility(Lifecycle.Read)
  createdAt?: utcDateTime;

  /**
   * The timestamp when the node settings were last updated, in UTC.
   */
  @visibility(Lifecycle.Read)
  updatedAt?: utcDateTime;

  /**
   * The current connection status of the remote support session.
   */
  @visibility(Lifecycle.Read)
  connectionStatus?: string;

  /**
   * The error message, if any, from the last connection attempt.
   */
  @visibility(Lifecycle.Read)
  connectionErrorMessage?: string;
}

/**
 * Properties for pausing a server in the cluster.
 */
@added(Versions.v2026_10_01)
model EdgeMachineCollectLogJobProperties extends EdgeMachineJobProperties {
  /**
   * ClusterJob Type to support polymorphic resource.
   */
  jobType: EdgeMachineJobType.CollectLog;

  /**
   * From date for log collection.
   */
  fromDate: utcDateTime;

  /**
   * To date for log collection.
   */
  toDate: utcDateTime;

  /**
   * To date for log collection.
   */
  @visibility(Lifecycle.Read)
  lastLogGenerated?: utcDateTime;

  /**
   * log collection job reported properties.
   */
  @visibility(Lifecycle.Read)
  reportedProperties?: EdgeMachineCollectLogJobReportedProperties;
}

/**
 * Represents the reported properties of a log collection job.
 */
@added(Versions.v2026_10_01)
model EdgeMachineCollectLogJobReportedProperties {
  ...JobReportedProperties;

  /**
   * Details of the log collection session.
   */
  @visibility(Lifecycle.Read)
  @Azure.ResourceManager.identifiers(#["correlationId"])
  logCollectionSessionDetails?: LogCollectionJobSession[];
}

/**
 * Reported Properties for job triggered from cloud.
 */
@added(Versions.v2026_10_01)
model EdgeMachineJobReportedProperties {
  /**
   * The percentage of the job that is complete.
   */
  @visibility(Lifecycle.Read)
  percentComplete?: int32;

  /**
   * Validation status of job.
   */
  @visibility(Lifecycle.Read)
  validationStatus?: EceActionStatus;

  /**
   * Deployment status of job.
   */
  @visibility(Lifecycle.Read)
  deploymentStatus?: EceActionStatus;
}

/**
 * Operating system profile.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
@added(Versions.v2026_10_01)
model OsProvisionProfile {
  /**
   * Name of the operating system.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  osName?: string;

  /**
   * Type of the operating system.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  osType?: string;

  /**
   * Version of the operating system.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  osVersion?: string;

  /**
   * Location of the operating system image.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  osImageLocation?: string;

  /**
   * Validated Solution Recipe version to be used for the job
   */
  vsrVersion?: string;

  /**
   * Hash of the OS package downloaded
   */
  imageHash?: string;

  /**
   * GPG Public Key used for package verification
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/secret-prop" "gpgPubKey holds only the GPG public key block used by the device to verify package signatures during OS provisioning. It contains no private key material."
  gpgPubKey?: string;

  /**
   * Operation sub type of OS Provisioning
   */
  operationType?: OSOperationType = OSOperationType.Provision;
}

/**
 * Operating system profile.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
@added(Versions.v2026_10_01)
model DownloadOsProfile {
  /**
   * Name of the operating system.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  osName?: string;

  /**
   * Type of the operating system.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  osType?: string;

  /**
   * Version of the operating system.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  osVersion?: string;

  /**
   * Location of the operating system image.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  osImageLocation?: string;

  /**
   * Validated Solution Recipe version to be used for the job
   */
  vsrVersion?: string;

  /**
   * Hash of the OS package downloaded
   */
  imageHash?: string;

  /**
   * GPG Public Key used for package verification
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/secret-prop" "gpgPubKey holds only the GPG public key block used by the device to verify package signatures during OS provisioning. It contains no private key material."
  gpgPubKey?: string;
}

/**
 * OS Provision Operation type
 */
@added(Versions.v2026_10_01)
union OSOperationType {
  string,

  /**
   * OS Provisioning operation
   */
  Provision: "Provision",

  /**
   * OS Update operation
   */
  Update: "Update",

  /**
   * OS ReImage operation
   */
  ReImage: "ReImage",

  /**
   * OS Reset operation
   */
  @added(Versions.v2026_10_01)
  Reset: "Reset",
}

/**
 * Represents the CPU architecture of a machine or an OS image.
 */
@added(Versions.v2026_10_01)
union Architecture {
  string,

  /**
   * 64-bit x86 architecture.
   */
  Amd64: "amd64",

  /**
   * 64-bit Arm architecture.
   */
  Arm64: "arm64",
}

/**
 * Represents the solution type (OS family) of an OS image.
 */
@added(Versions.v2026_10_01)
union SolutionType {
  string,

  /**
   * AzureLinux OS.
   */
  AzureLinux: "AzureLinux",

  /**
   * HCI OS.
   */
  HCI: "HCI",
}

/**
 * Type of secret used for authentication.
 */
@added(Versions.v2026_10_01)
union SecretType {
  string,

  /**
   * Key Vault based authentication
   */
  KeyVault: "KeyVault",

  /**
   * SSH Public Key based authentication
   */
  SshPubKey: "SshPubKey",
}

/**
 * User configuration.
 */
@added(Versions.v2026_10_01)
model UserDetails {
  /**
   * Name of the user.
   */
  userName: string;

  /**
   * Type of the secret used for authentication.
   */
  secretType: SecretType;

  /**
   * Location of the secret used for authentication.
   */
  secretLocation?: string;

  /**
   * SSH Public Key for the user.
   */
  sshPubKey?: string[];
}

/**
 * Onboarding resource type.
 */
@added(Versions.v2026_10_01)
union OnboardingResourceType {
  string,

  /**
   * Hybrid Compute Machine.
   */
  HybridComputeMachine: "HybridComputeMachine",
}

/**
 * Onboarding configuration.
 */
@added(Versions.v2026_10_01)
model OnboardingConfiguration {
  /**
   * Type of the onboarding resource to support polymorphic resource.
   */
  @visibility(Lifecycle.Create, Lifecycle.Read)
  type?: OnboardingResourceType;

  /**
   * Resource ID.
   */
  resourceId?: Azure.Core.armResourceIdentifier;

  /**
   * Location of the resource.
   */
  @visibility(Lifecycle.Create, Lifecycle.Read)
  location?: string;

  /**
   * Tenant ID of the resource.
   */
  tenantId?: string;

  /**
   * Azure Arc virtual machine ID.
   */
  arcVirtualMachineId?: string;
}

/**
 * Device configuration.
 */
@added(Versions.v2026_10_01)
model TargetDeviceConfiguration {
  /**
   * Network configuration.
   */
  network?: NetworkConfiguration;

  /**
   * Hostname of the device.
   */
  hostName?: string;

  /**
   * Web proxy configuration.
   */
  webProxy?: WebProxyConfiguration;

  /**
   * Time configuration.
   */
  time?: TimeConfiguration;

  /**
   * Storage configuration.
   */
  storage?: StorageConfiguration;

  /**
   * Volume configuration.
   */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  volume?: ProvisionOsVolumeConfiguration;
}

/**
 * Network configuration.
 */
@added(Versions.v2026_10_01)
model NetworkConfiguration {
  /**
   * List of network adapters.
   */
  @Azure.ResourceManager.identifiers(#[])
  networkAdapters?: NetworkAdapter[];
}

/**
 * Storage configuration.
 */
@added(Versions.v2026_10_01)
model StorageConfiguration {
  /**
   * Partition size.
   */
  partitionSize?: string;
}

/**
 * Volume configuration for device provisioning.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ProvisionOsVolumeConfiguration {
  /**
   * List of volume details.
   */
  @Azure.ResourceManager.identifiers(#[])
  configuration?: VolumeDetails[];
}

/**
 * Details of a volume to be configured on the device.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model VolumeDetails {
  /**
   * Size of the volume in bytes.
   */
  sizeInBytes?: string;

  /**
   * Mount path for the volume.
   */
  path?: string;

  /**
   * File system type to format the volume with.
   */
  fileSystem?: DiskFileSystemType;

  /**
   * Name of the volume.
   */
  name?: string;

  /**
   * Name of the disk on which the volume resides.
   */
  diskName?: string;
}

/**
 * Network adapter configuration.
 */
@added(Versions.v2026_10_01)
model NetworkAdapter {
  /**
   * Type of IP assignment.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  ipAssignmentType: IpAssignmentType;

  /**
   * IP address.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  ipAddress?: string;

  /**
   * Adapter Name.
   */
  adapterName?: string;

  /**
   * MAC address.
   */
  macAddress?: string;

  /**
   * IP address range.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  ipAddressRange?: IpAddressRange;

  /**
   * Gateway id.
   */
  gateway?: string;

  /**
   * Subnet mask.
   */
  subnetMask?: string;

  /**
   * Array of DNS addresses.
   */
  dnsAddressArray?: string[];

  /**
   * VLAN ID for the network setup.
   */
  vlanId?: string;
}

/**
 * IP assignment types
 */
@added(Versions.v2026_10_01)
union IpAssignmentType {
  string,

  /**
   * Automatic IP assignment
   */
  Automatic: "Automatic",

  /**
   * Manual IP assignment
   */
  Manual: "Manual",
}

/**
 * IP address range configuration.
 */
@added(Versions.v2026_10_01)
model IpAddressRange {
  /**
   * Start IP address.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  startIp: string;

  /**
   * End IP address.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  endIp: string;
}

/**
 * Web proxy configuration.
 */
@added(Versions.v2026_10_01)
model WebProxyConfiguration {
  /**
   * Connection URI of the web proxy.
   */
  connectionUri?: url;

  /**
   * Port of the web proxy.
   */
  @pattern("^[0-9]{0,5}$")
  port?: string;

  /**
   * Bypass list for the web proxy.
   */
  bypassList?: url[];
}

/**
 * Time configuration.
 */
@added(Versions.v2026_10_01)
model TimeConfiguration {
  /**
   * Primary NTP server.
   */
  primaryTimeServer?: string;

  /**
   * Secondary NTP server.
   */
  secondaryTimeServer?: string;

  /**
   * Time zone.
   */
  timeZone?: string;
}

////////////////////////////////////////////////////////////////
////////////////////// Kubernetes Version Models //////////////////////
////////////////////////////////////////////////////////////////

/**
 * Represents properties of a kubernetes version.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "KubernetesVersion is a read-only catalog proxy resource exposing available versions; it has no lifecycle and therefore no provisioningState."
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model KubernetesVersionProperties {
  /**
   * Represents kubernetes version.
   */
  version: string;
}

////////////////////////////////////////////////////////////////
////////////////////// Cluster Job Models //////////////////////
////////////////////////////////////////////////////////////////

/** Cluster Job properties */
@added(Versions.v2026_10_01)
@discriminator("jobType")
model ClusterJobProperties {
  /** Job Type to support polymorphic resource. */
  @visibility(Lifecycle.Create, Lifecycle.Read)
  jobType: HciJobType;

  /** Deployment mode to trigger job. */
  deploymentMode?: DeploymentMode = DeploymentMode.Deploy;

  /** Job provisioning state */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /** Unique, immutable job id. */
  @visibility(Lifecycle.Read)
  jobId?: string;

  /** The UTC date and time at which the job started. */
  @visibility(Lifecycle.Read)
  startTimeUtc?: utcDateTime;

  /** The UTC date and time at which the job completed. */
  @visibility(Lifecycle.Read)
  endTimeUtc?: utcDateTime;

  /** Status of Cluster job. */
  @visibility(Lifecycle.Read)
  status?: JobStatus;

  /** Reported properties for job */
  @visibility(Lifecycle.Read)
  reportedProperties?: JobReportedProperties;
}

/**
 * List of Cluster Job resources for the HCI cluster.
 */
@added(Versions.v2026_10_01)
model ClusterJobListResult is Azure.Core.Page<ClusterJob>;

/** Properties for configuring Arc Gateway for a cluster. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model HciConfigureArcGatewayJobProperties extends ClusterJobProperties {
  /** ClusterJob Type to support polymorphic resource. */
  jobType: HciJobType.ConfigureArcGateway;
}

/**
 * Enables AKS Arc deployment intent on the device. Only Deploy mode is supported, enforced by service-side validation. This job does not install AKS Arc or start a solution update; a subsequent applicable solution update installs AKS Arc if it is absent.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model HciEnableAksArcDeploymentJobProperties extends ClusterJobProperties {
  /** Cluster job type for enabling AKS Arc deployment intent. */
  @visibility(Lifecycle.Create, Lifecycle.Read)
  jobType: HciJobType.EnableAksArcDeployment;

  /** Deployment intent. Only true is currently supported, enforced by service-side validation. Repeated execution preserves enabled intent; disabling or uninstalling AKS Arc is not supported. */
  deployAksArc: boolean;
}

////////////////////////////////////////////////////////////////
////////////////////// OS Image Models //////////////////////
////////////////////////////////////////////////////////////////

/**
 * Represents properties of a os image resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "OsImage is a read-only catalog proxy resource exposing available OS images; it has no lifecycle and therefore no provisioningState."
#suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
@added(Versions.v2026_10_01)
model OsImageProperties {
  /**
   * Represents validated solution recipe version of a os image.
   */
  validatedSolutionRecipeVersion?: string;

  /**
   * Represents composed image version of a os image.
   */
  composedImageVersion?: string;

  /**
   * Represents composed image iso download url of a os image.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
  composedImageIsoUrl?: string;

  /**
   * Represents composed image iso hash of a os image.
   */
  composedImageIsoHash?: string;

  /**
   * Represents the CPU architecture of an OS image, for example amd64 or arm64.
   */
  @added(Versions.v2026_10_01)
  architecture?: Architecture;

  /**
   * The solution type (OS family) of the OS image, for example AzureLinux or HCI.
   */
  @added(Versions.v2026_10_01)
  solutionType?: SolutionType;
}

////////////////////////////////////////////////////////////////
////////////////////// Platform Update Models //////////////////////
////////////////////////////////////////////////////////////////

/**
 * Represents properties of a platform update resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "PlatformUpdate is a read-only catalog proxy resource exposing available platform updates; it has no lifecycle and therefore no provisioningState."
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model PlatformUpdateProperties {
  /**
   * Represents applicable platform updates.
   */
  @Azure.ResourceManager.identifiers(#[])
  platformUpdateDetails: Array<PlatformUpdateDetails>;
}

/**
 * Represents details of a specific platform update.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model PlatformUpdateDetails {
  /**
   * Represents validated solution recipe version of a platform update.
   */
  validatedSolutionRecipeVersion?: string;

  /**
   * Represents version of a platform update.
   */
  platformVersion?: string;

  /**
   * Represents the platform payloads of a platform update.
   */
  @Azure.ResourceManager.identifiers(#[])
  platformPayloads: Array<PlatformPayload>;
}

/**
 * Represents details of a specific platform update payload.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model PlatformPayload {
  /**
   * Represents url of a platform update payload.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
  payloadUrl?: string;

  /**
   * Represents hash of a platform update payload.
   */
  payloadHash?: string;

  /**
   * Represents size in bytes of a platform update payload.
   */
  payloadPackageSizeInBytes?: string;

  /**
   * Represents identifier of a platform update payload.
   */
  payloadIdentifier?: string;
}

////////////////////////////////////////////////////////////////
////////////////////// Validate Ownership Vouchers Models //////////////////////
////////////////////////////////////////////////////////////////

/**
 * Validate Ownership Voucher Request
 */
@added(Versions.v2026_10_01)
model ValidateOwnershipVouchersRequest {
  /**
   * Ownership Voucher Details.
   */
  @identifiers(#[])
  @minItems(1)
  ownershipVoucherDetails: OwnershipVoucherDetails[];
}

/**
 * Validate Ownership Voucher Response
 */
@added(Versions.v2026_10_01)
model ValidateOwnershipVouchersResponse {
  /**
   * Ownership Voucher Validation Details.
   */
  @identifiers(#["id"])
  ownershipVoucherValidationDetails: OwnershipVoucherValidationDetails[];
}

/**
 * Ownership Voucher Validation Details
 */
@added(Versions.v2026_10_01)
model OwnershipVoucherValidationDetails {
  /**
   * The ownership voucher validation status.
   */
  validationStatus?: OwnershipVoucherValidationStatus;

  /**
   * Serial number of the device.
   */
  serialNumber?: string;

  /**
   * FDO guid of the Ownership Voucher.
   */
  id?: string;

  /**
   * Name of the manufacturer.
   */
  manufacturer?: string;

  /**
   * Name of the model.
   */
  modelName?: string;

  /**
   * Version of the Ownership Voucher format
   */
  version?: string;

  /**
   * Azure Machine Id of the Ownership voucher
   */
  azureMachineId?: string;

  /**
   * CPU architecture of the device, for example amd64 or arm64.
   */
  @added(Versions.v2026_10_01)
  architecture?: Architecture;

  /**
   * Error details if the validation failed.
   */
  error?: Azure.ResourceManager.CommonTypes.ErrorDetail;
}

/**
 * Ownership Voucher validation Status.
 */
@added(Versions.v2026_10_01)
union OwnershipVoucherValidationStatus {
  string,

  /**
   * Voucher evaluated as valid.
   */
  Valid: "Valid",

  /**
   * Voucher evaluated as invalid.
   */
  Invalid: "Invalid",
}

////////////////////////////////////////////////////////////////
////////////////////// Update Content Models //////////////////////
////////////////////////////////////////////////////////////////

/**
 * Represents properties of a update content resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "UpdateContent is a read-only catalog proxy resource exposing update payloads; it has no lifecycle and therefore no provisioningState."
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model UpdateContentProperties {
  /**
   * Represents the payloads of a update content resource.
   */
  @Azure.ResourceManager.identifiers(#[])
  updatePayloads: Array<ContentPayload>;
}

/**
 * Represents details of a specific update content payload.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ContentPayload {
  /**
   * Represents url of a update payload.
   */
  url?: string;

  /**
   * Represents hash of a update payload.
   */
  hash?: string;

  /**
   * Represents hash algorithm of a update payload.
   */
  hashAlgorithm?: string;

  /**
   * Represents identifier of a update payload.
   */
  identifier?: string;

  /**
   * Represents size in bytes of a update payload.
   */
  packageSizeInBytes?: string;

  /**
   * Represents the group of a update payload.
   */
  group?: string;

  /**
   * Represents the file name of a update payload.
   */
  fileName?: string;
}

/** Represents an available update for an edge machine. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model EdgeMachineUpdateInfo {
  /** The VSR version of the update. */
  vsrVersion: string;

  /** The display name of the update. */
  displayName?: string;

  /** Link to the release notes for this update. */
  releaseNotesLink?: string;

  /** Total size of the update in bytes. */
  totalSizeBytes?: int64;

  /** Indicates whether a reboot is required after installing this update. */
  rebootRequired?: boolean;

  /** Estimated time in minutes to install this update. */
  estimatedInstallTimeMinutes?: int32;

  /** The type of update (e.g., FullImage). */
  updateType?: string;

  /** The Arc agent version included in this update. */
  arcAgentVersion?: string;
}

/** Properties for EdgeMachineUpdate resource. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model EdgeMachineUpdateProperties {
  /** The solution type for the available updates. */
  solutionType?: ProvisioningOsType;

  /** The list of available updates. */
  @identifiers(#[])
  values: EdgeMachineUpdateInfo[];

  /**
   * Provisioning state of the updates resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

////////////////////////////////////////////////////////////////
////////////////////////// GPU Models //////////////////////////
////////////////////////////////////////////////////////////////

// GPU Cluster job

/**
 * Properties for creating GPU partitions for virtualization and workload isolation.
 */
@added(Versions.v2027_01_01)
model GpuCreatePartitionJobProperties extends ClusterJobProperties {
  /** ClusterJob Type to support polymorphic resource. */
  jobType: HciJobType.GpuCreatePartition;

  /**
   * Number of partitions to be created on the GPU.
   */
  partitionCount: int32;
}

/**
 * Properties for configuring the confidential computing mode for the GPUs in the cluster.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ConfigureGpuConfidentialComputeModeClusterJobProperties
  extends ClusterJobProperties {
  /** ClusterJob Type to support polymorphic resource. */
  jobType: HciJobType.ConfigureGpuConfidentialComputeMode;

  /**
   * Desired confidential computing mode to set for the GPUs in the cluster.
   */
  mode: ConfidentialComputingMode;
}

/**
 * GPU modes supported.
 */
@added(Versions.v2027_01_01)
union GpuMode {
  string,

  /** Unknown mode. */
  Unknown: "Unknown",

  /** GPU-P mode. */
  GPUP: "GPUP",

  /** DDA mode. */
  DDA: "DDA",
}

// Gpu Resource

/**
 * List of GPUs in Edge Machine.
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "model nomenclature"
@added(Versions.v2027_01_01)
model GpuList is Azure.Core.Page<EdgeMachineGpu>;

/**
 * GPU resource properties
 */
@added(Versions.v2027_01_01)
model EdgeMachineGpuProperties {
  /**
   * The provisioning state of the GPU.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Represents the instance Id of the GPU.
   */
  @visibility(Lifecycle.Read)
  gpuId?: string;

  /**
   * The vendor of the GPU.
   */
  @visibility(Lifecycle.Read)
  manufacturer?: string;

  /**
   * The model of the GPU.
   */
  @visibility(Lifecycle.Read)
  `model`?: string;

  /**
   * The status of the GPU.
   */
  @visibility(Lifecycle.Read)
  status?: string;

  /**
   * The PCI location of the GPU.
   */
  @visibility(Lifecycle.Read)
  pciLocation?: string;

  /**
   * Indicates whether the GPU is assignable.
   */
  @visibility(Lifecycle.Read)
  assignable?: boolean;

  /**
   * Indicates whether the GPU is partitionable.
   */
  @visibility(Lifecycle.Read)
  partitionable?: boolean;

  /**
   * The confidential computing status of the GPU. Reports Unsupported when the GPU does not support confidential computing, otherwise the mode the GPU is currently in.
   */
  @removed(Versions.v2027_01_01)
  @visibility(Lifecycle.Read)
  confidentialComputingModeStatus?: ConfidentialComputingModeStatus;

  /**
   * This is the host driver for the host on which GPU is assigned, only for DDA
   */
  @visibility(Lifecycle.Read)
  hostDriverVersion?: string;

  /**
   * This is the assignment status of the GPU.
   */
  @visibility(Lifecycle.Read)
  assignmentStatus?: string;

  /**
   * Specified by admin whether this GPU can be used as DDA, GPU-P with LM. Can only be updated when the GPU is not attached to any VM.
   */
  @visibility(Lifecycle.Read)
  gpuMode?: GpuMode;

  /**
   * Details of the workload using DDA mode.
   */
  @visibility(Lifecycle.Read)
  ddaDetails?: DdaDetails;

  /**
   * Details of the GPU specifically in GPU-P mode.
   */
  @visibility(Lifecycle.Read)
  partitionDetails?: GpuPartitionDetails;

  /**
   * The type of the accelerator.
   */
  @visibility(Lifecycle.Read)
  acceleratorType?: string;

  /**
   * The memory model of the GPU. Possible values are 'Dedicated VRAM', 'Unified (Shared System Memory)', and 'Unified (SoC LPDDR)'.
   */
  @visibility(Lifecycle.Read)
  memoryModel?: string;

  /**
   * The total memory of the GPU in bytes.
   */
  @visibility(Lifecycle.Read)
  totalMemoryInBytes?: string;
}

/**
 * GPU Vendor Type supported.
 */
@added(Versions.v2027_01_01)
union GpuVendorType {
  string,

  /** Nvidia GPU. */
  Nvidia: "Nvidia",

  /** AMD GPU. */
  AMD: "AMD",

  /** Intel GPU. */
  Intel: "Intel",
}

/**
 * Represents the details of a workload.
 */
@added(Versions.v2027_01_01)
model WorkloadDetails {
  /**
   * workload Id to which GPU is assigned.
   */
  @visibility(Lifecycle.Read)
  workloadId?: string;

  /**
   * This gives information about workload name (VM/AKS) specifically the VM Name or AKS Name.
   */
  @visibility(Lifecycle.Read)
  workloadName?: string;

  /**
   * This gives information about workload status, running or down.
   */
  @visibility(Lifecycle.Read)
  workloadStatus?: string;

  /**
   * This tells if workload is VM, AKS, etc.
   */
  @visibility(Lifecycle.Read)
  workloadType?: string;

  /**
   * This is the unique instance path for a workload using GPU-P.
   */
  @visibility(Lifecycle.Read)
  slotLocation?: string;
}

/**
 * Represents the details of the GPU specifically in DDA mode.
 */
@added(Versions.v2027_01_01)
model DdaDetails {
  /**
   * It is a resource pool on each server containing the clustered GPU resources.
   */
  @visibility(Lifecycle.Read)
  ddaPool?: string;

  /**
   * The workload to which this GPU is assigned.
   */
  @visibility(Lifecycle.Read)
  workloadDetail?: WorkloadDetails;
}

/**
 * Represents the details of the GPU specifically in GPU-P mode.
 */
@added(Versions.v2027_01_01)
model GpuPartitionDetails {
  /**
   * The name used by Hyper-V commandlets for GPU partitioning
   */
  partitionableGpuName?: string;

  /**
   * Reported partition size in MB (default: 0 for DDA) For e.g. 2, 4, etc.
   */
  @visibility(Lifecycle.Read)
  partitionSizeMb?: string;

  /**
   * This is the count of total partitions.
   */
  @visibility(Lifecycle.Read)
  totalPartitions?: int32;

  /**
   * The number of available partitions.
   */
  @visibility(Lifecycle.Read)
  availablePartitions?: int32;

  /**
   * This is the count of assigned partitions.
   */
  @visibility(Lifecycle.Read)
  assignedPartitions?: int32;

  /**
   * It is the available processing power to encode video.
   */
  @visibility(Lifecycle.Read)
  availableEncode?: string;

  /**
   * It is the available processing power to decode video.
   */
  @visibility(Lifecycle.Read)
  availableDecode?: string;

  /**
   * It is a high-speed memory which drivers allow the GPU to borrow from system memory.
   */
  @visibility(Lifecycle.Read)
  availableVram?: string;

  /**
   * VRAM (Video Random-Access Memory) is the total RAM that is plugged into your GPU and acts as temporary storage for data related to graphics rendering.
   */
  @visibility(Lifecycle.Read)
  totalVram?: string;

  /**
   * IA set of valid partition counts that's predefined to configure.
   */
  @visibility(Lifecycle.Read)
  validPartitionCount?: string[];

  /**
   * partition details to which GPU is assigned.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["uniqueId"])
  partitions?: PartitionDetails[];
}

/**
 * Represents the GPU partition details
 */
@added(Versions.v2027_01_01)
model PartitionDetails {
  /**
   * Unique identifier for the partition
   */
  @visibility(Lifecycle.Read)
  uniqueId?: string;

  /**
   * The partition number that is being used by the workload
   */
  @visibility(Lifecycle.Read)
  partitionId?: int32;

  /**
   * The current vRAM that is used by the partition
   */
  @visibility(Lifecycle.Read)
  currentVram?: string;

  /**
   * The current encode that is used by the partition
   */
  @visibility(Lifecycle.Read)
  currentEncode?: string;

  /**
   * The current decode that is used by the partition
   */
  @visibility(Lifecycle.Read)
  currentDecode?: string;

  /**
   * The workload to which this partition is assigned.
   */
  @visibility(Lifecycle.Read)
  workloadDetail?: WorkloadDetails;
}

// Gpu jobs

/**
 *EdgeMachine GPU Job properties
 */
@added(Versions.v2027_01_01)
@discriminator("jobType")
model EdgeMachineGpuJobProperties {
  /**
   * The ID of the GPU on which the job is to be performed.
   */
  @visibility(Lifecycle.Read)
  gpuId?: string;

  /**
   * Type of GPU job to be performed.
   */
  @visibility(Lifecycle.Create, Lifecycle.Read)
  jobType: EdgeMachineGpuJobType;

  /**
   * Deployment mode for the GPU job.
   */
  deploymentMode?: DeploymentMode;

  /**
   * Job provisioning state
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Unique, immutable job id.
   */
  @visibility(Lifecycle.Read)
  jobId?: string;

  /**
   * The UTC date and time at which the job started.
   */
  @visibility(Lifecycle.Read)
  startTimeUtc?: utcDateTime;

  /**
   * The UTC date and time at which the job completed.
   */
  @visibility(Lifecycle.Read)
  endTimeUtc?: utcDateTime;

  /**
   * Status of GPU job.
   */
  @visibility(Lifecycle.Read)
  status?: JobStatus;

  /**
   * Error details.
   */
  @visibility(Lifecycle.Read)
  error?: Azure.ResourceManager.Foundations.ErrorDetail;

  /**
   * Reported properties specific to the GPU job.
   */
  @visibility(Lifecycle.Read)
  reportedProperties?: JobReportedProperties;
}

/**
 * GPU Job Type supported for Edge Machine GPU operations.
 */
@added(Versions.v2027_01_01)
union EdgeMachineGpuJobType {
  string,

  /**
   * Create GPU partitions for virtualization and workload isolation.
   */
  CreatePartition: "CreatePartition",

  /**
   * Configure the confidential computing mode on the GPU.
   */
  @added(Versions.v2026_11_01_preview)
  @removed(Versions.v2027_01_01)
  ConfigureConfidentialComputeMode: "ConfigureConfidentialComputeMode",
}

/**
 * Confidential computing modes supported on a GPU.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ConfidentialComputingMode {
  string,

  /**
   * Confidential computing is disabled on the GPU.
   */
  Off: "Off",

  /**
   * Confidential computing is enabled on the GPU in developer tools mode, which permits debugging and profiling tools that are blocked when confidential computing is fully enabled.
   */
  DevTools: "DevTools",

  /**
   * Confidential computing is enabled on the GPU.
   */
  On: "On",
}

/**
 * Confidential computing status of a GPU, reporting either that the GPU cannot support confidential computing or the mode it is currently in.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ConfidentialComputingModeStatus {
  string,

  /**
   * The GPU does not support confidential computing.
   */
  Unsupported: "Unsupported",

  /**
   * Confidential computing is disabled on the GPU.
   */
  Off: "Off",

  /**
   * Confidential computing is enabled on the GPU in developer tools mode, which permits debugging and profiling tools that are blocked when confidential computing is fully enabled.
   */
  DevTools: "DevTools",

  /**
   * Confidential computing is enabled on the GPU.
   */
  On: "On",
}

/**
 * Properties for creating GPU partitions for virtualization and workload isolation.
 */
@added(Versions.v2027_01_01)
model CreatePartitionGpuJobProperties extends EdgeMachineGpuJobProperties {
  /**
   * Type of GPU job to be performed.
   */
  jobType: EdgeMachineGpuJobType.CreatePartition;

  /**
   * Number of partitions to be created on the GPU.
   */
  partitionCount: int32;
}

/**
 * Properties for configuring the confidential computing mode on the GPU.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ConfigureConfidentialComputeModeGpuJobProperties
  extends EdgeMachineGpuJobProperties {
  /**
   * Type of GPU job to be performed.
   */
  jobType: EdgeMachineGpuJobType.ConfigureConfidentialComputeMode;

  /**
   * Desired confidential computing mode to set on the GPU.
   */
  mode: ConfidentialComputingMode;
}

/**
 * Details of vm connect job.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model VmConnectJobDetails {
  /** Name of the VM. */
  vmName: string;

  /** Name of the node the VM is on. */
  nodeName?: string;

  /** Name of the resource group of the VM. */
  vmResourceGroupName?: string;
}

/** Properties for enabling VM Connect. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model VmConnectProvisionJobProperties extends ClusterJobProperties {
  /** ClusterJob Type to support polymorphic resource. */
  jobType: HciJobType.VmConnectProvision;

  /** Details of VM needed to enable VM Connect */
  @Azure.ResourceManager.identifiers(#[])
  vmConnectProvisionJobDetails: VmConnectJobDetails[];
}

/** Properties for disabling VM Connect. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model VmConnectRemoveJobProperties extends ClusterJobProperties {
  /** ClusterJob Type to support polymorphic resource. */
  jobType: HciJobType.VmConnectRemove;

  /** Details of VM needed to disable VM Connect */
  @Azure.ResourceManager.identifiers(#[])
  vmConnectRemoveJobDetails: VmConnectJobDetails[];
}

/**
 * Properties of the Network Adapter resource.
 */
@added(Versions.v2026_10_01)
model EdgeMachineNetworkAdapterProperties {
  /** The authoritative desired configuration for this specific interface. */
  networkConfiguration?: NetworkAdapterConfiguration;

  /** The actual applied configuration reported by the device. */
  @visibility(Lifecycle.Read)
  reportedProperties?: NetworkAdapterReportedProperties;

  /** Provisioning state of the network adapter resource. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/**
 * Network adapter configuration.
 */
@added(Versions.v2026_10_01)
model NetworkAdapterConfiguration {
  /** Adapter name. */
  adapterName?: string;

  /** IP address. */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  ip4Address?: string;

  /** Subnet mask. */
  subnetMask?: string;

  /** Default gateway. */
  defaultGateway?: string;

  /** List of DNS servers. */
  dnsServers?: string[];

  /** IP configuration type (Dhcp or Static). */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  ipInterfaceType?: IpInterfaceType;

  /** VLAN identifier for network segmentation. */
  vlanId?: int32;

  /** Administrative state of the interface (up or down). */
  interfaceState?: InterfaceState;

  /** WiFi configuration desired properties. */
  wifiConfiguration?: WifiConfigurationDesiredProperties;
}

/**
 * Reported properties of a network adapter.
 */
@added(Versions.v2026_10_01)
model NetworkAdapterReportedProperties {
  /** Adapter name. */
  adapterName?: string;

  /** IP address. */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  ip4Address?: string;

  /** Subnet mask. */
  subnetMask?: string;

  /** Default gateway. */
  defaultGateway?: string;

  /** List of DNS servers. */
  dnsServers?: string[];

  /** Interface description of NIC. */
  @visibility(Lifecycle.Read)
  interfaceDescription?: string;

  /** Component ID of NIC. */
  @visibility(Lifecycle.Read)
  componentId?: string;

  /** Driver version of NIC. */
  @visibility(Lifecycle.Read)
  driverVersion?: string;

  /** Default isolation of management NIC. */
  @visibility(Lifecycle.Read)
  defaultIsolationId?: string;

  /** MAC address. */
  @visibility(Lifecycle.Read)
  macAddress?: string;

  /** The slot attached to the NIC. */
  @visibility(Lifecycle.Read)
  slot?: string;

  /** The switch attached to the NIC, if any. */
  @visibility(Lifecycle.Read)
  switchName?: string;

  /** Type of network interface. */
  @visibility(Lifecycle.Read)
  interfaceType?: NetworkInterfaceType;

  /** Interface speed in Mbps. */
  @visibility(Lifecycle.Read)
  interfaceSpeed?: int32;

  /** Current state of the interface. */
  @visibility(Lifecycle.Read)
  interfaceState?: InterfaceState;

  /** The type of NIC (physical, virtual, management). */
  @visibility(Lifecycle.Read)
  nicType?: string;

  /** The status of NIC (up, disconnected). */
  @visibility(Lifecycle.Read)
  nicStatus?: string;

  /** IP configuration type. */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  @visibility(Lifecycle.Read)
  ipInterfaceType?: IpInterfaceType;

  /** VLAN identifier (0-4096). */
  @visibility(Lifecycle.Read)
  @minValue(0)
  @maxValue(4096)
  vlanId?: int32;

  /** Indicates if this is a management interface. */
  @visibility(Lifecycle.Read)
  managementInterface?: boolean;

  /** RDMA capability of the network adapter. */
  @visibility(Lifecycle.Read)
  rdmaCapability?: RdmaCapability;

  /** The observed state of network adapter. */
  @visibility(Lifecycle.Read)
  networkAdapterStatus?: NetworkAdapterStatus;

  /** WiFi configuration reported properties. */
  @visibility(Lifecycle.Read)
  wifiConfiguration?: WifiConfigurationReportedProperties;
}

/**
 * Type of network interface.
 */
@added(Versions.v2026_10_01)
union NetworkInterfaceType {
  string,

  /** Ethernet interface. */
  Eth: "Eth",

  /** Wi-Fi interface. */
  wifi: "wifi",
}

/**
 * Current state of the interface.
 */
@added(Versions.v2026_10_01)
union InterfaceState {
  string,

  /** Interface is up. */
  up: "up",

  /** Interface is down. */
  down: "down",
}

/**
 * IP configuration type.
 */
@added(Versions.v2026_10_01)
union IpInterfaceType {
  string,

  /** DHCP configuration. */
  Dhcp: "Dhcp",

  /** Static configuration. */
  Static: "Static",
}

/**
 * The observed state of network adapters.
 */
@added(Versions.v2026_10_01)
model NetworkAdapterStatus {
  /** Network adapter provisioning error code. */
  @visibility(Lifecycle.Read)
  errorCode?: string;

  /** Descriptive error message. */
  @visibility(Lifecycle.Read)
  errorMessage?: string;

  /** Network adapter provisioning status. */
  @visibility(Lifecycle.Read)
  provisioningStatus?: NetworkAdapterProvisioningStatus;
}

/**
 * Network adapter provisioning status.
 */
@added(Versions.v2026_10_01)
model NetworkAdapterProvisioningStatus {
  /** The ID of the operation performed on the network adapter. */
  @visibility(Lifecycle.Read)
  operationId?: string;

  /** The status of the operation performed on the network adapter. */
  @visibility(Lifecycle.Read)
  status?: NetworkAdapterOperationStatus;
}

// ==================== WiFi Types ====================

/**
 * WiFi configuration desired properties.
 */
@added(Versions.v2026_10_01)
model WifiConfigurationDesiredProperties {
  /** WiFi SSID. */
  ssid?: string;

  /** WiFi authentication type. */
  authenticationType?: AuthenticationType;

  /** EAP method used for authentication. */
  eapMethod?: EAPMethod;

  /** Username for enterprise WiFi authentication. */
  username?: string;

  /** WiFi secret reference. */
  wifiSecret?: WifiSecret;
}

/**
 * WiFi secret reference for storing credentials.
 */
@added(Versions.v2026_10_01)
model WifiSecret {
  /** Name of the secret. */
  secretName?: string;

  /** Location of the secret. */
  secretLocation?: string;

  /** Type of the WiFi secret. */
  secretType?: WifiSecretType;
}

/**
 * Type of WiFi secret.
 */
@added(Versions.v2026_10_01)
union WifiSecretType {
  string,

  /** WiFi password. */
  WiFiPassword: "WiFiPassword",

  /** WiFi certificate. */
  WiFiCertificate: "WiFiCertificate",

  /** WiFi CA certificate. */
  WiFiCACertificate: "WiFiCACertificate",
}

/**
 * WiFi configuration reported properties.
 */
@added(Versions.v2026_10_01)
model WifiConfigurationReportedProperties {
  /** WiFi SSID. */
  ssid?: string;

  /** WiFi authentication type. */
  authenticationType?: AuthenticationType;

  /** EAP method used for authentication. */
  eapMethod?: EAPMethod;

  /** WiFi signal strength. */
  @visibility(Lifecycle.Read)
  signalStrength?: int32;

  /** Last successful WiFi connection timestamp. */
  @visibility(Lifecycle.Read)
  lastSuccessfulConnectionTimestamp?: string;

  /** Current WiFi connection state. */
  @visibility(Lifecycle.Read)
  connectionState?: ConnectionState;

  /** Username for enterprise WiFi authentication. */
  username?: string;
}

/**
 * WiFi connection state.
 */
@added(Versions.v2026_10_01)
union ConnectionState {
  string,

  /** WiFi is not configured. */
  NotConfigured: "NotConfigured",

  /** WiFi is connected. */
  Connected: "Connected",

  /** WiFi is disconnected. */
  Disconnected: "Disconnected",

  /** WiFi is connecting. */
  Connecting: "Connecting",

  /** WiFi is disconnecting. */
  Disconnecting: "Disconnecting",

  /** WiFi authentication failed. */
  AuthenticationFailed: "AuthenticationFailed",
}

/**
 * WiFi authentication type.
 */
@added(Versions.v2026_10_01)
union AuthenticationType {
  string,

  /** WPA2 Personal. */
  `WPA2-Personal`: "WPA2-Personal",

  /** WPA2 Enterprise. */
  `WPA2-Enterprise`: "WPA2-Enterprise",

  /** WPA3 Personal. */
  `WPA3-Personal`: "WPA3-Personal",

  /** WPA3 Enterprise. */
  `WPA3-Enterprise`: "WPA3-Enterprise",

  /** Open network. */
  Open: "Open",
}

/**
 * EAP authentication method.
 */
@added(Versions.v2026_10_01)
union EAPMethod {
  string,

  /** PEAP authentication. */
  PEAP: "PEAP",

  /** EAP-TLS authentication. */
  `EAP-TLS`: "EAP-TLS",

  /** EAP-TTLS authentication. */
  `EAP-TTLS`: "EAP-TTLS",

  /** EAP-FAST authentication. */
  `EAP-FAST`: "EAP-FAST",
}

/**
 * Status of network adapter operation.
 */
@added(Versions.v2026_10_01)
union NetworkAdapterOperationStatus {
  string,

  /** Operation succeeded. */
  Succeeded: "Succeeded",

  /** Operation failed. */
  Failed: "Failed",

  /** Operation in progress. */
  InProgress: "InProgress",
}

/**
 * Properties of the Network Adapter Job.
 */
@added(Versions.v2026_10_01)
@discriminator("jobType")
model EdgeMachineNetworkAdapterJobProperties {
  /** Type of operation. */
  @visibility(Lifecycle.Create, Lifecycle.Read)
  jobType: NetworkAdapterJobType;

  /** Deployment mode to trigger job. */
  deploymentMode?: DeploymentMode;

  /** Provisioning state of the job. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /** Unique, immutable job id. */
  @visibility(Lifecycle.Read)
  jobId?: string;

  /** The UTC date and time at which the job started. */
  @visibility(Lifecycle.Read)
  startTimeUtc?: utcDateTime;

  /** The UTC date and time at which the job completed. */
  @visibility(Lifecycle.Read)
  endTimeUtc?: utcDateTime;

  /** Status of Edge device job. */
  @visibility(Lifecycle.Read)
  status?: JobStatus;

  /** Error details if job failed. */
  @visibility(Lifecycle.Read)
  error?: Azure.ResourceManager.Foundations.ErrorDetail;

  /** Reported properties for Network Adapter Job. */
  @visibility(Lifecycle.Read)
  reportedProperties?: NetworkAdapterJobReportedProperties;
}

/**
 * Type of network adapter job operation.
 */
@added(Versions.v2026_10_01)
union NetworkAdapterJobType {
  string,

  /** Apply configuration to the network adapter. */
  ApplyConfiguration: "ApplyConfiguration",

  /** Force push configuration to the network adapter. */
  ForcePush: "ForcePush",

  /** Job to resolve configuration drift between desired and reported state. */
  SyncConfiguration: "SyncConfiguration",
}

/**
 * Properties for applying network adapter configuration.
 */
@added(Versions.v2026_10_01)
model ApplyConfigurationNetworkAdapterJobProperties
  extends EdgeMachineNetworkAdapterJobProperties {
  /** Job type. */
  jobType: NetworkAdapterJobType.ApplyConfiguration;

  /** The desired network configuration to apply. */
  targetConfiguration: NetworkAdapterConfiguration;
}

/**
 * Properties for force push of network adapter configuration.
 */
@added(Versions.v2026_10_01)
model ForcePushNetworkAdapterJobProperties
  extends EdgeMachineNetworkAdapterJobProperties {
  /** Job type. */
  jobType: NetworkAdapterJobType.ForcePush;
}

/**
 * Properties for resolving network adapter configuration drift.
 */
@added(Versions.v2026_10_01)
model SyncConfigurationNetworkAdapterJobProperties
  extends EdgeMachineNetworkAdapterJobProperties {
  /** Job type. */
  jobType: NetworkAdapterJobType.SyncConfiguration;

  /** The strategy to use for resolving the configuration drift. */
  @visibility(Lifecycle.Create)
  resolutionStrategy: ResolutionStrategy;
}

/**
 * Reported properties for Network Adapter Job.
 */
@added(Versions.v2026_10_01)
model NetworkAdapterJobReportedProperties {
  /**
   * The percentage of the job that is complete.
   */
  @visibility(Lifecycle.Read)
  percentComplete?: int32;

  /** Validation status of Network Adapter Job. */
  @visibility(Lifecycle.Read)
  validationStatus?: NetworkAdapterActionStatus;

  /** Deployment status of Network Adapter Job. */
  @visibility(Lifecycle.Read)
  deploymentStatus?: NetworkAdapterActionStatus;
}

/**
 * The action plan deployment status for Network Adapter Job.
 */
@added(Versions.v2026_10_01)
model NetworkAdapterActionStatus {
  /** Status of ECE action Network Adapter Job. */
  @visibility(Lifecycle.Read)
  status?: string;

  /** List of steps of Network Adapter Job. */
  @visibility(Lifecycle.Read)
  @identifiers(#["name"])
  steps?: NetworkAdapterDeploymentStep[];
}

/**
 * The Step of Network Adapter Job.
 */
@added(Versions.v2026_10_01)
model NetworkAdapterDeploymentStep {
  /** Name of step. */
  @visibility(Lifecycle.Read)
  name?: string;

  /** Description of step. */
  @visibility(Lifecycle.Read)
  description?: string;

  /** FullStepIndex of step. */
  @visibility(Lifecycle.Read)
  fullStepIndex?: string;

  /** Start time of step. */
  @visibility(Lifecycle.Read)
  startTimeUtc?: string;

  /** End time of step. */
  @visibility(Lifecycle.Read)
  endTimeUtc?: string;

  /** Status of step (Error, Success, InProgress). */
  @visibility(Lifecycle.Read)
  status?: string;

  /** List of nested steps. */
  @visibility(Lifecycle.Read)
  @identifiers(#["name"])
  steps?: NetworkAdapterDeploymentStep[];

  /** List of exceptions. */
  @visibility(Lifecycle.Read)
  exception?: string[];
}

////////////////////////////////////////////////////////////////
//////// Edge Machine Storage Models /////////
////////////////////////////////////////////////////////////////

/**
 * Read-only properties of a storage pool on an Edge Machine.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model EdgeMachineStoragePoolProperties {
  /** Type of the storage pool reported by the device. */
  @visibility(Lifecycle.Read)
  poolType?: EdgeMachineStoragePoolType;

  /** Actual state of the storage pool reported by the device. */
  @visibility(Lifecycle.Read)
  reportedProperties?: EdgeMachineStoragePoolReportedProperties;

  /** Provisioning state of the storage pool resource. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/** Actual state of a storage pool reported by the device. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model EdgeMachineStoragePoolReportedProperties {
  /** OS-level pool name, which is the volume group name on Linux. This may differ from the ARM resource name. */
  @visibility(Lifecycle.Read)
  name?: string;

  /** Total pool capacity in bytes, equal to the sum of member physical volume sizes on Linux. */
  @visibility(Lifecycle.Read)
  sizeInBytes?: int64;

  /** Capacity not yet allocated to any volume, in bytes. This is the free space in the volume group on Linux and is used by the resource provider to validate volume creation. */
  @visibility(Lifecycle.Read)
  availableSizeInBytes?: int64;
}

/** Storage pool technologies for Edge Machines. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union EdgeMachineStoragePoolType {
  string,

  /** Logical Volume Manager storage pool. */
  LVM: "LVM",

  /** Storage Spaces storage pool. */
  StorageSpaces: "StorageSpaces",
}

/**
 * Properties of a disk.
 */
@added(Versions.v2026_10_01)
model EdgeMachineDiskProperties {
  /** The authoritative desired configuration for this disk. */
  diskConfiguration?: DiskConfiguration;

  /** The actual state of the disk as reported by the device. */
  @visibility(Lifecycle.Read)
  reportedProperties?: DiskReportedProperties;

  /** Provisioning state of the disk resource. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/**
 * Desired configuration for a disk.
 */
@added(Versions.v2026_10_01)
model DiskConfiguration {
  /** List of desired volumes on this disk. */
  @identifiers(#["path"])
  volumes?: DiskVolumeConfiguration[];
}

/**
 * Configuration for a volume on a disk.
 */
@added(Versions.v2026_10_01)
model DiskVolumeConfiguration {
  /** Size of the volume in bytes. */
  sizeInBytes: string;

  /** Mount path for the volume (e.g., /data or D:\data). */
  path: string;

  /** File system type to format the volume with. */
  fileSystem?: DiskFileSystemType;
}

/**
 * File system types supported for volumes.
 */
@added(Versions.v2026_10_01)
union DiskFileSystemType {
  string,

  /** ext4 file system (Linux). */
  ext4: "ext4",

  /** xfs file system (Linux). */
  xfs: "xfs",

  /** NTFS file system (Windows). */
  NTFS: "NTFS",

  /** ReFS file system (Windows). */
  ReFS: "ReFS",

  /** vfat file system (Linux/cross-platform). */
  vfat: "vfat",

  /** FAT32 file system. */
  fat32: "fat32",

  /** FAT file system. */
  fat: "fat",
}

/**
 * The actual state of the disk as reported by the device.
 */
@added(Versions.v2026_10_01)
model DiskReportedProperties {
  /** The actual disk name as reported by the OS. */
  @visibility(Lifecycle.Read)
  diskName?: string;

  /** Model number of the hardware. */
  @visibility(Lifecycle.Read)
  `model`?: string;

  /** The manufacturer of the disk. */
  @visibility(Lifecycle.Read)
  manufacturer?: string;

  /** Indicates whether the disk manufacturer is supported for the validated solution recipe ring. Defaults to true. Set to false when the SAN vendor is not in the allowed vendor list for the current ring. */
  @visibility(Lifecycle.Read)
  isSupported?: boolean;

  /** Serial number. */
  @visibility(Lifecycle.Read)
  serialNumber?: string;

  /** Firmware version. */
  @visibility(Lifecycle.Read)
  firmwareVersion?: string;

  /** Size in bytes. */
  @visibility(Lifecycle.Read)
  sizeInBytes?: string;

  /** Storage type of the disk. */
  @added(Versions.v2026_10_01)
  @visibility(Lifecycle.Read)
  storageType?: DiskStorageType;

  /** Type of the disk. */
  @visibility(Lifecycle.Read)
  diskType?: DiskType;

  /** Bus location of the disk. */
  @visibility(Lifecycle.Read)
  busLocation?: string;

  /** Unallocated space on the disk in bytes. */
  @visibility(Lifecycle.Read)
  unallocatedSizeInBytes?: string;

  /** Current state of the disk. */
  @visibility(Lifecycle.Read)
  state?: DiskState;

  /** List of volumes on this disk. */
  @visibility(Lifecycle.Read)
  @identifiers(#["volumeId"])
  volumes?: DiskVolumeReportedProperties[];
}

/**
 * Type of disk.
 */
@added(Versions.v2026_10_01)
union DiskType {
  string,

  /** Unknown disk type. */
  Unknown: "Unknown",

  /** Storage Class Memory disk. */
  SCM: "SCM",

  /** NVMe disk. */
  NVMe: "NVMe",

  /** SATA disk. */
  SATA: "SATA",

  /** Solid State Drive. */
  SSD: "SSD",

  /** Hard Disk Drive. */
  HDD: "HDD",

  /** Virtual disk. */
  Virtual: "Virtual",

  /** Other disk type. */
  Other: "Other",
}

/**
 * Storage type of the disk.
 */
@added(Versions.v2026_10_01)
union DiskStorageType {
  string,

  /** SAN storage. */
  SAN: "SAN",

  /** Storage Spaces Direct storage. */
  S2D: "S2D",
}

/**
 * State of the disk.
 */
@added(Versions.v2026_10_01)
union DiskState {
  string,

  /** Disk is online and available. */
  Online: "Online",

  /** Disk is offline. */
  Offline: "Offline",

  /** Disk has failed. */
  Failed: "Failed",

  /** Disk is missing. */
  Missing: "Missing",

  /** Disk state is unknown. */
  Unknown: "Unknown",
}

/**
 * Reported properties of a volume on the disk.
 */
@added(Versions.v2026_10_01)
model DiskVolumeReportedProperties {
  /** Size of the volume in bytes. */
  @visibility(Lifecycle.Read)
  sizeInBytes?: string;

  /** Mount path for the volume. */
  @visibility(Lifecycle.Read)
  path?: string;

  /** File system type. */
  @visibility(Lifecycle.Read)
  fileSystem?: string;

  /** Unique identifier for the partition. */
  @visibility(Lifecycle.Read)
  partitionId?: string;

  /** Partition number. */
  @visibility(Lifecycle.Read)
  partitionNumber?: int32;

  /** Byte offset of the partition start. */
  @visibility(Lifecycle.Read)
  offsetInBytes?: int64;

  /** Name of the volume. */
  @visibility(Lifecycle.Read)
  name?: string;

  /** Indicates if this volume is a boot volume. */
  @visibility(Lifecycle.Read)
  isBoot?: boolean;

  /** Available space on the volume in bytes. */
  @visibility(Lifecycle.Read)
  sizeRemainingInBytes?: string;

  /** Resource name of the volume. */
  @visibility(Lifecycle.Read)
  resourceName?: string;
}

/**
 * Properties of a volume.
 */
@added(Versions.v2026_10_01)
model EdgeMachineVolumeProperties {
  /** Desired configuration for this volume. */
  volumeConfiguration?: VolumeConfiguration;

  /** The actual state of the volume as reported by the device. */
  @visibility(Lifecycle.Read)
  reportedProperties?: VolumeReportedProperties;

  /** Provisioning state of the volume resource. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/**
 * Desired configuration for a volume. Reserved for future use.
 */
@added(Versions.v2026_10_01)
model VolumeConfiguration {
  /** Reserved for future volume configuration options. */
  reserved?: string;
}

/**
 * The actual state of the volume as reported by the device.
 */
@added(Versions.v2026_10_01)
model VolumeReportedProperties {
  /** Unique identifier for the partition. */
  @visibility(Lifecycle.Read)
  partitionId?: string;

  /** Byte offset of the partition start. */
  @visibility(Lifecycle.Read)
  offsetInBytes?: int64;

  /** Label of the volume. */
  @visibility(Lifecycle.Read)
  name?: string;

  /** Access path for the volume. */
  @visibility(Lifecycle.Read)
  path?: string;

  /** ARM resource ID of the parent disk. */
  @visibility(Lifecycle.Read)
  parentDiskId?: string;

  /** Indicates if this volume is a boot volume. */
  @visibility(Lifecycle.Read)
  isBoot?: boolean;

  /** Total size of the volume in bytes. */
  @visibility(Lifecycle.Read)
  sizeInBytes?: string;

  /** Available space on the volume in bytes. */
  @visibility(Lifecycle.Read)
  sizeRemainingInBytes?: string;

  /** File system on the volume. */
  @visibility(Lifecycle.Read)
  fileSystem?: string;
}

/**
 * Base properties shared by all disk job types.
 */
@added(Versions.v2026_10_01)
model EdgeMachineDiskJobBaseProperties {
  /** Deployment mode to trigger job. */
  deploymentMode?: DeploymentMode;

  /** Job provisioning state. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /** Unique, immutable job id. */
  @visibility(Lifecycle.Read)
  jobId?: string;

  /** The UTC date and time at which the job started. */
  @visibility(Lifecycle.Read)
  startTimeUtc?: utcDateTime;

  /** The UTC date and time at which the job completed. */
  @visibility(Lifecycle.Read)
  endTimeUtc?: utcDateTime;

  /** Status of disk job. */
  @visibility(Lifecycle.Read)
  status?: JobStatus;

  /** Error details if job failed. */
  @visibility(Lifecycle.Read)
  error?: Azure.ResourceManager.Foundations.ErrorDetail;

  /** Properties reported by the job execution. */
  @visibility(Lifecycle.Read)
  reportedProperties?: DiskJobReportedProperties;
}

/**
 * Disk Job properties.
 */
@added(Versions.v2026_10_01)
@discriminator("jobType")
model EdgeMachineDiskJobProperties {
  /** Job Type to support polymorphic resource. */
  @visibility(Lifecycle.Create, Lifecycle.Read)
  jobType: DiskJobType;

  ...EdgeMachineDiskJobBaseProperties;
}

/**
 * Job Type supported for disk operations.
 */
@added(Versions.v2026_10_01)
union DiskJobType {
  string,

  /** Job to create a volume on the disk. */
  CreateVolume: "CreateVolume",

  /** Job to resolve configuration drift between desired and reported state. */
  SyncConfiguration: "SyncConfiguration",
}

/**
 * Reported properties of a disk job.
 */
@added(Versions.v2026_10_01)
model DiskJobReportedProperties {
  /** Percentage of job completion. */
  @visibility(Lifecycle.Read)
  percentComplete?: int32;

  /** Validation status of Disk Job. */
  @visibility(Lifecycle.Read)
  validationStatus?: DiskActionStatus;

  /** Deployment status of Disk Job. */
  @visibility(Lifecycle.Read)
  deploymentStatus?: DiskActionStatus;
}

/**
 * The action plan deployment status for Disk Job.
 */
@added(Versions.v2026_10_01)
model DiskActionStatus {
  /** Status of ECE action Disk Job. */
  @visibility(Lifecycle.Read)
  status?: string;

  /** List of steps of Disk Job. */
  @visibility(Lifecycle.Read)
  @identifiers(#["name"])
  steps?: DiskDeploymentStep[];
}

/**
 * The Step of Disk Job.
 */
@added(Versions.v2026_10_01)
model DiskDeploymentStep {
  /** Name of step. */
  @visibility(Lifecycle.Read)
  name?: string;

  /** Description of step. */
  @visibility(Lifecycle.Read)
  description?: string;

  /** FullStepIndex of step. */
  @visibility(Lifecycle.Read)
  fullStepIndex?: string;

  /** Start time of step. */
  @visibility(Lifecycle.Read)
  startTimeUtc?: string;

  /** End time of step. */
  @visibility(Lifecycle.Read)
  endTimeUtc?: string;

  /** Status of step (Error, Success, InProgress). */
  @visibility(Lifecycle.Read)
  status?: string;

  /** List of nested steps. */
  @visibility(Lifecycle.Read)
  @identifiers(#["name"])
  steps?: DiskDeploymentStep[];

  /** List of exceptions. */
  @visibility(Lifecycle.Read)
  exception?: string[];
}

/**
 * Properties for creating a volume on a disk.
 */
@added(Versions.v2026_10_01)
model CreateVolumeJobProperties extends EdgeMachineDiskJobProperties {
  /** Job type. */
  jobType: DiskJobType.CreateVolume;

  /** Size of the volume to create in bytes. */
  sizeInBytes: string;

  /** Absolute path where the volume should be mounted. */
  path: string;

  /** File system type to format the volume with. */
  @visibility(Lifecycle.Create)
  fileSystem?: DiskFileSystemType;

  /** ARM resource ID of the created volume. */
  @visibility(Lifecycle.Read)
  createdVolumeId?: string;
}

/**
 * Properties for deleting a volume from a disk.
 */
@added(Versions.v2026_10_01)
model DeleteVolumeJobProperties extends EdgeMachineDiskPrivilegedJobProperties {
  /** Job type. */
  jobType: PrivilegedJobType.DeleteVolume;

  /** The mount path of the volume to delete. */
  volumePath: string;

  /** Confirmation flag that must be set to true to proceed with deletion. */
  confirmDeletion?: boolean = false;
}

/**
 * Properties for resolving configuration drift.
 */
@added(Versions.v2026_10_01)
model SyncConfigurationJobProperties extends EdgeMachineDiskJobProperties {
  /** Job type. */
  jobType: DiskJobType.SyncConfiguration;

  /** The strategy to use for resolving the configuration drift. */
  @visibility(Lifecycle.Create)
  resolutionStrategy: ResolutionStrategy;
}

/**
 * Strategy for resolving configuration drift.
 */
@added(Versions.v2026_10_01)
union ResolutionStrategy {
  string,

  /** Trust Cloud. Push the desiredConfiguration down to the device. */
  ApplyDesired: "ApplyDesired",

  /** Trust Device. Update the desiredConfiguration in ARM to match the reported state. */
  AcceptReported: "AcceptReported",
}

/**
 * Describes a single drift discrepancy between desired and reported state.
 */
@added(Versions.v2026_10_01)
model DriftDetail {
  /** The type of drift detected. */
  @visibility(Lifecycle.Read)
  driftType?: DriftType;

  /** Property name that has drifted (for PropertyMismatch). */
  @visibility(Lifecycle.Read)
  propertyName?: string;

  /** Desired value (for PropertyMismatch). */
  @visibility(Lifecycle.Read)
  desiredValue?: string;

  /** Reported value (for PropertyMismatch). */
  @visibility(Lifecycle.Read)
  reportedValue?: string;
}

/**
 * Type of drift detected.
 */
@added(Versions.v2026_10_01)
union DriftType {
  string,

  /** A volume exists in desiredConfiguration but is not present on the device. */
  MissingOnDevice: "MissingOnDevice",

  /** A volume exists on the device but is not present in desiredConfiguration. */
  ExtraOnDevice: "ExtraOnDevice",

  /** A property value differs between desired and reported state. */
  PropertyMismatch: "PropertyMismatch",
}

////////////////////////////////////////////////////////////////
////////// Disk Privileged Job Models //////////////////////////
////////////////////////////////////////////////////////////////

/**
 * Disk Privileged Job properties.
 */
@added(Versions.v2026_10_01)
@discriminator("jobType")
model EdgeMachineDiskPrivilegedJobProperties {
  /** Privileged Job Type to support polymorphic resource. */
  @visibility(Lifecycle.Create, Lifecycle.Read)
  jobType: PrivilegedJobType;

  ...EdgeMachineDiskJobBaseProperties;
}

/**
 * Job Type supported for disk privileged operations.
 */
@added(Versions.v2026_10_01)
union PrivilegedJobType {
  string,

  /** Job to delete a volume from the disk. */
  DeleteVolume: "DeleteVolume",
}

/**
 * List of Disk Privileged Job resources.
 */
@added(Versions.v2026_10_01)
model EdgeMachineDiskPrivilegedJobListResult
  is Azure.Core.Page<EdgeMachineDiskPrivilegedJob>;

////////////////////////////////////////////////////////////////
////// EdgeMachineSecuritySettings Models /////////////////////
////////////////////////////////////////////////////////////////

/**
 * Properties of an Edge Machine Security Settings resource.
 */
@added(Versions.v2026_10_01)
model EdgeMachineSecurityProperties {
  /**
   * The provisioning state of the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Compliance status values synchronized from Guest Configuration.
   */
  @visibility(Lifecycle.Read)
  securityComplianceStatus?: EdgeMachineSecurityComplianceStatus;

  /**
   * First synchronization timestamp in UTC.
   */
  @visibility(Lifecycle.Read)
  registrationTimestamp?: utcDateTime;

  /**
   * Most recent synchronization timestamp in UTC.
   */
  @visibility(Lifecycle.Read)
  lastSyncTimestamp?: utcDateTime;
}

/**
 * Compliance status payload for edge machine security settings.
 */
@added(Versions.v2026_10_01)
model EdgeMachineSecurityComplianceStatus {
  /**
   * FIPS compliance status.
   */
  @visibility(Lifecycle.Read)
  fipsStatus?: ComplianceStatus;

  /**
   * Secure Boot compliance status.
   */
  @visibility(Lifecycle.Read)
  secureBootStatus?: ComplianceStatus;

  /**
   * Encryption at rest compliance status.
   */
  @visibility(Lifecycle.Read)
  encryptionAtRestStatus?: ComplianceStatus;

  /**
   * SELinux policy compliance status.
   */
  @visibility(Lifecycle.Read)
  seLinuxPolicyStatus?: ComplianceStatus;

  /**
   * Security baseline compliance status.
   */
  @visibility(Lifecycle.Read)
  securityBaselineStatus?: ComplianceStatus;
}

////////////////////////////////////////////////////////////////
////////// Local Availability Zone Config Job Models ///////////
////////////////////////////////////////////////////////////////

/** A single local availability zone entry containing the list of nodes belonging to it. */
@added(Versions.v2027_01_01)
model LocalAvailabilityZoneEntry {
  /** List of node names assigned to this local availability zone. All cluster nodes must appear exactly once across all zone entries. */
  nodes: string[];
}

/** Configuration for local availability zones, including the naming prefix and zone-to-node mappings. */
@added(Versions.v2027_01_01)
model LocalAvailabilityZoneConfiguration {
  /** Naming prefix used to generate local availability zone names (Prefix1..PrefixN). */
  @pattern("^[a-zA-Z0-9-]{1,8}$")
  prefix: string;

  /** Array of zone-to-node mappings. Each entry specifies the nodes belonging to one local availability zone. Maximum 8 zones allowed. Each zone must contain at least one node. Every cluster node must be assigned to exactly one zone. */
  @minItems(1)
  @maxItems(8)
  @Azure.ResourceManager.identifiers(#[])
  zones: LocalAvailabilityZoneEntry[];
}

/** Properties for configuring local availability zones in the cluster. */
@added(Versions.v2027_01_01)
model HciConfigureLocalAvailabilityZoneJobProperties
  extends ClusterJobProperties {
  /** ClusterJob Type to support polymorphic resource. */
  jobType: HciJobType.ConfigureLocalAvailabilityZone;

  /** Configuration for local availability zones including naming prefix and zone-to-node mappings. */
  localAvailabilityZoneConfiguration: LocalAvailabilityZoneConfiguration;
}

////////////////////////////////////////////////////////////////
//////////////// Cluster Volume Models //////////////////////////
////////////////////////////////////////////////////////////////

/** Properties of a cluster volume. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ClusterVolumeProperties {
  /** The authoritative desired configuration for the cluster volume. Contains only the properties that can be set by the caller. */
  configuration?: ClusterVolumeConfiguration;

  /** The actual state of the cluster volume as reported by the cluster. */
  @visibility(Lifecycle.Read)
  reportedProperties?: ClusterVolumeReportedProperties;

  /** Provisioning state of the cluster volume resource. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/** The writable configuration for a cluster volume. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ClusterVolumeConfiguration {
  /** Placement mode for the volume. */
  placementMode?: ClusterVolumePlacementMode;
}

/** Properties of the cluster volume job. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
@discriminator("jobType")
model ClusterVolumeJobProperties {
  /** Type of operation. */
  @visibility(Lifecycle.Create, Lifecycle.Read)
  jobType: ClusterVolumeJobType;

  /** Deployment mode to trigger the job. */
  deploymentMode?: DeploymentMode;

  /** Provisioning state of the job. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /** Unique, immutable job identifier. */
  @visibility(Lifecycle.Read)
  jobId?: string;

  /** The UTC date and time at which the job started. */
  @visibility(Lifecycle.Read)
  startTimeUtc?: utcDateTime;

  /** The UTC date and time at which the job completed. */
  @visibility(Lifecycle.Read)
  endTimeUtc?: utcDateTime;

  /** Status of the cluster volume job. */
  @visibility(Lifecycle.Read)
  status?: JobStatus;

  /** Error details if the job failed. */
  @visibility(Lifecycle.Read)
  error?: Azure.ResourceManager.Foundations.ErrorDetail;

  /** Reported properties for the cluster volume job. */
  @visibility(Lifecycle.Read)
  reportedProperties?: ClusterVolumeJobReportedProperties;
}

/** Type of cluster volume job operation. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ClusterVolumeJobType {
  string,

  /** Job to apply the desired configuration to the cluster volume. */
  ApplyVolumeConfiguration: "ApplyVolumeConfiguration",
}

/** Properties for applying the desired configuration to the cluster volume. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ApplyVolumeConfigurationClusterVolumeJobProperties
  extends ClusterVolumeJobProperties {
  /** Job type. */
  @visibility(Lifecycle.Create, Lifecycle.Read)
  jobType: ClusterVolumeJobType.ApplyVolumeConfiguration;

  /** The desired cluster volume configuration to apply. */
  targetConfiguration: ClusterVolumeConfiguration;
}

/** Reported properties for the cluster volume job. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ClusterVolumeJobReportedProperties {
  /** The percentage of the job that is complete. */
  @visibility(Lifecycle.Read)
  percentComplete?: int32;

  /** Deployment status reported by the device for the cluster volume job. */
  @visibility(Lifecycle.Read)
  deploymentStatus?: EceActionStatus;
}

/** The actual state of the cluster volume as reported by the cluster. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ClusterVolumeReportedProperties {
  /** Volume GUID. Primary identifier for the cluster volume. */
  @visibility(Lifecycle.Read)
  id?: string;

  /** User-visible volume label. */
  @visibility(Lifecycle.Read)
  name?: string;

  /** Cluster volume mount path. This can be a CSV path or device path depending on the backing storage. */
  @visibility(Lifecycle.Read)
  path?: string;

  /** Volume GUID. Primary identifier for the cluster volume. */
  @visibility(Lifecycle.Read)
  volumeId?: string;

  /** Cluster resource GUID for a PDR-backed volume when applicable. */
  @visibility(Lifecycle.Read)
  clusterResourceId?: string;

  /** Health roll-up reported by Windows Health Service. */
  @visibility(Lifecycle.Read)
  statusCategory?: ClusterVolumeStatusCategory;

  /** Operational status codes for the volume. */
  @visibility(Lifecycle.Read)
  status?: int32[];

  /** Total cluster volume size in bytes. */
  @visibility(Lifecycle.Read)
  sizeInBytes?: int64;

  /** Free space in bytes. */
  @visibility(Lifecycle.Read)
  sizeRemainingInBytes?: int64;

  /** Filesystem type (NTFS, ReFS, CSVFS_NTFS, CSVFS_ReFS). */
  @visibility(Lifecycle.Read)
  fileSystem?: string;

  /** Volume resiliency type. */
  @visibility(Lifecycle.Read)
  resiliency?: ClusterVolumeResiliency;

  /** Dominant media type for the volume. */
  @visibility(Lifecycle.Read)
  media?: ClusterVolumeMediaType;

  /** Fault domain level for placement. */
  @visibility(Lifecycle.Read)
  faultDomainAwareness?: ClusterVolumeFaultDomainAwareness;

  /** Provisioning mode for the volume. */
  @visibility(Lifecycle.Read)
  provisioningType?: ClusterVolumeProvisioningType;

  /** Placement mode for the volume. */
  @visibility(Lifecycle.Read)
  placementMode?: ClusterVolumePlacementMode;

  /** Name of the containing storage pool. */
  @visibility(Lifecycle.Read)
  storagePoolName?: string;

  /** Current owner node for the cluster volume when applicable. */
  @visibility(Lifecycle.Read)
  server?: string;

  /** Whether data deduplication is enabled. */
  @visibility(Lifecycle.Read)
  isDedupEnabled?: boolean;

  /** Whether BitLocker encryption is enabled. */
  @visibility(Lifecycle.Read)
  isEncrypted?: boolean;

  /** Whether ReFS integrity streams are enabled. */
  @visibility(Lifecycle.Read)
  isIntegrityEnabled?: boolean;
}

/** Health roll-up status category for a cluster volume. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ClusterVolumeStatusCategory {
  string,

  /** Volume is healthy. */
  Healthy: "Healthy",

  /** Volume has a warning. */
  Warning: "Warning",

  /** Volume is unhealthy. */
  Unhealthy: "Unhealthy",

  /** Volume is missing. */
  Missing: "Missing",

  /** Other status. */
  Others: "Others",
}

/** Volume resiliency type. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ClusterVolumeResiliency {
  string,

  /** Unknown resiliency. */
  Unknown: "Unknown",

  /** Simple (no resiliency). */
  Simple: "Simple",

  /** Single parity. */
  SingleParity: "SingleParity",

  /** Dual parity. */
  DualParity: "DualParity",

  /** Two-way mirror. */
  TwoWayMirror: "TwoWayMirror",

  /** Three-way mirror. */
  ThreeWayMirror: "ThreeWayMirror",

  /** Mirror-accelerated parity (MRT). */
  MRT: "MRT",
}

/** Dominant media type for a cluster volume. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ClusterVolumeMediaType {
  string,

  /** Unknown media type. */
  Unknown: "Unknown",

  /** Hard disk drive. */
  Disk: "Disk",

  /** Solid-state drive. */
  SSD: "SSD",

  /** Journal device. */
  Journal: "Journal",

  /** Storage-class memory. */
  SCM: "SCM",
}

/** Fault domain awareness level for a cluster volume. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ClusterVolumeFaultDomainAwareness {
  string,

  /** Unknown fault domain. */
  Unknown: "Unknown",

  /** Drive-level fault domain. */
  Drive: "Drive",

  /** Enclosure-level fault domain. */
  Enclosure: "Enclosure",

  /** Server-level fault domain. */
  Server: "Server",

  /** Chassis-level fault domain. */
  Chassis: "Chassis",

  /** Rack-level fault domain. */
  Rack: "Rack",
}

/** Provisioning type for a cluster volume. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ClusterVolumeProvisioningType {
  string,

  /** Thin provisioning. */
  Thin: "Thin",

  /** Fixed provisioning. */
  Fixed: "Fixed",
}

/** Placement mode for a cluster volume. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ClusterVolumePlacementMode {
  string,

  /** Infrastructure-managed placement. */
  Infrastructure: "infrastructure",

  /** Automatic placement. */
  Auto: "auto",

  /** Manual placement. */
  Manual: "manual",

  /** Reserved placement. */
  Reserved: "reserved",
}

/** The desired proxy configuration captured in a network profile snapshot. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ProxyConfigurationDetail {
  /** Connection URI of the proxy server. Required when isEnabled is true. */
  connectionUri?: string;

  /** Port number of the proxy server. Required when isEnabled is true. */
  port?: string;

  /** List of addresses or patterns that should bypass the proxy. */
  bypassList?: string[];

  /** Whether the proxy should be active on the device. */
  isEnabled?: boolean;
}

/** Properties of a proxy configuration resource. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ProxyConfigurationProperties {
  /**
   * The intended proxy configuration as set from the cloud.
   * Updated at Apply job creation time. Seeded from webProxy in
   * TargetDeviceConfiguration when the EdgeMachine first reaches Purposed.
   */
  @visibility(Lifecycle.Read)
  desiredConfiguration?: ProxyConfigurationDetail;

  /** The actual proxy configuration last reported by the device via the RP data path. */
  @visibility(Lifecycle.Read)
  reportedConfiguration?: ProxyConfigurationReportedDetail;

  /** Indicates whether desiredConfiguration and reportedConfiguration are in sync. */
  @visibility(Lifecycle.Read)
  configurationState?: ProxyConfigurationState;

  /** Provisioning state of the proxy configuration resource. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/**
 * The actual proxy configuration as last reported by the device.
 * Written by the RP data path; read-only for customers.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ProxyConfigurationReportedDetail {
  /** Connection URI as reported by the device. */
  @visibility(Lifecycle.Read)
  connectionUri?: string;

  /** Port number as reported by the device. */
  @visibility(Lifecycle.Read)
  port?: string;

  /** Bypass list as reported by the device. */
  @visibility(Lifecycle.Read)
  bypassList?: string[];

  /** Whether the proxy is currently active on the device, as reported. */
  @visibility(Lifecycle.Read)
  isEnabled?: boolean;

  /** UTC timestamp of the last device report received by the RP. */
  @visibility(Lifecycle.Read)
  lastReportedTimestamp?: utcDateTime;
}

/** Indicates whether the desired and reported proxy configurations are in sync. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ProxyConfigurationState {
  string,

  /** Desired and reported configurations match. */
  InSync: "InSync",

  /** Desired and reported configurations diverge. A Sync job must be submitted before a new Apply job is accepted. */
  Drifted: "Drifted",
}

/**
 * Base properties for a proxy configuration job.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
@discriminator("jobType")
model ProxyConfigurationJobProperties {
  /** Type of proxy configuration job. Determines the polymorphic subtype. */
  @visibility(Lifecycle.Create, Lifecycle.Read)
  jobType: ProxyConfigurationJobType;

  /** Provisioning state of the proxy configuration job resource. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /** Unique, immutable job identifier. */
  @visibility(Lifecycle.Read)
  jobId?: string;

  /** UTC time at which the job started. */
  @visibility(Lifecycle.Read)
  startTimeUtc?: utcDateTime;

  /** UTC time at which the job completed. */
  @visibility(Lifecycle.Read)
  endTimeUtc?: utcDateTime;

  /** Status of the job. */
  @visibility(Lifecycle.Read)
  status?: JobStatus;

  /** Error details. */
  @visibility(Lifecycle.Read)
  error?: Azure.ResourceManager.Foundations.ErrorDetail;
}

/**
 * Type of proxy configuration job.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ProxyConfigurationJobType {
  string,

  /** Push a new proxy configuration to the device. Updates desiredConfiguration on the proxy resource at job creation time. Rejected if configurationState is Drifted or if a ConfigureNetworking, ProvisionOs, or DownloadOs EdgeMachine job is in-flight. */
  Apply: "Apply",

  /** Reconcile a configuration drift. Does not require a clean configurationState — this is the intended remediation path. Sub-typed by syncDirection. */
  Sync: "Sync",
}

/**
 * Properties for an Apply job that pushes a new proxy configuration to the device.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ApplyProxyConfigurationJobProperties
  extends ProxyConfigurationJobProperties {
  /** Type of proxy configuration job. */
  jobType: ProxyConfigurationJobType.Apply;

  /** Whether to enable or disable the proxy on the device. When false, the proxy is disabled on the device but connectionUri and port are preserved in desiredConfiguration. */
  isEnabled: boolean;

  /** Connection URI of the proxy server. Required when isEnabled is true. */
  connectionUri?: string;

  /** Port number of the proxy server. Required when isEnabled is true. */
  port?: string;

  /** List of addresses or patterns that should bypass the proxy. */
  bypassList?: string[];
}

/**
 * Properties for a Sync job that reconciles configuration drift.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model SyncProxyConfigurationJobProperties
  extends ProxyConfigurationJobProperties {
  /** Type of proxy configuration job. */
  jobType: ProxyConfigurationJobType.Sync;

  /** Direction of the sync operation. */
  syncDirection: ProxySyncDirection;
}

/**
 * Direction of a proxy configuration sync operation.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ProxySyncDirection {
  string,

  /** Re-push the current desiredConfiguration to the device. Use to recover after a failed Apply or to override an unwanted local device change. */
  SyncToDevice: "SyncToDevice",

  /** Copy reportedConfiguration into desiredConfiguration. Use to acknowledge and canonicalize a locally-made change on the device, clearing the Drifted state. */
  AcceptReported: "AcceptReported",
}

////////////////////////////////////////////////////////////////
/////////// PRIVATE PREVIEW - Network Profile Models ///////////
////////////////////////////////////////////////////////////////

/**
 * Network Profile properties. The resource is a service hydrated projection that merges the
 * desired networking configuration of the cluster with the state observed on the nodes.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model NetworkProfileProperties {
  /**
   * Lifecycle state of the network profile projection.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Last time the reconciled snapshot was refreshed across all sections.
   */
  @visibility(Lifecycle.Read)
  lastSyncTimestamp?: utcDateTime;

  /**
   * Outcome of the last reconciliation pass.
   */
  @visibility(Lifecycle.Read)
  lastSyncStatus?: NetworkProfileSyncStatus;

  /**
   * Reconciled cluster uniform networking snapshot. Contains only values that are identical on
   * every node because Network ATC enforces network symmetry.
   */
  @visibility(Lifecycle.Read)
  reportedProperties?: NetworkProfileReportedProperties;

  /**
   * Snapshot of the desired networking configuration captured from the deployment settings of the
   * cluster together with the cluster wide proxy settings.
   */
  @visibility(Lifecycle.Read)
  desiredSnapshot?: NetworkProfileDesiredSnapshot;
}

/**
 * Network Profile properties reported by the cluster. Every value in this section is cluster
 * uniform. Per node varying data such as NIC MAC and IP addresses, storage adapter IP addresses,
 * and node heartbeat lives on the edgeDevices resource and is intentionally omitted here.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model NetworkProfileReportedProperties {
  /**
   * Cluster identity, management IP and subnet, topology pattern, and live migration policy.
   */
  @visibility(Lifecycle.Read)
  cluster?: NetworkProfileClusterIdentity;

  /**
   * Network ATC intents applied identically on every node.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["name"])
  intents?: NetworkProfileIntent[];

  /**
   * Management network adapter name, VLAN, and MAC address per management adapter.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["nicName"])
  managementNetworks?: NetworkProfileManagementNetwork[];

  /**
   * Storage VLAN and RDMA technology per storage adapter.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["networkAdapterName"])
  storageNetworks?: NetworkProfileStorageNetwork[];

  /**
   * Whether the storage adapters between nodes are connected without a switch.
   */
  @visibility(Lifecycle.Read)
  storageConnectivitySwitchless?: boolean;

  /**
   * Whether automatic storage IP assignment is enabled across the cluster.
   */
  @visibility(Lifecycle.Read)
  enableStorageAutoIp?: boolean;

  /**
   * Cluster wide infrastructure networking: subnet mask, gateway, DNS servers and zones, DHCP
   * mode, and static IP pools.
   */
  @visibility(Lifecycle.Read)
  infrastructureNetwork?: NetworkProfileInfrastructureNetwork;

  /**
   * Fleet wide Arc gateway connectivity policy.
   */
  @visibility(Lifecycle.Read)
  arcGateway?: NetworkProfileArcGateway;
}

/**
 * Cluster identity values that are identical regardless of which node reports them.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model NetworkProfileClusterIdentity {
  /**
   * Cluster name.
   */
  clusterName?: string;

  /**
   * Cluster management IP address.
   */
  clusterIpAddress?: string;

  /**
   * Name of the Network ATC intent that carries the cluster IP.
   */
  clusterIpIntentName?: string;

  /**
   * Management subnet expressed in CIDR notation.
   */
  subnet?: string;

  /**
   * Cluster topology pattern, for example Standard or HyperConverged.
   */
  clusterPattern?: string;

  /**
   * Live migration policy configured at cluster scope.
   */
  liveMigrationPolicy?: NetworkProfileLiveMigrationPolicy;
}

/**
 * Live migration policy configured at cluster scope and applied uniformly to every node.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model NetworkProfileLiveMigrationPolicy {
  /**
   * Whether the network used for virtual machine live migration is selected automatically.
   */
  autoSelectMigrationNetwork?: boolean;

  /**
   * Whether the performance option used for virtual machine live migration is selected
   * automatically.
   */
  autoSelectVmMigrationPerformance?: boolean;

  /**
   * Maximum number of simultaneous virtual machine live migrations allowed on the cluster.
   */
  maxVmMigration?: int32;

  /**
   * Performance option used for virtual machine live migration, for example SMB or Compression.
   */
  vmMigrationPerformance?: string;

  /**
   * Maximum bandwidth available for SMB live migration traffic.
   */
  maxSmbMigrationBandwidth?: string;
}

/**
 * A Network ATC intent applied identically on every node of the cluster.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model NetworkProfileIntent {
  /**
   * Name of the network intent, for example Management_Compute or Storage.
   */
  name?: string;

  /**
   * Network traffic types carried by the intent.
   */
  trafficType?: NetworkProfileTrafficType[];

  /**
   * Names of the physical adapters bound to the intent.
   */
  memberAdapters?: string[];

  /**
   * Whether the intent carries management traffic.
   */
  isManagementType?: boolean;

  /**
   * Whether the intent carries compute traffic.
   */
  isComputeType?: boolean;

  /**
   * Whether the intent carries storage traffic.
   */
  isStorageType?: boolean;

  /**
   * Whether adapter property overrides apply to the intent.
   */
  overrideAdapterProperty?: boolean;

  /**
   * Adapter property overrides applied to the intent. Not set when the intent is not overridden.
   */
  adapterPropertyOverrides?: DeploymentSettingAdapterPropertyOverrides;

  /**
   * Whether QoS policy overrides apply to the intent.
   */
  overrideQosPolicy?: boolean;

  /**
   * QoS policy overrides applied to the intent. Not set when the intent is not overridden.
   */
  qosPolicyOverrides?: QosPolicyOverrides;

  /**
   * Whether virtual switch configuration overrides apply to the intent.
   */
  overrideVirtualSwitchConfiguration?: boolean;

  /**
   * Virtual switch configuration overrides applied to the intent. Not set when the intent is not
   * overridden.
   */
  virtualSwitchConfigurationOverrides?: DeploymentSettingVirtualSwitchConfigurationOverrides;
}

/**
 * Management network adapter details reported by the cluster.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model NetworkProfileManagementNetwork {
  /**
   * Name of the management network adapter.
   */
  nicName?: string;

  /**
   * ID specified for the management VLAN.
   */
  vlanId?: string;

  /**
   * MAC address of the management network adapter.
   */
  macAddress?: string;
}

/**
 * Storage network details reported by the cluster. Per adapter storage IP addresses differ per
 * node and live on the edgeDevices resource.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model NetworkProfileStorageNetwork {
  /**
   * Name of the storage network adapter bound to the storage network, for example SMB1.
   */
  networkAdapterName?: string;

  /**
   * ID specified for the VLAN storage network.
   */
  vlanId?: string;

  /**
   * RDMA technology used by the storage network. Expected values are 'iWARP', 'RoCEv2', 'RoCE'.
   */
  rdmaTechnology?: string;
}

/**
 * Cluster wide infrastructure networking reported by the cluster.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model NetworkProfileInfrastructureNetwork {
  /**
   * Subnet mask that matches the management IP address space.
   */
  subnetMask?: string;

  /**
   * ID specified for the management network VLAN.
   */
  vlanId?: string;

  /**
   * Default gateway used for the management IP address space.
   */
  gateway?: string;

  /**
   * Whether DHCP is used for hosts and cluster IPs instead of static IP pools.
   */
  useDhcp?: boolean;

  /**
   * IP addresses of the DNS servers configured for the cluster.
   */
  dnsServers?: string[];

  /**
   * Specifies how DNS servers are configured for the infrastructure network.
   */
  dnsServerConfig?: DnsServerConfig;

  /**
   * Names of the DNS zones configured for the cluster.
   */
  dnsZones?: string[];

  /**
   * Ranges of IP addresses from which addresses are allocated for nodes within the management
   * subnet.
   */
  @identifiers(#["startingAddress"])
  ipPools?: IpPools[];
}

/**
 * Arc gateway connectivity policy applied uniformly across the cluster.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model NetworkProfileArcGateway {
  /**
   * Azure resource ID of the Arc gateway.
   */
  gatewayResourceId?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.HybridCompute/gateways";
    }
  ]>;

  /**
   * Public endpoint URL of the Arc gateway.
   */
  gatewayEndpoint?: url;

  /**
   * Type of the Arc gateway, for example Public.
   */
  gatewayType?: string;

  /**
   * Features allowed through the Arc gateway. An asterisk indicates that all features are allowed.
   */
  allowedFeatures?: string[];
}

/**
 * Snapshot of the desired networking configuration used as the baseline for drift detection.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model NetworkProfileDesiredSnapshot {
  /**
   * Host network configuration captured from the deployment settings of the cluster.
   */
  hostNetwork?: DeploymentSettingHostNetwork;

  /**
   * Infrastructure network configuration captured from the deployment settings of the cluster.
   */
  infrastructureNetwork?: InfrastructureNetwork;

  /**
   * Proxy configuration desired on every node of the cluster.
   */
  proxy?: ProxyConfigurationDetail;

  /**
   * Time at which the desired configuration snapshot was captured.
   */
  capturedAt?: utcDateTime;
}

/**
 * Outcome of the last network profile reconciliation pass.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union NetworkProfileSyncStatus {
  string,

  /** The last reconciliation pass completed successfully. */
  Succeeded: "Succeeded",

  /** The last reconciliation pass failed. */
  Failed: "Failed",

  /** The last reconciliation pass refreshed only part of the snapshot. */
  Partial: "Partial",
}

/**
 * Network traffic type carried by a Network ATC intent.
 */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union NetworkProfileTrafficType {
  string,

  /** The intent carries management traffic. */
  Management: "Management",

  /** The intent carries compute traffic. */
  Compute: "Compute",

  /** The intent carries storage traffic. */
  Storage: "Storage",
}

////////////////////////////////////////////////////////////////
//////// Capacity Settings Models ////////////
////////////////////////////////////////////////////////////////

/**
 * Properties of the Capacity Settings singleton child resource. Capacity Settings
 * is hydrated by the service during cluster deployment and surfaces the applied
 * capacity policy plus the latest reported capacity snapshot collated from cluster
 * services and edge machines.
 */
@added(Versions.v2027_01_01)
model CapacitySettingProperties {
  /**
   * Placement settings currently applied to capacity calculations. Service-hydrated
   * during cluster deployment and updatable through PATCH for Day N edits.
   */
  appliedPolicy?: AppliedCapacityPolicy;

  /**
   * The latest aggregate capacity snapshot reported by the cluster, with effective
   * availability already adjusted by the applied policy. Read-only.
   */
  @visibility(Lifecycle.Read)
  reportedCapacity?: ReportedCapacitySnapshot;

  /**
   * Provisioning state of the Capacity Settings resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Last time the top-level Capacity Settings projection was refreshed by the service.
   */
  @visibility(Lifecycle.Read)
  lastUpdated?: utcDateTime;
}

/**
 * Day Zero capacity placement policy supplied via Deployment Settings. Mirrors the
 * patchable shape of AppliedCapacityPolicy so the values can be plumbed into the
 * Capacity Settings singleton at cluster creation time.
 */
@added(Versions.v2027_01_01)
model DeploymentCapacityPolicy {
  /**
   * Cluster-wide CPU overcommit ratio used to calculate effective vCPU capacity.
   */
  @minValue(1.0)
  cpuOvercommitRatio?: float32;

  /**
   * Cluster-wide system reservation ratio that holds back a fraction of effective
   * capacity for platform and system overhead. Default: 0.05.
   */
  @minValue(0.05)
  systemReservationRatio?: float32;

  /**
   * Number of failure domains to reserve for n+1/n+2 style placement planning.
   */
  @minValue(0)
  failureDomainReservationCount?: int32;

  /**
   * Explicit node names held back from placement for upgrade or maintenance.
   */
  reservedNodes?: string[];
}

/**
 * Cluster-wide placement policy used by capacity calculations. Day Zero values are
 * hydrated from Deployment Settings; missing values are filled in with service defaults.
 * Day N updates use PATCH on the Capacity Settings singleton.
 */
@added(Versions.v2027_01_01)
model AppliedCapacityPolicy {
  /**
   * Cluster-wide CPU overcommit ratio used to calculate effective vCPU capacity. Default: 1.0.
   */
  @minValue(1.0)
  cpuOvercommitRatio?: float32;

  /**
   * Cluster-wide system reservation ratio that holds back a fraction of effective
   * capacity for platform and system overhead. Default: 0.05.
   */
  @minValue(0.05)
  systemReservationRatio?: float32;

  /**
   * Number of failure domains to reserve for n+1/n+2 style placement planning. Default: 0.
   */
  @minValue(0)
  failureDomainReservationCount?: int32;

  /**
   * Explicit node names or machine references held back from placement for upgrade or
   * maintenance. Empty by default.
   */
  reservedNodes?: string[];
}

/**
 * Aggregate, placement-oriented capacity snapshot reported by the cluster. All
 * properties are read-only and reflect the latest service-collated view.
 */
@added(Versions.v2027_01_01)
model ReportedCapacitySnapshot {
  /**
   * Last time the aggregate snapshot was updated.
   */
  @visibility(Lifecycle.Read)
  lastUpdated?: utcDateTime;

  /**
   * Storage capacity aggregated from eligible user Cluster Volume resources.
   * Infrastructure volumes are excluded.
   */
  @visibility(Lifecycle.Read)
  storage?: CapacityStorageSnapshot;

  /**
   * CPU capacity summary including P-core, L-core, policy-adjusted vCPU, and consumption.
   */
  @visibility(Lifecycle.Read)
  cpu?: CapacityCpuSnapshot;

  /**
   * Memory capacity summary including supply, allocation, and policy reservation.
   */
  @visibility(Lifecycle.Read)
  memory?: CapacityMemorySnapshot;

  /**
   * GPU capacity summary including device, mode, partition, and assignment data.
   */
  @visibility(Lifecycle.Read)
  gpu?: CapacityGpuSnapshot;

  /**
   * Workload networking capacity summary covering workload logical networks and
   * static IP address pools. Infrastructure logical networks are excluded.
   */
  @visibility(Lifecycle.Read)
  networking?: CapacityNetworkingSnapshot;

  /**
   * Per-machine capacity breakdown for cluster nodes. Upper-layer placement systems
   * should use this list, with workload-specific constraints, to evaluate VM fit.
   */
  @visibility(Lifecycle.Read)
  @Azure.ResourceManager.identifiers(#["machineName"])
  machines?: CapacityMachineSnapshot[];

  /**
   * Placement-relevant workload allocation records collated from EdgeMachine
   * workload inventory across the cluster.
   */
  @visibility(Lifecycle.Read)
  @Azure.ResourceManager.identifiers(#["workloadId"])
  workloads?: CapacityWorkloadConsumption[];
}

/**
 * Cluster-wide storage capacity aggregate derived from eligible user volumes
 * projected by the Cluster Volume resource.
 */
@added(Versions.v2027_01_01)
model CapacityStorageSnapshot {
  /**
   * Sum of reportedProperties.sizeInBytes across user volumes.
   */
  @visibility(Lifecycle.Read)
  totalBytes?: int64;

  /**
   * Sum of sizeInBytes minus sizeRemainingInBytes across user volumes.
   */
  @visibility(Lifecycle.Read)
  consumedBytes?: int64;

  /**
   * Sum of reportedProperties.sizeRemainingInBytes across user volumes.
   */
  @visibility(Lifecycle.Read)
  effectiveAvailableBytes?: int64;

  /**
   * Capacity details for volumes reported by the cluster.
   */
  @visibility(Lifecycle.Read)
  @Azure.ResourceManager.identifiers(#["id"])
  volumes?: CapacityVolumeSnapshot[];

  /**
   * Last storage update time.
   */
  @visibility(Lifecycle.Read)
  lastUpdated?: utcDateTime;
}

/**
 * Capacity details for a volume reported by the cluster.
 */
@added(Versions.v2027_01_01)
model CapacityVolumeSnapshot {
  /**
   * Unique identifier of the volume.
   */
  @visibility(Lifecycle.Read)
  id?: string;

  /**
   * Path of the volume.
   */
  @visibility(Lifecycle.Read)
  path?: string;

  /**
   * Total size of the volume in bytes, represented as a decimal string.
   */
  @visibility(Lifecycle.Read)
  sizeInBytes?: string;

  /**
   * Remaining size of the volume in bytes, represented as a decimal string.
   */
  @visibility(Lifecycle.Read)
  sizeRemainingInBytes?: string;

  /**
   * Consumed size of the volume in bytes, represented as a decimal string.
   */
  @visibility(Lifecycle.Read)
  sizeConsumedInBytes?: string;
}

/**
 * Cluster-wide CPU capacity summary. Useful for fleet reporting and coarse filtering;
 * not a single-workload fit signal. Final placement must evaluate machines[] with
 * workload-specific constraints.
 */
@added(Versions.v2027_01_01)
model CapacityCpuSnapshot {
  /**
   * Physical CPU core count (P-core count) aggregated across cluster machines.
   */
  @visibility(Lifecycle.Read)
  physicalCoreCount?: int32;

  /**
   * Logical CPU core count (L-core count) aggregated across cluster machines.
   */
  @visibility(Lifecycle.Read)
  logicalCoreCount?: int32;

  /**
   * Processor package count aggregated across cluster machines.
   */
  @visibility(Lifecycle.Read)
  processorCount?: int32;

  /**
   * CPU socket count aggregated across cluster machines.
   */
  @visibility(Lifecycle.Read)
  socketCount?: int32;

  /**
   * Effective cluster policy value mirrored from appliedPolicy.cpuOvercommitRatio.
   */
  @visibility(Lifecycle.Read)
  cpuOvercommitRatio?: float32;

  /**
   * Total cluster vCPU supply after applying cpuOvercommitRatio, before allocation
   * and reservation. For v1 this is calculated from logicalCoreCount * cpuOvercommitRatio.
   */
  @visibility(Lifecycle.Read)
  totalEffectiveVirtualCpuCapacity?: int32;

  /**
   * vCPU already allocated to workloads. This is not runtime CPU utilization.
   */
  @visibility(Lifecycle.Read)
  workloadAllocatedVirtualCpu?: int32;

  /**
   * vCPU withheld by reserved nodes, failure-domain reservation policy, upgrade, or
   * maintenance policy.
   */
  @visibility(Lifecycle.Read)
  policyReservedVirtualCpu?: int32;

  /**
   * vCPU reserved at the machine level for the host OS and Azure Local platform
   * services before workload allocation and policy reservation.
   */
  @visibility(Lifecycle.Read)
  systemReservedVirtualCpu?: int64;

  /**
   * Total remaining vCPU across nodes, derived from node-level availability after
   * machine-level system reserve, workload allocation, and policy reservation. This
   * is a summed value and must not be treated as the largest VM that can fit.
   */
  @visibility(Lifecycle.Read)
  aggregateAvailableVirtualCpu?: int32;

  /**
   * Last CPU inventory or consumption update.
   */
  @visibility(Lifecycle.Read)
  lastUpdated?: utcDateTime;
}

/**
 * Cluster-wide memory capacity summary. Useful for reporting and coarse filtering;
 * not a single-workload fit guarantee.
 */
@added(Versions.v2027_01_01)
model CapacityMemorySnapshot {
  /**
   * Total memory across cluster machines, in bytes.
   */
  @visibility(Lifecycle.Read)
  totalBytes?: int64;

  /**
   * Memory allocated to workloads across the cluster. This is not runtime memory pressure.
   */
  @visibility(Lifecycle.Read)
  workloadAllocatedBytes?: int64;

  /**
   * Memory withheld for host OS, Azure Local platform services, reserved nodes,
   * failure-domain reservation policy, upgrade, or maintenance policy.
   */
  @visibility(Lifecycle.Read)
  policyReservedBytes?: int64;

  /**
   * Memory reserved at the machine level for the host OS and Azure Local platform
   * services before workload allocation as well as policy reservation, in bytes.
   */
  @visibility(Lifecycle.Read)
  systemReservedBytes?: int64;

  /**
   * Total remaining memory across nodes after workload allocation and
   * policy/platform reservation. Summed value; not a per-node fit guarantee.
   */
  @visibility(Lifecycle.Read)
  aggregateAvailableBytes?: int64;

  /**
   * Last memory update time.
   */
  @visibility(Lifecycle.Read)
  lastUpdated?: utcDateTime;
}

/**
 * Cluster-wide GPU capacity summary. Per-GPU details remain available through the
 * EdgeMachineGpu resource tree.
 */
@added(Versions.v2027_01_01)
model CapacityGpuSnapshot {
  /**
   * Total GPU resources discovered across edge machines.
   */
  @visibility(Lifecycle.Read)
  totalGpuCount?: int32;

  /**
   * Count of GPUs where properties.assignable is true.
   */
  @visibility(Lifecycle.Read)
  assignableGpuCount?: int32;

  /**
   * Count of GPUs assigned in DDA mode or otherwise consumed by workloads.
   */
  @visibility(Lifecycle.Read)
  consumedGpuCount?: int32;

  /**
   * Sum of GPU-P partitionDetails.totalPartitions across GPUs in partitioned mode.
   */
  @visibility(Lifecycle.Read)
  totalPartitionCount?: int32;

  /**
   * Sum of GPU-P partitionDetails.assignedPartitions across GPUs in partitioned mode.
   */
  @visibility(Lifecycle.Read)
  consumedPartitionCount?: int32;

  /**
   * GPU-P partitions available for placement after assignments and reservation policy.
   */
  @visibility(Lifecycle.Read)
  effectiveAvailablePartitionCount?: int32;

  /**
   * GPU capacity grouped by type, mode, and partition size.
   */
  @visibility(Lifecycle.Read)
  @Azure.ResourceManager.identifiers(#["type", "mode", "partitionSizeInMB"])
  groups?: CapacityGpuGroup[];

  /**
   * Last GPU inventory update time.
   */
  @visibility(Lifecycle.Read)
  lastUpdated?: utcDateTime;
}

/**
 * GPU capacity for devices grouped by type, mode, and partition size.
 */
@added(Versions.v2027_01_01)
model CapacityGpuGroup {
  /**
   * GPU type represented by the group.
   */
  @visibility(Lifecycle.Read)
  type?: string;

  /**
   * GPU assignment mode represented by the group.
   */
  @visibility(Lifecycle.Read)
  mode?: string;

  /**
   * Partition size in megabytes, represented as a decimal string.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Property name matches the capacity response wire format."
  @visibility(Lifecycle.Read)
  partitionSizeInMB?: string;

  /**
   * Total number of assignable GPUs, represented as a decimal string.
   */
  @visibility(Lifecycle.Read)
  totalAssignableGpuCount?: string;

  /**
   * Number of assignable GPUs reserved by policy, represented as a decimal string.
   */
  @visibility(Lifecycle.Read)
  reservedAssignableGpuCount?: string;

  /**
   * Number of assignable GPUs consumed by workloads, represented as a decimal string.
   */
  @visibility(Lifecycle.Read)
  consumedAssignableGpuCount?: string;

  /**
   * Total number of partitionable GPUs, represented as a decimal string.
   */
  @visibility(Lifecycle.Read)
  totalPartitionableGpuCount?: string;

  /**
   * Number of partitionable GPUs reserved by policy, represented as a decimal string.
   */
  @visibility(Lifecycle.Read)
  reservedPartitionableGpuCount?: string;

  /**
   * Number of partitionable GPUs consumed by workloads, represented as a decimal string.
   */
  @visibility(Lifecycle.Read)
  consumedPartitionableGpuCount?: string;
}

/**
 * Cluster-wide workload networking capacity summary. Represents workload logical
 * networks and the static IP address pools VMs can attach to. Infrastructure logical
 * networks are excluded.
 */
@added(Versions.v2027_01_01)
model CapacityNetworkingSnapshot {
  /**
   * Count of workload logical networks known to the cluster. Infrastructure logical
   * networks are excluded.
   */
  @visibility(Lifecycle.Read)
  totalLogicalNetworkCount?: int32;

  /**
   * Count of workload logical networks that can accept new VM network interfaces.
   * For static IP networks, this requires at least one available static IP address.
   */
  @visibility(Lifecycle.Read)
  availableLogicalNetworkCount?: int32;

  /**
   * Count of workload logical networks using static IP address pools.
   */
  @visibility(Lifecycle.Read)
  staticLogicalNetworkCount?: int32;

  /**
   * Count of workload logical networks using DHCP address assignment. DHCP IP pool
   * capacity is not calculated in v1.
   */
  @visibility(Lifecycle.Read)
  dhcpLogicalNetworkCount?: int32;

  /**
   * Total allocatable static IP addresses across workload logical network IP pools.
   */
  @visibility(Lifecycle.Read)
  totalStaticIpAddressCount?: int32;

  /**
   * Static IP addresses already assigned or reserved for VM network interfaces across
   * workload logical networks.
   */
  @visibility(Lifecycle.Read)
  allocatedStaticIpAddressCount?: int32;

  /**
   * Remaining allocatable static IP addresses across workload logical networks after
   * assignments and reservations.
   */
  @visibility(Lifecycle.Read)
  effectiveAvailableStaticIpAddressCount?: int32;

  /**
   * Last logical network or IP pool capacity update time.
   */
  @visibility(Lifecycle.Read)
  lastUpdated?: utcDateTime;
}

/**
 * Per-machine capacity breakdown. Includes identifiers, node state, connectivity, and
 * the CPU, memory, and GPU facts upper-layer placement systems need for fit-aware
 * decisions.
 */
@added(Versions.v2027_01_01)
model CapacityMachineSnapshot {
  /**
   * Cluster node name as reported by Arc (properties.displayName).
   */
  @visibility(Lifecycle.Read)
  machineName?: string;

  /**
   * ARM resource ID of the corresponding EdgeMachine resource when available.
   */
  @visibility(Lifecycle.Read)
  edgeMachineResourceId?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.AzureStackHCI/edgeMachines";
    }
  ]>;

  /**
   * ARM resource ID of the corresponding Arc for Server machine resource when available.
   */
  @visibility(Lifecycle.Read)
  arcMachineResourceId?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.HybridCompute/machines";
    }
  ]>;

  /**
   * Cluster-perspective state of the machine, such as whether it is active, reserved,
   * draining, or excluded from placement.
   */
  @visibility(Lifecycle.Read)
  machineState?: CapacityMachineState;

  /**
   * Connectivity status reported by Arc for the underlying machine.
   */
  @visibility(Lifecycle.Read)
  connectivityStatus?: CapacityMachineConnectivityStatus;

  /**
   * Node-local CPU capacity breakdown.
   */
  @visibility(Lifecycle.Read)
  cpu?: MachineCpuCapacity;

  /**
   * Node-local memory capacity breakdown.
   */
  @visibility(Lifecycle.Read)
  memory?: MachineMemoryCapacity;

  /**
   * Node-local GPU capacity breakdown.
   */
  @visibility(Lifecycle.Read)
  gpu?: MachineGpuCapacity;
}

/**
 * Cluster-perspective state of a machine for capacity and placement.
 */
@added(Versions.v2027_01_01)
union CapacityMachineState {
  string,

  /** The machine is an active placement target. */
  Active: "Active",

  /** The machine is explicitly reserved (for example, listed in appliedPolicy.reservedNodes). */
  Reserved: "Reserved",

  /** The machine is being drained for maintenance or upgrade. */
  Draining: "Draining",

  /** The machine is in maintenance and not a placement target. */
  Maintenance: "Maintenance",

  /** The machine is excluded from placement for another reason. */
  Excluded: "Excluded",

  /** The machine is in an unknown state. */
  Unknown: "Unknown",
}

/**
 * Connectivity status reported by Arc for a cluster machine.
 */
@added(Versions.v2027_01_01)
union CapacityMachineConnectivityStatus {
  string,

  /** The machine is connected to Arc. */
  Connected: "Connected",

  /** The machine is disconnected from Arc. */
  Disconnected: "Disconnected",

  /** The machine has expired Arc credentials. */
  Expired: "Expired",

  /** The connectivity status is unknown. */
  Unknown: "Unknown",
}

/**
 * Node-local CPU capacity values used for fit-aware placement. CPU overcommit
 * remains a cluster-level policy and is not exposed per machine; effective vCPU
 * values here already reflect that policy.
 */
@added(Versions.v2027_01_01)
model MachineCpuCapacity {
  /**
   * Physical CPU core count on the machine.
   */
  @visibility(Lifecycle.Read)
  physicalCoreCount?: int32;

  /**
   * Logical CPU core count on the machine.
   */
  @visibility(Lifecycle.Read)
  logicalCoreCount?: int32;

  /**
   * Processor package count on the machine.
   */
  @visibility(Lifecycle.Read)
  processorCount?: int32;

  /**
   * CPU socket count on the machine.
   */
  @visibility(Lifecycle.Read)
  socketCount?: int32;

  /**
   * Node-local vCPU supply after applying the cluster-level CPU overcommit policy.
   */
  @visibility(Lifecycle.Read)
  effectiveVirtualCpuCapacity?: int32;

  /**
   * Service-computed vCPU-equivalent host and platform reserve on this machine. The
   * initial implementation may compute this as a percentage of the machine's effective
   * vCPU capacity; later implementations can replace the rule with CPU model-aware
   * calculation while preserving this field.
   */
  @visibility(Lifecycle.Read)
  systemReservedVirtualCpu?: int32;

  /**
   * vCPU already allocated to workloads on this machine.
   */
  @visibility(Lifecycle.Read)
  workloadAllocatedVirtualCpu?: int32;

  /**
   * vCPU withheld from this machine because the node or its failure domain is reserved.
   */
  @visibility(Lifecycle.Read)
  policyReservedVirtualCpu?: int32;

  /**
   * Node-local vCPU available for placement after system reserve, workload allocation,
   * and policy reservation. Upper-layer systems should use this value with memory and
   * other constraints to evaluate VM fit.
   */
  @visibility(Lifecycle.Read)
  availableVirtualCpu?: int32;
}

/**
 * Node-local memory capacity values used for fit-aware placement.
 */
@added(Versions.v2027_01_01)
model MachineMemoryCapacity {
  /**
   * Total memory on the machine, in bytes.
   */
  @visibility(Lifecycle.Read)
  totalBytes?: int64;

  /**
   * Memory withheld for host OS and Azure Local platform services on this machine.
   */
  @visibility(Lifecycle.Read)
  systemReservedBytes?: int64;

  /**
   * Memory allocated to workloads on this machine.
   */
  @visibility(Lifecycle.Read)
  workloadAllocatedBytes?: int64;

  /**
   * Memory withheld from this machine because the node or its failure domain is reserved.
   */
  @visibility(Lifecycle.Read)
  policyReservedBytes?: int64;

  /**
   * Node-local memory available for placement after system reserve, workload allocation,
   * and policy reservation.
   */
  @visibility(Lifecycle.Read)
  availableBytes?: int64;
}

/**
 * Node-local GPU capacity values used for placement. Per-GPU details remain available
 * through the EdgeMachineGpu resource tree under each machine.
 */
@added(Versions.v2027_01_01)
model MachineGpuCapacity {
  /**
   * Total GPUs on this machine.
   */
  @visibility(Lifecycle.Read)
  totalGpuCount?: int32;

  /**
   * Count of GPUs on this machine where properties.assignable is true.
   */
  @visibility(Lifecycle.Read)
  assignableGpuCount?: int32;

  /**
   * Count of GPUs on this machine assigned in DDA mode or otherwise consumed by workloads.
   */
  @visibility(Lifecycle.Read)
  consumedGpuCount?: int32;

  /**
   * Sum of GPU-P partitionDetails.totalPartitions across GPUs on this machine in
   * partitioned mode.
   */
  @visibility(Lifecycle.Read)
  totalPartitionCount?: int32;

  /**
   * Sum of GPU-P partitionDetails.assignedPartitions across GPUs on this machine in
   * partitioned mode.
   */
  @visibility(Lifecycle.Read)
  consumedPartitionCount?: int32;

  /**
   * GPU-P partitions available for placement on this machine after assignments and
   * reservation policy.
   */
  @visibility(Lifecycle.Read)
  effectiveAvailablePartitionCount?: int32;

  /**
   * GPU capacity on this machine grouped by type, mode, and partition size.
   */
  @visibility(Lifecycle.Read)
  @Azure.ResourceManager.identifiers(#["type", "mode", "partitionSizeInMB"])
  groups?: CapacityGpuGroup[];
}

/**
 * Placement-relevant workload allocation record, collated from EdgeMachine workload
 * inventory reported by the device management extension. For v1 this is intentionally
 * VM-shaped and does not distinguish between standalone Hyper-V VMs, Azure-created VMs,
 * or VMs that back AKS nodes.
 */
@added(Versions.v2027_01_01)
model CapacityWorkloadConsumption {
  /**
   * Stable device-reported workload identifier, such as the Hyper-V VM ID when available.
   */
  @visibility(Lifecycle.Read)
  workloadId?: string;

  /**
   * Hyper-V VM name reported by the node.
   */
  @visibility(Lifecycle.Read)
  workloadName?: string;

  /**
   * Optional ARM resource ID when the service can map the local VM to an ARM resource.
   */
  @visibility(Lifecycle.Read)
  resourceId?: Azure.Core.armResourceIdentifier;

  /**
   * Workload type. For v1 this should be VirtualMachine.
   */
  @visibility(Lifecycle.Read)
  workloadType?: string;

  /**
   * Cluster node name that currently hosts the workload.
   */
  @visibility(Lifecycle.Read)
  machineName?: string;

  /**
   * Hyper-V VM state reported by the node.
   */
  @visibility(Lifecycle.Read)
  workloadState?: string;

  /**
   * Configured virtual processor count from Hyper-V used for vCPU allocation accounting.
   */
  @visibility(Lifecycle.Read)
  virtualCpu?: int32;

  /**
   * Maximum memory the VM can consume, in bytes, used for memory allocation accounting.
   * For a dynamic memory VM this is the Hyper-V maximum memory value; for a fixed
   * memory VM this is the configured startup memory.
   */
  @visibility(Lifecycle.Read)
  memoryBytes?: int64;
}

/**
 * Patch shape for Day N edits to Capacity Settings. Only appliedPolicy fields are
 * updatable; reportedCapacity, provisioningState, and lastUpdated remain service-owned.
 */
@added(Versions.v2027_01_01)
model CapacitySettingPatch {
  /**
   * The patchable properties of the Capacity Settings resource.
   */
  properties?: CapacitySettingPatchProperties;
}

/**
 * Patchable properties of the Capacity Settings resource for Day N edits.
 */
@added(Versions.v2027_01_01)
model CapacitySettingPatchProperties {
  /**
   * Updated placement policy to apply to capacity calculations.
   */
  appliedPolicy?: AppliedCapacityPolicy;
}

/** A page of provision OS job resources. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model ProvisionOsJobListResult is Azure.Core.Page<ProvisionOsJobs>;

/** Type of operation performed by provision OS jobs. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ProvisionOsJobOperationType {
  string,

  /** Update the operating system. */
  Update: "Update",

  /** Reset the operating system. */
  Reset: "Reset",

  /** Provision the operating system. */
  Provision: "Provision",
}

/** Final status of a provision OS job. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union ProvisionOsJobStatus {
  string,

  /** The job completed successfully. */
  Completed: "Completed",

  /** The job failed. */
  Failed: "Failed",
}

/** Target operating system type of the provision OS job. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
union TargetOsType {
  string,

  /** AzureLinux OS. */
  AzureLinux: "AzureLinux",

  /** HCI OS. */
  HCI: "HCI",

  /** Azure Linux restricted operating environment OS. */
  AzureLinuxROE: "AzureLinuxROE",
}

/** Properties of the provision OS jobs resource. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
model EdgeMachineProvisionOsJobProperties {
  /** The UTC date and time at which the job started. */
  startedAt?: utcDateTime;

  /** The UTC date and time at which the job completed. */
  completedAt?: utcDateTime;

  /** Type of operation performed by the job. */
  operationType?: ProvisionOsJobOperationType;

  /** Status of the job. */
  status?: ProvisionOsJobStatus;

  /** Target operating system type of the job. */
  targetOsType?: TargetOsType;

  /** Provisioning state of the latest Azure Resource Manager operation on the resource. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /** Job details included in GET and list responses. */
  jobProperties?: ProvisionOsJobProperties;
}
