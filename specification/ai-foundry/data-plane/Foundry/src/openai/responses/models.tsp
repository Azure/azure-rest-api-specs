import "../conversations/models.tsp";
import "../../tools/models.tsp";
import "../../common/models.tsp";

using Azure.Core.Experimental;
using TypeSpec.Http;
using TypeSpec.Versioning;
using TypeSpec.OpenAPI;

namespace Azure.AI.ProjectsInternal {
  using Azure.AI.Projects;

  /** Azure specific fields used in the creation of "Response" object (i.e. "AgentReference") */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  model AzureCreateResponseOptions {
    /** The agent to use for generating the response. */
    agent_reference?: AgentReference;

    /** The structured inputs to the response that can participate in prompt template substitution or tool argument bindings. */
    structured_inputs?: Record<unknown>;

    /**
     * User security context contains several parameters that describe the application itself, and the end user that interacts with the application. These fields assist your security operations teams to investigate and mitigate security incidents by providing a comprehensive approach to protecting your AI applications. [Learn more](https://aka.ms/TP4AI/Documentation/EndUserContext) about protecting AI applications using Microsoft Defender for Cloud.
     */
    user_security_context?: AzureUserSecurityContext;

    /**
     * Per-request configuration for Model Router inference calls.
     * Supported on Model Router endpoints (deployed or instant if supported).
     * Returns a 400 (Bad Request) error when the target is not a Model Router endpoint.
     */
    @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
    routing_config?: RoutingConfiguration;
  }

  /** Azure specific fields returned in a "Response" object */
  model AzureCreateResponseDetails {
    /** The agent used for this response */
    agent_reference: AgentReference | null;

    /** Model selection metadata providing visibility into routing decisions. Present when the request was handled by Model Router. */
    @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
    model_selection_details?: ModelSelectionDetails;
  }

  union _AgentItemType {
    structured_outputs: "structured_outputs",
    oauth_consent_request: "oauth_consent_request",
    memory_search_call: "memory_search_call",
    memory_command_preview_call: "memory_command_preview_call",
    memory_command_preview_call_output: "memory_command_preview_call_output",
    workflow_action: "workflow_action",
    a2a_preview_call: "a2a_preview_call",
    a2a_preview_call_output: "a2a_preview_call_output",
    bing_grounding_call: "bing_grounding_call",
    bing_grounding_call_output: "bing_grounding_call_output",
    sharepoint_grounding_preview_call: "sharepoint_grounding_preview_call",
    sharepoint_grounding_preview_call_output: "sharepoint_grounding_preview_call_output",
    azure_ai_search_call: "azure_ai_search_call",
    azure_ai_search_call_output: "azure_ai_search_call_output",
    bing_custom_search_preview_call: "bing_custom_search_preview_call",
    bing_custom_search_preview_call_output: "bing_custom_search_preview_call_output",
    openapi_call: "openapi_call",
    openapi_call_output: "openapi_call_output",
    browser_automation_preview_call: "browser_automation_preview_call",
    browser_automation_preview_call_output: "browser_automation_preview_call_output",
    fabric_dataagent_preview_call: "fabric_dataagent_preview_call",
    fabric_dataagent_preview_call_output: "fabric_dataagent_preview_call_output",
    azure_function_call: "azure_function_call",
    azure_function_call_output: "azure_function_call_output",
  }

  union ResponseObjectType {
    response: "response",
  }
}

#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Experimental features applied to augment inherited OpenAI models"
namespace Azure.AI.Projects {
  const ModelRoutersRequiredPreviews = #{
    conditional_previews: #[
      FoundryFeaturesOptInKeys.model_router_controls_v1_preview
    ],
  };

  @@changePropertyType(OpenAI.CreateResponse.`model`, string);
  @@changePropertyType(OpenAI.Response.`model`, string);
  @@changePropertyType(OpenAI.CompactResponseMethodPublicBody.`model`, string);

  // This is a temporary correction to the OpenAI source spec pending an upstream fix via overlay/origin.
  @@changePropertyType(OpenAI.MCPToolCall.error, Record<unknown>);

  @@doc(
    OpenAI.CreateResponse.`model`,
    "The model deployment to use for the creation of this response."
  );
  @@doc(
    OpenAI.Response.`model`,
    "The model deployment to use for the creation of this response."
  );
  @@doc(
    OpenAI.CompactResponseMethodPublicBody.`model`,
    "The model deployment to use for the compaction of this response."
  );

  // Documentation for OpenAI types and properties that are undocumented upstream.
  @@doc(
    OpenAI.ResponseUsageInputTokensDetails.cache_write_tokens_details,
    "The number of input tokens written to the cache, broken down by retention period."
  );
  @@doc(
    OpenAI.CacheWriteTokensDetails,
    "Counts of input tokens written to the cache for each retention period."
  );
  @@doc(OpenAI.SvgParam, "Settings for the model that produces SVG output.");
  @@doc(
    OpenAI.SvgParam.`model`,
    "Overrides the SVG author model when model selection is enabled."
  );
  @@doc(
    OpenAI.SvgParam.reasoning,
    "Controls the SVG author's reasoning independently of reference image generation."
  );
  @@doc(
    OpenAI.ReasoningEffortEnum,
    "Supported reasoning effort levels for the SVG author model."
  );

  @@copyProperties(
    OpenAI.CreateResponse,
    {
      /**
       * (Deprecated) Use agent_reference instead.
       *  The agent to use for generating the response.
       */
      @removed(Versions.v1)
      agent?: AgentReference,

      /**
       * Optional session identifier for sandbox affinity. Currently only relevant for hosted agents.
       * When provided, the request is routed to the same sandbox. When omitted, auto-derived from
       * conversation_id/prev_response_id or a new UUID is generated.
       */
      agent_session_id?: string,

      ...AzureCreateResponseOptions,
    }
  );

  // Any fields marked with `@removed` need to be placed directly under `@@copyProperties`
  alias AzureCreateResponseOptions = Azure.AI.ProjectsInternal.AzureCreateResponseOptions;

  /**
   * Per-request configuration for Model Router inference calls.
   * Supported on Model Router endpoints (deployed or instant if supported).
   * Returns a 400 (Bad Request) error when the target is not a Model Router endpoint.
   */
  model RoutingConfiguration {
    /**
     * Session affinity configuration for reusing an eligible model across requests in the same conversation.
     * If omitted, adaptive affinity is used when a supported conversation identifier is available.
     */
    @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
    session_affinity?: SessionAffinityConfiguration;

    /** Overrides the routing objective for this request. If omitted, the configured routing mode is used. */
    mode?: ModelRouterMode;

    /** Model names used to narrow the configured model pool for this request. If omitted, the configured model pool is used. */
    @minItems(1)
    models?: string[];

    /**
     * When true, restricts routing to qualified model and serving API combinations that support
     * all applicable request parameters. Returns 400 (Bad Request) when none qualify.
     * Defaults to false when omitted. Explicit null and non-boolean values return 400.
     * Requires the Foundry-Features: ModelRouterControls=V1Preview header.
     * Applies only to qualified model, API, and adapter mappings, not every provider-native option.
     * This setting is request-scoped; it does not introduce stored deployment defaults.
     */
    // Naming aligns with OpenRouter's require_parameters; LiteLLM exposes the inverse as drop_params.
    @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
    require_parameters?: boolean = false;
  }

  /** Request settings that control Model Router session affinity. */
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  model SessionAffinityConfiguration {
    /** Controls how session affinity influences model selection for this request. When omitted, adaptive affinity is used. */
    strategy?: SessionAffinityRequestStrategy = SessionAffinityRequestStrategy.adaptive;

    /** Deprecated request alias for `strategy`. Ignored when `strategy` is also supplied. */
    #deprecated "Use `strategy` instead."
    mode?: SessionAffinityRequestStrategy;

    /**
     * An opaque, application-owned conversation identifier. Use the same value for related requests.
     * The value is not returned in the response and must not contain secrets or personally identifiable information.
     */
    session_id?: string;
  }

  /** Request strategies supported by Model Router session affinity. */
  #suppress "@azure-tools/typespec-azure-core/no-closed-literal-union" "The service rejects unknown request strategies with a 400 response."
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  union SessionAffinityRequestStrategy {
    /** Attempts to reuse the model associated with the selected conversation identifier. */
    sticky: "sticky",

    /** Chooses between the associated model and a newly ranked model by balancing expected response quality and cache benefit. */
    adaptive: "adaptive",

    /** Disables affinity state lookup and update for this request. */
    none: "none",
  }

  @@copyProperties(
    OpenAI.Response,
    {
      /**
       * (Deprecated) Use agent_reference instead.
       * The agent used for this response
       */
      @removed(Versions.v1)
      agent?: AgentId,

      /**
       * The session identifier for this response. Currently only relevant for hosted agents.
       * Always returned for hosted agents — either the caller-provided value, the auto-derived value,
       * or an auto-generated UUID. Use for session-scoped operations and to maintain sandbox
       * affinity in follow-up calls.
       */
      @removed(Versions.v1)
      agent_session_id?: string,

      ...AzureCreateResponseDetails,
    }
  );

  // Any fields marked with `@removed` need to be placed directly under `@@copyProperties`
  alias AzureCreateResponseDetails = Azure.AI.ProjectsInternal.AzureCreateResponseDetails;

  /** The routing mode used by Model Router for the request. */
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  union ModelRouterMode {
    string,

    /** Default routing strategy balancing cost and accuracy across eligible models. */
    balanced: "balanced",

    /** Prioritizes cost. */
    cost: "cost",

    /** Prioritizes accuracy. */
    quality: "quality",
  }

  /** A value returned in a response header from a model routing attempt. */
  #suppress "@azure-tools/typespec-client-generator-core/use-union-hierarchy" "Pre-existing API contract; preserve the existing API and SDK union representation."
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  union ModelRouterResponseHeaderValue {
    string,
    int32,
  }

  /** Error details returned by a model routing attempt. */
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  model ModelRouterAttemptError {
    /** A service-defined error code. */
    code?: string;

    /** A human-readable description of the error. */
    message: string;
  }

  /** The HTTP-style result returned by a model routing attempt. */
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  model ModelRouterAttemptResult {
    /** The HTTP status code returned by the model. */
    @minValue(100)
    @maxValue(599)
    status: int32;

    /** Response headers returned by the model. */
    headers?: Record<ModelRouterResponseHeaderValue>;

    /** Error details returned when the attempt did not succeed. */
    error?: ModelRouterAttemptError;
  }

  /** A single routing attempt targeting a specific model. */
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  model ModelRouterAttempt {
    /** The model targeted in this attempt. */
    `model`: string;

    /**
     * Parameter paths actually removed from this attempt's isolated request payload.
     * Empty when nothing was removed, including in strict mode. Unknown native parameters
     * are never included. A later attempt can retain parameters removed for an earlier attempt.
     * Omitted when compatibility metadata is unavailable.
     */
    @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
    parameters_dropped?: string[];

    /** How this attempt concluded — whether the model served the request successfully or encountered an error. */
    result: ModelRouterAttemptResult;
  }

  /** A single entry in the routing trace representing one inference turn. Each entry contains the latency and the ordered list of attempts for that turn. */
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  model RoutingTraceEntry {
    /** Identifier of the output item/turn this routing decision is associated with. This is omitted for Chat Completions. */
    output_id?: string;

    /** Time in milliseconds spent in the routing decision for this turn. */
    #suppress "@azure-tools/typespec-azure-core/known-encoding" "Service uses milliseconds."
    @encode(DurationKnownEncoding.milliseconds, uint32)
    latency_ms: duration;

    /** Ordered list of routing attempts. First element is the initial selection; subsequent elements are fallback attempts. There is always at least one attempt. */
    @minItems(1)
    attempts: ModelRouterAttempt[];
  }

  /** Routing decision metadata from Model Router. */
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  model ModelRouterDetails {
    /** The routing mode for the request. */
    mode: ModelRouterMode;

    /** Session affinity metadata for the routing decision. Omitted when affinity metadata is unavailable or the preview feature is not enabled. */
    session_affinity?: SessionAffinityDetails;

    /** Effective parameter compatibility policy and excluded candidates. Omitted when compatibility metadata is unavailable or the preview feature is not enabled. */
    @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
    parameter_compatibility?: ModelRouterParameterCompatibility;

    /** Ordered trace of routing decisions. Contains one entry for Chat Completions, and may contain multiple entries for Responses API or agent scenarios where multiple inference turns occur. */
    routing_trace: RoutingTraceEntry[];
  }

  /** Effective parameter compatibility metadata for Model Router inference. */
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  model ModelRouterParameterCompatibility {
    /** The effective inference setting after resolving the request value or the false default. */
    require_parameters: boolean;

    /** Candidates excluded by eligibility checks, not attempted calls. Empty when no candidates were excluded. */
    excluded_candidates: ModelRouterExcludedCandidate[];
  }

  /** A model excluded before execution because it cannot satisfy routing eligibility requirements. */
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  model ModelRouterExcludedCandidate {
    /** The excluded model. */
    `model`: string;

    /** The reason this candidate was excluded. */
    reason_code: ModelRouterExclusionReason;

    /** Known parameter paths that prevent eligibility, without parameter values. Empty when the exclusion has no incompatible parameters. */
    incompatible_parameters: string[];
  }

  /** Reasons a model can be excluded before an inference attempt. */
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  union ModelRouterExclusionReason {
    string,

    /** The ranker does not recognize or support the model. */
    unsupported_by_ranker: "unsupported_by_ranker",

    /** The candidate cannot satisfy capability or parameter/value requirements under the selected policy. */
    unsupported_by_model_capability: "unsupported_by_model_capability",
  }

  /** Effective Model Router session affinity metadata for a request. */
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  model SessionAffinityDetails {
    /** The effective session affinity strategy. */
    strategy: SessionAffinityStrategy;

    /** The identity source selected after applying precedence. Omitted when affinity is disabled. */
    source?: SessionAffinitySource;

    /** The final affinity outcome for the model that served the response. Omitted when affinity is disabled or no usable identity was available. */
    decision?: SessionAffinityDecision;
  }

  /** Effective strategies reported for Model Router session affinity. */
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  union SessionAffinityStrategy {
    string,

    /** The associated eligible model was preferred for the request. */
    sticky: "sticky",

    /** Model Router chose between the associated model and a newly ranked model for the request. */
    adaptive: "adaptive",

    /** Affinity was disabled for the request. */
    none: "none",
  }

  /** Conversation identifier sources supported by Model Router session affinity. */
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  union SessionAffinitySource {
    string,

    /** An explicit session identifier supplied in the request body. */
    session_id_payload: "session_id_payload",

    /** An explicit session identifier supplied in the `x-ms-session-id` request header. */
    session_id_header: "session_id_header",

    /** No usable conversation identifier was available. */
    not_available: "not_available",

    /** A service-derived fingerprint based on Responses linkage or request content. */
    derived_fingerprint: "derived_fingerprint",
  }

  /** Final outcomes reported for Model Router session affinity. */
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  union SessionAffinityDecision {
    string,

    /** A new model association was initialized. */
    initialize: "initialize",

    /** The previously associated model served the response. */
    retain: "retain",

    /** A different model served the response and the association is updated after success. */
    switch: "switch",
  }

  /** Model selection metadata providing visibility into routing decisions. */
  @extension("x-ms-foundry-meta", ModelRoutersRequiredPreviews)
  model ModelSelectionDetails {
    /** Routing decision metadata from Model Router. Present when the request was handled by Model Router. */
    model_router_details: ModelRouterDetails;
  }

  @@withoutOmittedProperties(OpenAI.CodeInterpreterTool, "container");
  @@copyProperties(
    OpenAI.CodeInterpreterTool,
    {
      /** The code interpreter container. Can be a container ID or an object that
       * specifies uploaded file IDs to make available to your code, along with an
       * optional `memory_limit` setting.
       * If not provided, the service assumes auto.
       */
      #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Copying existing union type."
      container?: string | OpenAI.AutoCodeInterpreterToolParam,
    }
  );

  // See GitHub issue https://github.com/microsoft/openai-openapi-pr/issues/644
  @@summary(
    OpenAI.AutoCodeInterpreterToolParam,
    "Automatic Code Interpreter Tool Parameters"
  );

  alias AgentNameQueryParam = {
    @query
    @doc("Filter by agent name. If provided, only items associated with the specified agent will be returned.")
    agent_name?: string;
  };

  alias AgentIdQueryParam = {
    @query
    @doc("Filter by agent ID in the format `name:version`. If provided, only items associated with the specified agent ID will be returned.")
    agent_id?: string;
  };

  alias ConversationIdQueryParam = {
    @query
    @doc("Filter by conversation ID. If provided, only responses associated with the specified conversation will be returned.")
    conversation_id?: string;
  };

  @doc("Identifies an agent by name and, optionally, a specific version.")
  model AgentReference {
    @doc("Identifies this object as an agent reference.")
    type: "agent_reference";

    @doc("The name of the agent.")
    @maxLength(256)
    name: string;

    @doc("The version identifier of the agent.")
    version?: string;
  }

  @removed(Versions.v1)
  model AgentId {
    type: "agent_id";

    @doc("The name of the agent.")
    @maxLength(256)
    name: string;

    @doc("The version identifier of the agent.")
    version: string;
  }

  // We add to OpenAI's existing Response Item types.
  // Pending investigation of reintegrating a direct type-change decorator,
  // this process has a few steps in TypeSpec:
  //  1. Define an extended union for the extended set of discriminator label values
  //  2. Define extended base types using the new extended discriminator
  //  3. Replace references to pre-extension base types with extended base types

  alias _AgentItemType = Azure.AI.ProjectsInternal._AgentItemType;

  @@copyVariants(OpenAI.ItemType, _AgentItemType);
  @@copyVariants(OpenAI.ItemResourceType, _AgentItemType);
  @@copyVariants(OpenAI.OutputItemType, _AgentItemType);

  /* created_by conflicts with the property in OpenAI.FunctionShellCall, ApplyPatchToolCall, and ApplyPatchToolCallOutput, to work around it we use a union type here */
  @@copyProperties(
    OpenAI.OutputItem,
    {
      /** The information about the creator of the item */
      #suppress "@azure-tools/typespec-autorest/union-unsupported" "Temporary suppression to allow union type."
      #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "This is required due to a conflict with the service."
      @removed(Versions.v1)
      created_by?: CreatedBy | string,

      @doc("The agent that created the item.")
      agent_reference?: AgentReference,

      @doc("The response on which the item is created.")
      response_id?: string,
    }
  );

  @removed(Versions.v1)
  model CreatedBy {
    @doc("The agent that created the item.")
    agent?: AgentId;

    @doc("The response on which the item is created.")
    response_id?: string;
  }

  model StructuredOutputsOutputItem extends OpenAI.OutputItem {
    type: "structured_outputs";

    @doc("The structured output captured during the response.")
    output: unknown;
  }

  model WorkflowActionOutputItem extends OpenAI.OutputItem {
    type: "workflow_action";

    @doc("The kind of CSDL action (e.g., 'SetVariable', 'InvokeAzureAgent').")
    kind: string;

    @doc("Unique identifier for the action.")
    action_id: string;

    @doc("ID of the parent action if this is a nested action.")
    parent_action_id?: string;

    @doc("ID of the previous action if this action follows another.")
    previous_action_id?: string;

    #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Auto-suppressed warnings non-applicable rules during import."
    @doc("Status of the action (e.g., 'in_progress', 'completed', 'failed', 'cancelled').")
    status: "completed" | "failed" | "in_progress" | "cancelled";
  }

  alias ResponseObjectType = Azure.AI.ProjectsInternal.ResponseObjectType;

  @doc("The result of a delete response operation.")
  model DeleteResponseResult {
    @doc("The operation ID.")
    id: string;

    @doc("Always return 'response'.")
    object: ResponseObjectType.response;

    @doc("Always return true")
    deleted: true;
  }

  @doc("Request from the service for the user to perform OAuth consent.")
  model OAuthConsentRequestOutputItem extends OpenAI.OutputItem {
    id: string;
    type: "oauth_consent_request";

    @doc("The link the user can use to perform OAuth consent.")
    consent_link: string;

    @doc("The server label for the OAuth consent request.")
    server_label: string;
  }

  // ── Content Filter and Guardrail Types ──────────────────

  @doc("A content filter result indicating severity level and whether content was filtered.")
  model AzureContentFilterSeverityResult {
    @doc("Whether the content was filtered.")
    filtered: boolean;

    @doc("The severity level of the content.")
    severity: AzureContentFilterSeverity;
  }

  @doc("Ratings for the intensity and risk level of harmful content.")
  union AzureContentFilterSeverity {
    string,

    @doc("Content appropriate for most audiences.")
    safe: "safe",

    @doc("Harmful content at a low intensity and risk level.")
    low: "low",

    @doc("Harmful content at a medium intensity and risk level.")
    medium: "medium",

    @doc("Harmful content at a high intensity and risk level.")
    high: "high",
  }

  @doc("A content filter result indicating whether the content was detected and filtered.")
  model AzureContentFilterDetectionResult {
    @doc("Whether the content was filtered.")
    filtered: boolean;

    @doc("Whether the content category was detected.")
    detected: boolean;
  }

  @doc("A content filter blocklist ID result.")
  model AzureContentFilterBlocklistIdResult {
    @doc("The ID of the custom blocklist.")
    id: string;

    @doc("Whether the blocklist resulted in filtering.")
    filtered: boolean;
  }

  @doc("A collection of filtering results for configured custom blocklists.")
  model AzureContentFilterBlocklistResult {
    @doc("Whether any blocklist resulted in filtering.")
    filtered: boolean;

    @doc("The pairs of individual blocklist IDs and their filtering results.")
    details?: AzureContentFilterBlocklistIdResult[];
  }

  @doc("A content filter detection result that includes a reason description.")
  model AzureContentFilterDetectionWithReasonResult {
    @doc("Whether the content was filtered.")
    filtered: boolean;

    @doc("Whether the content category was detected.")
    detected: boolean;

    @doc("A human-readable explanation of why the detection result was produced.")
    reason?: string;
  }

  @doc("A representation of a span of completion text as used by Azure OpenAI content filter results.")
  model AzureContentFilterCompletionTextSpan {
    @doc("Offset of the UTF32 code point which begins the span.")
    completion_start_offset: int32;

    @doc("Offset of the first UTF32 code point which is excluded from the span.")
    completion_end_offset: int32;
  }

  @doc("A content filter detection result with completion text span details.")
  model AzureContentFilterCompletionTextSpanDetectionResult {
    @doc("Whether the content was filtered.")
    filtered: boolean;

    @doc("Whether the content category was detected.")
    detected: boolean;

    @doc("Detailed information about the detected completion text spans.")
    details: AzureContentFilterCompletionTextSpan[];
  }

  @doc("A content filter detection result that includes citation information for protected material.")
  model AzureContentFilterDetectionWithCitationResult {
    @doc("Whether the content was filtered.")
    filtered: boolean;

    @doc("Whether the content category was detected.")
    detected: boolean;

    @doc("Citation details describing the associated license and its location.")
    citation?: AzureContentFilterCitation;
  }

  @doc("Citation details for protected material detection.")
  model AzureContentFilterCitation {
    @doc("The license associated with the detection.")
    license?: string;

    @doc("The URL associated with the license.")
    url?: url;
  }

  @doc("Result details for an individual PII subcategory.")
  model AzureContentFilterPiiSubCategoryResult {
    @doc("The PII subcategory that was evaluated.")
    sub_category: string;

    @doc("Whether the content was filtered for this subcategory.")
    filtered: boolean;

    @doc("Whether the subcategory was detected in the content.")
    detected: boolean;
  }

  @doc("A content filter detection result for Personally Identifiable Information.")
  model AzureContentFilterPersonallyIdentifiableInformationResult {
    @doc("Whether the content was filtered.")
    filtered: boolean;

    @doc("Whether PII was detected in the content.")
    detected: boolean;

    @doc("Detailed results for individual PII subcategories.")
    sub_categories?: AzureContentFilterPiiSubCategoryResult[];
  }

  @doc("Content filter results for the Responses API.")
  model AzureContentFilterResultsForResponses {
    @doc("Severity result for sexual content.")
    sexual?: AzureContentFilterSeverityResult;

    @doc("Severity result for hate content.")
    hate?: AzureContentFilterSeverityResult;

    @doc("Severity result for violence content.")
    violence?: AzureContentFilterSeverityResult;

    @doc("Severity result for self-harm content.")
    self_harm?: AzureContentFilterSeverityResult;

    @doc("Detection result for profanity.")
    profanity?: AzureContentFilterDetectionResult;

    @doc("Results for configured custom blocklists.")
    custom_blocklists?: AzureContentFilterBlocklistResult;

    @doc("Detection result for jailbreak attempts.")
    jailbreak?: AzureContentFilterDetectionResult;

    @doc("Detection result for task adherence evaluation.")
    task_adherence?: AzureContentFilterDetectionWithReasonResult;

    @doc("Detection result for protected material text.")
    protected_material_text?: AzureContentFilterDetectionResult;

    @doc("Detection result for protected material code with citation.")
    protected_material_code?: AzureContentFilterDetectionWithCitationResult;

    @doc("Detection result for ungrounded material with completion text span details.")
    ungrounded_material?: AzureContentFilterCompletionTextSpanDetectionResult;

    @doc("Detection result for Personally Identifiable Information.")
    personally_identifiable_information?: AzureContentFilterPersonallyIdentifiableInformationResult;

    @doc("Detection result for indirect attacks.")
    indirect_attack?: AzureContentFilterDetectionResult;

    @doc("Error details if content filtering evaluation failed.")
    error?: AzureContentFilterError;
  }

  @doc("Error details from the content filtering system.")
  model AzureContentFilterError {
    @doc("A machine-readable error code.")
    code: int32;

    @doc("A human-readable error message.")
    message: string;
  }

  @doc("A content filter evaluation result for a specific source in the response.")
  model ContentFilterResult {
    @doc("Whether the content was blocked by the content filter.")
    blocked: boolean;

    @doc("The source type of the content filter evaluation (e.g., 'prompt', 'response', 'pre_tool_call', 'post_tool_call').")
    source_type: string;

    @doc("The content filter results for this evaluation.")
    content_filter_results: AzureContentFilterResultsForResponses;

    @doc("The ID of the tool call associated with this content filter result, if applicable.")
    tool_call_id?: string;
  }

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Experimental features applied to augment inherited OpenAI models"
  @@copyProperties(
    OpenAI.Response,
    {
      /** The content filter evaluation results. */
      content_filters?: ContentFilterResult[],
    }
  );
}
