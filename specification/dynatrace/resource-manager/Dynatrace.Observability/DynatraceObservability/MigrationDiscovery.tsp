import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "./MonitorResource.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

namespace Dynatrace.Observability;

/** A read-only migration discovery execution created by the monitor's startDiscovery action. */
@added(Versions.v2026_10_23_preview)
@parentResource(MonitorResource)
model MigrationDiscovery is ProxyResource<MigrationDiscoveryProperties, false> {
  @key("migrationName")
  @segment("migrations")
  @path
  @pattern("^[^/]+$")
  name: string;
}

/** The provisioning state of a migration discovery execution. */
@added(Versions.v2026_10_23_preview)
@lroStatus
union MigrationProvisioningState {
  string,

  /** Discovery and delivery to the Azure Migrate project completed successfully. */
  Succeeded: "Succeeded",

  /** Discovery or delivery to the Azure Migrate project failed. */
  Failed: "Failed",

  /** The migration discovery execution was canceled. */
  Canceled: "Canceled",

  /** The run has been durably accepted but discovery has not started. */
  Accepted: "Accepted",

  /** Discovery is executing. */
  InProgress: "InProgress",
}

/** The configuration and progress of a migration discovery execution. */
@added(Versions.v2026_10_23_preview)
model MigrationDiscoveryProperties {
  /** The fully qualified Azure resource ID of the monitor that accepted the run. */
  @visibility(Lifecycle.Read)
  monitor?: armResourceIdentifier<[
    {
      type: "Dynatrace.Observability/monitors";
    }
  ]>;

  /** The progress of discovery and delivery to the Azure Migrate project. */
  @visibility(Lifecycle.Read)
  provisioningState?: MigrationProvisioningState;

  /** Details of the discovery failure. Omitted when no error is present. */
  @visibility(Lifecycle.Read)
  error?: Azure.ResourceManager.CommonTypes.ErrorDetail;

  /** The UTC timestamp when the migration was created. */
  @visibility(Lifecycle.Read)
  createdAt?: utcDateTime;

  /** The UTC timestamp when the run was last updated. */
  @visibility(Lifecycle.Read)
  updatedAt?: utcDateTime;

  /** The fully qualified Azure resource ID of the Azure Migrate project associated with this discovery run. */
  @visibility(Lifecycle.Read)
  azureMigrateProjectResourceId: armResourceIdentifier<[
    {
      type: "Microsoft.Migrate/migrateProjects";
    }
  ]>;

  /** The opaque job identifier returned for this discovery run. This value is not an Azure resource ID. Omitted when no job identifier is available. */
  @visibility(Lifecycle.Read)
  jobArmId?: string;
}

/** All migration discovery resources associated with a monitor. */
@added(Versions.v2026_10_23_preview)
model MigrationDiscoveryListResult {
  /** The complete list of migration discovery resources for the monitor. */
  @pageItems
  value: MigrationDiscovery[];
}

/** The input for starting discovery against an Azure Migrate project. */
@added(Versions.v2026_10_23_preview)
model StartDiscoveryContent {
  /** The fully qualified Azure resource ID of the Azure Migrate project that receives the discovered resources. */
  azureMigrateProjectResourceId: armResourceIdentifier<[
    {
      type: "Microsoft.Migrate/migrateProjects";
    }
  ]>;
}

/** The Dynatrace credential required only by the startDiscovery action. */
@added(Versions.v2026_10_23_preview)
model MigrationDiscoveryToken {
  /** The Dynatrace credential used to discover migration resources. Never returned in responses or required when listing migrations or polling operation status. */
  @header("DT-MIGRATE-TOKEN")
  @secret
  @minLength(1)
  dynatraceMigrationToken: string;
}

/** Response headers identifying the request handled by the service. */
@added(Versions.v2026_10_23_preview)
model MigrationDiscoveryResponseHeaders {
  /** The unique, server-generated identifier of this request. */
  @header("x-ms-request-id")
  requestId: string;
}

/** Long-running operation headers for the startDiscovery action. */
@added(Versions.v2026_10_23_preview)
model MigrationDiscoveryLroHeaders {
  ...ArmLroLocationHeader<
    FinalResult = Azure.ResourceManager.CommonTypes.OperationStatusResult,
    UrlValue = url
  >;
  ...Azure.Core.Foundations.RetryAfterHeader;
  ...MigrationDiscoveryResponseHeaders;

  /** The fully qualified Azure resource ID of the migration discovery resource created by this request. This is a resource ID, not the operation-status polling URL. */
  @header("Migration-Resource-Uri")
  migrationResourceId: armResourceIdentifier<[
    {
      type: "Dynatrace.Observability/monitors/migrations";
    }
  ]>;
}

/** Discovery actions on a Dynatrace monitor. */
@added(Versions.v2026_10_23_preview)
@armResourceOperations
interface Monitors {
  /** Starts discovery and creates a service-named migration record under the monitor, returning operation status on completion. */
  startDiscovery is ArmResourceActionAsync<
    MonitorResource,
    StartDiscoveryContent,
    Azure.ResourceManager.CommonTypes.OperationStatusResult,
    LroHeaders = MigrationDiscoveryLroHeaders,
    Parameters = MigrationDiscoveryToken
  >;
}

/** Read-only migration discovery resources under a monitor. */
@added(Versions.v2026_10_23_preview)
@armResourceOperations
interface Migrations {
  /** Gets a migration discovery resource by its service-generated identifier. */
  get is ArmResourceRead<
    MigrationDiscovery,
    Response = ArmResponse<MigrationDiscovery> &
      MigrationDiscoveryResponseHeaders
  >;

  /** Lists all migration discovery resources for the monitor without pagination. */
  list is ArmResourceListByParent<
    MigrationDiscovery,
    Response = ArmResponse<MigrationDiscoveryListResult> &
      MigrationDiscoveryResponseHeaders
  >;
}

@@doc(
  MigrationDiscovery.name,
  "The service-generated unique identifier of the discovery run."
);
@@doc(
  Monitors.startDiscovery::parameters.body,
  "The Azure Migrate project that receives the discovered resources."
);
