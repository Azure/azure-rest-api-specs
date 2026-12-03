import "../common/models.tsp";

using TypeSpec.Rest;
using Azure.Core.Foundations;
using TypeSpec.OpenAPI;

namespace Azure.AI.Projects;

const InsightsRequiredPreviews = #{
  conditional_previews: #[FoundryFeaturesOptInKeys.insights_v1_preview],
};

@doc("The response body for cluster insights.")
@resource("insights")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model Insight {
  @doc("The unique identifier for the insights report.")
  @key("id")
  @visibility(Lifecycle.Read)
  id: string;

  @doc("Metadata about the insights report.")
  @visibility(Lifecycle.Read)
  metadata: InsightsMetadata;

  @doc("The current state of the insights.")
  @visibility(Lifecycle.Read)
  state: OperationState;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("User friendly display name for the insight.")
  displayName: string;

  @doc("Request for the insights analysis.")
  request: InsightRequest;

  @doc("The result of the insights report.")
  @visibility(Lifecycle.Read)
  result?: InsightResult;
}

@doc("Configuration of the model used in the insight generation.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model InsightModelConfiguration {
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("The model deployment to be evaluated. Accepts either the deployment name alone or with the connection name as '{connectionName}/<modelDeploymentName>'.")
  modelDeploymentName: string;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@doc("The request of the insights report.")
@discriminator("type")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model InsightRequest {
  @doc("The type of request.")
  type: InsightType;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@doc("Insights on set of Evaluation Results")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model EvaluationRunClusterInsightRequest extends InsightRequest {
  @doc("The type of insights request.")
  type: InsightType.EvaluationRunClusterInsight;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Evaluation Id for the insights.")
  evalId: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("List of evaluation run IDs for the insights.")
  runIds: string[];

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Configuration of the model used in the insight generation.")
  modelConfiguration?: InsightModelConfiguration;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@doc("Insights on set of Agent Evaluation Results")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model AgentClusterInsightRequest extends InsightRequest {
  @doc("The type of request.")
  type: InsightType.AgentClusterInsight;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Identifier for the agent.")
  agentName: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Configuration of the model used in the insight generation.")
  modelConfiguration?: InsightModelConfiguration;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@doc("Evaluation Comparison Request")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model EvaluationComparisonInsightRequest extends InsightRequest {
  @doc("The type of request.")
  type: InsightType.EvaluationComparison;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Identifier for the evaluation.")
  evalId: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("The baseline run ID for comparison.")
  baselineRunId: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("List of treatment run IDs for comparison.")
  treatmentRunIds: string[];
}

@doc("The request of the insights.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
union InsightType {
  string,

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Insights on an Evaluation run result.")
  EvaluationRunClusterInsight: "EvaluationRunClusterInsight",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Cluster Insight on an Agent.")
  AgentClusterInsight: "AgentClusterInsight",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Evaluation Comparison.")
  EvaluationComparison: "EvaluationComparison",
}

@doc("Metadata about the insights.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model InsightsMetadata {
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  #suppress "@azure-tools/typespec-foundry-core/use-foundry-timestamp" "Back compat: Existing date-time wire format; changing it to Unix seconds would break clients."
  @doc("The timestamp when the insights were created.")
  createdAt: utcDateTime;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  #suppress "@azure-tools/typespec-foundry-core/use-foundry-timestamp" "Back compat: Existing date-time wire format; changing it to Unix seconds would break clients."
  @doc("The timestamp when the insights were completed.")
  completedAt?: utcDateTime;
}

@doc("The result of the insights.")
@discriminator("type")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model InsightResult {
  @doc("The type of insights result.")
  type: InsightType;
}

@doc("Insights from the evaluation comparison.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model EvaluationComparisonInsightResult extends InsightResult {
  @doc("The type of insights result.")
  type: InsightType.EvaluationComparison;

  @doc("Comparison results for each treatment run against the baseline.")
  comparisons: EvalRunResultComparison[];

  @doc("The statistical method used for comparison.")
  method: string;
}

@doc("Comparison results for treatment runs against the baseline.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model EvalRunResultComparison {
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Name of the testing criteria.")
  testingCriteria: string;

  @doc("Metric being evaluated.")
  metric: string;

  @doc("Name of the evaluator for this testing criteria.")
  evaluator: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Summary statistics of the baseline run.")
  baselineRunSummary: EvalRunResultSummary;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("List of comparison results for each treatment run.")
  compareItems: EvalRunResultCompareItem[];
}

@doc("Summary statistics of a metric in an evaluation run.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model EvalRunResultSummary {
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("The evaluation run ID.")
  runId: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Number of samples in the evaluation run.")
  sampleCount: int32;

  @doc("Average value of the metric in the evaluation run.")
  average: float32;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Standard deviation of the metric in the evaluation run.")
  standardDeviation: float32;
}

@doc("Metric comparison for a treatment against the baseline.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model EvalRunResultCompareItem {
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("The treatment run ID.")
  treatmentRunId: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Summary statistics of the treatment run.")
  treatmentRunSummary: EvalRunResultSummary;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Estimated difference between treatment and baseline.")
  deltaEstimate: float32;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("P-value for the treatment effect.")
  pValue: float32;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Type of treatment effect.")
  treatmentEffect: TreatmentEffectType;
}

@doc("Treatment Effect Type.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
union TreatmentEffectType {
  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Not enough samples to determine treatment effect.")
  TooFewSamples: "TooFewSamples",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("No significant difference between treatment and baseline.")
  Inconclusive: "Inconclusive",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Indicates the metric changed with statistical significance, but the direction is neutral.")
  Changed: "Changed",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Indicates the treatment significantly improved the metric compared to baseline.")
  Improved: "Improved",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Indicates the treatment significantly degraded the metric compared to baseline.")
  Degraded: "Degraded",

  string,
}

@doc("Insights from the cluster analysis.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model ClusterInsightResult {
  @doc("Summary of the insights report.")
  summary: InsightSummary;

  @doc("List of clusters identified in the insights.")
  clusters: InsightCluster[];

  @doc("""
      Optional mapping of IDs to 2D coordinates used by the UX for visualization.
    
      The map keys are string identifiers (for example, a cluster id or a sample id)
      and the values are the coordinates and visual size for rendering on a 2D chart.
    
      This property is omitted unless the client requests coordinates (for example,
      by passing `includeCoordinates=true` as a query parameter).
    
      Example:
      ```
      {
        "cluster-1": { "x": 12, "y": 34, "size": 8 },
        "sample-123": { "x": 18, "y": 22, "size": 4 }
      }
      ```
    
      Coordinates are intended only for client-side visualization and do not
      modify the canonical insights results.
    """)
  coordinates?: Record<ChartCoordinate>;
}

@doc("Insights from the evaluation run cluster analysis.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model EvaluationRunClusterInsightResult extends InsightResult {
  @doc("The type of insights result.")
  type: InsightType.EvaluationRunClusterInsight;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  clusterInsight: ClusterInsightResult;
}

@doc("Insights from the agent cluster analysis.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model AgentClusterInsightResult extends InsightResult {
  @doc("The type of insights result.")
  type: InsightType.AgentClusterInsight;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  clusterInsight: ClusterInsightResult;
}

@doc("Summary of the error cluster analysis.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model InsightSummary {
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Total number of samples analyzed.")
  sampleCount: int32;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Total number of unique subcluster labels.")
  uniqueSubclusterCount: int32;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Total number of unique clusters.")
  uniqueClusterCount: int32;

  @doc("Method used for clustering.")
  method: string;

  @doc("Token usage while performing clustering analysis")
  usage: ClusterTokenUsage;
}

@doc("Token usage for cluster analysis")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model ClusterTokenUsage {
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("input token usage")
  inputTokenUsage: int32;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("output token usage")
  outputTokenUsage: int32;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("total token usage")
  totalTokenUsage: int32;
}

@doc("Coordinates for the analysis chart.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model ChartCoordinate {
  @doc("X-axis coordinate.")
  x: int32;

  @doc("Y-axis coordinate.")
  y: int32;

  @doc("Size of the chart element.")
  size: int32;
}

@doc("The type of sample used in the analysis.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
union SampleType {
  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("A sample from the evaluation result.")
  EvaluationResultSample: "EvaluationResultSample",

  string,
}

@doc("A sample from the analysis.")
@discriminator("type")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model InsightSample {
  @doc("The unique identifier for the analysis sample.")
  id: string;

  @doc("Sample type")
  type: SampleType;

  @doc("Features to help with additional filtering of data in UX.")
  features: Record<unknown>;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Info about the correlation for the analysis sample.")
  correlationInfo: Record<unknown>;
}

@doc("A sample from the evaluation result.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model EvaluationResultSample extends InsightSample {
  @doc("Evaluation Result Sample Type")
  type: SampleType.EvaluationResultSample;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Evaluation result for the analysis sample.")
  evaluationResult: EvalResult;
}

@doc("Result of the evaluation.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model EvalResult {
  @doc("name of the check")
  name: string;

  @doc("type of the check")
  type: string;

  @doc("score")
  score: float32;

  @doc("indicates if the check passed or failed")
  passed: boolean;
}

@doc("A cluster of analysis samples.")
@extension("x-ms-foundry-meta", InsightsRequiredPreviews)
model InsightCluster {
  @doc("The id of the analysis cluster.")
  id: string;

  @doc("Label for the cluster")
  label: string;

  @doc("Suggestion for the cluster")
  suggestion: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("The title of the suggestion for the cluster")
  suggestionTitle: string;

  @doc("Description of the analysis cluster.")
  description: string;

  @doc("The weight of the analysis cluster. This indicate number of samples in the cluster.")
  weight: int32;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("List of subclusters within this cluster. Empty if no subclusters exist.")
  subClusters?: InsightCluster[];

  @doc("List of samples that belong to this cluster. Empty if samples are part of subclusters.")
  samples?: InsightSample[];
}
