import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";
import "@typespec/versioning";

using TypeSpec.Http;
using TypeSpec.Rest;
using Azure.ClientGenerator.Core;
using Azure.Core;
using Azure.ResourceManager;
using TypeSpec.Versioning;
using Microsoft.Migrate;

@@clientName(Microsoft.Migrate, "MigrateWavesMgmtClient", "python");

// JavaScript SDK visibility workaround:
// For write operations whose body models contain server-side read-only properties,
// provide write-specific models that omit those fields so SDK users see a clean API.
// Pattern: https://github.com/Azure/azure-rest-api-specs/pull/42784

#suppress "@azure-tools/typespec-azure-resource-manager/missing-operations-endpoint" "Operations API is defined in a separate spec for Microsoft.Migrate namespace"
namespace Microsoft.Migrate {
  // ===== Task create-specific models =====
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Write-specific model intentionally omits server-side read-only fields including provisioningState"
  @doc("Task properties for create operations, omitting server-side read-only fields (taskType, isEditable, completionDate, provisioningState).")
  model TaskPropertiesCreate {
    @doc("associated Wave Id")
    scopeId: armResourceIdentifier<[
      {
        type: "Microsoft.Migrate/migrateProjects/waves";
      },
      {
        type: "Microsoft.Migrate/migrateProjects/migrationEntities";
      },
      {
        type: "Microsoft.Migrate/migrateProjects/migrationEntityGroups";
      }
    ]>;

    @doc("Task Stage")
    stage?: string;

    @doc("Task Dislay Name ")
    displayName: string;

    @doc("Task Status")
    status: string;

    @doc("Task Scope")
    scope: TaskScope;

    @doc("Task Description")
    description?: string;
  }

  @parentResource(MigrateProject)
  @doc("Task resource for create operations.")
  model TaskCreate is ProxyResource<TaskPropertiesCreate> {
    @doc("Task ARM name")
    @key("taskName")
    @segment("tasks")
    @path
    @pattern("^[^<>&:\\?/#]{1,260}$")
    name: string;

    ...EntityTagProperty;
  }
}

// Go acronym naming customizations.
@@clientName(
  MigrationEntityProperties.partnerResourceArmId,
  "PartnerResourceARMID",
  "go"
);
@@clientName(
  MigrationEntityProperties.targetAzureResourceArmId,
  "TargetAzureResourceARMID",
  "go"
);
@@clientName(
  MigrationEntityProperties.assessedEntityArmId,
  "AssessedEntityARMID",
  "go"
);
@@clientName(FetchSasUriRequest, "FetchSASURIRequest", "go");
@@clientName(FetchSasUriResponse, "FetchSASURIResponse", "go");
@@clientName(MigrateProjects.fetchSasUri, "FetchSASURI", "go");
@@clientName(FetchSasUriRequest.assessmentArmId, "AssessmentARMID", "go");
@@clientName(FetchSasUriRequest.sasVersionId, "SASVersionID", "go");
@@clientName(FetchSasUriResponse.sasUri, "SASURI", "go");
@@clientName(
  CreateWavesFromPlanRequest.assessmentArmId,
  "AssessmentARMID",
  "go"
);
@@clientName(CreateWavesFromPlanResponse.sasUri, "SASURI", "go");
@@clientName(GenerateWavePlanRequest.assessmentArmId, "AssessmentARMID", "go");
@@clientName(GenerateWavePlanResponse.assessmentArmId, "AssessmentARMID", "go");
@@clientName(GetWavePlansRequest.assessmentArmId, "AssessmentARMID", "go");
@@clientName(ImportWavePlanRequest.assessmentArmId, "AssessmentARMID", "go");
@@clientName(ImportWavePlanRequest.sasVersionId, "SASVersionID", "go");
@@clientName(WavePlanListItemBase.assessmentArmId, "AssessmentARMID", "go");
@@clientName(WaveProperties.arg, "ARG", "go");
@@clientName(Arg, "ARG", "go");

// C# client naming customizations.
// The Waves operation group otherwise collides with the package namespace and
// the C# generator escapes the namespace segment to _Waves.
@@clientName(Waves, "MigrateWaves", "csharp");

// Shared ARM extensions and model imports need migration context: the service's
// short Task, Wave, and Runbook names otherwise look like unrelated SDK types.
@@clientName(Task, "MigrateTask", "csharp");
@@clientName(TaskProperties, "MigrateTaskProperties", "csharp");
@@clientName(TaskType, "MigrateTaskType", "csharp");
@@clientName(TaskScope, "MigrateTaskScope", "csharp");
@@clientName(TaskSummaryRequest, "MigrateTaskSummaryContent", "csharp");
@@clientName(TaskSummaryResponse, "MigrateTaskSummaryResult", "csharp");
@@clientName(TaskSummaryItem, "MigrateTaskSummaryItem", "csharp");
@@clientName(TaskStatusCounts, "MigrateTaskStatusCounts", "csharp");
@@clientName(TaskStatusCountMap, "MigrateTaskStatusCountMap", "csharp");
@@clientName(Wave, "MigrateWave", "csharp");
@@clientName(WaveProperties, "MigrateWaveProperties", "csharp");
@@clientName(Runbook, "MigrateRunbook", "csharp");
@@clientName(RunbookProperties, "MigrateRunbookProperties", "csharp");

// These service enums describe migration concepts, but their unqualified names
// collide with other management SDKs when callers import multiple model namespaces.
@@clientName(ProvisioningState, "MigrateWavesProvisioningState", "csharp");
@@clientName(Strategy, "MigrationStrategy", "csharp");

// The service calls this an ARG query; spell out its Azure Resource Graph context
// in the flattened public property and constructor parameter without changing JSON.
@@clientName(WaveProperties.arg, "resourceGraph", "csharp");

// Name the status-count envelope independently from its collection. A wrapper
// name ending in StatusCounts is reused by safe flattening and emits duplicate
// members (Azure/azure-sdk-for-net#60376); statusCountSummary keeps both distinct.
@@clientName(TaskSummaryItem.statusCounts, "statusCountSummary", "csharp");

// Retain the patch's properties envelope instead of generating the redundant
// RunbookExecutionPatchStatus member from its single-property model.
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Preserve the C# patch properties envelope instead of flattening its status"
@@clientOption(
  RunbookExecutionPatchProperties,
  "disable-safe-flatten",
  true,
  "csharp"
);

// Service Date/Time names otherwise become noun or future-tense On properties
// for completed events. Use event verbs while preserving their wire members.
@@clientName(TaskProperties.completionDate, "completedOn", "csharp");
@@clientName(WaveProperties.plannedCompletionDate, "plannedEndsOn", "csharp");
@@clientName(WaveProperties.actualStartDate, "actualStartedOn", "csharp");
@@clientName(
  MigrationEntityProperties.executionStartDate,
  "executionStartedOn",
  "csharp"
);
@@clientName(
  MigrationEntityGroupProperties.executionStartDate,
  "executionStartedOn",
  "csharp"
);
@@clientName(RunbookExecutionProperties.startTime, "startedOn", "csharp");
@@clientName(RunbookExecutionProperties.endTime, "endedOn", "csharp");

// The base model is a public property type; the service's Base suffix is an
// implementation detail rather than part of the migration data contract.
@@clientName(
  MigrationSpecificPropertiesBase,
  "MigrationSpecificProperties",
  "csharp"
);

// Keep artifact model names consistent with their Uri operations and properties;
// the service's Url wire terminology must not leak into these C# type names.
@@clientName(ArtifactUploadUrlRequest, "ArtifactUploadUriContent", "csharp");
@@clientName(ArtifactUploadUrlResponse, "ArtifactUploadUriResult", "csharp");
@@clientName(ArtifactUploadUrlResponse.uploadUrl, "uploadUri", "csharp");
@@clientName(
  ArtifactDownloadUrlRequest,
  "ArtifactDownloadUriContent",
  "csharp"
);
@@clientName(
  ArtifactDirectoryDownloadUrlRequest,
  "ArtifactDirectoryDownloadUriContent",
  "csharp"
);
@@clientName(
  ArtifactFileDownloadUrlRequest,
  "ArtifactFileDownloadUriContent",
  "csharp"
);
@@clientName(
  ArtifactDownloadUrlResponse,
  "ArtifactDownloadUriResult",
  "csharp"
);
@@clientName(ArtifactDownloadUrlResponse.downloadUrl, "downloadUri", "csharp");
@@clientName(RunbookStepAddRequest, "RunbookStepAddContent", "csharp");
@@clientName(
  RunbookManualStepAddRequest,
  "RunbookManualStepAddContent",
  "csharp"
);
@@clientName(
  RunbookApprovalStepAddRequest,
  "RunbookApprovalStepAddContent",
  "csharp"
);
@@clientName(
  RunbookScriptStepAddRequest,
  "RunbookScriptStepAddContent",
  "csharp"
);
@@clientName(RunbookStepUpdateRequest, "RunbookStepUpdateContent", "csharp");
@@clientName(RunbookStepDeleteRequest, "RunbookStepDeleteContent", "csharp");
@@clientName(
  RunbookWorkstreamsMergeRequest,
  "RunbookWorkstreamsMergeContent",
  "csharp"
);
@@clientName(
  RunbookWorkstreamSplitRequest,
  "RunbookWorkstreamSplitContent",
  "csharp"
);
@@clientName(
  RunbookExecutionActionRequest,
  "RunbookExecutionActionContent",
  "csharp"
);

// EntityTagProperty declares a string; use the SDK ETag scalar without changing
// the service's eTag JSON member or its optional/read-only visibility.
@@alternateType(
  Azure.ResourceManager.EntityTagProperty.eTag,
  Azure.Core.eTag,
  "csharp"
);

// These fields are documented ARM resource references, not opaque IDs. Retain
// their string wire representation while exposing ARM identifier navigation.
@@alternateType(
  CreateWavesFromPlanRequest.assessmentArmId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  GenerateWavePlanRequest.assessmentArmId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  GenerateWavePlanResponse.assessmentArmId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  FetchSasUriRequest.assessmentArmId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  GetWavePlansRequest.assessmentArmId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  ImportWavePlanRequest.assessmentArmId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  WavePlanListItemBase.assessmentArmId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  WavePlanListItem.assessmentArmId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  ImportWavePlanResponse.assessmentArmId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(ArtifactProperties.artifactId, armResourceIdentifier, "csharp");
@@alternateType(
  MigrationEntityProperties.partnerResourceArmId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  MigrationEntityProperties.targetAzureResourceArmId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  MigrationEntityProperties.oldAssessedEntityArmId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  MigrationEntityProperties.assessedEntityArmId,
  armResourceIdentifier,
  "csharp"
);

// This action extends ResourceGroupResource, where GetSummary would hide the
// fact that only Azure Migrate project tasks are summarized.
@@clientName(Tasks.getSummary, "getMigrateTaskSummary", "csharp");

// These actions also extend ResourceGroupResource. Identify the migration
// resource or wave-plan upload workflow instead of exposing generic verbs.
@@clientName(
  MigrateProjects.refreshEntities,
  "refreshMigrationEntities",
  "csharp"
);
@@clientName(
  MigrateProjects.fetchSasUri,
  "generateWavePlanUploadUri",
  "csharp"
);
@@clientName(FetchSasUriRequest, "WavePlanUploadUriContent", "csharp");
@@clientName(FetchSasUriResponse, "WavePlanUploadUriResult", "csharp");

// June's versioned SAS fields are strings; August already models them as url.
// Without a C# alternate type the June projection exposes string SasUri members
// and factory parameters instead of Uri, despite their address-valued contract.
@@alternateType(FetchSasUriResponse.oldSasUri, url, "csharp");
@@alternateType(CreateWavesFromPlanResponse.oldSasUri, url, "csharp");

@@alternateType(Tasks.create::parameters.resource, TaskCreate, "javascript");

@@clientName(Microsoft.Migrate, "MigrateWavesManagementClient", "javascript");
@@clientName(Microsoft.Migrate, "MigrateWavesMgmtClient", "python");
