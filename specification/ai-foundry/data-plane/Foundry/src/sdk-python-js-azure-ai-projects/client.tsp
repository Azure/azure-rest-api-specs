//
// This file is used for emitting the Python client (package azure-ai-projects) and
// the JS client (package @azure/ai-projects).
//

// Stable operations (GA routes) with preview features (optional opt-in request headers)
import "../agents/routes.tsp";
import "../evaluation-rules/routes.tsp";
import "../data_generation_jobs/routes.tsp";
import "../sdk-common/ops-relocation-datasets.tsp";

// Stable operation (GA routes) without preview features
import "../agent-insights/routes.tsp";
import "../agents-optimization/routes.tsp";
import "../agents-microsoft365/routes.tsp";
import "../connections/routes.tsp";
import "../datasets/routes.tsp";
import "../deployments/routes.tsp";
import "../indexes/routes.tsp";

// Beta operations (preview routes, requiring opt-in request header)
import "../voice-agents/routes.tsp";
import "../evaluation-taxonomies/routes.tsp";
import "../evaluators/routes.tsp";
import "../insights/routes.tsp";
import "../memory-stores/routes.tsp";
import "../model-router/routes.tsp";
import "../models/routes.tsp";
import "../red-teams/routes.tsp";
import "../routines/routes.tsp";
import "../schedules/routes.tsp";
import "../toolboxes/routes.tsp";
import "../skills/routes.tsp";
import "../agents-session-files/routes.tsp";
import "../agents-connection-authorizations/routes.tsp";
//import "../evaluation-suites/routes.tsp";

// Create a ".beta" subclient for the above beta operations
import "../sdk-common/ops-relocation-agents.tsp";
import "../sdk-common/ops-relocation-projects.tsp";
import "../sdk-common/error.default.tsp";

using Azure.ClientGenerator.Core;
using Azure.AI.Projects;

// --------------------------------------------------------------------------------
// Root client
// --------------------------------------------------------------------------------
@@clientName(Azure.AI.Projects, "AIProjectClient");

// --------------------------------------------------------------------------------
// Namespace remapping
// --------------------------------------------------------------------------------

// To fix circular dependency in Python, remaining OpenAI types are emitted as Azure.AI.Projects
@@clientNamespace(OpenAI, "azure.ai.projects", "python");
@@clientNamespace(Azure.AI.ProjectsInternal, "Azure.AI.Projects", "javascript");

// The original schemas below are not emitted as Python classes, but their client
// names are still checked for collisions, including the default language scope.
// The ...Base suffix only frees the existing public names for the Tool wrappers;
// it does not imply inheritance.
@@clientName(OpenAI.ApplyPatchToolParam, "ApplyPatchToolParamBase");
@@clientName(OpenAI.CodeInterpreterTool, "CodeInterpreterToolBase");
@@clientName(OpenAI.ComputerTool, "ComputerToolBase");
@@clientName(OpenAI.ComputerUsePreviewTool, "ComputerUsePreviewToolBase");
@@clientName(OpenAI.CustomToolParam, "CustomToolParamBase");
@@clientName(OpenAI.FileSearchTool, "FileSearchToolBase");
@@clientName(OpenAI.FunctionShellToolParam, "FunctionShellToolParamBase");
@@clientName(OpenAI.FunctionTool, "FunctionToolBase");
@@clientName(OpenAI.ImageGenTool, "ImageGenToolBase");
@@clientName(OpenAI.LocalShellToolParam, "LocalShellToolParamBase");
@@clientName(OpenAI.MCPTool, "MCPToolBase");
@@clientName(
  OpenAI.ProgrammaticToolCallingParam,
  "ProgrammaticToolCallingParamBase"
);
@@clientName(OpenAI.ToolSearchToolParam, "ToolSearchToolParamBase");
@@clientName(OpenAI.WebSearchPreviewTool, "WebSearchPreviewToolBase");
@@clientName(OpenAI.WebSearchTool, "WebSearchToolBase");

// Preserve the Python names used before OpenAI 1.34.1 and the names shipped in @azure/ai-projects 2.10.0.
// For example, OpenAI.ToolToolSearchToolParam emits ToolSearchToolParam, while
// OpenAI.ToolSearchToolParam (renamed ToolSearchToolParamBase) is not emitted.
@@clientName(OpenAI.ToolApplyPatchToolParam, "ApplyPatchToolParam");
@@clientName(OpenAI.ToolCodeInterpreterTool, "CodeInterpreterTool");
@@clientName(OpenAI.ToolComputerTool, "ComputerTool");
@@clientName(OpenAI.ToolComputerUsePreviewTool, "ComputerUsePreviewTool");
@@clientName(OpenAI.ToolCustomToolParam, "CustomToolParam");
@@clientName(OpenAI.ToolFileSearchTool, "FileSearchTool");
@@clientName(OpenAI.ToolFunctionShellToolParam, "FunctionShellToolParam");
@@clientName(OpenAI.ToolFunctionTool, "FunctionTool");
@@clientName(OpenAI.ToolImageGenTool, "ImageGenTool");
@@clientName(OpenAI.ToolLocalShellToolParam, "LocalShellToolParam");
@@clientName(OpenAI.ToolMcpTool, "MCPTool");
@@clientName(
  OpenAI.ToolProgrammaticToolCallingParam,
  "ProgrammaticToolCallingParam"
);
@@clientName(OpenAI.ToolToolSearchToolParam, "ToolSearchToolParam");
@@clientName(OpenAI.ToolWebSearchPreviewTool, "WebSearchPreviewTool");
@@clientName(OpenAI.ToolWebSearchTool, "WebSearchTool");

// Reuse the Tool subclasses in live APIs instead of emitting colliding standalone models.
@@alternateType(OpenAI.CustomToolParam, OpenAI.ToolCustomToolParam);
@@alternateType(OpenAI.MCPTool, OpenAI.ToolMcpTool);

// ********************************************************************************
// ********************************************************************************
// ********************************************************************************
//
//                       PART 1 - RELATED TO GA OPERATIONS
//
// ********************************************************************************
// ********************************************************************************
// ********************************************************************************

// --------------------------------------------------------------------------------
// Agents sub‐client
// --------------------------------------------------------------------------------

// Use short form method names
@@clientName(Agents.getAgent, "get");
@@clientName(Agents.deleteAgent, "delete");
@@clientName(Agents.listAgents, "list");
@@clientName(Agents.createAgentVersion, "createVersion");
@@clientName(Agents.getAgentVersion, "getVersion");
@@clientName(Agents.deleteAgentVersion, "deleteVersion");
@@clientName(Agents.listAgentVersions, "listVersions");
@@clientName(Agents.enableAgent, "enable");
@@clientName(Agents.disableAgent, "disable");

// Connection authorizations are agent operations: client.agents.get_authorization, grant_authorization, revoke_authorization.
@@clientLocation(ConnectionAuthorizations.getAuthorization, Agents);
@@clientLocation(ConnectionAuthorizations.grantAuthorization, Agents);
@@clientLocation(ConnectionAuthorizations.revokeAuthorization, Agents);
@@clientName(
  Agents.createAgentVersionFromManifest,
  "create_version_from_manifest",
  "python"
);

@@clientName(
  Microsoft365Publishing.publishAgentToMicrosoft365,
  "publish_to_microsoft365"
);
@@clientName(
  Microsoft365Publishing.unpublishAgentFromMicrosoft365,
  "unpublish_from_microsoft365"
);
@@clientName(
  Microsoft365Publishing.getMicrosoft365AppPackage,
  "get_microsoft365_package"
);
@@clientName(
  Microsoft365Publishing.getMicrosoft365PublishDefaults,
  "get_microsoft365_publish_defaults"
);
@@clientName(
  Microsoft365PublishResponse,
  "Microsoft365PublishResult",
  "python"
);
@@clientName(
  Microsoft365AppPackageResponse,
  "Microsoft365AppPackageResult",
  "python"
);

// Preserve the enum member names released in Python 2.10.0 to avoid a source-breaking rename.
// These Python-only overrides do not change wire values or JavaScript names.
@@clientName(
  ActivityProtocolAccessBoundary.read_1on1_manager,
  "READ1_ON1_MANAGER",
  "python"
);
@@clientName(
  ActivityProtocolAccessBoundary.read_1on1_developers,
  "READ1_ON1_DEVELOPERS",
  "python"
);
@@clientName(
  ActivityProtocolAccessBoundary.read_1on1_allowlisted,
  "READ1_ON1_ALLOWLISTED",
  "python"
);
@@clientName(
  ActivityProtocolAccessBoundary.read_1on1_tenant,
  "READ1_ON1_TENANT",
  "python"
);
@@clientName(
  ActivityProtocolAccessBoundary.write_1on1_manager,
  "WRITE1_ON1_MANAGER",
  "python"
);
@@clientName(
  ActivityProtocolAccessBoundary.write_1on1_developers,
  "WRITE1_ON1_DEVELOPERS",
  "python"
);
@@clientName(
  ActivityProtocolAccessBoundary.write_1on1_allowlisted,
  "WRITE1_ON1_ALLOWLISTED",
  "python"
);
@@clientName(
  ActivityProtocolAccessBoundary.write_1on1_tenant,
  "WRITE1_ON1_TENANT",
  "python"
);

// Exclude these operations entirely from the Python SDK.
// Note that JavaScript SDK already shipped 2.0.0 with these, so they can't be removed.
@@scope(Agents.createAgent, "!(python)");
@@scope(Agents.updateAgent, "!(python)");
@@scope(Agents.createAgentFromManifest, "!(python)");
@@scope(Agents.updateAgentFromManifest, "!(python)");

// Rename models ending with 'Object' to end with 'Details' for Python
@@clientName(AgentObject, "AgentDetails", "python");
@@clientName(AgentVersionObject, "AgentVersionDetails", "python");
@@clientName(Agents.patchAgentObject, "updateDetails", "python");

@@clientName(AgentObject, "Agent", "javascript");
@@clientName(AgentVersionObject, "AgentVersion", "javascript");

// Disambiguate the unwrapped definitions, even when they are not emitted.
@@clientName(
  OpenAI.ApplyPatchToolParam,
  "ApplyPatchToolParamDefinition",
  "javascript"
);
@@clientName(
  OpenAI.CodeInterpreterTool,
  "CodeInterpreterToolDefinition",
  "javascript"
);
@@clientName(OpenAI.ComputerTool, "ComputerToolDefinition", "javascript");
@@clientName(
  OpenAI.ComputerUsePreviewTool,
  "ComputerUsePreviewToolDefinition",
  "javascript"
);
@@clientName(OpenAI.CustomToolParam, "CustomToolParamDefinition", "javascript");
@@clientName(OpenAI.FileSearchTool, "FileSearchToolDefinition", "javascript");
@@clientName(
  OpenAI.FunctionShellToolParam,
  "FunctionShellToolParamDefinition",
  "javascript"
);
@@clientName(OpenAI.FunctionTool, "FunctionToolDefinition", "javascript");
@@clientName(OpenAI.ImageGenTool, "ImageGenToolDefinition", "javascript");
@@clientName(
  OpenAI.LocalShellToolParam,
  "LocalShellToolParamDefinition",
  "javascript"
);
@@clientName(OpenAI.MCPTool, "MCPToolDefinition", "javascript");
@@clientName(
  OpenAI.ProgrammaticToolCallingParam,
  "ProgrammaticToolCallingParamDefinition",
  "javascript"
);
@@clientName(
  OpenAI.ToolSearchToolParam,
  "ToolSearchToolParamDefinition",
  "javascript"
);
@@clientName(
  OpenAI.WebSearchPreviewTool,
  "WebSearchPreviewToolDefinition",
  "javascript"
);
@@clientName(OpenAI.WebSearchTool, "WebSearchToolDefinition", "javascript");

// Anonymous helper names are derived from TypeSpec names, not their clientName overrides.
#suppress "@azure-tools/typespec-client-generator-core/use-union-hierarchy" "Preserve the released JavaScript helper aliases for heterogeneous unions without changing their variants."
namespace JavaScriptToolCompatibility {
  // The JS emitter's literal-name escape preserves the public aliases' leading underscores.
  @clientName("$DO_NOT_NORMALIZE$_CodeInterpreterToolContainer", "javascript")
  union CodeInterpreterToolContainer {
    string,
    OpenAI.AutoCodeInterpreterToolParam,
  }

  @clientName("$DO_NOT_NORMALIZE$_MCPToolAllowedTools", "javascript")
  union MCPToolAllowedTools {
    string[],
    OpenAI.MCPToolFilter,
  }

  @clientName("$DO_NOT_NORMALIZE$_MCPToolRequireApproval", "javascript")
  union MCPToolRequireApproval {
    OpenAI.MCPToolRequireApproval,
    "always",
    "never",
  }

  @clientName("$DO_NOT_NORMALIZE$_FileSearchToolFiltersValue", "javascript")
  union FileSearchToolFiltersValueItems {
    string,
    numeric,
  }

  union FileSearchToolFiltersValue {
    string,
    numeric,
    boolean,
    FileSearchToolFiltersValueItems[],
  }

  @clientName("$DO_NOT_NORMALIZE$_FileSearchToolFiltersFilter", "javascript")
  union FileSearchToolFiltersFilter {
    OpenAI.ComparisonFilter,
    OpenAI.CompoundFilter,
  }
}

@@alternateType(
  OpenAI.ToolCodeInterpreterTool.container,
  JavaScriptToolCompatibility.CodeInterpreterToolContainer,
  "javascript"
);
@@alternateType(
  OpenAI.ToolMcpTool.allowed_tools,
  JavaScriptToolCompatibility.MCPToolAllowedTools | null,
  "javascript"
);
@@alternateType(
  OpenAI.ToolMcpTool.require_approval,
  JavaScriptToolCompatibility.MCPToolRequireApproval | null,
  "javascript"
);
@@alternateType(
  OpenAI.ComparisonFilter.value,
  JavaScriptToolCompatibility.FileSearchToolFiltersValue,
  "javascript"
);
@@alternateType(
  OpenAI.CompoundFilter.filters,
  JavaScriptToolCompatibility.FileSearchToolFiltersFilter[],
  "javascript"
);

// Preserve the released Python annotation list[Union[ComparisonFilter, Any]] instead of
// list[Union[ComparisonFilter, CompoundFilter]], which would be a breaking change.
@@alternateType(
  OpenAI.CompoundFilter.filters,
  (OpenAI.ComparisonFilter | OpenAI.CompoundFilter | unknown)[]
);

// Preserve the existing JavaScript operation name.
@@clientName(EvaluationRules.delete, "delete", "javascript");

// typespec-ts reads multi-word discriminators by their camel-cased name in polymorphic
// serializers and ignores ignore-property-name-normalize, so keep the JS client name aligned.
@@clientName(
  VoiceAgentSubagentConfig.subagent_type,
  "subagentType",
  "javascript"
);
@@clientName(
  VoiceAgentDelegateSubagentConfig.subagent_type,
  "subagentType",
  "javascript"
);
@@clientName(
  VoiceAgentInlineSubagentConfig.subagent_type,
  "subagentType",
  "javascript"
);

// Python emitter creates enum values ENUM_1_G = "1g", ENUM_4_G = "4g" etc. Override it here as below.
@@clientName(OpenAI.ContainerMemoryLimit.`1g`, exact("MEMORY_1GB"), "python");
@@clientName(OpenAI.ContainerMemoryLimit.`4g`, exact("MEMORY_4GB"), "python");
@@clientName(OpenAI.ContainerMemoryLimit.`16g`, exact("MEMORY_16GB"), "python");
@@clientName(OpenAI.ContainerMemoryLimit.`64g`, exact("MEMORY_64GB"), "python");

@@clientName(
  OpenAI.ToolChoiceParamType.web_search_preview_2025_03_11,
  exact("WEB_SEARCH_PREVIEW_2025_03_11"),
  "python"
);
@@clientName(
  OpenAI.RankerVersionType.`default-2024-11-15`,
  exact("DEFAULT_2024_11_15"),
  "python"
);
@@clientName(_PreviewAgentToolType.a2a_preview, exact("A2A_PREVIEW"), "python");
@@clientName(ToolboxToolType.a2a_preview, exact("A2A_PREVIEW"), "python");
@@clientName(ProtocolConfiguration.a2a, exact("a2a"), "python");
@@clientName(AgentEndpointProtocol.a2a, exact("A2A"), "python");
@@clientName(A2ATool.a2a_version, exact("a2a_version"), "python");

@@clientName(OpenAI.ImageGenActionEnum, "ImageGenAction");
@@clientName(ConnectionType.RemoteA2A, exact("REMOTE_A2A"), "python");

// DatasetItem model has a property `response_items?: OpenAI.OutputItem[]`. It is used
// to define Agent optimization request. If emitted as-is, it pulls in a lot of
// OpenAI responses classes. We want Foundry SDK to be free of those, therefore for the
// time being we define output item as a generic dictionary.
@@alternateType(OpenAI.OutputItem, Record<unknown>);

// Session operations all use "session_id". Session file operations all use "agent_session_id". Consolidate to use "session_id" everywhere.
@@clientName(UploadSessionFileParams.agent_session_id, "session_id", "python");
@@clientName(
  DownloadSessionFileParams.agent_session_id,
  "session_id",
  "python"
);
@@clientName(ListSessionFilesParams.agent_session_id, "session_id", "python");
@@clientName(DeleteSessionFileParams.agent_session_id, "session_id", "python");

// Exclude these operations entirely from emitted SDK. These are convenience REST APIs that we don't think bring
// real value on SDK surface. We can do everything using createAgentVersionFromCode.
@@scope(Agents.createAgentFromCode, "!(python, javascript)");
@@scope(Agents.updateAgentFromCode, "!(python, javascript)");

@@clientName(Agents.createAgentVersionFromCode, "createVersionFromCode");

@@access(Agents.createAgentVersionFromCode, Access.internal, "python");
@@clientName(
  CreateAgentVersionFromCodeMetadata,
  "_CreateAgentVersionFromCodeMetadata",
  "python"
);
@@clientName(
  CreateAgentVersionFromCodeContent,
  "_CreateAgentVersionFromCodeContent",
  "python"
);

@@clientName(Agents.downloadAgentCode, "download_code", "python");
@@clientName(DownloadAgentCodeResponse, "DownloadAgentCodeResult", "python");
@@clientName(
  SessionDirectoryListResponse,
  "SessionDirectoryListResult",
  "python"
);
@@clientName(SessionFileWriteResponse, "SessionFileWriteResult", "python");

// --------------------------------------------------------------------------------
// Datasets sub‐client
// --------------------------------------------------------------------------------

// Shorter method names for SDK datasets operations
@@clientName(Azure.AI.Projects.Datasets.listLatest, "list");
@@clientName(Azure.AI.Projects.Datasets.getVersion, "get");
@@clientName(Azure.AI.Projects.Datasets.deleteVersion, "delete");
@@clientName(
  Azure.AI.Projects.Datasets.createOrUpdateVersion,
  "createOrUpdate"
);
@@clientName(
  Azure.AI.Projects.Datasets.startPendingUploadVersion,
  "pendingUpload"
);

// Data generation jobs — renamed for SDK discoverability
@@clientName(DataGenerationJobs.get, "getGenerationJob");
@@clientName(DataGenerationJobs.list, "listGenerationJobs");
@@clientName(DataGenerationJobs.create, "createGenerationJob");
@@clientName(DataGenerationJobs.cancel, "cancelGenerationJob");
@@clientName(DataGenerationJobs.delete, "deleteGenerationJob");

// More accurate naming
@@clientName(AssetCredentialResponse, "DatasetCredential");
@@clientName(SasCredential, "BlobReferenceSasCredential"); // Not to be confused with class "SASCredentials"

// Preserve the released evaluator model name and distinguish campaign inputs.
@@clientName(
  DatasetReference,
  "TelephonyCampaignDatasetReference",
  "python, javascript"
);
@@clientName(
  VersionedDatasetReference,
  "DatasetReference",
  "python, javascript"
);

// --------------------------------------------------------------------------------
// Indexes sub‐client
// --------------------------------------------------------------------------------

// Shorter method names for SDK Index operations
@@clientName(Indexes.listLatest, "list");
@@clientName(Indexes.getVersion, "get");
@@clientName(Indexes.deleteVersion, "delete");
@@clientName(Indexes.createOrUpdateVersion, "createOrUpdate");

// --------------------------------------------------------------------------------
// Toolboxes sub-client
// --------------------------------------------------------------------------------

@@clientName(Toolboxes.createToolboxVersion, "create_version");
@@clientName(Toolboxes.updateToolbox, "update");
@@clientName(Toolboxes.getToolbox, "get");
@@clientName(Toolboxes.getToolboxVersion, "get_version");
@@clientName(Toolboxes.listToolboxes, "list");
@@clientName(Toolboxes.listToolboxVersions, "list_versions");
@@clientName(Toolboxes.deleteToolbox, "delete");
@@clientName(Toolboxes.deleteToolboxVersion, "delete_version");

// --------------------------------------------------------------------------------
// Connections sub‐client
// --------------------------------------------------------------------------------

// Make these two internal, since all SDKs hand-write a single public method with boolean "includeCredentials"
// input parameter that calls either on these two.
@@access(Connections.get, Access.internal);
@@access(Connections.getWithCredentials, Access.internal);

// --------------------------------------------------------------------------------
// Deployment sub‐client
// --------------------------------------------------------------------------------

// Less generic names
@@clientName(Sku, "ModelDeploymentSku");

// --------------------------------------------------------------------------------
// Other
// --------------------------------------------------------------------------------

// Rename OpenAI.Error to avoid conflict with Azure.Core.Foundations.Error.
// OpenAI.Error is the object type of the `error` properties in `ApiErrorResponse`
// and `MemoryStoreUpdateResponse`.
@@clientName(OpenAI.Error, "ApiError");

// ********************************************************************************
// ********************************************************************************
// ********************************************************************************
//
//                       PART 2 - RELATED TO BETA OPERATIONS
//
// ********************************************************************************
// ********************************************************************************
// ********************************************************************************

// --------------------------------------------------------------------------------
// Agents sub-client
// --------------------------------------------------------------------------------

@@clientName(Azure.AI.Projects.Agents.generateAgent, "createFromPrompt");
@@clientName(AgentOptimizationJobs.create, "createOptimizationJob");
@@clientName(AgentOptimizationJobs.get, "getOptimizationJob");
@@clientName(
  AgentOptimizationJobs.downloadFile,
  "downloadOptimizationJobFile",
  "python, javascript"
);
@@clientName(AgentOptimizationJobs.list, "listOptimizationJobs");
@@clientName(AgentOptimizationJobs.cancel, "cancelOptimizationJob");
@@clientName(AgentOptimizationJobs.delete, "deleteOptimizationJob");
@@clientName(AgentOptimizationJobs.estimate, "estimateOptimizationJob");
@@clientName(
  AgentOptimizationJobCandidates.listCandidates,
  "listOptimizationCandidates"
);
@@clientName(
  AgentOptimizationJobCandidates.getCandidate,
  "getOptimizationCandidate"
);
@@clientName(
  AgentOptimizationJobCandidates.promoteCandidate,
  "promoteOptimizationCandidate"
);

// --------------------------------------------------------------------------------
// Voice Agent WebSocket transports
// --------------------------------------------------------------------------------

// A generated HTTP client cannot keep the socket alive past the 101 response, and each language
// needs its own WebSocket transport to speak the realtime protocol afterward. Exclude this
// operation entirely from the emitted SDK; it remains in the spec for raw REST documentation only.
@@scope(VoiceAgentWebSocket.connectVoiceAgent, "!(python, javascript)");
@@scope(VoiceAgentLiveWebSocket.connectLiveVoiceAgent, "!(python, javascript)");

// Keep VoiceAgentTransport reachable even though the WebSocket operation that references it is excluded.
@@usage(VoiceAgentTransport, Usage.input | Usage.json);
@@access(VoiceAgentTransport, Access.public);

// typespec-ts otherwise switches on item.subProtocol while the public property is
// sub_protocol, so serializing an agent through AgentDefinition drops its delegation.
@@clientName(
  VoiceAgentBaseDefinition.sub_protocol,
  exact("sub_protocol"),
  "javascript"
);
@@clientName(
  VoiceAgentDefinition.sub_protocol,
  exact("sub_protocol"),
  "javascript"
);
@@clientName(
  VoiceAgentLiveDefinition.sub_protocol,
  exact("sub_protocol"),
  "javascript"
);

// In Python the anonymous Live tool union reads every dictionary as its first member
// (a function), overwriting the wire type. Dispatch on type instead. Spread the original
// declarations so their parameters, filters and public model names stay in sync.
namespace Azure.AI.Projects {
  /** A tool for the Responses backend of a Live voice agent. */
  @discriminator("type")
  model LiveResponsesToolInputParam {
    /** The tool kind used to select the concrete model. */
    type: string;
  }

  /** A function the client executes on behalf of the delegated model. */
  model LiveFunctionToolInputParam extends LiveResponsesToolInputParam {
    ...OpenAI.LiveFunctionToolInputParam;
  }
  /** Search the web for the delegated task. */
  model LiveWebSearchToolInputParam extends LiveResponsesToolInputParam {
    ...OpenAI.LiveWebSearchToolInputParam;
  }
  /** Search files for the delegated task. */
  model LiveFileSearchToolInputParam extends LiveResponsesToolInputParam {
    ...OpenAI.LiveFileSearchToolInputParam;
  }
  /** Run code in the delegated response. */
  model LiveCodeInterpreterToolInputParam extends LiveResponsesToolInputParam {
    ...OpenAI.LiveCodeInterpreterToolInputParam;
  }
  /** A shell tool for the delegated response. */
  model LiveHostedShellToolInputParam extends LiveResponsesToolInputParam {
    ...OpenAI.LiveHostedShellToolInputParam;
  }
  /** Generate images for the delegated task. */
  model LiveImageGenerationToolInputParam extends LiveResponsesToolInputParam {
    ...OpenAI.LiveImageGenerationToolInputParam;
  }
  /** A remote MCP server or Foundry IQ knowledge base. */
  model LiveMCPToolInputParam extends LiveResponsesToolInputParam {
    ...OpenAI.LiveMCPToolInputParam;
  }
  /** A custom tool for the delegated response. */
  model LiveCustomToolInputParam extends LiveResponsesToolInputParam {
    ...OpenAI.LiveCustomToolInputParam;
  }
  /** A namespace grouping tools for the delegated model. */
  model LiveNamespaceToolInputParam extends LiveResponsesToolInputParam {
    ...OpenAI.LiveNamespaceToolInputParam;
  }
  /** Discover tools for the delegated task. */
  model LiveToolSearchToolInputParam extends LiveResponsesToolInputParam {
    ...OpenAI.LiveToolSearchToolInputParam;
  }
  /** Invoke tools programmatically in the delegated response. */
  model LiveProgrammaticToolInputParam extends LiveResponsesToolInputParam {
    ...OpenAI.LiveProgrammaticToolInputParam;
  }
  /** Interact with a computer for the delegated task. */
  model LiveComputerToolInputParam extends LiveResponsesToolInputParam {
    ...OpenAI.LiveComputerToolInputParam;
  }
  /** Apply a patch for the delegated task. */
  model LiveApplyPatchToolInputParam extends LiveResponsesToolInputParam {
    ...OpenAI.LiveApplyPatchToolInputParam;
  }
  /** A pinned Foundry toolbox. Declare it on the agent, not in a session update. */
  @clientName("LiveToolboxToolInputParam", "python")
  model LiveToolboxToolVariant extends LiveResponsesToolInputParam {
    ...LiveToolboxToolInputParam;
  }
}

// Free the public Python name for the subtype, as for the Tool wrappers above.
@@clientName(
  LiveToolboxToolInputParam,
  "LiveToolboxToolInputParamBase",
  "python"
);
@@alternateType(
  OpenAI.LiveResponsesDelegationSettingsInputParam.tools,
  LiveResponsesToolInputParam[],
  "python"
);
@@alternateType(
  OpenAI.LiveResponsesDelegationSettingsUpdateInputParam.tools,
  LiveResponsesToolInputParam[],
  "python"
);
@@clientDoc(
  OpenAI.LiveResponsesDelegationSettingsUpdateInputParam.tools,
  "Only native tools can be sent in session updates. Configure project connections and toolboxes on the agent definition.",
  DocumentationMode.append,
  "python"
);

@@clientName(
  VoiceAgentCollectionStartArguments.timeout_seconds,
  "timeout",
  "python"
);
@@clientName(
  VoiceAgentCollectDtmfStartArguments.first_digit_timeout_seconds,
  "first_digit_timeout",
  "python"
);
@@clientName(
  VoiceAgentDtmfCompletionTiming.inter_digit_timeout_seconds,
  "inter_digit_timeout",
  "python"
);
@@clientName(
  VoiceAgentSubagent.invoke_timeout_seconds,
  "invoke_timeout",
  "python"
);
@@clientName(VoiceAgentSystemTool.timeout_seconds, "timeout", "python");
@@clientName(
  VoiceAgentTransferRouting.ring_timeout_seconds,
  "ring_timeout",
  "python"
);

// --------------------------------------------------------------------------------
// Beta Voice Agent Conversations sub-client
// --------------------------------------------------------------------------------

@@clientName(AgentEndpointConversations.listAgentConversations, "list");
@@clientName(AgentEndpointConversations.getAgentConversation, "get");
@@clientName(AgentEndpointConversations.deleteAgentConversation, "delete");
@@clientName(
  AgentEndpointConversations.listAgentConversationResponses,
  "listResponses"
);
@@clientName(
  AgentEndpointConversations.getAgentConversationResponse,
  "getResponse"
);
@@clientName(
  AgentEndpointConversations.listAgentConversationResponseItems,
  "listResponseItems"
);
@@clientName(
  AgentEndpointConversations.listAgentConversationItems,
  "listItems"
);
@@clientName(AgentEndpointConversations.getAgentConversationItem, "getItem");
@@clientName(
  AgentEndpointConversations.getAgentConversationAudioItem,
  "getAudioItem"
);
@@clientName(
  AgentEndpointConversations.getAgentConversationAudioItemContent,
  "downloadAudioItem"
);
@@clientName(
  AgentEndpointConversations.getAgentConversationGeneratedAudioItem,
  "getGeneratedAudioItem"
);
@@clientName(
  AgentEndpointConversations.getAgentConversationGeneratedAudioItemContent,
  "downloadGeneratedAudioItem"
);
@@clientName(AgentEndpointConversations.getAgentConversationAudio, "getAudio");
@@clientName(
  AgentEndpointConversations.getAgentConversationAudioContent,
  "downloadAudio"
);

// --------------------------------------------------------------------------------
// Beta Voice Agent Live Conversations sub-client
// --------------------------------------------------------------------------------

@@clientName(AgentEndpointLiveConversations.listLiveAgentConversations, "list");
@@clientName(AgentEndpointLiveConversations.getLiveAgentConversation, "get");
@@clientName(
  AgentEndpointLiveConversations.deleteLiveAgentConversation,
  "delete"
);
@@clientName(
  AgentEndpointLiveConversations.listLiveAgentConversationItems,
  "listItems"
);
@@clientName(
  AgentEndpointLiveConversations.getLiveAgentConversationItem,
  "getItem"
);
@@clientName(
  AgentEndpointLiveConversations.getLiveAgentConversationAudioItem,
  "getAudioItem"
);
@@clientName(
  AgentEndpointLiveConversations.getLiveAgentConversationAudioItemContent,
  "downloadAudioItem"
);
@@clientName(
  AgentEndpointLiveConversations.getLiveAgentConversationAudio,
  "getAudio"
);
@@clientName(
  AgentEndpointLiveConversations.getLiveAgentConversationAudioContent,
  "downloadAudio"
);

// --------------------------------------------------------------------------------
// Beta Voice Agent Telephony sub-client
// --------------------------------------------------------------------------------

@@clientName(AgentTelephony.createTelephonyBinding, "createBinding");
@@clientName(AgentTelephony.listTelephonyBindings, "listBindings");
@@clientName(AgentTelephony.getTelephonyBinding, "getBinding");
@@clientName(AgentTelephony.updateTelephonyBinding, "updateBinding");
@@clientName(AgentTelephony.deleteTelephonyBinding, "deleteBinding");
@@clientName(AgentTelephony.listTelephonyCalls, "listCalls");
@@clientName(
  TelephonyCallListTimeQueryParameters.started_before,
  "started_before_time"
);
@@clientName(
  TelephonyCallListTimeQueryParameters.started_after,
  "started_after_time"
);
@@clientName(AgentTelephony.getTelephonyCall, "getCall");
@@clientName(AgentTelephony.transferTelephonyCall, "transferCall");
@@clientName(AgentTelephony.endTelephonyCall, "endCall");
@@clientName(AgentTelephony.getTelephonyTransferTargets, "getTransferTargets");
@@clientName(
  AgentTelephony.replaceTelephonyTransferTargets,
  "replaceTransferTargets"
);
@@clientName(AgentTelephony.createTelephonyCallJob, "createCallJob");
@@clientName(AgentTelephony.getTelephonyCallJob, "getCallJob");
@@clientName(AgentTelephony.listTelephonyCallJobs, "listCallJobs");
@@clientName(AgentTelephony.deleteTelephonyCallJob, "deleteCallJob");
@@clientName(AgentTelephony.cancelTelephonyCallJob, "cancelCallJob");

// --------------------------------------------------------------------------------
// Class renames related to Responses
// --------------------------------------------------------------------------------

// Allow assigning a `dict[str, Any]` object directly to the "schema" property of TextResponseFormatJsonSchema
@@alternateType(OpenAI.ResponseFormatJsonSchemaSchema, Record<unknown>);

@@clientName(OpenAI.RealtimeMcpErrorType, "RealtimeMCPErrorType", "javascript");
@@clientName(OpenAI.RealtimeMCPHTTPError, "RealtimeMCPHttpError", "javascript");

// Note there is also OpenAI.TextResponseFormatJsonSchema (which extends OpenAI.TextResponseFormatConfiguration). It already has a good name.
@@clientName(OpenAI.TextResponseFormatConfiguration, "TextResponseFormat");
@@clientName(
  OpenAI.TextResponseFormatConfigurationResponseFormatText,
  "TextResponseFormatText"
);
@@clientName(
  OpenAI.TextResponseFormatConfigurationResponseFormatJsonObject,
  "TextResponseFormatJsonObject"
);

// --------------------------------------------------------------------------------
// Beta Memories sub-client
// --------------------------------------------------------------------------------

@@clientName(MemoryStoreSearchRequest.items, exact("items"), "python");

@@clientName(MemoryStores.createMemoryStore, "create");
@@clientName(MemoryStores.updateMemoryStore, "update");
@@clientName(MemoryStores.getMemoryStore, "get");
@@clientName(MemoryStores.listMemoryStores, "list");
@@clientName(MemoryStores.deleteMemoryStore, "delete");
@@clientName(MemoryStoreSearchResponse, "MemoryStoreSearchResult", "python");
@@clientName(DeleteMemoryStoreResponse, "DeleteMemoryStoreResult", "python");
@@clientName(DeleteMemoryResponse, "DeleteMemoryResult", "python");
@@clientName(MemoryStoreUpdateResponse, "MemoryStoreUpdateResult", "python");
@@clientName(
  MemoryStoreDeleteScopeResponse,
  "MemoryStoreDeleteScopeResult",
  "python"
);

// For Python and JS, Memory Stores update and search operations are the only Foundry operations that
// define OpenAI.InputItem as inputs. This pulls in ~100 OpenAI classes related to input items. We want the
// Foundry SDK to be free of those, therefore for the time being we define input item as a generic dictionary.
@@alternateType(OpenAI.InputItem, Record<unknown>);

// Note the doc string replacement below is for JavaScript only, because for Python we hand-write the
// relevant methods with proper doc strings (see `begin_update_memories` and `search_memories` methods)
@@clientDoc(
  MemoryStoreUpdateRequest.items,
  "A list of messages to store in memory, each one represented as an object with `role`, `content` and `type` keys. Similar to how OpenAI defines input items in Responses operations. Example of an item: {\"role\": \"user\", \"type\": \"message\", \"content\": \"my user message\"}. Only messages with `type` equals `message` are currently processed. Others are ignored.",
  DocumentationMode.replace,
  "javascript"
);
@@clientDoc(
  MemoryStoreSearchRequest.items,
  "A list of messages used to extract relevant memories, each one represented as an object with `role`, `content` and `type` keys. Similar to how OpenAI defines input items in Responses operations. Example of an item: {\"role\": \"user\", \"type\": \"message\", \"content\": \"my user message\"}. Only messages with `type` equals `message` are currently processed. Others are ignored.",
  DocumentationMode.replace,
  "javascript"
);

// The Python SDK will have custom code to handle LRO memory updates, and
// new input "items" specified via OpenAI classes.
@@access(MemoryStores.updateMemories, Access.internal, "python");
@@scope(MemoryStores.getUpdateResult, "!(python)");
@@usage(MemoryStoreUpdateCompletedResult, Usage.output);
@@access(MemoryStoreUpdateCompletedResult, Access.public);
@@usage(MemoryStoreUpdateResponse, Usage.output);
@@access(MemoryStoreUpdateResponse, Access.public);

// The Python SDK will have custom code to handle memory search, with
// new input "items" specified via OpenAI classes.
@@access(MemoryStores.searchMemories, Access.internal, "python");
@@access(MemoryStoreSearchResponse, Access.public, "python");

// Rename models ending with 'Object' to end with 'Details' for Python
@@clientName(MemoryStoreObject, "MemoryStoreDetails", "python");

// Remove 'Object' suffix for JS client
@@clientName(MemoryStoreObject, "MemoryStore", "javascript");

// --------------------------------------------------------------------------------
// Beta Routines sub-client
// --------------------------------------------------------------------------------

@@clientName(Routines.createOrUpdateRoutine, "createOrUpdate");
@@clientName(Routines.getRoutine, "get");
@@clientName(Routines.enableRoutine, "enable");
@@clientName(Routines.disableRoutine, "disable");
@@clientName(Routines.listRoutines, "list");
@@clientName(Routines.deleteRoutine, "delete");
@@clientName(Routines.listRoutineRuns, "listRuns");
@@clientName(Routines.dispatchRoutineAsync, "dispatch");
@@clientName(DispatchRoutineResponse, "DispatchRoutineResult", "python");

// --------------------------------------------------------------------------------
// Beta Model Router sub-client
// --------------------------------------------------------------------------------

// Relocated here, not in sdk-common/ops-relocation-projects.tsp, because only this client imports the Model Router routes.
namespace Azure.AI.Projects.Beta {
  interface ModelRouter {}
}
@@clientLocation(
  Azure.AI.Projects.ModelRouter.rank,
  Azure.AI.Projects.Beta.ModelRouter
);
@@clientLocation(
  Azure.AI.Projects.ModelRouter.listModels,
  Azure.AI.Projects.Beta.ModelRouter
);

// --------------------------------------------------------------------------------
// Beta Evaluators sub‐client
// --------------------------------------------------------------------------------

// Need to explicitly mention both languages to avoid compile error
@@clientName(Evaluators.listLatestVersions, "list", "python, javascript");

@@access(Evaluators.listDiagnostics, Access.public);

// Evaluator pending upload
@@clientName(Evaluators.startPendingUpload, "pendingUpload");

// Evaluator generation jobs — renamed for SDK discoverability
@@clientName(EvaluatorGenerationJobs.create, "createGenerationJob");
@@clientName(EvaluatorGenerationJobs.get, "getGenerationJob");
@@clientName(EvaluatorGenerationJobs.list, "listGenerationJobs");
@@clientName(EvaluatorGenerationJobs.cancel, "cancelGenerationJob");
@@clientName(EvaluatorGenerationJobs.delete, "deleteGenerationJob");

// EvaluatorVersion datetime fields are typed as string in the spec but carry ISO-8601 timestamps
@@alternateType(EvaluatorVersion.created_at, utcDateTime, "python");
@@alternateType(EvaluatorVersion.modified_at, utcDateTime, "python");

// // EvaluationSuites versioned operations
// @@clientName(EvaluationSuites.listVersions, "list_evaluation_suite_versions");
// @@clientName(EvaluationSuites.listLatest, "list_evaluation_suites");
// @@clientName(EvaluationSuites.getVersion, "get_evaluation_suite");
// @@clientName(EvaluationSuites.deleteVersion, "delete_evaluation_suite");
// @@clientName(EvaluationSuites.createOrUpdateVersion, "create_or_update_evaluation_suite");
// @@clientName(EvaluationSuites.createEvaluationSuiteVersion, "create_evaluation_suite");
// @@clientName(EvaluationSuites.run, "run_evaluation_suite");

// @@clientName(EvaluationSuites.listVersions, "listEvaluationSuiteVersions", "javascript");
// @@clientName(EvaluationSuites.listLatest, "listEvaluationSuites", "javascript");
// @@clientName(EvaluationSuites.getVersion, "getEvaluationSuite", "javascript");
// @@clientName(EvaluationSuites.deleteVersion, "deleteEvaluationSuite", "javascript");
// @@clientName(EvaluationSuites.createOrUpdateVersion, "createOrUpdateEvaluationSuite", "javascript");
// @@clientName(EvaluationSuites.createEvaluationSuiteVersion, "createEvaluationSuite", "javascript");
// @@clientName(EvaluationSuites.run, "runEvaluationSuite", "javascript");

// // Evaluation Suite Generation Jobs — unscoped names (fixes AllScopes conflict)
// @@clientName(EvaluationSuiteGenerationJobs.create, "create_generation_suite_job");
// @@clientName(EvaluationSuiteGenerationJobs.get, "get_generation_suite_job");
// @@clientName(EvaluationSuiteGenerationJobs.list, "list_generation_suite_jobs");
// @@clientName(EvaluationSuiteGenerationJobs.cancel, "cancel_generation_suite_job");
// @@clientName(EvaluationSuiteGenerationJobs.delete, "delete_generation_suite_job");

// // Evaluation Suite Generation Jobs — renamed for JavaScript SDK discoverability
// @@clientName(EvaluationSuiteGenerationJobs.create, "createGenerationSuiteJob", "javascript");
// @@clientName(EvaluationSuiteGenerationJobs.get, "getGenerationSuiteJob", "javascript");
// @@clientName(EvaluationSuiteGenerationJobs.list, "listGenerationSuiteJobs", "javascript");
// @@clientName(EvaluationSuiteGenerationJobs.cancel, "cancelGenerationSuiteJob", "javascript");
// @@clientName(EvaluationSuiteGenerationJobs.delete, "deleteGenerationSuiteJob", "javascript");

// --------------------------------------------------------------------------------
// Beta Insights sub‐client
// --------------------------------------------------------------------------------
@@clientName(Azure.AI.Projects.Insight.id, "insight_id");
@@clientName(InsightsGetParams.id, "insight_id");

// --------------------------------------------------------------------------------
// Beta Models sub‐client
// --------------------------------------------------------------------------------

// Shorter method names for SDK models operations
@@clientName(Models.listLatest, "list");
@@clientName(Models.listVersions, "listVersions");
@@clientName(Models.getVersion, "get");
@@clientName(Models.deleteVersion, "delete");
@@clientName(Models.createOrUpdateVersion, "update");
@@clientName(Models.startPendingUpload, "pendingUpload");
@@clientName(Models.getCredentials, "getCredentials");
@@clientName(Models.createAsync, "pendingCreateVersion");

@@clientName(
  CreateModelVersionAsyncResponse,
  "ModelPendingCreateVersionResult",
  "python"
);
@@clientName(
  CreateModelVersionAsyncResponse,
  "ModelPendingCreateVersionResponse",
  "javascript"
);

// --------------------------------------------------------------------------------
// Beta Agent Insights sub‐client
// --------------------------------------------------------------------------------

// Override default JS emitter behavior that emits "delete<model>". ("delete" is a reserved word, but we want to use namespaced "delete" for JS).
@@clientName(AgentInsightMonitors.delete, "delete", "javascript");

// --------------------------------------------------------------------------------
// Beta Schedules sub‐client
// --------------------------------------------------------------------------------

// Override default JS emitter behavior that emits "delete<model>". ("delete" is a reserved word, but we want to use namespaced "delete" for JS).
@@clientName(Schedules.delete, "delete", "javascript");

@@clientName(SchedulesCreateOrUpdateParams.resource, "schedule");
@@clientName(Schedule.id, "schedule_id");

// Schedule trigger datetime fields are typed as string in the spec but carry ISO-8601 timestamps
@@alternateType(RecurrenceTrigger.startTime, utcDateTime, "python");
@@alternateType(RecurrenceTrigger.endTime, utcDateTime, "python");
@@alternateType(OneTimeTrigger.triggerAt, utcDateTime, "python");
@@alternateType(CronTrigger.startTime, utcDateTime, "python");
@@alternateType(CronTrigger.endTime, utcDateTime, "python");
@@alternateType(ScheduleRun.triggerTime, utcDateTime, "python");

// --------------------------------------------------------------------------------
// Skills sub-client
// --------------------------------------------------------------------------------

@@clientName(Skills.createSkillVersion, "create");
@@clientName(Skills.createSkillVersionFromFiles, "create_from_files");
@@clientName(Skills.deleteSkill, "delete");
@@clientName(Skills.deleteSkillVersion, "delete_version");
@@clientName(Skills.getSkill, "get");
@@clientName(Skills.getSkillContent, "download");
@@clientName(Skills.getSkillVersion, "get_version");
@@clientName(Skills.getSkillVersionContent, "download_version");
@@clientName(Skills.listSkills, "list");
@@clientName(Skills.listSkillVersions, "list_versions");
@@clientName(Skills.updateSkill, "update");

@@clientName(Skill, "SkillDetails", "python");
@@clientName(DeleteSkillResponse, "DeleteSkillResult", "python");
@@clientName(DeleteSkillVersionResponse, "DeleteSkillVersionResult", "python");
@@clientName(DownloadSkillResponse, "DownloadSkillResult", "python");

// --------------------------------------------------------------------------------
// Beta Evaluation Taxonomies sub-client
// --------------------------------------------------------------------------------

// Override default JS emitter behavior that emits "delete<model>". ("delete" is a reserved word, but we want to use namespaced "delete" for JS).
@@clientName(EvaluationTaxonomies.delete, "delete", "javascript");

// The openai-evaluations model is named FoundryEvaluationTarget in TypeSpec (to avoid
// conflicting with the unrelated EvaluationTarget defined in src\evaluations\models.tsp),
// but exposed to python/js clients as EvaluationTarget.
@@clientName(FoundryEvaluationTarget, "EvaluationTarget");

// --------------------------------------------------------------------------------
// To support custom client-side handling of "opt-in" to preview features.
// --------------------------------------------------------------------------------

// Remove foundry_features input arguments from public methods, as they are set internally.
@@scope(WithConditionalFoundryPreviewHeader.foundry_features, "!python");
@@scope(WithRequiredFoundryPreviewHeader.foundry_features, "!python");

// Force emitting these two, as patched code uses values from these enums to internally set Foundry-Features header.
@@usage(AgentDefinitionOptInKeys, Usage.input, "python");
@@access(AgentDefinitionOptInKeys, Access.internal, "python");
@@clientName(AgentDefinitionOptInKeys, "_AgentDefinitionOptInKeys", "python");
@@usage(FoundryFeaturesOptInKeys, Usage.input, "python");
@@access(FoundryFeaturesOptInKeys, Access.internal, "python");
@@clientName(FoundryFeaturesOptInKeys, "_FoundryFeaturesOptInKeys", "python");

// Add optional boolean "allow_preview" client initialization parameter
// See: https://azure.github.io/typespec-azure/docs/howtos/generate-client-libraries/03client/#adding-client-initialization-parameters
model AIProjectClientOptions {
  @doc("Whether to enable preview features. Must be specified and set to True to enable preview features.")
  allow_preview?: boolean;
}

@@clientInitialization(
  Azure.AI.Projects,
  {
    parameters: AIProjectClientOptions,
  },
  "python"
);
