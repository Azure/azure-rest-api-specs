import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Azure.Core;
using PureStorage.Block;

@@clientName(PureStorage.Block, "PureStorageBlockMgmtClient", "python");
@@clientName(PureStorage.Block, "PureStorageBlockMgmtClient", "java");

// Client-specific naming overrides
@@clientName(HealthResponse, "StoragePoolHealthInfo", "!autorest");
@@clientName(
  ServiceInitializationData,
  "ServiceInitializationInfo",
  "!autorest"
);

// Rename sddcResourceId field to avsClusterResourceId in all models
@@clientName(
  AzureVmwareService.sddcResourceId,
  "clusterResourceId",
  "!autorest"
);
@@clientName(
  ServiceInitializationHandle.sddcResourceId,
  "clusterResourceId",
  "!autorest"
);
@@clientName(AvsStatus.sddcResourceId, "clusterResourceId", "!autorest");
@@clientName(
  StoragePoolEnableAvsConnectionPost.sddcResourceId,
  "clusterResourceId",
  "!autorest"
);

// CSharp
@@clientName(
  VolumeOverwriteRequest,
  "PureStorageBlockVolumeOverwriteRequestContent",
  "csharp"
);
@@clientName(
  ActivateSaaSRequest,
  "PureStorageBlockActivateSaaSRequestContent",
  "csharp"
);
@@clientName(
  LinkSaaSRequest,
  "PureStorageBlockLinkSaaSRequestContent",
  "csharp"
);
@@clientName(
  PerformanceParameters,
  "PureStorageVolumeGroupPerformanceSettings",
  "csharp"
);
@@clientName(
  ConnectionParametersResponse,
  "PureStorageBlockConnectionParametersResponseResult",
  "csharp"
);
@@clientName(
  LatestLinkedSaaSResponse,
  "PureStorageBlockLatestLinkedSaaSResponseResult",
  "csharp"
);
@@clientName(
  ProtectionParameters,
  "PureStorageVolumeGroupProtectionSettings",
  "csharp"
);
@@clientName(
  SaaSResourceDetailsResponse,
  "PureStorageBlockSaaSResourceDetailsResponseResult",
  "csharp"
);
@@clientName(
  VolumeGroupOverwriteRequest,
  "PureStorageBlockVolumeGroupOverwriteRequestContent",
  "csharp"
);
@@clientName(
  VolumeGroupSnapshotListRequest,
  "PureStorageBlockVolumeGroupSnapshotListRequestContent",
  "csharp"
);
@@alternateType(
  ServiceInitializationHandle.sddcResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  StoragePoolEnableAvsConnectionPost.sddcResourceId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(StoragePool, "PureStoragePool", "csharp");
@@clientName(StoragePoolProperties, "PureStoragePoolProperties", "csharp");
@@clientName(StoragePoolEncryption.keyUrl, "keyUri", "csharp");
@@clientName(
  TelemetryTargetProperties.logIngestionUrl,
  "logIngestionUri",
  "csharp"
);
@@clientName(
  TelemetryTargetProperties.metricIngestionUrl,
  "metricIngestionUri",
  "csharp"
);
@@alternateType(
  StoragePoolProperties.reservationResourceId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(LiftrBase.Storage.Reservation, "PureStorageReservation", "csharp");
@@clientName(
  LiftrBase.Storage.ReservationProperties,
  "PureStorageReservationProperties",
  "csharp"
);
@@clientName(AvsStorageContainer, "PureStorageAvsStorageContainer", "csharp");
@@clientName(
  AvsStorageContainerProperties,
  "PureStorageAvsStorageContainerProperties",
  "csharp"
);
@@clientName(
  AvsStorageContainerVolume,
  "PureStorageAvsStorageContainerVolume",
  "csharp"
);
@@clientName(VolumeProperties, "PureStorageVolumeProperties", "csharp");
@@alternateType(
  VolumeProperties.storagePoolResourceId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(AvsVm, "PureStorageAvsVm", "csharp");
@@clientName(AvsVmProperties, "PureStorageAvsVmProperties", "csharp");
@@alternateType(
  AvsVmProperties.storagePoolResourceId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(AvsVmProperties.createdTimestamp, "CreatedOn", "csharp");
@@alternateType(AvsVmProperties.createdTimestamp, utcDateTime, "csharp");
@@clientName(AvsVmVolume, "PureStorageAvsVmVolume", "csharp");
@@clientName(LiftrBase.Address, "PureStorageAddressDetails", "csharp");
@@clientName(Alert, "PureStorageHealthAlert", "csharp");
@@clientName(AlertLevel, "PureStorageHealthAlertLevel", "csharp");
@@clientName(AvsConnection, "PureStorageAvsConnection", "csharp");
@@clientName(
  AvsConnection.serviceInitializationCompleted,
  "IsServiceInitializationCompleted",
  "csharp"
);
@@clientName(AvsDiskDetails, "PureStorageAvsDiskDetails", "csharp");
@@alternateType(
  AvsDiskDetails.avsVmResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  AvsDiskDetails.avsStorageContainerResourceId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(AvsStatus, "PureStorageAvsStatus", "csharp");
@@clientName(AvsStatus.avsEnabled, "IsAvsEnabled", "csharp");
@@alternateType(AvsStatus.sddcResourceId, armResourceIdentifier, "csharp");
@@clientName(AvsVmDetails, "PureStorageAvsVmDetails", "csharp");
@@clientName(AzureVmwareService, "PureStorageAvs", "csharp");
@@clientName(AzureVmwareService.avsEnabled, "IsAvsEnabled", "csharp");
@@alternateType(
  AzureVmwareService.sddcResourceId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(BandwidthUsage, "PureStorageBandwidthUsage", "csharp");
@@clientName(BillingUsageProperty, "PureStorageBillingUsageProperty", "csharp");
@@clientName(UsageSeverity, "PureStorageBillingUsageSeverity", "csharp");
@@clientName(HealthDetails, "PureStorageHealthDetails", "csharp");
@@clientName(LiftrBase.CompanyDetails, "PureStorageCompanyDetails", "csharp");
@@clientName(IopsUsage, "PureStorageIopsUsage", "csharp");
@@clientName(LimitDetails, "PureStorageResourceLimitDetails", "csharp");
@@clientName(
  LiftrBase.MarketplaceDetails,
  "PureStorageMarketplaceDetails",
  "csharp"
);
@@alternateType(
  LiftrBase.MarketplaceDetails.saaSResourceId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(
  LiftrBase.MarketplaceSubscriptionStatus,
  "PureStorageMarketplaceSubscriptionStatus",
  "csharp"
);
@@clientName(LiftrBase.OfferDetails, "PureStorageOfferDetails", "csharp");
@@clientName(
  LiftrBase.ProvisioningState,
  "PureStorageProvisioningState",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.ResourceProvisioningState,
  "PureStorageResourceProvisioningState",
  "csharp"
); // TODO: this will be removed after the tsp get fixed
@@clientName(RangeLimits, "PropertyValueRangeLimits", "csharp");
@@clientName(SoftDeletion, "PureStorageSoftDeletionState", "csharp");
@@clientName(SoftDeletion.destroyed, "IsDestroyed", "csharp");
@@clientName(SoftDeletion.eradicationTimestamp, "EradicatedOn", "csharp");
@@alternateType(SoftDeletion.eradicationTimestamp, utcDateTime, "csharp");
@@clientName(Space, "PureStorageSpaceUsage", "csharp");
@@clientName(
  StoragePoolEnableAvsConnectionPost,
  "StoragePoolEnableAvsConnectionContent",
  "csharp"
);
@@clientName(
  StoragePoolFinalizeAvsConnectionPost,
  "StoragePoolFinalizeAvsConnectionContent",
  "csharp"
);
@@clientName(LiftrBase.UserDetails, "PureStorageUserDetails", "csharp");
@@clientName(VmType, "PureStorageAvsVmType", "csharp");
@@clientName(VnetInjection, "PureStoragePoolVnetInjection", "csharp");
@@alternateType(VnetInjection.subnetId, armResourceIdentifier, "csharp");
@@alternateType(VnetInjection.vnetId, armResourceIdentifier, "csharp");
@@clientName(
  VolumeContainerType,
  "PureStorageAvsVmVolumeContainerType",
  "csharp"
);
@@clientName(VolumeType, "PureStorageAvsVmVolumeType", "csharp");
@@clientName(ServiceInitializationData.vSphereIp, "vSphereIP", "csharp");
@@clientName(
  ActivateSaaSRequest,
  "PureStorageBlockActivateSaaSContent",
  "csharp"
);
@@alternateType(ActivateSaaSRequest.saasGuid, uuid, "csharp");
@@clientName(
  ConnectionParametersResponse,
  "PureStorageBlockConnectionParametersResult",
  "csharp"
);
@@clientName(DestroyedStateProperties.destroyed, "IsDestroyed", "csharp");
@@clientName(IscsiEndpoint, "PureStorageIscsiEndpoint", "csharp");
@@clientName(
  LatestLinkedSaaSResponse,
  "PureStorageBlockLatestLinkedSaaSResult",
  "csharp"
);
@@clientName(LinkSaaSRequest, "PureStorageBlockLinkSaaSContent", "csharp");
@@clientName(Reservations.latestLinkedSaaS, "getLatestLinkedSaaS", "csharp");
@@clientName(
  SaaSOperationGroup.activateResource,
  "activatePureStorageSaaSResource",
  "csharp"
);
@@clientName(
  SaaSResourceDetailsResponse,
  "PureStorageBlockSaaSResourceDetailsResult",
  "csharp"
);
@@clientName(Volume, "PureStorageVolume", "csharp");
@@clientName(
  VolumeGroupOverwriteRequest,
  "PureStorageBlockVolumeGroupOverwriteContent",
  "csharp"
);
@@clientName(
  VolumeGroupSnapshotListRequest,
  "PureStorageBlockVolumeGroupSnapshotListContent",
  "csharp"
);
@@clientName(VolumeGroupSnapshotListRequest.orderby, "OrderBy", "csharp");
@@clientName(VolumeGroupSnapshotsListParameters.orderby, "orderBy", "csharp");
@@clientName(
  VolumeGroupSnapshotProperties.createdByPolicy,
  "IsCreatedByPolicy",
  "csharp"
);
@@clientName(
  VolumeOverwriteRequest,
  "PureStorageBlockVolumeOverwriteContent",
  "csharp"
);
@@clientName(
  AzureVolumeProperties,
  "PureStorageBlockVolumeProperties",
  "csharp"
);
@@clientName(
  DestroyedStateProperties.eradicationTimestamp,
  "EradicatedOn",
  "csharp"
);
@@alternateType(
  LatestLinkedSaaSResponse.saaSResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  LinkSaaSRequest.saaSResourceId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(
  PlatformConsoleSubnet.serviceBackendIps,
  "ServiceBackendIPs",
  "csharp"
);
@@clientName(VolumeSnapshotInfo, "PureStorageVolumeSnapshot", "csharp");
@@clientName(
  VolumeGroupProperties.performanceParameters,
  "performanceSettings",
  "csharp"
);
@@clientName(
  VolumeGroupProperties.protectionParameters,
  "protectionSettings",
  "csharp"
);
@@clientName(
  RecoverableVolumeGroupProperties.performanceParameters,
  "performanceSettings",
  "csharp"
);
@@clientName(
  RecoverableVolumeGroupProperties.protectionParameters,
  "protectionSettings",
  "csharp"
);
@@clientName(PlatformConsoleSettings.enabled, "isEnabled", "csharp");
@@clientName(PlatformConsoleSettings.gui, "isGui", "csharp");
@@clientName(PlatformConsoleSettings.api, "isApi", "csharp");
@@clientName(PlatformConsoleSettings.cli, "isCli", "csharp");
@@clientName(
  StoragePools.configurePlatformConsoleAuth,
  "configurePlatformConsoleAuthentication",
  "csharp"
);
@@clientName(
  StoragePools.configurePlatformConsoleAuth::parameters.config,
  "configuration",
  "csharp"
);
@@clientName(
  PlatformConsoleAuthType,
  "PlatformConsoleAuthenticationType",
  "csharp"
);
@@clientName(
  PlatformConsoleAuthConfig,
  "PlatformConsoleAuthenticationConfiguration",
  "csharp"
);
@@clientName(
  PlatformConsoleAuthConfig.authType,
  "authenticationType",
  "csharp"
);
@@clientName(
  SshPlatformConsoleAuthConfig,
  "SshPlatformConsoleAuthenticationConfiguration",
  "csharp"
);
@@clientName(
  PlatformConsoleAuthResult,
  "PlatformConsoleAuthenticationResult",
  "csharp"
);
@@clientName(
  PlatformConsoleAuthResult.authType,
  "authenticationType",
  "csharp"
);
@@clientName(
  SshPlatformConsoleAuthResult,
  "SshPlatformConsoleAuthenticationResult",
  "csharp"
);
@@clientName(VolumeGroup, "PureStorageVolumeGroup", "csharp");
@@clientName(
  VolumeGroupProperties,
  "PureStorageVolumeGroupProperties",
  "csharp"
);
@@clientName(VolumeGroupStatus, "PureStorageVolumeGroupStatus", "csharp");
@@clientName(
  VolumeGroupSourceType,
  "PureStorageVolumeGroupSourceType",
  "csharp"
);
@@clientName(VolumeSourceType, "PureStorageVolumeSourceType", "csharp");
@@clientName(VolumeSnapshotSource, "PureStorageVolumeSnapshotSource", "csharp");
@@clientName(
  RecoverableVolumeGroup,
  "PureStorageRecoverableVolumeGroup",
  "csharp"
);
@@clientName(
  RecoverableVolumeGroupProperties,
  "PureStorageRecoverableVolumeGroupProperties",
  "csharp"
);
@@clientName(VolumeGroupSnapshot, "PureStorageVolumeGroupSnapshot", "csharp");
@@clientName(
  VolumeGroupSnapshotProperties,
  "PureStorageVolumeGroupSnapshotProperties",
  "csharp"
);
@@clientName(
  VolumeGroupSnapshotPostListResult,
  "PureStorageVolumeGroupSnapshotPostListResult",
  "csharp"
);
@@clientName(
  DestroyedStateProperties,
  "PureStorageDestroyedStateProperties",
  "csharp"
);
@@clientName(ActivateSaaSRequest.saasGuid, "SaaSId", "csharp");
@@clientName(SaaSResourceDetailsResponse.saasId, "SaaSId", "csharp");
@@clientName(VolumeGroupSnapshotListRequest.top, "MaxCount", "csharp");
@@clientName(Versions.v1_preview, "V20241001Preview", "javascript");
@@clientName(Versions.v2_preview, "V20241101Preview", "javascript");
@@clientName(Versions.v1_stable, "V20241101", "javascript");
