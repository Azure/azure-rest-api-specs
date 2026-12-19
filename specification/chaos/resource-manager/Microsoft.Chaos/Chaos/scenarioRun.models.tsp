import "@typespec/rest";
import "@typespec/http";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./scenario.models.tsp";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using Azure.Core;
using Azure.Core.Traits;
using TypeSpec.Versioning;

namespace Microsoft.Chaos;

/**
 * Indicates the scenario run is still in progress. Clients polling via the
 * Location header should continue polling until a 200 response is returned.
 * The body reflects the current run state at the time of the poll.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model ScenarioRunInProgressResponse {
  ...AcceptedResponse;

  /**
   * The URL where the status of the long-running operation can be polled.
   */
  @header("Location")
  location: url;

  /**
   * The number of seconds the client should wait before polling again.
   */
  @removed(Microsoft.Chaos.Versions.v2026_11_01)
  @renamedFrom(Microsoft.Chaos.Versions.v2026_11_01, "retryAfter")
  @minValue(0)
  @maxValue(2147483647)
  @header("Retry-After")
  retryAfterLegacy?: int32;

  /**
   * The number of seconds the client should wait before polling again.
   */
  @added(Microsoft.Chaos.Versions.v2026_11_01)
  @minValue(10)
  @maxValue(600)
  @header("Retry-After")
  retryAfter?: int32;

  /**
   * The current scenario run state at the time of the poll.
   */
  @bodyRoot body: ScenarioRun;
}

/**
 * Model that represents the scenario run.
 */
@parentResource(Scenario)
model ScenarioRun
  is Azure.ResourceManager.ProxyResource<ScenarioRunProperties> {
  ...ResourceNameParameter<
    Resource = ScenarioRun,
    KeyName = "runId",
    SegmentName = "runs",
    NamePattern = "^[a-fA-F0-9]{8}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{12}$"
  >;
}

/**
 * Model that represents the properties of the scenario run.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "No direct write operations against this resource, only via POST operations surfaced as LROs."
model ScenarioRunProperties {
  /**
   * The workspace name.
   */
  @visibility(Lifecycle.Read)
  workspaceName: string;

  /**
   * The scenario name.
   */
  @visibility(Lifecycle.Read)
  scenarioName: string;

  /**
   * The scenario configuration name.
   */
  @visibility(Lifecycle.Read)
  scenarioConfigurationName: string;

  /**
   * The principal id for the managed identity used for the run.
   */
  @visibility(Lifecycle.Read)
  managedIdentityPrincipalId: string;

  /**
   * The resource snapshot ID this run is pinned to. Resolved from the scenario's
   * pinned evaluation snapshot (template scenarios) or the latest discovery
   * snapshot (custom scenarios) at run creation, ensuring the run executes against
   * the same set of discovered resources that produced the recommendation.
   */
  @added(Microsoft.Chaos.Versions.v2026_08_01_preview)
  @visibility(Lifecycle.Read)
  resourceSnapshotId?: string;

  /**
   * The scenario run status.
   */
  @visibility(Lifecycle.Read)
  @lroStatus
  status: ScenarioRunState;

  /**
   * All resources discovered for the scenario run.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["id"])
  resources: ScenarioRunResource[];

  /**
   * Resources that matched the scenario's target resource types but were excluded
   * from fault injection by the configuration's resource-targeting filters
   * (for example zone, location, or explicit exclusions). These resources will not be impacted by the run.
   */
  @added(Microsoft.Chaos.Versions.v2026_08_01_preview)
  @visibility(Lifecycle.Read)
  @identifiers(#["id"])
  excludedResources?: ScenarioRunResource[];

  /**
   * System or infrastructure errors encountered during the scenario run.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  errors?: OperationError[];

  /**
   * Customer-actionable warnings encountered during the scenario run.
   */
  @added(Microsoft.Chaos.Versions.v2026_11_01)
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  warnings?: ScenarioRunWarning[];

  /**
   * Business errors from fault injection — permission and resource state issues.
   */
  @removed(Microsoft.Chaos.Versions.v2027_01_01_preview)
  @renamedFrom(Microsoft.Chaos.Versions.v2027_01_01_preview, "executionErrors")
  @visibility(Lifecycle.Read)
  legacyExecutionErrors?: ScenarioErrors;

  /**
   * Business errors encountered during the scenario run, including permission and resource state issues. For failed or canceled runs, `resource` may include entries for confirmed fault cleanup failures. The absence of an entry does not mean cleanup succeeded.
   */
  @added(Microsoft.Chaos.Versions.v2027_01_01_preview)
  @visibility(Lifecycle.Read)
  executionErrors?: ScenarioErrors;

  /**
   * The scenario run json.
   */
  @visibility(Lifecycle.Read)
  scenarioRunJson?: string;

  /**
   * The scenario run summary.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["actionUrn"])
  scenarioRunSummary?: ScenarioRunSummaryAction[];

  /**
   * When the scenario run was started.
   */
  @visibility(Lifecycle.Read)
  startTime: utcDateTime;

  /**
   * When the scenario run was completed.
   */
  @visibility(Lifecycle.Read)
  endTime?: utcDateTime;

  /**
   * Zone resolution information. Present when the scenario configuration
   * used physical zone targeting (`physicalZones`). Contains the mode,
   * requested physical zones, and per-subscription logical zone mappings.
   */
  @visibility(Lifecycle.Read)
  zoneResolution?: ZoneResolutionInfo;
}

/**
 * Information about how physical zones were resolved to logical zones
 * for each subscription during scenario execution.
 */
model ZoneResolutionInfo {
  /**
   * The zone targeting mode used for this run.
   * `logical` — customer specified logical zone identifiers directly.
   * `physical` — customer specified physical zone identifiers; the system
   * resolved them to per-subscription logical zones at execution time.
   */
  @visibility(Lifecycle.Read)
  mode: ZoneResolutionMode;

  /**
   * The physical zone identifiers requested by the customer in the
   * scenario configuration (e.g., `["westus2-az1"]`).
   * Empty array when `mode` is `logical`.
   */
  @visibility(Lifecycle.Read)
  requestedPhysicalZones: string[];

  /**
   * Per-subscription zone resolution results. Each entry maps a subscription
   * to the logical zone resolved from the requested physical zone.
   * Empty when `mode` is `logical`.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["subscriptionId"])
  subscriptionZoneMappings: ZoneResolutionMapping[];
}

/**
 * Maps a single subscription to its physical-to-logical zone resolutions.
 */
model ZoneResolutionMapping {
  /**
   * The subscription ID (e.g., `"6b052e15-03d3-4f17-b2e1-be7f07588291"`).
   */
  @visibility(Lifecycle.Read)
  subscriptionId: string;

  /**
   * The physical-to-logical zone mappings for this subscription.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["physicalZone"])
  zoneMappings: PhysicalToLogicalZoneMapping[];
}

/**
 * Maps a physical zone to the resolved logical zone for a given subscription.
 */
model PhysicalToLogicalZoneMapping {
  /**
   * The physical availability zone (e.g., `"westus2-az1"`).
   */
  @visibility(Lifecycle.Read)
  physicalZone: string;

  /**
   * The logical availability zone resolved for this subscription
   * (e.g., `"1"`, `"2"`, `"3"`).
   */
  @visibility(Lifecycle.Read)
  logicalZone: string;
}

/**
 * The zone resolution mode for a scenario run.
 */
union ZoneResolutionMode {
  string,

  /**
   * Logical zone mode — customer specified logical zone identifiers directly.
   */
  Logical: "logical",

  /**
   * Physical zone mode — system resolved physical zones to per-subscription
   * logical zones at execution time.
   */
  Physical: "physical",
}

/**
 * Model that represents the scenario run action.
 */
model ScenarioRunSummaryAction {
  /**
   * The resources associated with the specified action.
   */
  @removed(Microsoft.Chaos.Versions.v2026_11_01)
  @renamedFrom(Microsoft.Chaos.Versions.v2026_11_01, "resources")
  @visibility(Lifecycle.Read)
  @identifiers(#["id"])
  resourcesLegacy: ScenarioRunResource[];

  /**
   * The resources associated with the specified action, including the concrete targets
   * evaluated during execution.
   */
  @added(Microsoft.Chaos.Versions.v2026_11_01)
  @visibility(Lifecycle.Read)
  @identifiers(#["id"])
  resources: ScenarioRunSummaryResource[];

  /**
   * The urn for the given chaos action.
   */
  @visibility(Lifecycle.Read)
  @key
  actionUrn: string;

  /**
   * The state of the action.
   */
  @visibility(Lifecycle.Read)
  state: ScenarioSummaryState;

  /**
   * When the action was started.
   */
  @visibility(Lifecycle.Read)
  startedAt?: utcDateTime;

  /**
   * When the action was completed.
   */
  @visibility(Lifecycle.Read)
  completedAt?: utcDateTime;

  /**
   * Structured information about the action failure.
   */
  @added(Microsoft.Chaos.Versions.v2026_11_01)
  @visibility(Lifecycle.Read)
  error?: ActionError;

  /**
   * Whether this action's failure was suppressed by the effective `failureBehavior`
   * and therefore did not fail the scenario run. Present only for actions in the
   * `Failed` state; absent otherwise.
   */
  @added(Microsoft.Chaos.Versions.v2026_11_01)
  @visibility(Lifecycle.Read)
  failureSuppressed?: boolean;
}

/**
 * Structured information about a scenario action failure.
 */
@added(Microsoft.Chaos.Versions.v2026_11_01)
model ActionError {
  /**
   * The stable code that identifies the action failure.
   */
  @visibility(Lifecycle.Read)
  code: string;

  /**
   * The customer-safe description of the action failure.
   */
  @visibility(Lifecycle.Read)
  message: string;

  /**
   * Additional customer-safe details about the action failure.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  details?: ActionErrorDetail[];
}

/**
 * Additional information about a scenario action failure.
 */
@added(Microsoft.Chaos.Versions.v2026_11_01)
model ActionErrorDetail {
  /**
   * The stable code that identifies the failure detail.
   */
  @visibility(Lifecycle.Read)
  code: string;

  /**
   * The customer-safe description of the failure detail.
   */
  @visibility(Lifecycle.Read)
  message: string;

  /**
   * The target associated with the failure detail.
   */
  @visibility(Lifecycle.Read)
  target?: string;
}

/**
 * Customer-actionable warning associated with a scenario run.
 */
@added(Microsoft.Chaos.Versions.v2026_11_01)
model ScenarioRunWarning {
  /**
   * The stable code that identifies the warning.
   */
  @visibility(Lifecycle.Read)
  code: string;

  /**
   * The customer-safe description of the warning.
   */
  @visibility(Lifecycle.Read)
  message: string;

  /**
   * Additional customer-safe details about the warning.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  details?: ScenarioRunWarningDetail[];
}

/**
 * Additional information about a scenario run warning.
 */
@added(Microsoft.Chaos.Versions.v2026_11_01)
model ScenarioRunWarningDetail {
  /**
   * The stable code that identifies the warning detail.
   */
  @visibility(Lifecycle.Read)
  code: string;

  /**
   * The customer-safe description of the warning detail.
   */
  @visibility(Lifecycle.Read)
  message: string;

  /**
   * The target associated with the warning detail.
   */
  @visibility(Lifecycle.Read)
  target?: string;
}

/**
 * Model that represents the scenario run resource.
 */
model ScenarioRunResource {
  /**
   * The resource id.
   */
  @visibility(Lifecycle.Read)
  @key
  id: string;
}

/**
 * Model that represents a resource associated with a scenario run action.
 */
@added(Microsoft.Chaos.Versions.v2026_11_01)
model ScenarioRunSummaryResource {
  /**
   * The resource ID.
   */
  @visibility(Lifecycle.Read)
  @key
  id: string;

  /**
   * The resources affected during action execution.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["id"])
  affectedResources?: ScenarioRunEffectiveTarget[];
}

/**
 * Model that represents the outcome for a concrete action target.
 */
@added(Microsoft.Chaos.Versions.v2026_11_01)
model ScenarioRunEffectiveTarget {
  /**
   * The target resource ID.
   */
  @visibility(Lifecycle.Read)
  @key
  id: string;

  /**
   * The target execution state.
   */
  @visibility(Lifecycle.Read)
  state: ScenarioRunTargetState;

  /**
   * When target processing started.
   */
  @visibility(Lifecycle.Read)
  startedAt?: utcDateTime;

  /**
   * When target processing completed.
   */
  @visibility(Lifecycle.Read)
  completedAt?: utcDateTime;
}

/**
 * Enum of the execution states for a concrete action target.
 */
@added(Microsoft.Chaos.Versions.v2026_11_01)
union ScenarioRunTargetState {
  string,

  /**
   * The action completed successfully for the target.
   */
  Succeeded: "Succeeded",

  /**
   * Evaluation determined that the action cannot apply because the target lacks required
   * properties or capabilities, or does not satisfy the action criteria. For example,
   * a SQL server without failover configured.
   */
  NotApplicable: "NotApplicable",

  /**
   * The action applies, but execution intentionally made no change because the target is
   * already in the desired state or the change would not be safely recoverable. For example,
   * a virtual machine that is already shut down.
   */
  Skipped: "Skipped",

  /**
   * Evaluation, authorization, lookup, mutation, or cleanup failed for the target.
   */
  Failed: "Failed",
}

/**
 * Enum of the scenario run summary action state.
 */
union ScenarioSummaryState {
  string,

  /**
   * The action is pending and has not started.
   */
  Pending: "Pending",

  /**
   * The action is in the process of starting.
   */
  Starting: "Starting",

  /**
   * The action is in the process of running.
   */
  Running: "Running",

  /**
   * The action is in the process of stopping.
   */
  Stopping: "Stopping",

  /**
   * The action has completed successfully.
   */
  Succeeded: "Succeeded",

  /**
   * The action is in the process of being canceled.
   */
  Canceling: "Canceling",

  /**
   * The action has been canceled.
   */
  Canceled: "Canceled",

  /**
   * The action is failing due to an error.
   */
  FailingOnError: "FailingOnError",

  /**
   * The action has failed.
   */
  Failed: "Failed",

  /**
   * The action was skipped.
   */
  Skipped: "Skipped",
}

/**
 * Enum of the scenario run state.
 */
union ScenarioRunState {
  string,

  /**
   * The scenario run has been queued and is waiting to start.
   */
  Queued: "Queued",

  /**
   * The scenario run is in the process of being resolved.
   */
  Resolving: "Resolving",

  /**
   * The scenario run is in the process of being generated.
   */
  Generating: "Generating",

  /**
   * The scenario run is in the process of being validated.
   */
  Validating: "Validating",

  /**
   * The scenario run validation has completed successfully.
   */
  ValidationSucceeded: "ValidationSucceeded",

  /**
   * The scenario run is in the process of being started.
   */
  Starting: "Starting",

  /**
   * The scenario run is in the process of being prepared.
   */
  Preparing: "Preparing",

  /**
   * The scenario run is in the process of running.
   */
  Running: "Running",

  /**
   * The scenario run is in the process of being cleaned up.
   */
  CleaningUp: "CleaningUp",

  /**
   * The scenario run is in the process of being canceled.
   */
  Canceling: "Canceling",

  /**
   * The scenario run has been canceled.
   */
  @lroCanceled
  Canceled: "Canceled",

  /**
   * The scenario run has completed successfully.
   */
  @lroSucceeded
  Succeeded: "Succeeded",

  /**
   * The scenario run completed, but one or more actions failed and every one of those
   * failures was suppressed by the effective `failureBehavior`.
   */
  @added(Microsoft.Chaos.Versions.v2026_11_01)
  @lroSucceeded
  PartiallySucceeded: "PartiallySucceeded",

  /**
   * The scenario run has failed.
   */
  @lroFailed
  Failed: "Failed",
}

/**
 * Model that represents a list of scenario runs and a link for pagination.
 */
model ScenarioRunListResult is Azure.Core.Page<ScenarioRun>;
