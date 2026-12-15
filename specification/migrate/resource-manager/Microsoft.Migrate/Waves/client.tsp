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

// C# client naming customizations.
@@clientName(
  ArtifactUploadUrlRequest,
  "MigrateArtifactUploadUriContent",
  "csharp"
);
@@clientName(
  ArtifactUploadUrlResponse,
  "MigrateArtifactUploadUriResult",
  "csharp"
);
@@clientName(ArtifactUploadUrlResponse.uploadUrl, "uploadUri", "csharp");
@@clientName(ArtifactUploadUrlResponse.expiresAt, "expiresOn", "csharp");
@@clientName(
  ArtifactDownloadUrlRequest,
  "MigrateArtifactDownloadUriContent",
  "csharp"
);
@@clientName(
  ArtifactDirectoryDownloadUrlRequest,
  "MigrateArtifactDirectoryDownloadUriContent",
  "csharp"
);
@@clientName(
  ArtifactFileDownloadUrlRequest,
  "MigrateArtifactFileDownloadUriContent",
  "csharp"
);
@@clientName(
  ArtifactDownloadUrlResponse,
  "MigrateArtifactDownloadUriResult",
  "csharp"
);
@@clientName(ArtifactDownloadUrlResponse.downloadUrl, "downloadUri", "csharp");
@@clientName(ArtifactDownloadUrlResponse.expiresAt, "expiresOn", "csharp");
@@clientName(ArtifactDownloadMode, "MigrateArtifactDownloadMode", "csharp");
@@clientName(Runbook, "MigrateRunbook", "csharp");
@@clientName(RunbookProperties, "MigrateRunbookProperties", "csharp");
@@clientName(RunbookScopeProperties, "MigrateRunbookScopeProperties", "csharp");
@@clientName(
  RunbookScopeWaveProperties,
  "MigrateRunbookScopeWaveProperties",
  "csharp"
);
@@clientName(RunbookScopeType, "MigrateRunbookScopeType", "csharp");
@@clientName(RunbookExecution, "MigrateRunbookExecution", "csharp");
@@clientName(
  RunbookExecutionProperties,
  "MigrateRunbookExecutionProperties",
  "csharp"
);
@@clientName(RunbookExecutionProperties.startTime, "startedOn", "csharp");
@@clientName(RunbookExecutionProperties.endTime, "endedOn", "csharp");
@@clientName(RunbookExecutionPatch, "MigrateRunbookExecutionPatch", "csharp");
@@clientName(
  RunbookExecutionPatchProperties,
  "MigrateRunbookExecutionPatchProperties",
  "csharp"
);
@@clientName(RunbookStepAddRequest, "MigrateRunbookStepAddContent", "csharp");
@@clientName(RunbookStepAddRequest.stepRef, "stepReference", "csharp");
@@clientName(
  RunbookManualStepAddRequest,
  "MigrateRunbookManualStepAddContent",
  "csharp"
);
@@clientName(
  RunbookApprovalStepAddRequest,
  "MigrateRunbookApprovalStepAddContent",
  "csharp"
);
@@clientName(
  RunbookScriptStepAddRequest,
  "MigrateRunbookScriptStepAddContent",
  "csharp"
);
@@clientName(
  RunbookStepUpdateRequest,
  "MigrateRunbookStepUpdateContent",
  "csharp"
);
@@clientName(
  RunbookStepDeleteRequest,
  "MigrateRunbookStepDeleteContent",
  "csharp"
);
@@clientName(RunbookStepDependency, "MigrateRunbookStepDependency", "csharp");
@@clientName(RunbookStepEntityPair, "MigrateRunbookStepEntityPair", "csharp");
@@clientName(
  RunbookStepDependencyWaitFor,
  "MigrateRunbookStepDependencyWaitFor",
  "csharp"
);
@@clientName(RunbookStepRef, "MigrateRunbookStepReference", "csharp");
@@clientName(
  RunbookWorkstreamsMergeRequest,
  "MigrateRunbookWorkstreamsMergeContent",
  "csharp"
);
@@clientName(
  RunbookWorkstreamSplitRequest,
  "MigrateRunbookWorkstreamSplitContent",
  "csharp"
);
@@clientName(
  RunbookExecutionActionRequest,
  "MigrateRunbookExecutionActionContent",
  "csharp"
);
@@clientName(RunbookExecutionAction, "MigrateRunbookExecutionAction", "csharp");
@@clientName(
  ScriptExecutionLocation,
  "MigrateScriptExecutionLocation",
  "csharp"
);
@@clientName(ScriptExecutionLocation.AzureVM, "AzureVm", "csharp");
@@clientName(ScriptExecutionLocation.SourceVM, "SourceVm", "csharp");
@@clientName(ScriptExecutionScope, "MigrateScriptExecutionScope", "csharp");
@@clientName(Runbooks.generateUploadUrl, "generateUploadUri", "csharp");
@@clientName(Runbooks.generateDownloadUrl, "generateDownloadUri", "csharp");
@@clientName(
  RunbookExecutions.generateUploadUrl,
  "generateUploadUri",
  "csharp"
);
@@clientName(
  RunbookExecutions.generateDownloadUrl,
  "generateDownloadUri",
  "csharp"
);

@@alternateType(Tasks.create::parameters.resource, TaskCreate, "javascript");

// Python SDK client naming customization.
@@clientName(Microsoft.Migrate, "MigrateMgmtClient", "python");

// ===== C# client customizations =====

// Resolve CS0102 collision caused by safe-flattening TaskStatusCounts.statusCounts onto TaskSummaryItem.
@@clientName(TaskSummaryItem.statusCounts, "StatusCountsInternal", "csharp");

// Avoid stuttering MigrateRunbookExecutionPatchStatus when safe-flattening RunbookExecutionPatch.properties.
@@clientName(RunbookExecutionPatch.properties, "StatusProperties", "csharp");

// Fix C# XML doc comments for inaccurate or stale spec summaries.
@@clientDoc(
  TaskProperties.displayName,
  "Task Display Name",
  DocumentationMode.replace,
  "csharp"
);
@@clientDoc(
  Strategy.Retire,
  "Retire: Decommissioning applications that are no longer needed.",
  DocumentationMode.replace,
  "csharp"
);
@@clientDoc(
  GenerateWavePlanRequest,
  "Request body for generating a wave plan.",
  DocumentationMode.replace,
  "csharp"
);
@@clientDoc(
  GenerateWavePlanResponse,
  "Response payload for generating a wave plan.",
  DocumentationMode.replace,
  "csharp"
);

// Rename single-word generic resource trios and associated models to include RP/domain context.
@@clientName(Wave, "MigrateWave", "csharp");
@@clientName(WaveProperties, "MigrateWaveProperties", "csharp");
@@clientName(WaveProperties.arg, "resourceGraph", "csharp");
@@clientName(
  WaveProperties.plannedCompletionDate,
  "plannedCompletedOn",
  "csharp"
);
@@clientName(WaveProperties.actualStartDate, "actualStartedOn", "csharp");
@@clientName(WavePlanListItem, "MigrateWavePlanListItem", "csharp");
@@clientName(WavePlanSummary, "MigrateWavePlanSummary", "csharp");
@@clientName(WaveSelectionItem, "MigrateWaveSelectionItem", "csharp");
@@clientName(PlanSource, "MigrateWavePlanSource", "csharp");
@@clientName(ArtifactProperties, "MigrateWavePlanArtifactProperties", "csharp");

@@clientName(Task, "MigrateTask", "csharp");
@@clientName(TaskProperties, "MigrateTaskProperties", "csharp");
@@clientName(TaskProperties.completionDate, "completedOn", "csharp");
@@clientName(TaskScope, "MigrateTaskScope", "csharp");
@@clientName(TaskType, "MigrateTaskType", "csharp");
@@clientName(TaskSummaryItem, "MigrateTaskSummaryItem", "csharp");
@@clientName(TaskStatusCountMap, "MigrateTaskStatusCount", "csharp");

@@clientName(ProvisioningState, "MigrateProvisioningState", "csharp");
@@clientName(Strategy, "MigrationStrategy", "csharp");
@@clientName(
  MigrationSpecificPropertiesBase,
  "MigrationSpecificProperties",
  "csharp"
);
@@clientName(
  ServerMigrationSpecificProperties.drApplianceInventoryId,
  "dataReplicationApplianceInventoryId",
  "csharp"
);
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

// Replace discouraged *Request/*Response suffixes with *Content/*Result and add domain context.
@@clientName(
  CreateWavesFromPlanRequest,
  "CreateWavesFromPlanContent",
  "csharp"
);
@@clientName(
  CreateWavesFromPlanResponse,
  "CreateWavesFromPlanResult",
  "csharp"
);
@@clientName(FetchSasUriRequest, "MigrateWavePlanSasUriContent", "csharp");
@@clientName(FetchSasUriResponse, "MigrateWavePlanSasUriResult", "csharp");
@@clientName(GenerateWavePlanRequest, "GenerateWavePlanContent", "csharp");
@@clientName(GenerateWavePlanResponse, "GenerateWavePlanResult", "csharp");
@@clientName(GetWavePlansRequest, "GetWavePlansContent", "csharp");
@@clientName(GetWavePlansResponse, "GetWavePlansResult", "csharp");
@@clientName(ImportWavePlanRequest, "ImportWavePlanContent", "csharp");
@@clientName(ImportWavePlanResponse, "ImportWavePlanResult", "csharp");
@@clientName(
  RefreshEntitiesRequest,
  "RefreshMigrationEntitiesContent",
  "csharp"
);
@@clientName(
  RefreshEntitiesResponse,
  "RefreshMigrationEntitiesResult",
  "csharp"
);
@@clientName(TaskSummaryRequest, "MigrateTaskSummaryContent", "csharp");
@@clientName(TaskSummaryResponse, "MigrateTaskSummaryResult", "csharp");

// Scope generic ResourceGroupResource extension operations.
@@clientName(Tasks.getSummary, "getMigrateTaskSummary", "csharp");
@@clientName(MigrateProjects.fetchSasUri, "getMigrateWavePlanSasUri", "csharp");
@@clientName(
  MigrateProjects.refreshEntities,
  "refreshMigrationEntities",
  "csharp"
);

// Use Azure.ETag for resource eTag properties.
@@alternateType(Wave.eTag, Azure.Core.eTag, "csharp");
@@alternateType(Task.eTag, Azure.Core.eTag, "csharp");
@@alternateType(MigrationEntity.eTag, Azure.Core.eTag, "csharp");
@@alternateType(MigrationEntityGroup.eTag, Azure.Core.eTag, "csharp");
@@alternateType(Runbook.eTag, Azure.Core.eTag, "csharp");
@@alternateType(RunbookExecution.eTag, Azure.Core.eTag, "csharp");

// Use Azure.Core.ResourceIdentifier for ARM resource ID properties.
@@alternateType(
  MigrationEntityProperties.partnerResourceArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  MigrationEntityProperties.targetAzureResourceArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  MigrationEntityProperties.associatedInventoryResourceId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  MigrationEntityProperties.assessedEntityArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  MigrationEntityProperties.oldAssessedEntityArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  ArtifactProperties.artifactId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  CreateWavesFromPlanRequest.assessmentArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  FetchSasUriRequest.assessmentArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  GenerateWavePlanRequest.assessmentArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  GenerateWavePlanResponse.assessmentArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  GetWavePlansRequest.assessmentArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  ImportWavePlanRequest.assessmentArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  ImportWavePlanResponse.assessmentArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  WavePlanListItem.assessmentArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);

// Use System.Uri for SAS URI properties in 2026-06-01-preview.
@@alternateType(CreateWavesFromPlanResponse.oldSasUri, url, "csharp");
@@alternateType(FetchSasUriResponse.oldSasUri, url, "csharp");
