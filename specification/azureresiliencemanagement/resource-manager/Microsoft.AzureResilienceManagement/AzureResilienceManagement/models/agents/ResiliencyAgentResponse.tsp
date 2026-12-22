import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-resource-manager";

import "./ResiliencyAgentResource.tsp";

using Azure.ResourceManager;
using TypeSpec.Rest;
using TypeSpec.Versioning;

namespace Microsoft.AzureResilienceManagement;

/** A single response execution by a resiliency agent. */
@added(Versions.v2027_01_01_preview)
@parentResource(ResiliencyAgent)
model ResiliencyAgentResponseResource
  is ProxyResource<ResiliencyAgentResponseProperties> {
  ...ResourceNameParameter<
    ResiliencyAgentResponseResource,
    KeyName = "responseId",
    SegmentName = "responses",
    NamePattern = "^(?![.-])[A-Za-z0-9_.-]{1,128}$"
  >;
}

/** Writable content for creating or replacing a resiliency agent response. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentResponseCreateOrUpdateContent {
  /** The writable properties of the response. */
  properties?: CreateOrUpdate<ResiliencyAgentResponseProperties>;
}

/** Inputs and service-reported results for one response execution. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentResponseProperties {
  ...DefaultProvisioningStateProperty;
  ...ResiliencyAgentResponseUpdateProperties;

  /** The service-assigned identifier of the response. */
  @visibility(Lifecycle.Read)
  responseId: string;

  /** The time this response was created, in Unix seconds (UTC). */
  @visibility(Lifecycle.Read)
  createdAt: int64;

  /** The time this response reached a terminal state, in Unix seconds (UTC). Omitted while the response is active. */
  @visibility(Lifecycle.Read)
  completedAt?: int64;

  /** The current state of the response execution. */
  @visibility(Lifecycle.Read)
  status: ResiliencyAgentResponseStatus;

  /** The model identifier reported by the service for this execution. */
  @visibility(Lifecycle.Read)
  `model`?: string;

  /** The conversation associated with this execution, if any. */
  conversation?: ResiliencyAgentConversationReference;

  /** Text or an array of up to 20 conversation items to process. */
  #suppress "@azure-tools/typespec-azure-core/no-unknown" "The Copilot-compatible input accepts either text or conversation items; OpenAPI v2 cannot express the string-or-array union."
  @visibility(Lifecycle.Create, Lifecycle.Update)
  input: unknown;

  /** Token counts reported after the execution reaches a terminal state. */
  @visibility(Lifecycle.Read)
  usage?: ResiliencyAgentResponseUsage;

  /** Error information reported for a failed execution. */
  @visibility(Lifecycle.Read)
  error?: ResiliencyAgentResponseError;

  /** The reason an execution ended without completing. */
  @visibility(Lifecycle.Read)
  @encodedName("application/json", "incomplete_details")
  incompleteDetails?: ResiliencyAgentResponseIncompleteDetails;
}

/** Body of a request to update a resiliency agent response. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentResponseUpdate {
  /** The response properties to update. */
  properties?: ResiliencyAgentResponseUpdateProperties;
}

/** Client-managed properties that can be changed without rerunning the response. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentResponseUpdateProperties {
  /** User-defined key-value metadata. In an update, omission leaves the metadata unchanged. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Metadata keys are supplied by callers and are not known to the service schema."
  metadata?: Record<string>;
}

/** A conversation associated with a resiliency agent response. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentConversationReference {
  /** The conversation's leaf identifier, not its full Azure resource ID. */
  id: string;
}

/** Execution states reported by a resiliency agent response. */
@added(Versions.v2027_01_01_preview)
union ResiliencyAgentResponseStatus {
  string,

  /** The execution is waiting to start. */
  Queued: "queued",

  /** The execution is running. */
  InProgress: "in_progress",

  /** The execution finished successfully. */
  Completed: "completed",

  /** The execution ended with an error. */
  Failed: "failed",

  /** The execution ended without producing a complete response. */
  Incomplete: "incomplete",

  /** The execution was cancelled. */
  Cancelled: "cancelled",
}

/** Token counts for a resiliency agent response. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentResponseUsage {
  /** The number of input tokens processed. */
  @encodedName("application/json", "input_tokens")
  inputTokens: int32;

  /** A breakdown of the tokens used for input. */
  @encodedName("application/json", "input_tokens_details")
  inputTokensDetails?: ResiliencyAgentResponseInputTokenDetails;

  /** The number of output tokens generated. */
  @encodedName("application/json", "output_tokens")
  outputTokens: int32;

  /** A breakdown of the tokens used for output. */
  @encodedName("application/json", "output_tokens_details")
  outputTokensDetails?: ResiliencyAgentResponseOutputTokenDetails;

  /** The combined number of input and output tokens. */
  @encodedName("application/json", "total_tokens")
  totalTokens: int32;
}

/** Token breakdown for response input. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentResponseInputTokenDetails {
  /** How many input tokens were retrieved from cache. */
  @encodedName("application/json", "cached_tokens")
  cachedTokens: int32;
}

/** Token breakdown for response output. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentResponseOutputTokenDetails {
  /** How many tokens were used for reasoning. */
  @encodedName("application/json", "reasoning_tokens")
  reasoningTokens: int32;
}

/** Details reported when a resiliency agent response fails. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentResponseError {
  /** A machine-readable code for the failure. */
  code: string;

  /** A human-readable explanation of the failure. */
  message: string;

  /** The request property associated with the failure, if any. */
  target?: string;
}

/** Details reported when a resiliency agent response ends incomplete. */
@added(Versions.v2027_01_01_preview)
model ResiliencyAgentResponseIncompleteDetails {
  /** The reason the response did not complete. */
  reason: string;
}
