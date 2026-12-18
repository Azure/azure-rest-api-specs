import "../../Common/ArmModels/AzureResourceProperties.tsp";
import "../Enums/Enums.tsp";
import "../../Common/ArmModels/MigrateProject.tsp";
import "../../Common/ArmModels/OperationError.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;
using OpenAPI;

namespace Microsoft.Migrate;

@added(ApiVersions.v2025_03_30_preview)
@doc("Migration Entity resource.")
@parentResource(MigrateProject)
model MigrationEntity is ProxyResource<MigrationEntityProperties> {
  @doc("Migration Entity ARM name")
  @key("migrationEntityName")
  @segment("migrationEntities")
  @path
  // "^[^<>&:\\?\/#\x00-\x1F\x7F]{1,260}$"
  @pattern("^[^<>&:\\?/#]{1,260}$")
  name: string;

  ...EntityTagProperty;
}

@doc("Migration Entity Properties class.")
model MigrationEntityProperties is AzureResourceProperties {
  @doc("ARM Resource Identifier for the partner resource.")
  partnerResourceArmId?: string;

  @doc("target Azure Resource ARM Id.")
  targetAzureResourceArmId?: string;

  @doc("inventory resource id ")
  associatedInventoryResourceId: string;

  @doc("Display Name of the Workload.")
  inventoryDisplayName: string;

  @doc("Associated Assessment Id")
  associatedAssessmentId?: armResourceIdentifier<[
    {
      type: "Microsoft.Migrate/assessmentProjects/assessments";
    }
  ]>;

  @doc("associated Wave Id")
  associatedWaveId?: armResourceIdentifier<[
    {
      type: "Microsoft.Migrate/migrateProjects/waves";
    }
  ]>;

  /** Resource ID of the parent migration entity, if this entity is a child. */
  @added(ApiVersions.v2026_09_01_preview)
  parentMigrationEntityId?: armResourceIdentifier<[
    {
      type: "Microsoft.Migrate/migrateProjects/migrationEntities";
    }
  ]>;

  /** Contains the owning wave's resource ID, or is empty if the entity has no owning wave. */
  @added(ApiVersions.v2026_09_01_preview)
  @visibility(Lifecycle.Read)
  associatedWaveIds?: Array<armResourceIdentifier<[
    {
      type: "Microsoft.Migrate/migrateProjects/waves";
    }
  ]>>;

  @doc("associated Migration Entity Group Id")
  associatedMigrationEntityGroupIds?: Array<armResourceIdentifier<[
    {
      type: "Microsoft.Migrate/migrateProjects/migrationEntityGroups";
    }
  ]>>;

  @doc("Execution start date for Migration Entity.")
  @visibility(Lifecycle.Read)
  executionStartDate?: utcDateTime;

  @doc("Target of the Migration Entity.")
  target?: string;

  @doc("Strategy of Migration Entity.")
  @visibility(Lifecycle.Read)
  migrationStrategy?: Strategy;

  @doc("Execution Stage of Migration Entity.")
  @removed(ApiVersions.v2026_08_01_preview)
  @visibility(Lifecycle.Read)
  @renamedFrom(ApiVersions.v2026_08_01_preview, "executionStage")
  oldExecutionStage?: string;

  @doc("Execution Stage of Migration Entity.")
  @added(ApiVersions.v2026_08_01_preview)
  executionStage?: string;

  @doc("Execution Status of Migration Entity.")
  @removed(ApiVersions.v2026_08_01_preview)
  @visibility(Lifecycle.Read)
  @renamedFrom(ApiVersions.v2026_08_01_preview, "executionStatus")
  oldExecutionStatus?: string;

  @doc("Execution Status of Migration Entity.")
  @added(ApiVersions.v2026_08_01_preview)
  executionStatus?: string;

  @doc("Execution Readiness of Migration Entity.")
  @visibility(Lifecycle.Read)
  executionReadiness?: string;

  @doc("Migration specific properties for the entity.")
  migrationSpecificProperties?: MigrationSpecificPropertiesBase;

  @doc("Migration Tool of the Migration Entity.")
  migrationTool?: string;

  @doc("Migration path")
  migrationPath?: string;

  @doc("Assessed Entity ARM Id")
  @removed(ApiVersions.v2026_08_01_preview)
  @renamedFrom(ApiVersions.v2026_08_01_preview, "assessedEntityArmId")
  oldAssessedEntityArmId?: string;

  @doc("Assessed Entity Azure resource Id")
  @added(ApiVersions.v2026_08_01_preview)
  assessedEntityArmId?: string;

  @doc("Migration status reported by the migration tool.")
  @added(ApiVersions.v2026_08_01_preview)
  toolReportedMigrationStatus?: string;

  @doc("Execution mode for the migration process.")
  @added(ApiVersions.v2026_09_01_preview)
  executionMode?: ExecutionMode;

  @doc("Normalized migration status of the migration entity.")
  @added(ApiVersions.v2026_09_01_preview)
  migrationStatus?: MigrationStatus;

  @doc("Name of the current execution step.")
  @added(ApiVersions.v2026_09_01_preview)
  currentStepName?: string;

  @doc("Number of the current execution step.")
  @added(ApiVersions.v2026_09_01_preview)
  currentStepNumber?: int32;

  @doc("Total number of execution steps.")
  @added(ApiVersions.v2026_09_01_preview)
  totalStepCount?: int32;

  @doc("Errors reported during execution.")
  @added(ApiVersions.v2026_09_01_preview)
  errors?: OperationError[];
}

@doc("Properties that can be updated on a migration entity.")
@added(ApiVersions.v2026_08_01_preview)
model MigrationEntityPatchProperties {
  @doc("Execution stage of the migration entity.")
  executionStage?: string;

  @doc("Execution status of the migration entity.")
  executionStatus?: string;

  @doc("Migration status reported by the migration tool.")
  toolReportedMigrationStatus?: string;

  @doc("Normalized migration status of the migration entity.")
  @added(ApiVersions.v2026_09_01_preview)
  migrationStatus?: MigrationStatus;

  @doc("Name of the current execution step.")
  @added(ApiVersions.v2026_09_01_preview)
  currentStepName?: string;

  @doc("Number of the current execution step.")
  @added(ApiVersions.v2026_09_01_preview)
  currentStepNumber?: int32;

  @doc("Total number of execution steps.")
  @added(ApiVersions.v2026_09_01_preview)
  totalStepCount?: int32;

  @doc("Errors reported during execution.")
  @added(ApiVersions.v2026_09_01_preview)
  errors?: OperationError[];
}

@doc("Patch request for a migration entity.")
@added(ApiVersions.v2026_08_01_preview)
model MigrationEntityPatch {
  @doc("Properties to update on the migration entity.")
  properties?: MigrationEntityPatchProperties;
}

@doc("The base Migration Specific Properties model.")
@discriminator("instanceType")
model MigrationSpecificPropertiesBase {
  @doc("Discriminator for migration specific properties.")
  instanceType: MigrationSpecificPropertiesInstanceType;
}

@doc("Represents a Server Migration Specific properties base model.")
model ServerMigrationSpecificProperties
  extends MigrationSpecificPropertiesBase {
  @doc("Discriminator for migration specific properties.")
  instanceType: MigrationSpecificPropertiesInstanceType.ServerMigration;

  drApplianceInventoryId?: armResourceIdentifier<[
    {
      type: "Microsoft.RecoveryServices/vaults/replicationFabrics/replicationProtectionContainers/replicationProtectableItems";
    },
    {
      type: "Microsoft.OffAzure/VMwareSites/machines";
    },
    {
      type: "Microsoft.OffAzure/ServerSites/machines";
    }
  ]>;
  currentJobId?: armResourceIdentifier<[
    {
      type: "Microsoft.RecoveryServices/vaults/replicationJobs";
    }
  ]>;
}
