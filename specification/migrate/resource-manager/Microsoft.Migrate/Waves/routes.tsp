import "@azure-tools/typespec-azure-core";
import "@typespec/rest";
import "@azure-tools/typespec-client-generator-core";
import "./ApiVersions.tsp";
import "./WebModels/WavePlans/GenerateWavePlan.tsp";
import "./WebModels/WavePlans/CreateWavesFromPlan.tsp";
import "./WebModels/WavePlans/GetWavePlans.tsp";
import "./WebModels/WavePlans/FetchSasUri.tsp";
import "./WebModels/WavePlans/ImportWavePlan.tsp";
import "./WebModels/Waves/MigrationWaves.tsp";
import "./WebModels/RefreshEntities/RefreshEntities.tsp";
import "./WebModels/MigrationEntity/MigrationEntity.tsp";
import "./WebModels/MigrationEntityGroup/MigrationEntityGroups.tsp";
import "./WebModels/Tasks/Tasks.tsp";
import "./WebModels/Tasks/TaskSummary.tsp";
import "./WebModels/Runbooks/Runbook.tsp";
import "./WebModels/Runbooks/RunbookExecution.tsp";
import "./Common/ArmModels/MigrateProject.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;
using OpenAPI;

namespace Microsoft.Migrate;

@armResourceOperations
interface MigrateProjects {
  @doc("A long-running resource action.")
  @added(ApiVersions.v2025_12_01_preview)
  generateWavePlan is ArmResourceActionAsync<
    MigrateProject,
    GenerateWavePlanRequest,
    GenerateWavePlanResponse
  >;

  @added(ApiVersions.v2026_02_01_preview)
  @doc("Refresh execution status for migration entities and groups within a migrate project. This operation triggers status updates from partner migration services.")
  @summary("Refresh Migration Entities")
  refreshEntities is ArmResourceActionAsync<
    MigrateProject,
    RefreshEntitiesRequest,
    RefreshEntitiesResponse
  >;

  @added(ApiVersions.v2026_06_01_preview)
  @doc("Create waves from a previously generated wave plan based on assessment data and selected wave names.")
  createWavesFromPlan is ArmResourceActionAsync<
    MigrateProject,
    CreateWavesFromPlanRequest,
    CreateWavesFromPlanResponse
  >;

  @added(ApiVersions.v2026_06_01_preview)
  @doc("List wave plans previously generated for a given assessment, optionally scoped to a migration path.")
  @action("getWavePlans")
  getWavePlans is ArmResourceActionSync<
    MigrateProject,
    GetWavePlansRequest,
    GetWavePlansResponse
  >;

  @added(ApiVersions.v2026_06_01_preview)
  @doc("Mint a write-only SAS URI for customer CSV uploads, later consumed by importWavePlan.")
  @action("fetchSASUri")
  fetchSasUri is ArmResourceActionSync<
    MigrateProject,
    FetchSasUriRequest,
    FetchSasUriResponse
  >;

  @added(ApiVersions.v2026_06_01_preview)
  @doc("Ingest a customer-uploaded wave-plan CSV and produce the updated wave-plan artifacts. Long-running operation.")
  @action("importWavePlan")
  importWavePlan is ArmResourceActionAsync<
    MigrateProject,
    ImportWavePlanRequest,
    ImportWavePlanResponse
  >;
}

@armResourceOperations
interface Waves {
  @added(ApiVersions.v2025_03_30_preview)
  create is ArmResourceCreateOrUpdateAsync<Wave>;

  @added(ApiVersions.v2025_03_30_preview)
  get is ArmResourceRead<Wave>;

  @added(ApiVersions.v2025_03_30_preview)
  listByParent is ArmResourceListByParent<Wave>;

  @added(ApiVersions.v2025_03_30_preview)
  delete is ArmResourceDeleteWithoutOkAsync<Wave>;

  @added(ApiVersions.v2025_03_30_preview)
  @doc("Refresh operation to update wave")
  @Azure.ClientGenerator.Core.clientName("triggerRefresh", "java")
  @Azure.ClientGenerator.Core.clientName("triggerRefresh", "csharp")
  refresh is ArmResourceActionSync<Wave, void, WaveProperties>;
}

@armResourceOperations
interface MigrationEntities {
  @added(ApiVersions.v2025_03_30_preview)
  create is ArmResourceCreateOrUpdateAsync<MigrationEntity>;

  @added(ApiVersions.v2025_03_30_preview)
  get is ArmResourceRead<MigrationEntity>;

  @added(ApiVersions.v2025_03_30_preview)
  listByParent is ArmResourceListByParent<MigrationEntity>;

  @added(ApiVersions.v2025_03_30_preview)
  delete is ArmResourceDeleteWithoutOkAsync<MigrationEntity>;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Partially update a migration entity.")
  update is ArmCustomPatchAsync<MigrationEntity, MigrationEntityUpdate>;
}

@armResourceOperations
interface Runbooks {
  @added(ApiVersions.v2026_08_01_preview)
  createOrUpdate is ArmResourceCreateOrUpdateAsync<Runbook>;

  @added(ApiVersions.v2026_08_01_preview)
  get is ArmResourceRead<Runbook>;

  @added(ApiVersions.v2026_08_01_preview)
  listByParent is ArmResourceListByParent<Runbook>;

  @added(ApiVersions.v2026_08_01_preview)
  delete is ArmResourceDeleteWithoutOkAsync<Runbook>;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Add a step to a runbook.")
  addStep is ArmResourceActionAsync<Runbook, AddRunbookStepRequest, Runbook>;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Update a step of a runbook.")
  updateStep is ArmResourceActionAsync<
    Runbook,
    UpdateRunbookStepRequest,
    Runbook
  >;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Delete a step from a runbook.")
  deleteStep is ArmResourceActionAsync<
    Runbook,
    DeleteRunbookStepRequest,
    Runbook
  >;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Split steps of a workstream into a new workstream.")
  splitWorkstream is ArmResourceActionAsync<
    Runbook,
    SplitRunbookWorkstreamRequest,
    Runbook
  >;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Merge workstreams of a runbook into a single workstream.")
  mergeWorkstreams is ArmResourceActionAsync<
    Runbook,
    MergeRunbookWorkstreamsRequest,
    Runbook
  >;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Validate the input of a runbook.")
  validateInput is ArmResourceActionAsync<Runbook, void, Runbook>;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Regenerate a runbook from its current scope and configuration.")
  regenerate is ArmResourceActionAsync<Runbook, void, Runbook>;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Start an execution of a runbook.")
  execute is ArmResourceActionAsync<Runbook, void, RunbookExecution>;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Get a URL to download runbook content.")
  generateDownloadUrl is ArmResourceActionSync<
    Runbook,
    GenerateDownloadUrlRequest,
    GenerateDownloadUrlResponse
  >;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Get a URL to upload runbook content.")
  generateUploadUrl is ArmResourceActionSync<
    Runbook,
    GenerateUploadUrlRequest,
    GenerateUploadUrlResponse
  >;
}

@armResourceOperations
interface RunbookExecutions {
  @added(ApiVersions.v2026_08_01_preview)
  get is ArmResourceRead<RunbookExecution>;

  @added(ApiVersions.v2026_08_01_preview)
  listByParent is ArmResourceListByParent<RunbookExecution>;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Update a runbook execution.")
  update is ArmCustomPatchAsync<RunbookExecution, RunbookExecutionUpdate>;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Perform an action on a runbook execution.")
  performAction is ArmResourceActionAsync<
    RunbookExecution,
    RunbookExecutionActionRequest,
    RunbookExecution
  >;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Update the status of a step of a runbook execution.")
  updateStepStatus is ArmResourceActionAsync<
    RunbookExecution,
    RunbookExecutionActionRequest,
    RunbookExecution
  >;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Approve a step of a runbook execution that is waiting for approval.")
  provideApproval is ArmResourceActionAsync<
    RunbookExecution,
    RunbookExecutionActionRequest,
    RunbookExecution
  >;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Get a URL to download runbook execution content.")
  generateDownloadUrl is ArmResourceActionSync<
    RunbookExecution,
    GenerateDownloadUrlRequest,
    GenerateDownloadUrlResponse
  >;

  @added(ApiVersions.v2026_08_01_preview)
  @doc("Get a URL to upload runbook execution content.")
  generateUploadUrl is ArmResourceActionSync<
    RunbookExecution,
    GenerateUploadUrlRequest,
    GenerateUploadUrlResponse
  >;
}

@armResourceOperations
interface MigrationEntityGroups {
  @added(ApiVersions.v2025_03_30_preview)
  create is ArmResourceCreateOrUpdateAsync<MigrationEntityGroup>;

  @added(ApiVersions.v2025_03_30_preview)
  get is ArmResourceRead<MigrationEntityGroup>;

  @added(ApiVersions.v2025_03_30_preview)
  listByParent is ArmResourceListByParent<MigrationEntityGroup>;

  @added(ApiVersions.v2025_03_30_preview)
  delete is ArmResourceDeleteWithoutOkAsync<MigrationEntityGroup>;
}

@armResourceOperations
interface Tasks {
  @added(ApiVersions.v2025_03_30_preview)
  create is ArmResourceCreateOrUpdateAsync<Task>;

  @added(ApiVersions.v2025_03_30_preview)
  get is ArmResourceRead<Task>;

  @added(ApiVersions.v2025_03_30_preview)
  listByParent is ArmResourceListByParent<Task>;

  @added(ApiVersions.v2025_03_30_preview)
  delete is ArmResourceDeleteWithoutOkAsync<Task>;

  @added(ApiVersions.v2025_03_30_preview)
  @doc("Retrieves task summary across all tasks in the project.")
  @action("taskSummary")
  getSummary is ArmResourceActionSync<
    MigrateProject,
    TaskSummaryRequest,
    TaskSummaryResponse
  >;
}
