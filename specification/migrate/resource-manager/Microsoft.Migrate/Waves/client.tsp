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
// The service uses Url in its model names, but C# operations and address
// properties use Uri. Keep the payload types consistent without changing JSON.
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

// The shared ARM EntityTagProperty is a string in the service model. Use ETag
// for C# resource properties and factories while retaining the eTag wire member.
@@alternateType(
  Azure.ResourceManager.EntityTagProperty.eTag,
  Azure.Core.eTag,
  "csharp"
);

// These fields are documented ARM resource references, not opaque identifiers.
// The service models them as strings; expose identifier navigation in C# without
// changing their JSON strings. Artifact version IDs and migration paths stay strings.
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
  MigrationEntityProperties.assessedEntityArmId,
  armResourceIdentifier,
  "csharp"
);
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

// This operation extends ResourceGroupResource, where the service's generic
// getSummary name loses its task context and can collide with other SDK extensions.
@@clientName(Tasks.getSummary, "getMigrateTaskSummary", "csharp");

// The service union spells VM in capitals. Apply C# acronym casing to public
// members without changing the AzureVM and SourceVM discriminator strings.
@@clientName(ScriptExecutionLocation.AzureVM, "AzureVm", "csharp");
@@clientName(ScriptExecutionLocation.SourceVM, "SourceVm", "csharp");

@@alternateType(Tasks.create::parameters.resource, TaskCreate, "javascript");
