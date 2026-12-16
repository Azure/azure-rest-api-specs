import "./models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Azure.Core.Traits;

namespace Azure.AI.Projects;

alias DeploymentOperations = FoundryAzureOperations<{}>;

@tag("Deployments")
interface Deployments {
  /** Retrieves a deployed model. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Deployments.getDeployment; renaming it would change the client API."
  @summary("Get a deployment")
  get is DeploymentOperations.ResourceRead<Deployment>;

  /** Returns the deployed models available in the current project, optionally filtered by publisher, model name, or deployment type. */
  #suppress "@azure-tools/typespec-foundry-core/standard-pagination" "Back compat: Existing list operation; changing its paging parameters or response would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Deployments.listDeployments; renaming it would change the client API."
  @summary("List deployments")
  list is DeploymentOperations.ResourceList<
    Deployment,
    ListQueryParametersTrait<{
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @doc("Model publisher to filter models by")
      @query("modelPublisher")
      modelPublisher?: string;

      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @doc("Model name (the publisher specific name) to filter models by")
      @query("modelName")
      modelName?: string;

      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @doc("Type of deployment to filter list by")
      @query("deploymentType")
      deploymentType?: DeploymentType;
    }>
  >;
}
