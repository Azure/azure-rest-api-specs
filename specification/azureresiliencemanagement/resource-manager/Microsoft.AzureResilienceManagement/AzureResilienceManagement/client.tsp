import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.AzureResilienceManagement;
using Azure.Core;
using Azure.ResourceManager;
using TypeSpec.Versioning;

// Go
@@clientName(WorkloadType.SapAseInAzureVm, "SAPASEInAzureVM", "go");
@@clientName(WorkloadType.SapHanaInAzureVm, "SAPHANAInAzureVM", "go");
@@clientName(IsoDuration, "ISODuration", "go");

@@clientName(
  Microsoft.AzureResilienceManagement,
  "ResilienceManagementClient",
  "python"
);

@@clientName(DrillResource, "DrillTarget", "csharp");
@@clientName(DrillRunResource, "DrillRunTarget", "csharp");
@@clientName(RecoveryJobResource, "RecoveryJobTarget", "csharp");
@@clientName(ChaosJobResource, "ChaosJobTarget", "csharp");

// CSharp: AZC0030 — *Request -> *Content
@@clientName(DrillRunFailoverRequest, "DrillRunFailoverContent", "csharp");
@@clientName(DrillRunReprotectRequest, "DrillRunReprotectContent", "csharp");
@@clientName(DrillEndRequest, "DrillEndContent", "csharp");
@@clientName(FailoverRequest, "ResilienceManagementFailoverContent", "csharp");
@@clientName(
  AddOrUpdateResourcesRequest,
  "AddOrUpdateResourcesContent",
  "csharp"
);
@@clientName(DrillStartRequest, "DrillStartContent", "csharp");
@@clientName(
  FetchRecoveryPointsRequest,
  "FetchRecoveryPointsContent",
  "csharp"
);
@@clientName(DrillRunAddNotesRequest, "DrillRunAddNotesContent", "csharp");
@@clientName(RecommendCapacityRequest, "RecommendCapacityContent", "csharp");
@@clientName(RecoveryActionRequest, "RecoveryActionContent", "csharp");
@@clientName(
  TestFailoverCleanupRequest,
  "TestFailoverCleanupContent",
  "csharp"
);
@@clientName(ReprotectRequest, "ReprotectContent", "csharp");
@@clientName(
  ValidateForOperationRequest,
  "ValidateForOperationContent",
  "csharp"
);
@@clientName(UpdateGoalResourceRequest, "UpdateGoalResourceContent", "csharp");
@@clientName(MarkAsCompleteRequest, "MarkAsCompleteContent", "csharp");
@@clientName(
  UpdateRecoveryResourcesRequest,
  "UpdateRecoveryResourcesContent",
  "csharp"
);
@@clientName(
  ValidateForExecutionRequest,
  "ValidateForExecutionContent",
  "csharp"
);
@@clientName(
  DrillRunTestFailoverCleanupRequest,
  "DrillRunTestFailoverCleanupContent",
  "csharp"
);
@@clientName(
  DrillRunTestFailoverRequest,
  "DrillRunTestFailoverContent",
  "csharp"
);
@@clientName(
  ListReportDownloadUrlRequest,
  "ListReportDownloadUrlContent",
  "csharp"
);

// CSharp: AZC0030 — *Response -> *Result
@@clientName(
  RecoveryPlanActionBaseResponse,
  "RecoveryPlanActionBaseResult",
  "csharp"
);
@@clientName(
  ValidateForRecoveryOperationBaseResponse,
  "ValidateForRecoveryOperationBaseResult",
  "csharp"
);
@@clientName(
  UpdateRecoveryResourcesResponse,
  "UpdateRecoveryResourcesResult",
  "csharp"
);
@@clientName(
  ListReportDownloadUrlResponse,
  "ListReportDownloadUrlResult",
  "csharp"
);

// CSharp: AZC0030 — *Url -> *Uri
@@clientName(
  ListReportDownloadUrlResponse.downloadUrl,
  "downloadUri",
  "csharp"
);

// CSharp: AZC0032 — *Data is reserved (collides with auto-generated *Data POCOs)
@@clientName(GoalsData, "ResilienceManagementGoalsInfo", "csharp");
@@clientName(
  RecommendationsHighAvailabilityData,
  "RecommendationsHighAvailabilityInfo",
  "csharp"
);

// These three are reference/content models and must not use the *Resource suffix.
@@clientName(IncludeOrUpdateResource, "IncludeOrUpdateContent", "csharp");
@@clientName(MoboBrokerResource, "ManagedBrokerTarget", "csharp");
@@clientName(ServiceLevelResource, "ServiceLevelTarget", "csharp");

@@clientName(RBACState, "ResilienceManagementRbacState", "csharp");
@@clientName(RBACSetupMode, "ResilienceManagementRbacSetupMode", "csharp");
@@clientName(VMPresent, "ZonalDrillVmPresence", "csharp");
@@clientName(HAStatus, "DrillResourceHighAvailabilityStatus", "csharp");
@@clientName(
  ProvisioningState,
  "ResilienceManagementProvisioningState",
  "csharp"
);
@@clientName(ErrorDetails, "ResilienceManagementErrorDetail", "csharp");
@@clientName(SystemMetadata, "DrillSystemMetadata", "csharp");
@@clientName(ActionTask, "ResilienceManagementActionTask", "csharp");
@@clientName(ResourceLists, "DrillResourcesList", "csharp");
@@clientName(
  SolutionDisplayName,
  "ResilienceManagementSolutionDisplayName",
  "csharp"
);
@@alternateType(MoboBrokerResource.id, armResourceIdentifier, "csharp");
@@clientName(
  RecoveryResourceProperties.needsAttention,
  "IsAttentionRequired",
  "csharp"
);
@@clientName(
  RecoveryConfigProfileProperties.needsAttention,
  "IsAttentionRequired",
  "csharp"
);
@@clientName(DrillRunAddNotesRequest.timestamp, "RecordedOn", "csharp");
@@alternateType(
  RecoveryResourceProperties.resourceLocation,
  azureLocation,
  "csharp"
);
@@alternateType(
  ResourceProtectionSolutionSettings.activeLocation,
  azureLocation,
  "csharp"
);
@@alternateType(
  ResourceProtectionSolutionSettings.activeLocations,
  azureLocation[],
  "csharp"
);
@@alternateType(ProtectedItemDetails.location, azureLocation, "csharp");
@@alternateType(
  ProtectedItemDetails.recoveryLocations,
  azureLocation[],
  "csharp"
);
@@alternateType(TargetEnvironment.targetLocations, azureLocation[], "csharp");
@@alternateType(TargetScope.location, azureLocation, "csharp");
@@clientName(
  ForceInclusionAndUpdate,
  "DrillResourceForceInclusionState",
  "csharp"
);
@@clientName(
  AssociatedIdentity,
  "ResilienceManagementAssociatedIdentity",
  "csharp"
);
@@clientName(GoalResource, "GoalMembers", "csharp");
@@clientName(RecoveryResource, "RecoveryMembers", "csharp");
@@clientName(Drill, "ResilienceManagementDrill", "csharp");
@@clientName(Enrollment, "UsagePlanEnrollment", "csharp");
@@clientName(GoalType, "ResilienceManagementGoalType", "csharp");
@@clientName(MembershipType, "ResilienceManagementMembershipType", "csharp");
@@clientName(JobStatus, "ResilienceManagementJobStatus", "csharp");

@@clientName(AttentionReason, "DrillAttentionReason", "csharp");
@@clientName(AttestationState, "GoalResourceAttestationState", "csharp");
@@clientName(AutoFailover, "DrillRunAutoFailover", "csharp");
@@clientName(CommentType, "ResilienceManagementJobCommentType", "csharp");
@@clientName(ConfirmationStatus, "GoalResourceConfirmationStatus", "csharp");
@@clientName(EnrollmentProperties, "UsagePlanEnrollmentProperties", "csharp");
@@clientName(ExclusionReason, "GoalResourceExclusionReason", "csharp");
@@clientName(ExclusionState, "GoalResourceExclusionState", "csharp");
@@clientName(ExecutionReadinessState, "DrillExecutionReadinessState", "csharp");
@@clientName(ExecutionState, "DrillExecutionState", "csharp");
@@clientName(ExtensionObjectState, "DrillExtensionObjectState", "csharp");
@@clientName(
  FailoverDirectionTypes,
  "ResilienceManagementFailoverDirection",
  "csharp"
);
@@clientName(
  FailoverRequestProperties,
  "ResilienceManagementFailoverProperties",
  "csharp"
);
@@clientName(FailoverState, "RecoveryResourceFailoverState", "csharp");
@@clientName(InitialConfig, "DrillInitialConfig", "csharp");
@@clientName(
  JobAdditionalDetail,
  "ResilienceManagementJobAdditionalDetail",
  "csharp"
);
@@clientName(JobErrorInfo, "ResilienceManagementJobErrorInfo", "csharp");
@@clientName(JobExtendedInfo, "ResilienceManagementJobExtendedInfo", "csharp");
@@clientName(JobProperties, "ResilienceManagementJobProperties", "csharp");
@@clientName(
  JobResourceProperties,
  "ResilienceManagementJobResourceProperties",
  "csharp"
);
@@clientName(JobRetryDetails, "ResilienceManagementJobRetryDetails", "csharp");
@@clientName(JobTaskDetail, "ResilienceManagementJobTaskDetail", "csharp");
@@clientName(JobTriggeredBy, "ResilienceManagementJobTriggeredBy", "csharp");
@@clientName(JobUserComment, "ResilienceManagementJobUserComment", "csharp");
@@clientName(LastRunProperties, "DrillLastRunProperties", "csharp");
@@clientName(
  OperationQualificationDetails,
  "RecoveryOperationQualificationDetails",
  "csharp"
);
@@clientName(
  QualificationState,
  "RecoveryResourceQualificationState",
  "csharp"
);
@@clientName(
  ReasonForRequestingConfirmation,
  "GoalResourceConfirmationReason",
  "csharp"
);
@@clientName(ReportStageStatus, "DrillReportStageStatus", "csharp");
@@clientName(
  ResiliencyProperties,
  "GoalResourceResiliencyProperties",
  "csharp"
);
@@clientName(ResourceTypeCategories, "DrillResourceTypeCategory", "csharp");
@@clientName(SkuDetails, "ResourceFeasibilitySkuDetails", "csharp");
@@clientName(SupportedVerbsForStage, "DrillRunStageSupportedVerbs", "csharp");
@@clientName(UserConfirmationItem, "GoalResourceUserConfirmation", "csharp");
@@clientName(UserConsent, "RecoveryActionUserConsent", "csharp");
@@clientName(BackupType, "RecoveryPointBackupType", "csharp");
@@clientName(DrillRunOperationVerbs, "DrillRunOperationVerb", "csharp");
@@clientName(DrillRunSubtasks, "DrillRunStage", "csharp");
@@clientName(DrillRunTasks, "DrillRunTask", "csharp");
@@clientName(RecoveryOperationNames, "RecoveryOperationName", "csharp");
@@clientName(
  ResourceTypeCategories.AzureSiteRecoveryVMsPresent,
  "AzureSiteRecoveryVmsPresent",
  "csharp"
);

@@clientName(
  AttentionReason.monitoringSourceNotConfigured,
  "IsMonitoringSourceNotConfigured",
  "csharp"
);
@@clientName(
  GoalAssignmentProperties.requireZonalResiliency,
  "IsZonalResiliencyRequired",
  "csharp"
);
@@clientName(
  GoalAssignmentProperties.requireRegionalResiliency,
  "IsRegionalResiliencyRequired",
  "csharp"
);
@@clientName(
  UnifiedResilienceItemGoalRequirement.required,
  "IsRequired",
  "csharp"
);

#suppress "@azure-tools/typespec-client-generator-core/client-option" "The SDK preserves its flattened compatibility getters over these distinct objects."
@@clientOption(
  UnifiedResilienceItemGoalRequirement,
  "disable-safe-flatten",
  true,
  "csharp"
);

@@alternateType(
  ResourceFeasibilityReview.resourceType,
  armResourceType,
  "csharp"
);
// The current drill hierarchy copies this property from the legacy model.
@@alternateType(
  LegacyDrillResourceProperties.resourceType,
  armResourceType,
  "csharp"
);

// JavaScript SDK: use an update-specific model for RecoveryPlans.update.
// RecoveryPlans.update is an ArmResourcePatch operation, but the modular JavaScript
// emitter surfaces the full RecoveryPlanProperties on the PATCH body, exposing
// server-side read-only and create-only fields (provisioningState, planType,
// planState, latestFailoverStatus, latestValidationStatus, errorDetails) that
// callers cannot set. The standalone models below mirror the generated PATCH body
// (RecoveryPlanUpdate / RecoveryPlanPropertiesUpdate) and are substituted only for
// JavaScript so the update payload contains just the updatable fields.
// TODO: Remove this once the template has been updated to CustomPatch.

@doc("Properties of the recovery orchestration plan that can be updated.")
model RecoveryPlanUpdateProperties {
  @doc("A description of the recovery orchestration plan.")
  @minLength(5)
  @maxLength(50)
  planDescription?: string;

  @doc("Settings for the recovery orchestration groups associated with the recovery orchestration plan.")
  recoveryGroupsSetting?: RecoveryGroupsSetting;
}

@doc("Represents a recovery orchestration plan resource in the Azure Resilience Management provider namespace.")
model RecoveryPlanUpdate {
  @doc("The managed service identities assigned to this resource.")
  identity?: CommonTypes.ManagedServiceIdentity;

  @doc("The resource-specific properties for this resource.")
  properties?: RecoveryPlanUpdateProperties;
}

#suppress "deprecated" "The legacy RecoveryPlans update operation must retain the existing JavaScript PATCH body customization in the retired API versions."
@@alternateType(
  Microsoft.AzureResilienceManagement.RecoveryPlansOld.update::parameters.properties,
  RecoveryPlanUpdate,
  "javascript"
);

@@alternateType(
  Microsoft.AzureResilienceManagement.RecoveryPlans.update::parameters.properties,
  RecoveryPlanUpdate,
  "javascript"
);

// Keep JavaScript request types separate from the required read-only profile response fields.
@added(Versions.v2026_11_30_preview)
@doc("The writable properties for creating or replacing a recovery configuration profile.")
model RecoveryConfigProfileCreateOrUpdateProperties {
  ...PickProperties<
    RecoveryConfigProfileProperties,
    "targetScope" | "workloadConfig" | "recoveryPointPolicy"
  >;
}

@added(Versions.v2026_11_30_preview)
@doc("The request body for creating or replacing a recovery configuration profile.")
model RecoveryConfigProfileCreateOrUpdate {
  @doc("The resource-specific properties.")
  properties: RecoveryConfigProfileCreateOrUpdateProperties;
}

@added(Versions.v2026_11_30_preview)
@doc("The writable recovery configuration profile properties that can be updated.")
model RecoveryConfigProfileUpdateProperties
  is OptionalProperties<RecoveryConfigProfileCreateOrUpdateProperties>;

@added(Versions.v2026_11_30_preview)
@doc("The request body for updating a recovery configuration profile.")
model RecoveryConfigProfileUpdate {
  @doc("The resource-specific properties.")
  properties?: RecoveryConfigProfileUpdateProperties;
}

@@alternateType(
  Microsoft.AzureResilienceManagement.RecoveryConfigProfiles.createOrUpdate::parameters.resource,
  RecoveryConfigProfileCreateOrUpdate,
  "javascript"
);

@@alternateType(
  Microsoft.AzureResilienceManagement.RecoveryConfigProfiles.update::parameters.properties,
  RecoveryConfigProfileUpdate,
  "javascript"
);

@@alternateType(
  Microsoft.AzureResilienceManagement.RecoveryConfigProfiles.update::parameters.properties,
  RecoveryConfigProfileUpdate,
  "csharp"
);

// Include multi-level discriminated database workload configs for C# generation.
// Workaround for https://github.com/Azure/typespec-azure/issues/6491.
// Remove after upgrading to a client generator core that discovers the database hierarchy without explicit usage.
// Related SDK discriminator workarounds: https://github.com/microsoft/typespec/issues/12905.
@@usage(DatabaseRecoveryConfig, Usage.input | Usage.output, "csharp");
@@usage(
  SqlDatabaseInAzureVmRecoveryConfig,
  Usage.input | Usage.output,
  "csharp"
);
@@usage(SapHanaInAzureVmRecoveryConfig, Usage.input | Usage.output, "csharp");
@@usage(SapAseInAzureVmRecoveryConfig, Usage.input | Usage.output, "csharp");
@@usage(OracleInAzureVmRecoveryConfig, Usage.input | Usage.output, "csharp");

// C#-scoped naming adjustments for 2026-11-30-preview recovery config profile types.
@@clientName(WorkloadConfig, "WorkloadConfiguration", "csharp");
@@clientName(VmRecoveryConfig, "VmRecoveryConfiguration", "csharp");
@@clientName(
  FileShareRecoveryConfig,
  "FileShareRecoveryConfiguration",
  "csharp"
);
@@clientName(DatabaseRecoveryConfig, "DatabaseRecoveryConfiguration", "csharp");
@@clientName(
  SqlDatabaseInAzureVmRecoveryConfig,
  "SqlDatabaseInAzureVmRecoveryConfiguration",
  "csharp"
);
@@clientName(
  SapHanaInAzureVmRecoveryConfig,
  "SapHanaInAzureVmRecoveryConfiguration",
  "csharp"
);
@@clientName(
  SapAseInAzureVmRecoveryConfig,
  "SapAseInAzureVmRecoveryConfiguration",
  "csharp"
);
@@clientName(
  OracleInAzureVmRecoveryConfig,
  "OracleInAzureVmRecoveryConfiguration",
  "csharp"
);
@@clientName(RecoveryConfigProfile, "RecoveryConfigurationProfile", "csharp");
@@clientName(
  RecoveryConfigProfileProperties,
  "RecoveryConfigurationProfileProperties",
  "csharp"
);
@@clientName(
  RecoveryConfigProfileAssociation,
  "RecoveryConfigurationProfileAssociation",
  "csharp"
);
@@clientName(RecoveryConfigProfiles, "RecoveryConfigurationProfiles", "csharp");
@@clientName(
  RecoveryConfigProfileUpdate,
  "RecoveryConfigurationProfilePatch",
  "csharp"
);
@@clientName(
  RecoveryConfigProfileUpdateProperties,
  "RecoveryConfigurationProfileUpdateProperties",
  "csharp"
);
@@clientName(
  RecoveryConfigProfileProperties.workloadConfig,
  "workloadConfiguration",
  "csharp"
);
@@clientName(
  EffectiveConfiguration.workloadConfig,
  "workloadConfiguration",
  "csharp"
);
@@clientName(
  RecoveryConfigProfile.name,
  "recoveryConfigurationProfileName",
  "csharp"
);
@@clientName(
  RecoveryConfigProfileAssociation.recoveryConfigProfileId,
  "recoveryConfigurationProfileId",
  "csharp"
);
@@clientName(
  CyberResiliencyResourceProperties.recoveryConfigProfileId,
  "recoveryConfigurationProfileId",
  "csharp"
);
@@clientName(
  CyberResiliencyGroupProperties.recoveryConfigProfileAssociations,
  "recoveryConfigurationProfileAssociations",
  "csharp"
);
@@clientName(RecoveryType.CreateNewVM, "CreateNewVm", "csharp");
@@clientName(CopyOptions, "FileShareRecoveryCopyOption", "csharp");
@@clientName(FileShareRecoveryConfig.copyOptions, "CopyOption", "csharp");
@@clientName(OverwriteOptions, "DatabaseOverwriteOption", "csharp");
@@clientName(RecoveryPointPolicy.backupType, "backupTypes", "csharp");
@@clientName(TargetResourceSpec, "TargetResourceSpecification", "csharp");

// Each model selects one group or resource, not a collection. Singular selection
// names avoid list-of-lists semantics from the service's plural Input names.
@@clientName(RecoveryGroupsInput, "RecoveryGroupSelection", "csharp");
@@clientName(RecoveryResourcesInput, "RecoveryResourceSelection", "csharp");

// The service constrains these selectors to GUID strings. Map them to Guid in
// C# so callers cannot supply malformed identifiers; JSON remains a string.
@@alternateType(RecoveryGroupsInput.recoveryGroupId, uuid, "csharp");
// Resource selectors have the same GUID contract as group selectors, not ARM IDs.
@@alternateType(RecoveryResourcesInput.recoveryResourceId, uuid, "csharp");
// The service's string-derived scalar otherwise produces IList<string> even
// though every element is a recovery resource GUID.
@@alternateType(
  RecoveryResourcePolicySet.recoveryResourceIds,
  uuid[],
  "csharp"
);
// Result identifiers correlate with the typed request selectors and must not
// revert to plain strings merely because they occur in a response.
@@alternateType(RecoveryPointDetails.recoveryResourceId, uuid, "csharp");
@@alternateType(RecoveryPointDetails.recoveryGroupId, uuid, "csharp");

// A point-in-time restore target is not an existing recovery point's creation
// time. Distinct C# names prevent confusing these two timestamp meanings.
// The service's pointInTime and recoveryPointTime wire keys remain unchanged.
@@clientName(RecoveryResourcesInput.pointInTime, "PointInTimeOn", "csharp");
@@clientName(
  RecoveryPointDetails.recoveryPointTime,
  "RecoveryPointOn",
  "csharp"
);

// The backup service returns known threat statuses. A plain string forces callers
// to hard-code case-sensitive values when filtering recovery points for restore.
@@alternateType(
  RecoveryPointDetails.threatStatus,
  Customizations.RecoveryPointThreatStatus,
  "csharp"
);

// Keep this C# alternate type outside the service namespace so the known values
// do not introduce new schemas into every version's OpenAPI documents.
namespace Customizations {
  /** The threat status of a recovery point, as reported by the backup service. */
  union RecoveryPointThreatStatus {
    string,

    /** The threat status is unknown. */
    Unknown: "Unknown",

    /** The recovery point is healthy. */
    Healthy: "Healthy",

    // The service's mixed-case wire spelling is not .NET's single-word casing.
    /** The recovery point is unhealthy. */
    Unhealthy: "UnHealthy",

    /** The recovery point has warning-level threats. */
    Warning: "Warning",

    /** The threat status is not available. */
    NotAvailable: "NotAvailable",
  }
}
