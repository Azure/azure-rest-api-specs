import "@typespec/rest";
import "@typespec/http";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./scenario.models.tsp";
import "./common.models.tsp";

using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.ResourceManager;
using Azure.Core;
using Azure.Core.Traits;

namespace Microsoft.Chaos;

/**
 * Model that represents the scenario.
 */
@parentResource(Scenario)
model ScenarioConfiguration is ProxyResource<ScenarioConfigurationProperties> {
  ...ResourceNameParameter<
    Resource = ScenarioConfiguration,
    KeyName = "scenarioConfigurationName",
    SegmentName = "configurations",
    NamePattern = "^[^<>%&:?#/\\\\]+$"
  >;
}

/**
 * Model that represents the properties of the scenario configuration.
 */
model ScenarioConfigurationProperties {
  /**
   * Resource ID of the scenario this configuration applies to.
   */
  scenarioId: Azure.Core.armResourceIdentifier;

  /**
   * Runtime parameter values for the scenario. Keys must match parameter names defined in the scenario.
   */
  @identifiers(#["key"])
  parameters?: KeyValuePair[];

  /**
   * Exclusion criteria for protecting resources from fault injection.
   */
  @removed(Versions.v2026_08_01_preview)
  exclusions?: ConfigurationExclusions;

  /**
   * Most recent provisioning state for the given scenario resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Filter criteria used to constrain which discovered resources participate in fault injection.
   */
  @removed(Versions.v2026_08_01_preview)
  filters?: ConfigurationFilters;

  /**
   * Unified resource targeting policy that controls which discovered resources participate
   * in fault injection. Replaces the separate `exclusions` and `filters` properties with
   * symmetric include/exclude criteria.
   *
   * Include uses AND logic — a resource must match ALL active include dimensions.
   * Exclude uses OR logic — a resource is removed if it matches ANY exclude dimension.
   * When include and exclude conflict on the same resource, exclude wins.
   *
   * Null or omitted means all discovered resources participate (no targeting constraints).
   */
  @added(Versions.v2026_08_01_preview)
  resourceTargeting?: ResourceTargeting;
}

/**
 * Model that represents exclusion criteria for protecting resources from fault injection.
 * Uses union (OR) logic - a resource is excluded if it matches ANY criteria.
 */
model ConfigurationExclusions {
  /**
   * Array of specific resource IDs to exclude from fault injection.
   */
  resources?: Azure.Core.armResourceIdentifier[];

  /**
   * Array of tag key-value pairs. Resources with matching tags are excluded.
   */
  @identifiers(#["key"])
  tags?: KeyValuePair[];

  /**
   * Array of resource types. All resources of these types are excluded.
   */
  types?: string[];
}

/**
 * Model that represents filter criteria for constraining which discovered
 * resources participate in fault injection.
 *
 * Uses intersection (AND) logic — a resource is included only if it matches all criteria.
 */
model ConfigurationFilters {
  /**
   * Array of Azure location strings. Only resources in these locations are included.
   *
   * Null or omitted means all locations (no filter). Empty array means include nothing.
   */
  locations?: string[];

  /**
   * Array of availability zone identifiers ("1", "2", "3", "zone-redundant").
   * Only resources whose zones intersect this list are included.
   *
   * Null or omitted means all zones (including non-zonal). Empty array means include nothing.
   *
   * Mutually exclusive with `physicalZones` — set one or the other, not both.
   */
  zones?: string[];

  /**
   * Array of physical availability zone identifiers in `{region}-az{N}` format
   * (e.g., `"westus2-az1"`). Only resources in the corresponding logical zone
   * for each subscription are included.
   *
   * At execution time, each physical zone is resolved to per-subscription
   * logical zones via the Azure locations API. The resolved mapping is surfaced
   * on the scenario run response (`zoneResolution`).
   *
   * Null or omitted means physical zone targeting is not used.
   * Only one physical zone is supported in preview.
   *
   * Mutually exclusive with `zones` — set one or the other, not both.
   */
  physicalZones?: string[];
}

/**
 * Model that represents unified resource targeting with symmetric include/exclude criteria.
 * Both sides support the same set of dimensions.
 */
@added(Versions.v2026_08_01_preview)
model ResourceTargeting {
  /**
   * Inclusion criteria. Resources must match ALL active dimensions to be candidates.
   * Null or omitted means no inclusion filtering (all resources are candidates).
   */
  include?: ResourceTargetingCriteria;

  /**
   * Exclusion criteria. Resources matching ANY active dimension are removed.
   * Null or omitted means no exclusions applied.
   */
  exclude?: ResourceTargetingCriteria;
}

/**
 * Model that represents a set of targeting criteria for resource selection.
 * Used on both the include and exclude sides of ResourceTargeting.
 *
 * All dimensions use unified null/empty semantics:
 *   - Null or omitted means "no constraint" (this dimension is inactive).
 *   - Empty array is treated the same as null (no constraint).
 *   - Non-empty array means the dimension is active.
 */
@added(Versions.v2026_08_01_preview)
model ResourceTargetingCriteria {
  /**
   * Array of Azure location strings (e.g., "eastus", "westeurope", "global").
   * Case-insensitive, normalized form only (e.g., "eastus" not "East US").
   */
  locations?: string[];

  /**
   * Array of logical availability zone identifiers (e.g., "1", "2", "3", "zone-redundant").
   *
   * Mutually exclusive with `physicalZones` — set one or the other, not both.
   * When set, `locations` must also be set on the same side (zone IDs are only meaningful within a region).
   */
  zones?: string[];

  /**
   * Array of physical datacenter zone identifiers in `{region}-az{N}` format
   * (e.g., "westus2-az1"). Resolved to logical zones per-subscription at execution time.
   *
   * Mutually exclusive with `zones` — set one or the other, not both.
   */
  physicalZones?: string[];

  /**
   * Array of Azure resource type strings (e.g., "Microsoft.Compute/virtualMachines").
   * Case-insensitive equality. Supports trailing wildcard (e.g., "Microsoft.Compute/*").
   */
  types?: string[];

  /**
   * Array of tag key-value pairs for filtering by Azure resource tags.
   * Key and value are matched case-insensitively. Use "*" as value to match any value for a key.
   */
  @identifiers(#["key"])
  tags?: KeyValuePair[];

  /**
   * Array of fully qualified Azure resource IDs. Case-insensitive equality.
   */
  resources?: Azure.Core.armResourceIdentifier[];
}

@parentResource(ScenarioConfiguration)
@singleton("latest")
@removed(Versions.v2027_01_01_preview)
@renamedFrom(Versions.v2027_01_01_preview, "Validation")
model LegacyValidation is ProxyResource<ValidationProperties> {
  ...ResourceNameParameter<
    Resource = LegacyValidation,
    KeyName = "validationName",
    SegmentName = "validations"
  >;
}

/**
 * A retained scenario-configuration validation result.
 */
@added(Versions.v2027_01_01_preview)
@parentResource(ScenarioConfiguration)
model Validation is ProxyResource<ValidationProperties> {
  ...ResourceNameParameter<
    Resource = Validation,
    KeyName = "validationName",
    SegmentName = "validations",
    NamePattern = "^(latest|[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})$"
  >;
}

/**
 * Model that represents the properties of the scenario validation.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "kinda resource"
model ValidationProperties {
  /**
   * The scenario validation status.
   */
  @removed(Versions.v2027_01_01_preview)
  @renamedFrom(Versions.v2027_01_01_preview, "status")
  @visibility(Lifecycle.Read)
  @lroStatus
  statusBeforeRetainedReads: LegacyScenarioValidationState;

  /**
   * The validation status. RequiresAttention and NoResolvedResources are completed verdicts, not processing failures. Failed and Canceled mean that processing ended without a verdict.
   */
  @added(Versions.v2027_01_01_preview)
  @visibility(Lifecycle.Read)
  status: ScenarioValidationState;

  /**
   * The scenario validation UTC start time.
   */
  @visibility(Lifecycle.Read)
  startTime: utcDateTime;

  /**
   * Execution plan created from validation. This plan will be executed as-is on next scenario execution.
   */
  @removed(Versions.v2027_01_01_preview)
  @renamedFrom(Versions.v2027_01_01_preview, "executionPlanJson")
  executionPlanJsonBeforeRetainedReads?: string;

  /**
   * The execution plan recorded by this validation. It describes the plan at validation time; this retained result does not establish which plan a later scenario execution uses.
   */
  @added(Versions.v2027_01_01_preview)
  executionPlanJson?: string;

  /**
   * The scenario validation UTC end time.
   */
  @visibility(Lifecycle.Read)
  endTime?: utcDateTime;

  /**
   * Resources that matched the scenario's target resource types and will be impacted
   * by the run, resolved after applying the configuration's resource-targeting filters.
   */
  @added(Versions.v2026_08_01_preview)
  @visibility(Lifecycle.Read)
  @identifiers(#["id"])
  resources?: ScenarioRunResource[];

  /**
   * Resources that matched the scenario's target resource types but were excluded
   * from fault injection by the configuration's resource-targeting filters
   * (for example zone, location, or explicit exclusions). These resources will not be impacted.
   */
  @added(Versions.v2026_08_01_preview)
  @visibility(Lifecycle.Read)
  @identifiers(#["id"])
  excludedResources?: ScenarioRunResource[];

  /**
   * System or infrastructure errors encountered during validation.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  errors?: OperationError[];

  /**
   * Business errors from validation — permission and resource state issues.
   */
  validationErrors?: ScenarioErrors;
}

/**
 * Model that represents the scenario run result.
 */
model ScenarioRunResult {
  /**
   * The resource id of the latest scenario run.
   */
  @visibility(Lifecycle.Read)
  runResourceId: string;

  /**
   * The time when the last scenario run was started.
   */
  @visibility(Lifecycle.Read)
  startedAt: utcDateTime;
}

/**
 * Model that represents the scenario run errors.
 */
model ScenarioErrors {
  /**
   * Error code for internal server errors.
   */
  errorCode?: string;

  /**
   * Error message for internal server errors.
   */
  errorMessage?: string;

  /**
   * Any permission errors associated with the scenario run.
   */
  @removed(Versions.v2027_01_01_preview)
  @renamedFrom(Versions.v2027_01_01_preview, "permission")
  @visibility(Lifecycle.Read)
  @identifiers(#["resourceId"])
  permissionErrors: PermissionError[];

  /**
   * Recorded permission error causes for this result. Multiple items can refer to the same resource.
   */
  @added(Versions.v2027_01_01_preview)
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  permission: PermissionError[];

  /**
   * Any resource state errors associated with the scenario run.
   */
  @removed(Versions.v2027_01_01_preview)
  @renamedFrom(Versions.v2027_01_01_preview, "resource")
  @visibility(Lifecycle.Read)
  @identifiers(#["resourceId"])
  resourceStateErrors: ResourceStateError[];

  /**
   * Recorded resource error causes for this result. Multiple items can refer to the same resource.
   */
  @added(Versions.v2027_01_01_preview)
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  resource: ResourceStateError[];
}

/**
 * Model that represents the permission error.
 */
model PermissionError {
  /**
   * The resource id for the affected resource.
   */
  @visibility(Lifecycle.Read)
  resourceId: Azure.Core.armResourceIdentifier;

  /**
   * The missing permissions.
   */
  @visibility(Lifecycle.Read)
  missingPermissions: string[];

  /**
   * The required permissions.
   */
  @visibility(Lifecycle.Read)
  requiredPermissions: string[];

  /**
   * The recommended roles.
   */
  @visibility(Lifecycle.Read)
  recommendedRoles: string[];

  /**
   * The identity.
   */
  @visibility(Lifecycle.Read)
  identity?: EntraIdentity;

  /**
   * The error message describing the permission validation failure, when the
   * failure carries a distinct message (for example, when the target could not
   * be read to evaluate access).
   */
  @added(Versions.v2026_08_01_preview)
  @visibility(Lifecycle.Read)
  errorMessage?: string;

  /**
   * Authored Actions associated with this specific error cause. Omitted when no association information is available.
   * This property is omitted from workspace discovery permission warnings.
   */
  @added(Versions.v2027_01_01_preview)
  @visibility(Lifecycle.Read)
  actionAssociation?: ScenarioErrorActionAssociation;
}

/**
 * Model that represents the Azure Entra identity.
 */
model EntraIdentity {
  /**
   * The identity object id.
   */
  @visibility(Lifecycle.Read)
  objectId: string;

  /**
   * The identity tenant id.
   */
  @visibility(Lifecycle.Read)
  tenantId: string;
}

/**
 * Model that represents the resource state error.
 */
model ResourceStateError {
  /**
   * The resource id for the affected resource.
   */
  @visibility(Lifecycle.Read)
  resourceId: Azure.Core.armResourceIdentifier;

  /**
   * The error code.
   */
  @removed(Versions.v2027_01_01_preview)
  @renamedFrom(Versions.v2027_01_01_preview, "errorCode")
  @typeChangedFrom(Versions.v2026_11_01, int32)
  @visibility(Lifecycle.Read)
  legacyErrorCode: string;

  /**
   * A Chaos-authored resource error code. This API version returns `UnclassifiedResourceError` instead of the legacy `"-1"` sentinel. Use `errorMessage` for available details about the failure.
   * Clients must tolerate unknown future string values. This code is not a provider-native code or permission classification and does not establish authorization, successful execution, or cleanup.
   */
  @added(Versions.v2027_01_01_preview)
  @visibility(Lifecycle.Read)
  errorCode: string;

  /**
   * The error message.
   */
  @visibility(Lifecycle.Read)
  errorMessage: string;

  /**
   * The remediation uri.
   */
  @visibility(Lifecycle.Read)
  remediationUri: string;

  /**
   * Authored Actions associated with this specific error cause. Omitted when no association information is available.
   */
  @added(Versions.v2027_01_01_preview)
  @visibility(Lifecycle.Read)
  actionAssociation?: ScenarioErrorActionAssociation;
}

/**
 * Recorded attribution of one error cause to authored scenario Actions. Association does not authorize role assignments or establish successful fault execution or cleanup.
 */
@added(Versions.v2027_01_01_preview)
model ScenarioErrorActionAssociation {
  /**
   * Whether the complete contributor set is recorded. Check this first: only Complete makes actions meaningful. Any other value, including an unknown future value, establishes nothing about which authored Actions contributed, whether actions is absent or empty.
   */
  @visibility(Lifecycle.Read)
  status: ScenarioErrorActionAssociationStatus;

  /**
   * The exact contributor set for this error cause. Interpret it only when status is Complete; an empty set then means it is positively known that no authored Action contributed. For any other status the service omits this property, so an absent or empty set carries no information. Some clients expose an absent collection as empty, so check status before reading this set.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["actionName", "relation"])
  actions?: ScenarioErrorActionReference[];
}

/**
 * An authored Action that contributed to a specific error cause in this result.
 */
@added(Versions.v2027_01_01_preview)
model ScenarioErrorActionReference {
  /**
   * The exact ScenarioAction.name from the scenario definition snapshot used to produce this result, not the provider fault/version actionId or a name resolved from the current mutable scenario.
   */
  @visibility(Lifecycle.Read)
  actionName: string;

  /**
   * How the Action contributed to this error cause. An unknown relation must not be interpreted as evidence that the Action executed.
   */
  @visibility(Lifecycle.Read)
  relation: ScenarioErrorActionRelation;
}

/**
 * Availability of the complete authored-Action contributor set for an error cause.
 */
@added(Versions.v2027_01_01_preview)
union ScenarioErrorActionAssociationStatus {
  string,

  /**
   * The complete contributor set is recorded in actions. An empty set means it is positively known that no authored Action contributed.
   */
  Complete: "Complete",

  /**
   * The complete contributor set cannot be determined. The service omits actions; an absent or empty set carries no information.
   */
  Indeterminate: "Indeterminate",

  /**
   * Contributor evidence was not recorded for this result. The service omits actions; an absent or empty set carries no information.
   */
  NotRecorded: "NotRecorded",
}

/**
 * The stage in which an authored Action contributed to an error cause.
 */
@added(Versions.v2027_01_01_preview)
union ScenarioErrorActionRelation {
  string,

  /**
   * Validation of the Action contributed to the error. This does not imply that the Action executed.
   */
  Validated: "Validated",

  /**
   * An actual execution attempt of the Action contributed to the error. This does not imply that the fault took effect.
   */
  Executed: "Executed",

  /**
   * A prerequisite of the Action contributed to the error. This does not imply that the Action was dispatched.
   */
  Requirement: "Requirement",
}

/**
 * Enum of the scenario validation state.
 */
@removed(Versions.v2027_01_01_preview)
@renamedFrom(Versions.v2027_01_01_preview, "ScenarioValidationState")
union LegacyScenarioValidationState {
  string,

  /**
   * The scenario validation is in a resolving state.
   */
  Resolving: "Resolving",

  /**
   * The scenario validation is in a generating state.
   */
  Generating: "Generating",

  /**
   * The scenario validation is in a validating state.
   */
  Validating: "Validating",

  /**
   * The scenario validation has been accepted.
   */
  Accepted: "Accepted",

  /**
   * The scenario validation has not yet started.
   */
  NotStarted: "NotStarted",

  /**
   * The scenario validation reflects a state that requires attention.
   * This is a terminal failure state indicating validation issues were found.
   */
  @lroFailed
  RequiresAttention: "RequiresAttention",

  /**
   * The scenario validation found no valid resources to perform fault behaviors against.
   * This is a terminal failure state.
   */
  @lroFailed
  NoResolvedResources: "NoResolvedResources",

  /**
   * The scenario validation completed successfully and the scenario is ready to execute.
   */
  @lroSucceeded
  Succeeded: "Succeeded",
}

/**
 * The status of a scenario-configuration validation.
 */
@added(Versions.v2027_01_01_preview)
union ScenarioValidationState {
  string,

  /**
   * The scenario validation is in a resolving state.
   */
  Resolving: "Resolving",

  /**
   * The scenario validation is in a generating state.
   */
  Generating: "Generating",

  /**
   * The scenario validation is in a validating state.
   */
  Validating: "Validating",

  /**
   * The scenario validation has been accepted.
   */
  Accepted: "Accepted",

  /**
   * The scenario validation has not yet started.
   */
  NotStarted: "NotStarted",

  /**
   * Validation completed and found issues that require attention, such as a known permission denial. Read validationErrors for details. This is a completed verdict, not a processing failure.
   */
  RequiresAttention: "RequiresAttention",

  /**
   * Validation completed and found no resources to perform fault behaviors against. This is a completed verdict, not a processing failure.
   */
  NoResolvedResources: "NoResolvedResources",

  /**
   * Validation completed successfully and the scenario was ready to execute when it was validated. This does not establish current readiness or approval.
   */
  Succeeded: "Succeeded",

  /**
   * Validation processing failed before producing a verdict. Read errors for available diagnostics.
   */
  Failed: "Failed",

  /**
   * Validation processing was canceled before producing a verdict.
   */
  Canceled: "Canceled",
}

/**
 * Model that represents a list of scenario configurations and a link for pagination.
 */
model ScenarioConfigurationListResult is Azure.Core.Page<ScenarioConfiguration>;

/**
 * Model that represents the fix resource permissions result.
 */
@parentResource(ScenarioConfiguration)
@singleton("latest")
model PermissionsFix is ProxyResource<PermissionsFixProperties> {
  ...ResourceNameParameter<
    Resource = PermissionsFix,
    KeyName = "PermissionsFixName",
    SegmentName = "fixResourcePermissions",
    NamePattern = ""
  >;
}

/**
 * Model that represents the properties of the permission fix operation.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Uses state property instead"
model PermissionsFixProperties {
  /**
   * The permission fix state.
   */
  @visibility(Lifecycle.Read)
  state: PermissionsFixState;

  /**
   * The permission fix UTC start time.
   */
  @visibility(Lifecycle.Read)
  startedAt: utcDateTime;

  /**
   * The permission fix UTC end time.
   */
  @visibility(Lifecycle.Read)
  completedAt?: utcDateTime;

  /**
   * Whether this was a what-if (dry run) operation.
   */
  @visibility(Lifecycle.Read)
  whatIfMode: boolean;

  /**
   * The list of role assignment results.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  roleAssignments: RoleAssignmentResult[];

  /**
   * Summary of the permission fix operation.
   */
  @visibility(Lifecycle.Read)
  summary: PermissionsFixSummary;
}

/**
 * Result of a single role assignment operation.
 */
model RoleAssignmentResult {
  /**
   * The target Azure resource ID.
   */
  @visibility(Lifecycle.Read)
  targetResourceId: Azure.Core.armResourceIdentifier;

  /**
   * The managed identity principal ID.
   */
  @visibility(Lifecycle.Read)
  principalId: string;

  /**
   * The Azure RBAC role definition ID.
   */
  @visibility(Lifecycle.Read)
  roleDefinitionId: string;

  /**
   * Human-readable role name.
   */
  @visibility(Lifecycle.Read)
  roleDefinitionName: string;

  /**
   * The scope at which the role was/will be assigned.
   */
  @visibility(Lifecycle.Read)
  scope: string;

  /**
   * The status of the role assignment operation.
   */
  @visibility(Lifecycle.Read)
  status: RoleAssignmentStatus;

  /**
   * The created role assignment resource ID (null if failed or what-if mode).
   */
  @visibility(Lifecycle.Read)
  roleAssignmentId?: Azure.Core.armResourceIdentifier;

  /**
   * Error details if the assignment failed.
   */
  @visibility(Lifecycle.Read)
  error?: RoleAssignmentError;
}

/**
 * Error details for a failed role assignment.
 */
model RoleAssignmentError {
  /**
   * Azure error code.
   */
  @visibility(Lifecycle.Read)
  code: string;

  /**
   * Error message.
   */
  @visibility(Lifecycle.Read)
  message: string;
}

/**
 * Summary of the permission fix operation.
 */
model PermissionsFixSummary {
  /**
   * Total number of role assignments required.
   */
  @visibility(Lifecycle.Read)
  totalRequired: int32;

  /**
   * Number of successful role assignments.
   */
  @visibility(Lifecycle.Read)
  succeeded: int32;

  /**
   * Number of failed role assignments.
   */
  @visibility(Lifecycle.Read)
  failed: int32;

  /**
   * Number of skipped role assignments (already existed).
   */
  @visibility(Lifecycle.Read)
  skipped: int32;
}

/**
 * Enum of the permission fix state.
 */
union PermissionsFixState {
  string,

  /**
   * The permission fix has not started.
   */
  NotStarted: "NotStarted",

  /**
   * The permission fix is in progress.
   */
  InProgress: "InProgress",

  /**
   * All role assignments succeeded.
   */
  Succeeded: "Succeeded",

  /**
   * All role assignments failed.
   */
  Failed: "Failed",

  /**
   * Some role assignments succeeded and some failed.
   */
  PartiallySucceeded: "PartiallySucceeded",

  /**
   * What-if analysis completed (no changes made).
   */
  WhatIfCompleted: "WhatIfCompleted",
}

/**
 * Enum of the role assignment status.
 */
union RoleAssignmentStatus {
  string,

  /**
   * The role assignment succeeded.
   */
  Succeeded: "Succeeded",

  /**
   * The role assignment failed.
   */
  Failed: "Failed",

  /**
   * The role assignment was skipped (already exists).
   */
  Skipped: "Skipped",

  /**
   * The role assignment is pending (what-if mode).
   */
  Pending: "Pending",
}

/**
 * Request body for fixing resource permissions.
 */
model FixResourcePermissionsRequest {
  /**
   * Optional value that indicates whether to run a "dry run" of fixing resource permissions.
   */
  whatIf?: boolean;
}
