import "../common/service.tsp";
import "../openai/responses/models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Azure.AI.Projects;

// Shared types

@doc("The name of a memory store. The name must start and end with an alphanumeric character and may contain only alphanumeric characters and hyphens.")
@minLength(1)
@maxLength(63)
@pattern("^[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?$")
scalar MemoryStoreName extends string;

@doc("A case-sensitive identifier that groups memories within a memory store.")
@minLength(1)
@maxLength(256)
@pattern("^(?!\\.{1,2}$)[A-Za-z0-9._:@-]+$")
scalar MemoryScope extends string;

alias MemoryStoreScopeParameters = {
  @doc("The name of the memory store.")
  @path
  name: MemoryStoreName;

  @doc("""
    The scope within the memory store. When omitted, the scope is the authenticated caller's Microsoft Entra object ID.
    Requests authenticated with an API key must supply it. Send the same value when polling an ingestion.
    """)
  @header("x-ms-memory-scope")
  scope?: MemoryScope;
};

alias MemoryOperationIdHeader = {
  @doc("""
    A client-generated unique operation ID for recognizing retries of the same request.
    If omitted, the service generates an ID.
    """)
  @header("Operation-Id")
  operation_id?: Azure.Core.uuid;
};

alias MemoryItemCreateOperationIdHeader = {
  @doc("""
    A client-generated unique ID that identifies this request across retries. A retry with the same ID
    returns the item the first attempt created, for as long as that item exists; reusing the ID with
    different content or kind returns 409 Conflict. If omitted, a retry creates another item.
    """)
  @header("Operation-Id")
  operation_id?: Azure.Core.uuid;
};

@doc("Usage statistics of a memory store operation.")
model MemoryTokenUsage {
  @doc("The number of model input tokens. This count includes cached input tokens but excludes embedding tokens.")
  @minValue(0)
  input_tokens: int64;

  @doc("The number of cached model input tokens, included in the total model input token count.")
  @minValue(0)
  cached_input_tokens: int64;

  @doc("The number of model output tokens.")
  @minValue(0)
  output_tokens: int64;

  @doc("The number of embedding tokens, excluded from the model input token count.")
  @minValue(0)
  embedding_tokens: int64;
}

// Memory stores

@doc("A memory store that can store and retrieve user memories.")
model MemoryStore {
  @doc("The unique identifier of the memory store.")
  id: string;

  @doc("The time when the memory store was created.")
  created_at: FoundryTimestamp;

  @doc("The time when the memory store was last updated.")
  updated_at: FoundryTimestamp;

  @doc("The name of the memory store.")
  name: MemoryStoreName;

  @doc("A human-readable description of the memory store.")
  @maxLength(512)
  description?: string;

  @doc("Metadata associated with the memory store. Supports up to 16 entries, with keys up to 64 characters and values up to 512 characters.")
  metadata?: Record<string>;

  @doc("The chat model deployment used for memory processing, specified as `deployment` or `connection/deployment`.")
  chat_model: string;

  @doc("The embedding model deployment used for memory processing, specified as `deployment` or `connection/deployment`.")
  embedding_model: string;

  @doc("The name of the project connection to Azure AI Search. If omitted, the service manages the backing search index.")
  search_connection_name?: string;

  @doc("Memory store options.")
  options?: MemoryStoreOptions;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for API contract consistency"
@doc("Memory store options.")
model MemoryStoreOptions {
  @doc("Whether to enable user profile extraction and storage. Defaults to `true`.")
  profile_enabled?: boolean = true;

  @doc("Specific categories or types of user profile information to extract and store.")
  @maxLength(4096)
  profile_details?: string;

  @doc("Whether to enable chat summary extraction and storage. Defaults to `true`.")
  summary_enabled?: boolean = true;

  @doc("Whether to enable procedural memory extraction and storage. Defaults to `true`.")
  procedure_enabled?: boolean = true;

  @doc("The default time-to-live for memories in seconds. A value of `0` indicates that memories do not expire. If omitted, the service chooses a default. The service can reject `0` or values above a maximum for some memory stores, such as those without a Search connection.")
  @encode(DurationKnownEncoding.seconds, int32)
  @minValue(duration.fromISO("PT0S"))
  default_ttl_seconds?: duration;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for API contract consistency"
@doc("Mutable memory store options. Omitted properties remain unchanged.")
model MemoryStoreUpdateOptions {
  @doc("Whether to enable user profile extraction and storage.")
  profile_enabled?: boolean;

  @doc("Specific categories or types of user profile information to extract and store. An empty string clears the current value.")
  @maxLength(4096)
  profile_details?: string;

  @doc("Whether to enable chat summary extraction and storage.")
  summary_enabled?: boolean;

  @doc("Whether to enable procedural memory extraction and storage.")
  procedure_enabled?: boolean;

  @doc("The default time-to-live for memories in seconds. A value of `0` indicates that memories do not expire. The service can reject `0` or values above a maximum for some memory stores, such as those without a Search connection.")
  @encode(DurationKnownEncoding.seconds, int32)
  @minValue(duration.fromISO("PT0S"))
  default_ttl_seconds?: duration;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for API contract consistency"
@doc("The request body for creating a memory store.")
model CreateMemoryStoreRequest {
  @doc("The name of the memory store.")
  name: MemoryStoreName;

  @doc("A human-readable description of the memory store.")
  @maxLength(512)
  description?: string;

  @doc("Metadata associated with the memory store. Supports up to 16 entries, with keys up to 64 characters and values up to 512 characters.")
  metadata?: Record<string>;

  @doc("The chat model deployment used for memory processing, specified as `deployment` or `connection/deployment`.")
  chat_model: string;

  @doc("The embedding model deployment used for memory processing, specified as `deployment` or `connection/deployment`.")
  embedding_model: string;

  @doc("The name of the project connection to Azure AI Search. If omitted, the service manages the backing search index.")
  search_connection_name?: string;

  @doc("Memory store options.")
  options?: MemoryStoreOptions;
}

alias CreateMemoryStoreParameters = {
  @body
  body: CreateMemoryStoreRequest;
};

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for API contract consistency"
@doc("Memory store configuration changes. Omitted properties remain unchanged.")
model UpdateMemoryStoreRequest {
  @doc("A human-readable description of the memory store.")
  @maxLength(512)
  description?: string;

  @doc("Metadata associated with the memory store. Supports up to 16 entries, with keys up to 64 characters and values up to 512 characters. An empty object clears existing metadata.")
  metadata?: Record<string>;

  @doc("The chat model deployment used for memory processing, specified as `deployment` or `connection/deployment`.")
  chat_model?: string;

  @doc("The replacement embedding model deployment, specified as `deployment` or `connection/deployment`. It must use the same underlying embedding model and dimensions as the current deployment.")
  embedding_model?: string;

  @doc("Memory store option changes.")
  options?: MemoryStoreUpdateOptions;
}

alias UpdateMemoryStoreParameters = {
  @doc("The name of the memory store to update.")
  @path
  name: MemoryStoreName;

  @body
  body: UpdateMemoryStoreRequest;
};

alias GetMemoryStoreParameters = {
  @doc("The name of the memory store to retrieve.")
  @path
  name: MemoryStoreName;
};

alias ListMemoryStoresParameters = {
  ...CommonPageQueryParameters;
};

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for API contract consistency"
model DeleteMemoryStoreResponse {
  @doc("The name of the memory store.")
  name: MemoryStoreName;

  @doc("Whether the memory store was successfully deleted.")
  deleted: boolean;
}

alias DeleteMemoryStoreParameters = {
  @doc("The name of the memory store to delete.")
  @path
  name: MemoryStoreName;
};

// Scopes

@doc("A scope in a memory store.")
model MemoryStoreScope {
  @doc("The scope value.")
  scope: MemoryScope;
}

alias ListScopesParameters = {
  @doc("The name of the memory store.")
  @path
  name: MemoryStoreName;

  @doc("The maximum number of scopes to return.")
  @minValue(1)
  @maxValue(10000)
  @query
  limit?: int32 = 1000;

  @doc("The sort order of the returned scopes.")
  @query
  order?: PageOrder;

  ...PageAfterQueryParameter;
  ...PageBeforeQueryParameter;
};

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for API contract consistency"
@doc("Response for deleting a scope.")
model DeleteMemoryStoreScopeResponse {
  @doc("The deleted scope.")
  scope: MemoryScope;

  @doc("Whether the deletion operation was successful.")
  deleted: boolean;
}

alias MemoryStoreDeleteScopeParameters = {
  ...MemoryStoreScopeParameters;
};

// Memory items

@doc("Memory item kind.")
union MemoryItemKind {
  string,

  @doc("User profile information extracted from conversations.")
  profile: "profile",

  @doc("Summary of chat conversations.")
  summary: "summary",

  @doc("Routine procedures extracted from conversations.")
  procedure: "procedure",
}

@doc("A memory item stored in a memory store.")
model MemoryItem {
  @doc("The unique ID of the memory item.")
  memory_id: string;

  @doc("The time when the memory item was last updated.")
  updated_at: FoundryTimestamp;

  @doc("The scope that contains the memory item.")
  scope: MemoryScope;

  @doc("The memory content.")
  content: string;

  @doc("The kind of the memory item.")
  kind: MemoryItemKind;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for API contract consistency"
@doc("The request body for creating a memory item.")
model CreateMemoryItemRequest {
  @doc("The memory content.")
  content: string;

  @doc("The kind of the memory item.")
  kind: MemoryItemKind;
}

alias CreateMemoryItemParameters = {
  ...MemoryStoreScopeParameters;
  ...MemoryItemCreateOperationIdHeader;

  @body
  body: CreateMemoryItemRequest;
};

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for API contract consistency"
@doc("The request body for updating a memory item.")
model UpdateMemoryItemRequest {
  @doc("The updated memory content.")
  content: string;
}

alias UpdateMemoryItemParameters = {
  ...MemoryStoreScopeParameters;

  @doc("The ID of the memory item to update.")
  @path
  memory_id: string;

  @body
  body: UpdateMemoryItemRequest;
};

alias GetMemoryItemParameters = {
  ...MemoryStoreScopeParameters;

  @doc("The ID of the memory item to retrieve.")
  @path
  memory_id: string;
};

alias ListMemoryItemsParameters = {
  ...MemoryStoreScopeParameters;

  @doc("The kind of the memory item.")
  @query
  kind?: MemoryItemKind;

  ...CommonPageQueryParameters;
};

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for API contract consistency"
@doc("Response for deleting a memory item from a memory store.")
model DeleteMemoryItemResponse {
  @doc("The unique ID of the deleted memory item.")
  memory_id: string;

  @doc("Whether the memory item was successfully deleted.")
  deleted: boolean;
}

alias DeleteMemoryItemParameters = {
  ...MemoryStoreScopeParameters;

  @doc("The ID of the memory item to delete.")
  @path
  memory_id: string;
};

// Search

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for API contract consistency"
@doc("Memory search options.")
model MemorySearchOptions {
  @doc("Maximum number of memory items to return.")
  @minValue(1)
  max_memories?: int32;
}

@doc("A memory item and its relevance to a search.")
model MemorySearchMatch {
  @doc("Retrieved memory item.")
  memory_item: MemoryItem;

  @doc("A normalized relevance score from 0 to 1, where a higher value indicates greater relevance.")
  @minValue(0.0)
  @maxValue(1.0)
  score: float32;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for API contract consistency"
@doc("Memory search response.")
model MemoryStoreSearchResponse {
  @doc("The unique ID of the search operation.")
  operation_id: string;

  @doc("Related memory items found during the search operation.")
  memories: MemorySearchMatch[];

  @doc("Usage statistics associated with the memory search operation.")
  usage: MemoryTokenUsage;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for API contract consistency"
@doc("The request body for searching a memory store.")
model MemoryStoreSearchRequest {
  @doc("""
    Conversation input used to find relevant memories. Accepts a string as a user message or
    an array of Responses API input items. If omitted or empty and `previous_operation_id` is also
    omitted, returns user profile memories.
    """)
  input?: OpenAI.InputParam;

  @doc("""
    The ID of the latest search or ingestion in this operation chain. The operation must belong
    to the same memory store and scope. Omit to start a new chain.
    """)
  previous_operation_id?: string;

  @doc("Memory search options.")
  options?: MemorySearchOptions;
}

alias SearchMemoryStoreParameters = {
  ...MemoryStoreScopeParameters;
  ...MemoryOperationIdHeader;

  @body
  body: MemoryStoreSearchRequest;
};

// Ingestion

@doc("Status of a memory store ingestion.")
union MemoryStoreIngestionStatus {
  string,
  queued: "queued",
  in_progress: "in_progress",

  @Azure.Core.lroSucceeded
  succeeded: "succeeded",

  @Azure.Core.lroFailed
  failed: "failed",

  superseded: "superseded",
}

@doc("Provides the status of a memory store ingestion.")
model MemoryStoreIngestion {
  @doc("The unique ID of the ingestion operation.")
  operation_id: string;

  @doc("The status of the memory store ingestion.")
  @Azure.Core.lroStatus
  status: MemoryStoreIngestionStatus;

  @doc("The ID of the ingestion that superseded this ingestion when status is \"superseded\".")
  superseded_by?: string;

  @doc("The ingestion result when status is \"succeeded\".")
  @Azure.Core.lroResult
  result?: MemoryStoreIngestionResult;

  @doc("Error object that describes the error when status is \"failed\".")
  @Azure.Core.lroErrorResult
  error?: ApiError;
}

@doc("The result of a successful memory store ingestion.")
model MemoryStoreIngestionResult {
  @doc("A list of individual memory operations performed during ingestion.")
  memory_operations: MemoryOperation[];

  @doc("Usage statistics associated with the ingestion.")
  usage: MemoryTokenUsage;

  @doc("Conditions that did not fail the ingestion but affected what was learned. Omitted when there are none.")
  warnings?: MemoryStoreIngestionWarning[];
}

@doc("The code of a memory store ingestion warning.")
union MemoryStoreIngestionWarningCode {
  string,

  @doc("The chat model deployment's content filter or safety policy blocked some content, so it was not learned.")
  content_filtered: "content_filtered",
}

@doc("A condition that did not fail a memory store ingestion but affected what was learned.")
model MemoryStoreIngestionWarning {
  @doc("The warning code.")
  code: MemoryStoreIngestionWarningCode;

  @doc("A human-readable description of the warning.")
  message: string;
}

@doc("The type of operation performed on a memory item.")
union MemoryOperationKind {
  string,

  @doc("Create a new memory item.")
  create: "create",

  @doc("Update an existing memory item.")
  update: "update",

  @doc("Delete an existing memory item.")
  delete: "delete",
}

@doc("Represents a single memory operation (create, update, or delete) performed on a memory item.")
model MemoryOperation {
  @doc("The type of operation performed on the memory item.")
  kind: MemoryOperationKind;

  @doc("A snapshot of the memory item after creation or update, or before deletion.")
  memory_item: MemoryItem;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for API contract consistency"
@doc("The request body for starting memory-store ingestion.")
model MemoryStoreIngestionRequest {
  @doc("""
    New conversation input used to derive memories, as a user message string or Responses API
    input-item array. Required unless `previous_operation_id` is supplied.
    """)
  input?: OpenAI.InputParam;

  @doc("""
    The ID of the latest search or ingestion in the same memory store and scope.
    Reuses its conversation input, appending any new `input`.
    """)
  previous_operation_id?: string;

  @doc("""
    The requested delay before ingestion starts, in seconds. Defaults to 300 (5 minutes).
    The service may shorten this delay. Set to zero to request no delay.
    """)
  @encode(DurationKnownEncoding.seconds, int32)
  @minValue(duration.fromISO("PT0S"))
  ingestion_delay_seconds?: duration = duration.fromISO("PT5M");
}

alias IngestMemoryStoreParameters = {
  ...MemoryStoreScopeParameters;
  ...MemoryOperationIdHeader;

  @body
  body: MemoryStoreIngestionRequest;
};

alias GetMemoryStoreIngestionParameters = {
  ...MemoryStoreScopeParameters;

  @doc("The operation ID of the ingestion.")
  @path
  operation_id: string;
};
