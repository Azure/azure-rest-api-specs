import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./models/agents/ResiliencyAgentResponse.tsp";
import "./models/agents/ResiliencyAgentItems.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.ResourceManager;

namespace Microsoft.AzureResilienceManagement;

/** Parameters supported by the response list operation. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentResponseListParameters {
  ...ResiliencyAgentItemListContinuationParameter;
}

@armResourceOperations
@added(Versions.v2027_01_01_preview)
interface ResiliencyAgentResponses {
  /** Gets a response without its input or output items. */
  get is ArmResourceRead<ResiliencyAgentResponseResource>;

  /** Creates or replaces a resiliency agent response. */
  @autoRoute
  @armResourceCreateOrUpdate(ResiliencyAgentResponseResource)
  @put
  createOrUpdate is Azure.ResourceManager.Foundations.ArmCreateOperation<
    ResourceInstanceParameters<ResiliencyAgentResponseResource>,
    ResiliencyAgentResponseCreateOrUpdateContent,
    | ArmResourceUpdatedResponse<ResiliencyAgentResponseResource>
    | ArmResourceCreatedSyncResponse<ResiliencyAgentResponseResource>,
    Azure.ResourceManager.CommonTypes.ErrorResponse
  >;

  /** Updates response metadata. */
  update is ArmCustomPatchSync<
    ResiliencyAgentResponseResource,
    ResiliencyAgentResponseUpdate
  >;

  /** Deletes a response. */
  delete is ArmResourceDeleteSync<ResiliencyAgentResponseResource>;

  /** Lists responses belonging to a resiliency agent. */
  listByResiliencyAgent is ArmResourceListByParent<
    ResiliencyAgentResponseResource,
    Parameters = ResiliencyAgentResponseListParameters
  >;

  /** Lists this response's input items followed by its output items. */
  @list
  listItems is ArmResourceActionSync<
    ResiliencyAgentResponseResource,
    void,
    ArmResponse<ResiliencyAgentConversationItemListResult>,
    Parameters = ResiliencyAgentItemListContinuationParameter
  >;
}
