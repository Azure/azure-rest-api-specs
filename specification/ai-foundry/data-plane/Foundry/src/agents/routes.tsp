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
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.getAgent; renaming it would change the client API."
  @summary("Get an agent")
  @get
  @route("/agents/{agent_name}")
  @tag("Agents")
  getAgent is FoundryDataPlaneOperation<
    {
      /** The name of the agent to retrieve. */
      @path agent_name: string;
    },
    AgentObject
  >;

  /**
   * Creates a new agent or a new version of an existing agent.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.createAgent; renaming it would change the client API."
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
    CreateAgentRequest,
    AgentObject
  >;

  /**
   * Generates and creates an agent from kind-specific high-level inputs.
   * The generated definition remains fully editable through the standard agent versioning operations.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.generateAgent; renaming it would change the client API."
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
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.createAgentFromCode; renaming it would change the client API."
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
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @header contentType: "multipart/form-data";

      /** The unique name that identifies the agent. Max 63 chars, must start and end with alphanumeric, hyphens allowed in the middle. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @header("x-ms-agent-name")
      @maxLength(63)
      agentName: string;

      /** SHA-256 hex digest of the uploaded code zip. Used for change detection (dedup) and integrity verification. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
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
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.updateAgent; renaming it would change the client API."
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
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.updateAgentFromCode; renaming it would change the client API."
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
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @header contentType: "multipart/form-data";

      /** SHA-256 hex digest of the uploaded code zip. Used for change detection (dedup) and integrity verification. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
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
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.createAgentFromManifest; renaming it would change the client API."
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
  #suppress "@azure-tools/typespec-foundry-core/action-separator" "Back compat: Existing route uses a path segment for this action; changing it would break clients."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.updateAgentFromManifest; renaming it would change the client API."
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
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.deleteAgent and Agents.internalDeleteAgent; renaming it would change the client API."
  @summary("Delete an agent")
  @delete
  @route("/agents/{agent_name}")
  @tag("Agents")
  deleteAgent is FoundryDataPlaneOperation<
    {
      /** The name of the agent to delete. */
      @path agent_name: string;

      /** For Hosted Agents, if `true`, force-deletes the agent even if its versions have active sessions, cascading deletion to all associated sessions. The service defaults to `false` if a value is not specified by the caller. This value is not relevant for other Agent types. */
      #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
      @query force?: boolean = false;
    },
    DeleteAgentResponse
  >;

  /**
   * Returns a paged collection of agent resources.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.listAgents; renaming it would change the client API."
  @summary("List agents")
  @route("/agents")
  @list
  @tag("Agents")
  listAgents is FoundryDataPlaneOperation<
    {
      ...ListAgentQueryParameters;
    },
    AgentsPagedResult<AgentObject>
  >;

  /**
   * Creates a new version for the specified agent and returns the created version resource.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.createAgentVersion; renaming it would change the client API."
  @summary("Create an agent version")
  @post
  @route("/agents/{agent_name}/versions")
  @sharedRoute
  @extension("x-ms-foundry-meta", AllConditionalAgentDefinitionPreviews)
  @tag("Agent Versions")
  @extension("x-ms-summary-override", "Create an agent version")
  @extension(
    "x-ms-description-override",
    "Creates a new version for the specified agent and returns the created version resource."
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
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.createAgentVersionFromManifest; renaming it would change the client API."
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
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.getAgentVersion and Agents.getAgentVersionDetails; renaming it would change the client API."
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
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.deleteAgentVersion and Agents.internalDeleteAgentVersion; renaming it would change the client API."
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
      #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
      @query force?: boolean = false;
    },
    DeleteAgentVersionResponse
  >;

  /**
   * Returns a paged collection of versions for the specified agent.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.listAgentVersions; renaming it would change the client API."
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
      #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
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
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.PatchAgent and Agents.patchAgentObject and Agents.updateAgentDetails; renaming it would change the client API."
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
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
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
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.createAgentVersionFromCode; renaming it would change the client API."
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
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @header contentType: "multipart/form-data";

      /** SHA-256 hex digest of the uploaded code zip. Used for change detection (dedup) and integrity verification. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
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
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.downloadAgentCode; renaming it would change the client API."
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
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.enableAgent; renaming it would change the client API."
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
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.disableAgent; renaming it would change the client API."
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
   * The endpoint resolves the backing agent version from `version_indicator` and
   * enforces session ownership using the provided user identity for session-mutating operations.
   */
  @summary("Create a session")
  @post
  @route("/agents/{agent_name}/endpoint/sessions")
  @tag("Agent Sessions")
  createSession is FoundryDataPlaneOperation<
    {
      /** The name of the agent to create a session for. */
      @path agent_name: string;

      ...CreateAgentSessionRequest;
    },
    ResourceCreatedResponse<AgentSessionResource>
  >;

  /**
   * Retrieves the details of a hosted agent session by agent name and session identifier.
   */
  @summary("Get a session")
  @get
  @route("/agents/{agent_name}/endpoint/sessions/{session_id}")
  @tag("Agent Sessions")
  getSession is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The session identifier. */
      @path session_id: string;
    },
    AgentSessionResource
  >;

  /**
   * Deletes a session synchronously.
   * Returns 204 No Content when the session is deleted or does not exist.
   */
  @summary("Delete a session")
  @delete
  @route("/agents/{agent_name}/endpoint/sessions/{session_id}")
  @tag("Agent Sessions")
  deleteSession is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The session identifier. */
      @path session_id: string;
    },
    NoContentResponse
  >;

  /**
   * Terminates the specified hosted agent session and returns 204 No Content when the request succeeds.
   */
  @summary("Stop a session")
  @post
  @route("/agents/{agent_name}/endpoint/sessions/{session_id}:stop")
  @tag("Agent Sessions")
  stopSession is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The session identifier. */
      @path session_id: string;
    },
    NoContentResponse
  >;

  /**
   * Returns a paged collection of sessions associated with the specified agent endpoint.
   */
  @summary("List sessions for an agent")
  @get
  @route("/agents/{agent_name}/endpoint/sessions")
  @list
  @tag("Agent Sessions")
  listSessions is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      ...CommonPageQueryParameters;
    },
    AgentsPagedResult<AgentSessionResource>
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
