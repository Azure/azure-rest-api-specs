import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./models/agents/ResiliencyAgentResource.tsp";
import "./models/agents/ResiliencyAgentConversation.tsp";
import "./models/agents/ResiliencyAgentConversationFile.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.ResourceManager;
using Azure.Core;
using Azure.ResourceManager.CommonTypes;
using Azure.ResourceManager.Foundations;
using Azure.ResourceManager.BaseTypes;
using Azure.ResourceManager.BaseTypes.Agents;
using TypeSpec.OpenAPI;

namespace Microsoft.AzureResilienceManagement;

@armResourceOperations
@added(Versions.v2027_01_01_preview)
interface ResiliencyAgents {
  /** Gets a resiliency agent by name. */
  get is ArmResourceRead<ResiliencyAgent>;

  /** Creates or updates a resiliency agent. */
  createOrUpdate is ArmResourceCreateOrReplaceSync<ResiliencyAgent>;

  /** Updates a resiliency agent. */
  update is ArmCustomPatchSync<ResiliencyAgent, ResiliencyAgentUpdate>;

  /** Deletes a resiliency agent. */
  delete is ArmResourceDeleteSync<ResiliencyAgent>;

  /** Lists resiliency agents in a resource group. */
  listByResourceGroup is ArmResourceListByParent<ResiliencyAgent>;

  /** Lists resiliency agents in a subscription. */
  listBySubscription is ArmListBySubscription<ResiliencyAgent>;
}
