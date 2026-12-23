import "@azure-tools/typespec-client-generator-core";
import "./main.tsp";

using Azure.ClientGenerator.Core;
using Azure.Core;
using Microsoft.DataProtection;

// Go
@@clientName(DppCrossTenantVaultMappings, "DPPCrossTenantVaultMappings", "go");
@@clientName(
  DppCrossTenantVaultMappingStatus,
  "DPPCrossTenantVaultMappingStatus",
  "go"
);
@@clientName(
  BackupInstancesFromDppCrossTenantVault,
  "BackupInstancesFromDPPCrossTenantVault",
  "go"
);
@@clientName(
  BackupInstanceFromDppCrossTenantVault,
  "BackupInstanceFromDPPCrossTenantVault",
  "go"
);
@@clientName(
  RestoresFromDppCrossTenantVault,
  "RestoresFromDPPCrossTenantVault",
  "go"
);
@@clientName(
  ValidateRestoreFromDppCrossTenantVault,
  "ValidateRestoreFromDPPCrossTenantVault",
  "go"
);
@@clientName(
  RestorableTimeRangesFromDppCrossTenantVault,
  "RestorableTimeRangesFromDPPCrossTenantVault",
  "go"
);
@@clientName(
  RecoveryPointsFromDppCrossTenantVault,
  "RecoveryPointsFromDPPCrossTenantVault",
  "go"
);
@@clientName(
  RecoveryPointFromDppCrossTenantVault,
  "RecoveryPointFromDPPCrossTenantVault",
  "go"
);
@@clientName(
  BackupJobsFromDppCrossTenantVault,
  "BackupJobsFromDPPCrossTenantVault",
  "go"
);
@@clientName(JobFromDppCrossTenantVault, "JobFromDPPCrossTenantVault", "go");
@@clientName(
  BackupInstanceOperationStatusFromDppCrossTenantVault,
  "BackupInstanceOperationStatusFromDPPCrossTenantVault",
  "go"
);
@@clientName(
  BackupInstanceOperationResultFromDppCrossTenantVault,
  "BackupInstanceOperationResultFromDPPCrossTenantVault",
  "go"
);

// Fix property name changes (ID -> Id)
@@clientName(DatasourceSet.resourceID, "resourceId", "java");
@@clientName(Datasource.resourceID, "resourceId", "java");
@@clientName(DeletionInfo.deleteActivityID, "deleteActivityId", "java");
@@clientName(RetentionTag.eTag, "etag", "java");
@@clientName(BackupVaultResource.eTag, "etag", "java");
@@clientName(ResourceGuardResource.eTag, "etag", "java");
@@clientName(
  RestoreJobRecoveryPointDetails.recoveryPointID,
  "recoveryPointId",
  "java"
);
@@clientName(AzureBackupJob.activityID, "activityId", "java");
@@clientName(
  AzureBackupJob.sourceSubscriptionID,
  "sourceSubscriptionId",
  "java"
);
@@clientName(RecoveryPointDataStoreDetails.metaData, "metadata", "java");

// Fix the BCDRSecurityLevel enum name change
@@clientName(BCDRSecurityLevel, "BcdrSecurityLevel", "java");

// Fix method name changes (PIN -> Pin in ResourceGuards)
@@clientName(
  DppBaseResourceOperationGroup.getBackupSecurityPINRequestsObjects,
  "getBackupSecurityPinRequestsObjects",
  "java"
);
@@clientName(
  DppBaseResourceOperationGroup.getDefaultBackupSecurityPINRequestsObject,
  "getDefaultBackupSecurityPinRequestsObject",
  "java"
);

@@clientName(Microsoft.DataProtection, "DataProtectionMgmtClient", "python");

@@clientName(
  BackupVaultOperationResults.getInResourceGroup,
  "listInResourceGroup",
  "javascript"
);
@@clientName(
  BackupVaultResources.getInSubscription,
  "listInSubscription",
  "javascript"
);
@@clientName(
  DppBaseResourceOperationGroup.getBackupSecurityPINRequestsObjects,
  "listBackupSecurityPINRequestsObjects",
  "javascript"
);
@@clientName(
  DppBaseResourceOperationGroup.getDeleteProtectedItemRequestsObjects,
  "listDeleteProtectedItemRequestsObjects",
  "javascript"
);
@@clientName(
  ResourceGuards.getDeleteResourceGuardProxyRequestsObjects,
  "listDeleteResourceGuardProxyRequestsObjects",
  "javascript"
);
@@clientName(
  DppBaseResourceOperationGroup.getDisableSoftDeleteRequestsObjects,
  "listDisableSoftDeleteRequestsObjects",
  "javascript"
);
@@clientName(
  ResourceGuardResources.getResourcesInResourceGroup,
  "listResourcesInResourceGroup",
  "javascript"
);
@@clientName(
  ResourceGuardResources.getResourcesInSubscription,
  "listResourcesInSubscription",
  "javascript"
);
@@clientName(
  DppBaseResourceOperationGroup.getUpdateProtectedItemRequestsObjects,
  "listUpdateProtectedItemRequestsObjects",
  "javascript"
);
@@clientName(
  DppBaseResourceOperationGroup.getUpdateProtectionPolicyRequestsObjects,
  "listUpdateProtectionPolicyRequestsObjects",
  "javascript"
);

// C# client conventions
@@scope(BackupInstances.getBackupInstanceOperationResult, "!csharp");
@@scope(BackupVaultResources.exportJobsOperationResultGet, "!csharp");
@@scope(Operations.list, "!csharp");
@@scope(BackupVaultOperationResults.get, "!csharp");
@@scope(OperationStatusResourceGroupContextOperationGroup.get, "!csharp");
@@scope(BackupVaultResources.operationStatusBackupVaultContextGet, "!csharp");
@@scope(OperationStatusOperationGroup.get, "!csharp");
@@scope(OperationResultOperationGroup.get, "!csharp");
@@scope(BackupInstanceOperationResultFromDppCrossTenantVault.get, "!csharp");
@@scope(BackupInstanceOperationStatusFromDppCrossTenantVault.get, "!csharp");

@@clientName(
  AbsoluteDeleteOption,
  "DataProtectionBackupAbsoluteDeleteSetting",
  "csharp"
);
@@clientName(AbsoluteMarker, "BackupAbsoluteMarker", "csharp");
@@clientName(AdHocBackupRuleOptions, "AdhocBackupRules", "csharp");
@@clientName(AdHocBackupRuleOptions.triggerOption, "BackupTrigger", "csharp");
@@clientName(AdhocBackupTriggerOption, "AdhocBackupTriggerSetting", "csharp");
@@clientName(
  AdhocBasedTaggingCriteria,
  "AdhocBasedBackupTaggingCriteria",
  "csharp"
);
@@clientName(
  AdhocBasedTriggerContext,
  "AdhocBasedBackupTriggerContext",
  "csharp"
);
@@clientName(
  AdhocBasedTriggerContext.taggingCriteria,
  "AdhocBackupRetention",
  "csharp"
);
@@clientName(
  AdlsBlobBackupDatasourceParameters,
  "AdlsBlobBackupDataSourceSettings",
  "csharp"
);
@@clientName(AKSVolumeTypes, "DataProtectionAksVolumeType", "csharp");
@@clientName(AlertsState, "AzureMonitorAlertsState", "csharp");
@@clientName(AuthCredentials, "DataProtectionBackupAuthCredentials", "csharp");
@@clientName(
  AzureBackupDiscreteRecoveryPoint,
  "DataProtectionBackupDiscreteRecoveryPointProperties",
  "csharp"
);
@@clientName(AzureBackupDiscreteRecoveryPoint.expiryTime, "ExpireOn", "csharp");
@@clientName(
  AzureBackupDiscreteRecoveryPoint.recoveryPointTime,
  "RecoverOn",
  "csharp"
);
@@clientName(
  AzureBackupFindRestorableTimeRangesRequest,
  "BackupFindRestorableTimeRangeContent",
  "csharp"
);
@@alternateType(
  AzureBackupFindRestorableTimeRangesRequest.endTime,
  utcDateTime,
  "csharp"
);
@@alternateType(
  AzureBackupFindRestorableTimeRangesRequest.startTime,
  utcDateTime,
  "csharp"
);
@@usage(
  AzureBackupFindRestorableTimeRangesResponse,
  Usage.input | Usage.output,
  "csharp"
);
@@clientName(
  AzureBackupFindRestorableTimeRangesResponse,
  "BackupFindRestorableTimeRangeResultProperties",
  "csharp"
);
@@clientName(AzureBackupJob, "DataProtectionBackupJobProperties", "csharp");
@@clientName(AzureBackupJob.activityID, "ActivityId", "csharp");
@@clientName(AzureBackupJob.errorDetails, "JobErrorDetails", "csharp");
@@clientName(
  AzureBackupJob.sourceSubscriptionID,
  "SourceSubscriptionId",
  "csharp"
);
@@alternateType(AzureBackupJob.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  AzureBackupJob.backupInstanceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(AzureBackupJob.progressUrl, url, "csharp");
@@alternateType(AzureBackupJob.dataSourceId, armResourceIdentifier, "csharp");
@@alternateType(AzureBackupJob.dataSourceLocation, azureLocation, "csharp");
@@alternateType(AzureBackupJob.duration, duration, "csharp");
@@alternateType(AzureBackupJob.policyId, armResourceIdentifier, "csharp");
@@clientName(AzureBackupJob.progressEnabled, "IsProgressEnabled", "csharp");
@@clientName(AzureBackupJobResource, "DataProtectionBackupJob", "csharp");
@@usage(AzureBackupJobResource, Usage.input | Usage.output, "csharp");
@@clientName(AzureBackupParams, "DataProtectionBackupSettings", "csharp");
@@clientName(
  AzureBackupRecoveryPoint,
  "DataProtectionBackupRecoveryPointProperties",
  "csharp"
);
@@clientName(
  AzureBackupRecoveryPointBasedRestoreRequest,
  "BackupRecoveryPointBasedRestoreContent",
  "csharp"
);
@@clientName(
  AzureBackupRecoveryPointResource,
  "DataProtectionBackupRecoveryPoint",
  "csharp"
);
@@usage(AzureBackupRecoveryPointResource, Usage.input | Usage.output, "csharp");
@@clientName(
  AzureBackupRecoveryTimeBasedRestoreRequest,
  "BackupRecoveryTimeBasedRestoreContent",
  "csharp"
);
@@clientName(
  AzureBackupRecoveryTimeBasedRestoreRequest.recoveryPointTime,
  "RecoverOn",
  "csharp"
);
@@alternateType(
  AzureBackupRecoveryTimeBasedRestoreRequest.recoveryPointTime,
  utcDateTime,
  "csharp"
);
@@clientName(
  AzureBackupRehydrationRequest,
  "BackupRehydrationContent",
  "csharp"
);
@@alternateType(
  AzureBackupRehydrationRequest.rehydrationRetentionDuration,
  duration,
  "csharp"
);
@@clientName(AzureBackupRestoreRequest, "BackupRestoreContent", "csharp");
@@alternateType(
  AzureBackupRestoreRequest.sourceResourceId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(
  AzureBackupRestoreWithRehydrationRequest,
  "BackupRestoreWithRehydrationContent",
  "csharp"
);
@@alternateType(
  AzureBackupRestoreWithRehydrationRequest.rehydrationRetentionDuration,
  duration,
  "csharp"
);
@@clientName(AzureBackupRule, "DataProtectionBackupRule", "csharp");
@@clientName(
  AzureMonitorAlertSettings.alertsForAllJobFailures,
  "AlertSettingsForAllJobFailures",
  "csharp"
);
@@clientName(
  AzureOperationalStoreParameters,
  "OperationalDataStoreSettings",
  "csharp"
);
@@alternateType(
  AzureOperationalStoreParameters.resourceGroupId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(AzureRetentionRule, "DataProtectionRetentionRule", "csharp");
@@clientName(BackupCriteria, "DataProtectionBackupCriteria", "csharp");
@@clientName(BackupDatasourceParameters, "BackupDataSourceSettings", "csharp");
@@clientName(
  BackupInstance,
  "DataProtectionBackupInstanceProperties",
  "csharp"
);
@@clientName(
  BackupInstance.datasourceAuthCredentials,
  "DataSourceAuthCredentials",
  "csharp"
);
@@clientName(
  BackupInstance.protectionErrorDetails,
  "ResourceProtectionErrorDetails",
  "csharp"
);
@@clientName(BackupInstanceResource, "DataProtectionBackupInstance", "csharp");
@@clientName(BackupParameters, "DataProtectionBackupSettingsBase", "csharp");
@@clientName(BackupPolicy, "RuleBasedBackupPolicy", "csharp");
@@clientName(BackupSchedule, "DataProtectionBackupSchedule", "csharp");
@@clientName(BackupVault, "DataProtectionBackupVaultProperties", "csharp");
@@alternateType(BackupVault.replicatedRegions, azureLocation[], "csharp");
@@clientName(BackupVaultResource, "DataProtectionBackupVault", "csharp");
@@alternateType(BackupVaultResource.eTag, Azure.Core.eTag, "csharp");
@@alternateType(
  BackupVaultResource.identity,
  Azure.ResourceManager.CommonTypes.ManagedServiceIdentity,
  "csharp"
);
@@alternateType(DppBaseTrackedResource.eTag, Azure.Core.eTag, "csharp");
@@alternateType(RetentionTag.eTag, Azure.Core.eTag, "csharp");
@@alternateType(ResourceGuardResource.eTag, Azure.Core.eTag, "csharp");
@@alternateType(
  PatchResourceRequestInput.identity,
  Azure.ResourceManager.CommonTypes.ManagedServiceIdentity,
  "csharp"
);
@@clientName(
  BaseBackupPolicy,
  "DataProtectionBackupPolicyPropertiesBase",
  "csharp"
);
@@clientName(BaseBackupPolicy.datasourceTypes, "DataSourceTypes", "csharp");
@@clientName(BaseBackupPolicyResource, "DataProtectionBackupPolicy", "csharp");
@@clientName(BasePolicyRule, "DataProtectionBasePolicyRule", "csharp");
@@clientName(
  BlobBackupDatasourceParameters,
  "BlobBackupDataSourceSettings",
  "csharp"
);
@@clientName(
  CheckNameAvailabilityRequest,
  "DataProtectionBackupNameAvailabilityContent",
  "csharp"
);
@@clientName(CheckNameAvailabilityRequest.type, "ResourceType", "csharp");
@@alternateType(CheckNameAvailabilityRequest.type, armResourceType, "csharp");
@@clientName(
  CheckNameAvailabilityResult,
  "DataProtectionBackupNameAvailabilityResult",
  "csharp"
);
@@clientName(
  CheckNameAvailabilityResult.nameAvailable,
  "IsNameAvailable",
  "csharp"
);
@@alternateType(
  ClientDiscoveryForLogSpecification.blobDuration,
  duration,
  "csharp"
);
@@clientName(CmkKekIdentity, "BackupVaultCmkKekIdentity", "csharp");
@@clientName(CopyOnExpiryOption, "CopyOnExpirySetting", "csharp");
@@clientName(CopyOption, "DataProtectionBackupCopySetting", "csharp");
@@alternateType(
  CrossRegionRestoreDetails.sourceBackupInstanceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  CrossRegionRestoreDetails.sourceRegion,
  azureLocation,
  "csharp"
);
@@alternateType(CrossRegionRestoreJobRequest.jobId, uuid, "csharp");
@@alternateType(
  CrossRegionRestoreJobRequest.sourceBackupVaultId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  CrossRegionRestoreJobRequest.sourceRegion,
  azureLocation,
  "csharp"
);
@@alternateType(
  CrossRegionRestoreJobsRequest.sourceBackupVaultId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  CrossRegionRestoreJobsRequest.sourceRegion,
  azureLocation,
  "csharp"
);
@@clientName(
  CrossSubscriptionRestoreState,
  "DataProtectionBackupCrossSubscriptionRestoreState",
  "csharp"
);
@@clientName(CustomCopyOption, "CustomCopySetting", "csharp");
@@alternateType(CustomCopyOption.duration, duration, "csharp");
@@clientName(Datasource, "DataSourceInfo", "csharp");
@@clientName(Datasource.datasourceType, "DataSourceType", "csharp");
@@clientName(Datasource.resourceID, "resourceId", "csharp");
@@alternateType(Datasource.resourceID, armResourceIdentifier, "csharp");
@@alternateType(Datasource.resourceLocation, azureLocation, "csharp");
@@alternateType(Datasource.resourceType, armResourceType, "csharp");
@@clientName(Datasource.resourceUri, "ResourceUriString", "csharp");
@@clientName(DatasourceSet, "DataSourceSetInfo", "csharp");
@@clientName(DatasourceSet.datasourceType, "DataSourceType", "csharp");
@@clientName(DatasourceSet.resourceID, "resourceId", "csharp");
@@alternateType(DatasourceSet.resourceID, armResourceIdentifier, "csharp");
@@alternateType(DatasourceSet.resourceLocation, azureLocation, "csharp");
@@alternateType(DatasourceSet.resourceType, armResourceType, "csharp");
@@clientName(DatasourceSet.resourceUri, "ResourceUriString", "csharp");
@@clientName(DataStoreParameters, "DataStoreSettings", "csharp");
@@clientName(Day, "DataProtectionBackupDay", "csharp");
@@clientName(DayOfWeek, "DataProtectionBackupDayOfWeek", "csharp");
@@clientName(
  DeletedBackupInstance,
  "DeletedDataProtectionBackupInstanceProperties",
  "csharp"
);
@@clientName(
  DeletedBackupInstanceResource,
  "DeletedDataProtectionBackupInstance",
  "csharp"
);
@@usage(DeletedBackupInstanceResource, Usage.input | Usage.output, "csharp");
@@clientName(DeleteOption, "DataProtectionBackupDeleteSetting", "csharp");
@@alternateType(DeleteOption.duration, duration, "csharp");
@@clientName(DeletionInfo, "BackupInstanceDeletionInfo", "csharp");
@@clientName(DeletionInfo.deleteActivityID, "DeleteActivityId", "csharp");
@@clientName(DeletionInfo.deletionTime, "DeleteOn", "csharp");
@@alternateType(DeletionInfo.billingEndDate, utcDateTime, "csharp");
@@alternateType(DeletionInfo.deletionTime, utcDateTime, "csharp");
@@alternateType(DeletionInfo.scheduledPurgeTime, utcDateTime, "csharp");
@@clientName(EncryptionSettings, "BackupVaultEncryptionSettings", "csharp");
@@clientName(EncryptionState, "BackupVaultEncryptionState", "csharp");
@@alternateType(CmkKeyVaultProperties.keyUri, url, "csharp");
@@clientName(
  ExistingResourcePolicy,
  "KubernetesClusterRestoreExistingResourcePolicy",
  "csharp"
);
@@clientName(FeatureSettings, "BackupVaultFeatureSettings", "csharp");
@@clientName(FeatureType, "BackupSupportedFeatureType", "csharp");
@@clientName(
  FeatureValidationRequest,
  "BackupFeatureValidationContent",
  "csharp"
);
@@clientName(
  FeatureValidationRequestBase,
  "BackupFeatureValidationContentBase",
  "csharp"
);
@@clientName(
  FeatureValidationResponse,
  "BackupFeatureValidationResult",
  "csharp"
);
@@clientName(
  FeatureValidationResponseBase,
  "BackupFeatureValidationResultBase",
  "csharp"
);
@@alternateType(
  FetchSecondaryRPsRequestParameters.sourceBackupInstanceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  FetchSecondaryRPsRequestParameters.sourceRegion,
  azureLocation,
  "csharp"
);
@@clientName(
  GenericBackupDatasourceParameters,
  "GenericBackupDataSourceSettings",
  "csharp"
);
@@clientName(
  GenericRestoreDatasourceCriteria,
  "GenericRestoreDataSourceCriteria",
  "csharp"
);
@@clientName(IdentityDetails, "DataProtectionIdentityDetails", "csharp");
@@clientName(
  IdentityDetails.userAssignedIdentityArmUrl,
  "UserAssignedIdentityId",
  "csharp"
);
@@alternateType(
  IdentityDetails.userAssignedIdentityArmUrl,
  armResourceIdentifier,
  "csharp"
);
@@clientName(IdentityType, "BackupVaultCmkKekIdentityType", "csharp");
@@clientName(ImmediateCopyOption, "ImmediateCopySetting", "csharp");
@@clientName(ImmutabilityState, "BackupVaultImmutabilityState", "csharp");
@@clientName(
  InfrastructureEncryptionState,
  "BackupVaultInfrastructureEncryptionState",
  "csharp"
);
@@clientName(JobExtendedInfo, "BackupJobExtendedInfo", "csharp");
@@clientName(JobSubTask, "BackupJobSubTask", "csharp");
@@clientName(
  KubernetesClusterBackupDatasourceParameters,
  "KubernetesClusterBackupDataSourceSettings",
  "csharp"
);
@@clientName(
  KubernetesClusterBackupDatasourceParameters.includeClusterScopeResources,
  "IsClusterScopeResourcesIncluded",
  "csharp"
);
@@clientName(
  KubernetesClusterBackupDatasourceParameters.snapshotVolumes,
  "IsSnapshotVolumesEnabled",
  "csharp"
);
@@clientName(
  KubernetesClusterRestoreCriteria.includeClusterScopeResources,
  "IsClusterScopeResourcesIncluded",
  "csharp"
);
@@clientName(Month, "DataProtectionBackupMonth", "csharp");
@@clientName(NamespacedNameResource, "NamespacedName", "csharp");
@@clientName(
  OperationExtendedInfo,
  "DataProtectionOperationExtendedInfo",
  "csharp"
);
@@clientName(
  OperationJobExtendedInfo,
  "DataProtectionOperationJobExtendedInfo",
  "csharp"
);
@@clientName(OperationJobExtendedInfo.jobId, "JobIdentifier", "csharp");
@@clientName(
  PatchBackupVaultInput,
  "DataProtectionBackupVaultPatchProperties",
  "csharp"
);
@@clientName(PolicyInfo, "BackupInstancePolicyInfo", "csharp");
@@alternateType(PolicyInfo.policyId, armResourceIdentifier, "csharp");
@@clientName(PolicyParameters, "BackupInstancePolicySettings", "csharp");
@@clientName(
  PolicyParameters.backupDatasourceParametersList,
  "BackupDataSourceParametersList",
  "csharp"
);
@@clientName(
  PostgreSqlFlexibleServerBackupDatasourceParameters,
  "PostgreSqlFlexibleServerBackupDataSourceSettings",
  "csharp"
);
@@clientName(
  ProtectionStatusDetails,
  "BackupInstanceProtectionStatusDetails",
  "csharp"
);
@@clientName(
  ProtectionStatusDetails.errorDetails,
  "ProtectionStatusErrorDetails",
  "csharp"
);
@@clientName(
  ProvisioningState,
  "DataProtectionBackupProvisioningState",
  "csharp"
);
@@clientName(RecoveryOption, "RecoverySetting", "csharp");
@@clientName(
  RecoveryPointCompletionState,
  "DataProtectionBackupRecoveryPointCompletionState",
  "csharp"
);
@@clientName(
  RecoveryPointDataStoreDetails,
  "RecoveryPointDataStoreDetail",
  "csharp"
);
@@clientName(RecoveryPointDataStoreDetails.expiryTime, "ExpireOn", "csharp");
@@clientName(
  RecoveryPointDataStoreDetails.id,
  "RecoveryPointDataStoreId",
  "csharp"
);
@@alternateType(RecoveryPointDataStoreDetails.id, uuid, "csharp");
@@clientName(RecoveryPointDataStoreDetails.metaData, "Metadata", "csharp");
@@clientName(
  RecoveryPointDataStoreDetails.rehydrationExpiryTime,
  "RehydrationExpireOn",
  "csharp"
);
@@clientName(
  RecoveryPointDataStoreDetails.type,
  "RecoveryPointDataStoreType",
  "csharp"
);
@@clientName(RecoveryPointDataStoreDetails.visible, "IsVisible", "csharp");
@@clientName(RehydrationPriority, "BackupRehydrationPriority", "csharp");
@@clientName(
  RehydrationStatus,
  "RecoveryPointDataStoreRehydrationStatus",
  "csharp"
);
@@clientName(RehydrationStatus.COMPLETED, "Completed", "csharp");
@@clientName(RehydrationStatus.DELETED, "Deleted", "csharp");
@@clientName(RehydrationStatus.FAILED, "Failed", "csharp");
@@clientName(
  RehydrationStatus.CREATE_IN_PROGRESS,
  "CreateInProgress",
  "csharp"
);
@@clientName(
  RehydrationStatus.DELETE_IN_PROGRESS,
  "DeleteInProgress",
  "csharp"
);
@@clientName(ResourceGuard, "ResourceGuardProperties", "csharp");
@@clientName(
  ResourceGuard.allowAutoApprovals,
  "IsAutoApprovalsAllowed",
  "csharp"
);
@@clientName(ResourceGuardOperation, "ResourceGuardOperationDetails", "csharp");
@@alternateType(
  ResourceGuardOperation.requestResourceType,
  armResourceType,
  "csharp"
);
@@clientName(ResourceGuardResource, "ResourceGuard", "csharp");
@@clientName(ResourceMoveDetails, "BackupVaultResourceMoveDetails", "csharp");
@@clientName(ResourceMoveDetails.completionTimeUtc, "CompleteOn", "csharp");
@@clientName(ResourceMoveDetails.startTimeUtc, "StartOn", "csharp");
@@alternateType(ResourceMoveDetails.completionTimeUtc, utcDateTime, "csharp");
@@alternateType(ResourceMoveDetails.startTimeUtc, utcDateTime, "csharp");
@@clientName(ResourceMoveState, "BackupVaultResourceMoveState", "csharp");
@@clientName(ResourceMoveState.CommitTimedout, "CommitTimedOut", "csharp");
@@clientName(ResourceMoveState.PrepareTimedout, "PrepareTimedOut", "csharp");
@@alternateType(RestorableTimeRange.endTime, utcDateTime, "csharp");
@@alternateType(RestorableTimeRange.startTime, utcDateTime, "csharp");
@@clientName(
  RestoreJobRecoveryPointDetails.recoveryPointTime,
  "RecoverOn",
  "csharp"
);
@@clientName(
  RestoreJobRecoveryPointDetails.recoveryPointID,
  "recoveryPointId",
  "csharp"
);
@@clientName(
  RestoreTargetInfo.datasourceAuthCredentials,
  "DataSourceAuthCredentials",
  "csharp"
);
@@clientName(RestoreTargetInfo.datasourceInfo, "DataSourceInfo", "csharp");
@@clientName(
  RestoreTargetInfo.datasourceSetInfo,
  "DataSourceSetInfo",
  "csharp"
);
@@clientName(RestoreTargetInfoBase.recoveryOption, "RecoverySetting", "csharp");
@@alternateType(RestoreTargetInfoBase.restoreLocation, azureLocation, "csharp");
@@clientName(RetentionTag, "DataProtectionBackupRetentionTag", "csharp");
@@clientName(ScheduleBasedBackupCriteria.daysOfTheWeek, "DaysOfWeek", "csharp");
@@clientName(
  ScheduleBasedBackupCriteria.weeksOfTheMonth,
  "WeeksOfMonth",
  "csharp"
);
@@clientName(
  ScheduleBasedTriggerContext,
  "ScheduleBasedBackupTriggerContext",
  "csharp"
);
@@clientName(
  ScheduleBasedTriggerContext.taggingCriteria,
  "TaggingCriteriaList",
  "csharp"
);
@@clientName(SecretStoreResource, "SecretStoreResourceInfo", "csharp");
@@alternateType(SecretStoreResource.uri, url, "csharp");
// Cross-tenant read-projection variants (parity with the shared models above).
@@clientName(
  CrossTenantSecretStoreResource,
  "CrossTenantSecretStore",
  "csharp"
);
@@alternateType(CrossTenantSecretStoreResource.uri, url, "csharp");
@@clientName(
  CrossTenantBackupInstance.datasourceAuthCredentials,
  "DataSourceAuthCredentials",
  "csharp"
);
@@clientName(SecureScoreLevel, "BackupVaultSecureScoreLevel", "csharp");
@@clientName(SecuritySettings, "BackupVaultSecuritySettings", "csharp");
@@clientName(SoftDeleteSettings, "BackupVaultSoftDeleteSettings", "csharp");
@@clientName(SoftDeleteState, "BackupVaultSoftDeleteState", "csharp");
@@clientName(Status, "BackupInstanceProtectionStatus", "csharp");
@@clientName(StorageSetting, "DataProtectionBackupStorageSetting", "csharp");
@@clientName(StorageSetting.type, "StorageSettingType", "csharp");
@@clientName(StorageSetting.datastoreType, "DataStoreType", "csharp");
@@clientName(SupportedFeature, "BackupSupportedFeature", "csharp");
@@clientName(SyncBackupInstanceRequest, "BackupInstanceSyncContent", "csharp");
@@clientName(SyncType, "BackupInstanceSyncType", "csharp");
@@clientName(TaggingCriteria, "DataProtectionBackupTaggingCriteria", "csharp");
@@clientName(TargetDetails, "RestoreFilesTargetDetails", "csharp");
@@alternateType(
  TargetDetails.targetResourceArmId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(TargetDetails.url, url, "csharp");
@@clientName(TriggerBackupRequest, "AdhocBackupTriggerContent", "csharp");
@@clientName(TriggerBackupRequest.backupRuleOptions, "BackupRules", "csharp");
@@clientName(TriggerContext, "DataProtectionBackupTriggerContext", "csharp");
@@clientName(
  UnlockDeleteRequest,
  "DataProtectionUnlockDeleteContent",
  "csharp"
);
@@clientName(
  UnlockDeleteResponse,
  "DataProtectionUnlockDeleteResult",
  "csharp"
);
@@clientName(ValidateForBackupRequest, "AdhocBackupValidateContent", "csharp");
@@clientName(
  ValidateRestoreRequestObject,
  "BackupValidateRestoreContent",
  "csharp"
);
@@clientName(ValidationType, "BackupValidationType", "csharp");
@@clientName(WeekNumber, "DataProtectionBackupWeekNumber", "csharp");
@@clientName(
  ValidateForModifyBackupRequest,
  "ValidateForModifyBackupContent",
  "csharp"
);
@@clientName(
  CrossRegionRestoreJobRequest,
  "CrossRegionRestoreJobContent",
  "csharp"
);
@@clientName(
  FetchSecondaryRPsRequestParameters,
  "FetchSecondaryRPsRequestContent",
  "csharp"
);
@@clientName(ResumeProtectionRequest, "ResumeProtectionContent", "csharp");
@@clientName(StopProtectionRequest, "StopProtectionContent", "csharp");
@@clientName(SuspendBackupRequest, "SuspendBackupContent", "csharp");
@@clientName(
  CrossRegionRestoreJobsRequest,
  "CrossRegionRestoreJobsContent",
  "csharp"
);
@@clientName(
  DataProtectionOperationGroup.checkFeatureSupport,
  "CheckDataProtectionBackupFeatureSupport",
  "csharp"
);
@@clientName(
  DataProtectionOperationGroup.checkFeatureSupport::parameters.body,
  "content",
  "csharp"
);
@@clientName(
  BackupVaultsOperationGroup.checkNameAvailability,
  "CheckDataProtectionBackupVaultNameAvailability",
  "csharp"
);
@@clientName(
  BackupVaultsOperationGroup.checkNameAvailability::parameters.parameters,
  "content",
  "csharp"
);
@@clientName(
  FetchCrossRegionRestoreJobOperationGroup.get,
  "GetCrossRegionRestoreJob",
  "csharp"
);
@@clientName(
  FetchCrossRegionRestoreJobOperationGroup.get::parameters.parameters,
  "content",
  "csharp"
);
@@clientName(
  FetchCrossRegionRestoreJobsOperationGroup.list,
  "GetCrossRegionRestoreJobs",
  "csharp"
);
@@clientName(
  FetchCrossRegionRestoreJobsOperationGroup.list::parameters.parameters,
  "content",
  "csharp"
);
@@clientName(
  BackupInstancesExtensionRoutingOperationGroup.list,
  "GetDataProtectionBackupInstances",
  "csharp"
);
@@alternateType(
  BackupInstancesExtensionRoutingOperationGroup.list::parameters.resourceId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(
  BackupInstancesExtensionRoutingOperationGroup.list::parameters.resourceId,
  "scope",
  "csharp"
);
@@clientName(
  FetchSecondaryRecoveryPointsOperationGroup.list,
  "GetSecondaryRecoveryPoints",
  "csharp"
);
@@clientName(
  FetchSecondaryRecoveryPointsOperationGroup.list::parameters.parameters,
  "content",
  "csharp"
);
@@clientName(
  DppBaseResourceOperationGroup.getDefaultBackupSecurityPINRequestsObject,
  "GetDefaultBackupSecurityPinRequestsObject",
  "csharp"
);
@@clientName(
  DppBaseResourceOperationGroup.getBackupSecurityPINRequestsObjects,
  "GetBackupSecurityPinRequestsObjects",
  "csharp"
);
@@clientName(
  BackupInstancesOperationGroup.triggerCrossRegionRestore,
  "TriggerCrossRegionRestoreBackupInstance",
  "csharp"
);
@@clientName(
  BackupInstancesOperationGroup.validateCrossRegionRestore,
  "ValidateCrossRegionRestoreBackupInstance",
  "csharp"
);
@@clientName(BackupInstanceResources.find, "FindRestorableTimeRange", "csharp");
@@clientName(
  BackupInstanceResources.find::parameters.body,
  "content",
  "csharp"
);
@@clientName(
  BackupInstanceResources.resumeProtectionPreview::parameters.body,
  "content",
  "csharp"
);
@@clientName(
  BackupInstanceResources.stopProtection::parameters.body,
  "content",
  "csharp"
);
@@clientName(
  BackupInstanceResources.suspendBackups::parameters.body,
  "content",
  "csharp"
);
@@clientName(
  BackupInstanceResources.syncBackupInstance::parameters.body,
  "content",
  "csharp"
);
@@clientName(
  BackupInstanceResources.triggerRehydrate::parameters.body,
  "content",
  "csharp"
);
@@clientName(
  BackupInstanceResources.triggerRestore::parameters.body,
  "content",
  "csharp"
);
@@clientName(
  BackupInstanceResources.validateForModifyBackup::parameters.body,
  "content",
  "csharp"
);
@@clientName(
  BackupInstanceResources.validateForRestore::parameters.body,
  "content",
  "csharp"
);
@@clientName(BCDRSecurityLevel, "BcdrSecurityLevel", "csharp");

// Fix union type names to match old API surface (singular, not plural)
@@clientName(DataStoreTypes, "DataStoreType", "csharp");
@@clientName(StorageSettingStoreTypes, "StorageSettingStoreType", "csharp");
@@clientName(StorageSettingTypes, "StorageSettingType", "csharp");

// Fix model name to match old API surface
@@clientName(DppBaseResource, "ResourceGuardProtectedObjectData", "csharp");

// Fix operation names to match old API surface
@@clientName(
  BackupInstanceResources.adhocBackup,
  "TriggerAdhocBackup",
  "csharp"
);
@@clientName(
  BackupInstanceResources.triggerRehydrate,
  "TriggerRehydration",
  "csharp"
);
@@clientName(
  BackupInstanceResources.validateForRestore,
  "ValidateRestore",
  "csharp"
);
@@clientName(
  BackupVaultResources.validateForBackup,
  "ValidateAdhocBackup",
  "csharp"
);
@@clientName(BackupVaultResources.trigger, "TriggerExportJob", "csharp");
@@clientName(
  DeletedBackupVaultResource,
  "DataProtectionDeletedBackupVault",
  "csharp"
);
@@clientName(
  DeletedBackupVault,
  "DataProtectionDeletedBackupVaultProperties",
  "csharp"
);
@@clientName(
  ResourceGuards.getDefaultDeleteResourceGuardProxyRequestsObject,
  "GetDeleteResourceGuardProxyObject",
  "csharp"
);
@@clientName(
  ResourceGuards.getDeleteResourceGuardProxyRequestsObjects,
  "GetDeleteResourceGuardProxyObjects",
  "csharp"
);
@@clientName(
  DppBaseResourceOperationGroup.getDefaultDisableSoftDeleteRequestsObject,
  "GetDisableSoftDeleteObject",
  "csharp"
);
@@clientName(
  DppBaseResourceOperationGroup.getDisableSoftDeleteRequestsObjects,
  "GetDisableSoftDeleteObjects",
  "csharp"
);
@@clientName(
  DppBaseResourceOperationGroup.getDefaultUpdateProtectedItemRequestsObject,
  "GetUpdateProtectedItemObject",
  "csharp"
);
@@clientName(
  DppBaseResourceOperationGroup.getUpdateProtectedItemRequestsObjects,
  "GetUpdateProtectedItemObjects",
  "csharp"
);
@@clientName(
  DppBaseResourceOperationGroup.getDefaultUpdateProtectionPolicyRequestsObject,
  "GetUpdateProtectionPolicyObject",
  "csharp"
);
@@clientName(
  DppBaseResourceOperationGroup.getUpdateProtectionPolicyRequestsObjects,
  "GetUpdateProtectionPolicyObjects",
  "csharp"
);
@@clientName(
  DppBaseResourceOperationGroup.getDefaultDeleteProtectedItemRequestsObject,
  "GetDeleteProtectedItemObject",
  "csharp"
);
@@clientName(
  DppBaseResourceOperationGroup.getDeleteProtectedItemRequestsObjects,
  "GetDeleteProtectedItemObjects",
  "csharp"
);
@@clientName(
  DppBaseResourceOperationGroup.getDefaultBackupSecurityPINRequestsObject,
  "GetBackupSecurityPinObject",
  "csharp"
);
@@clientName(
  DppBaseResourceOperationGroup.getBackupSecurityPINRequestsObjects,
  "GetBackupSecurityPinObjects",
  "csharp"
);
@@usage(UserFacingWarningDetail, Usage.input | Usage.output, "csharp");
@@clientName(
  ResourceDeletionInfo,
  "DataProtectionResourceDeletionInfo",
  "csharp"
);
@@clientName(UserFacingWarningDetail.warning, "WarningDetails", "csharp");
@@clientName(InnerError, "DataProtectionBackupInnerError", "csharp");
@@clientName(UserFacingError, "DataProtectionBackupUserFacingError", "csharp");

// Fix ResourceGuard operation names to match old API surface
@@clientName(ResourceGuardResources.patch, "Update", "csharp");
@@clientName(
  ResourceGuardResources.patch::parameters.properties,
  "patch",
  "csharp"
);

// Below is the workaround for C# code generation to produce the correct class inheritance hierarchy for BackupFindRestorableTimeRangeResult.
/**
 * List Restore Ranges Response
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "Composition is used here to reuse common resource model."
model BackupFindRestorableTimeRangesResponse
  extends Azure.ResourceManager.CommonTypes.Resource {
  ...OmitProperties<
    AzureBackupFindRestorableTimeRangesResponseResource,
    "id" | "name" | "type" | "systemData"
  >;
}
@@usage(
  BackupFindRestorableTimeRangesResponse,
  Usage.input | Usage.output,
  "csharp"
);
@@alternateType(
  AzureBackupFindRestorableTimeRangesResponseResource,
  BackupFindRestorableTimeRangesResponse,
  "csharp"
);
@@clientName(
  BackupFindRestorableTimeRangesResponse,
  "BackupFindRestorableTimeRangeResult",
  "csharp"
);

// CSharp SDK: Preserve API compatibility — output-only models were previously round-trip
@@usage(DeletionInfo, Usage.input, "csharp");
@@usage(ProtectionStatusDetails, Usage.input, "csharp");
@@usage(JobExtendedInfo, Usage.input, "csharp");
@@usage(JobSubTask, Usage.input, "csharp");
@@usage(RestoreJobRecoveryPointDetails, Usage.input, "csharp");

// CSharp SDK: cross-tenant restore response models — satisfy csharp-model-suffix (Response -> Result)
@@clientName(
  CrossTenantVaultMappingStatusResponse,
  "CrossTenantVaultMappingStatusResult",
  "csharp"
);
@@clientName(
  CrossTenantOperationResultAcceptedResponse,
  "CrossTenantOperationResultAcceptedResult",
  "csharp"
);

// CSharp SDK: cross-tenant restore request models — satisfy csharp-model-suffix (Request -> Content)
@@clientName(
  CrossTenantVaultMappingRemoveRequest,
  "CrossTenantVaultMappingRemoveContent",
  "csharp"
);

// Preserve the GA resource names when their models are reused on cross-tenant routes.
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Temporarily disambiguate C# resources that share response models with cross-tenant proxies while preserving GA names."
@@clientOption(
  AzureBackupJobResources.get,
  "resource-name",
  "DataProtectionBackupJob",
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Temporarily disambiguate C# resources that share response models with cross-tenant proxies while preserving GA names."
@@clientOption(
  AzureBackupRecoveryPointResources.get,
  "resource-name",
  "DataProtectionBackupRecoveryPoint",
  "csharp"
);

// Give safe-flattening a descriptive C# wrapper name; the wire envelope is unchanged.
@@clientName(
  CrossTenantVaultMappingRemoveRequest.properties,
  "ResourceGuardOperations",
  "csharp"
);
@@alternateType(
  CrossTenantVaultMappingProperties.sourceTenantId,
  uuid,
  "csharp"
);

@@clientName(
  DppCrossTenantVaultMappingStatus.check,
  "CheckCrossTenantVaultMappingStatus",
  "csharp"
);
@@clientName(
  RestorableTimeRangesFromDppCrossTenantVault.find,
  "FindRestorableTimeRanges",
  "csharp"
);
@@clientName(
  RestoresFromDppCrossTenantVault.trigger,
  "TriggerRestore",
  "csharp"
);
@@clientName(
  ValidateRestoreFromDppCrossTenantVault.trigger,
  "ValidateRestore",
  "csharp"
);

// Name each proxy route independently of its shared source-vault response model.
@@clientName(
  CrossTenantBackupInstanceResource,
  "CrossTenantBackupInstanceData",
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Temporarily disambiguate C# proxy resources that share source-vault response models."
@@clientOption(
  BackupInstanceFromDppCrossTenantVault.get,
  "resource-name",
  "CrossTenantBackupInstance",
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Temporarily disambiguate C# proxy resources that share source-vault response models."
@@clientOption(
  JobFromDppCrossTenantVault.get,
  "resource-name",
  "CrossTenantBackupJob",
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Temporarily disambiguate C# proxy resources that share source-vault response models."
@@clientOption(
  RecoveryPointFromDppCrossTenantVault.get,
  "resource-name",
  "CrossTenantBackupRecoveryPoint",
  "csharp"
);

// Replace TypeSpec-authoring notes with customer-facing SDK documentation for cross-tenant read models.
@@clientDoc(
  CrossTenantSecretStoreResource,
  "Secret store resource details for a cross-tenant backup instance.",
  DocumentationMode.replace,
  "csharp"
);
@@clientDoc(
  CrossTenantAuthCredentials,
  "Base class for authentication credentials associated with a cross-tenant backup instance.",
  DocumentationMode.replace,
  "csharp"
);
@@clientDoc(
  CrossTenantSecretStoreBasedAuthCredentials,
  "Secret store based authentication credentials for a cross-tenant backup instance.",
  DocumentationMode.replace,
  "csharp"
);
@@clientDoc(
  CrossTenantSecretStoreBasedAuthCredentials.secretStoreResource,
  "Secret store resource details.",
  DocumentationMode.replace,
  "csharp"
);
@@clientDoc(
  CrossTenantBackupInstance,
  "Properties of a backup instance accessed through a cross-tenant vault mapping.",
  DocumentationMode.replace,
  "csharp"
);
@@clientDoc(
  CrossTenantBackupInstanceResource,
  "Backup instance resource accessed through a cross-tenant vault mapping.",
  DocumentationMode.replace,
  "csharp"
);
@@clientName(
  Microsoft.DataProtection.ResourcePropertiesObjectType,
  "BackupResourcePropertiesType",
  "csharp"
);
