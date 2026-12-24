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
  UnifiedResilienceItemGoalRequirement.required,
  "IsZonalResiliencyRequired",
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

// Keep writable PUT payloads separate in JavaScript without changing the ARM resource schemas.
/** Writable content for creating or replacing a resiliency agent conversation. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentConversationCreateOrUpdateContent {
  /** The writable properties of the conversation. */
  properties?: ResiliencyAgentConversationCreateOrUpdateProperties;
}

/** Properties accepted when creating or replacing a resiliency agent conversation. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentConversationCreateOrUpdateProperties {
  ...ResiliencyAgentConversationUpdateProperties;

  /** Seed items accepted on create or replace and omitted from resource reads. */
  @maxItems(20)
  @identifiers(#[])
  items?: CreateOrUpdate<ResiliencyAgentConversationItem>[];
}

/** Writable content for creating or replacing a resiliency agent response. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentResponseCreateOrUpdateContent {
  /** The writable properties of the response. */
  properties?: CreateOrUpdate<ResiliencyAgentResponseProperties>;
}

@@alternateType(
  ResiliencyAgentConversations.createOrUpdate::parameters.resource,
  ResiliencyAgentConversationCreateOrUpdateContent,
  "javascript"
);

@@alternateType(
  ResiliencyAgentResponses.createOrUpdate::parameters.resource,
  ResiliencyAgentResponseCreateOrUpdateContent,
  "javascript"
);

// The agent contract continues listItems paging with POST at nextLink.
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "The agent base type contract continues listItems paging with POST at nextLink."
@@Azure.ClientGenerator.Core.Legacy.nextLinkVerb(
  ResiliencyAgentConversations.listItems,
  "POST"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "The agent base type contract continues listItems paging with POST at nextLink."
@@Azure.ClientGenerator.Core.Legacy.nextLinkVerb(
  ResiliencyAgentResponses.listItems,
  "POST"
);

// CSharp: AZC0031 — *Definition is reserved
@@clientName(
  ResiliencyAgentDefinition,
  "ResiliencyAgentModelSettings",
  "csharp"
);
@@clientName(
  ResiliencyAgentDefinition.modelDeploymentRef,
  "modelDeploymentReference",
  "csharp"
);
@@clientName(
  ResiliencyAgentConversationResource,
  "ResiliencyAgentConversation",
  "csharp"
);
// CSharp: AZC0030 — *Response -> *Result
@@clientName(
  ResiliencyAgentResponseResource,
  "ResiliencyAgentResult",
  "csharp"
);
@@clientName(
  ResiliencyAgentConversationFileResource,
  "ResiliencyAgentConversationFile",
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Keep PATCH metadata under Properties so the update shape mirrors the resource."
@@clientOption(
  ResiliencyAgentConversationUpdateProperties,
  "disable-safe-flatten",
  true,
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Keep PATCH metadata under Properties so the update shape mirrors the resource."
@@clientOption(
  ResiliencyAgentResponseUpdateProperties,
  "disable-safe-flatten",
  true,
  "csharp"
);
@@alternateType(
  ResiliencyAgentConversationFileResource.etag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(AgentIdentity.id, Azure.Core.uuid, "csharp");
