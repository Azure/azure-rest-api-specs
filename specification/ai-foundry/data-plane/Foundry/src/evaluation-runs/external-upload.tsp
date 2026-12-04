import "@typespec/openapi";

import "../common/models.tsp";
import "../common/servicepatterns.tsp";
import "../evaluation-jobs/models.tsp";
import "./models.tsp";

using TypeSpec.OpenAPI;

namespace Azure.AI.Projects;

/** The client that uploaded an external Run's results. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalClient {
  /** The SDK, harness, service or evaluator name, such as `harbor`. */
  @maxLength(64)
  name: string;

  /** The client version. */
  @maxLength(64)
  version?: string;

  /** The client's settings as supplied, at most 64 KiB; returned by a single-Run read only. */
  settings?: Record<unknown>;
}

/** A `taskset` Dataset pinned to a concrete version. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model PinnedDatasetReference {
  /** Indicates a Dataset reference. */
  source: EvaluationDatasetSourceType.reference;

  /** The native Dataset name. */
  name: string;

  /** The concrete version. */
  version: string;
}

/** The kind of an uploaded target or grader. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union ExternalDefinitionType {
  string,

  /** Run outside the service; the service never executes it. */
  external: "external",
}

/** An agent or harness evaluated outside the service. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalEvaluationTarget {
  /** Indicates an external target. */
  type: ExternalDefinitionType.external;

  /** A description of the evaluated agent or harness, for people only. */
  @maxLength(1024)
  description: string;

  /** Model names the target used, each at most 128 characters. */
  @maxItems(16)
  models?: string[];
}

/** What produced an uploaded grade. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union ExternalGraderKind {
  string,

  /** Code. */
  code: "code",

  /** A judge model. */
  llm_judge: "llm_judge",

  /** A person. */
  human: "human",

  /** The uploader cannot tell. */
  `unknown`: "unknown",
}

/** Whether a higher or lower native value is better. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union ExternalGraderDirection {
  string,

  /** Higher values are better. */
  higher_is_better: "higher_is_better",

  /** Lower values are better. */
  lower_is_better: "lower_is_better",
}

/** The finite native value range of an uploaded grader; `min` is less than `max`. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalGraderScale {
  /** The lowest value. */
  min: float64;

  /** The highest value. */
  max: float64;
}

/** A grader whose results an external Run uploads; the service never runs it. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalGrader {
  /** Indicates an external grader. */
  type: ExternalDefinitionType.external;

  /** The grader name, unique in the Run. */
  @minLength(1)
  @maxLength(64)
  @pattern("^[A-Za-z0-9_-]+$")
  name: string;

  /** What produced the grade. */
  kind: ExternalGraderKind;

  /** A declared scale lets the service fill each numeric value's 0-1 `score`. */
  scale?: ExternalGraderScale;

  /** Defaults to `higher_is_better`. */
  direction?: ExternalGraderDirection;

  /** A default pass threshold, for display only. */
  threshold?: float64;

  /** A description for people. */
  @maxLength(1024)
  description?: string;
}

/** The uploaded execution status of an external result. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union ExternalTaskRunStatus {
  string,

  /** The run produced an output, whatever its quality. */
  succeeded: "succeeded",

  /** The run could not produce an output. */
  failed: "failed",
}

/** Where an uploaded run failed. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union ExternalErrorPhase {
  string,

  /** Environment setup. */
  acquire: "acquire",

  /** Calling the agent. */
  invoke: "invoke",

  /** Reading the agent's output. */
  collect: "collect",

  /** Grading. */
  grade: "grade",

  /** Another phase. */
  other: "other",
}

/** An uploaded failure of the whole local run or of one result. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalError {
  /** Where the run failed. */
  phase: ExternalErrorPhase;

  /** The uploader's code. */
  @minLength(1)
  @maxLength(64)
  @pattern("^[a-z0-9_.]+$")
  code: string;

  /** The uploader's message. */
  @maxLength(2048)
  message: string;
}

/** An uploaded grader's reason for `error` or `skipped`. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalStatusReason {
  /** The uploader's code, such as `not_applicable`. */
  @minLength(1)
  @maxLength(64)
  @pattern("^[a-z0-9_.]+$")
  code: string;

  /** The uploader's message. */
  @maxLength(2048)
  message: string;
}

/** Uploaded token counts, each an integer from 0 to 2^53-1. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalTokenUsage {
  /** Input tokens. */
  @minValue(0)
  @maxValue(9007199254740991)
  input?: int64;

  /** Output tokens. */
  @minValue(0)
  @maxValue(9007199254740991)
  output?: int64;

  /** The cached part of `input`. */
  @minValue(0)
  @maxValue(9007199254740991)
  cached_input?: int64;

  /** The reasoning part of `output`. */
  @minValue(0)
  @maxValue(9007199254740991)
  reasoning?: int64;
}

/** Uploaded cost; an amount requires its currency. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalCostUsage {
  /** The non-negative cost. */
  @minValue(0)
  total_amount?: float64;

  /** The three-letter uppercase ISO 4217 code. */
  @pattern("^[A-Z]{3}$")
  currency?: string;
}

/** Uploaded latency. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalLatencyUsage {
  /** The latency in milliseconds. */
  @minValue(0)
  average?: float64;
}

/** Uploaded usage measurements; every member is optional. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalUsageMetrics {
  /** Token counts. */
  tokens?: ExternalTokenUsage;

  /** Cost. */
  cost?: ExternalCostUsage;

  /** Latency. */
  latency_ms?: ExternalLatencyUsage;
}

/** Uploaded agent usage. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalTaskExecutionUsage {
  /** The agent invocation, without grader model calls. */
  task_execution?: ExternalUsageMetrics;
}

/** Uploaded grader usage. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalGraderUsage {
  /** The grader's own calls, such as judge tokens. */
  overall?: ExternalUsageMetrics;
}

/** Uploaded execution details of one result. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalTaskRunExecution {
  /** The uploader's local result ID, such as a Harbor trial name. */
  local_run_id?: string;

  /** The model that produced this result. */
  @maxLength(128)
  `model`?: string;

  /** The agent invocation's usage. */
  usage_metrics?: ExternalTaskExecutionUsage;
}

/** Uploaded execution details of one grader result. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalGraderExecution {
  /** The grader's usage. */
  usage_metrics?: ExternalGraderUsage;
}

/**
 * A trajectory in its producer's native format, kept as sent. Service Runs write
 * `openai_responses`, whose `content` is `{items, tools?, turns?}`; uploads may name another
 * format, such as `atif`. An upload over 1 MiB is not kept and reads as `trajectory_error`.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model TrajectoryEnvelope {
  /** The format name. */
  @minLength(1)
  @maxLength(128)
  format: string;

  /** The format version, such as the Responses API version the producer called. */
  @minLength(1)
  @maxLength(128)
  version: string;

  /** The document in that format. */
  content: Record<unknown>;
}

/** An uploaded sub-metric. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalMetric {
  /** The sub-metric name, unique in the result. */
  @maxLength(128)
  name: string;

  /** The native value. */
  value?: GraderNativeValue | null;

  /** The uploader's verdict. */
  passed?: boolean | null;

  /** Native rating text. */
  @maxLength(64)
  label?: string;

  /** The threshold applied. */
  threshold?: float64;

  /** Why the sub-metric got its value. */
  explanation?: string;
}

/** An uploaded grader output. The service never derives `passed` from `value` or `threshold`. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalGraderValue {
  /** The native score: a finite number, a boolean or a string of at most 256 characters. */
  value?: GraderNativeValue | null;

  /** The uploader's verdict; null or omitted means none. */
  passed?: boolean | null;

  /** Native rating or verdict text. */
  @maxLength(64)
  label?: string;

  /** The threshold the uploader applied, for display. */
  threshold?: float64;

  /** The grader's reasoning. */
  explanation?: string;

  /** Other native sub-metrics. */
  @maxItems(50)
  metrics?: ExternalMetric[];

  /** Rubric decisions with unique IDs. */
  @minItems(1)
  @maxItems(20)
  criteria?: RubricCriterionResult[];
}

/** The uploaded status of one grader result. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union ExternalGraderResultStatus {
  string,

  /** The grader finished. */
  completed: "completed",

  /** The grader could not decide. */
  error: "error",

  /** The grader did not apply. */
  skipped: "skipped",
}

/** One uploaded grader result. `error` and `skipped` results carry no `result`. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalResult {
  /** A declared grader name. */
  name: string;

  /** Defaults to `completed`. */
  status?: ExternalGraderResultStatus;

  /** Required for `error`, optional for `skipped`, forbidden for `completed`. */
  status_reason?: ExternalStatusReason;

  /** The model that produced the result. */
  @maxLength(128)
  judge_model?: string;

  /** The grader's usage. */
  execution_details?: ExternalGraderExecution;

  /** The grader's native output. */
  result?: ExternalGraderValue | null;
}

/** What an uploaded result produced. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalTaskRunOutcome {
  /** The agent's answer messages and structured data. */
  outputs?: TaskRunOutputs;

  /** The trajectory envelope, sent as JSON; null is the same as absent. */
  trajectory?: TrajectoryEnvelope | null;

  /** At most one per declared grader. */
  grader_results: ExternalResult[];
}

/**
 * One uploaded result. Its canonical JSON, without `result.trajectory`, is at most 1 MiB. A Task
 * `metadata` or `type` field returns `400 invalid_request`.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalTaskRunResult {
  /** The Task ID; with a pinned Dataset, it must exist in that version. */
  @minLength(1)
  @maxLength(128)
  @pattern("^[A-Za-z0-9][A-Za-z0-9._-]*$")
  task_id: string;

  /** Positive; defaults to 1. `(task_id, repetition)` is unique in the request. */
  @minValue(1)
  repetition?: int32;

  /** `failed` requires `status_reason`; `succeeded` forbids it. */
  status: ExternalTaskRunStatus;

  /** The Task inputs used; required without a pinned Dataset, otherwise verified against the Task. */
  inputs?: TaskInputs;

  /** The Task's reference values used. */
  expected?: Record<unknown>;

  /** The local result's execution details. */
  execution_details?: ExternalTaskRunExecution;

  /** The output, trajectory and grader results. */
  result: ExternalTaskRunOutcome;

  /** Why the result failed, with the phase it failed in. */
  status_reason?: ExternalError;

  /** When the local run started. */
  started_at?: EvaluationTimestamp;

  /** When the local run finished. */
  finished_at?: EvaluationTimestamp;
}

/** Uploaded execution details of an external Run. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExternalExecution {
  /** Always `local`. */
  mode: EvaluationExecutionMode.local;

  /** The uploading client. */
  client: ExternalClient;
}

/**
 * Uploads finished local results as a terminal external Run in one call, with a body of at most
 * 32 MiB. It contains no service execution parameters and no `evaluation_job`. The Run is
 * `succeeded`, `partially_failed`, or `failed` when `status_reason` is supplied or every result
 * failed. Invalid results return `400 invalid_task_runs` and create nothing.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationRunFromUpload {
  /** Optional non-unique display label, such as the local job name. */
  name?: string | null;

  /** The uploading client. */
  execution_details: ExternalExecution;

  /** What was evaluated. */
  target: ExternalEvaluationTarget;

  /** Every grader whose results the upload contains, in display order. */
  @maxItems(32)
  graders: ExternalGrader[];

  /** The `taskset` Dataset version the local run used; results are verified against its Tasks. */
  dataset?: PinnedDatasetReference;

  /** Every result of the local run. */
  @minItems(1)
  @maxItems(100)
  task_runs: ExternalTaskRunResult[];

  /** A failure of the whole local run; makes the Run `failed`. */
  status_reason?: ExternalError;
}
