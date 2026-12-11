import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./EHNamespace.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.Versioning;
using Azure.ClientGenerator.Core;

namespace Microsoft.EventHub;

/**
 * The status of the SKU migration of an Event Hubs namespace.
 */
@added(Versions.v2026_09_01_preview)
model NamespaceMigrationStatus {
  /**
   * Fully qualified resource ID of the migration.
   */
  @visibility(Lifecycle.Read)
  id?: string;

  /**
   * The name of the migration.
   */
  @visibility(Lifecycle.Read)
  name?: string;

  /**
   * The type of the resource.
   */
  @visibility(Lifecycle.Read)
  type?: string;

  /**
   * The geo-location where the resource lives
   */
  @visibility(Lifecycle.Read)
  location?: string;

  /**
   * The target SKU of the migration.
   */
  @visibility(Lifecycle.Read)
  sku?: Sku;

  /**
   * The properties of the namespace migration.
   */
  @visibility(Lifecycle.Read)
  properties?: NamespaceMigrationProperties;
}

/**
 * The properties of a namespace migration.
 */
@added(Versions.v2026_09_01_preview)
model NamespaceMigrationProperties {
  /**
   * The migration settings.
   */
  migration?: NamespaceMigrationDetails;
}

/**
 * The replication lag details for a namespace migration.
 */
@added(Versions.v2026_09_01_preview)
model NamespaceMigrationReplicationLags {
  /**
   * The replication lag properties.
   */
  properties?: ReplicationLagProperties;
}

/**
 * The properties describing replication lag during a namespace migration.
 */
@added(Versions.v2026_09_01_preview)
model ReplicationLagProperties {
  /**
   * The descriptions of the counters reported in the replication lags.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["name"])
  counterDescriptions?: ReplicationLagCounter[];

  /**
   * The replication lag information, broken down by target.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["name"])
  replicationLags?: ReplicaLagInfo[];
}

@added(Versions.v2026_09_01_preview)
@armResourceOperations
interface NamespaceMigrations {
  /**
   * Triggers a migration of the namespace to a new SKU across the specified target locations.
   */
  @action("triggerSkuMigration")
  triggerSkuMigration is ArmResourceActionNoResponseContentAsync<
    EHNamespace,
    NamespaceMigrationConfiguration,
    LroHeaders = ArmCombinedLroHeaders &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = ErrorResponse
  >;

  /**
   * Terminates an in-progress namespace migration.
   */
  @action("terminateSkuMigration")
  terminateSkuMigration is ArmResourceActionNoResponseContentAsync<
    EHNamespace,
    void,
    LroHeaders = ArmCombinedLroHeaders &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = ErrorResponse
  >;

  /**
   * Gets the current status of the SKU migration of the namespace.
   */
  @action("getSkuMigrationStatus")
  getSkuMigrationStatus is ArmResourceActionSync<
    EHNamespace,
    void,
    NamespaceMigrationStatus,
    Error = ErrorResponse
  >;

  /**
   * Gets the replication lags of the SKU migration of the namespace.
   */
  @action("getSkuMigrationReplicationLags")
  getSkuMigrationReplicationLags is ArmResourceActionSync<
    EHNamespace,
    void,
    NamespaceMigrationReplicationLags,
    Error = ErrorResponse
  >;
}

@@doc(NamespaceMigrations.triggerSkuMigration::parameters.body,
  "Parameters that describe the target SKU and locations for the namespace migration."
);
@@clientName(NamespaceMigrations.triggerSkuMigration::parameters.body,
  "parameters"
);
