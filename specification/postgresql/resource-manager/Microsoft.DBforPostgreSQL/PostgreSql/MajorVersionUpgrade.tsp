import "./Server.tsp";
import "@typespec/versioning";
import "@typespec/rest";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

namespace Microsoft.DBforPostgreSQL;

/** A retained major version upgrade execution for a PostgreSQL flexible server. Records are managed by the service independently of transient asynchronous-operation records and execution workflows. */
@added(Versions.v2027_01_01)
@parentResource(Server)
model MajorVersionUpgrade is ProxyResource<MajorVersionUpgradeProperties> {
  ...ResourceNameParameter<
    MajorVersionUpgrade,
    KeyName = "majorVersionUpgradeId",
    SegmentName = "majorVersionUpgrades",
    NamePattern = "^[a-zA-Z0-9][a-zA-Z0-9-]*$"
  >;
}

@@doc(
  MajorVersionUpgrade.name,
  "The opaque, service-generated identifier of the major version upgrade execution."
);
@@visibility(MajorVersionUpgrade.properties, Lifecycle.Read);

/** Persisted status and results of one major version upgrade execution. */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Execution records are read-only resources without a customer provisioning lifecycle; status describes the upgrade execution."
@added(Versions.v2027_01_01)
model MajorVersionUpgradeProperties {
  /** The PostgreSQL version before this execution. */
  @visibility(Lifecycle.Read)
  sourceVersion: string;

  /** The requested target PostgreSQL version, including when the execution is unsuccessful. */
  @visibility(Lifecycle.Read)
  targetVersion: string;

  /** The overall execution status. Successful executions remain Succeeded when recommendations are present. */
  @visibility(Lifecycle.Read)
  status: MajorVersionUpgradeStatus;

  /** The customer-facing execution phase, when available. This value does not expose internal workflow state names. */
  @visibility(Lifecycle.Read)
  currentPhase?: string;

  /** Reported progress as a percentage from 0 to 100, when available. Status, not percentage, determines the outcome. */
  @visibility(Lifecycle.Read)
  @minValue(0)
  @maxValue(100)
  percentComplete?: float64;

  /** The execution start time in UTC. Omitted when unavailable. */
  @visibility(Lifecycle.Read)
  startTime?: utcDateTime;

  /** The execution completion time in UTC. Omitted for running executions or when unavailable. */
  @visibility(Lifecycle.Read)
  endTime?: utcDateTime;

  /** The time of the last persisted execution update in UTC. Omitted when unavailable. */
  @visibility(Lifecycle.Read)
  lastUpdatedTime?: utcDateTime;

  /** Actual failure information for an unsuccessful execution, when available. Retrieving a retained failed execution returns HTTP 200 with this failure information. */
  @visibility(Lifecycle.Read)
  error?: MajorVersionUpgradeError;

  /** Customer-actionable findings from this execution, not assertions about current server health. Empty when there are no findings. */
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  recommendations: MajorVersionUpgradeRecommendation[];
}

/** The overall outcome or running status of a major version upgrade execution. */
@added(Versions.v2027_01_01)
union MajorVersionUpgradeStatus {
  string,

  /** The execution is running. */
  InProgress: "InProgress",

  /** The execution completed successfully, possibly with recommendations. */
  Succeeded: "Succeeded",

  /** The execution failed. */
  Failed: "Failed",

  /** The execution was canceled. */
  Canceled: "Canceled",
}

/** Failure information for an unsuccessful major version upgrade execution, without an additional error wrapper. */
@added(Versions.v2027_01_01)
model MajorVersionUpgradeError {
  /** A stable, machine-readable failure code. */
  @visibility(Lifecycle.Read)
  code: string;

  /** The affected resource or object, when available. */
  @visibility(Lifecycle.Read)
  target?: string;

  /** Customer-safe failure details. Clients must not parse this text for machine-readable behavior. */
  @visibility(Lifecycle.Read)
  message: string;
}

/** A customer-actionable finding associated with a major version upgrade execution. */
@added(Versions.v2027_01_01)
model MajorVersionUpgradeRecommendation {
  /** A stable, machine-readable recommendation code that clients can use to select a localized description. */
  @visibility(Lifecycle.Read)
  code: string;

  /** A customer-independent explanation of the issue, its impact, and recommended action. The description is constant for a given code and contains no execution-specific substitutions. */
  @visibility(Lifecycle.Read)
  description: string;

  /** A structured identifier of the affected object, such as appdb/postgis, when available. */
  @visibility(Lifecycle.Read)
  target?: string;

  /** Bounded, customer-safe details of this execution. Clients must not parse this text for machine-readable behavior. Raw exceptions, stack traces, and internal infrastructure identifiers are not exposed. */
  @visibility(Lifecycle.Read)
  message: string;
}

/** Synchronous, read-only access to retained major version upgrade executions. */
@armResourceOperations
@added(Versions.v2027_01_01)
interface MajorVersionUpgrades {
  /** Gets a retained major version upgrade execution for a flexible server. A retained failed execution returns HTTP 200 with its failure information; an unknown execution returns a standard resource-not-found error. */
  get is ArmResourceRead<MajorVersionUpgrade>;

  /** Lists retained major version upgrade executions for the specified flexible server. An existing server with no retained executions returns an empty value array. Follow nextLink unchanged until it is absent, including after an empty page. */
  listByServer is ArmResourceListByParent<MajorVersionUpgrade>;
}
