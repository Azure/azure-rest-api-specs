import "../common/service.tsp";
import "../common/models.tsp";

using TypeSpec.Rest;

namespace Azure.AI.Projects;

@doc("Model Deployment Definition")
@resource("deployments")
@discriminator("type")
model Deployment {
  @doc("The type of the deployment")
  type: DeploymentType;

  @doc("Name of the deployment")
  @visibility(Lifecycle.Read)
  @key("name")
  name: string;
}

@doc("Model Deployment Definition")
model ModelDeployment extends Deployment {
  @doc("The type of the deployment")
  type: DeploymentType.ModelDeployment;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Publisher-specific name of the deployed model")
  @visibility(Lifecycle.Read)
  modelName: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Publisher-specific version of the deployed model")
  @visibility(Lifecycle.Read)
  modelVersion: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Name of the deployed model's publisher")
  @visibility(Lifecycle.Read)
  modelPublisher: string;

  @doc("Capabilities of deployed model")
  @visibility(Lifecycle.Read)
  capabilities: Record<string>;

  @doc("Sku of the model deployment")
  @visibility(Lifecycle.Read)
  sku: Sku;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Name of the connection the deployment comes from")
  @visibility(Lifecycle.Read)
  connectionName?: string;
}

@doc("Sku information")
model Sku {
  @doc("Sku capacity")
  capacity: int64;

  @doc("Sku family")
  family: string;

  @doc("Sku name")
  name: string;

  @doc("Sku size")
  size: string;

  @doc("Sku tier")
  tier: string;
}

union DeploymentType {
  string,

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Model deployment")
  ModelDeployment: "ModelDeployment",
}
