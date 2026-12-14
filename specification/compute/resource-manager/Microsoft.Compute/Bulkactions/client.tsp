import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;

namespace Microsoft.Compute;

@@clientName(Microsoft.Compute, "ComputeBulkActionsMgmtClient", "python");
@@clientName(NetworkApiVersion.`2020-11-01`, "ENUM2020_11_01", "python");
@@clientName(NetworkApiVersion.`2022-11-01`, "ENUM2022_11_01", "python");

@@clientName(
  VirtualMachineBulkOperations.bulkDeallocate,
  "BulkDeallocateOperation",
  "!autorest"
);
@@clientName(
  VirtualMachineBulkOperations.bulkHibernate,
  "BulkHibernateOperation",
  "!autorest"
);
@@clientName(
  VirtualMachineBulkOperations.bulkStart,
  "BulkStartOperation",
  "!autorest"
);
@@clientName(
  VirtualMachineBulkOperations.bulkGetOperationsStatus,
  "BulkGetOperationsStatus",
  "!autorest"
);
@@clientName(
  VirtualMachineBulkOperations.bulkCancel,
  "BulkCancelOperations",
  "!autorest"
);
@@clientName(
  VirtualMachineBulkOperations.bulkCreate,
  "BulkCreateOperation",
  "!autorest"
);
@@clientName(
  VirtualMachineBulkOperations.bulkDelete,
  "BulkDeleteOperation",
  "!autorest"
);
@@clientName(
  VirtualMachineBulkOperations.bulkReimage,
  "BulkReimageOperation",
  "!autorest"
);
@@clientName(
  VirtualMachineBulkOperations.bulkVdiFlexCreate,
  "BulkVdiFlexCreateOperation",
  "!autorest"
);

// Disambiguate LaunchBulkInstancesOperation's custom InnerError from the standard
// Azure.Core.Foundations.InnerError that the recurring bulk action error models pull in
// (via Azure.Core.Foundations.Error). Flattening-language SDKs (C#/Java/Python) require unique
// client names; the standard type keeps "InnerError", BA's custom one is renamed.
@@clientName(Microsoft.Compute.InnerError, "BulkInstancesInnerError", "csharp");
@@clientName(Microsoft.Compute.InnerError, "BulkInstancesInnerError", "java");
@@clientName(
  Microsoft.Compute.InnerError,
  "BulkInstancesInnerError",
  "python,go,javascript"
);

@@clientName(CancelOperationsResponse, "CancelBulkOperationsResult", "csharp");
@@clientName(
  CapacityRecommendationParameters,
  "BulkActionCapacityRecommendationSettings",
  "csharp"
);
@@clientName(DeadlineType, "BulkActionDeadlineKind", "csharp");
@@clientName(
  DeallocateResourceOperationResponse,
  "DeallocateResourceOperationResult",
  "csharp"
);
@@clientName(
  DeallocateResourceOperationResponse.type,
  "ResourceTypeName",
  "csharp"
);
@@clientName(
  ExecutionParameters,
  "BulkActionExecutionParameterDetail",
  "csharp"
);
@@clientName(
  GetOperationStatusResponse,
  "GetBulkOperationStatusResult",
  "csharp"
);
@@clientName(
  HibernateResourceOperationResponse,
  "HibernateResourceOperationResult",
  "csharp"
);
@@clientName(
  HibernateResourceOperationResponse.type,
  "ResourceTypeName",
  "csharp"
);
@@clientName(OperationState, "BulkActionOperationState", "csharp");

@@clientName(ResourceOperation, "ComputeBulkOperationResult", "csharp");
@@clientName(Resources, "UserRequestResources", "csharp");
@@clientName(RetryPolicy, "BulkOperationRetryPolicy", "csharp");
@@clientName(
  StartResourceOperationResponse,
  "StartResourceOperationResult",
  "csharp"
);
@@clientName(StartResourceOperationResponse.type, "ResourceTypeName", "csharp");
@@clientName(ExecuteDeleteRequest.forceDeletion, "IsForceDeletion", "csharp");
@@clientName(
  OperationErrorDetails.timeStamp,
  "errorDetailsTimestamp",
  "csharp,javascript,java,python"
);

@@clientName(
  DeleteResourceOperationResponse,
  "DeleteResourceOperationResult",
  "csharp"
);
@@clientName(
  DeleteResourceOperationResponse.type,
  "ResourceTypeName",
  "csharp"
);
@@clientName(
  CreateResourceOperationResponse,
  "CreateResourceOperationResult",
  "csharp"
);
@@clientName(
  CreateResourceOperationResponse.type,
  "ResourceTypeName",
  "csharp"
);
@@clientName(ExecuteHibernateRequest, "ExecuteHibernateContent", "!autorest");
@@clientName(ExecuteCreateRequest, "ExecuteCreateContent", "!autorest");
@@clientName(ExecuteDeallocateRequest, "ExecuteDeallocateContent", "!autorest");
@@clientName(ExecuteDeleteRequest, "ExecuteDeleteContent", "!autorest");
@@clientName(ExecuteStartRequest, "ExecuteStartContent", "!autorest");
@@clientName(
  GetOperationStatusRequest,
  "GetOperationStatusContent",
  "!autorest"
);
@@clientName(CancelOperationsRequest, "CancelOperationsContent", "!autorest");
@@clientName(
  ManagedDiskParameters,
  "ManagedDiskParametersContent",
  "!autorest"
);
@@clientName(
  DiskEncryptionSetParameters,
  "DiskEncryptionSetParametersContent",
  "!autorest"
);

@@clientName(
  UserInitiatedRedeploy.automaticallyApprove,
  "UserInitiatedRedeployAutomaticallyApprove",
  "!autorest"
);
@@clientName(
  UserInitiatedReboot.automaticallyApprove,
  "UserInitiatedRebootAutomaticallyApprove",
  "!autorest"
);
@@clientName(
  AllInstancesDown.automaticallyApprove,
  "AllInstancesDownAutomaticallyApprove",
  "!autorest"
);
@@clientName(
  ExecuteVdiCreateRequest,
  "BulkActionsExecuteVdiCreateRequestContent",
  "csharp"
);
@@clientName(
  ExecuteReimageRequest,
  "BulkActionsExecuteReimageRequestContent",
  "csharp"
);
@@clientName(
  ReimageResourceOperationResponse,
  "BulkActionsReimageResourceOperationResponseResult",
  "csharp"
);
@@clientName(
  ReimageResourceOperationResponse.type,
  "ResourceTypeName",
  "csharp"
);
@@clientName(
  VirtualMachineReimageParameters,
  "BulkActionsVirtualMachineReimageParametersContent",
  "csharp"
);
@@clientName(
  OSProfileProvisioningData,
  "BulkActionsOsProfileProvisioningContent",
  "csharp"
);

// =====================================================================
// .NET naming convention fixes (C# only)
// =====================================================================
@@clientName(
  BulkCreateCustomResource,
  "BulkCreateCustomResolvedItem",
  "csharp"
);
@@clientName(
  CapacityRecommendationParameters.availabilityZones,
  "isAvailabilityZoneEnabled",
  "csharp"
);
@@clientName(
  CapacityRecommendationDetails.availabilityZones,
  "isSplitByAvailabilityZone",
  "csharp"
);
@@clientName(
  CapacityRecommendationDetails.recommendationRequestedAtUtc,
  "recommendationRequestedAt",
  "csharp"
);
@@clientName(
  ExecutionParameters.capacityRecommendationParameters,
  "capacityRecommendationSettings",
  "csharp"
);
// Expand "Op" abbreviation to "Operation".
@@clientName(ResourceOperationDetails.opType, "operationKind", "csharp");
@@clientName(FallbackOperationInfo.lastOpType, "lastOperationKind", "csharp");
// Drop redundant type-name prefix; align with FallbackOperationInfo.error.
@@clientName(
  ResourceOperationDetails.resourceOperationError,
  "error",
  "csharp"
);
// Correct .NET casing for TimeZone.
@@clientName(ResourceOperationDetails.timezone, "timeZone", "csharp");

// C# only: expose subscriptionId as Guid? (UUID) while keeping the spec/OpenAPI type as string to avoid ARM GuidUsage lint.
@@alternateType(
  ResourceOperationDetails.subscriptionId,
  Azure.Core.uuid,
  "csharp"
);
@@alternateType(SubResource.id, Azure.Core.armResourceIdentifier, "csharp");
@@alternateType(
  ApiEntityReference.id,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  EncryptionIdentity.userAssignedIdentityResourceId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(VirtualHardDisk.uri, url, "csharp");
@@alternateType(WinRMListener.certificateUrl, url, "csharp");

/** C#-only bridge for OS disk creation options. Data disks still use DiskCreateOptionTypes. */
union OsDiskCreateOptionReference {
  string,
  /** Create the disk from an image. */
  FromImage: "FromImage",
  /** Create an empty disk. */
  Empty: "Empty",
  /** Attach an existing disk. */
  Attach: "Attach",
  /** Copy an existing disk. */
  Copy: "Copy",
  /** Restore a disk from a restore point. */
  Restore: "Restore",
}

@@alternateType(
  OsDiskCreateOptionReference,
  {
    identity: "Azure.ResourceManager.Compute.Models.DiskCreateOptionType",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(OSDisk.createOption, OsDiskCreateOptionReference, "csharp");

@@alternateType(
  CapacityRecommendationParameters.desiredLocations,
  Azure.Core.azureLocation[],
  "csharp"
);
@@alternateType(
  CapacityRecommendationDetails.desiredLocations,
  Azure.Core.azureLocation[],
  "csharp"
);
@@alternateType(
  CapacityRecommendationPlacementScore.region,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  BulkVMConfiguration.identity,
  Azure.ResourceManager.Foundations.ManagedServiceIdentity,
  "csharp"
);
@@alternateType(
  BulkCreateCustomOverrideBase.identity,
  Azure.ResourceManager.Foundations.ManagedServiceIdentity,
  "csharp"
);
// Keep storage and disk models local to preserve extensible caching values.
// SDK typing exception pending review: Compute's PackageReferenceId remains string.
@@alternateType(
  VMGalleryApplication,
  {
    identity: "Azure.ResourceManager.Compute.Models.VirtualMachineGalleryApplication",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  BootDiagnostics,
  {
    identity: "Azure.ResourceManager.Compute.Models.BootDiagnostics",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  DiskEncryptionSettings,
  {
    identity: "Azure.ResourceManager.Compute.Models.DiskEncryptionSettings",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
// SDK typing exception pending review: Compute's HostEndpointSettings.InVmAccessControlProfileReferenceId remains string.
@@alternateType(
  ProxyAgentSettings,
  {
    identity: "Azure.ResourceManager.Compute.Models.ProxyAgentSettings",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  EventGridAndResourceGraph,
  {
    identity: "Azure.ResourceManager.Compute.Models.EventGridAndResourceGraph",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  OSImageNotificationProfile,
  {
    identity: "Azure.ResourceManager.Compute.Models.OSImageNotificationProfile",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  TerminateNotificationProfile,
  {
    identity: "Azure.ResourceManager.Compute.Models.TerminateNotificationProfile",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  ScheduledEventsPolicy,
  {
    identity: "Azure.ResourceManager.Compute.Models.ScheduledEventsPolicy",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
// External identities apply to model declarations, not directly to properties.
model ComputeHardwareProfileReference is HardwareProfile;
@@alternateType(
  ComputeHardwareProfileReference,
  {
    identity: "Azure.ResourceManager.Compute.Models.VirtualMachineHardwareProfile",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  BulkactionVMProperties.hardwareProfile,
  ComputeHardwareProfileReference,
  "csharp"
);
@@alternateType(
  KeyVaultKeyReference,
  {
    identity: "Azure.ResourceManager.Compute.Models.KeyVaultKeyReference",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  KeyVaultSecretReference,
  {
    identity: "Azure.ResourceManager.Compute.Models.KeyVaultSecretReference",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  VaultSecretGroup,
  {
    identity: "Azure.ResourceManager.Compute.Models.VaultSecretGroup",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  VaultCertificate,
  {
    identity: "Azure.ResourceManager.Compute.Models.VaultCertificate",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  SshPublicKey,
  {
    identity: "Azure.ResourceManager.Compute.Models.SshPublicKeyConfiguration",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  LinuxPatchSettings,
  {
    identity: "Azure.ResourceManager.Compute.Models.LinuxPatchSettings",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  PatchSettings,
  {
    identity: "Azure.ResourceManager.Compute.Models.PatchSettings",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  UefiSettings,
  {
    identity: "Azure.ResourceManager.Compute.Models.UefiSettings",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  PublicIPAddressSku,
  {
    identity: "Azure.ResourceManager.Compute.Models.ComputePublicIPAddressSku",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  VirtualMachinePublicIPAddressDnsSettingsConfiguration,
  {
    identity: "Azure.ResourceManager.Compute.Models.VirtualMachinePublicIPAddressDnsSettingsConfiguration",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  DeleteOptions,
  {
    identity: "Azure.ResourceManager.Compute.Models.ComputeDeleteOption",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  IPVersions,
  {
    identity: "Azure.ResourceManager.Compute.Models.IPVersion",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  NetworkApiVersion,
  {
    identity: "Azure.ResourceManager.Compute.Models.NetworkApiVersion",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  PublicIPAllocationMethod,
  {
    identity: "Azure.ResourceManager.Compute.Models.PublicIPAllocationMethod",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  NetworkInterfaceAuxiliaryMode,
  {
    identity: "Azure.ResourceManager.Compute.Models.ComputeNetworkInterfaceAuxiliaryMode",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  NetworkInterfaceAuxiliarySku,
  {
    identity: "Azure.ResourceManager.Compute.Models.ComputeNetworkInterfaceAuxiliarySku",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);
@@alternateType(
  Placement,
  {
    identity: "Azure.ResourceManager.Compute.Models.VirtualMachinePlacement",
    package: "Azure.ResourceManager.Compute",
  },
  "csharp"
);

// Reuse the ARM reference for these lists without changing the base of local VM models.
model WritableNetworkSubResourceReference is SubResource;
@@alternateType(
  WritableNetworkSubResourceReference,
  {
    identity: "Azure.ResourceManager.Resources.Models.WritableSubResource",
    package: "Azure.ResourceManager",
  },
  "csharp"
);
@@alternateType(
  VirtualMachineNetworkInterfaceIPConfigurationProperties.applicationSecurityGroups,
  WritableNetworkSubResourceReference[],
  "csharp"
);
@@alternateType(
  VirtualMachineNetworkInterfaceIPConfigurationProperties.applicationGatewayBackendAddressPools,
  WritableNetworkSubResourceReference[],
  "csharp"
);
@@alternateType(
  VirtualMachineNetworkInterfaceIPConfigurationProperties.loadBalancerBackendAddressPools,
  WritableNetworkSubResourceReference[],
  "csharp"
);
// Keep unmapped VM profile types distinct from the Compute SDK types.
@@clientName(
  StorageProfile,
  "BulkActionsVirtualMachineStorageProfile",
  "csharp"
);
@@clientName(DiffDiskSettings, "BulkActionsDiffDiskSettings", "csharp");
@@clientName(DiffDiskPlacement, "BulkActionsDiffDiskPlacement", "csharp");
@@clientName(VirtualHardDisk, "BulkActionsVirtualHardDisk", "csharp");
@@clientName(
  AdditionalCapabilities,
  "BulkActionsAdditionalCapabilities",
  "csharp"
);
@@clientName(
  AdditionalUnattendContent,
  "BulkActionsAdditionalUnattendContent",
  "csharp"
);
// Omitted security and priority choices will be added in future service API versions.
@@clientName(PriorityType, "BulkActionsVirtualMachinePriorityType", "csharp");
@@clientName(VirtualMachineIpTag, "BulkActionsVirtualMachineIPTag", "csharp");
@@clientName(
  VirtualMachineNetworkInterfaceConfiguration,
  "BulkActionsVirtualMachineNetworkInterfaceConfiguration",
  "csharp"
);
@@clientName(
  VirtualMachineNetworkInterfaceIPConfiguration,
  "BulkActionsVirtualMachineNetworkInterfaceIPConfiguration",
  "csharp"
);
@@clientName(
  VirtualMachinePublicIPAddressConfiguration,
  "BulkActionsVirtualMachinePublicIPAddressConfiguration",
  "csharp"
);
@@clientName(OSDisk, "BulkActionVirtualMachineOSDisk", "csharp");
@@clientName(
  ManagedDiskParameters,
  "BulkActionVirtualMachineManagedDisk",
  "csharp"
);
@@clientName(DataDisk, "BulkActionVirtualMachineDataDisk", "csharp");
@@clientName(ImageReference, "BulkActionImageReference", "csharp");
@@clientName(SecurityProfile, "BulkActionSecurityProfile", "csharp");
@@clientName(LinuxConfiguration, "BulkActionLinuxConfiguration", "csharp");
@@clientName(WindowsConfiguration, "BulkActionWindowsConfiguration", "csharp");
@@clientName(WinRMListener, "BulkActionWinRMListener", "csharp");
@@clientName(
  PublicIPAddressSkuName,
  "BulkActionPublicIPAddressSkuName",
  "csharp"
);
@@clientName(
  PublicIPAddressSkuTier,
  "BulkActionPublicIPAddressSkuTier",
  "csharp"
);

@@clientName(ResourceOperationType, "ComputeBulkOperationKind", "csharp");
@@clientName(ResourceOperationDetails, "ComputeBulkOperationDetails", "csharp");
@@clientName(ResourceOperationDetails.deadline, "deadlineOn", "csharp");
@@clientName(ResourceOperationDetails.deadlineType, "deadlineKind", "csharp");
@@clientName(ResourceOperationError, "ComputeBulkOperationError", "csharp");

@@clientName(
  FallbackOperationInfo,
  "ComputeBulkFallbackOperationInfo",
  "csharp"
);

// =====================================================================
// Fix: Go SDK Validation incorrectly detects networkApiVersion as an API version
// parameter because its name contains "apiversion". This causes
// the Go emitter to crash with "unexpected constant client side default
// 2026-04-15-preview for field NetworkAPIVersion". Override the heuristic.
// =====================================================================
@@apiVersion(NetworkProfile.networkApiVersion, false, "go");

@@clientName(CancelOperationsRequest, "CancelBulkOperationsContent", "csharp");
@@clientName(
  GetOperationStatusRequest,
  "GetBulkOperationStatusContent",
  "csharp"
);

// =====================================================================
// .NET Management SDK review (AZC0030) type-name fixes (C# only)
// =====================================================================
// SUFFIX010: "Update" is reserved for PATCH-body models; this is a merge-patch body.
@@clientName(
  ScheduledActionsScheduleUpdate,
  "ScheduledActionsSchedulePatch",
  "csharp"
);
// SUFFIX004: "Options" is reserved for ClientOptions subclasses.
@@clientName(DiffDiskOptions, "BulkActionsDiffDiskOption", "csharp");
// ACRONYM002: fix "Bulkaction" casing to match the "BulkAction*" prefix used package-wide.
@@clientName(BulkactionVMExtension, "BulkActionVMExtension", "csharp");
// ACRONYM001: 2-letter acronym "Vm" must be uppercase "VM".
@@clientName(
  BulkActionVmExtensionProperties,
  "BulkActionVMExtensionProperties",
  "csharp"
);
// ARMCOMMON001: avoid redefining the ARM-framework "ResourceType"; use a domain-scoped name.
@@clientName(ResourceType, "ScheduledActionsResourceType", "csharp");
// ARMCOMMON001: avoid redefining the ARM-framework "SubResource"; use a domain-scoped name.
// Suffix avoids ending in "Resource", which is reserved for ArmResource-derived types.
@@clientName(SubResource, "ComputeBulkActionsSubResourceInfo", "csharp");
// Contextual naming: "Language" is too generic and collides across packages.
@@clientName(Language, "ScheduledActionLanguage", "csharp");
// Contextual naming: scope the generic "ProvisioningState" to its operation.
@@clientName(ProvisioningState, "BulkCreateProvisioningState", "csharp");

// =====================================================================
// .NET Management SDK review (2nd pass) type-name fixes (C# only)
// =====================================================================
// ACRONYM002: fix "Bulkaction" casing to match the package-wide "BulkAction*" prefix.
@@clientName(BulkactionVMProperties, "BulkActionVMProperties", "csharp");

// ARM common-type conflict: local ResourceIdentityType is shape-identical to
// Azure.ResourceManager.Models.ResourceIdentityType; scope it to avoid ambiguous references.
@@clientName(ResourceIdentityType, "ComputeBulkActionsIdentityType", "csharp");

// ACRONYM001: acronym enum members must be PascalCase. exact() preserves the wire value.
@@clientName(
  AcceleratorType.GPU,
  Azure.ClientGenerator.Core.exact("Gpu"),
  "csharp"
);
@@clientName(
  AcceleratorType.FPGA,
  Azure.ClientGenerator.Core.exact("Fpga"),
  "csharp"
);
@@clientName(
  LocalStorageDiskType.HDD,
  Azure.ClientGenerator.Core.exact("Hdd"),
  "csharp"
);
@@clientName(
  LocalStorageDiskType.SSD,
  Azure.ClientGenerator.Core.exact("Ssd"),
  "csharp"
);

// BOOL001: boolean properties need a verb prefix (Is/Should/Does/etc.).
@@clientName(
  AdditionalCapabilities.ultraSSDEnabled,
  "IsUltraSsdEnabled",
  "csharp"
);
@@clientName(
  AdditionalCapabilities.hibernationEnabled,
  "IsHibernationEnabled",
  "csharp"
);
@@clientName(
  ExecutionParameters.verifyVmAgentHealth,
  "ShouldVerifyVmAgentHealth",
  "csharp"
);
@@clientName(VirtualMachineReimageParameters.tempDisk, "IsTempDisk", "csharp");
@@clientName(
  BulkActionVmExtensionProperties.autoUpgradeMinorVersion,
  "IsAutoUpgradeMinorVersion",
  "csharp"
);
@@clientName(
  BulkActionVmExtensionProperties.suppressFailures,
  "IsSuppressFailures",
  "csharp"
);
@@clientName(DataDisk.toBeDetached, "IsToBeDetached", "csharp");
@@clientName(
  DataDisk.writeAcceleratorEnabled,
  "IsWriteAcceleratorEnabled",
  "csharp"
);
@@clientName(
  LinuxConfiguration.provisionVMAgent,
  "IsProvisionVMAgent",
  "csharp"
);
@@clientName(
  NetworkInterfaceReferenceProperties.primary,
  "IsPrimary",
  "csharp"
);
@@clientName(
  OSDisk.writeAcceleratorEnabled,
  "IsWriteAcceleratorEnabled",
  "csharp"
);
@@clientName(
  OSProfile.requireGuestProvisionSignal,
  "DoesRequireGuestProvisionSignal",
  "csharp"
);
@@clientName(SecurityProfile.encryptionAtHost, "IsEncryptionAtHost", "csharp");
@@clientName(
  VirtualMachineNetworkInterfaceConfigurationProperties.primary,
  "IsPrimary",
  "csharp"
);
@@clientName(
  VirtualMachineNetworkInterfaceIPConfigurationProperties.primary,
  "IsPrimary",
  "csharp"
);
@@clientName(
  WindowsConfiguration.provisionVMAgent,
  "IsProvisionVMAgent",
  "csharp"
);

// =====================================================================
// .NET Management SDK review (AZC0030) suffix fixes (C# only)
// SUFFIX rules: "Request" -> "Content", "Response" -> "Result", "Parameters" -> "Content".
// =====================================================================
@@clientName(
  AcknowledgeBulkOperationErrorsRequest,
  "AcknowledgeBulkOperationErrorsRequestContent",
  "csharp"
);
@@clientName(
  AcknowledgeBulkOperationErrorsResponse,
  "AcknowledgeBulkOperationErrorsResponseResult",
  "csharp"
);
@@clientName(
  CancelOccurrenceRequest,
  "CancelOccurrenceRequestContent",
  "csharp"
);
@@clientName(DelayRequest, "DelayRequestContent", "csharp");
@@clientName(
  ScheduledActionsExecutionParameters,
  "ScheduledActionsExecutionParametersContent",
  "csharp"
);
@@clientName(ResourceAttachRequest, "ResourceAttachRequestContent", "csharp");
@@clientName(ResourceDetachRequest, "ResourceDetachRequestContent", "csharp");
@@clientName(
  ResourceOperationResponse,
  "ResourceOperationResponseResult",
  "csharp"
);
@@clientName(ResourcePatchRequest, "ResourcePatchRequestContent", "csharp");

// Model types must not end in "Resource" (reserved for ArmResource-derived classes);
// these plain models collide with the ScheduledAction/Occurrence ARM resource classes.
@@clientName(
  ScheduledActionResource,
  "ScheduledActionResourceMetadata",
  "csharp"
);
@@clientName(OccurrenceResource, "OccurrenceResourceMetadata", "csharp");
@@clientName(OccurrenceExtensionResource, "OccurrenceExtension", "csharp");

// APIView naming feedback: give the generic single-word resource/model/enum
// names an RP/domain prefix so they are self-descriptive in .NET IntelliSense.
@@clientName(Occurrence, "ScheduledActionOccurrence", "csharp");
@@clientName(DelayRequest.delay, "scheduleAt", "csharp");
@@clientName(Mode, "ProxyAgentMode", "csharp");
@@clientName(Modes, "ImdsAccessControlMode", "csharp");

// .NET flattens unbound subscription-scoped operations into SubscriptionResource
// extension methods named from the operationId suffix, so BulkCreate and
// BulkCreateCustom both generated GetAsyncOperationStatus and failed with CS0111.
// BulkCreateCustom keeps the original name because it already shipped in 1.2.0-beta.2.
@@access(BulkCreate.getAsyncOperationStatus, Access.internal, "csharp");
@@access(BulkCreateCustom.getAsyncOperationStatus, Access.internal, "csharp");
@@clientName(
  BulkCreate.getAsyncOperationStatus,
  "getBulkCreateAsyncOperationStatus",
  "csharp"
);

@@clientName(CachingTypes, "BulkActionsCachingType", "csharp");
@@clientName(DiskControllerTypes, "BulkActionsDiskControllerType", "csharp");
@@clientName(
  DiskCreateOptionTypes,
  "BulkActionsDiskCreateOptionType",
  "csharp"
);
@@clientName(
  DiskDeleteOptionTypes,
  "BulkActionsDiskDeleteOptionType",
  "csharp"
);
@@clientName(
  DiskDetachOptionTypes,
  "BulkActionsDiskDetachOptionType",
  "csharp"
);
@@clientName(DomainNameLabelScopeTypes, "DomainNameLabelScopeType", "csharp");
@@clientName(OperatingSystemTypes, "BulkActionsOperatingSystemType", "csharp");
@@clientName(ProtocolTypes, "BulkActionsWinRMListenerProtocolType", "csharp");
@@clientName(
  SecurityEncryptionTypes,
  "BulkActionsSecurityEncryptionType",
  "csharp"
);
@@clientName(SecurityTypes, "BulkActionsSecurityType", "csharp");
@@clientName(SettingNames, "BulkActionsSettingName", "csharp");
@@clientName(StorageAccountTypes, "BulkActionsStorageAccountType", "csharp");

@@clientName(
  StorageAccountTypes.Premium_LRS,
  Azure.ClientGenerator.Core.exact("PremiumLrs"),
  "csharp"
);
@@clientName(
  StorageAccountTypes.PremiumV2_LRS,
  Azure.ClientGenerator.Core.exact("PremiumV2Lrs"),
  "csharp"
);
@@clientName(
  StorageAccountTypes.Premium_ZRS,
  Azure.ClientGenerator.Core.exact("PremiumZrs"),
  "csharp"
);
@@clientName(
  StorageAccountTypes.Standard_LRS,
  Azure.ClientGenerator.Core.exact("StandardLrs"),
  "csharp"
);
@@clientName(
  StorageAccountTypes.StandardSSD_LRS,
  Azure.ClientGenerator.Core.exact("StandardSsdLrs"),
  "csharp"
);
@@clientName(
  StorageAccountTypes.StandardSSD_ZRS,
  Azure.ClientGenerator.Core.exact("StandardSsdZrs"),
  "csharp"
);
@@clientName(
  StorageAccountTypes.UltraSSD_LRS,
  Azure.ClientGenerator.Core.exact("UltraSsdLrs"),
  "csharp"
);
@@clientName(
  DiskControllerTypes.SCSI,
  Azure.ClientGenerator.Core.exact("Scsi"),
  "csharp"
);
@@clientName(
  SecurityEncryptionTypes.NonPersistedTPM,
  Azure.ClientGenerator.Core.exact("NonPersistedTpm"),
  "csharp"
);

@@clientName(
  BulkCreate.virtualMachinesGetOperationStatus,
  "GetVirtualMachineOperationStatuses",
  "csharp"
);
@@clientName(
  BulkCreateCustom.virtualMachinesGetOperationStatus,
  "GetVirtualMachineOperationStatuses",
  "csharp"
);
