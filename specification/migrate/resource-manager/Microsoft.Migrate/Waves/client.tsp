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

@@alternateType(Tasks.create::parameters.resource, TaskCreate, "javascript");

// The 2026-08-01-preview contract makes executionStage and executionStatus writable.
// The writable declarations use distinct TypeSpec names so earlier versions keep their read-only schema.
@@clientName(
  MigrationEntityProperties.executionStage,
  "executionStageReadOnly",
  "csharp"
);
@@clientName(
  MigrationEntityProperties.executionStageWritable,
  "executionStage",
  "csharp"
);
@@clientName(
  MigrationEntityProperties.executionStatus,
  "executionStatusReadOnly",
  "csharp"
);
@@clientName(
  MigrationEntityProperties.executionStatusWritable,
  "executionStatus",
  "csharp"
);
@@clientName(
  MigrationEntityProperties.executionStage,
  "executionStageReadOnly",
  "java"
);
@@clientName(
  MigrationEntityProperties.executionStageWritable,
  "executionStage",
  "java"
);
@@clientName(
  MigrationEntityProperties.executionStatus,
  "executionStatusReadOnly",
  "java"
);
@@clientName(
  MigrationEntityProperties.executionStatusWritable,
  "executionStatus",
  "java"
);
@@clientName(
  MigrationEntityProperties.executionStage,
  "executionStageReadOnly",
  "python"
);
@@clientName(
  MigrationEntityProperties.executionStageWritable,
  "executionStage",
  "python"
);
@@clientName(
  MigrationEntityProperties.executionStatus,
  "executionStatusReadOnly",
  "python"
);
@@clientName(
  MigrationEntityProperties.executionStatusWritable,
  "executionStatus",
  "python"
);
@@clientName(
  MigrationEntityProperties.executionStage,
  "executionStageReadOnly",
  "javascript"
);
@@clientName(
  MigrationEntityProperties.executionStageWritable,
  "executionStage",
  "javascript"
);
@@clientName(
  MigrationEntityProperties.executionStatus,
  "executionStatusReadOnly",
  "javascript"
);
@@clientName(
  MigrationEntityProperties.executionStatusWritable,
  "executionStatus",
  "javascript"
);

// C# SDK naming for runbook models.
@@clientName(AddRunbookStepRequest, "AddRunbookStepContent", "csharp");
@@clientName(UpdateRunbookStepRequest, "UpdateRunbookStepContent", "csharp");
@@clientName(DeleteRunbookStepRequest, "DeleteRunbookStepContent", "csharp");
@@clientName(
  SplitRunbookWorkstreamRequest,
  "SplitRunbookWorkstreamContent",
  "csharp"
);
@@clientName(
  MergeRunbookWorkstreamsRequest,
  "MergeRunbookWorkstreamsContent",
  "csharp"
);
@@clientName(
  GenerateDownloadUrlRequest,
  "GenerateDownloadUriContent",
  "csharp"
);
@@clientName(
  GenerateDownloadUrlResponse,
  "GenerateDownloadUriResult",
  "csharp"
);
@@clientName(GenerateUploadUrlRequest, "GenerateUploadUriContent", "csharp");
@@clientName(GenerateUploadUrlResponse, "GenerateUploadUriResult", "csharp");
@@clientName(GenerateDownloadUrlResponse.downloadUrl, "DownloadUri", "csharp");
@@clientName(GenerateUploadUrlResponse.uploadUrl, "UploadUri", "csharp");
@@clientName(
  RunbookExecutionActionRequest,
  "RunbookExecutionActionContent",
  "csharp"
);
@@clientName(MigrationEntityUpdate, "MigrationEntityPatch", "csharp");
@@clientName(RunbookExecutionUpdate, "RunbookExecutionPatch", "csharp");
@@clientName(Microsoft.Migrate, "MigrateMgmtClient", "python");
@@clientName(TaskSummaryItem.statusCounts, "StatusCountSummary", "csharp");
