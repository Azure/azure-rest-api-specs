import "@typespec/versioning";
import "@azure-tools/typespec-azure-resource-manager";

import "./models/agents/ResiliencyAgentConversation.tsp";
import "./models/agents/ResiliencyAgentItems.tsp";

using Azure.ResourceManager;
using TypeSpec.Versioning;

namespace Microsoft.AzureResilienceManagement;

@armResourceOperations
@added(Versions.v2027_01_01_preview)
interface ResiliencyAgentConversations {
  /** Gets a conversation without its items. */
  get is ArmResourceRead<ResiliencyAgentConversationResource>;

  /** Creates or replaces a conversation. */
  createOrUpdate is ArmResourceCreateOrReplaceSync<ResiliencyAgentConversationResource>;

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
