import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-resource-manager";

import "./models/agents/ResiliencyAgentConversationFile.tsp";

using Azure.ResourceManager;
using Azure.ResourceManager.CommonTypes;
using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;

namespace Microsoft.AzureResilienceManagement;

/** The entity tag returned when reading or writing a conversation file. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentConversationFileEtagHeader {
  /** The current opaque entity tag. */
  @header("ETag")
  eTag: string;
}

/** The content of a file in a resiliency agent conversation. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentConversationFileContentResult {
  /** UTF-8 text or base64-encoded binary content, depending on the MIME type. */
  content: string;

  /** The MIME type of the returned content. */
  mimeType?: string;
}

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
