import "./models.tsp";

using TypeSpec.Http;
using TypeSpec.Versioning;

namespace Azure.AI.Projects;

alias EvaluationsOperations = FoundryAzureOperations<{}>;

@route("evaluations")
@removed(Versions.v1)
interface Evaluations {
  /** Retrieves the specified evaluation run and its current status. */
  #suppress "@azure-tools/typespec-foundry-core/flat-routes" "Back compat: Existing nested route; changing the path would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  @summary("Get an evaluation run")
  get is EvaluationsOperations.ResourceRead<Evaluation>;

  /** Returns the evaluation runs available in the current project. */
  #suppress "@azure-tools/typespec-foundry-core/flat-routes" "Back compat: Existing nested route; changing the path would break clients."
  #suppress "@azure-tools/typespec-foundry-core/standard-pagination" "Back compat: Existing list operation; changing its paging parameters or response would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  @summary("List evaluation runs")
  list is EvaluationsOperations.ResourceList<Evaluation>;

  /** Submits a new evaluation run with the provided configuration. */
  #suppress "@azure-tools/typespec-foundry-core/flat-routes" "Back compat: Existing nested route; changing the path would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations"
  @summary("Create an evaluation run")
  @route("runs:run")
  @post
  create is FoundryOperation<
    {
      @doc("Evaluation to be run")
      @body
      evaluation: Evaluation;
    },
    ResourceCreatedResponse<Evaluation>
  >;

  /** Submits a new agent evaluation run with the provided request. */
  #suppress "@azure-tools/typespec-foundry-core/flat-routes" "Back compat: Existing nested route; changing the path would break clients."
  #suppress "@azure-tools/typespec-foundry-core/route-casing" "Back compat: Existing route; changing the path would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Evaluations.createAgentEvaluation; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations"
  @summary("Create an agent evaluation run")
  @route("runs:runAgent")
  @post
  createAgentEvaluation is FoundryOperation<
    {
      @doc("Agent evaluation to be run")
      @body
      evaluation: AgentEvaluationRequest;
    },
    ResourceCreatedResponse<AgentEvaluation>
  >;

  /** Cancels the specified evaluation run before it completes. */
  #suppress "@azure-tools/typespec-foundry-core/flat-routes" "Back compat: Existing nested route; changing the path would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations"
  @summary("Cancel an evaluation run")
  @post
  cancel is EvaluationsOperations.ResourceAction<
    Evaluation,
    {},
    Http.NoContentResponse
  >;

  /** Removes the specified evaluation run from the project. */
  #suppress "@azure-tools/typespec-foundry-core/flat-routes" "Back compat: Existing nested route; changing the path would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  @summary("Delete an evaluation run")
  delete is EvaluationsOperations.ResourceDelete<Evaluation>;
}
