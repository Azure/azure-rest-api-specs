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
  @doc("Description of the wave.")
  description?: string;

  @doc("Display Name of the wave.")
  displayName: string;

  @doc("ARG query and other details to create workloads within a wave")
  arg: Arg;

  @doc("The status of the wave.")
  @visibility(Lifecycle.Read)
  status?: string;

  @doc("Planned start date of the wave.")
  plannedStartDate: utcDateTime;

  @doc("Planned completion date of the wave.")
  plannedCompletionDate?: utcDateTime;

  @doc("Actual start date of the wave.")
  @visibility(Lifecycle.Read)
  actualStartDate?: utcDateTime;

  @doc("The current stage of the wave.")
  @visibility(Lifecycle.Read)
  stage?: string;

  @doc("Execution mode for the migration process.")
  @added(ApiVersions.v2026_09_01_preview)
  @visibility(Lifecycle.Read)
  executionMode?: ExecutionMode;

  @doc("Normalized migration status of the wave.")
  @added(ApiVersions.v2026_09_01_preview)
  @visibility(Lifecycle.Read)
  migrationStatus?: MigrationStatus;

  /** Waves this wave depends on. On update, omit this property to keep the dependencies, or send an empty array to clear them. */
  @added(ApiVersions.v2026_09_01_preview)
  @identifiers(#["waveArmId"])
  dependsOn?: WaveDependency[];

  /** UTC time when the service created the wave. */
  @added(ApiVersions.v2026_09_01_preview)
  @visibility(Lifecycle.Read)
  createdTimestamp?: utcDateTime;

  /** UTC time when the service last updated the wave. */
  @added(ApiVersions.v2026_09_01_preview)
  @visibility(Lifecycle.Read)
  updatedTimestamp?: utcDateTime;
}

/** A prerequisite wave in the same migration project. */
@added(ApiVersions.v2026_09_01_preview)
model WaveDependency {
  /** Resource ID of the prerequisite wave. */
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
