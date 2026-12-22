import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-resource-manager";

import "./models/agents/ResiliencyAgentConversationFile.tsp";

using Azure.ResourceManager;
using Azure.ResourceManager.CommonTypes;
using TypeSpec.Rest;
using TypeSpec.Versioning;

namespace Microsoft.AzureResilienceManagement;

@armResourceOperations
@added(Versions.v2027_01_01_preview)
interface ResiliencyAgentConversationFiles {
  /** Gets the metadata of a conversation file without its content. */
  get is ArmResourceRead<
    ResiliencyAgentConversationFileResource,
    Response = ArmResponse<ResiliencyAgentConversationFileResource> &
      ResiliencyAgentConversationFileEtagHeader
  >;

  /** Creates or replaces a conversation file. */
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    ResiliencyAgentConversationFileResource,
    Parameters = OptionalProperties<IfMatchHeader>,
    Response =
      | (ArmResourceUpdatedResponse<ResiliencyAgentConversationFileResource> &
          ResiliencyAgentConversationFileEtagHeader)
      | (ArmResourceCreatedSyncResponse<ResiliencyAgentConversationFileResource> &
          ResiliencyAgentConversationFileEtagHeader)
  >;

  /** Deletes a conversation file. */
  delete is ArmResourceDeleteSync<
    ResiliencyAgentConversationFileResource,
    Parameters = OptionalProperties<IfMatchHeader>
  >;

  /** Lists the files belonging to a conversation. */
  listByConversation is ArmResourceListByParent<ResiliencyAgentConversationFileResource>;

  /** Gets the content of a conversation file. */
  @action("content")
  getContent is ArmResourceActionSync<
    ResiliencyAgentConversationFileResource,
    void,
    ArmResponse<ResiliencyAgentConversationFileContentResult>
  >;
}
