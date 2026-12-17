import "../common/service.tsp";
import "../common/custom-types.tsp";
import "../sdk-common/error.default.tsp";
import "../sdk-common/ops-relocation-agents.tsp";

import "@typespec/http";

import "../agents/routes.tsp";
import "../voice-agents/routes.tsp";
import "../memory-stores/routes.tsp";
import "../toolboxes/routes.tsp";
import "../agents-session-files/routes.tsp";
import "../agents-microsoft365/routes.tsp";
import "../agents-optimization/routes.tsp";
// We don't need the operations for these subclients, just the models
// so we can customize visibility where necessary.
import "../openai/evaluations/models.tsp";
import "../openai/responses/models.tsp";
import "../openai/conversations/routes.tsp";

using Azure.ClientGenerator.Core;
using Azure.Core.Experimental;
using TypeSpec.Http;

using Azure.AI.Projects;

// --------------------------------------------------------------------------------
// Client structure and operation placement
// --------------------------------------------------------------------------------

// Java promotes the shared Foundry-Features header with @@clientLocation, not @@scope/@@clientInitialization.
// @@scope(..., "!java") removes the header from Java entirely, including REST-interface @HeaderParam wiring.
// @@clientInitialization requires exact singleton opt-in properties (e.g. agents_optimization_v1_preview) per key.
// Moving the shared aliases keeps generated wire plumbing and automatically covers new operations using this pattern.
@@scope(WithConditionalFoundryPreviewHeader.foundry_features, "!java");
@@scope(WithRequiredFoundryPreviewHeader.foundry_features, "!java");
@@clientNamespace(Azure.AI.Projects, "com.azure.ai.agents", "java");
@@clientName(Azure.AI.Projects, "AgentsClient");
@@clientLocation(Conversations.listConversations, Agents);

// --------------------------------------------------------------------------------
// Operation names and method behavior
// --------------------------------------------------------------------------------

// Azure Core's HTTP pipeline cannot expose the upgraded WebSocket channel.
// Java uses a handwritten Reactor Netty transport while TypeSpec generates the event models.
@@scope(VoiceAgentWebSocket.connectVoiceAgent, "!java");
@@scope(VoiceAgentLiveWebSocket.connectLiveVoiceAgent, "!java");
@@clientName(Agents.patchAgentObject, "updateAgentDetails");
@@clientName(Agents.getAgentVersion, "getAgentVersionDetails");
@@clientName(TelephonyCampaigns.create, "createCampaign", "java");
@@clientName(TelephonyCampaigns.get, "getCampaign", "java");
@@clientName(TelephonyCampaigns.list, "listCampaigns", "java");
@@clientName(TelephonyCampaigns.cancel, "cancelCampaign", "java");
@@clientName(TelephonyCampaigns.delete, "deleteCampaign", "java");
@@clientName(TelephonyCampaigns.getOperation, "getCampaignOperation", "java");
@@clientName(
  TelephonyCampaigns.listValidationErrors,
  "listCampaignValidationErrors",
  "java"
);
@@clientName(
  Azure.AI.Projects.Agents.generateAgent,
  "createAgentFromPrompt",
  "java"
);
@@clientName(
  AgentEndpointConversations.getAgentConversationAudioItemContent,
  "downloadAgentConversationAudioItem",
  "java"
);
@@clientName(
  AgentEndpointConversations.getAgentConversationGeneratedAudioItemContent,
  "downloadAgentConversationGeneratedAudioItem",
  "java"
);
@@clientName(
  AgentEndpointConversations.getAgentConversationAudioContent,
  "downloadAgentConversationAudio",
  "java"
);

// Match the Realtime method names on the separate Live conversations client.
@@clientName(
  AgentEndpointLiveConversations.listLiveAgentConversations,
  "listAgentConversations",
  "java"
);
@@clientName(
  AgentEndpointLiveConversations.getLiveAgentConversation,
  "getAgentConversation",
  "java"
);
@@clientName(
  AgentEndpointLiveConversations.deleteLiveAgentConversation,
  "deleteAgentConversation",
  "java"
);
@@clientName(
  AgentEndpointLiveConversations.listLiveAgentConversationItems,
  "listAgentConversationItems",
  "java"
);
@@clientName(
  AgentEndpointLiveConversations.getLiveAgentConversationItem,
  "getAgentConversationItem",
  "java"
);
@@clientName(
  AgentEndpointLiveConversations.getLiveAgentConversationAudioItem,
  "getAgentConversationAudioItem",
  "java"
);
@@clientName(
  AgentEndpointLiveConversations.getLiveAgentConversationAudioItemContent,
  "downloadAgentConversationAudioItem",
  "java"
);
@@clientName(
  AgentEndpointLiveConversations.getLiveAgentConversationAudio,
  "getAgentConversationAudio",
  "java"
);
@@clientName(
  AgentEndpointLiveConversations.getLiveAgentConversationAudioContent,
  "downloadAgentConversationAudio",
  "java"
);

@@access(Agents.createAgent, Access.internal);
@@access(Agents.updateAgent, Access.internal);
@@access(Agents.createAgentFromManifest, Access.internal);
@@access(Agents.updateAgentFromManifest, Access.internal);
@@access(Agents.createAgentFromCode, Access.internal);

// making methods private to add a public shim using the OpenAI types.
@@access(MemoryStores.searchMemories, Access.internal);
@@access(MemoryStores.updateMemories, Access.internal);
@@clientName(MemoryStores.updateMemories, "internalUpdateMemories");
@@clientName(MemoryStores.searchMemories, "internalSearchMemories");

// Handwritten delete shims return void in place of these generated methods.
@@convenientAPI(Agents.deleteAgent, false, "java");
@@convenientAPI(Agents.deleteAgentVersion, false, "java");
@@convenientAPI(MemoryStores.deleteMemoryStore, false, "java");
@@convenientAPI(MemoryStores.deleteScope, false, "java");
@@convenientAPI(MemoryStores.deleteMemory, false, "java");
@@access(Agents.deleteAgentVersion, Access.internal);
@@access(Agents.deleteAgent, Access.internal);
@@access(MemoryStores.deleteMemoryStore, Access.internal);
@@access(MemoryStores.deleteScope, Access.internal);
@@access(MemoryStores.deleteMemory, Access.internal);
@@clientName(Agents.deleteAgentVersion, "internalDeleteAgentVersion");
@@clientName(Agents.deleteAgent, "internalDeleteAgent");
@@clientName(MemoryStores.deleteMemoryStore, "internalDeleteMemoryStore");
@@clientName(MemoryStores.deleteScope, "internalDeleteScope");
@@clientName(MemoryStores.deleteMemory, "internalDeleteMemory");

//Disabled convenient API generation for getSessionLogStream to handle deserialization manually
@@convenientAPI(Agents.getSessionLogStream, false, "java");

// Preserve the existing Java paging overloads that accept an initial continuation token.
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Preserve the GA Java paging API."
@@clientOption(
  PageAfterQueryParameter.after,
  "includeContinuationTokenParameter",
  true,
  "java"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Preserve the GA Java paging API."
@@clientOption(
  AgentOptimizationCandidatePageQueryParameters.after,
  "includeContinuationTokenParameter",
  true,
  "java"
);
@@scope(Conversations.createConversation, "!(java)");
@@scope(Conversations.updateConversation, "!(java)");
@@scope(Conversations.getConversation, "!(java)");
@@scope(Conversations.deleteConversation, "!(java)");
@@scope(Conversations.createConversationItems, "!(java)");
@@scope(Conversations.getConversationItem, "!(java)");
@@scope(Conversations.deleteConversationItem, "!(java)");
@@scope(Conversations.listConversationItems, "!(java)");

// Rename and moving listAgentConversations to Agents subclient, so we prevent having a Conversation subclient
// of our own, to prevent confusion.
@@clientName(Conversations.listConversations, "listAgentConversations", "java");

// --------------------------------------------------------------------------------
// Model, property, and enum-member names
// --------------------------------------------------------------------------------

@@clientName(
  OpenAI.RealtimeTurnDetectionServerVad.prefix_padding_ms,
  "prefixPadding",
  "java"
);
@@clientName(ModelSamplingParams, "ModelSamplingParameters", "java");
@@clientName(
  MemoryStoreDefaultOptions.default_ttl_seconds,
  "defaultTtl",
  "java"
);
@@clientName(RoutingTraceEntry.latency_ms, "latency", "java");
@@clientName(AgentOptimizationFixedTraceWindow.start_time, "startAt", "java");
@@clientName(AgentOptimizationFixedTraceWindow.end_time, "endAt", "java");
@@clientName(
  VoiceAgentPostCallConfig,
  "VoiceAgentPostCallConfiguration",
  "java"
);
@@clientName(
  UserConversationSimulationConfiguration.max_num_turns,
  "maximumNumberOfTurns",
  "java"
);
@@clientName(
  UserConversationSimulationConfiguration.desired_num_turns,
  "desiredNumberOfTurns",
  "java"
);
@@clientName(
  OpenAI.LiveClientDelegationParam.acknowledgement_delay_ms,
  "acknowledgementDelay",
  "java"
);
@@clientName(
  OpenAI.LiveResponsesDelegationParam.acknowledgement_delay_ms,
  "acknowledgementDelay",
  "java"
);
@@clientName(
  VoiceAgentLiveFoundryManagedAgentDelegationItem.offset_ms,
  "offset",
  "java"
);
@@clientName(VoiceAgentSystemTool.timeout_seconds, "timeout", "java");
@@clientName(VoiceAgentLiveSystemTool.timeout_seconds, "timeout", "java");
@@clientName(
  VoiceAgentVoicemailLeaveMessageAction.message_timeout_seconds,
  "messageTimeout",
  "java"
);
@@clientName(
  VoiceAgentServerEventSystemToolArgumentsDelta,
  "VoiceAgentSystemToolArgumentsDeltaEvent",
  "java"
);
@@clientName(
  VoiceAgentServerEventSystemToolArgumentsDone,
  "VoiceAgentSystemToolArgumentsDoneEvent",
  "java"
);
@@clientName(
  VoiceAgentServerEventSessionSystemToolsReady,
  "VoiceAgentSessionSystemToolsReadyEvent",
  "java"
);
@@clientName(
  VoiceAgentServerEventSystemToolRequested,
  "VoiceAgentSystemToolRequestedEvent",
  "java"
);
@@clientName(
  VoiceAgentClientEventSystemToolResult,
  "VoiceAgentSystemToolResultEvent",
  "java"
);
@@clientName(
  VoiceAgentServerEventSystemToolResultAcknowledged,
  "VoiceAgentSystemToolResultAcknowledgedEvent",
  "java"
);
@@clientName(
  VoiceAgentClientEventSystemToolCancel,
  "VoiceAgentSystemToolCancelEvent",
  "java"
);
@@clientName(
  VoiceAgentServerEventSystemToolCancelled,
  "VoiceAgentSystemToolCancelledEvent",
  "java"
);
@@clientName(
  VoiceAgentServerEventInputCollectionStatus,
  "VoiceAgentInputCollectionStatusEvent",
  "java"
);
@@clientName(
  VoiceAgentServerEventInputCollectionStatus.output_ref,
  "outputReference",
  "java"
);
@@clientName(VoiceAgentSystemToolItem.object, "objectType", "java");
@@clientName(
  VoiceAgentTransferRouting.ring_timeout_seconds,
  "ringTimeout",
  "java"
);
@@clientName(
  OpenAI.RealtimeServerEventError,
  "RealtimeServerEventErrorPayload",
  "java"
);
@@clientName(
  OpenAI.RealtimeServerEventRealtimeServerEventError,
  "RealtimeErrorEvent",
  "java"
);
@@clientName(OpenAI.OutputTextContent.logprobs, "logProbs");
@@clientName(OpenAI.LocalShellExecAction.timeout_ms, "Duration");
@@clientName(OpenAI.LogProb.logprob, "logProb");
@@clientName(
  MicrosoftFabricPreviewTool.fabric_dataagent_preview,
  "FabricDataAgentPreview"
);
@@clientName(AgentObject, "AgentDetails");
@@clientName(AgentVersionObject, "AgentVersionDetails");
@@clientName(MemoryStoreObject, "MemoryStoreDetails");
@@clientName(AzureAISearchTool.azure_ai_search, "AzureAISearch");
@@clientName(OpenAI.FileSearchTool.max_num_results, "maxResults");
@@clientName(OpenAI.MCPApprovalResponse.approve, "approved");
@@clientName(CreateAgentRequest.name, "agentName");
@@clientName(CreateAgentFromManifestRequest.name, "agentName");
@@clientName(OpenApiTool.openapi, "openApi");

// Rename request models to avoid collision with synthetic body types generated
// by the Java codegen. The codegen names synthetic bodies as {OperationName}Request,
// which clashes with the identically-named TypeSpec models, causing a "1" suffix.
@@clientName(CreateAgentRequest, "CreateAgentInput");
@@clientName(UpdateAgentRequest, "UpdateAgentInput");
@@clientName(CreateAgentVersionRequest, "CreateAgentVersionInput");
@@clientName(CreateAgentFromManifestRequest, "CreateAgentFromManifestInput");
@@clientName(UpdateAgentFromManifestRequest, "UpdateAgentFromManifestInput");
@@clientName(
  CreateAgentVersionFromManifestRequest,
  "CreateAgentVersionFromManifestInput"
);
@@clientName(UpdateToolboxRequest, "UpdateToolboxInput");

// Replace OpenAPI schema-derived names with domain-oriented names.
@@clientName(
  OpenAI.CreateTranscriptionResponseJsonUsage,
  "TranscriptTextUsage"
);
@@clientName(
  OpenAI.CreateTranscriptionResponseJsonUsageType,
  "TranscriptTextUsageType"
);
@@clientName(
  MicrosoftCopilotToolsetConfig,
  "MicrosoftCopilotToolsetConfiguration"
);
@@clientName(
  MicrosoftCopilotToolsetDefaultConfig,
  "MicrosoftCopilotToolsetDefaultConfiguration"
);
@@doc(
  GitHubCopilotToolsetConfig,
  "The legacy per-tool enablement override retained for compatibility. Use `MicrosoftCopilotToolsetConfiguration` for new integrations."
);
@@doc(
  GitHubCopilotToolsetDefaultConfig,
  "The legacy default enablement setting retained for compatibility. Use `MicrosoftCopilotToolsetDefaultConfiguration` for new integrations."
);
@@clientName(MicrosoftCopilotToolsetConfig.name, "toolName");
@@clientName(
  MicrosoftCopilotToolsetPreview.default_config,
  "defaultConfiguration"
);
@@clientName(MicrosoftCopilotToolsetPreview.configs, "toolConfigurations");
@@clientName(GitHubCopilotToolsetConfig.name, "toolName");
@@clientName(
  GitHubCopilotToolsetPreview.default_config,
  "defaultConfiguration"
);
@@clientName(GitHubCopilotToolsetPreview.configs, "toolConfigurations");
@@clientName(RaiInvocationMode, "RaiInvocationResponseMode");
@@clientName(OpenAI.RealtimeAudioFormats, "RealtimeAudioFormat");
@@clientName(OpenAI.RealtimeAudioFormatsAudioPcm, "RealtimePcmAudioFormat");
@@clientName(OpenAI.RealtimeAudioFormatsAudioPcma, "RealtimePcmaAudioFormat");
@@clientName(OpenAI.RealtimeAudioFormatsAudioPcmu, "RealtimePcmuAudioFormat");
@@clientName(OpenAI.RealtimeAudioFormatsType, "RealtimeAudioFormatType");

// Put Event at the end of concrete Realtime client-event model names.
@@clientName(
  OpenAI.RealtimeClientEventConversationItemCreate,
  "RealtimeConversationItemCreateEvent"
);
@@clientName(
  OpenAI.RealtimeClientEventConversationItemDelete,
  "RealtimeConversationItemDeleteEvent"
);
@@clientName(
  OpenAI.RealtimeClientEventConversationItemRetrieve,
  "RealtimeConversationItemRetrieveEvent"
);
@@clientName(
  OpenAI.RealtimeClientEventConversationItemTruncate,
  "RealtimeConversationItemTruncateEvent"
);
@@clientName(
  OpenAI.RealtimeClientEventInputAudioBufferAppend,
  "RealtimeInputAudioBufferAppendEvent"
);
@@clientName(
  OpenAI.RealtimeClientEventInputAudioBufferClear,
  "RealtimeInputAudioBufferClearEvent"
);
@@clientName(
  OpenAI.RealtimeClientEventInputAudioBufferCommit,
  "RealtimeInputAudioBufferCommitEvent"
);
@@clientName(
  OpenAI.RealtimeClientEventOutputAudioBufferClear,
  "RealtimeOutputAudioBufferClearEvent"
);
@@clientName(
  OpenAI.RealtimeClientEventResponseCancel,
  "RealtimeResponseCancelEvent"
);
@@clientName(
  OpenAI.RealtimeClientEventResponseCreate,
  "RealtimeResponseCreateEvent"
);
@@clientName(
  OpenAI.RealtimeClientEventSessionUpdate,
  "RealtimeSessionUpdateEvent"
);

// Put Event at the end of concrete Realtime server-event model names.
@@clientName(
  OpenAI.RealtimeServerEventConversationCreated,
  "RealtimeConversationCreatedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventConversationItemAdded,
  "RealtimeConversationItemAddedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventConversationItemCreated,
  "RealtimeConversationItemCreatedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventConversationItemDeleted,
  "RealtimeConversationItemDeletedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventConversationItemDone,
  "RealtimeConversationItemDoneEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventConversationItemInputAudioTranscriptionCompleted,
  "RealtimeConversationItemInputAudioTranscriptionCompletedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventConversationItemInputAudioTranscriptionDelta,
  "RealtimeConversationItemInputAudioTranscriptionDeltaEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventConversationItemInputAudioTranscriptionFailed,
  "RealtimeConversationItemInputAudioTranscriptionFailedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventConversationItemInputAudioTranscriptionSegment,
  "RealtimeConversationItemInputAudioTranscriptionSegmentEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventConversationItemRetrieved,
  "RealtimeConversationItemRetrievedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventConversationItemTruncated,
  "RealtimeConversationItemTruncatedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventInputAudioBufferCleared,
  "RealtimeInputAudioBufferClearedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventInputAudioBufferCommitted,
  "RealtimeInputAudioBufferCommittedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventInputAudioBufferDtmfEventReceived,
  "RealtimeInputAudioBufferDtmfReceivedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventInputAudioBufferSpeechStarted,
  "RealtimeInputAudioBufferSpeechStartedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventInputAudioBufferSpeechStopped,
  "RealtimeInputAudioBufferSpeechStoppedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventInputAudioBufferTimeoutTriggered,
  "RealtimeInputAudioBufferTimeoutTriggeredEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventOutputAudioBufferCleared,
  "RealtimeOutputAudioBufferClearedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventOutputAudioBufferStarted,
  "RealtimeOutputAudioBufferStartedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventOutputAudioBufferStopped,
  "RealtimeOutputAudioBufferStoppedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventRateLimitsUpdated,
  "RealtimeRateLimitsUpdatedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseAudioDelta,
  "RealtimeResponseAudioDeltaEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseAudioDone,
  "RealtimeResponseAudioDoneEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseAudioTranscriptDelta,
  "RealtimeResponseAudioTranscriptDeltaEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseAudioTranscriptDone,
  "RealtimeResponseAudioTranscriptDoneEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseContentPartAdded,
  "RealtimeResponseContentPartAddedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseContentPartDone,
  "RealtimeResponseContentPartDoneEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseContentPartDonePart,
  "RealtimeResponseContentPart"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseCreated,
  "RealtimeResponseCreatedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseDone,
  "RealtimeResponseDoneEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseFunctionCallArgumentsDelta,
  "RealtimeResponseFunctionCallArgumentsDeltaEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseFunctionCallArgumentsDone,
  "RealtimeResponseFunctionCallArgumentsDoneEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseOutputItemAdded,
  "RealtimeResponseOutputItemAddedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseOutputItemDone,
  "RealtimeResponseOutputItemDoneEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseTextDelta,
  "RealtimeResponseTextDeltaEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseTextDone,
  "RealtimeResponseTextDoneEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventSessionCreated,
  "RealtimeSessionCreatedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventSessionUpdated,
  "RealtimeSessionUpdatedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventSessionCreated.session,
  "sessionResponseConfiguration",
  "java"
);
@@clientName(
  OpenAI.RealtimeServerEventSessionUpdated.session,
  "sessionResponseConfiguration",
  "java"
);
@@clientName(
  OpenAI.RealtimeSessionCreateRequestUnion,
  "RealtimeSessionConfigurationBase"
);
@@clientName(
  OpenAI.RealtimeSessionCreateRequestGA,
  "RealtimeSessionConfiguration"
);
@@clientName(
  OpenAI.RealtimeSessionCreateRequestGAAudio,
  "RealtimeSessionAudioConfiguration"
);
@@clientName(
  OpenAI.RealtimeSessionCreateRequestGAAudioInput,
  "RealtimeSessionAudioInput"
);
@@clientName(
  OpenAI.RealtimeSessionCreateRequestGAAudioOutput,
  "RealtimeSessionAudioOutput"
);
@@clientName(
  OpenAI.VoiceIdsOrCustomVoice,
  "RealtimeSessionAudioOutputVoice",
  "java"
);
@@clientName(
  OpenAI.RealtimeSessionCreateRequestGATracing,
  "RealtimeSessionTracingConfiguration"
);
@@clientName(
  OpenAI.RealtimeSessionCreateRequestUnionType,
  "RealtimeSessionType"
);
@@clientName(
  OpenAI.RealtimeTranscriptionSessionCreateRequestGA,
  "RealtimeTranscriptionSessionConfiguration"
);
@@clientName(
  OpenAI.RealtimeTranscriptionSessionCreateRequestGAAudio,
  "RealtimeTranscriptionSessionAudioConfiguration"
);
@@clientName(
  OpenAI.RealtimeTranscriptionSessionCreateRequestGAAudioInput,
  "RealtimeTranscriptionSessionAudioInput"
);
@@clientName(
  OpenAI.RealtimeTurnDetectionSemanticVad,
  "RealtimeSemanticVadTurnDetection"
);
@@clientName(
  OpenAI.RealtimeTurnDetectionServerVad,
  "RealtimeServerVadTurnDetection"
);
@@clientName(TelephonyBindingListItem.etag, "eTag");
@@clientName(TelephonyCampaign.etag, "eTag", "java");
@@clientName(
  OpenAI.TranscriptTextUsageTokensInputTokenDetails,
  "TranscriptTextInputTokenDetails"
);
@@clientName(UpdateTelephonyBindingRequest, "UpdateTelephonyBindingInput");
@@clientName(ImmediateSchedule, "TelephonyCampaignImmediateSchedule", "java");
@@clientName(AtTimeSchedule, "TelephonyCampaignAtTimeSchedule", "java");
@@clientName(
  PerRecipientSchedule,
  "TelephonyCampaignPerRecipientSchedule",
  "java"
);
@@clientName(
  FixedIntervalRetryPolicy,
  "TelephonyFixedIntervalRetryPolicy",
  "java"
);
@@clientName(PhoneNumber, "TelephonyPhoneNumber", "java");
@@clientName(TeamsAddress, "TelephonyTeamsAddress", "java");
@@clientName(SipAddress, "TelephonySipAddress", "java");

// Use Configuration rather than Config in voice-agent model names and properties.
@@clientName(VoiceAgentAnimationConfig, "VoiceAgentAnimationConfiguration");
@@clientName(VoiceAgentAudioConfig, "VoiceAgentAudioConfiguration");
@@clientName(VoiceAgentAudioInputConfig, "VoiceAgentAudioInputConfiguration");
@@clientName(VoiceAgentAudioOutputConfig, "VoiceAgentAudioOutputConfiguration");
@@clientName(VoiceAgentVoiceConfig.prefer_locales, "preferredLocales");
@@clientName(VoiceAgentAvatarConfig, "VoiceAgentAvatarConfiguration");
@@clientName(VoiceAgentAvatarVideoParams, "VoiceAgentAvatarVideoParameters");
@@clientName(
  VoiceAgentAzureSemanticVadEnTurnDetection,
  "VoiceAgentAzureSemanticVadEnglishTurnDetection"
);

// Duration-typed Java properties do not need wire-unit suffixes in their client names.
@@clientName(
  OpenAI.RealtimeServerEventConversationItemInputAudioTranscriptionCompleted.logprobs,
  "logProbs",
  "java"
);
@@clientName(
  OpenAI.RealtimeServerEventConversationItemInputAudioTranscriptionDelta.logprobs,
  "logProbs",
  "java"
);
@@clientName(TelephonyCallRecord.duration_ms, "duration", "java");
@@clientName(TelephonyCallSummary.duration_ms, "duration", "java");
@@clientName(OpenAI.ImageGenTool.frame_duration_ms, "frameDuration", "java");
@@clientName(
  VoiceAgentAzureSemanticVadEnTurnDetection.idle_timeout_ms,
  "idleTimeout",
  "java"
);
@@clientName(
  VoiceAgentAzureSemanticVadEnTurnDetection.prefix_padding_ms,
  "prefixPadding",
  "java"
);
@@clientName(
  VoiceAgentAzureSemanticVadEnTurnDetection.silence_duration_ms,
  "silenceDuration",
  "java"
);
@@clientName(
  VoiceAgentAzureSemanticVadEnTurnDetection.speech_duration_ms,
  "speechDuration",
  "java"
);
@@clientName(
  VoiceAgentInterimResponseConfig.latency_threshold_ms,
  "latencyThreshold",
  "java"
);
@@clientName(
  VoiceAgentServerEventResponseAnimationVisemeDelta.audio_offset_ms,
  "audioOffset",
  "java"
);
@@clientName(
  VoiceAgentServerVadTurnDetection.speech_duration_ms,
  "speechDuration",
  "java"
);
@@clientName(
  VoiceAgentSubagent.invoke_timeout_seconds,
  "invokeTimeout",
  "java"
);
@@clientName(
  VoiceAgentTranscriptionPhrase.duration_milliseconds,
  "duration",
  "java"
);
@@clientName(
  VoiceAgentTranscriptionPhrase.offset_milliseconds,
  "offset",
  "java"
);
@@clientName(
  VoiceAgentTranscriptionWord.duration_milliseconds,
  "duration",
  "java"
);
@@clientName(VoiceAgentTranscriptionWord.offset_milliseconds, "offset", "java");
@@clientName(VoiceAudioItem.duration_ms, "duration", "java");
@@clientName(VoiceAudioItem.start_offset_ms, "offset", "java");
@@clientName(VoiceAudioItem.blob_uri, "blobUrl", "java");
@@clientName(VoiceGeneratedAudioItem.duration_ms, "duration", "java");
@@clientName(VoiceGeneratedAudioItem.start_offset_ms, "offset", "java");
@@clientName(VoiceGeneratedAudioItem.blob_uri, "blobUrl", "java");
@@clientName(VoiceRecording.duration_ms, "duration", "java");
@@clientName(VoiceRecording.blob_uri, "blobUrl", "java");
@@clientName(
  VoiceAgentAzureSemanticVadMultilingualTurnDetection.prefix_padding_ms,
  "prefixPadding",
  "java"
);
@@clientName(
  VoiceAgentAzureSemanticVadMultilingualTurnDetection.silence_duration_ms,
  "silenceDuration",
  "java"
);
@@clientName(
  VoiceAgentAzureSemanticVadMultilingualTurnDetection.speech_duration_ms,
  "speechDuration",
  "java"
);
@@clientName(
  VoiceAgentAzureSemanticVadMultilingualTurnDetection.idle_timeout_ms,
  "idleTimeout",
  "java"
);
@@clientName(
  VoiceAgentAzureSemanticVadTurnDetection.prefix_padding_ms,
  "prefixPadding",
  "java"
);
@@clientName(
  VoiceAgentAzureSemanticVadTurnDetection.silence_duration_ms,
  "silenceDuration",
  "java"
);
@@clientName(
  VoiceAgentAzureSemanticVadTurnDetection.speech_duration_ms,
  "speechDuration",
  "java"
);
@@clientName(
  VoiceAgentAzureSemanticVadTurnDetection.idle_timeout_ms,
  "idleTimeout",
  "java"
);
@@clientName(VoiceAgentEndOfUtteranceDetection.timeout_ms, "timeout", "java");
@@clientName(VoiceAgentHandoffCondition.delay_ms, "delay", "java");
@@clientName(VoiceAgentHandoffEdgeState.delay_ms, "delay", "java");
@@clientName(
  VoiceAgentServerEventSessionHandoffCompleted.prepare_duration_ms,
  "prepareDuration",
  "java"
);
@@clientName(
  VoiceAgentServerEventSessionHandoffCompleted.duration_ms,
  "duration",
  "java"
);
@@clientName(
  InlineVoiceSubagent.parallel_tool_calls,
  "parallelToolCallsEnabled",
  "java"
);
@@clientName(
  VoiceAgentServerEventResponseAudioTimestampDelta.audio_duration_ms,
  "audioDuration",
  "java"
);
@@clientName(
  VoiceAgentServerEventResponseAudioTimestampDelta.audio_offset_ms,
  "audioOffset",
  "java"
);
@@clientName(
  OpenAI.RealtimeTurnDetectionServerVad.silence_duration_ms,
  "silenceDuration",
  "java"
);
@@clientName(
  OpenAI.RealtimeTurnDetectionServerVad.idle_timeout_ms,
  "idleTimeout",
  "java"
);
@@clientName(OpenAI.TranscriptTextUsageDuration.seconds, "duration", "java");
@@clientName(VoiceAgentDefinition.subagent_config, "subagentConfiguration");
@@clientName(
  VoiceAgentEndOfUtteranceDetectionModel.semantic_detection_v1_en,
  "SEMANTIC_DETECTION_V1_ENGLISH"
);
@@clientName(
  VoiceAgentDelegateSubagentConfig,
  "VoiceAgentDelegateSubagentConfiguration"
);
@@clientName(VoiceAgentGreetingConfig, "VoiceAgentGreetingConfiguration");
@@clientName(
  VoiceAgentInlineSubagentConfig,
  "VoiceAgentInlineSubagentConfiguration"
);
@@clientName(
  VoiceAgentInterimResponseConfig,
  "VoiceAgentInterimResponseConfiguration"
);
@@clientName(
  VoiceAgentLlmGeneratedGreetingConfig,
  "VoiceAgentLlmGeneratedGreetingConfiguration"
);
@@clientName(
  VoiceAgentLlmInterimResponseConfig,
  "VoiceAgentLlmInterimResponseConfiguration"
);
@@clientName(VoiceAgentMcpTool.tool_configs, "toolConfigurations");
@@clientName(
  VoiceAgentResponseCreateParams,
  "VoiceAgentResponseCreateOptions",
  "java"
);

// Put Event at the end of concrete voice-agent client and server event names.
@@clientName(
  VoiceAgentClientEventRtcCallSdpCreate,
  "VoiceAgentRtcCallSdpCreateEvent"
);
@@clientName(
  VoiceAgentClientEventSessionAvatarConnect,
  "VoiceAgentSessionAvatarConnectEvent"
);
@@clientName(
  VoiceAgentServerEventResponseAnimationBlendshapesDelta,
  "VoiceAgentResponseAnimationBlendshapeDeltaEvent"
);
@@clientName(
  VoiceAgentServerEventResponseAnimationBlendshapesDone,
  "VoiceAgentResponseAnimationBlendshapeDoneEvent"
);
@@clientName(
  VoiceAgentServerEventResponseAnimationVisemeDelta,
  "VoiceAgentResponseAnimationVisemeDeltaEvent"
);
@@clientName(
  VoiceAgentServerEventResponseAnimationVisemeDone,
  "VoiceAgentResponseAnimationVisemeDoneEvent"
);
@@clientName(
  VoiceAgentServerEventResponseAudioTimestampDelta,
  "VoiceAgentResponseAudioTimestampDeltaEvent"
);
@@clientName(
  VoiceAgentServerEventResponseAudioTimestampDone,
  "VoiceAgentResponseAudioTimestampDoneEvent"
);
@@clientName(
  VoiceAgentServerEventResponseVideoDelta,
  "VoiceAgentResponseVideoDeltaEvent"
);
@@clientName(VoiceAgentServerEventRtcCallError, "VoiceAgentRtcCallErrorEvent");
@@clientName(
  VoiceAgentServerEventRtcCallSdpCreated,
  "VoiceAgentRtcCallSdpCreatedEvent"
);
@@clientName(
  VoiceAgentServerEventSessionAvatarConnecting,
  "VoiceAgentSessionAvatarConnectingEvent"
);
@@clientName(
  VoiceAgentServerEventSessionAvatarSwitchToIdle,
  "VoiceAgentSessionAvatarSwitchToIdleEvent"
);
@@clientName(
  VoiceAgentServerEventSessionAvatarSwitchToSpeaking,
  "VoiceAgentSessionAvatarSwitchToSpeakingEvent"
);
@@clientName(
  VoiceAgentServerEventSessionSubagentAborted,
  "VoiceAgentSessionSubagentAbortedEvent"
);
@@clientName(
  VoiceAgentServerEventSessionSubagentCompleted,
  "VoiceAgentSessionSubagentCompletedEvent"
);
@@clientName(
  VoiceAgentServerEventSessionSubagentStarted,
  "VoiceAgentSessionSubagentStartedEvent"
);
@@clientName(
  VoiceAgentServerEventSessionHandoffStarted,
  "VoiceAgentSessionHandoffStartedEvent"
);
@@clientName(
  VoiceAgentServerEventSessionHandoffAborted,
  "VoiceAgentSessionHandoffAbortedEvent"
);
@@clientName(
  VoiceAgentServerEventSessionHandoffCompleted,
  "VoiceAgentSessionHandoffCompletedEvent"
);
@@clientName(VoiceAgentServerEventWarning, "VoiceAgentWarningEvent");
@@clientName(VoiceAgentServerEventWarningDetails, "VoiceAgentWarningDetails");
@@clientName(
  VoiceAgentSessionAvatarConfig,
  "VoiceAgentSessionAvatarConfiguration"
);
@@clientName(
  VoiceAgentSessionResponseConfig,
  "VoiceAgentSessionResponseConfiguration"
);
@@clientName(VoiceAgentSessionResponseConfig.object, "objectType");
@@clientName(
  VoiceAgentSessionUpdateConfig,
  "VoiceAgentSessionUpdateConfiguration"
);
@@clientName(
  VoiceAgentStaticInterimResponseConfig,
  "VoiceAgentStaticInterimResponseConfiguration"
);
@@clientName(VoiceAgentSubagentConfig, "VoiceAgentSubagentConfiguration");
@@clientName(
  VoiceAgentTemplateGreetingConfig,
  "VoiceAgentTemplateGreetingConfiguration"
);
@@clientName(
  VoiceAgentTurnDetectionConfig,
  "VoiceAgentTurnDetectionConfiguration"
);
@@clientName(
  VoiceAgentTurnDetectionType.azure_semantic_vad_en,
  "AZURE_SEMANTIC_VAD_ENGLISH"
);
@@clientName(VoiceAgentVoiceConfig, "VoiceAgentVoiceConfiguration");
@@clientName(VoiceConversation.object, "objectType");
@@clientName(OpenAI.RealtimeResponse.object, "objectType");
@@clientName(OpenAI.VoiceIdsShared, "VoiceIds");

// Use natural Java ordering for Realtime conversation-message model names.
@@clientName(
  OpenAI.RealtimeConversationItemMessageAssistant,
  "RealtimeConversationItemAssistantMessage"
);
@@clientName(
  OpenAI.RealtimeConversationItemMessageSystem,
  "RealtimeConversationItemSystemMessage"
);
@@clientName(
  OpenAI.RealtimeConversationItemMessageUser,
  "RealtimeConversationItemUserMessage"
);
@@clientName(
  RealtimeConversationItemObject,
  "RealtimeConversationItemObjectType"
);

// Use idiomatic Java word boundaries for file-system enum members.
@@clientName(MicrosoftCopilotBuiltInTool.filesystem_read, "FILE_SYSTEM_READ");
@@clientName(MicrosoftCopilotBuiltInTool.filesystem_write, "FILE_SYSTEM_WRITE");
@@clientName(GitHubCopilotBuiltInTool.filesystem_read, "FILE_SYSTEM_READ");
@@clientName(GitHubCopilotBuiltInTool.filesystem_write, "FILE_SYSTEM_WRITE");
@@clientName(OpenAI.ContainerMemoryLimit.`1g`, "MEMORY_1GB");
@@clientName(OpenAI.ContainerMemoryLimit.`4g`, "MEMORY_4GB");
@@clientName(OpenAI.ContainerMemoryLimit.`16g`, "MEMORY_16GB");
@@clientName(OpenAI.ContainerMemoryLimit.`64g`, "MEMORY_64GB");
@@clientName(DeleteMemoryStoreResponse, "DeleteMemoryStoreResult");
@@clientName(OpenAI.DetailEnum, "ImageDetailLevel");
@@clientName(
  _PreviewAgentToolType.fabric_dataagent_preview,
  "FABRIC_DATA_AGENT_PREVIEW"
);
@@clientName(OpenAI.MCPListToolsToolAnnotations, "McpListToolsToolAnnotations");
@@clientName(OpenAI.MCPListToolsTool, "McpListToolsTool");
@@clientName(OpenAI.MCPTool, "McpTool");
@@clientName(OpenAI.MCPListToolsToolInputSchema, "McpListToolsToolInputSchema");
@@clientName(OpenAI.MCPToolCallStatus, "McpToolCallStatus");
@@clientName(OpenAI.MCPTool.connector_id, "connectorType");
@@clientName(OpenAI.MCPToolFilter, "McpToolFilter");
@@clientName(OpenAI.MCPToolRequireApproval, "McpToolRequireApproval");
@@clientName(MCPToolboxTool, "McpToolboxTool");
@@clientName(
  MCPToolboxRequestHeaderBinding,
  "McpToolboxRequestHeaderBinding",
  "java"
);
@@clientName(
  MCPToolboxRequestHeaderBindingSource,
  "McpToolboxRequestHeaderBindingSource",
  "java"
);
@@clientName(OpenAI.RealtimeMCPApprovalRequest, "RealtimeMcpApprovalInput");
@@clientName(OpenAI.RealtimeMCPApprovalResponse, "RealtimeMcpApprovalOutput");
@@clientName(OpenAI.RealtimeMCPApprovalResponse.approve, "approved");
@@clientName(OpenAI.RealtimeMCPError, "RealtimeMcpError");
@@clientName(OpenAI.RealtimeMCPListTools, "RealtimeMcpListTools");
@@clientName(OpenAI.RealtimeMCPProtocolError, "RealtimeMcpProtocolError");
@@clientName(OpenAI.RealtimeMCPToolCall, "RealtimeMcpToolCall");
@@clientName(
  OpenAI.RealtimeMCPToolExecutionError,
  "RealtimeMcpToolExecutionError"
);
@@clientName(
  OpenAI.RealtimeServerEventMCPListToolsCompleted,
  "RealtimeMcpListToolsCompletedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventMCPListToolsFailed,
  "RealtimeMcpListToolsFailedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventMCPListToolsInProgress,
  "RealtimeMcpListToolsInProgressEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseMCPCallArgumentsDelta,
  "RealtimeResponseMcpCallArgumentsDeltaEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseMCPCallArgumentsDone,
  "RealtimeResponseMcpCallArgumentsDoneEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseMCPCallCompleted,
  "RealtimeResponseMcpCallCompletedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseMCPCallFailed,
  "RealtimeResponseMcpCallFailedEvent"
);
@@clientName(
  OpenAI.RealtimeServerEventResponseMCPCallInProgress,
  "RealtimeResponseMcpCallInProgressEvent"
);
@@clientName(MemorySearchPreviewTool.update_delay, "updateDelaySeconds");
@@clientName(AgentObject.blueprint, "blueprintIdentity");
@@clientName(CodeConfiguration.content_hash, "contentSha256");
@@clientName(
  HostedAgentDefinition.enable_memory_snapshot,
  "memorySnapshotEnabled",
  "java"
);
@@clientName(AgentOptimizationCandidateEvaluation.score, "averageScore");
@@clientName(AgentOptimizationCandidateEvaluation.avg_tokens, "averageTokens");
@@clientName(
  AgentOptimizationCandidateEvaluation.avg_latency_ms,
  "averageLatency",
  "java"
);
@@clientName(AgentOptimizationCandidateEvaluation.eval_id, "evaluationId");
@@clientName(
  AgentOptimizationCandidateEvaluation.eval_run_id,
  "evaluationRunId"
);
@@clientName(
  AgentOptimizationJobLatency.avg_latency_ms,
  "averageLatency",
  "java"
);
@@clientName(AgentOptimizationJob.run_duration_ms, "runDuration", "java");
@@clientName(AgentOptimizationEvaluator, "AgentOptimizationEvaluatorReference");
@@clientName(SessionFileWriteResponse, "SessionFileWriteResult");
@@clientName(Microsoft365PublishResponse, "Microsoft365PublishResult");
@@clientName(
  OpenAI.ResponseFormatJsonSchemaSchema,
  "ResponseFormatJsonSchemaInner"
);
@@clientName(
  OpenAI.ResponseUsageInputTokensDetails.cached_tokens,
  "cachedTokensCount"
);

//rename object types to avoid confusion with Java objects
@@clientName(AgentObject.object, "objectType");
@@clientName(AgentVersionObject.object, "objectType");
@@clientName(DeleteMemoryStoreResponse.object, "objectType");
@@clientName(MemoryStoreObject.object, "objectType");
@@clientName(MemoryStoreDeleteScopeResponse.object, "objectType");

// Rename OpenAI.Error to avoid conflict with Azure.Core.Foundations.Error.
// OpenAI.Error is the object type of the `error` properties in `ApiErrorResponse`
// and `MemoryStoreUpdateResponse`.
@@clientName(OpenAI.Error, "ApiError");
@@clientName(OpenApiFunctionDefinition.default_params, "defaultParameters");
@@clientName(OpenAI.ApplyPatchToolParam, "ApplyPatchToolParameter", "java");
@@clientName(OpenAI.CustomToolParam, "CustomToolParameter", "java");
@@clientName(OpenAI.NamespaceToolParam, "NamespaceTool", "java");
@@clientName(OpenAI.ToolSearchToolParam, "ToolSearchTool", "java");
@@clientName(
  OpenAI.FunctionShellToolParam,
  "FunctionShellToolParameter",
  "java"
);
@@clientName(OpenAI.LocalShellToolParam, "LocalShellToolParameter", "java");
@@clientName(
  OpenAI.CustomGrammarFormatParam,
  "CustomGrammarFormatParameter",
  "java"
);
@@clientName(
  OpenAI.AutoCodeInterpreterToolParam,
  "AutoCodeInterpreterToolParameter",
  "java"
);
@@clientName(OpenAI.ContainerAutoParam, "ContainerAutoParameter", "java");
@@clientName(
  OpenAI.ContainerNetworkPolicyParam,
  "ContainerNetworkPolicyParameter",
  "java"
);
@@clientName(
  OpenAI.ContainerNetworkPolicyAllowlistParam,
  "ContainerNetworkPolicyAllowlistParameter",
  "java"
);
@@clientName(
  OpenAI.ContainerNetworkPolicyDisabledParam,
  "ContainerNetworkPolicyDisabledParameter",
  "java"
);
@@clientName(
  OpenAI.ContainerNetworkPolicyDomainSecretParam,
  "ContainerNetworkPolicyDomainSecretParameter",
  "java"
);
@@clientName(OpenAI.CustomTextFormatParam, "CustomTextFormatParameter", "java");
@@clientName(
  OpenAI.FunctionShellToolParamEnvironmentContainerReferenceParam,
  "FunctionShellToolParameterEnvironmentContainerReferenceParameter",
  "java"
);
@@clientName(
  OpenAI.FunctionShellToolParamEnvironmentLocalEnvironmentParam,
  "FunctionShellToolParameterEnvironmentLocalEnvironmentParameter",
  "java"
);
@@clientName(OpenAI.InlineSkillParam, "InlineSkillParameter", "java");
@@clientName(
  OpenAI.InlineSkillSourceParam,
  "InlineSkillSourceParameter",
  "java"
);
@@clientName(OpenAI.LocalSkillParam, "LocalSkillParameter", "java");
@@clientName(OpenAI.SkillReferenceParam, "SkillReferenceParameter", "java");
@@clientName(
  OpenAI.ProgrammaticToolCallingParam,
  "ProgrammaticToolCallingParameter",
  "java"
);
@@clientName(ToolboxVersionObject, "ToolboxVersionDetails", "java");
@@clientName(ToolboxObject, "ToolboxDetails", "java");
@@clientName(WorkIQPreviewTool, "WorkIqPreviewTool", "java");
@@clientName(FabricIQPreviewTool, "FabricIqPreviewTool", "java");
@@clientName(WebIQPreviewTool, "WebIqPreviewTool", "java");
@@clientName(WorkIQPreviewToolboxTool, "WorkIqPreviewToolboxTool", "java");
@@clientName(FabricIQPreviewToolboxTool, "FabricIqPreviewToolboxTool", "java");
@@clientName(WebIQPreviewToolboxTool, "WebIqPreviewToolboxTool", "java");
@@clientName(AgentOptimizationJobs.create, "createOptimizationJob", "java");
@@clientName(AgentOptimizationJobs.get, "getOptimizationJob", "java");
@@clientName(
  AgentOptimizationJobs.downloadFile,
  "downloadOptimizationJobFile",
  "java"
);
@@clientName(AgentOptimizationJobs.list, "listOptimizationJobs", "java");
@@clientName(AgentOptimizationJobs.cancel, "cancelOptimizationJob", "java");
@@clientName(AgentOptimizationJobs.delete, "deleteOptimizationJob", "java");
@@clientName(AgentOptimizationJobs.estimate, "estimateOptimizationJob", "java");
@@clientName(
  AgentOptimizationJobCandidates.listCandidates,
  "listOptimizationCandidates",
  "java"
);
@@clientName(
  AgentOptimizationJobCandidates.getCandidate,
  "getOptimizationCandidate",
  "java"
);
@@clientName(
  AgentOptimizationJobCandidates.promoteCandidate,
  "promoteOptimizationCandidate",
  "java"
);
@@clientName(
  VoiceAgentSoundscapeConfig,
  "VoiceAgentSoundscapeConfiguration",
  "java"
);
@@clientName(
  VoiceAgentSoundscapeTrackConfig,
  "VoiceAgentSoundscapeTrackConfiguration",
  "java"
);
@@clientName(
  VoiceAgentSoundscapeWorkingTrackConfig,
  "VoiceAgentSoundscapeWorkingTrackConfiguration",
  "java"
);
@@clientName(
  VoiceAgentSoundscapeSourceConfig,
  "VoiceAgentSoundscapeSourceConfiguration",
  "java"
);
@@clientName(VoiceAgentSoundscapeWorkingTrackConfig.delay_ms, "delay", "java");
@@clientName(UploadSessionFileParams.agent_session_id, "sessionId", "java");
@@clientName(DownloadSessionFileParams.agent_session_id, "sessionId", "java");
@@clientName(ListSessionFilesParams.agent_session_id, "sessionId", "java");
@@clientName(DeleteSessionFileParams.agent_session_id, "sessionId", "java");
@@clientName(OpenAI.RealtimeMCPHTTPError, "RealtimeMcpHttpError", "java");

// Reuse one expandable type for the repeated `object: "realtime.item"` literal.
@@clientName(
  OpenAI.RealtimeConversationItemMessageSystem.object,
  "objectType",
  "java"
);
@@clientName(
  OpenAI.RealtimeConversationItemMessageUser.object,
  "objectType",
  "java"
);
@@clientName(
  OpenAI.RealtimeConversationItemMessageAssistant.object,
  "objectType",
  "java"
);
@@clientName(
  OpenAI.RealtimeConversationItemFunctionCall.object,
  "objectType",
  "java"
);
@@clientName(
  OpenAI.RealtimeConversationItemFunctionCallOutput.object,
  "objectType",
  "java"
);

// --------------------------------------------------------------------------------
// Visibility and usage
// --------------------------------------------------------------------------------

// Keep both concrete voice definitions public.
@@access(VoiceAgentDefinition, Access.public, "java");
@@access(VoiceAgentLiveDefinition, Access.public, "java");

// Keep the OpenAI realtime discriminator roots reachable even though the WebSocket operation is excluded.
@@usage(OpenAI.RealtimeClientEvent, Usage.input | Usage.json);
@@access(OpenAI.RealtimeClientEvent, Access.public, "java");
@@usage(OpenAI.RealtimeServerEvent, Usage.output | Usage.json);
@@access(OpenAI.RealtimeServerEvent, Access.public, "java");
@@usage(VoiceAgentTransport, Usage.input | Usage.json);
@@access(VoiceAgentTransport, Access.public, "java");

// The imported realtime item hierarchy has a second role discriminator below `type: message`.
// Mark each message leaf and content shape explicitly so Java emits constructors usable by session clients.
@@usage(
  OpenAI.RealtimeConversationItem,
  Usage.input | Usage.output | Usage.json
);
@@access(OpenAI.RealtimeConversationItem, Access.public, "java");
@@usage(
  OpenAI.RealtimeConversationItemMessage,
  Usage.input | Usage.output | Usage.json
);
@@access(OpenAI.RealtimeConversationItemMessage, Access.public, "java");
@@usage(
  OpenAI.RealtimeConversationItemMessageSystem,
  Usage.input | Usage.output | Usage.json
);
@@access(OpenAI.RealtimeConversationItemMessageSystem, Access.public, "java");
@@usage(
  OpenAI.RealtimeConversationItemMessageSystemContent,
  Usage.input | Usage.output | Usage.json
);
@@access(
  OpenAI.RealtimeConversationItemMessageSystemContent,
  Access.public,
  "java"
);
@@usage(
  OpenAI.RealtimeConversationItemMessageUser,
  Usage.input | Usage.output | Usage.json
);
@@access(OpenAI.RealtimeConversationItemMessageUser, Access.public, "java");
@@usage(
  OpenAI.RealtimeConversationItemMessageUserContent,
  Usage.input | Usage.output | Usage.json
);
@@access(
  OpenAI.RealtimeConversationItemMessageUserContent,
  Access.public,
  "java"
);
@@usage(
  OpenAI.RealtimeConversationItemMessageAssistant,
  Usage.input | Usage.output | Usage.json
);
@@access(
  OpenAI.RealtimeConversationItemMessageAssistant,
  Access.public,
  "java"
);
@@usage(
  OpenAI.RealtimeConversationItemMessageAssistantContent,
  Usage.input | Usage.output | Usage.json
);
@@access(
  OpenAI.RealtimeConversationItemMessageAssistantContent,
  Access.public,
  "java"
);
@@access(MemoryStoreSearchResponse, Access.public);
@@usage(MemoryStoreSearchResponse, Usage.output);

// Emit Azure-specific OutputItem subtypes as public Java classes
@@access(BingGroundingToolCall, Access.public);
@@usage(BingGroundingToolCall, Usage.input);
@@access(BingGroundingToolCallOutput, Access.public);
@@usage(BingGroundingToolCallOutput, Usage.input);
@@access(SharepointGroundingToolCall, Access.public);
@@usage(SharepointGroundingToolCall, Usage.input);
@@access(SharepointGroundingToolCallOutput, Access.public);
@@usage(SharepointGroundingToolCallOutput, Usage.input);
@@access(AzureAISearchToolCall, Access.public);
@@usage(AzureAISearchToolCall, Usage.input);
@@access(AzureAISearchToolCallOutput, Access.public);
@@usage(AzureAISearchToolCallOutput, Usage.input);
@@access(BingCustomSearchToolCall, Access.public);
@@usage(BingCustomSearchToolCall, Usage.input);
@@access(BingCustomSearchToolCallOutput, Access.public);
@@usage(BingCustomSearchToolCallOutput, Usage.input);
@@access(OpenApiToolCall, Access.public);
@@usage(OpenApiToolCall, Usage.input);
@@access(OpenApiToolCallOutput, Access.public);
@@usage(OpenApiToolCallOutput, Usage.input);
@@access(BrowserAutomationToolCall, Access.public);
@@usage(BrowserAutomationToolCall, Usage.input);
@@access(BrowserAutomationToolCallOutput, Access.public);
@@usage(BrowserAutomationToolCallOutput, Usage.input);
@@access(FabricDataAgentToolCall, Access.public);
@@usage(FabricDataAgentToolCall, Usage.input);
@@access(FabricDataAgentToolCallOutput, Access.public);
@@usage(FabricDataAgentToolCallOutput, Usage.input);
@@access(AzureFunctionToolCall, Access.public);
@@usage(AzureFunctionToolCall, Usage.input);
@@access(AzureFunctionToolCallOutput, Access.public);
@@usage(AzureFunctionToolCallOutput, Usage.input);
@@access(A2AToolCall, Access.public);
@@usage(A2AToolCall, Usage.input);
@@access(A2AToolCallOutput, Access.public);
@@usage(A2AToolCallOutput, Usage.input);
@@access(MemorySearchToolCall, Access.public);
@@usage(MemorySearchToolCall, Usage.input);
@@access(MemoryCommandToolCall, Access.public);
@@usage(MemoryCommandToolCall, Usage.input);
@@access(MemoryCommandToolCallOutput, Access.public);
@@usage(MemoryCommandToolCallOutput, Usage.input);
@@access(ToolCallStatus, Access.public);
@@usage(ToolCallStatus, Usage.input);
@@usage(FoundryFeaturesOptInKeys, Usage.input);
@@access(FoundryFeaturesOptInKeys, Access.internal, "java");
@@usage(AgentDefinitionOptInKeys, Usage.input, "java");
@@access(AgentDefinitionOptInKeys, Access.internal, "java");
@@usage(OpenAI.ApproximateLocation, Usage.input, "java");
@@access(OpenAI.ApproximateLocation, Access.public, "java");
@@usage(OpenAI.WebSearchApproximateLocation, Usage.input, "java");
@@access(OpenAI.WebSearchApproximateLocation, Access.public, "java");
@@usage(OpenAI.IncludeEnum, Usage.input);
@@access(OpenAI.IncludeEnum, Access.public);
@@usage(OpenAI.ItemResource, Usage.json);
@@usage(OpenAI.CreateResponseStreamingResponse, Usage.json);
@@usage(AgentId, Usage.output);
@@access(AgentId, Access.public);
@@usage(AgentReference, Usage.input);
@@access(AgentReference, Access.public);
@@usage(MemoryStoreUpdateResponse, Usage.output);
@@access(MemoryStoreUpdateResponse, Access.public);
@@usage(AzureCreateResponseOptions, Usage.input);
@@access(AzureCreateResponseOptions, Access.public);
@@usage(AzureCreateResponseDetails, Usage.output);
@@access(AzureCreateResponseDetails, Access.public);
@@usage(CreateAgentVersionRequest, Usage.input);
@@access(CreateAgentVersionRequest, Access.public);

// Ensure SessionLogEvent and SessionLogEventType are emitted
@@usage(SessionLogEvent, Usage.output);
@@access(SessionLogEvent, Access.public);
@@usage(SessionLogEventType, Usage.output);
@@access(SessionLogEventType, Access.public);
@@access(UpdateToolboxRequest, Access.internal, "java");

// RealtimeConversationItemMessage forms a doubly discriminated hierarchy: the base item dispatches on `type`, then
// the message branch dispatches on `role`. Each concrete message leaf redundantly redeclares its inherited
// `type: "message"` property. The Java emitter does not de-duplicate that property across this three-level hierarchy,
// so it otherwise generates duplicate `type` fields and accessors. Suppress only the redundant Java leaf properties;
// the inherited `type` discriminator remains serialized and continues to select the message branch.
@@scope(OpenAI.RealtimeConversationItemMessageSystem.type, "!java");
@@scope(OpenAI.RealtimeConversationItemMessageUser.type, "!java");
@@scope(OpenAI.RealtimeConversationItemMessageAssistant.type, "!java");

// --------------------------------------------------------------------------------
// Type replacements and encodings
// --------------------------------------------------------------------------------

@@alternateType(ModelSamplingParams.max_completion_tokens, int64, "java");
@@alternateType(
  VoiceAgentServerEventResponseAnimationBlendshapesDone.output_index,
  int64,
  "java"
);

// The original type is string | OpenAI.ToolChoiceParam . Making this just string
// Prevents the emission of the full ToolChoiceParam class tree in Java, which
// is already exposed by the Stainless library. Currently there aren't any azure-isms.
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(PromptAgentDefinition.tool_choice, string);

// Structurally replace every emitted tool_choice property with an opaque union so Java exposes the wire value as
// BinaryData. The Java emitter already emits these tool choice union as BinaryData, this type override makes the
// tool choice discriminated hierarchy unreachable and prevents its emission in the generated Java code.
#suppress "@azure-tools/typespec-client-generator-core/use-union-hierarchy" "Pre-existing SDK contract; preserve the existing Java union representation."
union ToolChoiceValue {
  string,
  object: Record<unknown>,
}
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(VoiceAgentDefinition.tool_choice, ToolChoiceValue);
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(InlineVoiceSubagent.tool_choice, ToolChoiceValue);
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(
  VoiceAgentLlmGeneratedGreetingConfig.tool_choice,
  ToolChoiceValue
);
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(
  VoiceAgentSessionUpdateConfig.tool_choice,
  ToolChoiceValue
);
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(
  VoiceAgentSessionResponseConfig.tool_choice,
  ToolChoiceValue
);
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(
  VoiceAgentResponseCreateParams.tool_choice,
  ToolChoiceValue
);
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(
  OpenAI.RealtimeBetaResponseCreateParams.tool_choice,
  ToolChoiceValue
);
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(
  OpenAI.RealtimeSessionCreateRequestGA.tool_choice,
  ToolChoiceValue
);
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(
  OpenAI.RealtimeResponseCreateParams.tool_choice,
  ToolChoiceValue
);
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(
  OpenAI.RealtimeSessionCreateResponseGA.tool_choice,
  ToolChoiceValue
);
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(OpenAI.ResponseProperties.tool_choice, ToolChoiceValue);
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(OpenAI.TokenCountsBody.tool_choice, ToolChoiceValue);
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(OpenAI.BetaTokenCountsBody.tool_choice, ToolChoiceValue);
#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Using experimental feature"
@@changePropertyType(
  OpenAI.BetaResponseProperties.tool_choice,
  ToolChoiceValue
);
#suppress "@azure-tools/typespec-client-generator-core/use-union-hierarchy" "Pre-existing SDK contract; preserve the existing Java union representation."
union OpenAIRealtimeTruncationUnion {
  auto: "auto",
  disabled: "disabled",
  retentionRatio: OpenAIRealtimeTruncationRetentionRatio,
}

// TimeZone property override via model indirection
@alternateType(
  {
    identity: "java.util.TimeZone",
  },
  "java"
)
model TimeZoneType {}
union RealtimeConversationItemObject {
  string,
  realtime_item: "realtime.item",
}

// --------------------------------------------------------------------------------
// OpenAI alternate types
// --------------------------------------------------------------------------------

@@alternateType(
  OpenAI.RealtimeServerEventConversationItemInputAudioTranscriptionSegment.start,
  FoundryDurationSecondsFloat,
  "java"
);
@@alternateType(
  OpenAI.RealtimeServerEventConversationItemInputAudioTranscriptionSegment.end,
  FoundryDurationSecondsFloat,
  "java"
);
@@alternateType(
  OpenAI.RealtimeTurnDetectionServerVad.prefix_padding_ms,
  FoundryDurationMilliseconds,
  "java"
);
@@alternateType(
  OpenAI.ImageGenTool.frame_duration_ms,
  FoundryDurationMilliseconds,
  "java"
);

@@alternateType(
  OpenAI.ChatCompletionTool,
  {
    identity: "com.openai.models.chat.completions.ChatCompletionFunctionTool",
  },
  "java"
);
@@alternateType(
  OpenAI.FunctionObject,
  {
    identity: "com.openai.models.FunctionDefinition",
  },
  "java"
);
@@alternateType(
  OpenAI.FunctionParameters,
  {
    identity: "com.openai.models.FunctionParameters",
  },
  "java"
);
@@alternateType(
  OpenAI.LiveClientDelegationParam.acknowledgement_delay_ms,
  FoundryDurationMilliseconds,
  "java"
);
@@alternateType(
  OpenAI.LiveResponsesDelegationParam.acknowledgement_delay_ms,
  FoundryDurationMilliseconds,
  "java"
);
@@alternateType(
  OpenAI.LiveResponsesDelegationSettingsInputParam,
  {
    identity: "com.openai.models.live.ResponsesDelegationConfig",
  },
  "java"
);
@@alternateType(
  OpenAI.LiveInitialSessionAudioParam,
  {
    identity: "com.openai.models.live.SessionConfig.Audio",
  },
  "java"
);
@@alternateType(
  OpenAI.LiveInitialSessionAudioOutputParam,
  {
    identity: "com.openai.models.live.SessionConfig.Audio.Output",
  },
  "java"
);
@@alternateType(
  OpenAI.LiveCustomVoiceParam,
  {
    identity: "com.openai.models.live.CustomVoice",
  },
  "java"
);
@@alternateType(
  OpenAI.LiveSessionUsage,
  {
    identity: "com.openai.models.live.SessionUsage",
  },
  "java"
);

// OpenAI realtime metadata is a string map. Project it directly instead of generating a misplaced root model.
@@alternateType(OpenAI.Metadata, Record<string>, "java");
@@alternateType(OpenAI.MCPTool, OpenAI.ToolMcpTool, "java");
@@alternateType(
  OpenAI.MisalignmentErrorDetailsResource,
  {
    identity: "com.openai.models.ErrorObject.Misalignment",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeServerEventInputAudioBufferDtmfEventReceived.received_at,
  FoundryTimestamp,
  "java"
);

// Expose millisecond-valued VAD properties as Duration
@@alternateType(
  OpenAI.RealtimeTurnDetectionServerVad.silence_duration_ms,
  FoundryDurationMilliseconds,
  "java"
);
@@alternateType(
  OpenAI.RealtimeTurnDetectionServerVad.idle_timeout_ms,
  FoundryDurationMilliseconds,
  "java"
);

// Mapping these filters also suppresses their generated enum types.
@@alternateType(
  OpenAI.ComparisonFilter,
  {
    identity: "com.openai.models.ComparisonFilter",
  },
  "java"
);
@@alternateType(
  OpenAI.CompoundFilter,
  {
    identity: "com.openai.models.CompoundFilter",
  },
  "java"
);
@@alternateType(
  OpenAI.Reasoning,
  {
    identity: "com.openai.models.Reasoning",
  },
  "java"
);
@@alternateType(
  OpenAI.CacheWriteTokensDetails,
  {
    identity: "com.openai.models.responses.ResponseUsage.InputTokensDetails.CacheWriteTokensDetails",
  },
  "java"
);
@@alternateType(
  OpenAI.SvgParam,
  {
    identity: "com.openai.models.responses.Tool.ImageGeneration.Svg",
  },
  "java"
);

// Reuse standalone Responses and Realtime models from openai-java. Models that participate in the
// RealtimeClientEvent, RealtimeServerEvent, RealtimeConversationItem, or other discriminator hierarchies remain
// generated so Java's polymorphic deserialization can dispatch to their concrete subtypes.
@@alternateType(
  OpenAI.InputFileContent,
  {
    identity: "com.openai.models.responses.ResponseInputFileContent",
  },
  "java"
);
@@alternateType(
  OpenAI.InputImageContent,
  {
    identity: "com.openai.models.responses.ResponseInputImageContent",
  },
  "java"
);
@@alternateType(
  OpenAI.InputTextContent,
  {
    identity: "com.openai.models.responses.ResponseInputTextContent",
  },
  "java"
);
@@alternateType(
  OpenAI.LogProbProperties,
  {
    identity: "com.openai.models.realtime.LogProbProperties",
  },
  "java"
);
@@alternateType(
  OpenAI.NoiseReductionType,
  {
    identity: "com.openai.models.realtime.NoiseReductionType",
  },
  "java"
);
@@alternateType(
  OpenAI.Prompt,
  {
    identity: "com.openai.models.responses.ResponsePrompt",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeFunctionTool,
  {
    identity: "com.openai.models.realtime.RealtimeFunctionTool",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeReasoning,
  {
    identity: "com.openai.models.realtime.RealtimeReasoning",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeResponseStatusDetails,
  {
    identity: "com.openai.models.realtime.RealtimeResponseStatus",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeResponseUsage,
  {
    identity: "com.openai.models.realtime.RealtimeResponseUsage",
  },
  "java"
);

@alternateType(
  {
    identity: "com.openai.models.realtime.RealtimeAudioFormats.AudioPcm.Rate",
  },
  "java"
)
model OpenAIRealtimeAudioPcmRate {}
@@alternateType(
  OpenAI.RealtimeAudioFormatsAudioPcm.rate,
  OpenAIRealtimeAudioPcmRate,
  "java"
);
@alternateType(
  {
    identity: "com.openai.models.realtime.RealtimeSessionCreateRequest.Model",
  },
  "java"
)
model OpenAIRealtimeSessionModel {}
@alternateType(
  {
    identity: "com.openai.models.realtime.RealtimeSessionCreateRequest.OutputModality",
  },
  "java"
)
model OpenAIRealtimeSessionOutputModality {}
@alternateType(
  {
    identity: "com.openai.models.realtime.RealtimeTruncationRetentionRatio",
  },
  "java"
)
model OpenAIRealtimeTruncationRetentionRatio {}
@@alternateType(
  OpenAI.RealtimeSessionCreateRequestGA.`model`,
  OpenAIRealtimeSessionModel,
  "java"
);
@@alternateType(
  OpenAI.RealtimeSessionCreateRequestGA.output_modalities,
  OpenAIRealtimeSessionOutputModality[],
  "java"
);
@@alternateType(
  OpenAI.RealtimeSessionCreateRequestGA.truncation,
  OpenAIRealtimeTruncationUnion,
  "java"
);
@alternateType(
  {
    identity: "com.openai.models.realtime.RealtimeConversationItemFunctionCall.Status",
  },
  "java"
)
model OpenAIRealtimeFunctionCallStatus {}
@alternateType(
  {
    identity: "com.openai.models.realtime.RealtimeConversationItemFunctionCallOutput.Status",
  },
  "java"
)
model OpenAIRealtimeFunctionCallOutputStatus {}
@alternateType(
  {
    identity: "com.openai.models.realtime.RealtimeConversationItemAssistantMessage.Status",
  },
  "java"
)
model OpenAIRealtimeAssistantMessageStatus {}
@alternateType(
  {
    identity: "com.openai.models.realtime.RealtimeConversationItemSystemMessage.Status",
  },
  "java"
)
model OpenAIRealtimeSystemMessageStatus {}
@alternateType(
  {
    identity: "com.openai.models.realtime.RealtimeConversationItemSystemMessage.Content.Type",
  },
  "java"
)
model OpenAIRealtimeSystemMessageContentType {}
@alternateType(
  {
    identity: "com.openai.models.realtime.RealtimeConversationItemUserMessage.Status",
  },
  "java"
)
model OpenAIRealtimeUserMessageStatus {}
@@alternateType(
  OpenAI.RealtimeConversationItemFunctionCall.status,
  OpenAIRealtimeFunctionCallStatus,
  "java"
);
@@alternateType(
  OpenAI.RealtimeConversationItemFunctionCallOutput.status,
  OpenAIRealtimeFunctionCallOutputStatus,
  "java"
);
@@alternateType(
  OpenAI.RealtimeConversationItemMessageAssistantContent,
  {
    identity: "com.openai.models.realtime.RealtimeConversationItemAssistantMessage.Content",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeConversationItemMessageAssistant.status,
  OpenAIRealtimeAssistantMessageStatus,
  "java"
);
@@alternateType(
  OpenAI.RealtimeConversationItemMessageSystemContent,
  {
    identity: "com.openai.models.realtime.RealtimeConversationItemSystemMessage.Content",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeConversationItemMessageSystem.status,
  OpenAIRealtimeSystemMessageStatus,
  "java"
);
@@alternateType(
  OpenAI.RealtimeConversationItemMessageSystemContent.type,
  OpenAIRealtimeSystemMessageContentType,
  "java"
);
@@alternateType(
  OpenAI.RealtimeConversationItemMessageUserContent,
  {
    identity: "com.openai.models.realtime.RealtimeConversationItemUserMessage.Content",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeConversationItemMessageUser.status,
  OpenAIRealtimeUserMessageStatus,
  "java"
);
@@alternateType(
  OpenAI.RealtimeServerEventErrorError,
  {
    identity: "com.openai.models.realtime.RealtimeError",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeServerEventConversationCreatedConversation,
  {
    identity: "com.openai.models.realtime.ConversationCreatedEvent.Conversation",
  },
  "java"
);
@alternateType(
  {
    identity: "com.openai.models.realtime.ConversationCreatedEvent.Conversation.Object",
  },
  "java"
)
model OpenAIRealtimeConversationObject {}
@@alternateType(
  OpenAI.RealtimeServerEventConversationCreatedConversation.object,
  OpenAIRealtimeConversationObject,
  "java"
);
@@alternateType(
  OpenAI.RealtimeServerEventConversationItemInputAudioTranscriptionFailedError,
  {
    identity: "com.openai.models.realtime.ConversationItemInputAudioTranscriptionFailedEvent.Error",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeServerEventRateLimitsUpdatedRateLimits,
  {
    identity: "com.openai.models.realtime.RateLimitsUpdatedEvent.RateLimit",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeServerEventResponseContentPartAddedPart,
  {
    identity: "com.openai.models.realtime.ResponseContentPartAddedEvent.Part",
  },
  "java"
);
@alternateType(
  {
    identity: "com.openai.models.realtime.ResponseContentPartDoneEvent.Part.Type",
  },
  "java"
)
model OpenAIRealtimeContentPartDoneType {}
@@alternateType(
  OpenAI.RealtimeServerEventResponseContentPartDonePart.type,
  OpenAIRealtimeContentPartDoneType,
  "java"
);
@@alternateType(
  OpenAI.RealtimeSessionCreateRequestGAAudioInputNoiseReduction,
  {
    identity: "com.openai.models.realtime.RealtimeAudioConfigInput.NoiseReduction",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeTranscriptionSessionCreateRequestGAAudioInputNoiseReduction,
  {
    identity: "com.openai.models.realtime.RealtimeTranscriptionSessionAudioInput.NoiseReduction",
  },
  "java"
);
@@alternateType(
  OpenAI.TokenLimits,
  {
    identity: "com.openai.models.realtime.RealtimeTruncationRetentionRatio.TokenLimits",
  },
  "java"
);
@@alternateType(
  OpenAI.ToolChoiceOptions,
  {
    identity: "com.openai.models.responses.ToolChoiceOptions",
  },
  "java"
);
@alternateType(
  {
    identity: "com.openai.models.realtime.AudioTranscription.Delay",
  },
  "java"
)
model OpenAIAudioTranscriptionDelay {}
@alternateType(
  {
    identity: "com.openai.models.realtime.RealtimeResponseCreateParams.Conversation",
  },
  "java"
)
model OpenAIRealtimeResponseConversation {}
@alternateType(
  {
    identity: "com.openai.models.realtime.RealtimeAudioInputTurnDetection.SemanticVad.Eagerness",
  },
  "java"
)
model OpenAISemanticVadEagerness {}
@@alternateType(
  OpenAI.AudioTranscription.delay,
  OpenAIAudioTranscriptionDelay,
  "java"
);
@@alternateType(
  OpenAI.RealtimeResponseCreateParams.conversation,
  OpenAIRealtimeResponseConversation,
  "java"
);
@@alternateType(
  OpenAI.RealtimeTurnDetectionSemanticVad.eagerness,
  OpenAISemanticVadEagerness,
  "java"
);
@alternateType(
  {
    identity: "com.openai.models.realtime.RealtimeResponse.OutputModality",
  },
  "java"
)
model OpenAIRealtimeResponseOutputModality {}
@alternateType(
  {
    identity: "com.openai.models.realtime.RealtimeResponse.Status",
  },
  "java"
)
model OpenAIRealtimeResponseStatus {}
@@alternateType(
  OpenAI.RealtimeResponse.output_modalities,
  OpenAIRealtimeResponseOutputModality[],
  "java"
);
@@alternateType(
  OpenAI.RealtimeResponse.status,
  OpenAIRealtimeResponseStatus,
  "java"
);

// Do not map ToolChoiceFunction or ToolChoiceMCP individually to their openai-java equivalents: external identity
// types break their discriminator hierarchy. The property changes above remove all current uses instead.
@@alternateType(
  OpenAI.ConversationResource,
  {
    identity: "com.openai.models.conversations.Conversation",
  },
  "java"
);
@@alternateType(OpenAI.OutputItem, unknown, "java");
@@alternateType(OpenAI.InputItem, unknown, "java");

// Erase strongly-typed payloads on the namespace / tool_search Tool variants.
@@alternateType(OpenAI.NamespaceToolParam.tools, unknown, "java");
@@alternateType(OpenAI.ToolSearchToolParam.parameters, unknown, "java");

// `RealtimeFunctionTool.parameters` is documented as "Parameters of the function in JSON Schema" but is typed as
// `model RealtimeFunctionToolParameters {}` - an empty model with no properties and no additional properties.
// Java therefore generates a class whose `toJson` always writes `{}` and whose `fromJson` calls `skipChildren()`,
// silently discarding the caller's schema on the wire in both directions. The equivalent non-realtime
// `FunctionTool.parameters` is declared `Record<unknown> | null` upstream, confirming the payload is arbitrary JSON.
// Project it as `unknown` (BinaryData) for Java so the schema round-trips.
@@alternateType(OpenAI.RealtimeFunctionTool.parameters, unknown, "java");
@@alternateType(OpenAI.ApproximateLocation.timezone, TimeZoneType, "java");
@@alternateType(
  OpenAI.WebSearchApproximateLocation.timezone,
  TimeZoneType,
  "java"
);
@@alternateType(
  OpenAI.RealtimeResponseInputMessageDeveloper.status,
  OpenAI.RealtimeResponseInputMessageSystem.status,
  "java"
);
@@alternateType(
  OpenAI.RealtimeResponseInputMessageUser.status,
  OpenAI.RealtimeResponseInputMessageSystem.status,
  "java"
);
@@alternateType(
  OpenAI.RealtimeResponseInputMessageAssistant.status,
  OpenAI.RealtimeResponseInputMessageSystem.status,
  "java"
);
@@alternateType(
  OpenAI.RealtimeResponseInputFunctionCall.status,
  OpenAI.RealtimeResponseInputMessageSystem.status,
  "java"
);
@@alternateType(
  OpenAI.RealtimeResponseInputFunctionCallOutput.status,
  OpenAI.RealtimeResponseInputMessageSystem.status,
  "java"
);
@alternateType(
  {
    identity: "com.openai.models.realtime.RealtimeConversationItemUserMessage.Content.Detail",
  },
  "java"
)
model OpenAIRealtimeInputImageDetail {}
@@alternateType(
  OpenAI.RealtimeResponseInputImage.detail,
  OpenAIRealtimeInputImageDetail,
  "java"
);
@@alternateType(
  OpenAI.RealtimeConversationItemMessageSystem.object,
  RealtimeConversationItemObject,
  "java"
);
@@alternateType(
  OpenAI.RealtimeConversationItemMessageUser.object,
  RealtimeConversationItemObject,
  "java"
);
@@alternateType(
  OpenAI.RealtimeConversationItemMessageAssistant.object,
  RealtimeConversationItemObject,
  "java"
);
@@alternateType(
  OpenAI.RealtimeConversationItemFunctionCall.object,
  RealtimeConversationItemObject,
  "java"
);
@@alternateType(
  OpenAI.RealtimeConversationItemFunctionCallOutput.object,
  RealtimeConversationItemObject,
  "java"
);

// Flatten the Foundry session response's single-member union for Java.
@@alternateType(
  OpenAI.RealtimeServerEventSessionCreated.session,
  VoiceAgentSessionResponseConfig,
  "java"
);
@@alternateType(
  OpenAI.RealtimeServerEventSessionUpdated.session,
  VoiceAgentSessionResponseConfig,
  "java"
);
@@alternateType(
  OpenAI.CreateTranscriptionResponseJsonUsage,
  {
    identity: "com.openai.models.realtime.ConversationItemInputAudioTranscriptionCompletedEvent.Usage",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeServerEventConversationItemInputAudioTranscriptionCompleted.usage,
  OpenAI.CreateTranscriptionResponseJsonUsage,
  "java"
);

@@alternateType(
  OpenAI.TranscriptionLanguage,
  {
    identity: "com.openai.models.audio.transcriptions.TranscriptionLanguage",
  },
  "java"
);

// Preserve the OpenAI Tool list in Java; its simple name collides with the SDK Tool root.
@@alternateType(OpenAI.MCPListToolsTool, unknown, "java");

// Reuse complete OpenAI hierarchies at their model-property boundaries.
@@alternateType(
  OpenAI.RealtimeSessionCreateRequestUnion,
  {
    identity: "com.openai.models.realtime.SessionUpdateEvent.Session",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeAudioFormats,
  {
    identity: "com.openai.models.realtime.RealtimeAudioFormats",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeTurnDetection,
  {
    identity: "com.openai.models.realtime.RealtimeAudioInputTurnDetection",
  },
  "java"
);
@@alternateType(
  OpenAI.RealtimeMCPError,
  {
    identity: "com.openai.models.realtime.RealtimeMcpToolCall.Error",
  },
  "java"
);

// --------------------------------------------------------------------------------
// Expandable enums and unions
// --------------------------------------------------------------------------------

// ComputerEnvironment
union ComputerEnvironmentExpandable {
  string,
  windows: "windows",
  mac: "mac",
  linux: "linux",
  ubuntu: "ubuntu",
  browser: "browser",
}
@@clientName(ComputerEnvironmentExpandable, "ComputerEnvironment", "java");
@@alternateType(
  OpenAI.ComputerEnvironment,
  ComputerEnvironmentExpandable,
  "java"
);

// ContainerMemoryLimit
union ContainerMemoryLimitExpandable {
  string,
  memory_1g: "1g",
  memory_4g: "4g",
  memory_16g: "16g",
  memory_64g: "64g",
}
@@clientName(ContainerMemoryLimitExpandable, "ContainerMemoryLimit", "java");
@@clientName(ContainerMemoryLimitExpandable.memory_1g, "MEMORY_1GB", "java");
@@clientName(ContainerMemoryLimitExpandable.memory_4g, "MEMORY_4GB", "java");
@@clientName(ContainerMemoryLimitExpandable.memory_16g, "MEMORY_16GB", "java");
@@clientName(ContainerMemoryLimitExpandable.memory_64g, "MEMORY_64GB", "java");
@@alternateType(
  OpenAI.ContainerMemoryLimit,
  ContainerMemoryLimitExpandable,
  "java"
);

// GrammarSyntax (TSP name: GrammarSyntax1)
union GrammarSyntaxExpandable {
  string,
  lark: "lark",
  regex: "regex",
}
@@clientName(GrammarSyntaxExpandable, "GrammarSyntax", "java");
@@alternateType(OpenAI.GrammarSyntax1, GrammarSyntaxExpandable, "java");

// ImageGenActionEnum
union ImageGenActionEnumExpandable {
  string,
  generate: "generate",
  edit: "edit",
  auto: "auto",
}
@@clientName(ImageGenActionEnumExpandable, "ImageGenActionEnum", "java");
@@alternateType(
  OpenAI.ImageGenActionEnum,
  ImageGenActionEnumExpandable,
  "java"
);

// ImageGenToolBackground (inline union on ImageGenTool.background)
union ImageGenToolBackgroundExpandable {
  string,
  transparent: "transparent",
  opaque: "opaque",
  auto: "auto",
}
@@clientName(
  ImageGenToolBackgroundExpandable,
  "ImageGenToolBackground",
  "java"
);
@@alternateType(
  OpenAI.ImageGenTool.background,
  ImageGenToolBackgroundExpandable,
  "java"
);

// ImageGenToolModeration (inline union on ImageGenTool.moderation)
union ImageGenToolModerationExpandable {
  string,
  auto: "auto",
  low: "low",
}
@@clientName(
  ImageGenToolModerationExpandable,
  "ImageGenToolModeration",
  "java"
);
@@alternateType(
  OpenAI.ImageGenTool.moderation,
  ImageGenToolModerationExpandable,
  "java"
);

// ImageGenToolOutputFormat (inline union on ImageGenTool.output_format)
union ImageGenToolOutputFormatExpandable {
  string,
  png: "png",
  webp: "webp",
  jpeg: "jpeg",
}
@@clientName(
  ImageGenToolOutputFormatExpandable,
  "ImageGenToolOutputFormat",
  "java"
);
@@alternateType(
  OpenAI.ImageGenTool.output_format,
  ImageGenToolOutputFormatExpandable,
  "java"
);

// ImageGenToolQuality (inline union on ImageGenTool.quality)
union ImageGenToolQualityExpandable {
  string,
  low: "low",
  medium: "medium",
  high: "high",
  auto: "auto",
}
@@clientName(ImageGenToolQualityExpandable, "ImageGenToolQuality", "java");
@@alternateType(
  OpenAI.ImageGenTool.quality,
  ImageGenToolQualityExpandable,
  "java"
);

// ImageGenToolSize (inline union on ImageGenTool.size)
union ImageGenToolSizeExpandable {
  string,
  size_1024x1024: "1024x1024",
  size_1024x1536: "1024x1536",
  size_1536x1024: "1536x1024",
  auto: "auto",
}
@@clientName(ImageGenToolSizeExpandable, "ImageGenToolSize", "java");
@@clientName(
  ImageGenToolSizeExpandable.size_1024x1024,
  "RESOLUTION_1024_X_1024",
  "java"
);
@@clientName(
  ImageGenToolSizeExpandable.size_1024x1536,
  "RESOLUTION_1024_X_1536",
  "java"
);
@@clientName(
  ImageGenToolSizeExpandable.size_1536x1024,
  "RESOLUTION_1536_X_1024",
  "java"
);
@@alternateType(OpenAI.ImageGenTool.size, ImageGenToolSizeExpandable, "java");

@alternateType(
  {
    identity: "com.openai.models.responses.Tool.ImageGeneration.Complexity",
  },
  "java"
)
model ImageGenToolComplexityExternal {}
@@alternateType(
  OpenAI.ImageGenTool.complexity,
  ImageGenToolComplexityExternal,
  "java"
);

// InputFidelity
union InputFidelityExpandable {
  string,
  high: "high",
  low: "low",
}
@@clientName(InputFidelityExpandable, "InputFidelity", "java");
@@alternateType(OpenAI.InputFidelity, InputFidelityExpandable, "java");

// McpToolConnectorId (inline union on MCPTool.connector_id)
union McpToolConnectorIdExpandable {
  string,
  connector_dropbox: "connector_dropbox",
  connector_gmail: "connector_gmail",
  connector_googlecalendar: "connector_googlecalendar",
  connector_googledrive: "connector_googledrive",
  connector_microsoftteams: "connector_microsoftteams",
  connector_outlookcalendar: "connector_outlookcalendar",
  connector_outlookemail: "connector_outlookemail",
  connector_sharepoint: "connector_sharepoint",
}
@@clientName(McpToolConnectorIdExpandable, "McpToolConnectorId", "java");
@@alternateType(
  OpenAI.MCPTool.connector_id,
  McpToolConnectorIdExpandable,
  "java"
);

// RankerVersionType
union RankerVersionTypeExpandable {
  string,
  auto: "auto",
  default_2024_11_15: "default-2024-11-15",
}
@@clientName(RankerVersionTypeExpandable, "RankerVersionType", "java");
@@clientName(
  RankerVersionTypeExpandable.default_2024_11_15,
  "DEFAULT_2024_11_15",
  "java"
);
@@alternateType(OpenAI.RankerVersionType, RankerVersionTypeExpandable, "java");

// SearchContextSize
union SearchContextSizeExpandable {
  string,
  low: "low",
  medium: "medium",
  high: "high",
}
@@clientName(SearchContextSizeExpandable, "SearchContextSize", "java");
@@alternateType(OpenAI.SearchContextSize, SearchContextSizeExpandable, "java");

// WebSearchToolSearchContextSize (inline union on WebSearchTool.search_context_size)
union WebSearchToolSearchContextSizeExpandable {
  string,
  low: "low",
  medium: "medium",
  high: "high",
}
@@clientName(
  WebSearchToolSearchContextSizeExpandable,
  "WebSearchToolSearchContextSize",
  "java"
);
@@alternateType(
  OpenAI.WebSearchTool.search_context_size,
  WebSearchToolSearchContextSizeExpandable,
  "java"
);

// --------------------------------------------------------------------------------
// Other customizations
// --------------------------------------------------------------------------------

// Attach the required voice-agent preview metadata to DatasetReference.
@@TypeSpec.OpenAPI.extension(
  DatasetReference,
  "x-ms-foundry-meta",
  VoiceAgentRequiredPreview
);
