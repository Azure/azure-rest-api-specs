import "../openai/responses/models.tsp";
import "../common/servicepatterns.tsp";
import "../skills/models.tsp";
import "../agents-egress-credential-rules/models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

#suppress "@azure-tools/typespec-azure-core/friendly-name" "Explicit names preserve existing preview schemas after moving v1-unreachable types outside the service namespace."
namespace Azure.AI.ProjectsInternal {
  using Azure.AI.Projects;

  union AgentObjectType {
    agent: "agent",
    agentVersion: "agent.version",
    agentDeleted: "agent.deleted",
    agentVersionDeleted: "agent.version.deleted",
    agentContainer: "agent.container",
  }

  model ToolArgumentBinding {
    @doc("The name of the tool to participate in the argument binding. If not provided, then all tools with matching arguments will participate in binding.")
    tool_name?: string;

    @doc("The name of the argument within the tool.")
    argument_name: string;
  }

  /** The type of logs to stream from a container. */
  @friendlyName("ContainerLogKind")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[
        AgentDefinitionOptInKeys.container_agents_v1_preview
      ],
    }
  )
  union ContainerLogKind {
    /** Console logs from the container. */
    console: "console",

    /** System logs from the container. */
    system: "system",
  }
}

namespace Azure.AI.Projects {
  const AllConditionalAgentDefinitionPreviews = #{
    conditional_previews: #[
      AgentDefinitionOptInKeys.a2a_agents_v1_preview,
      AgentDefinitionOptInKeys.workflow_agents_v1_preview,
      AgentDefinitionOptInKeys.voice_agents_v1_preview,
      AgentDefinitionOptInKeys.draft_agents_v1_preview,
      AgentDefinitionOptInKeys.digital_worker_v1_preview,
      AgentDefinitionOptInKeys.github_copilot_v1_preview,
      AgentDefinitionOptInKeys.skills_v1_preview,
      AgentDefinitionOptInKeys.microsoft_copilot_v1_preview
    ],
  };

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  model CreateAgentVersionRequest {
    ...MetadataPropertyForRequest;

    #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
    @doc("A human-readable description of the agent.")
    @maxLength(512)
    description?: string;

    @doc("The agent definition. This can be a prompt, workflow, hosted, external, or voice agent definition.")
    @extension("x-ms-foundry-meta", AllConditionalAgentDefinitionPreviews)
    definition: AgentDefinition;

    @doc("The blueprint reference for the agent.")
    blueprint_reference?: AgentBlueprintReference;

    @doc("(Preview) The type of digital worker (previously known as `autopilot`). If omitted, it is not a digital worker.")
    @extension(
      "x-ms-foundry-meta",
      #{
        conditional_previews: #[
          AgentDefinitionOptInKeys.digital_worker_v1_preview
        ],
      }
    )
    digital_worker_type?: DigitalWorkerType;

    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @doc("(Preview) Whether this agent version is a draft (candidate) rather than a release. The service defaults to `false` if a value is not specified by the caller. Draft versions are recorded but excluded from default 'latest' resolution and are not auto-promoted.")
    @extension(
      "x-ms-foundry-meta",
      #{
        conditional_previews: #[
          AgentDefinitionOptInKeys.draft_agents_v1_preview
        ],
      }
    )
    draft?: boolean = false;
  }

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  model CreateAgentVersionFromManifestRequest {
    ...MetadataPropertyForRequest;

    #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
    @doc("A human-readable description of the agent.")
    @maxLength(512)
    description?: string;

    @doc("The manifest ID to import the agent version from.")
    manifest_id: string;

    @doc("The inputs to the manifest that will result in a fully materialized Agent.")
    parameter_values: Record<unknown>;
  }

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  model CreateAgentFromManifestRequest {
    @doc("""
      The unique name that identifies the agent. Name can be used to retrieve/update/delete the agent.
      - Must start and end with alphanumeric characters,
      - Can contain hyphens in the middle
      - Must not exceed 63 characters.
      """)
    @maxLength(63)
    name: string;

    ...CreateAgentVersionFromManifestRequest;
  }

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  model UpdateAgentFromManifestRequest {
    ...CreateAgentVersionFromManifestRequest;
  }

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  @extension("x-ms-foundry-meta", AllConditionalAgentDefinitionPreviews)
  model CreateAgentRequest {
    @doc("""
      The unique name that identifies the agent. Name can be used to retrieve/update/delete the agent.
      - Must start and end with alphanumeric characters,
      - Can contain hyphens in the middle
      - Must not exceed 63 characters.
      """)
    @maxLength(63)
    name: string;

    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @doc("The initial operational state of the agent. Defaults to 'enabled' if not specified.")
    state?: AgentState = AgentState.enabled;

    ...CreateAgentVersionRequest;

    @doc("An optional endpoint configuration. If not specified, a default endpoint configuration will be set for the agent")
    agent_endpoint?: AgentEndpointConfig;

    @doc("Optional agent card for the agent")
    agent_card?: AgentCard;
  }

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  @extension("x-ms-foundry-meta", AllConditionalAgentDefinitionPreviews)
  model UpdateAgentRequest {
    ...OmitProperties<
      CreateAgentVersionRequest,
      "draft" | "digital_worker_type"
    >;
  }

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  model PatchAgentRequest {
    @doc("The endpoint configuration for the agent")
    agent_endpoint?: AgentEndpointConfig;

    @doc("Optional agent card for the agent")
    agent_card?: AgentCard;
  }

  alias AgentObjectType = Azure.AI.ProjectsInternal.AgentObjectType;

  @doc("The operational state of an agent.")
  union AgentState {
    string,

    @doc("Agent endpoint accepts requests. This is the default state on creation.")
    enabled: "enabled",

    @doc("Agent endpoint rejects all requests.")
    disabled: "disabled",
  }

  @doc("Indicates the source of an agent's operational state. Empty when the state is not derived from a specific source.")
  union AgentStateSource {
    string,

    @doc("The state is derived from the agent's instance identity.")
    agent_instance_identity: "agent_instance_identity",

    @doc("The state is derived from the agent's blueprint.")
    agent_blueprint: "agent_blueprint",
  }

  model AgentObject {
    #suppress "@azure-tools/typespec-foundry-core/no-object-marker" "Back compat: Existing object property; removing it would break clients."
    @doc("The object type, which is always 'agent'.")
    object: AgentObjectType.agent;

    @doc("The unique identifier of the agent.")
    id: string;

    #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
    @doc("The name of the agent.")
    @maxLength(63)
    name: string;

    @doc("The operational state of the agent. Controls whether the agent endpoint accepts or rejects requests.")
    @visibility(Lifecycle.Read)
    state: AgentState;

    @doc("The administrative configuration state of the agent. This reflects whether the agent was explicitly enabled or disabled, independently of identity-derived operational state.")
    @visibility(Lifecycle.Read)
    configuration_state: AgentState;

    @doc("The source of the agent's operational state. When the agent is disabled, indicates where the disabled state originates from. Empty when not derived from a specific source.")
    @visibility(Lifecycle.Read)
    state_source?: AgentStateSource;

    #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Type kept for backward compatibility"
    @doc("The latest version of the agent.")
    versions: {
      latest: AgentVersionObject;
    };

    @doc("The endpoint configuration for the agent")
    agent_endpoint?: AgentEndpointConfig;

    @doc("(Preview) The type of digital worker (previously known as `autopilot`). If omitted, it is not a digital worker.")
    @extension(
      "x-ms-foundry-meta",
      #{
        conditional_previews: #[
          AgentDefinitionOptInKeys.digital_worker_v1_preview
        ],
      }
    )
    digital_worker_type?: DigitalWorkerType;

    @doc("The instance identity of the agent")
    @visibility(Lifecycle.Read)
    instance_identity?: AgentIdentity;

    @doc("The blueprint for the agent")
    @visibility(Lifecycle.Read)
    blueprint?: AgentIdentity;

    @doc("The blueprint for the agent")
    @visibility(Lifecycle.Read)
    blueprint_reference?: AgentBlueprintReference;

    agent_card?: AgentCard;
  }

  model AgentVersionObject {
    ...MetadataPropertyForResponse;

    #suppress "@azure-tools/typespec-foundry-core/no-object-marker" "Back compat: Existing object property; removing it would break clients."
    @doc("The object type, which is always 'agent.version'.")
    object: AgentObjectType.agentVersion;

    @doc("The unique identifier of the agent version.")
    id: string;

    #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
    @doc("The name of the agent. Name can be used to retrieve/update/delete the agent.")
    @maxLength(256)
    name: string;

    @doc("The version identifier of the agent. Agents are immutable and every update creates a new version while keeping the name same.")
    version: string;

    #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
    @doc("A human-readable description of the agent.")
    @maxLength(512)
    description?: string;

    @doc("The Unix timestamp (seconds) when the agent was created.")
    created_at: FoundryTimestamp;

    definition: AgentDefinition;

    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @doc("Whether this agent version is a draft (candidate) rather than a release. Draft versions are recorded but excluded from default 'latest' resolution and are not auto-promoted. Defaults to false.")
    @extension(
      "x-ms-foundry-meta",
      #{
        conditional_previews: #[
          AgentDefinitionOptInKeys.draft_agents_v1_preview
        ],
      }
    )
    draft?: boolean = false;

    @doc("The provisioning status of the agent version. Defaults to 'active' for non-hosted agents. For hosted agents, reflects infrastructure readiness.")
    status?: AgentVersionStatus;

    @removed(Versions.v1)
    @doc("Error details if the agent version provisioning failed.")
    error?: ApiError;

    @doc("The instance identity of the agent")
    @visibility(Lifecycle.Read)
    instance_identity?: AgentIdentity;

    @doc("The blueprint for the agent")
    @visibility(Lifecycle.Read)
    blueprint?: AgentIdentity;

    @doc("The blueprint for the agent")
    @visibility(Lifecycle.Read)
    blueprint_reference?: AgentBlueprintReference;

    @doc("The unique GUID identifier of the agent.")
    @visibility(Lifecycle.Read)
    agent_guid?: string;
  }

  #suppress "@azure-tools/typespec-foundry-core/extensible-output-union" "Back compat: Existing closed union; adding a string variant would change generated SDK types."
  @doc("The provisioning status of an agent version.")
  union AgentVersionStatus {
    @doc("The agent version is being provisioned.")
    creating: "creating",

    @doc("The agent version is active and ready to serve requests.")
    active: "active",

    @doc("The agent version provisioning failed.")
    failed: "failed",

    @doc("The agent version is being deleted.")
    deleting: "deleting",

    @doc("The agent version has been deleted.")
    deleted: "deleted",
  }

  union AgentEndpointProtocol {
    string,
    activity: "activity",
    responses: "responses",
    a2a: "a2a",
    mcp: "mcp",
    invocations: "invocations",
    voice: "voice",

    @doc("WebSocket-based protocol for hosted voice and real-time streaming agents.")
    invocations_ws: "invocations_ws",

    @doc("Text conversation protocol for a hosted agent used by Voice Live Bridge. Declare version `1.0.0`; audio transport remains outside this protocol.")
    voice_conversation_engine: "voice_conversation_engine",
  }

  union AgentKind {
    string,
    prompt: "prompt",
    hosted: "hosted",
    workflow: "workflow",
    external: "external",
    voice: "voice",

    @removed(Versions.v1)
    container_app: "container_app",
  }

  @doc("The type of digital worker.")
  union DigitalWorkerType {
    string,

    @doc("A Microsoft 365 digital worker.")
    m365: "m365",
  }

  @doc("Configuration for Responsible AI (RAI) content filtering and safety features.")
  model RaiConfig {
    @doc("The name of the RAI policy to apply.")
    rai_policy_name: string;

    @doc("""
      Author-declared configuration telling the platform where user/agent text lives in the
      agent-defined invocations request/response bodies, so content-safety guardrails can extract
      and moderate it. Optional; a rai_config without it leaves the invocations path without
      content-safety moderation.
      """)
    invocations_moderation?: RaiInvocationModeration;
  }

  @doc("How an invocations request/response body is parsed to locate text for content-safety moderation.")
  union RaiInvocationContentType {
    string,

    @doc("Parse the body as JSON and evaluate the declared paths/selectors.")
    json: "json",

    @doc("Treat the whole (size-capped) body as text; paths/selectors are ignored.")
    text: "text",
  }

  @doc("Author-declared response shape for the invocations protocol.")
  union RaiInvocationMode {
    string,

    @doc("Non-streaming response body.")
    non_streaming: "non_streaming",

    @doc("Streaming response body.")
    streaming: "streaming",

    @doc("Both non-streaming and streaming response bodies.")
    both: "both",
  }

  @doc("An SSE event-type to text-field selector for streaming invocation output.")
  model RaiSseTextSelector {
    @doc("The SSE event `type` value that carries text.")
    event_type: string;

    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @doc("The field on a matched event holding the text delta. When omitted, the service defaults to `delta`.")
    text_field?: string = "delta";
  }

  @doc("Declares where request/response text lives so content-safety guardrails can extract it.")
  model RaiInvocationModeration {
    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @doc("How the REQUEST body is parsed. When omitted, the service defaults to `json`.")
    input_content_type?: RaiInvocationContentType = RaiInvocationContentType.json;

    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @doc("How the RESPONSE body is parsed. When omitted, the service defaults to `json`.")
    output_content_type?: RaiInvocationContentType = RaiInvocationContentType.json;

    @doc("Author-declared response shape; drives which output gate runs and which fields are required.")
    response_mode: RaiInvocationMode;

    @doc("Path(s) to user text in the REQUEST body. Required when input_content_type is `json`.")
    input_paths?: string[];

    @doc("Path(s) to agent text in a NON-STREAMING response body. Required when response_mode is non_streaming/both and output_content_type is `json`.")
    output_paths?: string[];

    @doc("One SSE event->field selector per event type carrying text. Required when response_mode is streaming/both and output_content_type is `json`.")
    stream_selectors?: RaiSseTextSelector[];
  }

  @discriminator("kind")
  model AgentDefinition {
    kind: AgentKind;

    @doc("Configuration for Responsible AI (RAI) content filtering and safety features.")
    rai_config?: RaiConfig;
  }

  @doc("The prompt agent definition")
  model PromptAgentDefinition extends AgentDefinition {
    kind: AgentKind.prompt;

    @doc("The managed runtime and agent loop used to execute this prompt agent.")
    @extension(
      "x-ms-foundry-meta",
      #{
        conditional_previews: #[
          AgentDefinitionOptInKeys.github_copilot_v1_preview,
          AgentDefinitionOptInKeys.microsoft_copilot_v1_preview
        ],
      }
    )
    harness?: AgentHarness;

    @doc("The model deployment to use for this agent.")
    `model`: string;

    @doc("A system (or developer) message inserted into the model's context.")
    instructions?: string | null;

    @doc("The Foundry skills available to this prompt agent. An omitted skill version is resolved and pinned when the agent version is created.")
    @extension(
      "x-ms-foundry-meta",
      #{ required_previews: #[AgentDefinitionOptInKeys.skills_v1_preview] }
    )
    skills?: SkillReference[];

    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @doc("""
      What sampling temperature to use, between 0 and 2. Higher values like 0.8 will make the output more random, while lower values like 0.2 will make it more focused and deterministic.
      We generally recommend altering this or `top_p` but not both. Defaults to `1`.
      """)
    @minValue(0)
    @maxValue(2)
    temperature?: float32 | null = 1;

    #suppress "@azure-tools/typespec-foundry-core/document-numeric-range" "Documentation predates this rule; state the bounds when this property is next revised."
    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @doc("""
      An alternative to sampling with temperature, called nucleus sampling,
      where the model considers the results of the tokens with top_p probability
      mass. So 0.1 means only the tokens comprising the top 10% probability mass
      are considered. We generally recommend altering this or `temperature` but not both.
      Defaults to `1`.
      """)
    @minValue(0)
    @maxValue(1)
    top_p?: float32 | null = 1;

    reasoning?: OpenAI.Reasoning | null;

    @doc("""
      An array of tools the model may call while generating a response. You
      can specify which tool to use by setting the `tool_choice` parameter.
      """)
    tools?: OpenAI.Tool[];

    #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" ""
    @doc("""
      How the model should select which tool (or tools) to use when generating a response.
      See the `tools` parameter to see how to specify which tools the model can call.
      """)
    tool_choice?: string | OpenAI.ToolChoiceParam;

    /**
     * Configuration options for a text response from the model. Can be plain text or structured JSON data.
     */
    text?: PromptAgentDefinitionTextOptions;

    @doc("Set of structured inputs that can participate in prompt template substitution or tool argument bindings.")
    structured_inputs?: Record<StructuredInputDefinition>;
  }

  @doc("A managed runtime and agent loop used to execute a prompt agent.")
  @extension(
    "x-ms-foundry-meta",
    #{
      conditional_previews: #[
        AgentDefinitionOptInKeys.github_copilot_v1_preview,
        AgentDefinitionOptInKeys.microsoft_copilot_v1_preview
      ],
    }
  )
  @discriminator("type")
  model AgentHarness {
    @doc("The type of managed harness.")
    type: string;
  }

  @doc("The Microsoft Copilot managed harness for prompt agents.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[
        AgentDefinitionOptInKeys.microsoft_copilot_v1_preview
      ],
    }
  )
  model MicrosoftCopilotHarness extends AgentHarness {
    @doc("The type of managed harness. Always `microsoft_copilot_preview`.")
    type: "microsoft_copilot_preview";
  }

  @doc("The legacy GitHub Copilot managed harness retained for compatibility. Use `MicrosoftCopilotHarness` for new prompt agents.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[AgentDefinitionOptInKeys.github_copilot_v1_preview],
    }
  )
  model GitHubCopilotHarness extends AgentHarness {
    @doc("The legacy type of managed harness. Always `github_copilot_preview`; use `microsoft_copilot_preview` for new prompt agents.")
    type: "github_copilot_preview";
  }

  @doc("A reference to a versioned Foundry skill.")
  @extension(
    "x-ms-foundry-meta",
    #{ required_previews: #[AgentDefinitionOptInKeys.skills_v1_preview] }
  )
  model SkillReference {
    @doc("The name of the skill.")
    name: SkillName;

    @doc("The skill version. If omitted, the current default version is resolved and pinned when the agent version is created.")
    version?: string;
  }

  /**
   * Configuration options for a text response from the model. Can be plain text or structured JSON data.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  model PromptAgentDefinitionTextOptions {
    format?: OpenAI.TextResponseFormatConfiguration;
  }

  /**
   * The workflow agent definition. Microsoft Foundry is retiring workflows on December 1, 2026.
   * If you're looking to build new workflows, use Microsoft Agent Framework. To migrate existing workflows,
   * see the [Migration guide](https://learn.microsoft.com/azure/foundry/agents/concepts/workflow#migration-guide).
   */
  #deprecated "deprecated"
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[AgentDefinitionOptInKeys.workflow_agents_v1_preview],
    }
  )
  model WorkflowAgentDefinition extends AgentDefinition {
    kind: AgentKind.workflow;

    @doc("The CSDL YAML definition of the workflow.")
    workflow?: string;
  }

  @doc("Container-based deployment configuration for a hosted agent.")
  model ContainerConfiguration {
    @doc("The container image for the hosted agent.")
    @example("my-registry.azurecr.io/my-hosted-agent:latest")
    image: string;

    @doc("""
      The id (or name) of the Foundry project connection that provides the credentials used to
      authenticate to the private container registry hosting `image`. The connection abstracts the
      auth mechanism — for example a managed-identity-federated token exchange, or a username/token
      secret — so registry credentials are never part of the agent definition. Omit for public images
      or registries already reachable by the platform's default identity (for example, Azure Container Registry).
      """)
    @example("my-registry-connection")
    registry_connection_id?: string;
  }

  @doc("Session defaults applied to sessions created for a hosted agent version.")
  model SessionConfiguration {
    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @doc("""
      The idle duration, in seconds, before a session's sandbox is suspended. When omitted,
      the server defaults to 900 seconds. Must be between 120 and 14400 seconds (4 hours).
      """)
    @minValue(duration.fromISO("PT120S"))
    @maxValue(duration.fromISO("PT14400S"))
    @example(duration.fromISO("PT300S"))
    @encode(DurationKnownEncoding.seconds, int32)
    idle_timeout_seconds?: duration = duration.fromISO("PT900S");
  }

  @doc("Code-based deployment configuration for a hosted agent.")
  model CodeConfiguration {
    @doc("The runtime identifier for code execution (e.g., 'python_3_11', 'python_3_12', 'python_3_13').")
    runtime: string;

    @doc("The entry point command and arguments for the code execution.")
    entry_point: string[];

    @doc("""
      How package dependencies are resolved at deployment time. Defaults to `bundled`,
      where the caller bundles all dependencies into the uploaded zip and the service
      performs no remote build. `remote_build` instructs the service to build
      dependencies remotely from the manifest included in the uploaded zip.
      """)
    dependency_resolution: CodeDependencyResolution = CodeDependencyResolution.bundled;

    @visibility(Lifecycle.Read)
    @doc("The SHA-256 hex digest of the uploaded code zip. Set by the service from the `x-ms-code-zip-sha256` request header; read-only in responses and never accepted in request payloads.")
    content_hash?: string;
  }

  @doc("How package dependencies are resolved at deployment time for a code-based hosted agent.")
  union CodeDependencyResolution {
    string,

    @doc("The caller has bundled all dependencies into the uploaded zip; the service performs no remote build.")
    bundled: "bundled",

    @doc("The service builds dependencies remotely from the manifest included in the uploaded zip.")
    remote_build: "remote_build",
  }

  @doc("""
    The external agent definition. Represents a third-party agent hosted outside Foundry (for example, on GCP or AWS).
    Registration is metadata-only: Foundry records the agent definition to light up observability experiences (traces, evaluations)
    over customer-emitted OpenTelemetry data.
    """)
  model ExternalAgentDefinition extends AgentDefinition {
    kind: AgentKind.external;

    @doc("""
      The OpenTelemetry agent identifier used to attribute customer-emitted spans to this Foundry agent.
      Spans must include the attribute `gen_ai.agent.id = <otel_agent_id>` to appear under this registration.
      Defaults to the top-level agent name when omitted. Provide an explicit value only for migration scenarios
      where the running external agent already emits a stable id that differs from the Foundry agent name.
      The resolved value is always echoed on read.
      """)
    otel_agent_id?: string;
  }

  @doc("The hosted agent definition.")
  model HostedAgentDefinition extends AgentDefinition {
    kind: AgentKind.hosted;

    /**
     * When specify the `cpu` and `memory`, the total CPU and memory allocated to all the containers in a container app must add up to one of the following combinations.
     * See [vCPU and memory allocation requirements](https://learn.microsoft.com/azure/container-apps/containers#allocations).
     */
    @doc("The CPU configuration for the hosted agent.")
    @example("0.25")
    cpu: string;

    @doc("The memory configuration for the hosted agent.")
    @example("0.5Gi")
    memory: string;

    @doc("Environment variables to set in the hosted agent container.")
    @example(#{ name: "LOG_LEVEL", value: "debug" })
    environment_variables?: Record<string>;

    @doc("Container-based deployment configuration. Provide this for image-based deployments. Mutually exclusive with code_configuration — the service validates that exactly one is set.")
    container_configuration?: ContainerConfiguration;

    @doc("The protocols that the agent supports for ingress communication. (Preview) Declaring the `a2a` protocol enables A2A passthrough to the hosted agent and requires `Foundry-Features: A2AAgents=V1Preview` when creating or modifying the hosted agent definition.")
    @example(#[
      #{ protocol: "responses", version: "v0.1.1" },
      #{ protocol: "a2a", version: "v0.3.0" }
    ])
    @extension(
      "x-ms-foundry-meta",
      #{
        conditional_previews: #[AgentDefinitionOptInKeys.a2a_agents_v1_preview],
      }
    )
    protocol_versions?: ProtocolVersionRecord[];

    @doc("Code-based deployment configuration. Provide this for code-based deployments. Mutually exclusive with container_configuration — the service validates that exactly one is set.")
    code_configuration?: CodeConfiguration;

    @doc("Optional customer-supplied telemetry configuration for exporting container logs, traces, and metrics.")
    telemetry_config?: TelemetryConfig;

    @doc("Optional session defaults (for example, the idle timeout) applied to sessions created for this agent version.")
    @example(#{ idle_timeout_seconds: duration.fromISO("PT300S") })
    session_configuration?: SessionConfiguration;

    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @doc("Whether this agent version uses memory snapshots. Sessions for a snapshot-enabled version start from a snapshot of the agent's initialized process rather than starting the process from its image. Defaults to false.")
    enable_memory_snapshot?: boolean = false;

    @doc("Opt-in to session compute primitives (exec, ports) for sessions created for this agent version. Requires the `SessionCompute=V1Preview` feature. Each primitive defaults to off.")
    @removed(Versions.v1)
    compute_primitives?: SessionComputePrimitives;

    @doc("Egress settings for this agent version. `credential_rules` say which credential Foundry may deliver and where egress may use it. Requires `Foundry-Features: EgressCredentialRules=V1Preview`.")
    @extension(
      "x-ms-foundry-meta",
      #{
        conditional_previews: #[
          AgentDefinitionOptInKeys.egress_credential_rules_v1_preview
        ],
      }
    )
    egress_policy?: EgressPolicy;
  }

  @doc("Opt-in flags for session compute primitives on a hosted agent version.")
  @removed(Versions.v1)
  model SessionComputePrimitives {
    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @doc("Whether exec (one-shot and interactive) is enabled on session computes for this agent version. Defaults to false.")
    exec?: boolean = false;

    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @doc("Whether ports can be exposed and proxied on session computes for this agent version. Defaults to false.")
    ports?: boolean = false;
  }

  @doc("The container app agent definition.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[
        AgentDefinitionOptInKeys.container_agents_v1_preview
      ],
    }
  )
  @removed(Versions.v1)
  model ContainerAppAgentDefinition extends AgentDefinition {
    kind: AgentKind.container_app;

    @doc("The protocols that the agent supports for ingress communication of the containers.")
    @example(#[
      #{ protocol: "responses", version: "v0.1.1" },
      #{ protocol: "a2a", version: "v0.3.0" }
    ])
    container_protocol_versions: ProtocolVersionRecord[];

    @doc("The resource ID of the Azure Container App that hosts this agent. Not mutable across versions.")
    container_app_resource_id: string;

    @doc("The suffix to apply to the app subdomain when sending ingress to the agent. This can be a label (e.g., '---current'), a specific revision (e.g., '--0000001'), or empty to use the default endpoint for the container app.")
    @example("")
    @example("---current")
    @example("--0000001")
    ingress_subdomain_suffix: string;
  }

  @doc("A record mapping for a single protocol and its version.")
  model ProtocolVersionRecord {
    @doc("The protocol type.")
    protocol: AgentEndpointProtocol;

    @doc("The version string for the protocol, e.g. 'v0.1.1'.")
    version: string;
  }

  alias ListAgentQueryParameters = {
    @query
    @doc("Filter agents by kind. If not provided, all agents are returned.")
    kind?: AgentKind;

    ...CommonPageQueryParameters;
  };

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  @doc("A deleted agent Object")
  model DeleteAgentResponse {
    #suppress "@azure-tools/typespec-foundry-core/no-object-marker" "Back compat: Existing object property; removing it would break clients."
    @doc("The object type. Always 'agent.deleted'.")
    object: AgentObjectType.agentDeleted;

    @doc("The name of the agent.")
    name: string;

    @doc("Whether the agent was successfully deleted.")
    deleted: boolean;
  }

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  @doc("A deleted agent version Object")
  model DeleteAgentVersionResponse {
    #suppress "@azure-tools/typespec-foundry-core/no-object-marker" "Back compat: Existing object property; removing it would break clients."
    @doc("The object type. Always 'agent.version.deleted'.")
    object: AgentObjectType.agentVersionDeleted;

    @doc("The name of the agent.")
    name: string;

    @doc("The version identifier of the agent.")
    version: string;

    @doc("Whether the agent was successfully deleted.")
    deleted: boolean;
  }

  @doc("An structured input that can participate in prompt template substitutions and tool argument binding.")
  model StructuredInputDefinition {
    @doc("A human-readable description of the input.")
    description?: string;

    @doc("The default value for the input if no run-time value is provided.")
    default_value?: unknown;

    @doc("The JSON schema for the structured input (optional).")
    schema?: Record<unknown>;

    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @doc("Whether the input property is required when the agent is invoked. The service defaults to `false` if a value is not specified by the caller.")
    required?: boolean = false;
  }

  alias ToolArgumentBinding = Azure.AI.ProjectsInternal.ToolArgumentBinding;

  alias ContainerLogKind = Azure.AI.ProjectsInternal.ContainerLogKind;

  union VersionSelectorType {
    string,
    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    FixedRatio: "FixedRatio",
  }

  model VersionSelector {
    version_selection_rules: VersionSelectionRule[];
  }

  @discriminator("type")
  model VersionSelectionRule {
    type: VersionSelectorType;

    @doc("The agent version to route traffic to")
    agent_version: string;
  }

  model FixedRatioVersionSelectionRule extends VersionSelectionRule {
    type: VersionSelectorType.FixedRatio;

    @doc("The percentage of traffic to route to the version. Must be between 0 and 100.")
    @minValue(0)
    @maxValue(100)
    traffic_percentage: int32;
  }

  @discriminator("type")
  model AgentEndpointAuthorizationScheme {
    type: AgentEndpointAuthorizationSchemeType;
  }

  model EntraAuthorizationScheme extends AgentEndpointAuthorizationScheme {
    type: AgentEndpointAuthorizationSchemeType.Entra;
  }

  model BotServiceAuthorizationScheme extends AgentEndpointAuthorizationScheme {
    type: AgentEndpointAuthorizationSchemeType.BotService;
  }

  model BotServiceRbacAuthorizationScheme
    extends AgentEndpointAuthorizationScheme {
    type: AgentEndpointAuthorizationSchemeType.BotServiceRbac;
  }

  model BotServiceTenantAuthorizationScheme
    extends AgentEndpointAuthorizationScheme {
    type: AgentEndpointAuthorizationSchemeType.BotServiceTenant;
  }

  @doc("""
    Authorizes inbound Activity Protocol messages using the Autopilot's instance read policy.
    Supported only for M365 digital workers or agents published as Autopilots, with a native Activity Protocol endpoint.
    Configure this scheme at creation with digital_worker_type set to m365, or after Autopilot publication.
    It must be the sole authorization scheme, without legacy activity access_boundaries.
    Channel authentication and the project tenant check still apply. This policy does not restrict outbound messages or chat recipients.
    """)
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[AgentDefinitionOptInKeys.digital_worker_v1_preview],
    }
  )
  model AccessBoundaryAuthorizationScheme
    extends AgentEndpointAuthorizationScheme {
    @doc("The authorization scheme type. Always `AccessBoundary`.")
    type: AgentEndpointAuthorizationSchemeType.AccessBoundary;

    @doc("The policy for delivering inbound messages to the Autopilot. No write policy is supported.")
    read: ReadAccessPolicy;
  }

  @doc("A conversation-independent policy for delivering inbound messages to an Autopilot.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[AgentDefinitionOptInKeys.digital_worker_v1_preview],
    }
  )
  model ReadAccessPolicy {
    @doc("""
      The senders allowed to prompt the Autopilot. Currently, only `allowlisted` is supported in requests: it uses the instance's existing interaction allowlist,
      which implicitly includes the instance manager. An empty array denies user messages.
      Trusted lifecycle events are not governed by this policy. Clients must handle unrecognized values in responses.
      """)
    responds_to: ReadAccessResponder[];
  }

  @doc("A category of senders allowed to prompt an Autopilot. Additional values may be returned in future responses.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[AgentDefinitionOptInKeys.digital_worker_v1_preview],
    }
  )
  union ReadAccessResponder {
    string,

    @doc("Uses the instance's existing interaction allowlist, including implicit manager access.")
    allowlisted: "allowlisted",
  }

  union AgentEndpointAuthorizationSchemeType {
    string,
    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    Entra: "Entra",
    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    BotService: "BotService",
    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    BotServiceRbac: "BotServiceRbac",
    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    BotServiceTenant: "BotServiceTenant",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; it matches the PascalCase values of this union, and changing it would break clients."
    @doc("Use the Autopilot's instance read policy to authorize inbound Activity Protocol messages.")
    AccessBoundary: "AccessBoundary",
  }

  @doc("Per-protocol configuration for the agent endpoint.")
  model ProtocolConfiguration {
    @doc("Configuration for the activity protocol.")
    activity?: ActivityProtocolConfiguration;

    @doc("Configuration for the responses protocol.")
    responses?: ResponsesProtocolConfiguration;

    @doc("Configuration for the A2A protocol.")
    a2a?: A2AProtocolConfiguration;

    @doc("Configuration for the MCP protocol.")
    mcp?: McpProtocolConfiguration;

    @doc("Configuration for the invocations protocol.")
    invocations?: InvocationsProtocolConfiguration;

    @doc("Configuration for the WebSocket-based invocations protocol.")
    invocations_ws?: InvocationsWsProtocolConfiguration;
  }

  @doc("An access boundary for the activity protocol.")
  union ActivityProtocolAccessBoundary {
    string,

    @doc("Allows read access to one-on-one developer conversations.")
    read_1on1_developers: "read.1on1.developers",

    @doc("Allows read access to one-on-one manager conversations.")
    read_1on1_manager: "read.1on1.manager",

    @doc("Allows read access to allowlisted one-on-one conversations.")
    read_1on1_allowlisted: "read.1on1.allowlisted",

    @doc("Allows read access to tenant-wide one-on-one conversations.")
    read_1on1_tenant: "read.1on1.tenant",

    @doc("Allows write access to one-on-one developer conversations.")
    write_1on1_developers: "write.1on1.developers",

    @doc("Allows write access to one-on-one manager conversations.")
    write_1on1_manager: "write.1on1.manager",

    @doc("Allows write access to allowlisted one-on-one conversations.")
    write_1on1_allowlisted: "write.1on1.allowlisted",

    @doc("Allows write access to tenant-wide one-on-one conversations.")
    write_1on1_tenant: "write.1on1.tenant",

    @doc("Allows read access to developer group conversations.")
    read_group_developers: "read.group.developers",

    @doc("Allows read access to allowlisted group conversations.")
    read_group_allowlisted: "read.group.allowlisted",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("Allows read access to group conversations where a manager is invited.")
    read_group_manager_invited: "read.group.manager-invited",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("Allows read access to group conversations where a manager is present.")
    read_group_manager_present: "read.group.manager-present",

    @doc("Allows read access to tenant-wide group conversations.")
    read_group_tenant: "read.group.tenant",

    @doc("Allows write access to developer group conversations.")
    write_group_developers: "write.group.developers",

    @doc("Allows write access to allowlisted group conversations.")
    write_group_allowlisted: "write.group.allowlisted",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("Allows write access to group conversations where a manager is invited.")
    write_group_manager_invited: "write.group.manager-invited",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("Allows write access to group conversations where a manager is present.")
    write_group_manager_present: "write.group.manager-present",

    @doc("Allows write access to tenant-wide group conversations.")
    write_group_tenant: "write.group.tenant",
  }

  @doc("Configuration specific to the activity protocol.")
  model ActivityProtocolConfiguration {
    @doc("Whether to enable the M365 public endpoint for the activity protocol.")
    enable_m365_public_endpoint?: boolean;

    @doc("The access boundaries for the activity protocol.")
    @visibility(Lifecycle.Read)
    access_boundaries?: ActivityProtocolAccessBoundary[];
  }

  @doc("Configuration specific to the responses protocol.")
  model ResponsesProtocolConfiguration {}

  @doc("Configuration specific to the A2A protocol.")
  model A2AProtocolConfiguration {}

  @doc("Configuration specific to the MCP protocol.")
  model McpProtocolConfiguration {}

  @doc("Configuration specific to the invocations protocol.")
  model InvocationsProtocolConfiguration {}

  @doc("Configuration specific to the WebSocket-based invocations protocol.")
  model InvocationsWsProtocolConfiguration {}

  model AgentEndpointConfig {
    @doc("The version selector of the agent endpoint determines how traffic is routed to different versions of the agent.")
    version_selector?: VersionSelector;

    @removed(Versions.v1)
    @doc("Deprecated: Use protocol_configuration instead. The presence of a key in protocol_configuration declares the protocol is enabled.")
    protocols?: AgentEndpointProtocol[];

    @doc("Per-protocol configuration for the agent endpoint.")
    protocol_configuration?: ProtocolConfiguration;

    @doc("The authorization schemes supported by the agent endpoint")
    authorization_schemes?: AgentEndpointAuthorizationScheme[];

    @doc("The Microsoft Agent Certification review status of the Microsoft 365 store title published for this agent. Server-populated and best-effort: it is absent when the status could not be determined, and an absent value must not be interpreted as the agent not being published. No value is terminal, because publishing a new version of an agent reuses the same store title and sends it back through review.")
    @visibility(Lifecycle.Read)
    publish_approval_status?: PublishApprovalStatus;
  }

  @doc("The Microsoft Agent Certification review status of the Microsoft 365 store title published for an agent.")
  union PublishApprovalStatus {
    string,

    @doc("The agent has never been published to the Microsoft 365 store, so there is nothing to review.")
    not_published: "not_published",

    @doc("The published title is awaiting a review decision.")
    pending: "pending",

    @doc("The title passed review, as of this read.")
    approved: "approved",

    @doc("The title was rejected in review, as of this read.")
    rejected: "rejected",

    @doc("The agent is published at a scope that does not go through Microsoft Agent Certification. Only tenant-scoped titles are reviewed.")
    no_approval_needed: "no_approval_needed",
  }

  model AgentIdentity {
    @doc("The principal ID of the agent instance")
    principal_id: string;

    @doc("The client ID of the agent instance. Also referred to as the instance ID")
    client_id: string;

    @doc("The status of the agent identity. Present for both the agent instance identity and the agent blueprint.")
    status?: AgentIdentityStatus;
  }

  @doc("The status of an agent identity, applicable to both the agent instance identity and the agent blueprint.")
  union AgentIdentityStatus {
    string,

    @doc("The agent identity is active and can be used to access resources.")
    active: "active",

    @doc("The agent identity is disabled and cannot be used to access resources.")
    disabled: "disabled",
  }

  union AgentBlueprintReferenceType {
    string,
    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    ManagedAgentIdentityBlueprint: "ManagedAgentIdentityBlueprint",
  }

  @discriminator("type")
  model AgentBlueprintReference {
    type: AgentBlueprintReferenceType;
  }

  model ManagedAgentIdentityBlueprintReference extends AgentBlueprintReference {
    type: AgentBlueprintReferenceType.ManagedAgentIdentityBlueprint;

    @doc("The ID of the managed blueprint")
    blueprint_id: string;
  }

  /** A skill example string with a maximum length of 1024 characters. */
  @maxLength(1024)
  scalar AgentCardSkillExample extends string;

  @maxLength(32)
  scalar AgentCardSkillTag extends string;

  model AgentCardSkill {
    #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
    @doc("a unique identifier for the skill")
    @maxLength(64)
    @minLength(1)
    id: string;

    #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
    @doc("The name of the skill")
    @maxLength(128)
    @minLength(1)
    name: string;

    #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
    @doc("A description of the skill")
    @maxLength(2048)
    description?: string;

    @doc("set of tagwords describing classes of capabilities for the skill")
    @maxItems(5)
    tags?: AgentCardSkillTag[];

    @doc("A list of example scenarios that the skill can perform.")
    @maxItems(5)
    examples?: AgentCardSkillExample[];
  }

  model AgentCard {
    #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
    @doc("The version of the agent card.")
    @maxLength(32)
    @minLength(1)
    version: string;

    #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
    @doc("The description of the agent card.")
    @maxLength(2048)
    description?: string;

    @doc("The set of skills that an agent can perform.")
    @maxItems(16)
    @minItems(1)
    skills: AgentCardSkill[];
  }

  /**
   * JSON metadata for code-based agent operations (create, update, create version).
   * The agent name comes from the URL path parameter or the `x-ms-agent-name` header,
   * so it is not included in this model.
   * The content hash (SHA-256 of the zip) is carried in the `x-ms-code-zip-sha256` header.
   */
  model CreateAgentVersionFromCodeMetadata {
    #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
    @doc("A human-readable description of the agent.")
    @maxLength(512)
    description?: string;

    ...MetadataPropertyForRequest;

    @doc("The hosted agent definition including code_configuration (runtime, entry_point), cpu, memory, and protocol_versions.")
    definition: HostedAgentDefinition;
  }

  /** Multipart request body for updating or versioning a code-based agent (POST /agents/{name} and POST /agents/{name}/versions). */
  model CreateAgentVersionFromCodeContent {
    /** JSON metadata including description and hosted definition. */
    metadata: HttpPart<CreateAgentVersionFromCodeMetadata>;

    /** The code zip file (max 250 MB). */
    code: HttpPart<bytes>;
  }

  /** Multipart request body for creating a new code-based agent (POST /agents). Inherits from CreateAgentVersionFromCodeContent for future extensibility. */
  model CreateAgentFromCodeContent {
    ...CreateAgentVersionFromCodeContent;
  }

  /**
   * Response body for downloading a hosted agent's code zip.
   * Body is the raw zip bytes; `Content-Type` declares `application/zip` so clients
   * can route to a zip-aware handler. Streaming is preserved (`bytes` body) regardless
   * of the content-type label.
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  model DownloadAgentCodeResponse {
    @doc("The media type of the returned package content.")
    @header("Content-Type")
    content_type: "application/zip";

    @doc("The version of the agent whose code zip is returned in the response body.")
    @header("x-ms-agent-version")
    agent_version: string;

    @doc("The zip code package content.")
    @body
    content: bytes;
  }

  // ══════════════════════════════════════════════════════════
  // Session Lifecycle Management
  // ══════════════════════════════════════════════════════════

  // ── Session Status ──────────────────────────────────────

  /** The status of an agent session. */
  union AgentSessionStatus {
    string,

    /** Session initialization is in progress. */
    Creating: "creating",

    /** Session is running and operational. */
    Active: "active",

    /** Session sandbox is auto-suspended; resumes on next invocation. */
    Idle: "idle",

    /** Reserved for future session re-parenting flows. */
    Updating: "updating",

    /** Session initialization or lifecycle handling failed and requires delete to recover. */
    Failed: "failed",

    /** Session is being deleted (cleanup in progress). */
    Deleting: "deleting",

    /** Session has been explicitly deleted. */
    Deleted: "deleted",

    /** Session TTL exceeded (30 days from last activity). */
    Expired: "expired",
  }

  // ── Version Indicator ───────────────────────────────────

  /** The type of version indicator used to determine the agent version backing a session. */
  union VersionIndicatorType {
    string,

    /** Direct reference to a specific agent version. */
    VersionRef: "version_ref",
  }

  /** Base class for version indicators. Uses type discriminator for polymorphism. */
  @doc("Version indicator determining which agent version backs the session.")
  @discriminator("type")
  model VersionIndicator {
    /** The type of version indicator. */
    type: VersionIndicatorType;
  }

  /** Version indicator that references a specific agent version by name. */
  model VersionRefIndicator extends VersionIndicator {
    /** Discriminator value for version_ref. */
    type: VersionIndicatorType.VersionRef;

    /** The agent version identifier returned by the agent version APIs. */
    agent_version: string;
  }

  // ── Session Resource ────────────────────────────────────

  /** Represents an agent session resource. */
  @doc("An agent session providing a long-lived compute sandbox for hosted agent invocations.")
  model AgentSessionResource {
    /** The session identifier. */
    agent_session_id: string;

    /** The version indicator determining which agent version backs this session. */
    version_indicator: VersionIndicator;

    /** The current status of the session. */
    status: AgentSessionStatus;

    /** The Unix timestamp (in seconds) when the session was created. */
    #suppress "@azure-tools/typespec-foundry-core/use-foundry-timestamp" "Back compat: Existing date-time wire format; changing it to Unix seconds would break clients."
    @encode("unixTimestamp", int64)
    @visibility(Lifecycle.Read)
    created_at: utcDateTime;

    /** The Unix timestamp (in seconds) when the session was last accessed. */
    #suppress "@azure-tools/typespec-foundry-core/use-foundry-timestamp" "Back compat: Existing date-time wire format; changing it to Unix seconds would break clients."
    @encode("unixTimestamp", int64)
    @visibility(Lifecycle.Read)
    last_accessed_at: utcDateTime;

    /** The Unix timestamp (in seconds) when the session expires (rolling, 30 days from last activity). */
    #suppress "@azure-tools/typespec-foundry-core/use-foundry-timestamp" "Back compat: Existing date-time wire format; changing it to Unix seconds would break clients."
    @encode("unixTimestamp", int64)
    @visibility(Lifecycle.Read)
    expires_at: utcDateTime;

    /** The Unix timestamp (in seconds) when the session sandbox was last observed to stop or go idle. Present only after the session has gone idle at least once, used for accurate idle-billing reconciliation. */
    #suppress "@azure-tools/typespec-foundry-core/use-foundry-timestamp" "Back compat: Existing date-time wire format; changing it to Unix seconds would break clients."
    @encode("unixTimestamp", int64)
    @visibility(Lifecycle.Read)
    stopped_at?: utcDateTime;
  }

  // ── Session Request Models ──────────────────────────────

  /** Request body for creating a new agent session. */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  @doc("Request to create a new agent session.")
  model CreateAgentSessionRequest {
    /** Optional caller-provided session ID. If specified, it must be unique within the agent endpoint. Auto-generated if omitted. */
    agent_session_id?: string;

    /** Determines which agent version backs the session. */
    version_indicator: VersionIndicator;
  }

  /**
   * Known SSE event types emitted by the hosted agent session log stream.
   * Additional event types may be introduced in future versions.
   */
  union SessionLogEventType {
    string,

    @doc("A log line from the agent session container.")
    log: "log",
  }

  /**
   * A single Server-Sent Event frame emitted by the hosted agent session log stream.
   *
   * Each frame contains an `event` field identifying the event type and a `data`
   * field carrying the payload as plain text. Although the current `data` payload
   * is JSON-formatted, its schema is not contractual — additional keys may appear
   * and the format may change over time. Clients should treat `data` as an
   * opaque string and optionally attempt JSON parsing.
   *
   * New event types may be added in the future. Clients should gracefully
   * ignore unrecognized event types.
   *
   * Wire format:
   * ```
   * event: log
   * data: {"timestamp":"2026-03-10T09:33:17.121Z","stream":"stdout","message":"Starting server on port 18080"}
   *
   * event: log
   * data: {"timestamp":"2026-03-10T09:34:52.714Z","stream":"status","message":"Successfully connected to container"}
   * ```
   */
  model SessionLogEvent {
    @doc("The SSE event type. Currently `log`, but additional event types may be added in the future. Clients should ignore unrecognized event types.")
    @example("log")
    event: SessionLogEventType;

    @doc("The event payload as plain text. Currently JSON-formatted but the schema is not contractual and may change.")
    @example("{\"timestamp\":\"2026-03-10T09:33:17.121467567+00:00\",\"stream\":\"stdout\",\"message\":\"Starting server on port 18080\"}")
    data: string;
  }
  // ── Telemetry Unions ────────────────────────────────────

  @doc("The kind of telemetry export endpoint.")
  union TelemetryEndpointKind {
    string,

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("OpenTelemetry Protocol (OTLP) endpoint.")
    OTLP: "OTLP",
  }

  @doc("The type of telemetry data to export.")
  union TelemetryDataKind {
    string,

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("Container stdout and stderr logs.")
    ContainerStdoutStderr: "ContainerStdoutStderr",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("Container OpenTelemetry signals.")
    ContainerOtel: "ContainerOtel",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("Container metrics.")
    Metrics: "Metrics",
  }

  @doc("The transport protocol for telemetry export.")
  union TelemetryTransportProtocol {
    string,

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("HTTP transport protocol.")
    Http: "Http",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("gRPC transport protocol.")
    Grpc: "Grpc",
  }

  // ── Telemetry Auth (discriminated by "type") ────────────

  @doc("The type of authentication for a telemetry endpoint.")
  union TelemetryEndpointAuthType {
    string,

    @doc("Header-based secret authentication.")
    header: "header",
  }

  @doc("Authentication configuration for a telemetry endpoint.")
  @discriminator("type")
  model TelemetryEndpointAuth {
    @doc("The authentication type.")
    type: TelemetryEndpointAuthType;
  }

  @doc("Header-based secret authentication for a telemetry endpoint. The resolved secret value is injected as an HTTP header.")
  model HeaderTelemetryEndpointAuth extends TelemetryEndpointAuth {
    @doc("The authentication type, always 'header' for header-based secret authentication.")
    type: TelemetryEndpointAuthType.header;

    @doc("The name of the HTTP header to inject the secret value into.")
    @example("X-Otlp-Api-Key")
    header_name: string;

    @doc("The identifier of the secret store or connection.")
    @example("my-secret-store")
    secret_id: string;

    @doc("The key within the secret to retrieve the authentication value.")
    @example("OTLP_KEY")
    secret_key: string;
  }

  // ── Telemetry Config & Endpoint (discriminated by "kind") ─

  @doc("Customer-supplied telemetry configuration for exporting container logs, traces, and metrics.")
  model TelemetryConfig {
    @doc("Customer-supplied telemetry export endpoint configurations.")
    @minItems(1)
    @maxItems(3)
    endpoints: TelemetryEndpoint[];
  }

  @doc("A telemetry export endpoint configuration.")
  @discriminator("kind")
  model TelemetryEndpoint {
    @doc("The telemetry export endpoint kind.")
    kind: TelemetryEndpointKind;

    @doc("Data types to export to this endpoint. Use an empty array to export no data.")
    @example(#["ContainerStdoutStderr", "ContainerOtel", "Metrics"])
    data: TelemetryDataKind[];

    @doc("Optional authentication configuration.")
    auth?: TelemetryEndpointAuth;
  }

  @doc("An OTLP (OpenTelemetry Protocol) telemetry export endpoint.")
  model OtlpTelemetryEndpoint extends TelemetryEndpoint {
    @doc("The endpoint kind, always 'OTLP' for OpenTelemetry Protocol endpoints.")
    kind: TelemetryEndpointKind.OTLP;

    @doc("The OTLP collector endpoint URL.")
    @example("https://my-collector.example.com/otlp")
    endpoint: url;

    @doc("The transport protocol for the OTLP endpoint.")
    @example("Http")
    protocol: TelemetryTransportProtocol;
  }
}
