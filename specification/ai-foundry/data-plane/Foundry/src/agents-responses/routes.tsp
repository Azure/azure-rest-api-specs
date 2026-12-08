import "../openai/responses/routes.tsp";
import "../common/models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Azure.AI.Projects;

#suppress "@azure-tools/typespec-azure-core/operation-missing-api-version" "OpenAI-based operations are not conventionally versioned"
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "OpenAI-based operations are definitionally non-standard"
@route("/agents/{agent_name}/endpoint/protocols/openai/v1/responses")
@tag("Agent Responses")
interface AgentResponses {
  /**
   * Creates a response using the specified agent.
   * Streaming is not supported for external agents in Phase 1.
   */
  #suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Intentionally combining response schemas for documentation support."
  @summary("Create an agent response")
  @operationId("createAgentResponse")
  @post
  createAgentResponse is OpenAIOperation<
    OpenAI.CreateResponse &
      UserDelegationHeader &
      SessionAffinityRequestHeader & {
        /** The name of the agent. */
        @path agent_name: string;
      },
    | (AgentSessionIdResponseHeader & OpenAI.Response)
    | (AgentSessionIdResponseHeader &
        SseResponseOf<OpenAI.CreateResponseStreamingResponse>)
  >;
}
