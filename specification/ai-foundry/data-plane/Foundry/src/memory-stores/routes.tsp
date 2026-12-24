import "../common/models.tsp";
import "../common/servicepatterns.tsp";
import "./models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Azure.Core;

namespace Azure.AI.Projects;

@tag("Memory Stores")
interface MemoryStores {
  /** Creates a memory store. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "C# and Java name this method MemoryStores.createMemoryStore, including the resource noun as other Foundry C# and Java clients do; Python and JS use the short name."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("Create a memory store")
  @operationId("createMemoryStore")
  @post
  @route("/memory_stores")
  createMemoryStore is FoundryDataPlaneOperation<
    CreateMemoryStoreParameters,
    MemoryStore
  >;

  /** Updates a memory store. Omitted properties remain unchanged. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "C# and Java name this method MemoryStores.updateMemoryStore, including the resource noun as other Foundry C# and Java clients do; Python and JS use the short name."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("Update a memory store")
  @operationId("updateMemoryStore")
  @post
  @route("/memory_stores/{name}")
  updateMemoryStore is FoundryDataPlaneOperation<
    UpdateMemoryStoreParameters,
    MemoryStore
  >;

  /** Retrieves a memory store and its configuration. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "C# and Java name this method MemoryStores.getMemoryStore, including the resource noun as other Foundry C# and Java clients do; Python and JS use the short name."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("Get a memory store")
  @operationId("getMemoryStore")
  @get
  @route("/memory_stores/{name}")
  getMemoryStore is FoundryDataPlaneOperation<
    GetMemoryStoreParameters,
    MemoryStore
  >;

  /** Returns the memory stores available to the caller. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "C# and Java name this method MemoryStores.listMemoryStores, including the resource noun as other Foundry C# and Java clients do; Python and JS use the short name."
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Uses the shared Foundry AgentsPagedResult list envelope, like other Foundry list operations."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("List memory stores")
  @operationId("listMemoryStores")
  @get
  @list
  @route("/memory_stores")
  listMemoryStores is FoundryDataPlaneOperation<
    ListMemoryStoresParameters,
    AgentsPagedResult<MemoryStore>
  >;

  /** Deletes the specified memory store and all its memories. Succeeds if the memory store does not exist. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "C# and Java name this method MemoryStores.deleteMemoryStore, including the resource noun as other Foundry C# and Java clients do; Python and JS use the short name."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("Delete a memory store")
  @operationId("deleteMemoryStore")
  @delete
  @route("/memory_stores/{name}")
  deleteMemoryStore is FoundryDataPlaneOperation<
    DeleteMemoryStoreParameters,
    NoContentResponse
  >;

  /** Lists scopes in a memory store. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "C# and Java name this method MemoryStores.listMemoryStoreScopes, including the resource noun as other Foundry C# and Java clients do; Python and JS use the short name."
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Uses the shared Foundry AgentsPagedResult list envelope, like other Foundry list operations."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("List scopes")
  @operationId("listScopes")
  @get
  @list
  @route("/memory_stores/{name}/scopes")
  listScopes is FoundryDataPlaneOperation<
    ListScopesParameters,
    AgentsPagedResult<MemoryStoreScope>
  >;

  /** Deletes a scope and its memories, invalidating its operation chains. Succeeds if the scope does not exist; returns 404 if the memory store does not exist. */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("Delete a scope")
  @operationId("deleteMemoryStoreScope")
  @post
  @route("/memory_stores/{name}:delete_scope")
  deleteScope is FoundryDataPlaneOperation<
    MemoryStoreDeleteScopeParameters,
    NoContentResponse
  >;

  /** Creates a memory item in a scope. Creates the scope if it does not exist. */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("Create a memory item")
  @operationId("createMemoryItem")
  @post
  @route("/memory_stores/{name}/items")
  createMemoryItem is FoundryDataPlaneOperation<
    CreateMemoryItemParameters,
    MemoryItem
  >;

  /** Updates the specified memory item in a scope. */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("Update a memory item")
  @operationId("updateMemoryItem")
  @post
  @route("/memory_stores/{name}/items/{memory_id}")
  updateMemoryItem is FoundryDataPlaneOperation<
    UpdateMemoryItemParameters,
    MemoryItem
  >;

  /** Retrieves the specified memory item from a scope. */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("Get a memory item")
  @operationId("getMemoryItem")
  @get
  @route("/memory_stores/{name}/items/{memory_id}")
  getMemoryItem is FoundryDataPlaneOperation<
    GetMemoryItemParameters,
    MemoryItem
  >;

  /** Returns memory items in the specified scope. Returns an empty list if the scope does not exist. */
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Uses the shared Foundry AgentsPagedResult list envelope, like other Foundry list operations."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("List memory items")
  @operationId("listMemoryItems")
  @get
  @list
  @route("/memory_stores/{name}/items")
  listMemoryItems is FoundryDataPlaneOperation<
    ListMemoryItemsParameters,
    AgentsPagedResult<MemoryItem>
  >;

  /** Deletes the specified memory item from a scope. Succeeds if the item or scope does not exist; returns 404 if the memory store does not exist. */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("Delete a memory item")
  @operationId("deleteMemoryItem")
  @delete
  @route("/memory_stores/{name}/items/{memory_id}")
  deleteMemoryItem is FoundryDataPlaneOperation<
    DeleteMemoryItemParameters,
    NoContentResponse
  >;

  /** Searches a scope for memories relevant to the conversation input. Creates the scope if it does not exist. */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("Search memories")
  @operationId("searchMemories")
  @post
  @route("/memory_stores/{name}:search")
  search is FoundryDataPlaneOperation<
    SearchMemoryStoreParameters,
    MemoryStoreSearchResponse
  >;

  /** Starts asynchronous ingestion to derive and store memories from conversation input. Creates the scope if it does not exist. */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("Ingest memories")
  @operationId("startMemoryStoreIngestion")
  @post
  @route("/memory_stores/{name}/ingestions")
  @pollingOperation(MemoryStores.getIngestion)
  ingest is FoundryDataPlaneOperation<
    IngestMemoryStoreParameters,
    Foundations.AcceptedResponse &
      MemoryStoreIngestion &
      Foundations.LongRunningStatusLocation<MemoryStoreIngestionResult>
  >;

  /** Retrieves the status and result of a memory store ingestion. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "C# and Java name this method MemoryStores.getMemoryStoreIngestion, including the resource noun as other Foundry C# and Java clients do; Python and JS use the short name."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("Get a memory store ingestion")
  @operationId("getMemoryStoreIngestion")
  @get
  @route("/memory_stores/{name}/ingestions/{operation_id}")
  getIngestion is FoundryDataPlaneOperation<
    GetMemoryStoreIngestionParameters,
    MemoryStoreIngestion
  >;
}
