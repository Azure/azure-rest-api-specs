import "../../Common/ArmModels/AzureResourceProperties.tsp";
import "../Enums/Enums.tsp";
import "../../Common/ArmModels/MigrateProject.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

namespace Microsoft.Migrate;

@added(ApiVersions.v2025_03_30_preview)
@doc("Migration Wave resource.")
@parentResource(MigrateProject)
model Wave is ProxyResource<WaveProperties> {
  @doc("Migration Wave Resource")
  @key("waveName")
  @segment("waves")
  @path
  // "^[^<>&:\\?\/#\x00-\x1F\x7F]{1,260}$"
  @pattern("^[^<>&:\\?/#]{1,260}$")
  name: string;

  ...EntityTagProperty;
}

@doc("Migration Wave Properties class.")
model WaveProperties is AzureResourceProperties {
  #suppress "@azure-tools/typespec-azure-core/no-nullable" "The Wave contract accepts and returns a null description."
  @doc("Description of the wave.")
  @typeChangedFrom(ApiVersions.v2026_09_01_preview, string)
  description?: string | null;

  @doc("Display Name of the wave.")
  displayName: string;

  @doc("ARG query and other details to create workloads within a wave")
  arg: Arg;

  #suppress "@azure-tools/typespec-azure-core/no-nullable" "The service can return a null schedule status before one is available."
  @doc("The status of the wave.")
  @typeChangedFrom(ApiVersions.v2026_09_01_preview, string)
  @visibility(Lifecycle.Read)
  status?: string | null;

  #suppress "@azure-tools/typespec-azure-core/no-nullable" "An unscheduled wave can have an explicit null planned start date."
  @doc("Planned start date of the wave.")
  @madeOptional(ApiVersions.v2026_09_01_preview)
  @typeChangedFrom(ApiVersions.v2026_09_01_preview, utcDateTime)
  plannedStartDate?: utcDateTime | null;

  #suppress "@azure-tools/typespec-azure-core/no-nullable" "An unscheduled wave can have an explicit null planned completion date."
  @doc("Planned completion date of the wave.")
  @typeChangedFrom(ApiVersions.v2026_09_01_preview, utcDateTime)
  plannedCompletionDate?: utcDateTime | null;

  #suppress "@azure-tools/typespec-azure-core/no-nullable" "The service can return null before execution starts."
  @doc("Actual start date of the wave.")
  @typeChangedFrom(ApiVersions.v2026_09_01_preview, utcDateTime)
  @visibility(Lifecycle.Read)
  actualStartDate?: utcDateTime | null;

  @doc("The current stage of the wave.")
  @visibility(Lifecycle.Read)
  stage?: string;

  #suppress "@azure-tools/typespec-azure-core/no-nullable" "The service can return null for a wave without a recorded execution mode."
  @doc("Execution mode for the migration process.")
  @added(ApiVersions.v2026_09_01_preview)
  @visibility(Lifecycle.Read)
  executionMode?: ExecutionMode | null;

  @doc("Normalized migration status of the wave.")
  @added(ApiVersions.v2026_09_01_preview)
  @visibility(Lifecycle.Read)
  migrationStatus?: MigrationStatus;

  /** Waves this wave depends on. On update, omit this property or send null to keep the dependencies, or send an empty array to clear them. */
  #suppress "@azure-tools/typespec-azure-core/no-nullable" "The service treats null as no change to dependencies; an empty array clears them."
  @added(ApiVersions.v2026_09_01_preview)
  dependsOn?: WaveDependency[] | null;

  /** UTC time when the service created the wave. */
  #suppress "@azure-tools/typespec-azure-core/no-nullable" "The service can return null when no creation timestamp was recorded."
  @added(ApiVersions.v2026_09_01_preview)
  @visibility(Lifecycle.Read)
  createdTimestamp?: utcDateTime | null;

  /** UTC time when the service last updated the wave. */
  #suppress "@azure-tools/typespec-azure-core/no-nullable" "The service can return null when no update timestamp was recorded."
  @added(ApiVersions.v2026_09_01_preview)
  @visibility(Lifecycle.Read)
  updatedTimestamp?: utcDateTime | null;
}

/** A prerequisite wave in the same migration project. */
@added(ApiVersions.v2026_09_01_preview)
model WaveDependency {
  /** Resource ID of the prerequisite wave. */
  @key
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  waveArmId: armResourceIdentifier<[
    {
      type: "Microsoft.Migrate/migrateProjects/waves";
    }
  ]>;

  /** Why the current wave depends on the prerequisite wave. */
  reasons?: string;
}

/** Changes to an existing migration wave. */
@added(ApiVersions.v2026_09_01_preview)
model WavePatch {
  /** The wave properties to update. */
  properties: WavePatchProperties;
}

/** Properties that can be changed on an existing migration wave. */
@added(ApiVersions.v2026_09_01_preview)
model WavePatchProperties
  is OptionalProperties<PickProperties<
    WaveProperties,
    | "displayName"
    | "description"
    | "plannedStartDate"
    | "plannedCompletionDate"
    | "dependsOn"
  >>;

/** Snapshot returned when a wave update is accepted, before the updated resource is available. */
@added(ApiVersions.v2026_09_01_preview)
model WavePatchResult {
  ...Azure.ResourceManager.Foundations.ProxyResource;

  /** Wave properties available when the update was queued. */
  properties?: OptionalProperties<WaveProperties>;

  ...EntityTagProperty;
}

@doc("ARG query and other details to create workloads within a wave.")
model Arg {
  @doc("The query to create workloads within the wave.")
  query: string;
}

@doc("Inventory whose membership in a wave is changed. Specify at least one application or workload resource ID across the two lists. Omitted lists are treated as empty.")
@added(ApiVersions.v2026_09_01_preview)
model WaveInventory {
  @doc("The fully qualified Azure resource IDs of the applications whose wave membership is changed.")
  applicationIds?: armResourceIdentifier[];

  @doc("The fully qualified Azure resource IDs of the discovered workloads whose wave membership is changed.")
  workloadIds?: armResourceIdentifier[];
}
