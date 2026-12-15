import "../common/service.tsp";
import "../tools/models.tsp";
import "../agents/models.tsp";
import "../skills/models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Azure.AI.Projects;

/**
 * Per-tool configuration that controls tool visibility and search behavior.
 */
model ToolConfig {
  /**
   * When true, the tool is always included in agent context and visible in `tools/list`.
   * When false (default), the tool is hidden from `tools/list` and only discoverable via `tool_search`.
   */
  pin?: boolean;

  /**
   * Additional text indexed for tool_search. Supplements the native tool description
   * to improve discoverability. Does not alter `tools/list` output.
   */
  #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
  @maxLength(1000)
  additional_search_text?: string;
}

/**
 * Optional tool configuration extension for controlling tool visibility and search behavior.
 */
alias ToolConfigExtension = {
  /**
   * Per-tool configuration map. Keys are tool names or `*` (catch-all default).
   * Resolution order: exact tool name match takes priority over `*`.
   * Unknown tool names are silently ignored at runtime.
   */
  tool_configs?: Record<ToolConfig>;
};

/**
 * Optional name and description fields for tool definitions and nested tool configurations.
 */
alias ToolNameAndDescriptionExtension = {
  /**
   * Optional user-defined name for this tool or configuration.
   */
  name?: string;

  /**
   * Optional user-defined description for this tool or configuration.
   */
  description?: string;
};

/**
 * Spreads `Source`, changing the selected properties to optional.
 */
model WithFieldsOptional<Source, Keys extends string> {
  ...OmitProperties<Source, Keys>;
  ...PickProperties<OptionalProperties<Source>, Keys>;
}

/**
 * Spreads tool-specific fields from `Source`, excluding fields owned by `ToolboxTool`.
 */
alias ToolFields<Source> = {
  ...OmitProperties<Source, "name" | "description" | "type" | "tool_configs">;
};

alias ToolboxCodeInterpreterToolType = "code_interpreter";
alias ToolboxFileSearchToolType = "file_search";
alias ToolboxWebSearchToolType = "web_search";
alias ToolboxShellToolType = "shell";
alias ToolboxMCPToolType = "mcp";
alias ToolboxAzureAISearchToolType = "azure_ai_search";
alias ToolboxOpenApiToolType = "openapi";
alias ToolboxA2AToolType = "a2a";
alias ToolboxA2APreviewToolType = "a2a_preview";
alias ToolboxBrowserAutomationPreviewToolType = "browser_automation_preview";
alias ToolboxBrowserAutomationToolType = "browser_automation";
alias ToolboxReminderPreviewToolType = "reminder_preview";
alias ToolboxWorkIQPreviewToolType = "work_iq_preview";
alias ToolboxFabricIQPreviewToolType = "fabric_iq_preview";
alias ToolboxWebIQPreviewToolType = "web_iq_preview";
alias ToolboxSearchToolType = "toolbox_search";
alias ToolboxSearchPreviewToolType = "toolbox_search_preview";

/**
 * Supported tool types for tools stored in a toolbox.
 */
#suppress "@azure-tools/typespec-foundry-core/extensible-output-union" "Back compat: Existing closed union; adding a string variant would change generated SDK types."
union ToolboxToolType {
  code_interpreter: ToolboxCodeInterpreterToolType,
  file_search: ToolboxFileSearchToolType,
  web_search: ToolboxWebSearchToolType,
  mcp: ToolboxMCPToolType,
  azure_ai_search: ToolboxAzureAISearchToolType,
  openapi: ToolboxOpenApiToolType,
  a2a_preview: ToolboxA2APreviewToolType,
  #deprecated "This legacy Browser Automation tool is deprecated and is no longer available. Please use the latest Browser Automation tool instead. See https://aka.ms/bat/docs."
  browser_automation_preview: ToolboxBrowserAutomationPreviewToolType,
  reminder_preview: ToolboxReminderPreviewToolType,
  work_iq_preview: ToolboxWorkIQPreviewToolType,
  fabric_iq_preview: ToolboxFabricIQPreviewToolType,
  toolbox_search: ToolboxSearchToolType,
  toolbox_search_preview: ToolboxSearchPreviewToolType,
  a2a: ToolboxA2AToolType,
  shell: ToolboxShellToolType,
  web_iq_preview: ToolboxWebIQPreviewToolType,
  browser_automation: ToolboxBrowserAutomationToolType,
}

/**
 * An abstract representation of a tool stored in a toolbox.
 */
@discriminator("type")
model ToolboxTool {
  /**
   * The type of tool.
   */
  type: ToolboxToolType;

  ...ToolNameAndDescriptionExtension;
  ...ToolConfigExtension;
}

/**
 * A code interpreter tool stored in a toolbox.
 */
model CodeInterpreterToolboxTool extends ToolboxTool {
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxCodeInterpreterToolType;
  ...ToolFields<OpenAI.CodeInterpreterTool>;
}

/**
 * A file search tool stored in a toolbox.
 */
model FileSearchToolboxTool extends ToolboxTool {
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxFileSearchToolType;
  ...WithFieldsOptional<ToolFields<OpenAI.FileSearchTool>, "vector_store_ids">;
}

/**
 * A web search tool stored in a toolbox.
 */
model WebSearchToolboxTool extends ToolboxTool {
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxWebSearchToolType;
  ...ToolFields<OpenAI.WebSearchTool>;
}

/**
 * An execution environment for a shell tool stored in a toolbox. This environment model is scoped to toolbox configuration and does not modify the OpenAI shell environment contract.
 */
@discriminator("type")
model ToolboxShellEnvironment {
  /**
   * The type of the shell execution environment.
   */
  type: string;
}

/**
 * Network access policy for an automatically provisioned toolbox shell container.
 */
@discriminator("type")
model ToolboxShellNetworkPolicy {
  /**
   * The type of network access policy.
   */
  type: string;
}

/**
 * A network policy that disables outbound access from a toolbox shell container.
 */
model ToolboxShellNetworkPolicyDisabled extends ToolboxShellNetworkPolicy {
  /**
   * The type of network access policy. Always `disabled`.
   */
  type: "disabled";
}

/**
 * An automatically provisioned container environment for a shell tool stored in a toolbox.
 */
model ToolboxShellContainerAutoEnvironment extends ToolboxShellEnvironment {
  /**
   * The type of the shell execution environment. Always `container_auto`.
   */
  type: "container_auto";

  ...OmitProperties<OpenAI.ContainerAutoParam, "type" | "network_policy">;

  /**
   * The network access policy for the container. When omitted, the service defaults to disabled outbound network access.
   */
  network_policy?: ToolboxShellNetworkPolicy;
}

/**
 * An existing container environment for a shell tool stored in a toolbox.
 */
model ToolboxShellContainerReferenceEnvironment
  extends ToolboxShellEnvironment {
  /**
   * The type of the shell execution environment. Always `container_reference`.
   */
  type: "container_reference";

  ...OmitProperties<
    OpenAI.FunctionShellToolParamEnvironmentContainerReferenceParam,
    "type"
  >;
}

/**
 * A shell tool stored in a toolbox. This model is additive to toolbox configuration and does not modify the OpenAI tool contract or existing toolbox tool definitions.
 */
model ShellToolboxTool extends ToolboxTool {
  /**
   * The type of the tool. Always `shell`.
   */
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxShellToolType;

  ...OmitProperties<ToolFields<OpenAI.FunctionShellToolParam>, "environment">;

  /**
   * The environment in which shell commands are executed. Specify an automatically provisioned container or an existing container.
   */
  environment: ToolboxShellEnvironment;
}

/**
 * The source used to resolve a request header value for an MCP server.
 */
union MCPToolboxRequestHeaderBindingSource {
  string,

  /**
   * Resolve the value from headers supplied by the client.
   */
  client_headers: "client_headers",
}

/**
 * A binding that supplies a request header to an MCP server.
 */
model MCPToolboxRequestHeaderBinding {
  /**
   * The name of the HTTP header to forward to the MCP server. Must be a non-empty HTTP field-name token.
   */
  @minLength(1)
  @pattern("^[!#$%&'*+.^_`|~0-9A-Za-z-]+(?![\\s\\S])")
  header_name: string;

  /**
   * The source of the header value, for example `client_headers`.
   */
  source: MCPToolboxRequestHeaderBindingSource;

  /**
   * Whether the client must supply this header.
   */
  required: boolean;
}

/**
 * An MCP tool stored in a toolbox.
 */
model MCPToolboxTool extends ToolboxTool {
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxMCPToolType;
  ...ToolFields<OpenAI.MCPTool>;

  /**
   * Bindings that supply request headers to this MCP server.
   */
  request_header_bindings?: MCPToolboxRequestHeaderBinding[];
}

/**
 * An Azure AI Search tool stored in a toolbox.
 */
model AzureAISearchToolboxTool extends ToolboxTool {
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxAzureAISearchToolType;
  ...ToolFields<AzureAISearchTool>;
}

/**
 * An OpenAPI tool stored in a toolbox.
 */
model OpenApiToolboxTool extends ToolboxTool {
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxOpenApiToolType;
  ...ToolFields<OpenApiTool>;
}

/**
 * An A2A tool stored in a toolbox.
 */
model A2AToolboxTool extends ToolboxTool {
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxA2AToolType;
  ...ToolFields<A2ATool>;
}

/**
 * An A2A tool stored in a toolbox.
 */
@extension("x-ms-foundry-meta", PreviewTool)
model A2APreviewToolboxTool extends ToolboxTool {
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxA2APreviewToolType;
  ...ToolFields<A2APreviewTool>;
}

/**
 * A browser automation tool stored in a toolbox.
 * BrowserAutomationPreviewToolboxTool is deprecated.
 * Please use BrowserAutomationToolboxTool instead.
 * See https://aka.ms/bat/docs for more information on Browser automation tool.
 */
#deprecated "This legacy Browser Automation tool is deprecated and is no longer available. Please use the latest Browser Automation tool instead. See https://aka.ms/bat/docs."
@extension("x-ms-foundry-meta", PreviewTool)
model BrowserAutomationPreviewToolboxTool extends ToolboxTool {
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxBrowserAutomationPreviewToolType;
  #suppress "deprecated" "Intentional reuse of the legacy model for backward compatibility."
  ...ToolFields<BrowserAutomationPreviewTool>;
}

/**
 * A browser automation tool stored in a toolbox.
 */
model BrowserAutomationToolboxTool extends ToolboxTool {
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  @doc("Identifies a browser automation tool in the toolbox.")
  type: ToolboxBrowserAutomationToolType;

  ...ToolFields<BrowserAutomationTool>;
}

/**
 * A reminder tool stored in a toolbox.
 */
@extension("x-ms-foundry-meta", PreviewTool)
model ReminderPreviewToolboxTool extends ToolboxTool {
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxReminderPreviewToolType;
}

/**
 * A WorkIQ tool stored in a toolbox.
 */
@extension("x-ms-foundry-meta", PreviewTool)
model WorkIQPreviewToolboxTool extends ToolboxTool {
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxWorkIQPreviewToolType;
  ...ToolFields<WorkIQPreviewTool>;
}

/**
 * A FabricIQ tool stored in a toolbox.
 */
@extension("x-ms-foundry-meta", PreviewTool)
model FabricIQPreviewToolboxTool extends ToolboxTool {
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxFabricIQPreviewToolType;
  ...ToolFields<FabricIQPreviewTool>;
}

/**
 * A WebIQ tool stored in a toolbox.
 */
@extension("x-ms-foundry-meta", PreviewTool)
model WebIQPreviewToolboxTool extends ToolboxTool {
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxWebIQPreviewToolType;
  ...ToolFields<WebIQPreviewTool>;
}

/**
 * A toolbox search tool stored in a toolbox.
 */
@extension("x-ms-foundry-meta", PreviewTool)
model ToolboxSearchPreviewToolboxTool extends ToolboxTool {
  /**
   * The type of the tool. Always `toolbox_search_preview`.
   */
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxSearchPreviewToolType;
}

/**
 * A toolbox search tool stored in a toolbox.
 */
model ToolSearchToolboxTool extends ToolboxTool {
  /**
   * The type of the tool. Always `toolbox_search`.
   */
  #suppress "@azure-tools/typespec-foundry-core/use-union-variant-reference" "Modeling predates this rule; reference the union member when this model is next revised."
  type: ToolboxSearchToolType;
}
@doc("Policy configuration for a toolbox, including content safety and other governance settings.")
model ToolboxPolicies {
  @doc("Responsible AI content filtering configuration.")
  rai_config?: RaiConfig;
}

@doc("A skill source included in a toolbox.")
@discriminator("type")
model ToolboxSkill {
  @doc("The type of skill source.")
  type: string;
}

@doc("A reference to an existing skill to include in a toolbox.")
model ToolboxSkillReference extends ToolboxSkill {
  @doc("The type of skill source.")
  type: "skill_reference";

  @doc("The name of the skill.")
  name: SkillName;

  @doc("The version of the skill. If not specified, the skill's default version is used. When a version is specified, the reference is pinned to that immutable version.")
  version?: string;
}

@doc("The versions associated with a toolbox.")
model ToolboxVersions {
  @doc("The latest version of the toolbox.")
  latest: ToolboxVersionObject;
}

@doc("A toolbox that stores reusable tool definitions for agents.")
model ToolboxObject {
  @doc("The unique identifier of the toolbox.")
  id: string;

  #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
  @doc("The name of the toolbox.")
  @maxLength(256)
  name: string;

  @doc("The Unix timestamp (seconds) when the toolbox was last updated. This value changes when a new toolbox version is created or the toolbox is updated.")
  updated_at: FoundryTimestamp;

  @doc("The versions associated with the toolbox.")
  versions: ToolboxVersions;

  @doc("The version identifier that the toolbox currently points to. Defaults to the latest version. Can be changed via updateToolbox.")
  default_version: string;
}

@doc("A specific version of a toolbox.")
model ToolboxVersionObject {
  ...MetadataPropertyForResponse;

  @doc("The unique identifier of the toolbox version.")
  id: string;

  #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
  @doc("The name of the toolbox.")
  @maxLength(256)
  name: string;

  @doc("The version identifier of the toolbox. Toolbox versions are immutable and every update creates a new version.")
  version: string;

  #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
  @doc("A human-readable description of the toolbox.")
  @maxLength(512)
  description?: string;

  #suppress "@azure-tools/typespec-foundry-core/use-foundry-timestamp" "Back compat: Existing date-time wire format; changing it to Unix seconds would break clients."
  @doc("The Unix timestamp (seconds) when the toolbox version was created.")
  @encode("unixTimestamp", int32)
  created_at: utcDateTime;

  @doc("The list of tools contained in this toolbox version.")
  tools: ToolboxTool[];

  @doc("The list of skill sources included in this toolbox version.")
  skills?: ToolboxSkill[];

  @doc("Policy configuration for the toolbox version.")
  policies?: ToolboxPolicies;
}

alias CreateToolboxVersionRequest = {
  #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
  @doc("The name of the toolbox. If the toolbox does not exist, it will be created.")
  @path
  @maxLength(256)
  name: string;

  #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
  @doc("A human-readable description of the toolbox.")
  @maxLength(512)
  description?: string;

  @doc("Arbitrary key-value metadata to associate with the toolbox.")
  metadata?: Record<string>;

  @doc("The list of tools to include in this version.")
  tools: ToolboxTool[];

  @doc("The list of skill sources to include in this version. A skill reference specifies a skill name and optionally a version. If version is omitted, the skill's default version is used.")
  skills?: ToolboxSkill[];

  @doc("Policy configuration for this toolbox version.")
  policies?: ToolboxPolicies;
};

alias GetToolboxRequest = {
  @doc("The name of the toolbox to retrieve.")
  @path
  name: string;
};

alias GetToolboxVersionRequest = {
  @doc("The name of the toolbox.")
  @path
  name: string;

  @doc("The version identifier to retrieve.")
  @path
  version: string;
};

alias ListToolboxesRequest = {
  ...CommonPageQueryParameters;
};

alias ListToolboxVersionsRequest = {
  @doc("The name of the toolbox to list versions for.")
  @path
  name: string;

  ...CommonPageQueryParameters;
};

alias DeleteToolboxRequest = {
  @doc("The name of the toolbox to delete.")
  @path
  name: string;
};

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model UpdateToolboxRequest {
  @doc("The name of the toolbox to update.")
  @path
  name: string;

  @doc("The version identifier that the toolbox should point to. When set, the toolbox's default version will resolve to this version instead of the latest.")
  default_version: string;
}

alias DeleteToolboxVersionRequest = {
  @doc("The name of the toolbox.")
  @path
  name: string;

  @doc("The version identifier to delete.")
  @path
  version: string;
};
