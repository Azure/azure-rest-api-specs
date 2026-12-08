import "../common/models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Azure.AI.Projects;

#suppress "@azure-tools/typespec-azure-core/use-standard-operations" ""
@tag("Agent Invocations")
interface AgentInvocations {
  /**
   * Retrieves the OpenAPI specification for an agent version's invocation contract.
   * Returns 404 if the agent does not expose an OpenAPI specification.
   */
  @summary("Get an agent invocation OpenAPI spec")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/invocations/docs/openapi.json")
  getAgentInvocationOpenApiSpec is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;
    },
    {
      /** The content type of the request body. */
      @header contentType: "application/json";

      /** The invocation specification request body. */
      @body spec: Record<unknown>;
    }
  >;

  /**
   * Creates an invocation for the specified agent version.
   * External agents do not support Foundry-managed sessions. Requests that supply the
   * `agent_session_id` query parameter or the `x-agent-session-id` or `x-ms-session-id`
   * header are rejected with HTTP 400 before the outbound call. The `x-agent-session-id`
   * response header is not returned for external agents.
   */
  @summary("Create an agent invocation")
  @post
  @route("/agents/{agent_name}/endpoint/protocols/invocations")
  createAgentInvocation is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** Optional hosted-agent session ID returned by the session CRUD APIs to reuse an existing sandbox. If not provided for a hosted agent, a new session ID is auto-generated. Not supported for external agents. */
      @query agent_session_id?: string;

      /** The content type of the request body. */
      @header contentType: string;

      /** The request body. */
      @body request: unknown;

      ...UserDelegationHeader;
    },
    {
      /** Unique identifier for this invocation. */
      @header("x-agent-invocation-id") invocationId: string;

      /** Session ID for a hosted agent invocation: the provided ID or an auto-generated one. Not returned for external agents. */
      @header("x-agent-session-id") agentSessionId?: string;

      /** The content type of the response body. */
      @header contentType: string;

      /** The response body. */
      @body response: unknown;
    }
  >;

  /**
   * Retrieves the invocation with the given ID.
   * Returns 404 if the agent does not support this operation or if the invocation ID is not found.
   */
  @summary("Get an agent invocation")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/invocations/{invocation_id}")
  getAgentInvocation is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The unique identifier of the invocation. */
      @path invocation_id: string;

      ...UserDelegationHeader;
    },
    {
      /** Session ID for this invocation. Returns the session ID associated with the invocation. */
      @header("x-agent-session-id") agentSessionId: string;

      /** The content type of the response body. */
      @header contentType: string;

      /** The response body containing invocation status and result. */
      @body response: unknown;
    }
  >;

  /**
   * Cancels an invocation.
   * Returns 404 if the agent does not support this operation or if the invocation ID is not found.
   */
  @summary("Cancel an agent invocation")
  @post
  @route("/agents/{agent_name}/endpoint/protocols/invocations/{invocation_id}/cancel")
  cancelAgentInvocation is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The unique identifier of the invocation to cancel. */
      @path invocation_id: string;

      /** Optional content type of the request body. */
      @header contentType?: string;

      /** Optional request body. */
      @body request?: unknown;

      ...UserDelegationHeader;
    },
    {
      /** Session ID for this invocation. Returns the session ID associated with the invocation. */
      @header("x-agent-session-id") agentSessionId: string;

      /** The content type of the response body. */
      @header contentType: string;

      /** The response body. */
      @body response: unknown;
    }
  >;
}
