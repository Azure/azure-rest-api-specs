import "./managed-runtime-models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Azure.AI.Projects;

const ManagedAgentsRequiredPreviews = #{
  required_previews: #[AgentDefinitionOptInKeys.managed_agents_v1_preview],
};

const ManagedAgentsConditionalPreviews = #{
  conditional_previews: #[AgentDefinitionOptInKeys.managed_agents_v1_preview],
};

/**
 * The complete Managed definition, using the existing Agent definition base.
 * Inline Sessions do not accept the version-only definition_source property.
 * Only settings supported by the Managed harness are exposed.
 */
@extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
model ManagedAgentDefinition extends AgentDefinition {
  /** The definition kind. */
  kind: AgentKind.managed;

  /** A model deployment compatible with the selected harness. */
  `model`?: string;

  /** Typed harness-specific configuration. Private preview supports Microsoft Copilot. */
  harness: ManagedMicrosoftCopilotHarness;

  /** Instructions supplied to the harness. */
  instructions?: string;

  /** Shared reasoning settings, validated against the selected model and harness. Must be a JSON object when supplied, not null. When omitted, the selected model's default reasoning effort is used. */
  reasoning?: ManagedAgentReasoning;

  /** Subagent settings. Enabling subagents requires the service's multi-agent feature flag. Omission or null disables subagents. */
  multi_agent?: MultiAgent | null;

  /** Complete typed tool declarations. Toolbox access uses the existing MCP tool. */
  tools?: OpenAI.Tool[];

  /** Authorized versioned Foundry Skill references. */
  skills?: SkillReference[];
}

/** The complete Managed definition with the source declaration used only by saved versions. */
@extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
model ManagedAgentVersionDefinition {
  ...OmitProperties<ManagedAgentDefinition, "kind">;

  /** The definition kind, without adding a second Managed subtype to AgentDefinition. */
  kind: AgentKind.managed;

  /** The version supplies the full definition. Omission selects agent source. */
  definition_source?: "agent" = "agent";
}

/** A Managed version that requires a complete inline definition on every Session. No executable defaults are accepted. */
@extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
model ManagedAgentSessionSourceDefinition {
  /** The definition kind. */
  kind: AgentKind.managed;

  /** Every Session supplies its complete executable definition. */
  definition_source: "session";
}

/** The Managed Microsoft Copilot harness. Its discriminator matches the current Prompt preview; the definition kind and contract remain distinct. */
model ManagedMicrosoftCopilotHarness {
  /** The harness discriminator. */
  type: "microsoft_copilot_preview";
}

/** Reasoning settings supported by the selected model and Managed harness. */
model ManagedAgentReasoning {
  /** Model-specific effort name. Null uses the model's default. Omission uses that default at creation and keeps the current value on update. Unsupported values are rejected. */
  effort?: string | null;

  /** Reasoning-summary detail. Null selects concise. Omission selects concise at creation and keeps the current value on update. */
  summary?: ManagedAgentReasoningSummary | null;
}

/** Reasoning-summary modes supported by the Managed harness. */
union ManagedAgentReasoningSummary {
  /** Do not return reasoning summaries. */
  none: "none",

  /** Return concise reasoning summaries. */
  concise: "concise",

  /** Request detailed reasoning summaries. */
  detailed: "detailed",
}

/** Shared subagent configuration. Unsupported modes or limits must be rejected. */
model MultiAgent {
  /** Whether subagents are enabled within the caller's authorized tools and resources. */
  enabled: boolean;

  /** Maximum concurrent subagents. Defaults to four when subagents are enabled. */
  @minValue(1)
  @maxValue(8)
  max_concurrent_subagents?: int32 = 4;
}

/** Supported private-preview platform Environment allocation modes. */
union PlatformEnvironmentMode {
  /** Start preparing the platform Environment at Session creation. Creation success does not guarantee that the Environment is ready. */
  always: "always",

  /** Prepare the platform Environment on demand. */
  on_demand: "on_demand",

  /** Never allocate an Environment. Environment-dependent tools and Session file operations are unavailable. */
  `never`: "never",
}

/** Common discriminator for Session Environment selection. */
model PlatformEnvironmentBase {
  /** The Environment type. */
  type: string;
}

/** A Session-level Environment selector, separate from live allocation state. */
@discriminated(#{ envelope: "none", discriminatorPropertyName: "type" })
union PlatformEnvironment extends PlatformEnvironmentBase {
  managed: ManagedPlatformEnvironment,
}

/** Selects a platform-provided Environment. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
@example(#{ type: "managed", provisioning_mode: "never" })
model ManagedPlatformEnvironment extends PlatformEnvironmentBase {
  /** Use the platform-provided Environment. */
  type: "managed";

  /** Allocation mode. Omission selects on_demand. Use never to disable Environment allocation. */
  provisioning_mode?: PlatformEnvironmentMode = "on_demand";
}

/** Content accepted in initial user messages, subject to model and harness support. */
@discriminator("type")
model SessionInputContent {
  /** The content discriminator. */
  type: string;
}

/** Text content in an initial user message. */
model SessionInputText extends SessionInputContent {
  /** The content discriminator. */
  type: "input_text";

  /** The user-supplied text. */
  text: string;
}

/** Image content in an initial user message. */
model SessionInputImage extends SessionInputContent {
  /** The content discriminator. */
  type: "input_image";

  /** The image URL or data URI. */
  image_url: string;
}

/** An initial user message. */
model SessionInputMessage {
  /** The input-item discriminator. */
  type: "message" = "message";

  /** The message author. */
  role: "user";

  /** The message content. */
  content: SessionInputContent[];
}

/** Initial input for a Managed Session. */
#suppress "@azure-tools/typespec-client-generator-core/use-union-hierarchy" "The selected input accepts either a string or a message array, not variants with a shared model base."
union SessionInput {
  string,
  SessionInputMessage[],
}

/** Creates a Managed Session for the route Agent. The service generates the Session ID; caller-supplied id and agent_session_id are rejected. */
@extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
model SessionCreateConfig {
  /** The version of the route Agent to use. It must not be empty or whitespace-only. Omit it or use null to select the latest version. */
  @pattern("\\S")
  agent_version?: string | null;

  /** Optional metadata echoed in the Session response. It does not select the agent version. */
  version_indicator?: VersionRefIndicator;

  /** Required if the selected version is session-source and rejected if it is agent-source. No definition_source, partial override or merge is accepted here. */
  agent_definition?: ManagedAgentDefinition;

  /** Optional Environment selection. Omission selects a managed Environment with on_demand provisioning. To disable allocation, use type managed with provisioning_mode never. */
  environment?: PlatformEnvironment;

  /** Optional initial input. Omission submits no work. Supplied input waits for required identity and Environment readiness. */
  input?: SessionInput;

  /** Set to url to let a sign-in wait for an elicitation_result in the same turn. If omitted, the sign-in item is incomplete and the tool call fails with sign_in_required. The user can sign in and ask again. */
  elicitation?: "url";

  /** Descriptive Session labels, not copied version metadata or permission grants. */
  metadata?: Record<string>;
}

/** Mutable Managed Session settings. At least one model, reasoning effort, reasoning summary, tools or multi_agent value must be supplied. */
model SessionAgentConfigurationUpdate {
  /** A model deployment permitted by the project and compatible with the Session's harness. Omission keeps the current model; null is not accepted. */
  `model`?: string;

  /** Merge supplied reasoning fields into the current settings. Omitted fields are unchanged; null effort or summary resets that field to its default. The reasoning object itself cannot be null. */
  reasoning?: ManagedAgentReasoning;

  /** Replace the complete tool list, using the same validation and authorization as creation. Null or an empty array removes all tools; omission keeps the current tools. */
  tools?: OpenAI.Tool[] | null;

  /** Replace the complete subagent configuration. Null disables subagents; omission keeps the current configuration. Enabling subagents requires the service's multi-agent feature flag. */
  multi_agent?: MultiAgent | null;
}

/** Updates only mutable settings of an existing Managed Session. Instructions, skills, harness, Environment and other creation fields cannot be changed. */
@extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
@example(#{
  agent_definition: #{
    `model`: "gpt-5",
    reasoning: #{ effort: "high" },
    tools: #[],
  },
})
@example(#{
  agent_definition: #{
    reasoning: #{ effort: null, summary: null },
    tools: null,
    multi_agent: null,
  },
})
model SessionUpdateConfig {
  /** The required settings update. At least one mutable field is required. The retired agent field and a null agent_definition are not accepted. */
  agent_definition: SessionAgentConfigurationUpdate;
}

/** The effective runtime configuration returned in a Managed Session's agent_definition field, without a definition kind. */
model SessionAgentConfiguration {
  /** The configuration revision. */
  revision: int64;

  /** A model deployment compatible with the selected harness. */
  `model`: ManagedAgentDefinition.`model`::type;

  ...PickProperties<ManagedAgentDefinition, "harness" | "instructions">;

  /** The effective reasoning settings. */
  reasoning: ManagedAgentReasoning;

  /** The selected Foundry skills. */
  skills: SkillReference[];

  /** The configured tool declarations. */
  tools: OpenAI.Tool[];

  /** Subagent settings, present only when enabled. */
  multi_agent?: MultiAgent;
}

/** Managed Session work states. Deleted Sessions return 404 rather than a deleted state. */
union SessionStatus {
  string,

  /** No turn is currently running. */
  idle: "idle",

  /** A turn is in progress. */
  in_progress: "in_progress",

  /** Client action is required before execution can continue. */
  requires_action: "requires_action",

  /** The Session failed. */
  failed: "failed",
}

/** Committed positions reported by a Session snapshot. These are not event replay cursors. */
model SessionWatermarks {
  /** Committed event position. */
  event_seq: int64;

  /** Committed item position. */
  item_seq: int64;

  /** Committed turn position. */
  turn_sequence: int64;
}

/** A failure that makes a Session read-only. */
model SessionError {
  ...SessionTurnError;

  /** Whether the failed operation can be retried. */
  retryable: boolean;
}

/** A Managed Session, returned by creation even when Environment preparation or a turn is still in progress. */
@extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
model Session {
  /** Service-generated opaque Session ID used unchanged as the existing session_id route parameter. Callers cannot select or reuse this ID at creation. */
  agent_session_id: string;

  /** The owning Agent's project-local name, when recorded. */
  agent_name?: string;

  /** The runtime configuration is stored inline in the Session. */
  definition_origin: "inline";

  /** The effective runtime configuration. */
  agent_definition: SessionAgentConfiguration;

  /** The version indicator supplied at creation, or null when none was supplied. This is not a resolved version reference. */
  version_indicator: VersionRefIndicator | null;

  /** The model profile used by the Session. */
  model_profile_id: string;

  /** The current state, independent of Environment allocation state. */
  status: SessionStatus;

  /** The active root turn, or null when no turn is active. */
  active_turn_id: string | null;

  /** The items that wait for the caller: customer-function tool calls, approvals, and elicitations. They have the same shape as in the items list. Present when the Session is requires_action. */
  required_actions?: SessionItem[];

  /** Environment selection and current state. */
  environment: SessionEnvironmentState;

  /** The committed positions represented by this snapshot. */
  watermarks: SessionWatermarks;

  /** Total usage from completed root turns, including their subagent usage. */
  usage: SessionTokenUsage;

  /** The generation of the runtime that most recently claimed the Session. */
  runtime_generation?: int64;

  /** The configured runtime idle timeout in seconds. */
  idle_timeout_seconds?: int64;

  /** Admission receipt for input submitted with Session creation. */
  input_receipt?: SessionEventReceipt;

  /** Failure details when the Session cannot be restored. */
  error?: SessionError;

  /** The Unix timestamp in seconds when the Session was created. */
  @encode("unixTimestamp", int64)
  @visibility(Lifecycle.Read)
  created_at: FoundryTimestamp;

  /** The Unix timestamp in seconds when the Session was last accessed. */
  @encode("unixTimestamp", int64)
  @visibility(Lifecycle.Read)
  last_accessed_at: FoundryTimestamp;

  /** The Unix timestamp in seconds when an idle or failed Session becomes eligible for cleanup. Active turns are not swept. */
  @encode("unixTimestamp", int64)
  @visibility(Lifecycle.Read)
  expires_at: FoundryTimestamp;
}

/** A Managed Session list entry. Use GET Session for configuration, status, Environment and usage. */
@extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
@example(#{
  agent_session_id: "ses_example",
  agent_name: "release-notes",
  created_at: FoundryTimestamp.fromISO("2026-11-05T18:00:00Z"),
  last_accessed_at: null,
  expires_at: null,
})
model SessionSummary {
  ...PickProperties<Session, "agent_session_id" | "created_at">;

  /** The owning Agent's project-local name. */
  agent_name: string;

  /** Last activity as Unix seconds, or null when the activity record is unavailable. */
  @encode("unixTimestamp", int64)
  @visibility(Lifecycle.Read)
  last_accessed_at: FoundryTimestamp | null;

  /** Cleanup eligibility as Unix seconds, or null when the activity record is unavailable. */
  @encode("unixTimestamp", int64)
  @visibility(Lifecycle.Read)
  expires_at: FoundryTimestamp | null;
}

/** A page of Managed Session resources, with null cursors for an empty page. */
model SessionPagedResult<T> {
  /** The list object type. */
  object: "list";

  /** The requested items. */
  @pageItems
  data: T[];

  /** The first item identifier, or null when the page is empty. */
  first_id: string | null;

  /** The last item identifier, or null when the page is empty. */
  @continuationToken
  last_id: string | null;

  /** Whether another page is available. */
  has_more: boolean;
}

/** Hosted lists contain their existing resources; Managed lists contain summaries. */
#suppress "@azure-tools/typespec-client-generator-core/use-union-hierarchy" "The route Agent selects Hosted resources or Managed summaries without a wire discriminator."
union AgentSessionListItem {
  AgentSessionResource,
  SessionSummary,
}

/** Shared Session pagination. Managed-only envelope fields are optional to preserve Hosted responses. */
model AgentSessionList {
  ...OmitProperties<
    SessionPagedResult<AgentSessionListItem>,
    "object" | "first_id" | "last_id"
  >;
  ...OptionalProperties<PickProperties<
    SessionPagedResult<AgentSessionListItem>,
    "object" | "first_id" | "last_id"
  >>;
}

/** Existing Agent definitions and the two Managed version definition shapes. definition_source is Managed-version-only. */
#suppress "@azure-tools/typespec-client-generator-core/use-union-hierarchy" "The source-only variant must not inherit executable fields; preserve the existing AgentDefinition hierarchy and omitted agent-source discriminator."
union AgentVersionDefinition {
  AgentDefinition,
  ManagedAgentVersionDefinition,
  ManagedAgentSessionSourceDefinition,
}

/** The existing Hosted response or the Managed response selected by the owning Agent's definition kind. */
#suppress "@azure-tools/typespec-client-generator-core/use-union-hierarchy" "Hosted and Managed have different existing resource shapes; the route Agent selects them without a new wire discriminator or Hosted base-model change."
union AgentSession {
  AgentSessionResource,
  Session,
}

/** The request shape selected by the owning Agent's definition kind. */
#suppress "@azure-tools/typespec-client-generator-core/use-union-hierarchy" "The route Agent selects Hosted or Managed validation without a new wire discriminator or a change to the Hosted model hierarchy."
union AgentSessionCreateContent {
  CreateAgentSessionRequest,
  SessionCreateConfig,
}

/** The existing 201 Session-create response with the Hosted or Managed body. */
model CreatedAgentSession {
  ...CreatedResponse;

  /** The created Session, not a provisioning job. */
  @body body: AgentSession;
}
