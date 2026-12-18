import "../common/models.tsp";
import "./models.tsp";
import "../voice-agents/agents.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Azure.AI.Projects;

#suppress "@azure-tools/typespec-azure-core/use-standard-operations" ""
interface Agents {
  /**
   * Retrieves an agent definition by its unique name.
   */
  @summary("Get an agent")
  @get
  @route("/agents/{agent_name}")
  @tag("Agents")
  @extension("x-ms-foundry-meta", ManagedAgentsConditionalPreviews)
  getAgent is FoundryDataPlaneOperation<
    {
      ...WithConditionalFoundryPreviewHeader<AgentDefinitionOptInKeys.managed_agents_v1_preview>;

      /** The name of the agent to retrieve. */
      @path agent_name: string;
    },
    AgentObject
  >;

  /**
   * Creates a new agent or a new version of an existing agent.
   */
  @summary("Create an agent")
  @post
  @route("/agents")
  @sharedRoute
  @extension("x-ms-foundry-meta", AllConditionalAgentDefinitionPreviews)
  @tag("Agents")
  @extension("x-ms-summary-override", "Create an agent")
  @extension(
    "x-ms-description-override",
    "Creates a new agent or a new version of an existing agent."
  )
  createAgent is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys,
    {
      /** The agent and its initial version definition. */
      @body body: CreateAgentRequest;
    },
    AgentObject
  >;

  /**
   * Generates and creates an agent from kind-specific high-level inputs.
   * The generated definition remains fully editable through the standard agent versioning operations.
   */
  @summary("Generate an agent")
  @post
  @route("/agents:generate")
  @tag("Agents")
  generateAgent is FoundryDataPlaneOperation<
    {
      /** The kind-specific inputs for generating and creating an agent. */
      @body body: GenerateAgentRequest;
    },
    AgentObject
  >;

  /**
   * Creates a new code-based agent. Uploads the code zip and creates the agent in a single call.
   * The agent name is provided in the `x-ms-agent-name` header since POST /agents has no name in the URL path.
   * The SHA-256 hex digest of the zip is provided in the `x-ms-code-zip-sha256` header for integrity and dedup.
   * The request body is multipart/form-data with a JSON metadata part and a binary code part (part order is irrelevant).
   * Maximum upload size is 250 MB.
   */
  #suppress "@azure-tools/typespec-azure-core/byos" "Code is uploaded as part of agent creation, not BYOS."
  @summary("Create a new code-based agent")
  @post
  @route("/agents")
  @sharedRoute
  @tag("Agents")
  @extension("x-ms-foundry-meta", AllConditionalAgentDefinitionPreviews)
  createAgentFromCode is FoundryDataPlaneOperation<
    {
      ...WithConditionalFoundryPreviewHeader<AgentDefinitionOptInKeys>;

      /** The content type of the request body. */
      @header contentType: "multipart/form-data";

      /** The unique name that identifies the agent. Max 63 chars, must start and end with alphanumeric, hyphens allowed in the middle. */
      @header("x-ms-agent-name")
      @maxLength(63)
      agentName: string;

      /** SHA-256 hex digest of the uploaded code zip. Used for change detection (dedup) and integrity verification. */
      @header("x-ms-code-zip-sha256")
      codeZipSha256: string;

      /** The content multipart request content. */
      @multipartBody content: CreateAgentFromCodeContent;
    },
    AgentObject
  >;

  /**
   * Updates the agent by adding a new version if there are any changes to the agent definition.
   * If no changes, returns the existing agent version.
   */
  @summary("Update an agent")
  @post
  @route("/agents/{agent_name}")
  @sharedRoute
  @tag("Agents")
  @extension("x-ms-summary-override", "Update an agent")
  @extension(
    "x-ms-description-override",
    "Updates the agent by adding a new version if there are any changes to the agent definition. If no changes, returns the existing agent version."
  )
  updateAgent is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys,
    {
      /** The name of the agent to retrieve. */
      @path agent_name: string;

      ...UpdateAgentRequest;
    },
    AgentObject
  >;

  /**
   * Updates a code-based agent by uploading new code and creating a new version.
   * If the code and definition are unchanged (matched by x-ms-code-zip-sha256 header), returns the existing version.
   * The request body is multipart/form-data with a JSON metadata part and a binary code part (part order is irrelevant).
   * Maximum upload size is 250 MB.
   */
  #suppress "@azure-tools/typespec-azure-core/byos" "Code is uploaded as part of agent update, not BYOS."
  @summary("Update a code-based agent")
  @post
  @route("/agents/{agent_name}")
  @sharedRoute
  @tag("Agents")
  @extension(
    "x-ms-foundry-meta",
    #{ conditional_previews: #[AgentDefinitionOptInKeys.a2a_agents_v1_preview] }
  )
  updateAgentFromCode is FoundryDataPlaneOperation<
    {
      ...WithConditionalFoundryPreviewHeader<AgentDefinitionOptInKeys>;

      /**
       * The unique name that identifies the agent. Name can be used to retrieve/update/delete the agent.
       * - Must start and end with alphanumeric characters,
       * - Can contain hyphens in the middle
       * - Must not exceed 63 characters.
       */
      @maxLength(63)
      @path
      agent_name: string;

      /** The content type of the request body. */
      @header contentType: "multipart/form-data";

      /** SHA-256 hex digest of the uploaded code zip. Used for change detection (dedup) and integrity verification. */
      @header("x-ms-code-zip-sha256")
      codeZipSha256: string;

      /** The content multipart request content. */
      @multipartBody content: CreateAgentVersionFromCodeContent;
    },
    AgentObject
  >;

  /**
   * Imports the provided manifest to create an agent and returns the created resource.
   */
  @summary("Create an agent from a manifest")
  @post
  @route("/agents:import")
  @tag("Agents")
  @extension(
    "x-ms-foundry-meta",
    #{ conditional_previews: #[AgentDefinitionOptInKeys.a2a_agents_v1_preview] }
  )
  createAgentFromManifest is FoundryDataPlaneOperation<
    {
      ...WithConditionalFoundryPreviewHeader<AgentDefinitionOptInKeys.a2a_agents_v1_preview>;
      ...CreateAgentFromManifestRequest;
    },
    AgentObject
  >;

  /**
   * Updates the agent from a manifest by adding a new version if there are any changes to the agent definition.
   * If no changes, returns the existing agent version.
   */
  @summary("Update an agent from a manifest")
  @post
  @route("/agents/{agent_name}/import")
  @tag("Agents")
  @extension(
    "x-ms-foundry-meta",
    #{ conditional_previews: #[AgentDefinitionOptInKeys.a2a_agents_v1_preview] }
  )
  updateAgentFromManifest is FoundryDataPlaneOperation<
    {
      ...WithConditionalFoundryPreviewHeader<AgentDefinitionOptInKeys.a2a_agents_v1_preview>;

      /** The name of the agent to update. */
      @path agent_name: string;

      ...UpdateAgentFromManifestRequest;
    },
    AgentObject
  >;

  /**
   * Deletes an agent. For hosted agents, if any version has active sessions, the request
   * is rejected with HTTP 409 unless `force` is set to true. When force is true, all
   * associated sessions are cascade-deleted along with the agent and its versions.
   */
  @summary("Delete an agent")
  @delete
  @route("/agents/{agent_name}")
  @tag("Agents")
  deleteAgent is FoundryDataPlaneOperation<
    {
      /** The name of the agent to delete. */
      @path agent_name: string;

      /** For Hosted Agents, if `true`, force-deletes the agent even if its versions have active sessions, cascading deletion to all associated sessions. The service defaults to `false` if a value is not specified by the caller. This value is not relevant for other Agent types. */
      @query force?: boolean = false;
    },
    DeleteAgentResponse
  >;

  /**
   * Returns a paged collection of agent resources.
   */
  @summary("List agents")
  @route("/agents")
  @list
  @tag("Agents")
  @extension("x-ms-foundry-meta", ManagedAgentsConditionalPreviews)
  listAgents is FoundryDataPlaneOperation<
    {
      ...WithConditionalFoundryPreviewHeader<AgentDefinitionOptInKeys.managed_agents_v1_preview>;
      ...ListAgentQueryParameters;
    },
    AgentsPagedResult<AgentObject>
  >;

  /**
   * Creates a new version for the specified agent and returns the created version resource.
   * If the Agent does not exist, creates it and its default identity as part of first-version creation.
   */
  @summary("Create an agent version")
  @post
  @route("/agents/{agent_name}/versions")
  @sharedRoute
  @extension("x-ms-foundry-meta", AllConditionalAgentDefinitionPreviews)
  @tag("Agent Versions")
  @extension("x-ms-summary-override", "Create an agent version")
  @extension(
    "x-ms-description-override",
    "Creates a new version for the specified agent and returns the created version resource. If the Agent does not exist, creates it and its default identity as part of first-version creation. Managed agent-source and session-source definitions both use this operation; no separate identity-only setup request is required. Later versions reuse the Agent and identity."
  )
  createAgentVersion is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys,
    {
      /**
       * The unique name that identifies the agent. Name can be used to retrieve/update/delete the agent.
       * - Must start and end with alphanumeric characters,
       * - Can contain hyphens in the middle
       * - Must not exceed 63 characters.
       */
      @maxLength(63)
      @path
      agent_name: string;

      ...CreateAgentVersionRequest;
    },
    AgentVersionObject
  >;

  /**
   * Imports the provided manifest to create a new version for the specified agent.
   */
  @summary("Create an agent version from manifest")
  @post
  @route("/agents/{agent_name}/versions:import")
  @tag("Agent Versions")
  @extension(
    "x-ms-foundry-meta",
    #{ conditional_previews: #[AgentDefinitionOptInKeys.a2a_agents_v1_preview] }
  )
  createAgentVersionFromManifest is FoundryDataPlaneOperation<
    {
      ...WithConditionalFoundryPreviewHeader<AgentDefinitionOptInKeys.a2a_agents_v1_preview>;

      /**
       * The unique name that identifies the agent. Name can be used to retrieve/update/delete the agent.
       * - Must start and end with alphanumeric characters,
       * - Can contain hyphens in the middle
       * - Must not exceed 63 characters.
       */
      @maxLength(63)
      @path
      agent_name: string;

      ...CreateAgentVersionFromManifestRequest;
    },
    AgentVersionObject
  >;

  /**
   * Retrieves the specified version of an agent by its agent name and version identifier.
   */
  @summary("Get an agent version")
  @get
  @route("/agents/{agent_name}/versions/{agent_version}")
  @tag("Agent Versions")
  getAgentVersion is FoundryDataPlaneOperation<
    {
      /** The name of the agent to retrieve. */
      @path agent_name: string;

      /** The version of the agent to retrieve. */
      @path agent_version: string;
    },
    AgentVersionObject
  >;

  /**
   * Deletes a specific version of an agent. For hosted agents, if the version has active
   * sessions, the request is rejected with HTTP 409 unless `force` is set to true. When
   * force is true, all sessions associated with this version are cascade-deleted.
   */
  @summary("Delete an agent version")
  @delete
  @route("/agents/{agent_name}/versions/{agent_version}")
  @tag("Agent Versions")
  deleteAgentVersion is FoundryDataPlaneOperation<
    {
      /** The name of the agent to delete. */
      @path agent_name: string;

      /** The version of the agent to delete */
      @path agent_version: string;

      /** For Hosted Agents, if `true`, force-deletes the version even if it has active sessions, cascading deletion to all associated sessions. The service defaults to `false` if a value is not specified by the caller. This value is not relevant for other Agent types. */
      @query force?: boolean = false;
    },
    DeleteAgentVersionResponse
  >;

  /**
   * Returns a paged collection of versions for the specified agent.
   */
  @summary("List agent versions")
  @get
  @route("/agents/{agent_name}/versions")
  @list
  @tag("Agent Versions")
  @extension(
    "x-ms-foundry-meta",
    #{
      conditional_previews: #[AgentDefinitionOptInKeys.draft_agents_v1_preview],
    }
  )
  listAgentVersions is FoundryDataPlaneOperation<
    {
      /** The name of the agent to retrieve versions for. */
      @path agent_name: string;

      ...CommonPageQueryParameters;
      ...WithConditionalFoundryPreviewHeader<AgentDefinitionOptInKeys.draft_agents_v1_preview>;

      /** (Preview) Whether to include draft versions in the listing. The service defaults to `false` if a value is not specified by the caller (only non-draft versions are returned). */
      @extension(
        "x-ms-foundry-meta",
        #{
          conditional_previews: #[
            AgentDefinitionOptInKeys.draft_agents_v1_preview
          ],
        }
      )
      @query
      include_drafts?: boolean = false;
    },
    AgentsPagedResult<AgentVersionObject>
  >;

  /**
   * Applies a merge-patch update to the specified agent endpoint configuration.
   */
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Type kept for backward compatibility"
  @summary("Update an agent endpoint")
  @patch(#{ implicitOptionality: true })
  @route("/agents/{agent_name}")
  @tag("Agents")
  @extension(
    "x-ms-foundry-meta",
    #{
      conditional_previews: #[
        AgentDefinitionOptInKeys.a2a_agents_v1_preview,
        AgentDefinitionOptInKeys.digital_worker_v1_preview
      ],
    }
  )
  patchAgentObject is FoundryDataPlaneOperation<
    {
      ...WithConditionalFoundryPreviewHeader<
        | AgentDefinitionOptInKeys.a2a_agents_v1_preview
        | AgentDefinitionOptInKeys.digital_worker_v1_preview>;

      /** The name of the agent to retrieve. */
      @summary("The name of the agent to retrieve")
      @path
      agent_name: string;

      /** The content type of the request body. */
      @header("Content-Type") contentType: "application/merge-patch+json";

      ...PatchAgentRequest;
    },
    AgentObject
  >;

  /**
   * Creates a new agent version from code. Uploads the code zip and creates a new version
   * for an existing agent. The SHA-256 hex digest of the zip is provided in the
   * `x-ms-code-zip-sha256` header for integrity and dedup.
   * The request body is multipart/form-data with a JSON metadata part and a binary code part (part order is irrelevant).
   * Maximum upload size is 250 MB.
   */
  #suppress "@azure-tools/typespec-azure-core/byos" "Code is uploaded as part of agent creation, not BYOS."
  @summary("Create an agent version from code")
  @post
  @route("/agents/{agent_name}/versions")
  @sharedRoute
  @tag("Agent Versions")
  @extension("x-ms-foundry-meta", AllConditionalAgentDefinitionPreviews)
  createAgentVersionFromCode is FoundryDataPlaneOperation<
    {
      ...WithConditionalFoundryPreviewHeader<AgentDefinitionOptInKeys>;

      /**
       * The unique name that identifies the agent. Name can be used to retrieve/update/delete the agent.
       * - Must start and end with alphanumeric characters,
       * - Can contain hyphens in the middle
       * - Must not exceed 63 characters.
       */
      @maxLength(63)
      @path
      agent_name: string;

      /** The content type of the request body. */
      @header contentType: "multipart/form-data";

      /** SHA-256 hex digest of the uploaded code zip. Used for change detection (dedup) and integrity verification. */
      @header("x-ms-code-zip-sha256")
      codeZipSha256: string;

      /** The content multipart request content. */
      @multipartBody content: CreateAgentVersionFromCodeContent;
    },
    AgentVersionObject
  >;

  /**
   * Downloads the code zip for a code-based hosted agent.
   * Returns the previously-uploaded zip (`application/zip`).
   *
   * If `agent_version` is supplied, returns that version's code zip; otherwise
   * returns the latest version's code zip.
   *
   * The SHA-256 digest of the returned bytes matches the `content_hash` on the
   * resolved version's `code_configuration`.
   */
  @summary("Download agent code")
  @get
  @route("/agents/{agent_name}/code:download")
  @tag("Agents")
  downloadAgentCode is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /**
       * The version of the agent whose code zip should be downloaded.
       * If omitted, the latest version's code zip is returned.
       */
      @query agent_version?: string;
    },
    DownloadAgentCodeResponse
  >;

  // ── Agent Enable/Disable Operations ─────────────────────

  /**
   * Enables the specified agent, allowing it to accept new sessions and process requests.
   * This operation is idempotent — enabling an already-enabled agent returns success with no side effects.
   */
  @summary("Enable an agent")
  @post
  @route("/agents/{agent_name}:enable")
  @tag("Agents")
  enableAgent is FoundryDataPlaneOperation<
    {
      /** The name of the agent to enable. */
      @path agent_name: string;
    },
    NoContentResponse
  >;

  /**
   * Disables the specified agent, preventing it from accepting new sessions or processing requests.
   * Existing active sessions are allowed to drain gracefully but no new sessions can be created.
   * This operation is idempotent — disabling an already-disabled agent returns success with no side effects.
   */
  @summary("Disable an agent")
  @post
  @route("/agents/{agent_name}:disable")
  @tag("Agents")
  disableAgent is FoundryDataPlaneOperation<
    {
      /** The name of the agent to disable. */
      @path agent_name: string;
    },
    NoContentResponse
  >;

  // ── Session Lifecycle Operations ────────────────────────

  /**
   * Creates a new session for an agent endpoint.
   * Hosted uses version_indicator to select the agent version.
   * Managed uses agent_version to select a version of the route Agent and uses the latest version
   * if agent_version is omitted or null. Managed version_indicator is optional metadata, not a version selector.
   * The selected version's definition_source determines whether the complete definition comes from
   * the version or from the request, without a merge.
   * Managed rejects caller-supplied id and agent_session_id and always generates the routing ID.
   * Managed creation returns the Session with 201; Environment preparation and turns can proceed asynchronously.
   * Managed requests use existing endpoint interact/action authorization and enforce creator isolation.
   */
  @summary("Create a session")
  @post
  @route("/agents/{name}/endpoint/sessions")
  @tag("Agent Sessions")
  @extension("x-ms-foundry-meta", ManagedAgentsConditionalPreviews)
  createSession is FoundryDataPlaneOperation<
    {
      ...WithConditionalFoundryPreviewHeader<AgentDefinitionOptInKeys.managed_agents_v1_preview>;

      /** Optional identifier for deduplicating retries of the same Managed request. Reuse the identifier when retrying. No Idempotency-Key or Repeatability-First-Sent header is required. Hosted behavior is unchanged. */
      @header("Repeatability-Request-ID") repeatability_request_id?: string;

      /** The name of the agent to create a session for. */
      @path("name") agent_name: string;

      /** The owning Agent's definition kind selects Hosted or Managed validation, not a new Session-body discriminator. */
      @body body: AgentSessionCreateContent;
    },
    CreatedAgentSession
  >;

  /**
   * Retrieves a Hosted or Managed Session by Agent name and its opaque identifier.
   * Managed requires existing endpoint interact/action authorization and creator isolation.
   */
  @summary("Get a session")
  @get
  @route("/agents/{name}/endpoint/sessions/{session_name}")
  @tag("Agent Sessions")
  @extension("x-ms-foundry-meta", ManagedAgentsConditionalPreviews)
  getSession is FoundryDataPlaneOperation<
    {
      ...WithConditionalFoundryPreviewHeader<AgentDefinitionOptInKeys.managed_agents_v1_preview>;

      /** The name of the agent. */
      @path("name") agent_name: string;

      /** The session identifier. */
      @path("session_name") session_id: string;
    },
    AgentSession
  >;

  /**
   * Updates mutable settings of a Managed Session and returns the complete updated Session.
   * The agent_definition object must supply at least one model, reasoning effort,
   * reasoning summary, tools or multi_agent value. Omitted fields keep their current values.
   * Tools and multi_agent replace their complete values; null clears them.
   * A null reasoning effort or summary resets that field to its default.
   * Instructions, skills, harness, Environment and other creation fields cannot be updated.
   * Updates apply from the next turn. Failed Sessions are read-only and return 409.
   * Uses existing endpoint interact/action authorization and service-side creator isolation.
   */
  @summary("Update a session")
  @patch(#{ implicitOptionality: false })
  @route("/agents/{name}/endpoint/sessions/{session_name}")
  @tag("Agent Sessions")
  @extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
  updateSession is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.managed_agents_v1_preview,
    {
      /** The owning Agent's project-local name. */
      @path("name") agent_name: string;

      /** The opaque Session identifier. */
      @path("session_name") session_id: string;

      /** The content type accepted by the Managed Session update endpoint. */
      @header("Content-Type") contentType: "application/json";

      /** The required settings update, not a replacement Session definition. */
      @body body: SessionUpdateConfig;
    },
    Session
  >;

  /**
   * Deletes a Hosted or Managed Session synchronously.
   * If a Managed Session has an in-progress Turn, deletion returns 409 Conflict
   * without cancelling the Turn unless force=true.
   * The caller can cancel the Turn and retry deletion after it stops,
   * or retry deletion with force=true.
   * With force=true, active work is stopped and the Session is deleted.
   * Managed requires preview opt-in, existing endpoint interact/action authorization,
   * and creator isolation, including for forced deletion.
   * Deleting a Session does not delete its owning Agent, saved definitions, or shared resources.
   * Returns 204 No Content when the session is deleted or does not exist.
   * Hosted deletion behavior is unchanged; force applies only to Managed Sessions.
   */
  @summary("Delete a session")
  @delete
  @route("/agents/{name}/endpoint/sessions/{session_name}")
  @tag("Agent Sessions")
  @extension("x-ms-foundry-meta", ManagedAgentsConditionalPreviews)
  deleteSession is FoundryDataPlaneOperation<
    {
      ...WithConditionalFoundryPreviewHeader<AgentDefinitionOptInKeys.managed_agents_v1_preview>;

      /** The name of the agent. */
      @path("name") agent_name: string;

      /** The session identifier. */
      @path("session_name") session_id: string;

      /** For Managed Sessions, stop active work and delete the Session when true. Defaults to false, which returns 409 for an in-progress Turn without cancelling it. Hosted behavior is unchanged. */
      @query force?: boolean = false;
    },
    NoContentResponse
  >;

  /**
   * Terminates the specified hosted agent session and returns 204 No Content when the request succeeds.
   */
  @summary("Stop a session")
  @post
  @route("/agents/{name}/endpoint/sessions/{session_name}:stop")
  @tag("Agent Sessions")
  stopSession is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path("name") agent_name: string;

      /** The session identifier. */
      @path("session_name") session_id: string;
    },
    NoContentResponse
  >;

  /**
   * Returns a paged collection of sessions associated with the specified agent endpoint.
   * Managed uses the existing endpoint interact/action permission and filters every result to the creator.
   * Managed entries contain identifiers and activity timestamps, not full Session snapshots. Use GET Session for details.
   * The Agent's definition kind selects the Hosted or Managed response; existing Hosted paging is unchanged.
   */
  @summary("List sessions for an agent")
  @get
  @route("/agents/{name}/endpoint/sessions")
  @list
  @tag("Agent Sessions")
  @extension("x-ms-foundry-meta", ManagedAgentsConditionalPreviews)
  listSessions is FoundryDataPlaneOperation<
    {
      ...WithConditionalFoundryPreviewHeader<AgentDefinitionOptInKeys.managed_agents_v1_preview>;

      /** The name of the agent. */
      @path("name") agent_name: string;

      ...CommonPageQueryParameters;
    },
    AgentSessionList
  >;

  /**
   * Submits a client event or a batch of approval results to a Managed Session.
   * One receipt acknowledges admission, not completion. A batch returns item_ids in request order.
   * Answers name waiting items by item_id. A late answer returns 409 without changing the item.
   * The same turn continues when all waiting items have answers.
   * A message starts a root turn when idle or steers the active root turn.
   * Cancellation targets the root turn active at acceptance; closing an event stream does not cancel it.
   * Uses existing endpoint interact/action authorization and service-side creator isolation for every event.
   */
  @summary("Submit session events")
  @post
  @route("/agents/{name}/endpoint/sessions/{session_name}/events")
  @tag("Agent Sessions")
  @extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
  createSessionEvents is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.managed_agents_v1_preview,
    {
      /** Optional identifier for deduplicating retries of the same request. Reuse the identifier when retrying. No Idempotency-Key or Repeatability-First-Sent header is required. */
      @header("Repeatability-Request-ID") repeatability_request_id?: string;

      /** The owning Agent's project-local name. */
      @path("name") agent_name: string;

      /** The opaque Session identifier. */
      @path("session_name") session_id: string;

      /** One message, cancellation, tool result, or elicitation result, or one or more approval results. */
      @body body: SessionSubmitEventsContent;
    },
    SessionEventsAccepted
  >;

  /**
   * Streams Session events as SSE.
   * Session, turn, item, subagent, and Environment events report saved state. Saved items and GET responses win on conflict.
   * Message, reasoning summary, and tool output deltas and tool progress are live only. They do not replay,
   * and a client that ignores them still sees the correct final state.
   * Every event includes turn_id and subagent_id. The main agent has subagent_id set to null.
   * Turn, item, delta, progress, and subagent events carry the triggering turn_id. All other events have turn_id set to null.
   * To correlate a Session status change with a turn, use the preceding turn event.
   * Use the subagent's items endpoint for its saved history. A stopped event closes the stream, not the Session.
   * Shell output arrives as agent.session.turn.tool.output.delta with stream set to stdout or stderr.
   * Read the tool.call item for the shell result and the completed turn for total token usage.
   * agent.session.stream.error is the last event before an error closes the stream. Open a new stream,
   * buffer incoming events, and read the saved items to reconcile state. Live events do not replay.
   * No Last-Event-ID or sequence cursor is accepted. Live events can be lost on disconnect or takeover.
   * Uses existing endpoint interact/action authorization and service-side creator isolation.
   */
  @summary("Stream session events")
  @get
  @route("/agents/{name}/endpoint/sessions/{session_name}/events")
  @tag("Agent Sessions")
  @extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
  streamSessionEvents is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.managed_agents_v1_preview,
    {
      /** The owning Agent's project-local name. */
      @path("name") agent_name: string;

      /** The opaque Session identifier. */
      @path("session_name") session_id: string;

      /** Whether events may include random obfuscation padding on this connection. */
      @query
      include_obfuscation?: boolean = true;
    },
    TypeSpec.SSE.SSEStream<SessionEvent>
  >;

  /**
   * Lists saved turns without inferring completion from transient stream events.
   * Uses existing endpoint interact/action authorization and service-side creator isolation.
   */
  @summary("List session turns")
  @get
  @route("/agents/{name}/endpoint/sessions/{session_name}/turns")
  @tag("Agent Sessions")
  @list
  @extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
  listSessionTurns is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.managed_agents_v1_preview,
    {
      /** The owning Agent's project-local name. */
      @path("name") agent_name: string;

      /** The opaque Session identifier. */
      @path("session_name") session_id: string;

      ...OmitProperties<CommonPageQueryParameters, "before">;
    },
    SessionPagedResult<SessionTurn>
  >;

  /**
   * Retrieves a saved turn and its recorded status, usage, and error.
   * Uses existing endpoint interact/action authorization and service-side creator isolation.
   */
  @summary("Get a session turn")
  @get
  @route("/agents/{name}/endpoint/sessions/{session_name}/turns/{turn_id}")
  @tag("Agent Sessions")
  @extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
  getSessionTurn is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.managed_agents_v1_preview,
    {
      /** The owning Agent's project-local name. */
      @path("name") agent_name: string;

      /** The opaque Session identifier. */
      @path("session_name") session_id: string;

      /** The requested turn identifier. */
      @path turn_id: string;
    },
    SessionTurn
  >;

  /**
   * Lists saved items for one root turn, with the same item shapes and page shape as the Session items list.
   * A missing turn or a child/subagent turn returns 404 on this root-turn route.
   * Uses existing endpoint interact/action authorization and service-side creator isolation.
   */
  @summary("List turn items")
  @get
  @route("/agents/{name}/endpoint/sessions/{session_name}/turns/{turn_id}/items")
  @tag("Agent Sessions")
  @list
  @extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
  listSessionTurnItems is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.managed_agents_v1_preview,
    {
      /** The owning Agent's project-local name. */
      @path("name") agent_name: string;

      /** The opaque Session identifier. */
      @path("session_name") session_id: string;

      /** The requested root turn identifier. Child/subagent turns are not accepted by this route. */
      @path turn_id: string;

      ...OmitProperties<CommonPageQueryParameters, "before">;
    },
    SessionPagedResult<SessionItem>
  >;

  /**
   * Lists typed Session history. Use the subagent's items endpoint for its own history.
   * This does not provide an audit log of every runtime event.
   * Uses existing endpoint interact/action authorization and service-side creator isolation.
   */
  @summary("List session items")
  @get
  @route("/agents/{name}/endpoint/sessions/{session_name}/items")
  @tag("Agent Sessions")
  @list
  @extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
  listSessionItems is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.managed_agents_v1_preview,
    {
      /** The owning Agent's project-local name. */
      @path("name") agent_name: string;

      /** The opaque Session identifier. */
      @path("session_name") session_id: string;

      ...OmitProperties<CommonPageQueryParameters, "before">;
    },
    SessionPagedResult<SessionItem>
  >;

  /**
   * Lists the Session's child agents, including those that have closed.
   * Uses the same endpoint authorization and creator isolation as the Session.
   */
  @summary("List session subagents")
  @get
  @route("/agents/{name}/endpoint/sessions/{session_name}/subagents")
  @tag("Agent Sessions")
  @list
  @extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
  listSessionSubagents is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.managed_agents_v1_preview,
    {
      /** The owning Agent's project-local name. */
      @path("name") agent_name: string;

      /** The opaque Session identifier. */
      @path("session_name") session_id: string;

      ...OmitProperties<CommonPageQueryParameters, "before">;
    },
    SessionPagedResult<SessionSubagent>
  >;

  /**
   * Retrieves the child agent shown in subagent lifecycle events.
   * Uses the same endpoint authorization and creator isolation as the Session.
   */
  @summary("Get a session subagent")
  @get
  @route("/agents/{name}/endpoint/sessions/{session_name}/subagents/{subagent_id}")
  @tag("Agent Sessions")
  @extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
  getSessionSubagent is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.managed_agents_v1_preview,
    {
      /** The owning Agent's project-local name. */
      @path("name") agent_name: string;

      /** The opaque Session identifier. */
      @path("session_name") session_id: string;

      /** The child agent identifier. */
      @path subagent_id: string;
    },
    SessionSubagent
  >;

  /**
   * Lists saved items for a child agent. Each item carries the child's subagent_id and its own turn_id.
   * Read parent_agent_id on the subagent to identify its creator.
   * Uses the same endpoint authorization and creator isolation as the Session.
   */
  @summary("List session subagent items")
  @get
  @route("/agents/{name}/endpoint/sessions/{session_name}/subagents/{subagent_id}/items")
  @tag("Agent Sessions")
  @list
  @extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
  listSessionSubagentItems is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.managed_agents_v1_preview,
    {
      /** The owning Agent's project-local name. */
      @path("name") agent_name: string;

      /** The opaque Session identifier. */
      @path("session_name") session_id: string;

      /** The child agent identifier. */
      @path subagent_id: string;

      ...OmitProperties<CommonPageQueryParameters, "before">;
    },
    SessionPagedResult<SessionItem>
  >;

  /**
   * Streams console logs (stdout / stderr) for a specific hosted agent session
   * as a Server-Sent Events (SSE) stream.
   *
   * Each SSE frame contains:
   * - `event`: always `"log"`
   * - `data`: a plain-text log line (currently JSON-formatted, but the schema
   *   is not contractual and may include additional keys or change format
   *   over time — clients should treat it as an opaque string)
   *
   * Example SSE frames:
   * ```
   * event: log
   * data: {"timestamp":"2026-03-10T09:33:17.121Z","stream":"stdout","message":"Starting FoundryCBAgent server on port 8088"}
   *
   * event: log
   * data: {"timestamp":"2026-03-10T09:33:17.130Z","stream":"stderr","message":"INFO: Application startup complete."}
   *
   * event: log
   * data: {"timestamp":"2026-03-10T09:34:52.714Z","stream":"status","message":"Successfully connected to container"}
   *
   * event: log
   * data: {"timestamp":"2026-03-10T09:35:52.714Z","stream":"status","message":"No logs since last 60 seconds"}
   * ```
   *
   * The stream remains open until the client disconnects or the server
   * terminates the connection. Clients should handle reconnection as needed.
   */
  @summary("Stream console logs for a hosted agent session")
  @get
  @route("/agents/{agent_name}/versions/{agent_version}/sessions/{session_id}:logstream")
  @tag("Agent Sessions")
  getSessionLogStream is FoundryDataPlaneOperation<
    {
      /** The name of the hosted agent. */
      @path agent_name: string;

      /** The version of the agent. */
      @path agent_version: string;

      /** The session ID (maps to an ADC sandbox). */
      @path session_id: string;
    },
    SseResponseOf<SessionLogEvent>
  >;
}
