import "@azure-tools/typespec-azure-core";
import "@typespec/http";
import "@typespec/versioning";
import "./models.tsp";

using Azure.Core;
using Azure.Core.Traits;
using TypeSpec.Http;
using TypeSpec.Versioning;

namespace Playwright;

// Operations ////////////////////

alias ServiceTraits = NoRepeatableRequests &
  NoConditionalRequests &
  SupportsClientRequestId &
  RequestHeadersTrait<{
    #suppress "@azure-tools/typespec-azure-core/casing-style" "The names of Property types must use camelCase."
    @header
    @doc("Optional header to specify additional client information when the standard 'User-Agent' header cannot be explicitly set, such as when using Playwright Client. The value should follow the standard 'User-Agent' header format.")
    `x-ms-useragent`?: string;
  }>;

alias Operations = Azure.Core.ResourceOperations<ServiceTraits>;

@doc("Query parameters for filtering and paging a list.")
model FilterSkipListParameters {
  @added(Versions.v2027_01_01_preview)
  @query
  @doc("An OData filter expression applied to the list items.")
  filter?: string;

  ...SkipListParameters;
}

@doc("Query parameters for paging a list.")
model SkipListParameters {
  @added(Versions.v2027_01_01_preview)
  @query
  @doc("The number of items to skip.")
  skip?: int32;
}

@doc("Query parameters for filtering, ordering and paging a list.")
model FilterOrderByListParameters {
  ...FilterSkipListParameters;

  @added(Versions.v2027_01_01_preview)
  @query
  @doc("The maximum number of items to return across all pages.")
  top?: int32;

  @added(Versions.v2027_01_01_preview)
  @query
  @doc("Comma-separated fields to order by, each optionally followed by asc or desc.")
  orderby?: string;

  @added(Versions.v2027_01_01_preview)
  @query
  @pageSize
  @doc("The maximum number of items per page.")
  maxpagesize?: int32;
}

alias GetBrowsersParams = {
  @path
  @maxLength(36)
  @minLength(3)
  @pattern("[A-Za-z0-9]+(-[A-Za-z0-9]+)+")
  @doc("The workspace ID in GUID format.")
  workspaceId: string;

  @query
  @doc("The operating system for remote script execution.")
  os: OS;

  @query
  @maxLength(36)
  @minLength(3)
  @pattern("[A-Za-z0-9]+(-[A-Za-z0-9]+)+")
  @doc("The run ID in GUID format.")
  runId?: string;
};

alias GetBrowsersResponse = {
  @statusCode
  _: 302;

  @header
  @doc("The redirect target URL for executing Playwright scripts on remote browsers.")
  location: string;
};

interface Workspaces {
  // Workspaces Operations

  @added(Versions.v2026_01_01_preview)
  @doc("Get details of the Azure resource mapped to a workspace for the given workspace id. Authorization required is Bearer JWT Access token provided by EntraID.")
  get is Operations.ResourceRead<Workspace>;

  #suppress "@azure-tools/typespec-azure-core/no-rpc-path-params" "Operations defined using RpcOperation should not have path parameters. Consider using ResourceAction or ResourceCollectionAction instead."
  @doc("Gets remote browsers for the specified workspace ID and redirects the client to execute Playwright scripts. Requires Bearer JWT access token provided by Entra ID or Playwright Service.")
  @route("/playwrightworkspaces/{workspaceId}/browsers")
  getBrowsers is RpcOperation<
    GetBrowsersParams,
    GetBrowsersResponse,
    ServiceTraits
  >;
}

interface BrowserSessions {
  // BrowserSession Operations
  @added(Versions.v2026_04_01_preview)
  @doc("Get a browser session for the specified session and workspace ID. Requires Bearer JWT access token provided by Entra ID.")
  get is Operations.ResourceRead<BrowserSession>;

  @added(Versions.v2026_04_01_preview)
  @doc("Lists browser sessions for the specified workspace ID. Supports OData query parameters such as $filter and $top. Default page size is 10. Use nextLink in response to fetch additional results. Requires Bearer JWT access token provided by Entra ID.")
  list is Operations.ResourceList<
    BrowserSession,
    ListQueryParametersTrait<FilterSkipListParameters>
  >;

  @added(Versions.v2026_06_01_preview)
  @doc("Creates or updates a browser session for the specified session and workspace ID. The sourceId and sourceType are supplied through request headers. Requires Bearer JWT access token provided by Entra ID.")
  createOrUpdate is Operations.ResourceCreateOrUpdate<PatchRequestBrowserSession>;
}
