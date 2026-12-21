import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-resource-manager";

import "./ResiliencyAgentConversation.tsp";

using Azure.ResourceManager;
using TypeSpec.Rest;
using TypeSpec.Versioning;

namespace Microsoft.AzureResilienceManagement;

/** A file scoped to one resiliency agent conversation. */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "The file contract exposes the standard optional ARM etag envelope property for optimistic concurrency."
@added(Versions.v2027_01_01_preview)
@parentResource(ResiliencyAgentConversationResource)
model ResiliencyAgentConversationFileResource
  is ProxyResource<ResiliencyAgentConversationFileProperties> {
  ...ResourceNameParameter<
    ResiliencyAgentConversationFileResource,
    KeyName = "fileId",
    SegmentName = "files",
    NamePattern = "^(?![.-])[A-Za-z0-9_.-]{1,128}$"
  >;

  /** The current opaque entity tag. */
  @visibility(Lifecycle.Read)
  etag?: string;
}

/** Properties of a resiliency agent conversation file. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentConversationFileProperties {
  ...DefaultProvisioningStateProperty;

  /** The file display name. */
  @maxLength(256)
  filename: string;

  /** The MIME type used to interpret the content. */
  mimeType?: string;

  /** The service-computed content size in bytes. */
  @visibility(Lifecycle.Read)
  sizeBytes?: int64;

  /** Whether the service protects the file content from editing. */
  @visibility(Lifecycle.Read)
  readOnly?: boolean;

  /**
   * File content accepted on create or replace. The service rejects creation if content is
   * omitted; on replacement, omission preserves the existing content. An empty string
   * explicitly sets the file content to zero bytes. Content is omitted from file metadata
   * responses and is retrieved through the content action.
   */
  @visibility(Lifecycle.Create, Lifecycle.Update)
  content?: string;
}
