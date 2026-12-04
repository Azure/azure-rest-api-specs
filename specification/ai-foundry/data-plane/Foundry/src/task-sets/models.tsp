import "@typespec/openapi";

import "../common/models.tsp";
import "../common/servicepatterns.tsp";
import "../evaluation-jobs/graders.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Rest;

namespace Azure.AI.Projects;

const EvaluationServiceV2RequiredPreviews = #{
  conditional_previews: #[FoundryFeaturesOptInKeys.evaluations_v1_preview],
};

/** Page-size and continuation query parameters shared by Eval-owned lists. */
alias EvaluationPageQueryParameters = {
  /** The maximum page size, 1-100; defaults to 20. */
  @minValue(1)
  @maxValue(100)
  @query
  max_page_size?: int32 = 20;

  /** The opaque continuation carried in the previous page's `nextLink`; follow `nextLink` unchanged. */
  @query
  continuation_token?: string;
};

/** An integer count of Unix epoch milliseconds in UTC, such as `1795476600000`. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
scalar EvaluationTimestamp extends int64;

/** One text block of a message. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model TaskMessageTextPart {
  /** Indicates a text block. */
  type: "text";

  /** The text; nonempty. */
  @minLength(1)
  text: string;
}

/** The author of a Task message. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union TaskMessageRole {
  string,
  system: "system",
  developer: "developer",
  user: "user",
  assistant: "assistant",
}

/** Message content: a non-whitespace string or 1-100 text blocks. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union TaskMessageContent {
  string,
  TaskMessageTextPart[],
}

/** A message sent to the agent: a nonempty string or 1-100 text blocks. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model TaskMessage {
  /** The message role. */
  role: TaskMessageRole;

  /** A non-whitespace string or 1-100 text blocks. Other modalities are not available yet. */
  content: TaskMessageContent;
}

/** The inputs of a `single_turn` Task. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model TaskInputs {
  /**
   * The conversation sent to the agent, in order, as typed Responses `message` items; the last
   * message must be from `user`.
   */
  @minItems(1)
  @maxItems(100)
  messages: TaskMessage[];
}

/** Optional limits for one TaskRun attempt. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationTaskConstraints {
  /**
   * Deadline in seconds for the whole TaskRun attempt, including grading. `foundry_agent` Runs
   * admit smaller maximums per agent kind.
   */
  @minValue(1)
  max_duration_seconds?: int32;
}

/** The supported Task types. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union TaskType {
  string,

  /** One conversation sent to the agent once. Other Task types return `unsupported_feature`. */
  single_turn: "single_turn",
}

/**
 * One evaluation Task: a single-turn conversation for the agent, optional reference values for
 * graders and optional Task-specific graders. Unknown fields, including `metadata`, are invalid.
 * Graders read Task values through `{{inputs.*}}` and `{{expected.*}}`, and the agent's answer
 * through `{{outputs.messages}}` and `{{outputs.data.*}}`. Its canonical JSON is at most 64 KiB.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model Task {
  /** The Task type. */
  type: TaskType;

  /**
   * Caller-chosen ID, unique within the version and compared case-sensitively. Starts with a
   * letter or digit and does not end with `.`.
   */
  @minLength(1)
  @maxLength(128)
  @pattern("^[A-Za-z0-9][A-Za-z0-9._-]*$")
  id: string;

  /** A description for people; never sent to the agent or graders. */
  @maxLength(1024)
  description?: string;

  /** The conversation sent to the agent. */
  inputs: TaskInputs;

  /** Reference values that graders read; the agent never sees them. */
  expected?: Record<unknown>;

  /** Inline graders that run in addition to the evaluation's graders. */
  @maxItems(32)
  graders?: TaskGrader[];

  /** Limits for each TaskRun attempt of this Task. */
  constraints?: EvaluationTaskConstraints;
}
