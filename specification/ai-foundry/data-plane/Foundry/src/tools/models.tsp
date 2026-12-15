import "../memory-stores/models.tsp";

using Azure.Core.Experimental;
using TypeSpec.Versioning;
using TypeSpec.OpenAPI;

namespace Azure.AI.ProjectsInternal {
  using Azure.AI.Projects;

  union _PreviewAgentToolType {
    a2a_preview: "a2a_preview",
    bing_custom_search_preview: "bing_custom_search_preview",
    #deprecated "This legacy Browser Automation tool is deprecated and is no longer available. Please use the latest Browser Automation tool instead. See https://aka.ms/bat/docs."
    browser_automation_preview: "browser_automation_preview",
    fabric_dataagent_preview: "fabric_dataagent_preview",
    sharepoint_grounding_preview: "sharepoint_grounding_preview",
    memory_search_preview: "memory_search_preview",
    work_iq_preview: "work_iq_preview",
    fabric_iq_preview: "fabric_iq_preview",
    toolbox_search_preview: "toolbox_search_preview",
    web_iq_preview: "web_iq_preview",
    github_copilot_toolset_preview: "github_copilot_toolset_preview",
  }

  union _AgentToolType {
    a2a: "a2a",
    azure_ai_search: "azure_ai_search",
    azure_function: "azure_function",
    bing_grounding: "bing_grounding",
    browser_automation: "browser_automation",
    capture_structured_outputs: "capture_structured_outputs",
    openapi: "openapi",

    @removed(Versions.v1)
    memory_search: "memory_search",
  }

  union _MicrosoftCopilotAgentToolType {
    microsoft_copilot_toolset_preview: "microsoft_copilot_toolset_preview",
  }

  union _AgentIncludable {
    "memory_search_call.results",
  }

  /**
   * A Index resource.
   */
  model IndexResource {
    /**
     * An index connection ID in an IndexResource attached to this agent.
     */
    project_connection_id?: string;

    /**
     * The name of an index in an IndexResource attached to this agent.
     */
    index_name?: string;
  }

  /**
   * A set of project connection resources currently used by either the `bing_grounding`, `fabric_dataagent`, or `sharepoint_grounding` tools.
   */
  model ToolProjectConnectionList {
    /**
     * The project connections attached to this tool. There can be a maximum of 1 connection
     * resource attached to the tool.
     */
    @maxItems(1)
    project_connections?: ToolProjectConnection[];
  }

  /** Common configuration for an agent implementing the A2A protocol. */
  model A2AToolBase {
    /**
     * Base URL of the agent.
     */
    base_url?: url;

    /**
     * The path to the agent card relative to the `base_url`.
     * If not provided, defaults to  `/.well-known/agent-card.json`
     */
    agent_card_path?: string;

    /**
     * The connection ID in the project for the A2A server.
     * The connection stores authentication and other connection details needed to connect to the A2A server.
     */
    project_connection_id?: string;

    /**
     * When `true`, Foundry sends its credentials when fetching the remote
     * agent's Agent Card. The service defaults to `false` if a value is not
     * specified by the caller (anonymous fetch).
     */
    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    send_credentials_for_agent_card?: boolean = false;
  }
}

#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
namespace Azure.AI.Projects {
  //
  // Tool inputs -- definitions used before model evaluation to configure agents, threads, and messages
  //

  // Preview tools (must end with "_preview"):
  alias _PreviewAgentToolType = Azure.AI.ProjectsInternal._PreviewAgentToolType;

  // General availability tools:
  alias _AgentToolType = Azure.AI.ProjectsInternal._AgentToolType;

  alias _MicrosoftCopilotAgentToolType = Azure.AI.ProjectsInternal._MicrosoftCopilotAgentToolType;

  const PreviewTool = #{ required_previews: #["preview_tool"] };

  @@copyVariants(OpenAI.ToolType, Azure.AI.Projects._PreviewAgentToolType);
  @@copyVariants(OpenAI.ToolType, Azure.AI.Projects._AgentToolType);
  @@copyVariants(
    OpenAI.ToolType,
    Azure.AI.Projects._MicrosoftCopilotAgentToolType
  );

  alias _AgentIncludable = Azure.AI.ProjectsInternal._AgentIncludable;

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
  @@copyVariants(OpenAI.IncludeEnum, Azure.AI.Projects._AgentIncludable);

  /**
   * Deprecated name and description fields retained for SDK backward compatibility.
   */
  alias DeprecatedToolNameAndDescriptionExtension = {
    /**
     * Deprecated. This property is deprecated and will be removed in a future version.
     */
    #deprecated "This property is deprecated and will be removed in a future version."
    name?: string;

    /**
     * Deprecated. This property is deprecated and will be removed in a future version.
     */
    #deprecated "This property is deprecated and will be removed in a future version."
    description?: string;
  };

  /**
   * Deprecated tool_configs field retained for SDK backward compatibility.
   */
  alias DeprecatedToolConfigExtension = {
    /**
     * Deprecated. This property is deprecated and will be removed in a future version.
     */
    #deprecated "This property is deprecated and will be removed in a future version."
    tool_configs?: Record<ToolConfig>;
  };

  #suppress "@azure-tools/typespec-foundry-core/extensible-output-union" "Back compat: Existing closed union; adding a string variant would change generated SDK types."
  @doc("A customer-configurable Microsoft Copilot built-in tool.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[
        AgentDefinitionOptInKeys.microsoft_copilot_v1_preview
      ],
    }
  )
  union MicrosoftCopilotBuiltInTool {
    @doc("Read and search files in the harness workspace.")
    filesystem_read: "filesystem_read",

    @doc("Create and modify files in the harness workspace.")
    filesystem_write: "filesystem_write",

    @doc("Execute operating-system commands.")
    shell: "shell",

    @doc("Fetch content and search external network resources.")
    web: "web",

    @doc("Delegate work to additional agents.")
    subagents: "subagents",
  }

  @doc("The default enablement setting for Microsoft Copilot built-in tools.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[
        AgentDefinitionOptInKeys.microsoft_copilot_v1_preview
      ],
    }
  )
  model MicrosoftCopilotToolsetDefaultConfig {
    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @doc("Whether built-in tools are enabled by default. Defaults to true.")
    enabled?: boolean = true;
  }

  @doc("An enablement override for a Microsoft Copilot built-in tool.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[
        AgentDefinitionOptInKeys.microsoft_copilot_v1_preview
      ],
    }
  )
  model MicrosoftCopilotToolsetConfig {
    @doc("The built-in tool to configure.")
    name: MicrosoftCopilotBuiltInTool;

    @doc("Whether the built-in tool is enabled. If omitted, the toolset default applies.")
    enabled?: boolean;
  }

  @doc("Configuration overrides for Microsoft Copilot built-in tools.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[
        AgentDefinitionOptInKeys.microsoft_copilot_v1_preview
      ],
    }
  )
  model MicrosoftCopilotToolsetPreview extends OpenAI.Tool {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    @doc("The type of the toolset. Always `microsoft_copilot_toolset_preview`.")
    type: "microsoft_copilot_toolset_preview";

    @doc("The default configuration for built-in tools. If omitted, built-in tools are enabled by default.")
    default_config?: MicrosoftCopilotToolsetDefaultConfig;

    @doc("Per-tool configuration overrides. Duplicate built-in tool names are not allowed.")
    configs?: MicrosoftCopilotToolsetConfig[];
  }

  #suppress "@azure-tools/typespec-foundry-core/extensible-output-union" "Back compat: Existing closed union; adding a string variant would change generated SDK types."
  @doc("The legacy GitHub Copilot built-in tool names retained for compatibility. Use `MicrosoftCopilotBuiltInTool` for new integrations.")
  union GitHubCopilotBuiltInTool {
    @doc("Read and search files in the harness workspace.")
    filesystem_read: "filesystem_read",

    @doc("Create and modify files in the harness workspace.")
    filesystem_write: "filesystem_write",

    @doc("Execute operating-system commands.")
    shell: "shell",

    @doc("Fetch content and search external network resources.")
    web: "web",

    @doc("Delegate work to additional agents.")
    subagents: "subagents",
  }

  @doc("The legacy default enablement setting retained for compatibility. Use `MicrosoftCopilotToolsetDefaultConfig` for new integrations.")
  model GitHubCopilotToolsetDefaultConfig {
    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @doc("Whether built-in tools are enabled by default. Defaults to true.")
    enabled?: boolean = true;
  }

  @doc("The legacy per-tool enablement override retained for compatibility. Use `MicrosoftCopilotToolsetConfig` for new integrations.")
  model GitHubCopilotToolsetConfig {
    @doc("The built-in tool to configure.")
    name: GitHubCopilotBuiltInTool;

    @doc("Whether the built-in tool is enabled. If omitted, the toolset default applies.")
    enabled?: boolean;
  }

  @doc("The legacy GitHub Copilot toolset retained for compatibility. Use `MicrosoftCopilotToolsetPreview` for new integrations.")
  @extension(
    "x-ms-foundry-meta",
    #{
      required_previews: #[AgentDefinitionOptInKeys.github_copilot_v1_preview],
    }
  )
  model GitHubCopilotToolsetPreview extends OpenAI.Tool {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    @doc("The legacy type of the toolset. Always `github_copilot_toolset_preview`; use `microsoft_copilot_toolset_preview` for new integrations.")
    type: "github_copilot_toolset_preview";

    @doc("The default configuration for built-in tools. If omitted, built-in tools are enabled by default.")
    default_config?: GitHubCopilotToolsetDefaultConfig;

    @doc("Per-tool configuration overrides. Duplicate built-in tool names are not allowed.")
    configs?: GitHubCopilotToolsetConfig[];
  }

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
  @@copyProperties(
    OpenAI.MCPTool,
    {
      /**
       * The connection ID in the project for the MCP server. The connection stores authentication and other connection details needed to connect to the MCP server.
       */
      project_connection_id?: string,

      ...DeprecatedToolConfigExtension,
    }
  );

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
  @@copyProperties(
    OpenAI.WebSearchTool,
    {
      ...DeprecatedToolNameAndDescriptionExtension,
      ...DeprecatedToolConfigExtension,

      /**
       * The project connections attached to this tool. There can be a maximum of 1 connection
       * resource attached to the tool.
       */
      custom_search_configuration?: WebSearchConfiguration,
    }
  );

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
  @@copyProperties(
    OpenAI.CodeInterpreterTool,
    {
      ...DeprecatedToolNameAndDescriptionExtension,
      ...DeprecatedToolConfigExtension,
    }
  );

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
  @@copyProperties(
    OpenAI.ImageGenTool,
    {
      ...DeprecatedToolNameAndDescriptionExtension,
      ...DeprecatedToolConfigExtension,
    }
  );

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
  @@copyProperties(
    OpenAI.LocalShellToolParam,
    {
      ...DeprecatedToolNameAndDescriptionExtension,
      ...DeprecatedToolConfigExtension,
    }
  );

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
  @@copyProperties(
    OpenAI.FunctionShellToolParam,
    {
      ...DeprecatedToolNameAndDescriptionExtension,
      ...DeprecatedToolConfigExtension,
    }
  );

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
  @@copyProperties(
    OpenAI.FileSearchTool,
    {
      ...DeprecatedToolNameAndDescriptionExtension,
      ...DeprecatedToolConfigExtension,
    }
  );

  /**
   * A web search configuration for bing custom search
   */
  model WebSearchConfiguration {
    /**
     * Project connection id for grounding with bing custom search
     */
    project_connection_id: string;

    /**
     * Name of the custom configuration instance given to config.
     */
    instance_name: string;
  }

  /**
   * The input definition information for a bing grounding search tool as used to configure an agent.
   */
  model BingGroundingTool extends OpenAI.Tool {
    /**
     * The object type, which is always 'bing_grounding'.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "bing_grounding";

    ...DeprecatedToolNameAndDescriptionExtension;
    ...DeprecatedToolConfigExtension;

    /**
     * The bing grounding search tool parameters.
     */
    bing_grounding: BingGroundingSearchToolParameters;
  }

  /**
   * The fabric data agent tool parameters.
   */
  @extension("x-ms-foundry-meta", PreviewTool)
  model FabricDataAgentToolParameters {
    /**
     * The project connections attached to this tool. There can be a maximum of 1 connection
     * resource attached to the tool.
     */
    @maxItems(1)
    project_connections?: ToolProjectConnection[];
  }

  /**
   * The input definition information for a Microsoft Fabric tool as used to configure an agent.
   */
  @extension("x-ms-foundry-meta", PreviewTool)
  model MicrosoftFabricPreviewTool extends OpenAI.Tool {
    /**
     * The object type, which is always 'fabric_dataagent_preview'.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "fabric_dataagent_preview";

    /**
     * The fabric data agent tool parameters.
     */
    fabric_dataagent_preview: FabricDataAgentToolParameters;
  }

  /**
   * The sharepoint grounding tool parameters.
   */
  @extension("x-ms-foundry-meta", PreviewTool)
  model SharepointGroundingToolParameters {
    /**
     * The project connections attached to this tool. There can be a maximum of 1 connection
     * resource attached to the tool.
     */
    @maxItems(1)
    project_connections?: ToolProjectConnection[];
  }

  /**
   * The input definition information for a sharepoint tool as used to configure an agent.
   */
  @extension("x-ms-foundry-meta", PreviewTool)
  model SharepointPreviewTool extends OpenAI.Tool {
    /**
     * The object type, which is always 'sharepoint_grounding_preview'.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "sharepoint_grounding_preview";

    /**
     * The sharepoint grounding tool parameters.
     */
    sharepoint_grounding_preview: SharepointGroundingToolParameters;
  }

  /**
   * The input definition information for an Azure AI search tool as used to configure an agent.
   */
  model AzureAISearchTool extends OpenAI.Tool {
    /**
     * The object type, which is always 'azure_ai_search'.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "azure_ai_search";

    ...DeprecatedToolNameAndDescriptionExtension;
    ...DeprecatedToolConfigExtension;

    /**
     * The azure ai search index resource.
     */
    azure_ai_search: AzureAISearchToolResource;
  }

  /**
   * A set of index resources used by the `azure_ai_search` tool.
   */
  model AzureAISearchToolResource {
    /**
     * The indices attached to this agent. There can be a maximum of 1 index
     * resource attached to the agent.
     */
    @maxItems(1)
    indexes: AISearchIndexResource[];
  }

  alias IndexResource = Azure.AI.ProjectsInternal.IndexResource;

  /**
   * A AI Search Index resource.
   */
  model AISearchIndexResource {
    ...IndexResource;

    /**
     *  Type of query in an AIIndexResource attached to this agent.
     */
    query_type?: AzureAISearchQueryType;

    /**
     * Number of documents to retrieve from search and present to the model.
     */
    top_k?: int32;

    /**
     *  filter string for search resource. [Learn more here](https://learn.microsoft.com/azure/search/search-filters).
     */
    filter?: string;

    /**
     * Index asset id for search resource.
     */
    index_asset_id?: string;
  }

  /** Available query types for Azure AI Search tool. */
  union AzureAISearchQueryType {
    string,

    /** Query type `simple` */
    simple: "simple",

    /** Query type `semantic` */
    semantic: "semantic",

    /** Query type `vector` */
    vector: "vector",

    /** Query type `vector_simple_hybrid` */
    vector_simple_hybrid: "vector_simple_hybrid",

    /** Query type `vector_semantic_hybrid` */
    vector_semantic_hybrid: "vector_semantic_hybrid",
  }

  /**
   * The input definition information for an OpenAPI tool as used to configure an agent.
   */
  model OpenApiTool extends OpenAI.Tool {
    /**
     * The object type, which is always 'openapi'.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "openapi";

    ...DeprecatedToolConfigExtension;

    /**
     * The openapi function definition.
     */
    openapi: OpenApiFunctionDefinition;
  }

  /**
   * The input definition information for a Bing custom search tool as used to configure an agent.
   */
  @extension("x-ms-foundry-meta", PreviewTool)
  model BingCustomSearchPreviewTool extends OpenAI.Tool {
    /**
     * The object type, which is always 'bing_custom_search_preview'.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "bing_custom_search_preview";

    /**
     * The bing custom search tool parameters.
     */
    bing_custom_search_preview: BingCustomSearchToolParameters;
  }

  /**
   * The input definition information for a Browser Automation Tool, as used to configure an Agent.
   * BrowserAutomationPreviewTool is deprecated.
   * Please use BrowserAutomationTool instead.
   * See https://aka.ms/bat/docs for more information on Browser automation tool.
   */
  #deprecated "This legacy Browser Automation tool is deprecated and is no longer available. Please use the latest Browser Automation tool instead. See https://aka.ms/bat/docs."
  @extension("x-ms-foundry-meta", PreviewTool)
  model BrowserAutomationPreviewTool extends OpenAI.Tool {
    /**
     * The object type, which is always 'browser_automation_preview'.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "browser_automation_preview";

    /**
     * The Browser Automation Tool parameters.
     */
    browser_automation_preview: BrowserAutomationToolParameters;
  }

  /**
   * The input definition information for a Browser Automation Tool, as used to configure an Agent.
   */
  model BrowserAutomationTool extends OpenAI.Tool {
    /**
     * The object type, which is always 'browser_automation'.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "browser_automation";

    /**
     * The Browser Automation Tool parameters.
     */
    browser_automation: BrowserAutomationToolParameters;
  }

  /**
   * Definition of input parameters for the Browser Automation Tool.
   */
  model BrowserAutomationToolParameters {
    /**
     * The project connection parameters associated with the Browser Automation Tool.
     */
    connection: BrowserAutomationToolConnectionParameters;
  }

  /**
   * Definition of input parameters for the connection used by the Browser Automation Tool.
   */
  model BrowserAutomationToolConnectionParameters {
    /**
     * The ID of the project connection to your Azure Playwright resource.
     */
    project_connection_id: string;
  }

  /**
   * The input definition information for an Azure Function Tool, as used to configure an Agent.
   */
  model AzureFunctionTool extends OpenAI.Tool {
    /**
     * The object type, which is always 'browser_automation'.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "azure_function";

    ...DeprecatedToolConfigExtension;

    /**
     * The Azure Function Tool definition.
     */
    azure_function: AzureFunctionDefinition;
  }

  /**
   * The definition of Azure function.
   */
  model AzureFunctionDefinition {
    /**
     * The definition of azure function and its parameters.
     */
    #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Type kept for backward compatibility"
    function: {
      /**
       * The name of the function to be called.
       */
      name: string;

      /**
       * A description of what the function does, used by the model to choose when and how to call the function.
       */
      description?: string;

      /**
       * The parameters the functions accepts, described as a JSON Schema object.
       */
      #suppress "@azure-tools/typespec-azure-core/no-unknown" "External API shape takes an arbitrary json"
      parameters: Record<unknown>;
    };

    /**
     * Input storage queue. The queue storage trigger runs a function as messages are added to it.
     */
    input_binding: AzureFunctionBinding;

    /**
     * Output storage queue. The function writes output to this queue when the input items are processed.
     */
    output_binding: AzureFunctionBinding;
  }

  /**
   * The input definition information for an openapi function.
   */
  model OpenApiFunctionDefinition {
    /**
     * The name of the function to be called.
     */
    name: string;

    /**
     * A description of what the function does, used by the model to choose when and how to call the function.
     */
    description?: string;

    /**
     * The openapi function shape, described as a JSON Schema object.
     */
    spec: Record<unknown>;

    /**
     * Open API authentication details
     */
    auth: OpenApiAuthDetails;

    /**
     * List of OpenAPI spec parameters that will use user-provided defaults
     */
    default_params?: string[];

    /**
     * List of function definitions used by OpenApi tool
     */
    @visibility(Lifecycle.Read)
    functions?: {
      /**
       * The name of the function to be called.
       */
      name: string;

      /**
       * A description of what the function does, used by the model to choose when and how to call the function.
       */
      description?: string;

      /**
       * The parameters the functions accepts, described as a JSON Schema object.
       */
      #suppress "@azure-tools/typespec-azure-core/no-unknown" "External API shape takes an arbitrary json"
      parameters: Record<unknown>;
    }[];
  }

  /**
   * Authentication type for OpenApi endpoint. Allowed types are:
   * - Anonymous (no authentication required)
   * - Project Connection (requires project_connection_id to endpoint, as setup in AI Foundry)
   * - Managed_Identity (requires audience for identity based auth)
   */
  union OpenApiAuthType {
    anonymous: "anonymous",
    project_connection: "project_connection",
    managedIdentity: "managed_identity",
    string,
  }

  /**
   * authentication details for OpenApiFunctionDefinition
   */
  @discriminator("type")
  model OpenApiAuthDetails {
    /**
     * The type of authentication, must be anonymous/project_connection/managed_identity
     */
    type: OpenApiAuthType;
  }

  /**
   * Security details for OpenApi anonymous authentication
   */
  model OpenApiAnonymousAuthDetails extends OpenApiAuthDetails {
    /**
     * The object type, which is always 'anonymous'.
     */
    type: OpenApiAuthType.anonymous;
  }

  /**
   * Security details for OpenApi project connection authentication
   */
  model OpenApiProjectConnectionAuthDetails extends OpenApiAuthDetails {
    /**
     * The object type, which is always 'project_connection'.
     */
    type: OpenApiAuthType.project_connection;

    /**
     * Project connection auth security details
     */
    security_scheme: OpenApiProjectConnectionSecurityScheme;
  }

  /**
   * Security details for OpenApi managed_identity authentication
   */
  model OpenApiManagedAuthDetails extends OpenApiAuthDetails {
    /**
     * The object type, which is always 'managed_identity'.
     */
    type: OpenApiAuthType.managedIdentity;

    /**
     * Connection auth security details
     */
    security_scheme: OpenApiManagedSecurityScheme;
  }

  /**
   * Security scheme for OpenApi managed_identity authentication
   */
  model OpenApiManagedSecurityScheme {
    /**
     * Authentication scope for managed_identity auth type
     */
    audience: string;
  }

  /**
   * Security scheme for OpenApi managed_identity authentication
   */
  model OpenApiProjectConnectionSecurityScheme {
    /**
     * Project connection id for Project Connection auth type
     */
    project_connection_id: string;
  }

  /**
   * A project connection resource.
   */
  model ToolProjectConnection {
    /**
     * A project connection in a ToolProjectConnectionList attached to this tool.
     */
    project_connection_id: string;
  }

  alias ToolProjectConnectionList = Azure.AI.ProjectsInternal.ToolProjectConnectionList;

  /**
   * Search configuration for Bing Grounding
   */
  model BingGroundingSearchConfiguration {
    /**
     * Project connection id for grounding with bing search
     */
    project_connection_id: string;

    /**
     * The market where the results come from.
     */
    market?: string;

    /**
     * The language to use for user interface strings when calling Bing API.
     */
    set_lang?: string;

    /**
     * The number of search results to return in the bing api response
     */
    count?: int64;

    /**
     * Filter search results by a specific time range. See [accepted values here](https://learn.microsoft.com/bing/search-apis/bing-web-search/reference/query-parameters).
     */
    freshness?: string;
  }

  /**
   * The bing grounding search tool parameters.
   */
  model BingGroundingSearchToolParameters {
    /**
     * The search configurations attached to this tool. There can be a maximum of 1
     * search configuration resource attached to the tool.
     */
    @maxItems(1)
    search_configurations: BingGroundingSearchConfiguration[];
  }

  /**
   * The bing custom search tool parameters.
   */
  @extension("x-ms-foundry-meta", PreviewTool)
  model BingCustomSearchToolParameters {
    /**
     * The project connections attached to this tool. There can be a maximum of 1 connection
     * resource attached to the tool.
     */
    @maxItems(1)
    search_configurations: BingCustomSearchConfiguration[];
  }

  /**
   * A bing custom search configuration.
   */
  @extension("x-ms-foundry-meta", PreviewTool)
  model BingCustomSearchConfiguration {
    /**
     * Project connection id for grounding with bing search
     */
    project_connection_id: string;

    /**
     * Name of the custom configuration instance given to config.
     */
    instance_name: string;

    /**
     * The market where the results come from.
     */
    market?: string;

    /**
     * The language to use for user interface strings when calling Bing API.
     */
    set_lang?: string;

    /**
     * The number of search results to return in the bing api response
     */
    count?: int64;

    /**
     * Filter search results by a specific time range. See [accepted values here](https://learn.microsoft.com/bing/search-apis/bing-web-search/reference/query-parameters).
     */
    freshness?: string;
  }

  /**
   * The structure for keeping storage queue name and URI.
   */
  model AzureFunctionBinding {
    /**
     * The type of binding, which is always 'storage_queue'.
     */
    type: "storage_queue";

    /**
     * Storage queue.
     */
    storage_queue: AzureFunctionStorageQueue;
  }

  /**
   * The structure for keeping storage queue name and URI.
   */
  model AzureFunctionStorageQueue {
    /**
     * URI to the Azure Storage Queue service allowing you to manipulate a queue.
     */
    queue_service_endpoint: string;

    /**
     * The name of an Azure function storage queue.
     */
    queue_name: string;
  }

  /**
   * A structured output that can be produced by the agent.
   */
  model StructuredOutputDefinition {
    /**
     * The name of the structured output.
     */
    name: string;

    /**
     * A description of the output to emit. Used by the model to determine when to emit the output.
     */
    description: string;

    /**
     * The JSON schema for the structured output.
     */
    schema: Record<unknown>;

    @doc("""
      Whether to enforce strict validation. Default `true`.
      """)
    strict: boolean | null;
  }

  /**
   * A tool for capturing structured outputs
   */
  model CaptureStructuredOutputsTool extends OpenAI.Tool {
    /**
     * The type of the tool. Always `capture_structured_outputs`.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "capture_structured_outputs";

    ...DeprecatedToolNameAndDescriptionExtension;
    ...DeprecatedToolConfigExtension;

    /**
     * The structured outputs to capture from the model.
     */
    outputs: StructuredOutputDefinition;
  }

  /** Supported A2A protocol versions. */
  union A2AProtocolVersion {
    string,

    /** A2A protocol version 1.0. */
    v1_0: "1.0",
  }

  alias A2AToolBase = Azure.AI.ProjectsInternal.A2AToolBase;

  /**
   * An agent implementing the A2A protocol.
   */
  @extension("x-ms-foundry-meta", PreviewTool)
  model A2APreviewTool extends OpenAI.Tool {
    /**
     * The type of the tool. Always `"a2a_preview`.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "a2a_preview";

    ...A2AToolBase;
  }

  /**
   * An agent implementing the A2A protocol.
   */
  model A2ATool extends OpenAI.Tool {
    /**
     * The type of the tool. Always `"a2a"`.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "a2a";

    ...A2AToolBase;

    /**
     * The A2A protocol version supported by the agent.
     */
    a2a_version: A2AProtocolVersion;
  }

  /**
   * A WorkIQ server-side tool.
   */
  @extension("x-ms-foundry-meta", PreviewTool)
  model WorkIQPreviewTool extends OpenAI.Tool {
    /**
     * The object type, which is always 'work_iq_preview'.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "work_iq_preview";

    /**
     * The ID of the WorkIQ project connection.
     */
    project_connection_id: string;
  }

  /**
   * A FabricIQ server-side tool.
   */
  @extension("x-ms-foundry-meta", PreviewTool)
  model FabricIQPreviewTool extends OpenAI.Tool {
    /**
     * The object type, which is always 'fabric_iq_preview'.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "fabric_iq_preview";

    /**
     * The ID of the FabricIQ project connection.
     */
    project_connection_id: string;

    /**
     * (Optional) The label of the FabricIQ MCP server to connect to.
     */
    server_label?: string;

    /**
     * (Optional) The URL of the FabricIQ MCP server. If not provided, the URL from the project connection will be used.
     */
    server_url?: url;

    /**
     * (Optional) Whether the agent requires approval before executing actions. Default is always.
     */
    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    #suppress "@azure-tools/typespec-autorest/union-unsupported" "require_approval uses OpenAI union type."
    #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Type kept for backward compatibility"
    require_approval?: OpenAI.MCPToolRequireApproval | string | null = "always";
  }

  /**
   * A WebIQ server-side tool.
   */
  @extension("x-ms-foundry-meta", PreviewTool)
  model WebIQPreviewTool extends OpenAI.Tool {
    /**
     * The object type, which is always 'web_iq_preview'.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "web_iq_preview";

    /**
     * The ID of the WebIQ project connection.
     */
    project_connection_id: string;

    /**
     * The label of the WebIQ MCP server to connect to. When omitted, the service defaults to connection name extracted from project_connection_id.
     */
    server_label?: string;

    /**
     * Whether the agent requires approval before executing actions. When omitted, the service defaults to "always".
     */
    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    #suppress "@azure-tools/typespec-autorest/union-unsupported" "require_approval uses OpenAI union type."
    #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Type kept for backward compatibility"
    require_approval?: OpenAI.MCPToolRequireApproval | string | null = "always";
  }

  /**
   * A tool for integrating memories into the agent.
   */
  @extension("x-ms-foundry-meta", PreviewTool)
  model MemorySearchPreviewTool extends OpenAI.Tool {
    /**
     * The type of the tool. Always `memory_search_preview`.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "memory_search_preview";

    /**
     * The name of the memory store to use.
     */
    memory_store_name: string;

    /**
     * The namespace used to group and isolate memories, such as a user ID.
     * Limits which memories can be retrieved or updated.
     * Use special variable `{{$userId}}` to scope memories to the current signed-in user.
     */
    scope: string;

    /**
     * Options for searching the memory store.
     */
    search_options?: MemorySearchOptions;

    /**
     * Time to wait before updating memories after inactivity (seconds). Default 300.
     */
    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    update_delay?: int32 = 300;
  }

  /**
   * A tool for integrating memories into the agent.
   */
  @removed(Versions.v1)
  model MemorySearchTool extends OpenAI.Tool {
    /**
     * The type of the tool. Always `memory_search_preview`.
     */
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
    type: "memory_search";

    /**
     * The name of the memory store to use.
     */
    memory_store_name: string;

    /**
     * The namespace used to group and isolate memories, such as a user ID.
     * Limits which memories can be retrieved or updated.
     * Use special variable `{{$userId}}` to scope memories to the current signed-in user.
     */
    scope: string;

    /**
     * Options for searching the memory store.
     */
    search_options?: MemorySearchOptions;

    /**
     * Time to wait before updating memories after inactivity (seconds). Default 300.
     */
    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    update_delay?: int32 = 300;
  }

  // ==============================================================================
  // Grounding Tool Call Status and Document Models
  // ==============================================================================

  @doc("The status of a tool call.")
  union ToolCallStatus {
    in_progress: "in_progress",
    completed: "completed",
    incomplete: "incomplete",
    failed: "failed",
  }

  // ==============================================================================
  // Tool Call Output Content Type
  // ==============================================================================

  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Output can be multiple types"
  #suppress "@azure-tools/typespec-client-generator-core/use-union-hierarchy" "Pre-existing API contract; preserve the existing API and SDK union representation."
  @doc("The output content from a tool call, which can be a dictionary, string, or array.")
  union ToolCallOutputContent {
    @doc("A dictionary/object output.")
    Record<unknown>,

    @doc("A string output.")
    string,

    @doc("An array output.")
    unknown[],
  }

  // ==============================================================================
  // Bing Grounding Tool Call Models
  // ==============================================================================

  @doc("A Bing grounding tool call.")
  model BingGroundingToolCall extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "bing_grounding_call";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("A JSON string of the arguments to pass to the tool.")
    arguments: string;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  @doc("The output of a Bing grounding tool call.")
  model BingGroundingToolCallOutput extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "bing_grounding_call_output";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("The output from the Bing grounding tool call.")
    output?: ToolCallOutputContent;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  // ==============================================================================
  // SharePoint Grounding Tool Call Models
  // ==============================================================================

  @doc("A SharePoint grounding tool call.")
  @extension("x-ms-foundry-meta", PreviewTool)
  model SharepointGroundingToolCall extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "sharepoint_grounding_preview_call";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("A JSON string of the arguments to pass to the tool.")
    arguments: string;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  @doc("The output of a SharePoint grounding tool call.")
  @extension("x-ms-foundry-meta", PreviewTool)
  model SharepointGroundingToolCallOutput extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "sharepoint_grounding_preview_call_output";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("The output from the SharePoint grounding tool call.")
    output?: ToolCallOutputContent;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  // ==============================================================================
  // Azure AI Search Tool Call Models
  // ==============================================================================

  @doc("An Azure AI Search tool call.")
  model AzureAISearchToolCall extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "azure_ai_search_call";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("A JSON string of the arguments to pass to the tool.")
    arguments: string;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  @doc("The output of an Azure AI Search tool call.")
  model AzureAISearchToolCallOutput extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "azure_ai_search_call_output";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("The output from the Azure AI Search tool call.")
    output?: ToolCallOutputContent;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  // ==============================================================================
  // Bing Custom Search Tool Call Models
  // ==============================================================================

  @doc("A Bing custom search tool call.")
  @extension("x-ms-foundry-meta", PreviewTool)
  model BingCustomSearchToolCall extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "bing_custom_search_preview_call";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("A JSON string of the arguments to pass to the tool.")
    arguments: string;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  @doc("The output of a Bing custom search tool call.")
  @extension("x-ms-foundry-meta", PreviewTool)
  model BingCustomSearchToolCallOutput extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "bing_custom_search_preview_call_output";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("The output from the Bing custom search tool call.")
    output?: ToolCallOutputContent;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  // ==============================================================================
  // OpenAPI Tool Call Models
  // ==============================================================================

  @doc("An OpenAPI tool call.")
  model OpenApiToolCall extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "openapi_call";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("The name of the OpenAPI operation being called.")
    name: string;

    @doc("A JSON string of the arguments to pass to the tool.")
    arguments: string;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  @doc("The output of an OpenAPI tool call.")
  model OpenApiToolCallOutput extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "openapi_call_output";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("The name of the OpenAPI operation that was called.")
    name: string;

    @doc("The output from the OpenAPI tool call.")
    output?: ToolCallOutputContent;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  // ==============================================================================
  // Browser Automation Tool Call Models
  // ==============================================================================

  @doc("A browser automation tool call.")
  model BrowserAutomationToolCall extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "browser_automation_preview_call";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("A JSON string of the arguments to pass to the tool.")
    arguments: string;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  @doc("The output of a browser automation tool call.")
  model BrowserAutomationToolCallOutput extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "browser_automation_preview_call_output";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("The output from the browser automation tool call.")
    output?: ToolCallOutputContent;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  // ==============================================================================
  // Fabric DataAgent Tool Call Models
  // ==============================================================================

  @doc("A Fabric data agent tool call.")
  @extension("x-ms-foundry-meta", PreviewTool)
  model FabricDataAgentToolCall extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "fabric_dataagent_preview_call";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("A JSON string of the arguments to pass to the tool.")
    arguments: string;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  @doc("The output of a Fabric data agent tool call.")
  @extension("x-ms-foundry-meta", PreviewTool)
  model FabricDataAgentToolCallOutput extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "fabric_dataagent_preview_call_output";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("The output from the Fabric data agent tool call.")
    output?: ToolCallOutputContent;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  // ==============================================================================
  // Azure Function Tool Call Models
  // ==============================================================================

  @doc("An Azure Function tool call.")
  model AzureFunctionToolCall extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "azure_function_call";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("The name of the Azure Function being called.")
    name: string;

    @doc("A JSON string of the arguments to pass to the tool.")
    arguments: string;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  @doc("The output of an Azure Function tool call.")
  model AzureFunctionToolCallOutput extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "azure_function_call_output";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("The name of the Azure Function that was called.")
    name: string;

    @doc("The output from the Azure Function tool call.")
    output?: ToolCallOutputContent;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  // ==============================================================================
  // A2A (Agent-to-Agent) Tool Call Models
  // ==============================================================================

  @doc("An A2A (Agent-to-Agent) tool call.")
  @extension("x-ms-foundry-meta", PreviewTool)
  model A2AToolCall extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "a2a_preview_call";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("The name of the A2A agent card being called.")
    name: string;

    @doc("A JSON string of the arguments to pass to the tool.")
    arguments: string;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  @doc("The output of an A2A (Agent-to-Agent) tool call.")
  @extension("x-ms-foundry-meta", PreviewTool)
  model A2AToolCallOutput extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "a2a_preview_call_output";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("The name of the A2A agent card that was called.")
    name: string;

    @doc("The output from the A2A tool call.")
    output?: ToolCallOutputContent;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  // ==============================================================================
  // Memory Search Tool Call Models
  // ==============================================================================

  @doc("A memory search tool call.")
  @extension("x-ms-foundry-meta", PreviewTool)
  model MemorySearchToolCall extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "memory_search_call";

    @doc("The status of the tool call.")
    status: ToolCallStatus;

    @doc("The results returned from the memory search.")
    memories?: MemoryItem[] | null;
  }

  @doc("A memory command tool call.")
  @extension("x-ms-foundry-meta", PreviewTool)
  model MemoryCommandToolCall extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "memory_command_preview_call";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("A JSON string of the arguments to pass to the tool, including `action` (`remember` or `forget`) and `content`.")
    arguments: string;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }

  @doc("The output of a memory command tool call.")
  @extension("x-ms-foundry-meta", PreviewTool)
  model MemoryCommandToolCallOutput extends OpenAI.OutputItem {
    #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Back compat: OpenAI-compatible output item discriminator; the literal preserves generated SDK types. Root Foundry exempts it as OpenAI-only; SDK projections that omit the /openai routes still lint it."
    type: "memory_command_preview_call_output";

    @doc("The unique ID of the tool call generated by the model.")
    call_id: string;

    @doc("The status of the tool call.")
    status: ToolCallStatus;
  }
}
