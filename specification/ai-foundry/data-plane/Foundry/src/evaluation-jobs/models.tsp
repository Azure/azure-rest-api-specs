import "@typespec/openapi";

import "../common/models.tsp";
import "../common/servicepatterns.tsp";
import "../task-sets/models.tsp";
import "./graders.tsp";

using TypeSpec.OpenAPI;
using TypeSpec.Rest;

namespace Azure.AI.Projects;

/** A Job name and an optional version; an omitted version resolves to the latest at Run creation. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ResourceVersionReference {
  /** The Job name. */
  name: string;

  /** The exact version; when omitted, each Run resolves and pins the latest version. */
  version?: string;
}

/** How an evaluation definition supplies its Tasks. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union EvaluationDatasetSourceType {
  string,

  /** A native `taskset` Dataset version. */
  reference: "reference",

  /** Tasks embedded in the definition. */
  inline: "inline",
}

/** The Tasks an evaluation runs. Exactly one source is required. */
@discriminator("source")
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationDatasetSource {
  /** The source kind. */
  source: EvaluationDatasetSourceType;
}

/**
 * A native `taskset` Dataset, by name as written and optional version. An omitted version selects
 * the newest eligible `created` version at Run creation; the Run reports the concrete version in
 * `provenance.dataset`. A version that has not been created returns `409 dataset_version_not_ready`.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model DatasetReferenceSource extends EvaluationDatasetSource {
  /** Indicates a Dataset reference. */
  source: EvaluationDatasetSourceType.reference;

  /** The native Dataset name. */
  name: string;

  /** The exact version; when omitted, each Run resolves and pins the latest created version. */
  version?: string;
}

/**
 * Tasks embedded in the definition instead of a published Dataset, validated like a Dataset
 * version; invalid Tasks return `400 invalid_tasks`. A retained definition over 8 MiB returns
 * `413 content_too_large`.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model InlineDatasetSource extends EvaluationDatasetSource {
  /** Indicates embedded Tasks. */
  source: EvaluationDatasetSourceType.inline;

  /** The Tasks to run; IDs are unique within the list. */
  @minItems(1)
  @maxItems(1000)
  tasks: Task[];
}

/** The kinds of system under test. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union EvaluationTargetDefinitionType {
  string,

  /** An existing Foundry agent. */
  foundry_agent: "foundry_agent",
}

/** The system under test invoked by each TaskRun. */
@discriminator("type")
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationTargetDefinition {
  /** The target type. */
  type: EvaluationTargetDefinitionType;
}

/**
 * An existing Foundry agent, matching Foundry's agent reference. It must be an active prompt agent
 * or a hosted agent serving the Responses or invocations protocol; other kinds return
 * `400 unsupported_agent`.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model FoundryAgentEvaluationTarget extends EvaluationTargetDefinition {
  /** Indicates a Foundry agent. */
  type: EvaluationTargetDefinitionType.foundry_agent;

  /** The agent name. */
  @maxLength(256)
  name: string;

  /** The agent version; when omitted, each Run resolves and pins the latest version. */
  version?: string;
}

/** Repetition and concurrency settings for a Run's TaskRuns. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationTaskRunConfiguration {
  /**
   * TaskRuns created for every Task. A Run over 100,000 TaskRuns returns
   * `400 too_many_task_runs`.
   */
  @minValue(1)
  @maxValue(10)
  repetitions_per_task?: int32 = 1;

  /**
   * The maximum number of concurrently admitted TaskRuns across the Run, including invocation and
   * grading. Run responses return the effective value.
   */
  @minValue(1)
  @maxValue(64)
  max_parallel_task_runs?: int32 = 8;
}

/**
 * What an evaluation runs. It is the Job-version create body and is flattened into the direct
 * Run-create body. A field the schema does not define returns `400 invalid_request`; a recognized
 * value that is not yet supported, such as a Later grader, returns `400 unsupported_feature`.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationDefinition {
  /** The Tasks to run: a `taskset` Dataset reference or inline Tasks. */
  dataset: EvaluationDatasetSource;

  /** The system invoked for each Task; required for `reference` and `inline` sources. */
  target?: EvaluationTargetDefinition;

  /**
   * Judges for graders that need one; the first entry is the default. Responses return each entry
   * with its effective `id` and `modality`.
   */
  @minItems(1)
  @maxItems(32)
  judges?: Judge[];

  /** Graders run for every Task, before the Task's own graders. */
  @maxItems(32)
  graders?: JobGrader[];

  /** How grader results combine for each TaskRun. */
  scoring?: EvaluationScoring;

  /** Repetition and concurrency settings. */
  task_run_configuration?: EvaluationTaskRunConfiguration;
}

/** Request body that publishes an EvaluationJob version. */
alias CreateEvaluationJobVersionRequest = {
  ...EvaluationDefinition;

  /** A description of this version, immutable with it; at most 1,024 characters. */
  @maxLength(1024)
  description?: string;
};

/** Provisioning status of an EvaluationJob or Job version. Clients treat an unknown value as non-terminal. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union EvaluationJobStatus {
  string,

  /** The resource was created. */
  created: "created",

  /** The Job's schedule was updated. */
  updated: "updated",

  /** Asynchronous deletion is in progress; publication returns `409`. */
  deleting: "deleting",
}

/** The kinds of Job schedule. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union EvaluationJobScheduleType {
  string,

  /** A fixed interval in whole minutes; `cron` is not supported. */
  interval: "interval",
}

/** An interval schedule that creates a Run of the Job's latest version on each firing. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationJobSchedule {
  /** The schedule type. */
  type: EvaluationJobScheduleType;

  /** Minutes between firings. */
  @minValue(5)
  @maxValue(43200)
  frequency_minutes: int32;

  /** Minutes before the first firing; when omitted, `frequency_minutes`. */
  @minValue(0)
  @maxValue(43200)
  initial_delay_minutes?: int32 | null;

  /** Whether firings run; `false` pauses the schedule. */
  enabled?: boolean = true;
}

/** Shared fields of a Job and Job-version read. */
alias EvaluationJobResourceFields = {
  /** The Job name. */
  name: string;

  /** The service-assigned decimal version, such as `"1"`. */
  version: string;

  /** The provisioning status. */
  status: EvaluationJobStatus;

  /** The version description, when set. */
  description?: string;

  /** The time when the version was published. */
  created_at: EvaluationTimestamp;

  /** The later of the version's publication time and the Job's last change. */
  updated_at: EvaluationTimestamp;

  /** The Job's current schedule when set, or null when it was removed. */
  schedule?: EvaluationJobSchedule | null;
};

/** An immutable published version of an EvaluationJob. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationJobVersion {
  ...EvaluationJobResourceFields;
  ...EvaluationDefinition;
}

/**
 * A compact Job or Job-version list item; read a version for its definition. An empty or deleting
 * Job has `version: null`.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationJobSummary {
  /** The Job name. */
  name: string;

  /** The version, or null for a Job without versions. */
  version: string | null;

  /** The provisioning status. */
  status: EvaluationJobStatus;

  /** The version description, when set. */
  description?: string;

  /** The selected version's creation time, or the Job's when it has no version. */
  created_at: EvaluationTimestamp;

  /** The time of the last change. */
  updated_at: EvaluationTimestamp;

  /** The Job's current schedule when set, or null when it was removed. */
  schedule?: EvaluationJobSchedule | null;
}

/**
 * A saved, versioned evaluation configuration identified by its name. A read returns the newest
 * version's detailed shape; a Job without versions has `version: null` and no definition fields.
 */
@resource("evaluation_jobs")
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationJob {
  /** The Job name: 1-64 ASCII letters, digits or hyphens with alphanumeric ends, canonicalized to lowercase. */
  @key
  @visibility(Lifecycle.Read)
  name: string;

  /** The newest version, or null for a Job without versions. */
  version: string | null;

  /** `created`, `updated` after a schedule change, or `deleting`. */
  status: EvaluationJobStatus;

  /** The version description, when set. */
  description?: string;

  /** The selected version's creation time, or the Job's when it has no version. */
  created_at: EvaluationTimestamp;

  /** The time of the last change. */
  updated_at: EvaluationTimestamp;

  /** The Job's current schedule when set, or null when it was removed. */
  schedule?: EvaluationJobSchedule | null;

  ...OptionalProperties<EvaluationDefinition>;
}

/** Request body that replaces or removes a Job's schedule. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationJobScheduleUpdate {
  /** The complete schedule, or null to remove it. */
  schedule: EvaluationJobSchedule | null;
}
