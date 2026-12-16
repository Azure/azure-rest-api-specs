import "../common/service.tsp";
import "../common/custom-types.tsp";
import "@typespec/events";
import "@typespec/sse";

namespace Azure.AI.ProjectsInternal {
  using Azure.AI.Projects;

  /** A single sampled sequence within a sampling result payload. */
  model FineTuningSampledSequence {
    /** Generated token identifiers, in sequence order. */
    tokens: int32[];

    /** Decoded text of the generated sequence, when available. */
    text?: string | null;

    /** Log-probabilities of the generated tokens, when available. */
    logprobs?: float64[] | null;

    /** Independently selected decode-time top-K token IDs per generated token. */
    score_centering_head_tokens?: int32[][];

    /** Decode-time sampler logprobs corresponding to the head token IDs. */
    score_centering_head_logprobs?: float64[][];

    /** Verified decode-time checkpoint, token-prefix digest and probability mode. */
    score_centering_provenance?: Record<string>;
  }
}

namespace Azure.AI.Projects.SessionFineTuning {
  /**
   * An opaque completion-feed position consisting of two unsigned 64-bit decimal
   * integers separated by a hyphen. Compare components numerically, not lexically.
   */
  @pattern("^[0-9]{1,20}-[0-9]{1,20}$")
  scalar FineTuningCompletionCursor extends string;

  /**
   * Receipt and contiguous handled-prefix progress for one observation round.
   * The service rejects unknown fields, cursor components above uint64, and
   * processed_cursor greater than read_cursor. ACK is applied before SSE headers.
   */
  @Azure.ClientGenerator.Core.clientName(
    "FineTuningRetrieveFuturesContent",
    "csharp"
  )
  model FineTuningRetrieveFuturesRequest {
    /** Last received event ID; reads return events strictly after this position. If omitted, the service defaults to "0-0". */
    read_cursor?: FineTuningCompletionCursor = "0-0";

    /**
     * Contiguous handled prefix, no greater than read_cursor. ACK trims entries
     * strictly below this position, not the entry at this position.
     * If omitted, the service defaults to "0-0".
     */
    processed_cursor?: FineTuningCompletionCursor = "0-0";

    /**
     * Observation wait in seconds. Zero applies ACK only and returns HTTP 204.
     * Positive waits are capped by the server at 30 seconds, including setup
     * and streaming; the request accepts larger nonnegative integer values.
     * If omitted, the service defaults to 30.
     */
    #suppress "@azure-tools/typespec-azure-core/no-generic-numeric" "The existing request accepts nonnegative integers without a fixed bit-size maximum; positive observation waits are capped server-side."
    @minValue(0)
    wait_seconds?: integer = 30;
  }

  /** Exact terminal statuses accepted by the completion notification protocol. */
  #suppress "@azure-tools/typespec-foundry-core/no-closed-literal-union" "The completion protocol accepts only these two terminal sampling statuses."
  union FineTuningCompletionStatus {
    /** The sampling result was persisted successfully. */
    completed: "completed",

    /** Sampling failed and the terminal error was persisted. */
    failed: "failed",
  }

  /** Notification of a persisted terminal sampling result, not the result itself. */
  model FineTuningRequestCompletion {
    /** Request identifier to retrieve using the existing request-status GET. */
    @minLength(1)
    @pattern("^\\S+$")
    request_id: string;

    /** Terminal status of the persisted sampling request. */
    status: FineTuningCompletionStatus;
  }

  /**
   * Events in a bounded observation response. Delivery may repeat; the event ID
   * is a receipt cursor, not an ACK. A cursorless end event with data {} indicates
   * planned expiry, not completion of all sampling work. Interrupted streams may
   * omit end. Comments such as ': connected' do not advance either cursor.
   */
  #suppress "@azure-tools/typespec-client-generator-core/use-union-hierarchy" "SSE event names discriminate distinct wire envelopes; the cursorless end event does not inherit completion metadata."
  @TypeSpec.Events.events
  union FineTuningCompletionEvents {
    /** A terminal sampling notification with a separate SSE delivery ID. */
    completion: {
      /** Delivery position carried in the SSE id field, outside JSON data. */
      id: FineTuningCompletionCursor,

      /** JSON payload carried in the SSE data field. */
      @TypeSpec.Events.data
      data: FineTuningRequestCompletion,
    },

    /** Planned end of this observation window; no SSE id is emitted. */
    @TypeSpec.SSE.terminalEvent
    end: {},
  }

  // clientName decorators are C#-only; Python and the wire/service contract are unchanged.

  // ─── Enums ────────────────────────────────────────────────────────────────────

  /**
   * Lifecycle status of a fine-tuning session.
   *
   * Uses the canonical fine-tuning job vocabulary for steady states and
   * includes the initial created state returned during session creation.
   */
  union FineTuningSessionStatus {
    string,

    /** Session creation was accepted and the session is awaiting allocation. */
    created: "created",

    /** Session has been created and is waiting for the GPU engine. */
    queued: "queued",

    /** Session is loaded and actively processing requests. */
    running: "running",

    /** Session completed successfully. */
    succeeded: "succeeded",

    /**
     * Session ended in a non-success terminal state (engine death, expiry,
     * or unrecoverable failure). Any in-memory weights are lost.
     */
    failed: "failed",
  }

  /** Supported loss functions for forward-backward passes. */
  union FineTuningLossFn {
    string,

    /** Standard language-model cross-entropy loss. */
    cross_entropy: "cross_entropy",

    /** REINFORCE-style importance-sampled policy gradient loss. */
    importance_sampling: "importance_sampling",

    /** Experimental sum-reduced token-level truncated IS with detached upper-capped ratio weights. */
    tis: "tis",

    /** Experimental native partial-head score centering, optionally weighted with truncated IS. */
    score_centering: "score_centering",

    /** PPO (Proximal Policy Optimization) clipped surrogate loss. */
    ppo: "ppo",

    /** Clipped Importance-Sampled Policy Optimization (CISPO) loss. */
    cispo: "cispo",

    /** Soft Adaptive Policy Optimization (SAPO) loss. */
    sapo: "sapo",
  }

  /** Fine-tuning checkpoint type. */
  union FineTuningCheckpointType {
    string,

    /** Full training checkpoint (optimizer state + LoRA weights). */
    training: "training",

    /** Sampler-compatible weights snapshot (no optimizer state). */
    sampler: "sampler",
  }

  /** Fine-tuning session type. */
  union FineTuningSessionType {
    string,

    /** A training session for fine-tuning a model. */
    training: "training",
  }

  /** Training tiers available for fine-tuning sessions. */
  union FineTuningTrainingType {
    string,

    /** Training using globally available capacity. */
    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    global_standard: "GlobalStandard",

    /** Training constrained to Foundry account's datazone. Current datazones: US, EU, AsiaPacific. */
    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    datazone_standard: "DatazoneStandard",

    /** Developer-tier training, subject to service eligibility. */
    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    developer_tier: "DeveloperTier",
  }

  /** Supported encodings for an image supplied as model input. */
  union FineTuningImageFormat {
    string,

    /** JPEG image encoding. */
    jpeg: "jpeg",

    /** PNG image encoding. */
    png: "png",

    /** WebP image encoding. */
    webp: "webp",
  }

  /** Identifies the content carried by a model input chunk. */
  union FineTuningInputChunkType {
    string,

    /** A contiguous sequence of text tokens. */
    text: "text",

    /** An encoded image. */
    image: "image",
  }

  // ─── Common primitives ────────────────────────────────────────────────────────

  /** A 1-D array of floating-point values serialised for the wire. */
  model TensorData {
    /** The floating-point values of the tensor. */
    data: float64[];

    /** Optional dimensions for multidimensional loss inputs. */
    shape?: int32[];
  }

  /** A text-token or image chunk within a model input, identified by its type. */
  @discriminator("type")
  model FineTuningInputChunk {
    /** Identifies which model input chunk variant is supplied. */
    type: FineTuningInputChunkType;
  }

  /** A contiguous block of token IDs forming part of a model input. */
  model FineTuningInputChunkText extends FineTuningInputChunk {
    /** Identifies this chunk as text tokens. */
    type: FineTuningInputChunkType.text;

    /** Sequence of token IDs in this chunk. */
    tokens: int32[];
  }

  /**
   * An image supplied as part of a multimodal input.
   * Each decoded image must not exceed 10 MB. The service validates the image
   * content and token count at runtime.
   */
  model FineTuningInputChunkImage extends FineTuningInputChunk {
    /** Identifies this chunk as an encoded image. */
    type: FineTuningInputChunkType.image;

    /** Image bytes, serialized as a base64-encoded string. */
    @encode("base64")
    data: bytes;

    /** Encoding of the supplied image bytes. */
    format: FineTuningImageFormat;

    /** Number of model tokens expected to represent this image. */
    #suppress "@azure-tools/typespec-foundry-core/document-numeric-range" "Documentation predates this rule; state the bounds when this property is next revised."
    @minValue(1)
    expected_tokens: int32;
  }

  /** Full model input as an ordered sequence of token-ID and image chunks. */
  model FineTuningModelInput {
    /**
     * Chunks forming the complete model input. At most 64 image chunks are
     * allowed per example; the service enforces this limit at runtime.
     */
    chunks: FineTuningInputChunk[];
  }

  // ─── LoRA configuration ───────────────────────────────────────────────────────

  /**
   * LoRA adapter configuration.
   * If optional settings are omitted, the service applies the defaults described below.
   */
  model LoRAConfig {
    /** Number of LoRA rank dimensions required by the service. */
    rank: int32;

    /** LoRA scaling factor (effective scale = alpha / rank). If omitted, the service defaults to 32.0. */
    alpha?: float64 = 32.0;

    /**
     * Seed for LoRA weight initialisation.
     * If omitted, the service picks a random seed and echoes it back.
     */
    seed?: int64;

    /** Whether to freeze the vision tower during training. If omitted, the service defaults to true. */
    freeze_vision_tower?: boolean = true;

    /** Whether to freeze the multimodal projector during training. If omitted, the service defaults to true. */
    freeze_multi_modal_projector?: boolean = true;
  }

  // ─── Adam optimizer parameters ────────────────────────────────────────────────

  /** Adam optimizer hyper-parameters. */
  model AdamParams {
    /** Nonnegative learning rate. If omitted, the service defaults to 0.0001. */
    @minValue(0)
    learning_rate?: float64 = 1e-4;

    /** Adam first-moment coefficient, from zero inclusive to one exclusive. If omitted, the service defaults to 0.9. */
    #suppress "@azure-tools/typespec-foundry-core/document-numeric-range" "Documentation predates this rule; state the bounds when this property is next revised."
    @minValue(0)
    @maxValueExclusive(1)
    beta1?: float64 = 0.9;

    /** Adam second-moment coefficient, from zero inclusive to one exclusive. If omitted, the service defaults to 0.95. */
    #suppress "@azure-tools/typespec-foundry-core/document-numeric-range" "Documentation predates this rule; state the bounds when this property is next revised."
    @minValue(0)
    @maxValueExclusive(1)
    beta2?: float64 = 0.95;

    /** Positive numerical stability floor. If omitted, the service defaults to 0.000000000001. */
    @minValueExclusive(0)
    eps?: float64 = 1e-12;

    /** Nonnegative L2 weight-decay coefficient. If omitted, the service defaults to 0.0. */
    @minValue(0)
    weight_decay?: float64 = 0.0;
  }

  // ─── Sampling parameters ──────────────────────────────────────────────────────

  /**
   * Stop criteria for generation — either a list of token IDs or a list of
   * strings, but never both.
   */
  model FineTuningStopCriteria {
    /** Stop when any of these token IDs is produced. */
    stop_token_ids?: int32[];

    /** Stop when any of these strings appears in the output. */
    stop_strings?: string[];
  }

  /** Token-generation sampling parameters. */
  model FineTuningSamplingParams {
    /**
     * Experimental decode-time head capture: 0 disables, 1..128 requests top-K.
     * Must be between 0 and 128.
     * Requires temperature=1, top_p=1, top_k=-1 and no response_format.
     * Unsupported with text-only input.
     */
    @minValue(0)
    @maxValue(128)
    score_centering_head_size?: int32;

    /** Maximum number of tokens to generate. Must be positive. */
    #suppress "@azure-tools/typespec-foundry-core/document-numeric-range" "Documentation predates this rule; state the bounds when this property is next revised."
    @minValue(1)
    max_tokens: int32;

    /** Softmax temperature. If omitted, the service defaults to 1.0. */
    temperature?: float64 = 1.0;

    /** Nucleus (top-p) probability mass. If omitted, the service defaults to 1.0. */
    top_p?: float64 = 1.0;

    /** Top-k candidates. If omitted, the service defaults to -1. A value of -1 disables top-k filtering. */
    top_k?: int32 = -1;

    /** RNG seed for reproducible samples. If omitted, the service chooses a random seed. */
    seed?: int64;

    /** Stop criteria: either stop_token_ids or stop_strings, not both. */
    stop_criteria?: FineTuningStopCriteria;

    /** Optional structured-output format passed to the sampling provider. */
    response_format?: Record<unknown> | null;
  }

  // ─── Training data ────────────────────────────────────────────────────────────

  /** Per-datum loss function inputs used in forward-backward. */
  model LossFnInputs {
    /** Target token ids (shifted by 1 relative to model input). */
    target_tokens: TensorData;

    /** Per-token weights (0.0 = masked, 1.0 = counted). If omitted, the service uses a weight of 1.0 for each target. */
    weights?: TensorData;

    /**
     * Per-token advantage estimates (required for REINFORCE/PPO (Proximal Policy Optimization)/CISPO (Clipped Importance-Sampled Policy Optimization)/SAPO (Soft Adaptive Policy Optimization)).
     * Omit or pass empty array for cross-entropy.
     */
    advantages?: TensorData;

    /**
     * Per-token reference log-probabilities for KL-divergence regularisation.
     * Omit or pass empty array to skip KL.
     */
    logprobs?: TensorData;

    /** Decode-time head token IDs with shape (target_length, K), K <= 128. */
    score_centering_head_tokens?: TensorData;

    /** Decode-time sampler head logprobs matching the head token shape. */
    score_centering_head_logprobs?: TensorData;

    /** Optional 0/1 head-entry mask; inactive prompt/tool positions should be masked. */
    score_centering_head_mask?: TensorData;
  }

  /** A single training example. */
  model FineTuningDatum {
    /** Token-ID and optional image input to the model. */
    model_input: FineTuningModelInput;

    /** Loss-function targets, aligned with model_input tokens. */
    loss_fn_inputs: LossFnInputs;
  }

  /** Optional per-loss-function hyper-parameters. */
  model LossFnConfig {
    /** PPO (Proximal Policy Optimization) / CISPO (Clipped Importance-Sampled Policy Optimization): lower clip threshold. */
    clip_low_threshold?: float64;

    /**
     * PPO / CISPO: upper clip threshold. TIS: upper-only token ratio cap,
     * finite and at least 1; defaults to 2. Score centering: optional TIS
     * weighting cap; omit for standalone centering.
     */
    clip_high_threshold?: float64;

    /** SAPO (Soft Adaptive Policy Optimization): positive advantage temperature. */
    tau_pos?: float64;

    /** SAPO (Soft Adaptive Policy Optimization): negative advantage temperature. */
    tau_neg?: float64;
  }

  // ─── Pending request handles ──────────────────────────────────────────────────

  /** Identifies an accepted request whose result can be retrieved by polling. */
  model FineTuningPendingOperation {
    /** Request identifier to pass to the session's request-status endpoint. */
    @visibility(Lifecycle.Read)
    @minLength(1)
    request_id: string;

    /** Indicates that the request has not yet completed. */
    @visibility(Lifecycle.Read)
    status: "pending";
  }

  /** Identifies an accepted training request and its fine-tuning session. */
  model FineTuningActionOperation {
    ...FineTuningPendingOperation;

    /** Identifier of the session processing this request. */
    @visibility(Lifecycle.Read)
    @minLength(1)
    session_id: string;
  }

  // ─── Request-status responses ─────────────────────────────────────────────────

  /** Status envelope returned when polling a fine-tuning request. */
  @discriminator("status")
  model FineTuningRequestStatus {
    /** Request state, which determines the shape of the status response. */
    status: string;
  }

  /** A request that is still being processed. */
  @Azure.ClientGenerator.Core.clientName("PendingFineTuningContent", "csharp")
  model PendingFineTuningRequest extends FineTuningRequestStatus {
    /** Indicates that the request has not yet completed. */
    status: "pending";

    /** Current processing phase, when reported by the service. */
    phase?: string | null;
  }

  /** A request that completed successfully. */
  @Azure.ClientGenerator.Core.clientName("CompletedFineTuningContent", "csharp")
  model CompletedFineTuningRequest extends FineTuningRequestStatus {
    /** Indicates that the request completed successfully. */
    status: "completed";

    /**
     * Raw result payload, whose properties depend on the submitted request.
     * Completed text-only reference training reports loss_fn_output_type as
     * "scalar", an empty loss_fn_outputs array, and aggregate numeric metrics.
     * Completed text-only sampling returns choices with index, sample_ref, and
     * finish_reason. Valid choices include a public assistant message without
     * an outcome field. Invalid choices include outcome "invalid_model_output"
     * and a safe reason, without a public message. Their opaque sample_ref
     * remains usable for reference training.
     */
    result: Record<unknown>;
  }

  /** A request that failed during processing. */
  @Azure.ClientGenerator.Core.clientName("FailedFineTuningContent", "csharp")
  model FailedFineTuningRequest extends FineTuningRequestStatus {
    /** Indicates that the request failed. */
    status: "failed";

    /** Description of the failure. */
    error: string;

    /** Machine-readable error code, when available. */
    error_code?: string | null;

    /** Diagnostic reference that can be provided when requesting support. */
    debug_ref?: string | null;

    /** Whether the service recommends retrying the failed request. */
    should_retry?: boolean | null;

    /** Recommended delay in seconds before retrying the failed request. */
    retry_after_sec?: float64 | null;
  }

  // ─── Session resource ─────────────────────────────────────────────────────────

  /** Nested model sub-object within a session response. */
  model FineTuningSessionModelData {
    /** Base model used by the session. */
    base_model: string;

    /** LoRA adapter configuration, when the model uses an adapter. */
    lora_config?: LoRAConfig | null;

    /** Name of the model associated with the session, when available. */
    model_name?: string | null;
  }

  /** Response from GET /fine_tuning/sessions/{sessionId}. */
  model FineTuningSession {
    /** Unique identifier for this fine-tuning session. */
    @visibility(Lifecycle.Read)
    @minLength(1)
    session_id: string;

    /** Session category, using the same wire values as the create-session request. */
    type: FineTuningSessionType;

    /** Current lifecycle status of the session. */
    @visibility(Lifecycle.Read)
    status: FineTuningSessionStatus;

    /** Model and adapter configuration associated with this session. */
    model_data: FineTuningSessionModelData;
  }

  /** Summary item returned in the paginated GET /fine_tuning/sessions list. */
  model FineTuningSessionSummary {
    /** Unique identifier for this fine-tuning session. */
    @visibility(Lifecycle.Read)
    @minLength(1)
    session_id: string;

    /** Base model used for this fine-tuning session. */
    base_model: string;

    /** Current lifecycle status of the session. */
    @visibility(Lifecycle.Read)
    status: FineTuningSessionStatus;

    /** Whether the session uses a LoRA adapter. */
    is_lora: boolean;

    /** LoRA rank, if applicable. */
    lora_rank?: int32 | null;

    /** Indicates whether the session state is corrupted and cannot be resumed. */
    corrupted: boolean;

    /**
     * Timestamp of the most recent request made against this session.
     * The fine-tuning service returns an RFC 3339 UTC date-time string, not Unix epoch seconds.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-foundry-timestamp" "Back compat: Existing date-time wire format; changing it to Unix seconds would break clients."
    @visibility(Lifecycle.Read)
    last_request_time: utcDateTime;
  }

  /** Pagination cursor returned in list responses. */
  model FineTuningCursor {
    /** Zero-based index of the first item in the current page. */
    offset: int32;

    /** Maximum number of items per page. */
    limit: int32;

    /** Total number of items across all pages. */
    total_count: int32;
  }

  // ─── Checkpoint resource ──────────────────────────────────────────────────────

  /** Public publication progress, distinct from checkpoint save completion. */
  model FineTuningCheckpointPublicationState {
    /** Opaque identifier of the publication operation. */
    @visibility(Lifecycle.Read)
    operation_id: string;

    /** Publication status: pending, completed, or failed. */
    @visibility(Lifecycle.Read)
    status: string;

    /** Current publication phase. */
    @visibility(Lifecycle.Read)
    phase: string;

    /** Sanitized reason for the current publication state. */
    @visibility(Lifecycle.Read)
    reason?: string | null;

    /** Sanitized failure code, when available. */
    @visibility(Lifecycle.Read)
    error_code?: string | null;

    /** Sanitized progress or failure message, when available. */
    @visibility(Lifecycle.Read)
    message?: string | null;

    /** Opaque diagnostic reference, when available. */
    @visibility(Lifecycle.Read)
    debug_ref?: string | null;

    /** Whether retrying the publication operation is recommended. */
    @visibility(Lifecycle.Read)
    should_retry?: boolean | null;
  }

  /** A checkpoint item returned in GET /fine_tuning/sessions/{sessionId}/checkpoints. */
  model FineTuningCheckpoint {
    /** Identifier of the saved checkpoint within the session. */
    @visibility(Lifecycle.Read)
    @minLength(1)
    checkpoint_id: string;

    /** Whether the checkpoint contains training state or sampler weights. */
    @visibility(Lifecycle.Read)
    checkpoint_type: FineTuningCheckpointType;

    /**
     * Timestamp when the checkpoint was saved, or null if saving has not completed.
     * The fine-tuning service returns an RFC 3339 UTC date-time string, not Unix epoch seconds.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-foundry-timestamp" "Back compat: Existing date-time wire format; changing it to Unix seconds would break clients."
    @visibility(Lifecycle.Read)
    time: utcDateTime | null;

    /** Save status: pending, completed, or failed. This is not safety approval. */
    @visibility(Lifecycle.Read)
    status?: string;

    /** Publication progress for a protected checkpoint, when available. */
    @visibility(Lifecycle.Read)
    publication?: FineTuningCheckpointPublicationState | null;

    /** Whether publication is required before this checkpoint can be deployed. */
    @visibility(Lifecycle.Read)
    publication_required?: boolean;

    /** Canonical deployment eligibility; null for an unprotected legacy checkpoint. */
    @visibility(Lifecycle.Read)
    deployment_eligible?: boolean | null;

    /** Training step associated with the checkpoint, when recorded. */
    @visibility(Lifecycle.Read)
    @minValue(0)
    step_number?: int32 | null;

    /** Metrics stored with the checkpoint, retaining their JSON value types. */
    @visibility(Lifecycle.Read)
    metrics?: Record<unknown> | null;
  }

  /** Detailed metadata for a single checkpoint. */
  model FineTuningCheckpointInfo {
    /** Base model from which the checkpoint was created. */
    base_model: string;

    /** Whether the checkpoint contains a LoRA adapter. */
    is_lora: boolean;

    /** LoRA rank of the checkpoint, if applicable. */
    lora_rank?: int32 | null;
  }

  // ─── Request bodies ───────────────────────────────────────────────────────────

  /** A training checkpoint used to initialize a new fine-tuning session. */
  model FineTuningFromCheckpoint {
    /** Identifier of the session containing the source training checkpoint. */
    #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
    @pattern("^[a-zA-Z0-9_-]+$")
    @minLength(1)
    @maxLength(255)
    source_session_id: string;

    /** Identifier of the training checkpoint within the source session. */
    #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
    @pattern("^[a-zA-Z0-9_-]+$")
    @minLength(1)
    @maxLength(255)
    checkpoint_id: string;
  }

  /** Request body for POST /fine_tuning/sessions. */
  @Azure.ClientGenerator.Core.clientName(
    "CreateFineTuningSessionContent",
    "csharp"
  )
  model CreateFineTuningSessionRequest {
    /** Category of session to create. This existing request property is named type on the wire. */
    type: FineTuningSessionType;

    /** Base model to use for the new training session. */
    base_model: string;

    /** Required LoRA adapter configuration, including the adapter rank. */
    lora_config: LoRAConfig;

    /** Caller-provided metadata whose values can be any JSON value. */
    user_metadata?: Record<unknown> | null;

    /** Training checkpoint to load while initializing the session, when provided. */
    from_checkpoint?: FineTuningFromCheckpoint | null;

    /**
     * Training tier. Set this property explicitly to select the tier.
     * If omitted, the service selects the default for the account and available
     * capacity. Explicit tier choices are preserved. No client-side default
     * is applied.
     */
    training_type?: FineTuningTrainingType;
  }

  /**
   * Response from POST /fine_tuning/sessions.
   * Poll the returned request identifier to track session initialization.
   */
  @Azure.ClientGenerator.Core.clientName(
    "CreateFineTuningSessionResult",
    "csharp"
  )
  model CreateFineTuningSessionResponse {
    /** Identifier of the newly created fine-tuning session. */
    @minLength(1)
    session_id: string;

    /** Session category returned for the request, not a response-model identity marker. */
    type: FineTuningSessionType;

    /** Base model used by the session. */
    base_model: string;

    /** LoRA adapter configuration selected for the session. */
    lora_config: LoRAConfig;

    /** Current lifecycle status, which can initially be created or queued. */
    status: FineTuningSessionStatus;

    /** Request identifier used to poll for session initialization. */
    @minLength(1)
    request_id: string;

    /** Informational message associated with session creation, when available. */
    info_message?: string | null;

    /** Warning associated with session creation, when available. */
    warning_message?: string | null;

    /** Caller-provided metadata associated with the session. */
    user_metadata?: Record<unknown> | null;
  }

  /** Inner payload for a forward-backward request. */
  model ForwardBackwardInput {
    /** Training examples to process in this batch. */
    data: FineTuningDatum[];

    /** Loss function to evaluate for the batch. */
    loss_fn: FineTuningLossFn;

    /** Optional hyper-parameters for the selected loss function. */
    loss_fn_config?: LossFnConfig;
  }

  /**
   * Request body for POST /fine_tuning_sessions/{sessionId}/forward_backward.
   * Supply exactly one of forward_backward_input and text_only_input.
   */
  @Azure.ClientGenerator.Core.clientName("ForwardBackwardContent", "csharp")
  model ForwardBackwardRequest {
    /** Batch inputs for the combined forward and backward pass. */
    forward_backward_input?: ForwardBackwardInput | null;

    /** Opaque sample references and scalar advantages for protected text-only training. */
    text_only_input?: FineTuningTextOnlyTrainingInput | null;
  }

  /**
   * Inputs for a forward-only pass without gradient accumulation.
   * Uses the same batch and loss configuration as a forward-backward pass.
   */
  model ForwardInput {
    ...ForwardBackwardInput;
  }

  /** Request body for POST /fine_tuning_sessions/{sessionId}/forward. */
  @Azure.ClientGenerator.Core.clientName("ForwardContent", "csharp")
  model ForwardRequest {
    /** Batch inputs for the forward-only pass. */
    forward_input: ForwardInput;
  }

  /** Request body for POST /fine_tuning_sessions/{sessionId}/optim_step. */
  @Azure.ClientGenerator.Core.clientName("OptimStepContent", "csharp")
  model OptimStepRequest {
    /** Adam optimizer parameters used to apply accumulated gradients. */
    adam_params: AdamParams;
  }

  /** Request body for POST /fine_tuning_sessions/{sessionId}/checkpoint. */
  @Azure.ClientGenerator.Core.clientName("SaveCheckpointContent", "csharp")
  model SaveCheckpointRequest {
    /**
     * User-supplied checkpoint identifier.
     * Alphanumeric plus underscores and hyphens; max 255 characters.
     */
    @pattern("^[a-zA-Z0-9_-]+$")
    @minLength(1)
    @maxLength(255)
    path: string;

    /** Training iteration this checkpoint corresponds to. Optional. */
    #suppress "@azure-tools/typespec-foundry-core/document-numeric-range" "Documentation predates this rule; state the bounds when this property is next revised."
    @minValue(0)
    step_number?: int32;

    /** Per-step evaluation metrics at checkpoint time. Optional. */
    metrics?: Record<unknown>;
  }

  /**
   * Request body for POST /fine_tuning_sessions/{sessionId}/checkpoint_sample.
   * Supply either path or both sampling_session_seq_id and seq_id. The service
   * validates this requirement at runtime.
   */
  @Azure.ClientGenerator.Core.clientName("SaveSamplerWeightsContent", "csharp")
  model SaveSamplerWeightsRequest {
    /** Explicit sampler checkpoint identifier. Required unless both sequence identifiers are supplied. */
    #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
    @pattern("^[a-zA-Z0-9_-]+$")
    @minLength(1)
    @maxLength(255)
    path?: string;

    /** Ordinal of this sampling session within the training run. Required with seq_id when path is omitted. */
    sampling_session_seq_id?: int32;

    /** Training step sequence number. Required with sampling_session_seq_id when path is omitted. */
    seq_id?: int32;

    /** Existing request command tag for saving sampler-compatible weights. If omitted, the service defaults to "save_weights_for_sampler". */
    type?: "save_weights_for_sampler" = "save_weights_for_sampler";
  }

  /**
   * Request body for POST /fine_tuning_sessions/{sessionId}/sample.
   * Supply exactly one of prompt and text_only_input. Text-only mode requires
   * a positive num_samples and does not support prompt log-probabilities,
   * response_format, or caller-selected stopping criteria.
   */
  @Azure.ClientGenerator.Core.clientName("FineTuningSampleContent", "csharp")
  model FineTuningSampleRequest {
    /** Number of independent completions to generate. If omitted, the service defaults to 1. */
    num_samples?: int32 = 1;

    /** Tokenised input prompt. */
    prompt?: FineTuningModelInput | null;

    /** Complete public message history and optional function definitions for text-only sampling. */
    text_only_input?: FineTuningTextOnlySampleInput | null;

    /** Parameters controlling token generation. */
    sampling_params: FineTuningSamplingParams;

    /** Sampling session identifier from a prior sampler-weights save request. */
    sampling_session_id?: string;

    /** Training step index; must match the seq_id used when saving sampler weights. */
    seq_id?: int32;

    /** Whether to return prompt-token log-probabilities in the overall sample result. If omitted, the service defaults to false. */
    prompt_logprobs?: boolean = false;

    /** Number of top-k log-probabilities per prompt token. If omitted, the service defaults to 0. Zero disables this output; maximum 20. */
    @minValue(0)
    @maxValue(20)
    topk_prompt_logprobs?: int32 = 0;
  }

  // ─── Response bodies ──────────────────────────────────────────────────────────

  /** Paginated list of fine-tuning sessions. */
  model FineTuningSessionList {
    /** Sessions returned in the current page. */
    @pageItems
    data: FineTuningSessionSummary[];

    /** Offset, limit, and total count for the requested page. */
    cursor: FineTuningCursor;
  }

  /** List of all checkpoints for a session (no pagination). */
  model FineTuningCheckpointList {
    /** All training and sampler checkpoints for the session, returned in one page. */
    @pageItems
    checkpoints: FineTuningCheckpoint[];
  }

  /** Response from POST /fine_tuning_sessions/{sessionId}/complete. */
  @Azure.ClientGenerator.Core.clientName("FineTuningCompleteResult", "csharp")
  model FineTuningCompleteResponse {
    /** Identifier of the session being unloaded. */
    @minLength(1)
    session_id: string;

    /** Request identifier used to poll for completion of the unload request. */
    @minLength(1)
    request_id: string;
  }

  /** Response from DELETE /fine_tuning_sessions/{sessionId}. */
  @Azure.ClientGenerator.Core.clientName(
    "FineTuningDeleteSessionResult",
    "csharp"
  )
  model FineTuningDeleteSessionResponse {
    /** Identifier of the session targeted for deletion. */
    @minLength(1)
    session_id: string;

    /** Whether the session is marked as deleted. */
    deleted: boolean;
  }

  /** Response from POST /fine_tuning_sessions/{sessionId}/heartbeat. */
  @Azure.ClientGenerator.Core.clientName("FineTuningHeartbeatResult", "csharp")
  model FineTuningHeartbeatResponse {
    /** Identifier of the session whose heartbeat was refreshed, when included by the service. */
    @minLength(1)
    session_id?: string;
  }

  // ─── Sampling output primitives ───────────────────────────────────────────────

  alias FineTuningSampledSequence = Azure.AI.ProjectsInternal.FineTuningSampledSequence;

  /** A public function call with JSON-object-encoded arguments. */
  model FineTuningTextOnlyFunctionCall {
    /** Function name containing 1-64 letters, digits, underscores, or hyphens. */
    @pattern("^[a-zA-Z0-9_-]{1,64}$")
    name: string;

    /** A string encoding a finite JSON object, not private model evidence. */
    arguments: string;
  }

  /** Shared identity of a public tool call. Only the function variant is currently supported. */
  @discriminator("type")
  model FineTuningTextOnlyToolCallBase {
    /** Nonempty identifier without whitespace, unique across the supplied history. Up to 256 characters. */
    @minLength(1)
    @maxLength(256)
    id: string;

    /** Identifies the tool-call variant. */
    type: string;
  }

  /** A public assistant function call with a unique conversation-local identifier. */
  model FineTuningTextOnlyToolCall extends FineTuningTextOnlyToolCallBase {
    /** The supported tool-call kind. */
    type: "function";

    /** Public function name and arguments. */
    function: FineTuningTextOnlyFunctionCall;
  }

  /** Supported roles in the input-only text-only message history. */
  #suppress "@azure-tools/typespec-foundry-core/no-closed-literal-union" "This input-only discriminator accepts exactly the four message roles supported by the text-only service."
  union FineTuningTextOnlyMessageRole {
    /** System instructions. */
    system: "system",

    /** User input. */
    user: "user",

    /** Previous assistant output. */
    assistant: "assistant",

    /** Public function results. */
    tool: "tool",
  }

  /** An editable public message without private tokens or reasoning. */
  @discriminator("role")
  model FineTuningTextOnlyMessage {
    /** Source of this message. */
    role: FineTuningTextOnlyMessageRole;
  }

  /** System instructions in the public text-only history. */
  model FineTuningTextOnlySystemMessage extends FineTuningTextOnlyMessage {
    /** Source of this message. */
    role: FineTuningTextOnlyMessageRole.system;

    /** Public text content. */
    content: string;
  }

  /** User input in the public text-only history. */
  model FineTuningTextOnlyUserMessage extends FineTuningTextOnlyMessage {
    /** Source of this message. */
    role: FineTuningTextOnlyMessageRole.user;

    /** Public text content. */
    content: string;
  }

  /** A public assistant message containing text, function calls, or both. */
  model FineTuningTextOnlyAssistantMessage extends FineTuningTextOnlyMessage {
    /** Source of this message. */
    role: FineTuningTextOnlyMessageRole.assistant;

    /** Public text, required unless at least one tool call is supplied. */
    content?: string | null;

    /** Function calls made by the assistant. */
    tool_calls?: FineTuningTextOnlyToolCall[];
  }

  /** A public function result. */
  model FineTuningTextOnlyToolMessage extends FineTuningTextOnlyMessage {
    /** Source of this message. */
    role: FineTuningTextOnlyMessageRole.tool;

    /** Identifier of the function call that produced this result. Up to 256 characters. */
    @minLength(1)
    @maxLength(256)
    tool_call_id: string;

    /** Public function-result text. */
    content: string;

    /** Function name, required if its preceding call is absent from the history. */
    @pattern("^[a-zA-Z0-9_-]{1,64}$")
    name?: string;
  }

  /** A public function definition whose parameters describe a JSON object. */
  model FineTuningTextOnlyFunctionDefinition {
    /** Function name, unique among the supplied definitions. */
    @pattern("^[a-zA-Z0-9_-]{1,64}$")
    name: string;

    /** Optional public function description. */
    description?: string;

    /** JSON schema with type equal to object. */
    parameters: Record<unknown>;
  }

  /** A public text-only tool definition. Only the function variant is currently supported. */
  @discriminator("type")
  model FineTuningTextOnlyToolBase {
    /** Identifies the tool-definition variant. */
    type: string;
  }

  /** A function available to a public text-only conversation. */
  model FineTuningTextOnlyTool extends FineTuningTextOnlyToolBase {
    /** The supported tool kind. */
    type: "function";

    /** Public function definition. */
    function: FineTuningTextOnlyFunctionDefinition;
  }

  /** Supported reasoning effort for model-specific protected text-only sampling. */
  #suppress "@azure-tools/typespec-foundry-core/no-closed-literal-union" "The protected text-only service rejects unsupported reasoning-effort labels; unknown labels are not part of this gated input contract."
  union FineTuningTextOnlyReasoningEffort {
    /** Use low reasoning effort. */
    low: "low",

    /** Use medium reasoning effort. */
    medium: "medium",

    /** Use high reasoning effort. */
    high: "high",
  }

  /** Complete public input for opt-in text-only sampling. */
  model FineTuningTextOnlySampleInput {
    /** Ordered public history. Only system, user, assistant, and tool roles are supported. */
    @minItems(1)
    messages: FineTuningTextOnlyMessage[];

    /** Optional public function definitions. */
    tools?: FineTuningTextOnlyTool[];

    /** Model-specific reasoning effort. Omission or null leaves the model codec's default unchanged. */
    #suppress "@azure-tools/typespec-foundry-core/no-closed-literal-union" "This nullable protected input accepts only the service's supported labels; null preserves the model codec default."
    reasoning_effort?: FineTuningTextOnlyReasoningEffort | null;
  }

  /** One opaque sample reference and its finite scalar training advantage. */
  model FineTuningTextOnlyTrainingSample {
    /** Opaque server locator, not an authorization credential. References in one batch must be unique. */
    @minLength(1)
    sample_ref: string;

    /** Finite scalar advantage assigned to this exact generated sample. */
    advantage: float64;
  }

  /** Supported loss functions for opaque-reference training. */
  #suppress "@azure-tools/typespec-foundry-core/no-closed-literal-union" "The text-only service rejects loss functions outside this closed set."
  union FineTuningTextOnlyLossFn {
    /** Importance-sampling policy-gradient loss. */
    importance_sampling: "importance_sampling",

    /** Experimental sum-reduced upper-only token-level truncated importance sampling. */
    tis: "tis",

    /** Proximal policy optimization. */
    ppo: "ppo",

    /** Clipped importance-sampled policy optimization. */
    cispo: "cispo",

    /** Soft adaptive policy optimization. */
    sapo: "sapo",
  }

  /** Reference-based training input. Token batches must not accompany this input. */
  model FineTuningTextOnlyTrainingInput {
    /** Exact generated samples to train on. */
    @minItems(1)
    samples: FineTuningTextOnlyTrainingSample[];

    /** Supported reference loss function. If omitted, the service defaults to importance_sampling. */
    loss_fn?: FineTuningTextOnlyLossFn = "importance_sampling";

    /** Optional configuration for the selected reference loss function. */
    loss_fn_config?: Record<unknown> | null;
  }

  /** Metadata for one version-bound file in an authorized staged checkpoint copy. */
  model FineTuningCheckpointDownloadFile {
    /** Opaque generation-bound file identifier. */
    @pattern("^[0-9a-f]{64}$")
    file_id: string;

    /** Portable relative filename within the checkpoint, never an absolute or traversal path. */
    filename: string;

    /** Exact file size in bytes. */
    @minValue(0)
    size_bytes: int64;

    /** Strong entity tag required as If-Match when reading this exact file generation. */
    etag: string;

    /** Request-relative API locator resolved against the successful preparation URL, not a storage URL. */
    download_url: string;
  }

  /** Supported checkpoint preparation states. */
  union FineTuningCheckpointDownloadStatus {
    string,

    /** The checkpoint copy is still being prepared. */
    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    pending: "Pending",

    /** Preparation succeeded and produced the file inventory. */
    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    succeeded: "Succeeded",

    /** Preparation failed without delivering files. */
    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    failed: "Failed",
  }

  /**
   * Checkpoint preparation response. HTTP 202 is used only for Pending.
   * HTTP 200 reports Succeeded with files, or Failed without an inventory.
   */
  @Azure.ClientGenerator.Core.clientName(
    "FineTuningCheckpointDownloadResult",
    "csharp"
  )
  model FineTuningCheckpointDownloadResponse {
    /** Current preparation state. */
    status: FineTuningCheckpointDownloadStatus;

    /** Complete version-bound file inventory, present only after successful preparation. */
    @minItems(1)
    files?: FineTuningCheckpointDownloadFile[];
  }
}
