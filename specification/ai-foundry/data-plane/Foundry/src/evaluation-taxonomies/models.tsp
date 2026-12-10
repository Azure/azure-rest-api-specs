import "../common/models.tsp";
import "../openai/evaluations/models.tsp";

using TypeSpec.Rest;
using TypeSpec.OpenAPI;

namespace Azure.AI.Projects;

const EvaluationTaxonomiesRequiredPreviews = #{
  required_previews: #[FoundryFeaturesOptInKeys.evaluations_v1_preview],
};

@doc("Evaluation Taxonomy Definition")
@resource("evaluationtaxonomies")
@extension("x-ms-foundry-meta", EvaluationTaxonomiesRequiredPreviews)
model EvaluationTaxonomy {
  ...AssetBase;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Input configuration for the evaluation taxonomy.")
  taxonomyInput: EvaluationTaxonomyInput;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("List of taxonomy categories.")
  taxonomyCategories?: TaxonomyCategory[];

  @doc("Additional properties for the evaluation taxonomy.")
  properties?: Record<string>;
}

@doc("Type of the evaluation taxonomy input.")
@extension("x-ms-foundry-meta", EvaluationTaxonomiesRequiredPreviews)
union EvaluationTaxonomyInputType {
  string,

  @doc("Agent")
  agent: "agent",

  @doc("Policy")
  policy: "policy",
}

@discriminator("type")
@doc("Input configuration for the evaluation taxonomy.")
@extension("x-ms-foundry-meta", EvaluationTaxonomiesRequiredPreviews)
model EvaluationTaxonomyInput {
  @doc("Input type of the evaluation taxonomy.")
  type: EvaluationTaxonomyInputType;
}

@doc("Input configuration for the evaluation taxonomy when the input type is agent.")
@extension("x-ms-foundry-meta", EvaluationTaxonomiesRequiredPreviews)
model AgentTaxonomyInput extends EvaluationTaxonomyInput {
  @doc("Input type of the evaluation taxonomy.")
  type: EvaluationTaxonomyInputType.agent;

  @doc("Target configuration for the agent.")
  target: FoundryEvaluationTarget;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("List of risk categories to evaluate against.")
  riskCategories: RiskCategory[];
}

@doc("Taxonomy category definition.")
@extension("x-ms-foundry-meta", EvaluationTaxonomiesRequiredPreviews)
model TaxonomyCategory {
  @doc("Unique identifier of the taxonomy category.")
  id: string;

  @doc("Name of the taxonomy category.")
  name: string;

  @doc("Description of the taxonomy category.")
  description?: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Risk category associated with this taxonomy category.")
  riskCategory: RiskCategory;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("List of taxonomy sub categories.")
  subCategories: TaxonomySubCategory[];

  @doc("Additional properties for the taxonomy category.")
  properties?: Record<string>;
}

@doc("Taxonomy sub-category definition.")
@extension("x-ms-foundry-meta", EvaluationTaxonomiesRequiredPreviews)
model TaxonomySubCategory {
  @doc("Unique identifier of the taxonomy sub-category.")
  id: string;

  @doc("Name of the taxonomy sub-category.")
  name: string;

  @doc("Description of the taxonomy sub-category.")
  description?: string;

  @doc("List of taxonomy items under this sub-category.")
  enabled: boolean;

  @doc("Additional properties for the taxonomy sub-category.")
  properties?: Record<string>;
}
