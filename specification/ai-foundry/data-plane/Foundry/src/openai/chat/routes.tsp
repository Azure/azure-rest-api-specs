import "../../common/models.tsp";
import "@typespec/http";
import "@typespec/openapi";
using TypeSpec.Http;
using OpenAI;
using TypeSpec.OpenAPI;
namespace Azure.AI.Projects;
@route("openai/v1/chat")
@tag("Chat")
interface Chat {
  /**
   * Creates a chat completion from the supplied request.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Chat.createChatCompletion; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
  @summary("Create a chat completion")
  @route("completions")
  @post
  createChatCompletion is OpenAIOperation<
    {
      /** The request body. */
      @body
      body: OpenAI.CreateChatCompletionRequest;

      ...SessionAffinityRequestHeader;
    },
    OpenAI.CreateChatCompletionResponse
  >;
}
