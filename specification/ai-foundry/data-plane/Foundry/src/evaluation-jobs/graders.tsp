import "@typespec/openapi";

import "../common/models.tsp";
import "../task-sets/models.tsp";

using TypeSpec.OpenAPI;

namespace Azure.AI.Projects;

/** Where a grader's definition comes from. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union EvaluationGraderSource {
  string,

  /** The definition is embedded in this entry. */
  inline: "inline",

  /** A saved customer grader version. */
  custom: "custom",

  /** A service-provided grader. Later: returns `400 unsupported_feature`. */
  builtin: "builtin",
}

/** The inline grader methods. Later methods, such as `prompt`, return `400 unsupported_feature`. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union EvaluationGraderType {
  string,

  /** Compare two JSON scalars of the same type and value. */
  exact_match: "exact_match",

  /** Require an ordinal, case-sensitive substring in a text value. */
  substring_match: "substring_match",

  /** Match a regular expression anywhere in a text value. */
  regex: "regex",

  /** Check a number against inclusive bounds. */
  numeric_range: "numeric_range",

  /** Ask a judge model to decide each rubric criterion. */
  rubric: "rubric",
}

/** The kinds of judge. Recognized future kinds, such as `agent`, return `400 unsupported_feature`. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union JudgeType {
  string,

  /** A model deployment in the evaluation's project. */
  `model`: "model",
}

/** The evidence format a judge receives. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union JudgeModality {
  string,

  /** Text evidence. */
  text: "text",

  /** Audio evidence. Declarable, but selecting it for grading returns `400 unsupported_feature`. */
  audio: "audio",
}

/** A typed judge configuration. Graders use the first entry of a `judges` list. */
@discriminator("type")
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model Judge {
  /**
   * A stable ID of 1-64 ASCII letters, digits, underscores or hyphens, unique within the list.
   * When omitted, the service generates one and responses return it.
   */
  @minLength(1)
  @maxLength(64)
  @pattern("^[A-Za-z0-9_-]+$")
  id?: string;

  /** The judge kind. */
  type: JudgeType;
}

/** Optional model parameters forwarded to the Foundry Responses API. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ModelJudgeParameters {
  /** Forwarded as `temperature`. */
  @minValue(0)
  @maxValue(2)
  temperature?: float64;

  /** Forwarded as `max_output_tokens`. */
  @minValue(1)
  max_tokens?: int32;

  /** Forwarded as `reasoning.effort`; nonblank. */
  @minLength(1)
  @maxLength(32)
  reasoning_effort?: string;
}

/** A model deployment that judges, resolved and authorized at each Run creation. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ModelJudge extends Judge {
  /** Indicates a model deployment. */
  type: JudgeType.`model`;

  /**
   * A model deployment name in the evaluation's project. The `{connection}/{deployment}` form
   * returns `400 unsupported_feature`.
   */
  @minLength(1)
  `model`: string;

  /** The evidence format; responses return the effective value, `text` when omitted. */
  modality?: JudgeModality;

  /** Optional model parameters. */
  parameters?: ModelJudgeParameters;
}

/** A string compared as written, bypassing the guard against unbraced evidence paths. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model GraderLiteral {
  /** The literal string, such as `outputs.messages[0].content[0].text`. */
  literal: string;
}

/**
 * A JSON scalar literal, a `{{inputs|expected|outputs.path}}` template, or an explicit literal
 * string. A value that is exactly one placeholder keeps the evidence's JSON type.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union GraderScalarValue {
  string,
  float64,
  boolean,
  GraderLiteral,
}

/** A string literal, a template that resolves to a string, or an explicit literal string. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union GraderStringValue {
  string,
  GraderLiteral,
}

/** A number literal or a template that resolves to a finite number. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union GraderNumberValue {
  float64,
  string,
}

/**
 * A grader whose definition is embedded in the entry. `type` selects the method and its typed
 * `configuration`; unknown or flat method fields return `400 invalid_request`.
 */
@discriminator("type")
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationGrader {
  /**
   * The grader name, unique within its list across sources. An evaluation grader and a Task
   * grader may share a name; results are keyed by `provenance.configured_on` and `name`.
   */
  @minLength(1)
  @maxLength(64)
  @pattern("^[A-Za-z0-9_-]+$")
  name: string;

  /** Indicates an inline definition. */
  source: EvaluationGraderSource.inline;

  /** The grading method. */
  type: EvaluationGraderType;
}

/** Configuration of an `exact_match` grader. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExactMatchConfiguration {
  /** The value to check, usually an `outputs` template. */
  actual: GraderScalarValue;

  /** The value required, usually an `expected` template or a literal. */
  expected: GraderScalarValue;
}

/** Passes when both values have the same JSON type and value; numbers compare numerically. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model ExactMatchGrader extends EvaluationGrader {
  /** The exact-match method. */
  type: EvaluationGraderType.exact_match;

  /** The values to compare. */
  configuration: ExactMatchConfiguration;
}

/** Configuration of a `substring_match` grader. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model SubstringMatchConfiguration {
  /** The text to search. */
  text: GraderStringValue;

  /** The substring required in `text`. */
  substring: GraderStringValue;
}

/** Passes when `text` contains `substring`, ordinal and case-sensitive. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model SubstringMatchGrader extends EvaluationGrader {
  /** The substring-match method. */
  type: EvaluationGraderType.substring_match;

  /** The text and substring. */
  configuration: SubstringMatchConfiguration;
}

/** Configuration of a `regex` grader. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model RegexConfiguration {
  /** The text to search. */
  text: GraderStringValue;

  /** The regular expression, at most 1,024 characters after resolution. */
  pattern: GraderStringValue;
}

/** Passes when `pattern` matches anywhere in `text`. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model RegexCheckGrader extends EvaluationGrader {
  /** The regular-expression method. */
  type: EvaluationGraderType.regex;

  /** The text and pattern. */
  configuration: RegexConfiguration;
}

/** Configuration of a `numeric_range` grader; at least one bound is required. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model NumericRangeConfiguration {
  /** The number to check. */
  actual: GraderNumberValue;

  /** Inclusive lower bound; absent is open. */
  min?: GraderNumberValue;

  /** Inclusive upper bound; absent is open. */
  max?: GraderNumberValue;
}

/** Passes when `min <= actual <= max`. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model NumericRangeGrader extends EvaluationGrader {
  /** The numeric-range method. */
  type: EvaluationGraderType.numeric_range;

  /** The value and bounds. */
  configuration: NumericRangeConfiguration;
}

/** One rubric criterion decided by the judge. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model RubricCriterion {
  /** The criterion ID, unique within the rubric; results report it in `result.criteria[].id`. */
  @minLength(1)
  id: string;

  /** The behavior required to pass this criterion. */
  @maxLength(2048)
  description: string;
}

/**
 * Configuration of a `rubric` grader. A `scale`, criterion `weight` or `pass_threshold` is not
 * supported.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model RubricConfiguration {
  /** The criteria, all decided in one judge call. */
  @minItems(1)
  @maxItems(20)
  criteria: RubricCriterion[];
}

/** Passes when the judge passes every criterion; `score` is 1 when it passes and 0 when it fails. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model RubricGrader extends EvaluationGrader {
  /** The rubric method. */
  type: EvaluationGraderType.rubric;

  /** The criteria. */
  configuration: RubricConfiguration;

  /** This grader's judges; the first is used. When omitted, the evaluation's first judge is used. */
  @minItems(1)
  @maxItems(32)
  judges?: Judge[];
}

/**
 * A saved customer grader version, resolved and pinned at Run creation. `type`, `configuration`
 * and `judges` come from the saved version and return `400 invalid_request` here.
 */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model CustomGraderReference {
  /** The saved grader name; also labels the results. */
  name: string;

  /** Indicates a saved customer grader. */
  source: EvaluationGraderSource.custom;

  /** The saved version; when omitted, the latest version is resolved at Run creation. */
  version?: string;
}

/** A service-provided grader. Later: returns `400 unsupported_feature`. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model BuiltinGraderReference {
  /** The built-in grader name; also labels the results. */
  name: string;

  /** Indicates a service-provided grader. */
  source: EvaluationGraderSource.builtin;

  /** The version; when omitted, the latest version is resolved at Run creation. */
  version?: string;
}

/** An inline grader, allowed in a Task or an evaluation definition. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union TaskGrader {
  ExactMatchGrader,
  SubstringMatchGrader,
  RegexCheckGrader,
  NumericRangeGrader,
  RubricGrader,
}

/** A grader allowed in an evaluation definition: an inline grader or a saved grader reference. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union JobGrader {
  TaskGrader,
  CustomGraderReference,
  BuiltinGraderReference,
}

/** How grader results combine for each TaskRun. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union EvaluationScoringType {
  string,

  /** `passed` only when no grader returned `failed` or `error` and not every grader was skipped. */
  all_pass: "all_pass",
}

/** The rule that combines grader results for a TaskRun. */
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model EvaluationScoring {
  /** The scoring rule. */
  type: EvaluationScoringType = EvaluationScoringType.all_pass;
}
