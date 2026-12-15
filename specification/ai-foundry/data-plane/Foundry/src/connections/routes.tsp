import "./models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Azure.Core.Traits;

namespace Azure.AI.Projects;

alias ConnectionOperations = FoundryAzureOperations<{}>;

@tag("Connections")
interface Connections {
  /** Retrieves the specified connection and its configuration details without including credential values. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Connections.getConnection; renaming it would change the client API."
  @summary("Get a connection")
  get is ConnectionOperations.ResourceRead<Connection>;

  /** Retrieves the specified connection together with its credential values. */
  #suppress "@azure-tools/typespec-foundry-core/route-casing" "Back compat: Existing route; changing the path would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Connections.getConnectionWithCredentials; renaming it would change the client API."
  @summary("Get a connection with credentials")
  @TypeSpec.Http.post
  @Rest.actionSeparator("/")
  @Rest.action("getConnectionWithCredentials")
  getWithCredentials is ConnectionOperations.ResourceAction<
    Connection,
    {},
    Connection
  >;

  /** Returns the connections available in the current project, optionally filtered by type or default status. */
  #suppress "@azure-tools/typespec-foundry-core/standard-pagination" "Back compat: Existing list operation; changing its paging parameters or response would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Connections.listConnections; renaming it would change the client API."
  @summary("List connections")
  list is ConnectionOperations.ResourceList<
    Connection,
    ListQueryParametersTrait<{
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @doc("Lists connections of this specific type")
      @query("connectionType")
      connectionType?: ConnectionType;

      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @doc("Lists connections that are default connections")
      @query("defaultConnection")
      defaultConnection?: boolean;
    }>
  >;
}
