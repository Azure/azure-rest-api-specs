import "./models.tsp";
import "../../common/models.tsp";
import "../responses/models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Azure.AI.Projects;

#suppress "@azure-tools/typespec-azure-core/operation-missing-api-version" "OpenAI-based operations are not conventionally versioned"
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "OpenAI-based operations are definitionally non-standard"
@route("openai/v1/conversations")
@tag("Conversations")
interface Conversations {
  /**
   * Creates a new conversation resource.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.createConversation; renaming it would change the client API."
  @summary("Create a conversation")
  @post
  @operationId("createConversation")
  createConversation is OpenAIOperation<
    OpenAI.CreateConversationBody & UserDelegationHeader,
    OpenAI.ConversationResource
  >;

  /**
   * Modifies the specified conversation's properties.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.updateConversation; renaming it would change the client API."
  @summary("Update a conversation")
  @route("{conversation_id}")
  @post
  @operationId("updateConversation")
  updateConversation is OpenAIOperation<
    {
      /** The id of the conversation to update. */
      @path conversation_id: string;

      ...OpenAI.UpdateConversationBody;
      ...UserDelegationHeader;
    },
    OpenAI.ConversationResource
  >;

  /**
   * Retrieves the specified conversation and its metadata.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.getConversation; renaming it would change the client API."
  @summary("Retrieve a conversation")
  @route("{conversation_id}")
  @get
  @operationId("getConversation")
  getConversation is OpenAIOperation<
    {
      /** The id of the conversation to retrieve. */
      @path conversation_id: string;

      ...UserDelegationHeader;
    },
    OpenAI.ConversationResource
  >;

  /**
   * Removes the specified conversation resource from the current project.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.deleteConversation; renaming it would change the client API."
  @summary("Delete a conversation")
  @route("{conversation_id}")
  @delete
  @operationId("deleteConversation")
  deleteConversation is OpenAIOperation<
    {
      /** The id of the conversation to delete. */
      @path conversation_id: string;

      ...UserDelegationHeader;
    },
    OpenAI.DeletedConversationResource
  >;

  // Development note: the following listConversations operation is currently Foundry-specific.
  // It does not exist in the upstream OpenAI API as of 2025-09-23.

  /**
   * Returns the conversations available in the current project.
   */
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Preserve the existing listConversations response contract for backward compatibility."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.listConversations; renaming it would change the client API."
  @summary("List conversations")
  @get
  @operationId("listConversations")
  @list
  listConversations is OpenAIOperation<
    {
      ...CommonPageQueryParameters;
      ...AgentNameQueryParam;
      ...AgentIdQueryParam;
      ...UserDelegationHeader;
    },
    AgentsPagedResult<OpenAI.ConversationResource>
  >;

  /**
   * Adds one or more items to the specified conversation.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.createConversationItems; renaming it would change the client API."
  @summary("Create conversation items")
  @route("{conversation_id}/items")
  @post
  @operationId("createConversationItems")
  createConversationItems is OpenAIOperation<
    {
      /** The id of the conversation on which the item needs to be created. */
      @path conversation_id: string;

      /**
       * Additional fields to include in the response.
       * See the `include` parameter for listing Conversation items for more information.
       */
      @query include?: string[];

      /** The items to add to the conversation. You may add up to 20 items at a time. */
      #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Auto-suppressed warnings non-applicable rules during import."
      @maxItems(20)
      items: OpenAI.Item[];

      ...UserDelegationHeader;
    },
    OpenAI.ConversationItemList
  >;

  /**
   * Retrieves a specific item from the specified conversation.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.getConversationItem; renaming it would change the client API."
  @summary("Get a conversation item")
  @route("{conversation_id}/items/{item_id}")
  @get
  @operationId("getConversationItem")
  getConversationItem is OpenAIOperation<
    {
      /** The ID of the conversation that contains the item. */
      @path conversation_id: string;

      /** The id of the conversation item to retrieve. */
      @path item_id: string;

      ...UserDelegationHeader;
    },
    OpenAI.OutputItem
  >;

  /**
   * Removes the specified item from a conversation.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.deleteConversationItem; renaming it would change the client API."
  @summary("Delete a conversation item")
  @route("{conversation_id}/items/{item_id}")
  @delete
  @operationId("deleteConversationItem")
  deleteConversationItem is OpenAIOperation<
    {
      /** The id of the conversation on which the item needs to be deleted from. */
      @path conversation_id: string;

      /** The id of the conversation item to delete. */
      @path item_id: string;

      ...UserDelegationHeader;
    },
    OpenAI.ConversationResource
  >;

  /**
   * Returns the items belonging to the specified conversation.
   */
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Preserve the existing listConversationItems response contract for backward compatibility."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.listConversationItems; renaming it would change the client API."
  @summary("List conversation items")
  @route("{conversation_id}/items")
  @get
  @operationId("listConversationItems")
  @list
  listConversationItems is OpenAIOperation<
    {
      /** The id of the conversation on which the items needs to be listed. */
      @path conversation_id: string;

      ...CommonPageQueryParameters;
      ...ItemTypeQueryParameter;
      ...UserDelegationHeader;
    },
    AgentsPagedResult<OpenAI.OutputItem>
  >;
}
