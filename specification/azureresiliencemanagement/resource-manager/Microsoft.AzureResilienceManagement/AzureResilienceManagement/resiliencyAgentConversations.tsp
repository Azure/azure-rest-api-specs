import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-resource-manager";

import "./models/agents/ResiliencyAgentConversation.tsp";
import "./models/agents/ResiliencyAgentItems.tsp";

using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;

namespace Microsoft.AzureResilienceManagement;

@armResourceOperations
@added(Versions.v2027_01_01_preview)
interface ResiliencyAgentConversations {
  /** Gets a conversation without its items. */
  get is ArmResourceRead<ResiliencyAgentConversationResource>;

  /** Creates or replaces a conversation. */
  @autoRoute
  @armResourceCreateOrUpdate(ResiliencyAgentConversationResource)
  @put
  createOrUpdate is Azure.ResourceManager.Foundations.ArmCreateOperation<
    ResourceInstanceParameters<ResiliencyAgentConversationResource>,
    ResiliencyAgentConversationCreateOrUpdateContent,
    | ArmResourceUpdatedResponse<ResiliencyAgentConversationResource>
    | ArmResourceCreatedSyncResponse<ResiliencyAgentConversationResource>,
    Azure.ResourceManager.CommonTypes.ErrorResponse
  >;

  /** Updates conversation metadata. */
  update is ArmCustomPatchSync<
    ResiliencyAgentConversationResource,
    ResiliencyAgentConversationUpdate
  >;

  /** Deletes a conversation. */
  delete is ArmResourceDeleteSync<ResiliencyAgentConversationResource>;

  /** Lists conversations belonging to a resiliency agent. */
  listByResiliencyAgent is ArmResourceListByParent<
    ResiliencyAgentConversationResource,
    Parameters = ResiliencyAgentItemListContinuationParameter
  >;

  /** Lists a conversation's items in chronological order. */
  @list
  listItems is ArmResourceActionSync<
    ResiliencyAgentConversationResource,
    void,
    ArmResponse<ResiliencyAgentConversationItemListResult>,
    Parameters = ResiliencyAgentItemListContinuationParameter
  >;
}
