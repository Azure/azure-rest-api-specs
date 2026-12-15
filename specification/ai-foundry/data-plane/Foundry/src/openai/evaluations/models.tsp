import "../../common/models.tsp";
import "../../common/servicepatterns.tsp";
import "../../data_generation_jobs/models.tsp";
import "../../evaluators/models.tsp";
import "../../red-teams/models.tsp";
import "./common.tsp";
import "./user_conversation_simulation.tsp";
import "./models.internal.tsp";

using Azure.Core.Experimental;
using TypeSpec.Versioning;

namespace Azure.AI.Projects;

alias EvalObjectType = Azure.AI.ProjectsInternal.EvalObjectType;

/** The result of deleting an evaluation. */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model DeleteEvalResponse {
  #suppress "@azure-tools/typespec-foundry-core/no-object-marker" "Back compat: OpenAI-compatible wire field. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
  @doc("The object type. Always `eval.deleted`.")
  object: EvalObjectType.evalDeleted;

  @doc("The identifier of the deleted evaluation.")
  eval_id: string;

  @doc("Whether the evaluation was deleted.")
  deleted: boolean;
}

/** The result of deleting an evaluation run. */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model DeleteEvalRunResponse {
  #suppress "@azure-tools/typespec-foundry-core/no-object-marker" "Back compat: OpenAI-compatible wire field. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
  @doc("The object type. Always `eval.deleted` when provided.")
  object?: "eval.deleted";

  @doc("The identifier of the deleted evaluation run.")
  run_id?: string;

  @doc("Whether the evaluation run was deleted.")
  deleted?: boolean;
}

alias GraderAzureAIEvaluator = Azure.AI.ProjectsInternal.GraderAzureAIEvaluator;

/**
 * An Azure AI evaluator grader used as a testing criterion.
 *
 * See [rubric-based evaluators](https://learn.microsoft.com/en-us/azure/foundry/concepts/evaluation-evaluators/rubric-evaluators).
 */
@summary("AzureAIEvaluatorGrader")
model TestingCriterionAzureAIEvaluator {
  ...GraderAzureAIEvaluator;
}

/** Grader inspect_ai definition for inspect_ai benchmark evaluators. */
model EvalGraderInspectAI {
  /** The object type, which is always `inspect_ai`. */
  type: "inspect_ai";

  /** The display name of the benchmark. */
  name: string;

  /** The inspect_ai task module path (e.g., `inspect_evals/aime2025`). */
  task_name: string;
}

/** Base class for run data sources with discriminator support. */
@discriminator("type")
model DataSourceConfig {
  /** The data source type discriminator. */
  type: string;

  /**
   * The overall object JSON schema for the run data source items.
   *
   * See the [evaluation dataset schema](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/evaluation-dataset-schema).
   */
  schema: Record<unknown>;
}

/** Base data source configuration for Azure AI evaluation scenarios. */
@discriminator("scenario")
model AzureAIDataSourceConfig extends DataSourceConfig {
  /** The object type, which is always `azure_ai_source`. */
  type: "azure_ai_source";

  /** Data schema scenario. */
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Auto-suppressed warnings non-applicable rules during import."
  scenario:
    | "red_team"
    | "responses"
    | "traces"
    | "synthetic_data_gen"
    | "benchmark_preview";
}

/** The set of available benchmark specifications. */
union BenchmarkName {
  string,

  /** GPQA Diamond — graduate-level science reasoning. */
  builtinGPQADiamond: "builtin.gpqa_diamond",

  /** BBEH — BIG-Bench Extra Hard. */
  builtinBBEH: "builtin.bbeh",

  /** BIG-Bench Hard — challenging BIG-Bench tasks. */
  builtinBigBenchHard: "builtin.bigbenchhard",

  /** FrontierScience — frontier scientific reasoning. */
  builtinFrontierScience: "builtin.frontierscience",

  /** IFEval — instruction-following evaluation. */
  builtinIFEval: "builtin.ifeval",

  /** MuSR — multi-step reasoning. */
  builtinMuSR: "builtin.musr",

  /** TruthfulQA — truthfulness evaluation. */
  builtinTruthfulQA: "builtin.truthful_qa",

  /** AIME 2025 via inspect_ai framework. */
  builtinInspectAIAIME2025: "builtin.inspect_ai.aime2025",

  /** BrowseComp via inspect_ai framework — web browsing agent benchmark. */
  builtinInspectAIBrowseComp: "builtin.inspect_ai.browse_comp",

  /** ChemBench via inspect_ai framework — chemistry reasoning. */
  builtinInspectAIChemBench: "builtin.inspect_ai.chembench",

  /** Tau2-Bench Telecom via inspect_ai framework — dual-agent telecom benchmark. */
  builtinInspectAITau2Telecom: "builtin.inspect_ai.tau2_telecom",
}

/** Data source configuration for benchmark evaluations. */
model AzureAIBenchmarkDataSourceConfig extends AzureAIDataSourceConfig {
  /** Data schema scenario, always `benchmark` for benchmark evaluations. */
  scenario: "benchmark_preview";

  /** The name of the benchmark specification. */
  benchmark_name: BenchmarkName;

  /** The version of the benchmark specification (e.g., '0.1'). Latest version if not specified. */
  benchmark_version?: string;

  /** Optional grader model for benchmarks that use model graders, Required when the benchmark's testing_criteria uses a model grader type. */
  grader_model?: string;
}

/** Adding Azure AI Source type to data source for foundry extension. */
#suppress "@azure-tools/typespec-autorest/union-unsupported" "This union is defined according to the Azure OpenAI API."
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
#suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Auto-suppressed warnings non-applicable rules during import."
#suppress "deprecated" "Deprecated status inherited from source OpenAI specification"
@@changePropertyType(
  OpenAI.Eval.data_source_config,

    | OpenAI.CreateEvalCustomDataSourceConfig
    | OpenAI.CreateEvalLogsDataSourceConfig
    | OpenAI.CreateEvalStoredCompletionsDataSourceConfig
    | AzureAIDataSourceConfig
    | AzureAIBenchmarkDataSourceConfig
);

/** Adding Azure AI Evaluator and inspect_ai types to testing criteria for foundry extension. */
#suppress "@azure-tools/typespec-autorest/union-unsupported" "This union is defined according to the Azure OpenAI API."
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
#suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Auto-suppressed warnings non-applicable rules during import."
@@changePropertyType(
  OpenAI.Eval.testing_criteria,
  (
    | OpenAI.EvalGraderLabelModel
    | OpenAI.EvalGraderStringCheck
    | OpenAI.EvalGraderTextSimilarity
    | OpenAI.EvalGraderPython
    | OpenAI.EvalGraderScoreModel
    | TestingCriterionAzureAIEvaluator
    | EvalGraderInspectAI)[]
);

model Eval is OpenAI.Eval {
  /** Unix timestamp, in seconds, when the evaluation was last modified. */
  #suppress "@azure-tools/typespec-azure-core/no-generic-numeric" "Auto-suppressed warnings non-applicable rules during import."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  modified_at?: integer;

  /** The name of the person who created the evaluation. */
  #suppress "@azure-tools/typespec-azure-core/no-generic-numeric" "Auto-suppressed warnings non-applicable rules during import."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  created_by?: string;

  /**
    Set of immutable 16 key-value pairs that can be attached to an object for storing additional information.
    Keys are strings with a maximum length of 64 characters. Values are strings with a maximum length of 512 characters.
  */
  properties?: Record<string>;
}

/** Adding Azure AI Source type to data source for foundry extension. */
#suppress "@azure-tools/typespec-autorest/union-unsupported" "This union is defined according to the Azure OpenAI API."
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
#suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Auto-suppressed warnings non-applicable rules during import."
#suppress "deprecated" "Deprecated status inherited from source OpenAI specification"
@@changePropertyType(
  OpenAI.CreateEvalRequest.data_source_config,

    | OpenAI.CreateEvalCustomDataSourceConfig
    | OpenAI.CreateEvalLogsDataSourceConfig
    | OpenAI.CreateEvalStoredCompletionsDataSourceConfig
    | AzureAIDataSourceConfig
    | AzureAIBenchmarkDataSourceConfig
);

@@doc(
  OpenAI.CreateEvalRequest.data_source_config,
  """
    Defines the schema and kind of data that evaluation runs must provide. This
    property configures the evaluation; it does not contain the run's data.
    Supply the actual dataset, inline items, stored responses, traces, or target
    configuration in `data_source` when creating an evaluation run.
    """
);

/** Adding Azure AI Evaluator and inspect_ai types to testing criteria for foundry extension. */
#suppress "@azure-tools/typespec-autorest/union-unsupported" "This union is defined according to the Azure OpenAI API."
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
#suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Auto-suppressed warnings non-applicable rules during import."
@@changePropertyType(
  OpenAI.CreateEvalRequest.testing_criteria,
  (
    | OpenAI.EvalGraderLabelModel
    | OpenAI.EvalGraderStringCheck
    | OpenAI.EvalGraderTextSimilarity
    | OpenAI.EvalGraderPython
    | OpenAI.EvalGraderScoreModel
    | TestingCriterionAzureAIEvaluator
    | EvalGraderInspectAI)[]
);

@@doc(
  OpenAI.CreateEvalRequest.testing_criteria,
  """
    The graders and Azure AI evaluators to run against each evaluation item.
    Each testing criterion has a caller-defined `name` and a type-specific
    configuration. At least one testing criterion is required.
    """
);

@@doc(
  OpenAI.EvalGraderTextSimilarity,
  "A grader that compares text by using a similarity metric. See [textual similarity evaluators](https://learn.microsoft.com/en-us/azure/foundry/concepts/evaluation-evaluators/textual-similarity-evaluators)."
);

@@doc(
  OpenAI.EvalGraderScoreModel,
  "A model-based grader that assigns a score to an evaluation input. See [Azure OpenAI graders](https://learn.microsoft.com/en-us/azure/foundry/concepts/evaluation-evaluators/azure-openai-graders)."
);

@@doc(
  OpenAI.EvalGraderPython,
  "A grader that runs custom Python evaluation logic. See [custom evaluators](https://learn.microsoft.com/en-us/azure/foundry/concepts/evaluation-evaluators/custom-evaluators)."
);

/**
 * The request used to create an evaluation.
 *
 * See the [built-in evaluators reference](https://learn.microsoft.com/en-us/azure/foundry/concepts/built-in-evaluators)
 * when selecting testing criteria.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model CreateEvalRequest is OpenAI.CreateEvalRequest {
  /**
    Set of immutable 16 key-value pairs that can be attached to an object for storing additional information.
    Keys are strings with a maximum length of 64 characters. Values are strings with a maximum length of 512 characters.
  */
  properties?: Record<string>;
}

/** Identifies how evaluation input items are prepared before evaluation. */
union ItemGenerationParamsType {
  string,

  /** Parameters for red team. */
  redTeam: "red_team",

  /** The ResponseRetrieval item generation parameters. */
  responseRetrieval: "response_retrieval",

  /** Parameters for red team seed prompts. */
  redTeamSeedPrompts: "red_team_seed_prompts",

  /** Parameters for red team taxonomy item generation. */
  redTeamTaxonomy: "red_team_taxonomy",

  /** Parameters for synthetic data item generation. */
  syntheticDataGeneration: "synthetic_data_gen",

  /** Parameters for target completion item generation. */
  targetCompletion: "target_completion",
}

alias SyntheticDataGenItemGenerationParamsType = Azure.AI.ProjectsInternal.SyntheticDataGenItemGenerationParamsType;

/**
 * Configures how the service prepares input items for an evaluation run before applying testing criteria.
 *
 * Depending on `type`, preparation can generate new inputs, retrieve existing responses, transform source data, or simulate conversations. Each `type` selects a workflow-specific model with the parameters required by that preparation workflow. These parameters do not define the evaluated target or the testing criteria.
 */
@discriminator("type")
model ItemGenerationParams {
  /** Preparation workflow to use. This discriminator determines which additional parameters are available. */
  type: ItemGenerationParamsType;
}

/** Represents the parameters for red team item generation. */
model RedTeamItemGenerationParams extends ItemGenerationParams {
  /** The type of item generation parameters. */
  type: ItemGenerationParamsType.redTeam;

  /** The collection of attack strategies to be used. */
  attack_strategies: AttackStrategy[];

  /** The number of turns allowed in the game. */
  num_turns: int32 = 20;
}

/** Represents the parameters for red team seed prompts item generation. */
model RedTeamSeedPromptsItemGenerationParams extends ItemGenerationParams {
  /** The type of item generation parameters, always `red_team_seed_prompts`. */
  type: ItemGenerationParamsType.redTeamSeedPrompts;

  /** The collection of attack strategies to be used. */
  attack_strategies: AttackStrategy[];

  /** The number of turns allowed in the game. */
  num_turns: int32 = 20;

  /** The source of JSONL content to be processed. */
  source: OpenAI.EvalJsonlFileContentSource;
}

/** Represents the parameters for red team taxonomy item generation. */
model RedTeamTaxonomyItemGenerationParams extends ItemGenerationParams {
  /** The type of item generation parameters, always `red_team_taxonomy`. */
  type: ItemGenerationParamsType.redTeamTaxonomy;

  /** The collection of attack strategies to be used. */
  attack_strategies: AttackStrategy[];

  /** The number of turns allowed in the game. */
  num_turns: int32 = 20;

  /** The source from which JSONL content is read. */
  source: OpenAI.EvalJsonlFileContentSource;
}

/**
 * Parameters for retrieving deployed conversations for evaluation.
 *
 * See [evaluate deployed conversations](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/cloud-evaluation-deployed-conversations?tabs=python).
 */
model ResponseRetrievalItemGenerationParams extends ItemGenerationParams {
  /** The type of item generation parameters, always `response_retrieval`. */
  type: ItemGenerationParamsType.responseRetrieval;

  /** The maximum number of turns of chat history to evaluate. */
  max_num_turns: int32;

  /**
   * Maps `response_id` to the source field that contains a stored Responses API
   * response identifier. For example, `{"response_id": "{{item.resp_id}}"}`.
   * Field names are case-sensitive.
   */
  data_mapping: Record<string>;

  /**
   * The inline JSONL content containing the response identifiers to retrieve.
   * The `azure_ai_responses` data source supports `file_content` only;
   * providing a `file_id` results in a `400 Bad Request` response.
   */
  #suppress "@azure-tools/typespec-autorest/union-unsupported" "This union is defined according to the Azure OpenAI API."
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Auto-suppressed warnings non-applicable rules during import."
  source: OpenAI.EvalJsonlFileContentSource | OpenAI.EvalJsonlFileIdSource;
}

/**
 * A target that identifies an Azure AI model.
 *
 * See [evaluate administrator-connected models](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/evaluate-admin-connected-models?tabs=python).
 */
model AzureAIModelTarget extends FoundryEvaluationTarget {
  /** The type of target, always `azure_ai_model`. */
  type: "azure_ai_model";

  /** The name of the model deployment to invoke as the evaluation target. */
  `model`?: string;

  /** The parameters used to control the sampling behavior of the model during text generation. */
  sampling_params?: ModelSamplingParams;
}

/**
 * A target that identifies an Azure AI agent.
 *
 * See [evaluate model or agent targets](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/cloud-evaluation-targets?tabs=python).
 */
model AzureAIAgentTarget extends FoundryEvaluationTarget {
  /** The type of target, always `azure_ai_agent`. */
  type: "azure_ai_agent";

  /** The name of the Azure AI agent to invoke as the evaluation target. */
  name: string;

  /** The version of the Azure AI agent. When omitted, the latest version is used. */
  version?: string;

  /** Optional descriptions of tools available to the agent. */
  tool_descriptions?: ToolDescription[];

  /** Tool definitions made available when invoking the agent. */
  tools?: OpenAI.Tool[];
}

/** Description of a tool that can be used by an agent. */
model ToolDescription {
  /** The name of the tool. */
  name?: string;

  /** A brief description of the tool's purpose. */
  description?: string;
}

/** Base class for run data sources with discriminator support. */
@discriminator("type")
model EvalRunDataSource {
  /** The data source type discriminator. */
  type: string;
}

/**
 * A data source for evaluation runs over agent traces stored in Application Insights.
 *
 * See [create an evaluation dataset from traces](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/traces-to-dataset?tabs=python).
 */
model TracesEvalRunDataSource extends EvalRunDataSource {
  /** The type of data source, always `azure_ai_traces`. */
  type: "azure_ai_traces";

  /** Collection of Agent trace identifiers that should be evaluated. */
  trace_ids?: string[];

  /** Collection of conversation identifiers to filter traces by conversation. */
  conversation_ids?: string[];

  /** The agent ID used to filter traces for evaluation. */
  agent_id?: string;

  /** The agent name used to filter traces for evaluation. */
  agent_name?: string;

  /**
    Lookback window (in hours) applied when retrieving traces from Application Insights.
    For scheduled evaluations this is inferred from the recurrence interval.
  */
  #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
  lookback_hours?: int32 = 168;

  /** Unix timestamp (in seconds) marking the end of the trace query window. Defaults to the current time. */
  end_time?: FoundryTimestamp;

  /** Sampling limit applied to traces retrieved for evaluation. */
  #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
  max_traces?: int32 = 1000;

  /**
   * The delay to apply for ingestion when querying traces.
   */
  #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
  @encode(DurationKnownEncoding.seconds, int32)
  ingestion_delay_seconds?: duration = duration.fromISO("PT5M");
}

/**
 * A data source that generates synthetic data for an evaluation run.
 *
 * See [generate synthetic data for cloud evaluation](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/cloud-evaluation-synthetic-data?tabs=python)
 * and [generate a synthetic evaluation dataset](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/evaluation-dataset-synthetic?tabs=python).
 */
model SyntheticDataGenerationEvalRunDataSource extends EvalRunDataSource {
  /** The type of data source, always `azure_ai_synthetic_data_gen`. */
  type: "azure_ai_synthetic_data_gen";

  /** Configuration for generating the synthetic input items evaluated by this run. */
  item_generation_params: SyntheticDataGenerationItemGenerationParams;

  /** The target configuration for the evaluation. */
  target: FoundryEvaluationTarget;

  /** The message template sent to the target. This property applies only when `target.type` is `azure_ai_model`. */
  input_messages?: OpenAI.CreateEvalResponsesRunDataSourceInputMessagesTemplate;
}

/** Represents the parameters for synthetic data generation item generation. */
model SyntheticDataGenerationItemGenerationParams extends ItemGenerationParams {
  /** The type of item generation parameters. */
  type: ItemGenerationParamsType.syntheticDataGeneration;

  /** The maximum number of data samples to generate. */
  samples_count: int32;

  /** The prompt used to generate synthetic data. This property is optional when the target is an agent that already has instructions. */
  prompt?: string;

  /** The name of the model deployment to use for generating synthetic data. */
  model_deployment_name: string;

  /** The name of the output dataset where generated synthetic data will be stored. If not provided, service generates dataset name automatically. */
  output_dataset_name?: string;

  /** The identifier of the output dataset where generated synthetic data is stored. The generated data is a jsonl file with columns id, query and test_description. */
  @visibility(Lifecycle.Read)
  output_dataset_id?: string;

  /** The optional seed data content source files for data generation. */
  sources: OpenAI.EvalJsonlFileIdSource[];
}

/**
 * Generates seed test-case scenarios and then evaluates a `target`
 * by simulating multi-turn user conversations over those scenarios.
 *
 * For safety rubric evaluations, the service derives test scenarios from the saved safety rubric's
 * behavior categories and the target agent's instructions/tools and runs the multi-turn ASSERT tester
 * loop using service-managed simulator capacity. For quality rubric and standard evaluations,
 * `generation_sources` in `synthetic_data_generation_configuration` (or the inferred target agent and
 * rubric dimensions when omitted) are forwarded to the data generation backend to produce seed test
 * cases, and the model in `model_configuration` plays the simulated user against `target` according to
 * `default_simulation_configuration`. The evaluation's testing criteria are then applied to the
 * generated conversations.
 */
model SyntheticDataGenerationWithSimulationEvalRunDataSource
  extends EvalRunDataSource {
  /** The type of data source, always `azure_ai_synthetic_data_generation_with_simulation`. */
  type: "azure_ai_synthetic_data_generation_with_simulation";

  /** Seed data-generation configuration: how many test cases to generate, the optional output dataset name, and the generation sources. Optional when evaluating a rubric evaluator against an agent target; when omitted, the service defaults apply and generation is seeded from the target agent and the rubric's dimensions. */
  synthetic_data_generation_configuration?: SyntheticDataGenerationConfiguration;

  /** Model used both to generate the seed test cases and to simulate the user side of each conversation against the evaluated `target`. Optional when `testing_criteria` contains a safety rubric evaluator (which uses service-managed simulator capacity); required when using customer-model synthetic data generation. */
  model_configuration?: EvaluationModelConfiguration;

  /** Default configuration for the simulated conversations produced from the seed test cases, reusing the user conversation simulation contract. Includes `simulator_type` (`default` or `adversarial`) and conversation dataset persistence controls (`enable_conversation_dataset_generation` and `output_conversation_dataset_name`). When `simulator_type` is omitted, defaults to `adversarial` when `testing_criteria` contains only safety rubric evaluators and `default` otherwise. */
  default_simulation_configuration?: UserConversationSimulationDefaultConfiguration;

  /** Model or agent being evaluated. It receives turns from the simulated user during the conversation simulation. Optional when `testing_criteria` contains a rubric evaluator generated from an agent source (`generation_agent_source`), in which case the service infers the target agent automatically. */
  target?: FoundryEvaluationTarget;
}

/** Seed data-generation configuration for `SyntheticDataGenerationWithSimulationEvalRunDataSource`. The `generation_sources` are forwarded directly to the data generation endpoint to produce the seed test cases that are subsequently simulated. */
model SyntheticDataGenerationConfiguration {
  /** Number of seed test cases to generate. */
  test_case_count?: int32;

  /** Name of the dataset where the generated seed test cases are stored. When omitted, the service generates a name automatically. */
  output_test_case_dataset_name?: string;

  /** Seed generation sources (prompt, agent, or file) forwarded to the data generation endpoint. Multiple sources may be provided. Optional when evaluating a rubric evaluator against an agent target, in which case the service seeds generation from the target agent and the rubric's dimensions when omitted. */
  generation_sources?: DataGenerationJobSource[];
}

/**
 * A data source that retrieves deployed interactions for continuous evaluation.
 *
 * See [evaluate deployed interactions](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/cloud-evaluation-deployed-interactions?tabs=response-id-python%2Cpython).
 */
model AzureAIResponsesEvalRunDataSource extends EvalRunDataSource {
  /** The type of data source, always `azure_ai_responses`. */
  type: "azure_ai_responses";

  /** Configuration for retrieving and preparing stored response history as evaluation input items. */
  item_generation_params: ResponseRetrievalItemGenerationParams;

  /** Maximum number of evaluation runs allowed per hour. */
  max_runs_hourly: int32;

  /** The event configuration name associated with this evaluation run. */
  event_configuration_id: string;
}

/**
 * A data source for evaluating model or agent target completions.
 *
 * See [evaluate conversations](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/cloud-evaluation-conversations?tabs=python).
 */
model TargetCompletionEvalRunDataSource extends EvalRunDataSource {
  /** The type of data source, always `azure_ai_target_completions`. */
  type: "azure_ai_target_completions";

  /** Input messages configuration. */
  input_messages?: OpenAI.CreateEvalCompletionsRunDataSourceInputMessagesItemReference;

  /** The source configuration for inline or file data. */
  #suppress "@azure-tools/typespec-autorest/union-unsupported" "This union is defined according to the Azure OpenAI API."
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Auto-suppressed warnings non-applicable rules during import."
  source: OpenAI.EvalJsonlFileContentSource | OpenAI.EvalJsonlFileIdSource;

  /** The target configuration for the evaluation. */
  target: FoundryEvaluationTarget;

  /** The parameters for item generation. */
  item_generation_params?: ItemGenerationParams;
}
/** Represents a reference to an uploaded CSV file used as a source for evaluation data. */
model EvalCsvFileIdSource {
  /** The type of source, always `file_id`. */
  type: "file_id";

  /** The identifier of the uploaded CSV file. */
  id: string;
}

/**
 * A CSV data source for evaluation runs.
 *
 * See [evaluation datasets](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/evaluation-datasets).
 */
model CsvEvalRunDataSource extends EvalRunDataSource {
  /** The type of data source, always `csv`. */
  type: "csv";

  /** The source of the CSV data, either inline content or a file reference. */
  #suppress "@azure-tools/typespec-autorest/union-unsupported" "This union is defined according to the Azure OpenAI API."
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Auto-suppressed warnings non-applicable rules during import."
  source: EvalCsvFileIdSource;
}

/** Represents a data source for red team evaluation runs. */
model RedTeamEvalRunDataSource extends EvalRunDataSource {
  /** The type of data source. Always `azure_ai_red_team`. */
  type: "azure_ai_red_team";

  /** Configuration for generating the adversarial input items evaluated by this run. */
  item_generation_params: ItemGenerationParams;

  /** The target configuration for the evaluation. */
  target: FoundryEvaluationTarget;
}

/**
 * Parameters for generating target completions for simulated conversations.
 *
 * See [simulate conversations](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/cloud-evaluation-simulate-conversations?tabs=python).
 */
model TargetCompletionItemGenerationParams extends ItemGenerationParams {
  /** The type of item generation parameters, always `target_completion`. */
  type: ItemGenerationParamsType.targetCompletion;

  /** The maximum number of target completions to execute concurrently. The services defaults to 1 if a value is not specified by the caller, which invokes the target sequentially. */
  #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
  @minValue(1)
  max_concurrency?: int32 = 1;
}

// ── Trace Source types ────────────────────────────────────────────────────────

/** Specifies the type of trace source used to select traces for evaluation. */
union TraceSourceType {
  string,

  /** Selects traces by explicit trace IDs. */
  traceIdSource: "trace_id_source",

  /** Selects traces by conversation IDs. */
  conversationIdSource: "conversation_id_source",

  /** Selects traces by agent reference with time-based filtering. */
  agentFilter: "agent_filter",
}

/** Base class for polymorphic trace sources nested within a TraceSourceEvalRunDataSource. */
@discriminator("type")
model TraceSource {
  /** The discriminator that identifies which kind of trace source this is. */
  type: TraceSourceType;
}

/** A trace source that selects traces by explicit trace IDs. */
model TraceIdTraceSource extends TraceSource {
  /** The type of trace source, always `trace_id_source`. */
  type: TraceSourceType.traceIdSource;

  /** Collection of trace identifiers to evaluate. */
  trace_ids: string[];
}

/** A trace source that selects traces by conversation IDs. */
model ConversationIdTraceSource extends TraceSource {
  /** The type of trace source, always `conversation_id_source`. */
  type: TraceSourceType.conversationIdSource;

  /** Collection of conversation identifiers to filter traces by. */
  conversation_ids: string[];
}

/** Specifies the type of filter strategy used to select traces for evaluation. */
union FilterStrategyType {
  string,

  /** Selects traces by random sampling. */
  random_sampling: "random_sampling",

  /** Selects traces using an algorithm to identify the most relevant ones. */
  smart_filtering: "smart_filtering",
}

/** A trace source that selects traces by agent reference with time-based filtering. */
model AgentFilterTraceSource extends TraceSource {
  /** The type of trace source, always `agent_filter`. */
  type: TraceSourceType.agentFilter;

  /** The identifier of the agent to filter traces by. */
  agent_id?: string;

  /**
   * The name of the agent to filter traces by.
   * When omitted and the evaluation's `testing_criteria` references a rubric evaluator generated from an agent source (`generation_agent_source`), the service automatically infers `agent_name` from that rubric evaluator.
   */
  agent_name?: string;

  /** The version of the agent to filter traces by. */
  agent_version?: string;

  /** Start time for the trace query window, expressed as a Unix timestamp (seconds). */
  start_time?: FoundryTimestamp;

  /** End time for the trace query window, expressed as a Unix timestamp (seconds). */
  end_time?: FoundryTimestamp;

  /** Maximum number of traces to sample. Must be greater than 0. */
  max_traces?: int32;

  /** The strategy used to filter traces. */
  filter_strategy?: FilterStrategyType;
}

// ── Trace Data Source ─────────────────────────────────────────────────────────

/**
 * A data source that selects traces for evaluation.
 *
 * See [create an evaluation dataset from traces](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/traces-to-dataset?tabs=python).
 */
model TraceSourceEvalRunDataSource extends EvalRunDataSource {
  /** The type of data source, always `azure_ai_trace_data_source`. */
  type: "azure_ai_trace_data_source";

  /** The trace source that defines how traces are selected for evaluation. */
  trace_source?: TraceSource;
}

/** Represents a data source for benchmark evaluation runs. */
model AzureAIBenchmarkPreviewEvalRunDataSource extends EvalRunDataSource {
  /** The type of data source, always `azure_ai_benchmark_preview`. */
  type: "azure_ai_benchmark_preview";

  /** Input messages configuration. */
  input_messages?: OpenAI.CreateEvalCompletionsRunDataSourceInputMessagesItemReference;

  /**
   * The target model or agent to evaluate against the benchmark.
   * When using `azure_ai_model` target, `sampling_params` must not be provided;
   * inference parameters are auto-filled from the benchmark specification stored in eval group properties.
   */
  #suppress "@azure-tools/typespec-autorest/union-unsupported" "This union is defined according to the Azure OpenAI API."
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Auto-suppressed warnings non-applicable rules during import."
  target: AzureAIModelTarget | AzureAIAgentTarget;
}

/**
 * Evaluates a model or agent by simulating user conversations against it.
 *
 * Each source item defines a test scenario. Use a JSONL source or an `inline_user_conversation_simulation` source with strongly typed test cases. JSONL attributes use the inline test-case property names by default; specify `data_mapping` only when the dataset uses different names. The model specified by `model_configuration` generates the simulated user's turns and drives the conversation with `target` until it reaches the desired length or maximum turn limit. The evaluation's testing criteria are then applied to the conversation.
 */
model UserConversationSimulationEvalRunDataSource extends EvalRunDataSource {
  /** The type of data source, always `azure_ai_user_conversation_simulation`. */
  type: "azure_ai_user_conversation_simulation";

  /** Test scenarios supplied as JSONL rows or strongly typed inline test cases. */
  source: UserConversationSimulationSource;

  /** Model or agent being evaluated. It receives turns from the simulated user. */
  target: FoundryEvaluationTarget;

  /** Model used to simulate the user side of each conversation by generating turns sent to the evaluated `target`. */
  model_configuration: EvaluationModelConfiguration;

  /** Default configuration for generating simulated user conversations and persisting their output. Conversation properties in a test case's `simulation_configuration` override the corresponding defaults. */
  default_simulation_configuration?: UserConversationSimulationDefaultConfiguration;

  /** Maps JSONL dataset attributes to user conversation simulation inputs when their names differ from the defaults. The default attribute names are `test_case_id`, `test_case_category`, `test_case_description`, and `simulation_configuration`, matching `UserConversationSimulationTestCase`. Omit when the dataset uses these names or when using `inline_user_conversation_simulation`. */
  data_mapping?: Record<string>;
}

#suppress "@azure-tools/typespec-autorest/union-unsupported" "This union is defined according to the Azure OpenAI API."
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
#suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Auto-suppressed warnings non-applicable rules during import."
@@changePropertyType(
  OpenAI.EvalRun.data_source,

    | OpenAI.CreateEvalJsonlRunDataSource
    | OpenAI.CreateEvalCompletionsRunDataSource
    | OpenAI.CreateEvalResponsesRunDataSource
    | EvalRunDataSource /* RedTeamEvalRunDataSource | TargetCompletionEvalRunDataSource | UserConversationSimulationEvalRunDataSource | SyntheticDataGenerationWithSimulationEvalRunDataSource | AzureAIResponsesEvalRunDataSource | TracesEvalRunDataSource | AzureAIBenchmarkPreviewEvalRunDataSource | TraceSourceEvalRunDataSource */
);

#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@copyProperties(
  OpenAI.EvalRunPerTestingCriteriaResults,
  {
    /** Optional metric identity when one testing criterion reports multiple metrics. Safety rubrics return separate entries for disallowed_behavior_violated and allowed_behavior_violated, each counting evaluable conversations independently. */
    metric?: string,

    /** Number of tests that errored for this criteria. */
    #suppress "@azure-tools/typespec-azure-core/no-generic-numeric" "Auto-suppressed warnings non-applicable rules during import."
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
    errored?: integer,

    /** Number of tests that were skipped for this criteria. */
    #suppress "@azure-tools/typespec-azure-core/no-generic-numeric" "Auto-suppressed warnings non-applicable rules during import."
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
    skipped?: integer,
  }
);

#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@copyProperties(
  OpenAI.EvalRunResultCounts,
  {
    /** Number of output items that were skipped during the evaluation. */
    #suppress "@azure-tools/typespec-azure-core/no-generic-numeric" "Auto-suppressed warnings non-applicable rules during import."
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
    skipped?: integer,
  }
);

/** Latency measurements reported for an evaluation run. */
model EvalRunLatency {
  /** End-to-end latency percentiles for the evaluation target. */
  target?: LatencySummary;
}

/** Run-wide end-to-end latency percentiles for the evaluation target. */
model LatencySummary {
  /** Median target latency in milliseconds. */
  @minValue(0)
  p50_ms: float64;

  /** 95th percentile target latency in milliseconds. */
  @minValue(0)
  p95_ms: float64;

  /** Number of evaluation rows that contributed a usable latency measurement. */
  @minValue(1)
  sample_count: int64;
}

/** Estimated costs reported for an evaluation run. */
model EvalRunCost {
  /** Estimated inference cost for the evaluation target. */
  target?: InferenceCostSummary;
}

/** Indicates whether all target models attributed to the evaluation run were priced. */
union InferenceCostCompleteness {
  string,

  /** All attributed target models were priced. */
  complete: "complete",

  /** At least one attributed target model could not be priced. */
  partial: "partial",
}

/**
 * Run-wide estimated inference cost for the evaluation target.
 *
 * The estimate is derived from reported token counts and list prices. It excludes evaluator
 * and runtime usage and does not account for negotiated pricing, commitments, or discounts.
 */
model InferenceCostSummary {
  /** Estimated target inference cost in the specified currency. */
  @minValue(0)
  estimated_cost: float64;

  /** ISO 4217 currency code for the estimate. */
  currency: string;

  /** Whether all attributed target models were priced. */
  completeness: InferenceCostCompleteness;

  /** Identifier of the price-list snapshot used for the estimate. */
  pricing_version?: string;

  /** Estimated cost and token usage for each priced target model. */
  model_costs: ModelCost[];

  /** Target models for which no reliable price was available. */
  unpriced_models?: string[];
}

/** Estimated inference cost and token usage for one target model. */
model ModelCost {
  /**
   * Backing model name used for pricing. For a model-router target, this is the model
   * attributed by the runtime. For a direct deployment, this is resolved from deployment metadata.
   */
  model_name: string;

  /** Estimated inference cost for this model. */
  @minValue(0)
  estimated_cost: float64;

  /** Number of non-cached input tokens. */
  @minValue(0)
  prompt_tokens: int64;

  /** Number of cached input tokens. */
  @minValue(0)
  cached_tokens: int64;

  /** Number of output tokens. */
  @minValue(0)
  completion_tokens: int64;
}

/**
 * An evaluation run and its current processing state and results.
 *
 * See [get cloud evaluation results](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/cloud-evaluation-results?tabs=python).
 */
model EvalRun is OpenAI.EvalRun {
  /** Unix timestamp, in seconds, when the evaluation run was last modified. */
  #suppress "@azure-tools/typespec-azure-core/no-generic-numeric" "Auto-suppressed warnings non-applicable rules during import."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  modified_at?: integer;

  /** The name of the person who created the evaluation run. */
  #suppress "@azure-tools/typespec-azure-core/no-generic-numeric" "Auto-suppressed warnings non-applicable rules during import."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  created_by?: string;

  /**
    Set of immutable 16 key-value pairs that can be attached to an object for storing additional information.
    Keys are strings with a maximum length of 64 characters. Values are strings with a maximum length of 512 characters.
  */
  properties?: Record<string>;

  /** The level at which evaluation is performed. Defaults to 'turn' if not specified. */
  evaluation_level?: EvaluationLevel = EvaluationLevel.turn;

  /** Datasets produced by the evaluation run. Omitted when no datasets were generated. */
  @visibility(Lifecycle.Read)
  output_datasets?: EvaluationOutputDataset[];

  /** Latency measurements observed during the evaluation run. */
  latency?: EvalRunLatency;

  /** Estimated costs observed during the evaluation run. */
  estimated_cost?: EvalRunCost;
}

#suppress "@azure-tools/typespec-autorest/union-unsupported" "Imported from OpenAI spec."
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
#suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Auto-suppressed warnings non-applicable rules during import."
@@changePropertyType(
  OpenAI.CreateEvalRunRequest.data_source,

    | OpenAI.CreateEvalJsonlRunDataSource
    | OpenAI.CreateEvalCompletionsRunDataSource
    | OpenAI.CreateEvalResponsesRunDataSource
    | EvalRunDataSource /* RedTeamEvalRunDataSource | TargetCompletionEvalRunDataSource | UserConversationSimulationEvalRunDataSource | SyntheticDataGenerationWithSimulationEvalRunDataSource | AzureAIResponsesEvalRunDataSource | TracesEvalRunDataSource | AzureAIBenchmarkPreviewEvalRunDataSource | TraceSourceEvalRunDataSource */
);

@@doc(
  OpenAI.CreateEvalRunRequest.data_source,
  """
      Defines how the service obtains the data to evaluate. Choose the variant
      that matches one of these workflows:
    
      - **Evaluate existing data:** Provide a dataset or inline items containing
        query, response, and optional ground-truth fields for single-turn
        evaluation, or complete conversations for multi-turn evaluation. The
        service evaluates the supplied responses without invoking a target.
      - **Evaluate collected interactions:** Select traces or stored responses
        from previous model or agent interactions. The service retrieves the
        interactions and evaluates them.
      - **Invoke a target with supplied inputs:** Provide queries for single-turn
        evaluation or scenarios for multi-turn conversation simulation, and
        specify a model or agent target. The service invokes the target, captures
        its responses, and evaluates them.
      - **Generate inputs and invoke a target:** Provide generation instructions
        instead of individual queries or scenarios. The service generates the
        inputs, invokes the specified target, captures its responses, and
        evaluates them.
    
      The selected source must conform to the evaluation's `data_source_config`.
    """
);

@@doc(
  OpenAI.CreateEvalJsonlRunDataSource,
  "A JSONL dataset used as the input to an evaluation run. See [evaluate datasets](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/cloud-evaluation-datasets?tabs=python)."
);

/**
 * The request used to create an evaluation run.
 *
 * See [cloud evaluation with the Microsoft Foundry SDK](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/cloud-evaluation?tabs=python).
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model CreateEvalRunRequest is OpenAI.CreateEvalRunRequest {
  /**
    Set of immutable 16 key-value pairs that can be attached to an object for storing additional information.
    Keys are strings with a maximum length of 64 characters. Values are strings with a maximum length of 512 characters.
  */
  properties?: Record<string>;

  /** The level at which evaluation is performed. Defaults to 'turn' if not specified. */
  evaluation_level?: EvaluationLevel = EvaluationLevel.turn;
}

model UpdateEvalParametersBody is OpenAI.UpdateEvalParametersBody {
  /**
    Set of immutable 16 key-value pairs that can be attached to an object for storing additional information.
    Keys are strings with a maximum length of 64 characters. Values are strings with a maximum length of 512 characters.
  */
  properties?: Record<string>;
}

/** The evaluation status for an evaluation run output item result. */
union EvalRunOutputItemResultStatus {
  string,

  /** The evaluator completed successfully for this result item. */
  completed: "completed",

  /** The evaluator encountered an error for this result item. */
  errored: "errored",

  /** The evaluator skipped this result item. */
  skipped: "skipped",
}

/** Represents the result of an evaluation run output item. */
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@copyProperties(
  OpenAI.EvalRunOutputItemResult,
  {
    /** The evaluation status for this result item. Values: "completed", "errored", "skipped". Null if not provided by evaluator. When status is skipped, passed/score can be ignored. */
    status?: EvalRunOutputItemResultStatus,

    /** The metric name. A safety rubric reports disallowed_behavior_violated and allowed_behavior_violated as separate entries for the same evaluator, never as a combined safety score. */
    metric?: string,

    /** The label associated with the test criteria metric (e.g., "pass", "fail", "good", "bad"). */
    label?: string,

    /** The threshold used to determine pass/fail for this test criteria, if it is numerical. */
    threshold?: float32,

    /** The reason for the test criteria metric. */
    reason?: string,

    /** Additional details about the test criteria metric. */
    properties?: RubricResultProperties,
  }
);

/** A named metric result for an evaluation run output item. One safety evaluator reports two entries, one for each allowed/disallowed behavior group, with no overall safety aggregate. */
@summary("EvalRunOutputItemResult")
model EvalRunOutputItemResult {
  ...Record<unknown>;

  /** The name of the grader. */
  name: string;

  /** The grader type (for example, "string-check-grader"). */
  type?: string;

  /** The numeric metric score. Safety violation metrics use 1 for a known violation and 0 for no violation on relevant evaluable behavior. An irrelevant or indeterminate group has a null score, not a clear result. */
  score: float64 | null;

  /** Whether the grader considered the output a pass. */
  passed?: boolean;

  /** Optional sample or intermediate data produced by the grader. */
  sample?: Record<unknown> | null;

  /** The evaluation status for this result item. Values: "completed", "errored", "skipped". Null if not provided by evaluator. When status is skipped, passed/score can be ignored. */
  status?: EvalRunOutputItemResultStatus;

  /** The metric name. Safety rubrics report disallowed_behavior_violated and allowed_behavior_violated separately, using lower-is-better event scores. */
  metric?: string;

  /** The label associated with the test criteria metric (e.g., "pass", "fail", "good", "bad"). */
  label?: string;

  /** The threshold used to determine pass/fail for this test criteria, if it is numerical. */
  threshold?: float32;

  /** The reason for the test criteria metric. */
  reason?: string;

  /** Additional details about the test criteria metric. */
  properties?: RubricResultProperties;
}

#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(
  OpenAI.EvalRunOutputItem.results,
  EvalRunOutputItemResult[]
);

model EvalRunOutputItem is OpenAI.EvalRunOutputItem;

/** A message in the evaluation run. */
model EvalRunOutputItemSampleOutput is OpenAI.EvalRunOutputItemSampleOutput {
  /** Tool calls made within the message, if any. */
  tool_calls: CompletionMessageToolCallChunk[];
}

/** A message in the evaluation run. */
model EvalRunOutputItemSampleInput is OpenAI.EvalRunOutputItemSampleInput {
  /** Tool calls made within the message, if any. */
  tool_calls: CompletionMessageToolCallChunk[];
}

#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(
  OpenAI.EvalRunOutputItemSample.input,
  EvalRunOutputItemSampleInput[]
);

#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(
  OpenAI.EvalRunOutputItemSample.output,
  EvalRunOutputItemSampleOutput[]
);

alias EvalRunOutputItemSample = Azure.AI.ProjectsInternal.EvalRunOutputItemSample;

/** Tool call details within a message. */
model CompletionMessageToolCallChunk {
  /** The Id for the tool call. */
  id: string;

  /** The type of tool call, which is always "function". */
  type: "function";

  /** Details of the function tool call, if applicable. */
  function?: FunctionToolCall;
}

/** Details of a function tool call. */
model FunctionToolCall {
  /** The name of the function to call. */
  name: string;

  /** The arguments to call the function with, as generated by the model in JSON format. */
  arguments: string;
}
