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

@@clientName(Microsoft.Migrate, "MigrateMgmtClient", "python");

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
@@clientName(OperationError, "MigrationError", "csharp");
@@clientName(
  OperationErrorMessageParameter,
  "MigrationErrorMessageArgument",
  "csharp"
);
@@clientName(OperationError.timestamp, "OccurredOn", "csharp");
@@clientName(WaveDependency.reasons, "Reason", "csharp");
@@clientName(WaveInventory, "WaveInventoryContent", "csharp");
@@clientName(ArtifactUploadUrlRequest, "ArtifactUploadUrlContent", "csharp");
@@clientName(ArtifactUploadUrlResponse, "ArtifactUploadUrlResult", "csharp");
@@clientName(ArtifactUploadUrlResponse.uploadUrl, "uploadUri", "csharp");
@@clientName(
  ArtifactDownloadUrlRequest,
  "ArtifactDownloadUrlContent",
  "csharp"
);
@@clientName(
  ArtifactDirectoryDownloadUrlRequest,
  "ArtifactDirectoryDownloadUrlContent",
  "csharp"
);
@@clientName(
  ArtifactFileDownloadUrlRequest,
  "ArtifactFileDownloadUrlContent",
  "csharp"
);
@@clientName(
  ArtifactDownloadUrlResponse,
  "ArtifactDownloadUrlResult",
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

@@alternateType(Tasks.create::parameters.resource, TaskCreate, "javascript");

@@clientName(
  ArtifactProperties.wavePlanConfigArtifactId,
  "WavePlanConfigurationArtifactId",
  "csharp"
);
@@clientName(
  MigrateProjects.importWavePlanConfig,
  "ImportWavePlanConfiguration",
  "csharp"
);
@@clientName(
  ImportWavePlanConfigRequest,
  "ImportWavePlanConfigurationContent",
  "csharp"
);
@@clientName(
  ImportWavePlanConfigResponse,
  "ImportWavePlanConfigurationResult",
  "csharp"
);
@@clientName(
  RefreshWavePlanStatusRequest,
  "RefreshWavePlanStatusContent",
  "csharp"
);
@@clientName(
  RefreshWavePlanStatusResponse,
  "RefreshWavePlanStatusResult",
  "csharp"
);
@@clientName(ValidateWavePlanRequest, "ValidateWavePlanContent", "csharp");
@@clientName(ValidateWavePlanResponse, "ValidateWavePlanResult", "csharp");
@@clientName(
  ValidateWavePlanResponse.workloadsImportedCount,
  "ValidatedWorkloadCount",
  "csharp"
);
@@clientName(
  ExportWorkloadConfigurationResponse,
  "ExportWorkloadConfigurationResult",
  "csharp"
);
@@clientName(
  ValidateWorkloadConfigurationResponse,
  "ValidateWorkloadConfigurationResult",
  "csharp"
);
