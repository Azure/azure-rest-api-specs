import "@typespec/openapi";

import "../common/models.tsp";
import "../common/servicepatterns.tsp";
import "../evaluation-jobs/models.tsp";
import "./external-upload.tsp";

using Azure.Core;
using TypeSpec.OpenAPI;

namespace Azure.AI.Projects;

/** Runs an evaluation definition directly, without a saved Job. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationRunFromDefinition {
  /** Optional non-unique display label of 1-64 Unicode scalar values. */
  name?: string | null;

  ...EvaluationDefinition;
}

/** Runs a saved Job version, without inline parameters or overrides. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationRunFromJob {
  /** Optional non-unique display label of 1-64 Unicode scalar values. */
  name?: string | null;

  /** The Job to run; an omitted version resolves to the latest at Run creation. */
  evaluation_job: ResourceVersionReference;
}

/**
 * Exactly one of a direct definition, a saved Job reference or an external upload; mixed forms
 * return `400 invalid_request`, and `schedule` is rejected.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union EvaluationRunCreateRequest {
  EvaluationRunFromDefinition,
  EvaluationRunFromJob,
  EvaluationRunFromUpload,
}

/**
 * Execution status of an EvaluationRun: Foundry job statuses plus `cancelling` and
 * `partially_failed`. Clients treat an unknown value as non-terminal. Quality verdicts are on each
 * TaskRun's grader results, not here.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union EvaluationRunStatus {
  string,

  /** Accepted and waiting to start. */
  queued: "queued",

  /** Executing TaskRuns. */
  in_progress: "in_progress",

  /** Cancellation was requested and in-flight work is stopping. */
  cancelling: "cancelling",

  /** Every TaskRun finished execution; some may still have failed their graders. */
  @lroSucceeded
  succeeded: "succeeded",

  /** The Run finished, but at least one TaskRun's execution failed. */
  @lroSucceeded
  partially_failed: "partially_failed",

  /** The Run could not complete. */
  @lroFailed
  failed: "failed",

  /** The Run was cancelled. */
  @lroCanceled
  cancelled: "cancelled",
}

/** Who executed a Run or TaskRun. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union EvaluationExecutionMode {
  string,

  /** The service executed and graded it. */
  cloud: "cloud",

  /** A client uploaded results it produced; the service did not run or grade them. */
  local: "local",
}

/**
 * Execution counts by status. `cancelled` means interrupted work; `skipped` means work that was
 * intentionally not performed. `total` includes queued work and can exceed the sum of the others.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationExecutionCounts {
  /** All selected items, including queued ones. */
  total: int64;

  /** Items executing. */
  in_progress: int64;

  /** Items whose execution completed, whatever their quality verdict. */
  succeeded: int64;

  /** Items whose execution failed. */
  failed: int64;

  /** Items that were cancelled. */
  cancelled: int64;

  /** Items that were skipped. */
  skipped: int64;
}

/** Token counts; each is null when not measured. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationTokenUsage {
  /** Input tokens. */
  input: int64 | null;

  /** Output tokens. */
  output: int64 | null;

  /** The cached part of `input`. */
  cached_input: int64 | null;

  /** The reasoning part of `output`. */
  reasoning: int64 | null;
}

/** Cost of the measured calls. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationCostUsage {
  /** The total cost, or null when not measured. */
  total_amount: float64 | null;

  /** The ISO 4217 currency of `total_amount`, or null when not known. */
  currency: string | null;
}

/** Operation latency. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationLatencyUsage {
  /** The mean latency in milliseconds over the measured operations, or null. */
  average: float64 | null;
}

/**
 * Measured usage. Values aggregate available measurements and can be partial. A group whose
 * members are all null is null; null means not measured, never zero.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationUsageMetrics {
  /** Token counts, or null when none were measured. */
  tokens: EvaluationTokenUsage | null;

  /** Cost, or null when none was measured. */
  cost: EvaluationCostUsage | null;

  /** Latency, or null when none was measured. */
  latency_ms: EvaluationLatencyUsage | null;
}

/** Usage of a Run or grader. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationOverallUsage {
  /** All measured usage of this scope, or null when nothing was measured. */
  overall: EvaluationUsageMetrics | null;
}

/** Usage of a TaskRun. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model TaskRunUsage {
  /** The Task execution and every grader, or null when nothing was measured. */
  overall: EvaluationUsageMetrics | null;

  /** The Task execution only, or null when it was not measured. */
  task_execution: EvaluationUsageMetrics | null;
}

/** Execution mode, progress and usage of a Run. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationRunExecutionDetails {
  /** `cloud` for service execution or `local` for uploaded results. */
  mode: EvaluationExecutionMode;

  /** The uploading client; external Runs only. */
  client?: ExternalClient;

  /** TaskRun counts, or null before TaskRun selection completes. */
  task_run_counts: EvaluationExecutionCounts | null;

  /** Grader execution counts across TaskRuns, or null before TaskRun selection completes. */
  grader_run_counts: EvaluationExecutionCounts | null;

  /** Usage of every TaskRun; null when nothing was measured. */
  usage_metrics: EvaluationOverallUsage | null;
}

/** What created a Run. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union EvaluationRunCreatorType {
  string,

  /** A caller created the Run. */
  user: "user",

  /** A Job schedule created the Run. */
  schedule: "schedule",
}

/** What created a Run; principal identifiers are not returned. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationRunCreatedBy {
  /** The creator kind. */
  type: EvaluationRunCreatorType;

  /** The Job name, for a scheduled Run. */
  job_id?: string;
}

/** A concrete resource version. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ResolvedResourceVersion {
  /** The resource name. */
  name: string;

  /** The concrete version. */
  version: string;
}

/** A Foundry agent target pinned to a concrete version. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ResolvedFoundryAgentTarget {
  /** Indicates a Foundry agent. */
  type: EvaluationTargetDefinitionType.foundry_agent;

  /** The agent name. */
  name: string;

  /** The concrete agent version. */
  version: string;
}

/** A saved grader reference resolved to a concrete version at Run creation. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ResolvedSavedGrader {
  /** The saved grader name. */
  name: string;

  /** Indicates a saved customer grader. */
  source: EvaluationGraderSource.custom;

  /** The saved version's grading method. */
  type?: string;

  /** The concrete version. */
  version: string;
}

/** A judge deployment and the model it resolved to at Run creation. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ResolvedJudge {
  /** The judge kind. */
  type: JudgeType;

  /** The effective modality. */
  modality: JudgeModality;

  /** The requested deployment. */
  `model`: string;

  /** The model name behind the deployment. */
  model_name: string;

  /** The model version behind the deployment. */
  model_version: string;
}

/**
 * Dependencies whose concrete identity was determined at Run creation. Credentials, signed URLs,
 * digests and stored snapshots are never returned.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationRunProvenance {
  /** What created the Run. */
  created_by?: EvaluationRunCreatedBy;

  /** The selected Job version, for a Run of a saved Job. */
  evaluation_job?: ResolvedResourceVersion;

  /** The pinned Dataset version; omitted for inline Tasks. */
  dataset?: PinnedDatasetReference;

  /** The target with its concrete agent version; service Runs only. */
  target?: ResolvedFoundryAgentTarget;

  /** Saved grader references with concrete versions, in authored order. */
  graders?: ResolvedSavedGrader[];

  /** Resolved metadata of each distinct judge deployment selected by graders. */
  judges?: ResolvedJudge[];
}

/** A target as a Run returns it. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union EvaluationRunTarget {
  EvaluationTargetDefinition,
  ExternalEvaluationTarget,
}

/** A grader as a Run returns it. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union EvaluationRunGrader {
  JobGrader,
  ExternalGrader,
}

/**
 * A durable execution of an evaluation definition, or the uploaded results of an external one.
 * Create and get return the authored definition fields as written, with judge IDs and the
 * effective `task_run_configuration.max_parallel_task_runs` filled in; list items omit
 * `task_run_configuration`. `provenance` reports what was resolved at creation.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationRun {
  /** The generated Run ID. */
  @visibility(Lifecycle.Read)
  id: string;

  /** Optional non-unique display label. */
  name?: string | null;

  /** The execution status. */
  @lroStatus
  status: EvaluationRunStatus;

  /**
   * Why the Run is `failed`, `partially_failed` or `cancelled`; list items omit it. A Run's own
   * failure is reported first. Otherwise TaskRun failures report `task_runs_failed`, and a
   * cancellation without a failure reports `cancelled`. An external Run's reason is the uploader's.
   */
  status_reason?: ApiError;

  /** The requested Job reference as written, for a Run of a saved Job. */
  evaluation_job?: ResourceVersionReference;

  /** The authored Tasks source. */
  dataset?: EvaluationDatasetSource;

  /** The authored target. */
  target?: EvaluationRunTarget;

  /** The declared judges, with effective IDs and modalities. */
  judges?: Judge[];

  /** The authored graders. */
  graders?: EvaluationRunGrader[];

  /** The authored scoring rule. */
  scoring?: EvaluationScoring;

  /** Repetition settings and the effective concurrency limit. */
  task_run_configuration?: EvaluationTaskRunConfiguration;

  /** Dependencies resolved at creation. */
  provenance: EvaluationRunProvenance;

  /** Execution mode, progress and usage. */
  execution_details: EvaluationRunExecutionDetails;

  /** The time when the Run was created. */
  created_at: EvaluationTimestamp;

  /** The time when the Run last changed. */
  updated_at: EvaluationTimestamp;
}

/** Execution status of one TaskRun. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union TaskRunStatus {
  string,

  /** Waiting to start. */
  queued: "queued",

  /** Invoking or grading. */
  in_progress: "in_progress",

  /** Execution completed. */
  succeeded: "succeeded",

  /** Execution failed. */
  failed: "failed",

  /** Execution was cancelled. */
  cancelled: "cancelled",

  /** Execution was skipped. */
  skipped: "skipped",
}

/** A resource identified by ID. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationResourceIdentity {
  /** The ID. */
  id: string;
}

/** A target as a TaskRun reports it. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union TaskRunTarget {
  ResolvedFoundryAgentTarget,
  ExternalEvaluationTarget,
}

/** The parent Run, original Task, concrete target and optional Dataset and Job pins. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model TaskRunProvenance {
  /** The parent Run. */
  evaluation_run: EvaluationResourceIdentity;

  /** The original Task. */
  task: EvaluationResourceIdentity;

  /** The concrete target, or the Run's external target. */
  target: TaskRunTarget;

  /** The Dataset version the Task came from. */
  dataset?: ResolvedResourceVersion;

  /** The Job version, when execution selected a saved Job. */
  evaluation_job?: ResolvedResourceVersion;
}

/** An answer message from the agent. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model TaskRunOutputMessage {
  /** Always `assistant`. */
  role: "assistant";

  /** A non-whitespace string or 1-100 text blocks, preserving provider block boundaries. */
  content: TaskMessageContent;
}

/** What the agent returned, as graders read it through `{{outputs.*}}`. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model TaskRunOutputs {
  /** The answer messages; service-produced outputs always include them. */
  @minItems(1)
  @maxItems(100)
  messages?: TaskRunOutputMessage[];

  /** Structured data, when supplied as evidence. */
  data?: unknown;
}

/**
 * A read-only link to the TaskRun's trajectory envelope `{format, version, content}`, signed for
 * this read and never stored.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model TrajectoryLink {
  /** The envelope's format, such as `openai_responses`. */
  @minLength(1)
  @maxLength(128)
  format: string;

  /** The envelope's version, such as `v1`. */
  @minLength(1)
  @maxLength(128)
  version: string;

  /** The stored envelope's length in bytes. */
  size_bytes: int64;

  /** HTTPS URL that downloads exactly the stored envelope. */
  url: url;

  /** When the URL stops working, 15 minutes after the read. */
  expires_at: EvaluationTimestamp;
}

/** Why an uploaded trajectory was not kept. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union TrajectoryErrorCode {
  string,

  /** The trajectory exceeded 1 MiB. */
  file_too_large: "file_too_large",
}

/** An uploaded trajectory that was sent but not kept. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model TrajectoryError {
  /** The reason. */
  code: TrajectoryErrorCode;

  /** A description of the reason. */
  message: string;

  /** The trajectory's size in the upload encoding. */
  size_bytes: int64;
}

/** Execution status of one grader. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union GraderRunStatus {
  string,

  /** Waiting to run. */
  queued: "queued",

  /** Running. */
  in_progress: "in_progress",

  /** Grading finished; `result` holds the outcome. */
  completed: "completed",

  /** The grader could not decide; never a quality failure. */
  error: "error",

  /** The grader was stopped. */
  cancelled: "cancelled",

  /** The grader did not run or did not apply. */
  skipped: "skipped",
}

/** A quality verdict. Later values are additive. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union GraderVerdict {
  string,

  /** The check passed. */
  passed: "passed",

  /** The check failed. */
  failed: "failed",
}

/** Where a grader was declared. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union GraderConfiguredOn {
  string,

  /** A saved Job's graders. */
  evaluation_job: "evaluation_job",

  /** A direct Run's graders. */
  evaluation_run: "evaluation_run",

  /** The Task's own graders. */
  task: "task",
}

/** Where a service grader was declared, and the saved grader version it ran. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model GraderProvenance {
  /** The declaration scope; results are keyed by `configured_on` and `name`. */
  configured_on: GraderConfiguredOn;

  /** The saved grader and concrete version; omitted for inline graders. */
  grader?: ResolvedResourceVersion;
}

/** A native grader value: a finite number, a boolean or a string of at most 256 characters. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union GraderNativeValue {
  float64,
  boolean,
  string,
}

/** One native sub-metric of a grader. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model GraderMetric {
  /** The sub-metric name. */
  name: string;

  /** The sub-metric verdict; null only for external results. */
  verdict: GraderVerdict | null;

  /** 0-1, higher is better; always null for external results. */
  @minValue(0)
  @maxValue(1)
  score: float64 | null;

  /** Upload only: the native value as sent. */
  value?: GraderNativeValue | null;

  /** Upload only: the native label. */
  label?: string;

  /** Upload only: the threshold applied. */
  threshold?: float64;

  /** Why this sub-metric got its verdict. */
  explanation?: string;
}

/** One rubric criterion's decision. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model RubricCriterionResult {
  /** The criterion ID. */
  @minLength(1)
  id: string;

  /** The criterion verdict. */
  verdict: GraderVerdict;

  /** 1 for passed, 0 for failed. */
  @minValue(0)
  @maxValue(1)
  score: int32;

  /** The judge's evidence-citing explanation; nonblank. */
  explanation: string;
}

/** The quality outcome of a completed grader. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model GraderOutput {
  /** The verdict; null only for external results without a supplied verdict. */
  verdict: GraderVerdict | null;

  /** 0-1, higher is better; null only for external results without a declared scale. */
  @minValue(0)
  @maxValue(1)
  score: float64 | null;

  /** Upload only: the native value as sent. */
  value?: GraderNativeValue | null;

  /** Upload only: the native label. */
  label?: string;

  /** Upload only: the threshold applied. */
  threshold?: float64;

  /** The grader's reasoning, such as the judge's explanation. */
  explanation?: string;

  /** Native sub-metrics. */
  metrics?: GraderMetric[];

  /** Rubric criterion decisions, in criterion order. */
  criteria?: RubricCriterionResult[];
}

/** Execution details of one grader. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model GraderResultExecutionDetails {
  /** This grader's own measurements; null when nothing was measured. */
  usage_metrics: EvaluationOverallUsage | null;
}

/**
 * The result of one grader on a TaskRun. `result` is set exactly when `status` is `completed`.
 * `status_reason` explains `error`, `cancelled` and `skipped` with a fixed safe message, such as
 * `MissingEvaluationEvidence`, `ExpectedValuesAbsent`, `UpstreamExecutionFailed` or a call outcome
 * code listed on TaskRun; an external result's reason is the uploader's.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model GraderResult {
  /** The grader name as submitted. */
  name: string;

  /** Where the grader was declared; omitted for external results. */
  provenance?: GraderProvenance;

  /** The grader's execution status. */
  status: GraderRunStatus;

  /** Why the grader is `error`, `cancelled` or `skipped`; TaskRun list items omit it. */
  status_reason?: ApiError;

  /** The quality outcome, or null unless `status` is `completed`. */
  result: GraderOutput | null;

  /** Upload only: the supplied judge model. */
  judge_model?: string;

  /** This grader's usage. */
  execution_details: GraderResultExecutionDetails;
}

/** Produced evidence and individual grader results; there is no TaskRun-wide quality verdict. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model TaskRunResult {
  /** What the agent returned; absent when the invocation outcome is unknown. */
  outputs?: TaskRunOutputs;

  /** A signed link to the stored trajectory, on get and list, or null when none was kept. */
  trajectory: TrajectoryLink | null;

  /** Set when an uploaded trajectory was sent but not kept. */
  trajectory_error?: TrajectoryError;

  /** One result per configured grader, evaluation graders first, each in definition order. */
  grader_results: GraderResult[];
}

/** Execution mode, progress and usage of a TaskRun. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model TaskRunExecutionDetails {
  /** `cloud` for service execution or `local` for an uploaded result. */
  mode: EvaluationExecutionMode;

  /** Upload only: the uploader's local result ID. */
  local_run_id?: string;

  /** Upload only: the model that produced this result. */
  `model`?: string;

  /** Grader execution counts, or null. */
  grader_run_counts: EvaluationExecutionCounts | null;

  /** Usage; null when nothing was measured. */
  usage_metrics: TaskRunUsage | null;
}

/**
 * One attempt of one Task within an EvaluationRun. A failed TaskRun, or a grader stopped by the
 * same failure, reports model, agent and simulator call outcomes with a fixed message:
 * `execution_outcome_unknown`, `execution_deadline_exceeded`, `provider_timeout`,
 * `provider_unavailable`, `provider_rate_limited`, `provider_authentication_failed`,
 * `provider_authorization_denied`, `provider_request_rejected`, `provider_reference_not_found`,
 * `provider_conflict`, `provider_response_too_large`, `invalid_agent_output` or `simulator_failed`.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model TaskRun {
  /** The TaskRun ID, scoped to its parent Run. */
  id: string;

  /** The original Task type, such as `single_turn`, or null when unavailable. */
  @maxLength(128)
  type: string | null;

  /** The one-based repetition number. */
  @minValue(1)
  repetition: int32;

  /** The execution status. */
  status: TaskRunStatus;

  /**
   * Why the TaskRun is `failed`, `cancelled` or `skipped`; list items omit it. Without a recorded
   * failure, a cancelled TaskRun reports `cancelled` and a skipped one `skipped`.
   */
  status_reason?: ApiError;

  /** The parent Run, original Task, target and source pins. */
  provenance: TaskRunProvenance;

  /** The time when the TaskRun record was created. */
  created_at: EvaluationTimestamp;

  /** The time when the TaskRun last changed. */
  updated_at: EvaluationTimestamp;

  /**
   * The Task's inputs, read by graders through `{{inputs.*}}`; null when the source Task no
   * longer exists.
   */
  inputs: TaskInputs | null;

  /** The Task's reference values, read by graders through `{{expected.*}}`. */
  expected?: Record<unknown>;

  /** Produced evidence and grader results. */
  result: TaskRunResult;

  /** Execution mode, progress and usage. */
  execution_details: TaskRunExecutionDetails;
}
