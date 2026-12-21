import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-resource-manager";

import "./ResiliencyAgentConversation.tsp";

using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.Versioning;

namespace Microsoft.AzureResilienceManagement;

/** A continuation parameter used by the item-list actions. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentItemListContinuationParameter {
  /** The opaque continuation token from a previous page. */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "The listItems operations use POST without a request body. Keep '$skipToken' as a query parameter so clients can request subsequent pages."
  @query("$skipToken")
  skipToken?: string;
}

/** A paged result of conversation items. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentConversationItemListResult {
  /** The conversation items on this page. */
  @pageItems
  @identifiers(#["id"])
  value: ResiliencyAgentConversationItem[];

  /** The link to the next page of items. */
  @nextLink
  nextLink?: url;
}
