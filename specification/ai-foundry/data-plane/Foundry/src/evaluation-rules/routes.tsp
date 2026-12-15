import "../common/models.tsp";
import "../common/servicepatterns.tsp";
import "./models.tsp";

using TypeSpec.Http;

namespace Azure.AI.Projects;

alias EvaluationRulesPreviewHeader = WithConditionalFoundryPreviewHeader<FoundryFeaturesOptInKeys.evaluations_v1_preview>;

alias EvaluationRulesFilterQueryParams = {
  /** The action type query parameter. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @query("actionType")
  @doc("Filter by action type. When omitted, rules of all action types are returned.")
  actionType?: EvaluationRuleActionType;

  /** The agent name query parameter. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @query("agentName")
  @doc("Filter by the agent name.")
  agentName?: string;

  /** The enabled query parameter. */
  @query("enabled")
  @doc("Filter by the enabled status.")
  enabled?: boolean;
};

#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "We are using service specific operation templates"
@tag("Evaluation Rules")
interface EvaluationRules {
  // GET /evaluationrules/{id}
  /** Retrieves the specified evaluation rule and its configuration. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method EvaluationRules.getEvaluationRule; renaming it would change the client API."
  @summary("Get an evaluation rule")
  get is FoundryResourceOperation<
    EvaluationRule,
    {},
    Azure.Core.Foundations.ResourceOkResponse<EvaluationRule>
  >;

  // DELETE /evaluationrules/{id}
  /** Removes the specified evaluation rule from the project. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method EvaluationRules.deleteEvaluationRule; renaming it would change the client API."
  @summary("Delete an evaluation rule")
  @Http.delete
  delete is FoundryResourceOperation<
    EvaluationRule,
    {},
    Http.NoContentResponse
  >;

  // PUT /evaluationrules/{id}
  /** Creates a new evaluation rule, or replaces the existing rule when the identifier matches. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method EvaluationRules.createOrUpdateEvaluationRule; renaming it would change the client API."
  @summary("Create or update an evaluation rule")
  @Http.put
  createOrUpdate is FoundryResourceOperation<
    EvaluationRule,
    {
      ...EvaluationRulesPreviewHeader;

      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @doc("Evaluation rule resource")
      @Http.bodyRoot
      evaluationRule: EvaluationRule;
    },
    Azure.Core.Foundations.ResourceCreatedOrOkResponse<EvaluationRule>
  >;

  // GET /evaluationrules
  /** Returns the evaluation rules configured for the project, including scheduled trace and dataset evaluations, optionally filtered by action type, agent name, or enabled state. */
  #suppress "@azure-tools/typespec-foundry-core/standard-pagination" "Back compat: Existing list operation; changing its paging parameters or response would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method EvaluationRules.listEvaluationRules; renaming it would change the client API."
  @summary("List evaluation rules")
  @Rest.listsResource(EvaluationRule)
  list is FoundryResourceList<
    EvaluationRule,
    EvaluationRulesFilterQueryParams,
    Azure.Core.Page<EvaluationRule>
  >;
}
