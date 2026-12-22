import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-resource-manager";

import "./ResiliencyAgentResource.tsp";

using Azure.ResourceManager;
using TypeSpec.Rest;
using TypeSpec.Versioning;

namespace Microsoft.AzureResilienceManagement;

/** A conversation belonging to a resiliency agent. */
@added(Versions.v2027_01_01_preview)
@parentResource(ResiliencyAgent)
model ResiliencyAgentConversationResource
  is ProxyResource<ResiliencyAgentConversationProperties> {
  ...ResourceNameParameter<
    ResiliencyAgentConversationResource,
    KeyName = "conversationId",
    SegmentName = "conversations",
    NamePattern = "^(?![.-])[A-Za-z0-9_.-]{1,128}$"
  >;
}

/** Properties of a resiliency agent conversation. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentConversationProperties {
  ...DefaultProvisioningStateProperty;
  ...ResiliencyAgentConversationUpdateProperties;

  /** The service-assigned identifier of the conversation. */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-repeated-path-info" "The Agent base type requires this service-assigned read-only identifier in the response even though it also appears in the resource path."
  @visibility(Lifecycle.Read)
  conversationId: string;

  /** The time this conversation was created, in Unix seconds (UTC). */
  @visibility(Lifecycle.Read)
  createdAt: int64;

  /** Seed items accepted on create or replace and omitted from resource reads. */
  @visibility(Lifecycle.Create, Lifecycle.Update)
  @maxItems(20)
  @identifiers(#["id"])
  items?: ResiliencyAgentConversationItem[];
}

/** Body of a request to update a resiliency agent conversation. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentConversationUpdate {
  /** The conversation properties to update. */
  properties?: ResiliencyAgentConversationUpdateProperties;
}

/** Client-managed properties that can be changed on an existing conversation. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentConversationUpdateProperties {
  /** User-defined key-value metadata. In an update, omission leaves the metadata unchanged. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Metadata keys are supplied by callers and are not known to the service schema."
  metadata?: Record<string>;
}

/** A conversation item whose type-specific properties remain extensible. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentConversationItem {
  /** The item type discriminator used by the runtime. */
  type: string;

  /** The service-assigned item identifier. */
  @visibility(Lifecycle.Read)
  id?: string;

  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Conversation item properties remain intentionally dynamic during preview so the service can evolve OpenAI-aligned item shapes. The common type discriminator and service-assigned id remain modeled."
  #suppress "@azure-tools/typespec-azure-core/no-unknown" "Conversation item properties remain intentionally dynamic during preview so the service can evolve OpenAI-aligned item shapes. The common type discriminator and service-assigned id remain modeled."
  ...Record<unknown>;
}
