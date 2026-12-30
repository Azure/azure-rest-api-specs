import "@typespec/http";
import "@typespec/openapi";
import "@azure-tools/typespec-azure-core";
import "../agents/models.tsp";
import "./agents.tsp";
import "./handoff.tsp";
import "./openai-preview-models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Azure.Core.Experimental;
using Azure.Core;
using Azure.ClientGenerator.Core;

namespace Azure.AI.ProjectsInternal {
  using Azure.AI.Projects;

  @doc("Customer-controlled configuration shared by direct and campaign-created call jobs.")
  @example(#{
    connection_name: "telephony-twilio",
    source: #{ type: "phone_number", value: "+14255550100" },
    destination: #{ type: "phone_number", value: "+14255550123" },
  })
  @example(#{
    connection_name: "telephony-acs",
    source: #{ type: "teams", value: "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa" },
    destination: #{ type: "phone_number", value: "+14255550123" },
  })
  model TelephonyCallJobConfiguration {
    @doc("The phone destination to call.")
    destination: TelephonyAddress;

    @doc("Same-project Twilio, ACS/Teams Phone extensibility or SipOutbound connection; no inbound binding needed. SIP requires CustomKeys and a DNS target, revalidated before dialing, not a connectivity guarantee.")
    @minLength(1)
    @maxLength(256)
    connection_name: string;

    @doc("Caller identity: phone_number for Twilio/SIP, or a teams resource-account GUID for ACS/Teams Phone extensibility. No sip source URI.")
    source: TelephonyAddress;

    @doc("An optional customer-declared purpose for placing the call.")
    @minLength(1)
    purpose?: string;

    @doc("Agent/greeting inputs, including nested JSON and null. Agent schemas, required fields and defaults apply.")
    structured_inputs?: Record<unknown>;

    @doc("The optional execution window.")
    schedule?: TelephonyCallJobSchedule;
  }
}

namespace Azure.AI.Projects {
  // ============================================================================
  // Persisted voice conversation resources.
  //
  // These models describe the durable, read-only projection of a voice agent's
  // conversation using conversation, response, item, and usage resources. Raw
  // audio bytes are streamed through the dedicated item and recording routes.
  // ============================================================================

  @doc("""
    The lifecycle status of a persisted voice conversation:
    - `in_progress`: the live session is active, or post-session persistence finalization is pending.
    - `completed`: finalization succeeded after normal or client close, `end_conversation`, a max-duration `1001`
      close, or a client or network disconnect that the service can still finalize.
    - `failed`: a terminal service, bridge, storage, or unrecoverable transport failure prevented finalization.
    """)
  union VoiceConversationStatus {
    string,

    @doc("The live session is active, or post-session persistence finalization is still pending.")
    in_progress: "in_progress",

    @doc("Persistence finalization succeeded. This includes normal or client-initiated close, the `end_conversation` system tool, a max-duration `1001` close, and client or network disconnects that the service can still finalize.")
    completed: "completed",

    @doc("A terminal service, bridge, storage, or unrecoverable transport failure prevented persistence finalization.")
    failed: "failed",
  }

  @doc("""
    A persisted voice conversation. The Foundry envelope that owns a voice agent's stored
    transcript, responses, per-turn metrics, and audio. It is the parent, retention, and delete boundary:
    deleting it cascades to its responses, items, metrics, and audio. When finalization fails, any partial persisted
    responses, items, and item audio remain readable.
    """)
  model VoiceConversation {
    @doc("The unique id of the conversation.")
    id: string;

    @doc("The object type. Always `voice.conversation`.")
    object: "voice.conversation";

    @doc("The lifecycle status of the conversation.")
    status: VoiceConversationStatus;

    @doc("The Unix timestamp (in seconds) for when the conversation was created.")
    created_at: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when session and persistence finalization reached the terminal `completed` or `failed` status. Absent while `status` is `in_progress`.")
    completed_at?: FoundryTimestamp;

    @doc("A set of key-value pairs attached to the conversation.")
    metadata?: Record<string>;

    @doc("Final aggregate token usage across all responses in this conversation. Absent while `status` is `in_progress` and populated after successful `completed` finalization; it may be absent when `status` is `failed`, and values are not guaranteed to be reported incrementally.")
    usage?: OpenAI.RealtimeResponseUsage;

    @doc("The terminal error that prevented persistence finalization. Present only when `status` is `failed`.")
    last_error?: ApiError;
  }

  // ---------------------------------------------------------------------------
  // Shared voice response audio
  // ---------------------------------------------------------------------------
  //
  // Live WebSocket responses include provider and locale extensions alongside the
  // OpenAI-compatible voice and format fields.

  @doc("The flat response audio-output projection, with optional `voice`, `voice_type`, `voice_locale`, and `format` fields.")
  model VoiceResponseAudioOutput {
    @doc("The voice name used for the response's audio output.")
    voice?: string;

    @doc("The extensible provider/type of the voice used for the response's audio output.")
    voice_type?: VoiceType;

    @doc("The BCP-47 locale of the voice used for the response's audio output.")
    voice_locale?: string;

    @doc("The audio format used for the response's audio output.")
    format?: OpenAI.RealtimeAudioFormats;
  }

  @doc("Audio configuration for a response. Follows the OpenAI Realtime GA `audio` object shape.")
  model VoiceResponseAudio {
    @doc("The audio output configuration used for the response.")
    output?: VoiceResponseAudioOutput;
  }

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Keeping for backward compatibility."
  @doc("""
    A persisted voice response representing one model inference turn within a conversation. In list results the
    `output` projection may be omitted; retrieve the
    full response (`GET .../responses/{response_id}`) or the paged response-items route
    (`GET .../responses/{response_id}/items`) for its output items. `created_at`/`completed_at` are Foundry
    durable ordering extensions.
    """)
  model VoiceResponse {
    ...OmitProperties<OpenAI.RealtimeResponse, "audio">;

    @doc("The audio configuration used for the response, including the voice and audio format used for output.")
    audio?: VoiceResponseAudio;

    @doc("The sampling temperature used for the response.")
    temperature?: float32;

    @doc("The Unix timestamp (in seconds) for when the response was created.")
    created_at?: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when the response completed.")
    completed_at?: FoundryTimestamp;
  }

  // ---------------------------------------------------------------------------
  // Live delegation results and persisted conversation items
  // ---------------------------------------------------------------------------

  @doc("Persisted guidance accepted by Live. The service populates commentary, thinking, or both. Agent delegation section markers are removed before storage.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model VoiceAgentLiveDelegationResultItem {
    @doc("Guidance for Live to communicate to the user.")
    commentary?: string;

    @doc("Background context, not private reasoning or a request to speak.")
    thinking?: string;
  }

  @doc("Delegation owner. Foundry agent targets use native client delegation upstream.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  union VoiceAgentLiveDelegationTarget {
    string,
    responses: "responses",
    client: "client",
    foundry_managed_agent: "foundry_managed_agent",
  }

  @doc("Persisted delegation outcome, not speech or playback status.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  union VoiceAgentLiveDelegationStatus {
    string,
    in_progress: "in_progress",
    completed: "completed",
    failed: "failed",
    incomplete: "incomplete",
    cancelled: "cancelled",
  }

  @doc("A Live session persisted when effective store is true. Uses voice-conversation lifecycle and retention; items are retrieved separately.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model VoiceAgentLiveConversation {
    ...OmitProperties<VoiceConversation, "usage">;

    @doc("Cumulative Live audio usage, excluding delegated-model tokens. May be absent after abnormal close.")
    usage?: OpenAI.LiveSessionUsage;
  }

  @doc("The kind of a persisted Live conversation item.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  union VoiceAgentLiveConversationItemType {
    string,
    input: "input",
    output: "output",
    delegation: "delegation",
  }

  @doc("A stored speech segment or delegation. Speech segments are not native turns or proof of playback; delegation results are separate from spoken transcripts.")
  @discriminator("type")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model VoiceAgentLiveConversationItem {
    @doc("The persisted item kind.")
    type: VoiceAgentLiveConversationItemType;

    @doc("Item ID used for retrieval. Foundry assigns speech IDs; delegation IDs retain their native value.")
    id: string;
  }

  @doc("A stored user speech segment.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model VoiceAgentLiveInputConversationItem
    extends VoiceAgentLiveConversationItem {
    type: VoiceAgentLiveConversationItemType.input;

    @doc("Captured user transcription, when available.")
    transcription?: string;

    @doc("Captured audio metadata; audio.item_id matches this item's id.")
    audio?: VoiceAudioItem;
  }

  @doc("A stored assistant speech segment.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model VoiceAgentLiveOutputConversationItem
    extends VoiceAgentLiveConversationItem {
    type: VoiceAgentLiveConversationItemType.output;

    @doc("Captured assistant transcription, not backend output or commentary guidance.")
    transcription?: string;

    @doc("Captured audio metadata; audio.item_id matches this item's id.")
    audio?: VoiceAudioItem;
  }

  @doc("A stored delegation using native fields with Foundry-specific targets. Its id is the native delegation ID.")
  @discriminator("target")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model VoiceAgentLiveDelegationConversationItem
    extends VoiceAgentLiveConversationItem {
    ...OmitProperties<OpenAI.LiveDelegationItem, "id" | "type" | "target">;
    type: VoiceAgentLiveConversationItemType.delegation;

    @doc("The configured delegation owner.")
    target: VoiceAgentLiveDelegationTarget;

    @doc("Observed delegation creation time, in Unix seconds.")
    created_at: FoundryTimestamp;
  }

  @doc("Results supplied by the application for client delegation.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model VoiceAgentLiveClientDelegationConversationItem
    extends VoiceAgentLiveDelegationConversationItem {
    target: VoiceAgentLiveDelegationTarget.client;

    @doc("Guidance for Live to communicate to the user, when accepted.")
    commentary?: string;

    @doc("Accepted background context, not private reasoning or a request to speak.")
    thinking?: string;
  }

  @doc("Stored Responses delegation output, separate from Live speech.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model VoiceAgentLiveResponsesDelegationConversationItem
    extends VoiceAgentLiveDelegationConversationItem {
    target: VoiceAgentLiveDelegationTarget.responses;

    @doc("Final backend text, omitted when unavailable; excludes raw tool output.")
    output?: string;
  }

  @doc("Stored prompt-agent delegation state and accepted results.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model VoiceAgentLiveFoundryManagedAgentDelegationItem
    extends VoiceAgentLiveDelegationConversationItem {
    target: VoiceAgentLiveDelegationTarget.foundry_managed_agent;

    @doc("Target agent name in the same project.")
    agent_name: string;

    @doc("Target version pinned at connection start.")
    agent_version: string;

    @doc("Native delegation offset from session start, in milliseconds.")
    offset_ms: FoundryDurationMilliseconds;

    @doc("Backend conversation ID, distinct from the voice conversation and Live session IDs.")
    backend_conversation_id?: string;

    @doc("Accepted guidance in order; empty until a result is accepted. Entries have no individual IDs, are noncumulative, and are independent of backend output_index. Partial results survive failure or cancellation.")
    output: VoiceAgentLiveDelegationResultItem[];

    @doc("Task context sent to the target agent, not the full request body.")
    delegation_context?: string;

    @doc("The persisted delegation outcome.")
    status: VoiceAgentLiveDelegationStatus;
  }

  // ---------------------------------------------------------------------------
  // Conversation items — OpenAI Realtime hierarchy with Foundry persistence data
  // ---------------------------------------------------------------------------

  alias VoiceConversationItemPersistence = {
    @doc("The Unix timestamp (in seconds) for when the item was persisted.")
    @visibility(Lifecycle.Read)
    created_at?: FoundryTimestamp;

    @doc("The id of the response that produced this item, when applicable.")
    @visibility(Lifecycle.Read)
    response_id?: string;
  };

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Customizing OpenAI type."
  @@copyProperties(
    OpenAI.RealtimeConversationItemMessageSystem,
    {
      ...VoiceConversationItemPersistence,
    }
  );

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Customizing OpenAI type."
  @@copyProperties(
    OpenAI.RealtimeConversationItemMessageUser,
    {
      ...VoiceConversationItemPersistence,
    }
  );

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Customizing OpenAI type."
  @@copyProperties(
    OpenAI.RealtimeConversationItemMessageAssistant,
    {
      ...VoiceConversationItemPersistence,
    }
  );

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Customizing OpenAI type."
  @@copyProperties(
    OpenAI.RealtimeConversationItemFunctionCall,
    {
      ...VoiceConversationItemPersistence,
    }
  );

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Customizing OpenAI type."
  @@copyProperties(
    OpenAI.RealtimeConversationItemFunctionCallOutput,
    {
      ...VoiceConversationItemPersistence,

      @doc("The name of the function that was called. A Foundry extension: OpenAI's function_call_output does not carry the function name, only `call_id`.")
      name?: string,
    }
  );

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Customizing OpenAI type."
  @@copyProperties(
    OpenAI.RealtimeMCPListTools,
    {
      ...VoiceConversationItemPersistence,
    }
  );

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Customizing OpenAI type."
  @@copyProperties(
    OpenAI.RealtimeMCPToolCall,
    {
      ...VoiceConversationItemPersistence,
    }
  );

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Customizing OpenAI type."
  @@copyProperties(
    OpenAI.RealtimeMCPApprovalRequest,
    {
      ...VoiceConversationItemPersistence,
    }
  );

  #suppress "@azure-tools/typespec-azure-core/experimental-feature" "Customizing OpenAI type."
  @@copyProperties(
    OpenAI.RealtimeMCPApprovalResponse,
    {
      ...VoiceConversationItemPersistence,
    }
  );

  // ---------------------------------------------------------------------------
  // Audio streaming
  // ---------------------------------------------------------------------------

  @doc("A voice-audio participant role. Additional values may be added over time.")
  union VoiceAudioRole {
    string,

    @doc("Audio produced by the user.")
    user: "user",

    @doc("Audio produced by the agent.")
    agent: "agent",
  }

  @doc("An audio container format. Additional values may be added over time.")
  union VoiceAudioContainerFormat {
    string,

    @doc("Waveform Audio File Format.")
    wav: "wav",
  }

  @doc("An audio codec. Additional values may be added over time.")
  union VoiceAudioCodec {
    string,

    @doc("16-bit pulse-code modulation.")
    pcm16: "pcm16",

    @doc("G.711 mu-law.")
    pcmu: "pcmu",

    @doc("G.711 A-law.")
    pcma: "pcma",
  }

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Keeping for backward compatibility."
  @doc("""
    Metadata for a single conversation item's audio segment. For bring-your-own-storage (BYOS), the response includes
    `blob_uri`, a direct customer-storage URI without a SAS token, that the customer accesses with their own
    credentials. For Foundry-managed storage, `blob_uri` is absent and the bytes are streamed through the item's
    `/audio/content` route.
    """)
  model VoiceAudioItem {
    @doc("The id of the conversation the item belongs to.")
    conversation_id: string;

    @doc("The id of the item this audio belongs to.")
    item_id: string;

    @doc("The role the audio belongs to.")
    role?: VoiceAudioRole;

    @doc("The container format of the audio.")
    format?: VoiceAudioContainerFormat;

    @doc("The audio codec.")
    codec?: VoiceAudioCodec;

    @doc("The sample rate in Hz.")
    sample_rate?: int32;

    @doc("The number of audio channels.")
    channels?: int32;

    @doc("The offset from the session start at which this segment begins.")
    start_offset_ms?: FoundryDurationMilliseconds;

    @doc("The duration of the audio segment.")
    duration_ms?: FoundryDurationMilliseconds;

    @doc("For bring-your-own-storage (BYOS) recordings only: the URI of the recording in the customer's own storage, without a SAS token. The customer downloads it using their own storage credentials. Absent for Foundry-managed storage, where the bytes are streamed via the item's `/audio/content` route instead.")
    blob_uri?: url;
  }

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Keeping for backward compatibility."
  @doc("A streamed WAV (`audio/wav`) audio response. The bytes are streamed through the service; no SAS URL is returned.")
  model VoiceAudioStream {
    @doc("The content type of the streamed audio.")
    @header("Content-Type")
    contentType: "audio/wav";

    @doc("The WAV audio bytes.")
    @body
    content: bytes;
  }

  @doc("The role assigned to each channel of a merged stereo voice recording.")
  model VoiceRecordingChannelLayout {
    @doc("The role carried on the left channel. Always `user`.")
    left: VoiceAudioRole.user;

    @doc("The role carried on the right channel. Always `agent`.")
    right: VoiceAudioRole.agent;
  }

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Keeping for backward compatibility."
  @doc("""
    Metadata for the merged, whole-call stereo recording of a voice conversation (user audio on the left channel,
    agent audio on the right). Built once from the per-turn segments after the session ends and durably cached.
    The common metadata (format, sample rate, channels, channel layout, duration) is returned for both
    Foundry-managed and bring-your-own-storage (BYOS) recordings. For BYOS the response also includes `blob_uri`,
    the URI of the recording in the customer's own storage (no SAS token), which the customer downloads using their
    own storage credentials. For Foundry-managed storage `blob_uri` is absent and the bytes are streamed via the
    `/audio/content` route instead.
    """)
  model VoiceRecording {
    @doc("The id of the conversation this recording belongs to.")
    conversation_id: string;

    @doc("The container format of the recording.")
    format: VoiceAudioContainerFormat;

    @doc("The sample rate of the recording in Hz, e.g. 24000.")
    sample_rate: int32;

    @doc("The number of audio channels. The merged recording is stereo (`2`).")
    channels: int32;

    @doc("The role assigned to each stereo channel.")
    channel_layout: VoiceRecordingChannelLayout;

    @doc("The total duration of the recording.")
    duration_ms: FoundryDurationMilliseconds;

    @doc("For bring-your-own-storage (BYOS) recordings only: the URI of the recording in the customer's own storage, without a SAS token. The customer downloads it using their own storage credentials. Absent for Foundry-managed storage, where the bytes are streamed via the `/audio/content` route instead.")
    blob_uri?: url;
  }

  // ---------------------------------------------------------------------------
  // Agent telephony bindings
  // ---------------------------------------------------------------------------

  @doc("A service-generated telephony binding identifier.")
  @minLength(1)
  @maxLength(128)
  scalar TelephonyBindingId extends string;

  @doc("Trimmed E.164 caller number or restricted `^\\+...$` pattern. Start with a nonzero digit/[1-9], then ASCII digits, single-digit classes/ranges and repeats (1-15); matches have 2-15 digits. Other syntax and reversed ranges/bounds are rejected.")
  @maxLength(256)
  @pattern("^(?:\\+[1-9][0-9]{1,14}|\\^\\\\\\+(?:[1-9]|\\[1-9\\])(?:(?:[0-9]|\\[[0-9](?:-[0-9])?\\])(?:\\{(?:[1-9]|1[0-5])(?:,(?:[1-9]|1[0-5]))?\\})?)+\\$)$")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  scalar SipAllowedCallingNumber extends string;

  @doc("A service-generated telephony call identifier.")
  @minLength(1)
  @maxLength(128)
  scalar TelephonyCallId extends string;

  @doc("The unique name of a telephony transfer target.")
  @minLength(1)
  @maxLength(64)
  @pattern("^[A-Za-z0-9][A-Za-z0-9_-]{0,63}(?![\\s\\S])")
  scalar TelephonyTransferTargetName extends string;

  @doc("A telephony provider supported by an agent binding. Known values are stable; additional values may be added over time.")
  @extension("x-ms-foundry-meta", VoiceAgentConditionalPreview)
  union TelephonyProvider {
    string,

    @doc("Microsoft Teams Phone extensibility.")
    teams_phone_extensibility: "teams_phone_extensibility",

    @doc("Twilio Programmable Voice.")
    twilio: "twilio",

    @doc("Session Initiation Protocol. SIP is in preview and requires the `VoiceAgents=V1Preview` opt-in.")
    sip: "sip",
  }

  @doc("A named destination to which the voice agent may transfer a call.")
  model TelephonyTransferTarget {
    @doc("The unique name exposed to the voice agent for this transfer target.")
    @key
    @visibility(Lifecycle.Create, Lifecycle.Read)
    name: TelephonyTransferTargetName;

    @doc("A description that helps the voice agent decide when to use this target.")
    @minLength(1)
    @maxLength(1024)
    description: string;

    @doc("The shared typed address to transfer to. The selected provider validates supported destination types.")
    destination: TelephonyAddress;
  }

  @doc("The request to update an existing telephony binding. Every property is optional and the binding's provider is immutable.")
  @clientName("UpdateTelephonyBindingContent", "csharp")
  model UpdateTelephonyBindingRequest {
    @doc("Replacement label: omit to preserve, null/blank to clear. Trimmed before length validation.")
    @maxLength(128)
    label?: string | null;

    @doc("Replacement same-project connection for Teams or SIP (SipInbound only); immutable for Twilio. Null/blank names are invalid.")
    @minLength(1)
    @maxLength(256)
    connection_name?: string;

    @doc("Teams/SIP display number, not SIP routing. Omit to preserve; null/empty/blank clears. Unsupported for Twilio.")
    @maxLength(64)
    phone_number?: string | null;

    @doc("SIP caller restrictions: omit to preserve, [] to clear; null is invalid. Network restrictions belong to the connection.")
    @maxItems(64)
    allowed_calling_numbers?: SipAllowedCallingNumber[];
  }

  @doc("A telephony binding owned by a voice agent.")
  @discriminator("provider")
  model TelephonyBinding {
    @doc("The service-generated binding identifier.")
    @visibility(Lifecycle.Read)
    id: TelephonyBindingId;

    @doc("The telephony provider.")
    provider: TelephonyProvider;

    @doc("The Foundry connection name for the telephony provider.")
    @minLength(1)
    @maxLength(256)
    connection_name: string;

    @doc("The optional display label for the binding.")
    @maxLength(128)
    label?: string;

    @doc("The service-generated incoming address: an HTTPS webhook for webhook-based providers or a SIP/SIPS ingress URI for SIP.")
    @visibility(Lifecycle.Read)
    incoming_call_url: url;
  }

  @doc("A Microsoft Teams Phone extensibility binding owned by a voice agent.")
  model TeamsPhoneExtensibilityTelephonyBinding extends TelephonyBinding {
    @doc("The Microsoft Teams Phone extensibility provider.")
    provider: TelephonyProvider.teams_phone_extensibility;

    @doc("The optional display phone number for the Teams resource account.")
    @maxLength(64)
    phone_number?: string;

    @doc("The Microsoft Teams resource-account object identifier as a GUID.")
    resource_account_object_id: Azure.Core.uuid;
  }

  @doc("A Twilio binding owned by a voice agent.")
  model TwilioTelephonyBinding extends TelephonyBinding {
    @doc("The Twilio provider.")
    provider: TelephonyProvider.twilio;

    @doc("The Twilio E.164 phone number.")
    @pattern("^\\+[1-9][0-9]{6,14}(?![\\s\\S])")
    phone_number: string;
  }

  @doc("Inbound binding using a same-project SipInbound connection for authentication/network restrictions. Creation does not prove regional runtime readiness.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model SipTelephonyBinding extends TelephonyBinding {
    @doc("The SIP provider.")
    provider: TelephonyProvider.sip;

    @doc("Optional display metadata, not a routing key or E.164-constrained destination.")
    @maxLength(64)
    phone_number?: string;

    @doc("Exact E.164 caller numbers or restricted anchored patterns, validated by the service. Omit or use [] for no restriction.")
    @maxItems(64)
    allowed_calling_numbers?: SipAllowedCallingNumber[];
  }

  @doc("A telephony binding returned in a list, including its entity tag.")
  @discriminator("provider")
  model TelephonyBindingListItem {
    @doc("The service-generated binding identifier.")
    id: TelephonyBindingId;

    @doc("The telephony provider.")
    provider: TelephonyProvider;

    @doc("The Foundry connection name for the telephony provider.")
    @minLength(1)
    @maxLength(256)
    connection_name: string;

    @doc("The optional display label for the binding.")
    @maxLength(128)
    label?: string;

    @doc("The service-generated HTTPS webhook or SIP/SIPS ingress URI to configure with the telephony provider.")
    incoming_call_url: url;

    @doc("The entity tag to send in the `If-Match` header when updating or deleting this binding.")
    @visibility(Lifecycle.Read)
    etag: Azure.Core.eTag;
  }

  @doc("A Microsoft Teams Phone extensibility binding returned in a list, including its entity tag.")
  model TeamsPhoneExtensibilityTelephonyBindingListItem
    extends TelephonyBindingListItem {
    @doc("The Microsoft Teams Phone extensibility provider.")
    provider: TelephonyProvider.teams_phone_extensibility;

    @doc("The optional display phone number for the Teams resource account.")
    @maxLength(64)
    phone_number?: string;

    @doc("The Microsoft Teams resource-account object identifier as a GUID.")
    resource_account_object_id: Azure.Core.uuid;
  }

  @doc("A Twilio binding returned in a list, including its entity tag.")
  model TwilioTelephonyBindingListItem extends TelephonyBindingListItem {
    @doc("The Twilio provider.")
    provider: TelephonyProvider.twilio;

    @doc("The Twilio E.164 phone number.")
    @pattern("^\\+[1-9][0-9]{6,14}(?![\\s\\S])")
    phone_number: string;
  }

  @doc("An inbound SIP binding returned in a list, including its current entity tag.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model SipTelephonyBindingListItem extends TelephonyBindingListItem {
    @doc("The SIP provider.")
    provider: TelephonyProvider.sip;

    @doc("Optional display phone metadata, not a routing key.")
    @maxLength(64)
    phone_number?: string;

    @doc("Current exact E.164 caller numbers or restricted fully anchored patterns.")
    @maxItems(64)
    allowed_calling_numbers?: SipAllowedCallingNumber[];
  }

  /** A telephony binding response with its entity tag. */
  alias TelephonyBindingResponse = {
    @doc("The telephony binding.")
    @bodyRoot
    body: TelephonyBinding;

    @doc("The entity tag to send in the `If-Match` header when updating or deleting the binding.")
    @header("ETag")
    etag: Azure.Core.eTag;
  };

  /** A newly created telephony binding response. */
  alias TelephonyBindingCreatedResponse = TypeSpec.Http.Response<201> &
    TelephonyBindingResponse;

  /** The optimistic-concurrency precondition for mutating a telephony resource. */
  alias TelephonyIfMatchHeader = {
    @doc("The entity tag returned by the latest read. The request fails if the resource changed since that read.")
    @header("If-Match")
    ifMatch: Azure.Core.eTag;
  };

  @doc("The lifecycle status of an inbound telephony call.")
  union TelephonyCallStatus {
    string,

    @doc("The call has started and has not reached a terminal state.")
    in_progress: "in_progress",

    @doc("The call ended successfully.")
    success: "success",

    @doc("The call ended because of a provider or management failure.")
    failed: "failed",
  }

  @doc("The provider-neutral phase reached by an inbound telephony call.")
  union TelephonyCallPhase {
    string,

    @doc("The provider webhook was received.")
    received: "received",

    @doc("The provider webhook was validated.")
    validated: "validated",

    @doc("The call was admitted to a configured agent binding.")
    admitted: "admitted",

    @doc("The provider was asked to answer the call.")
    answering: "answering",

    @doc("The provider reported that the call was answered.")
    answered: "answered",

    @doc("The provider media channel was connected.")
    media_connected: "media_connected",

    @doc("The voice-agent session was ready.")
    agent_session_ready: "agent_session_ready",

    @doc("Media was actively bridged between the caller and the voice agent.")
    bridging: "bridging",

    @doc("A mid-call management command was in progress.")
    managing: "managing",

    @doc("The call completed.")
    completed: "completed",

    @doc("The call was rejected before admission or answer.")
    rejected: "rejected",

    @doc("The call failed.")
    failed: "failed",
  }

  @doc("The source of a telephony lifecycle timestamp.")
  union TelephonyCallTimestampSource {
    string,

    @doc("The telephony provider supplied the timestamp.")
    provider: "provider",

    @doc("The Foundry telephony gateway observed the event.")
    gateway: "gateway",

    @doc("The service derived the timestamp from another observation.")
    derived: "derived",
  }

  @doc("The timestamp used as the basis for call duration.")
  union TelephonyCallDurationBasis {
    string,

    @doc("Duration starts when the provider reports the call as answered.")
    answered: "answered",

    @doc("Duration starts when the inbound webhook is received because no answered timestamp is available.")
    received: "received",
  }

  @doc("Detailed provider-neutral timing for an inbound telephony call.")
  model TelephonyCallTiming {
    @doc("The Unix timestamp (in seconds) for when the provider webhook was received.")
    received_at?: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when webhook validation completed.")
    validated_at?: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when the call was admitted to an agent binding.")
    admitted_at?: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when the service requested that the provider answer the call.")
    answer_requested_at?: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when the provider reported that the call was answered.")
    answered_at?: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when the provider media channel connected.")
    media_connected_at?: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when the voice-agent session became ready.")
    agent_session_ready_at?: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when caller audio was first observed.")
    first_caller_audio_at?: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when agent audio was first observed.")
    first_agent_audio_at?: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when the call reached a terminal state.")
    ended_at?: FoundryTimestamp;

    @doc("The timestamp used as the basis for duration.")
    duration_basis?: TelephonyCallDurationBasis;

    @doc("The primary source of the timing milestones. Individual lifecycle events identify their own timestamp source separately.")
    timestamp_source: TelephonyCallTimestampSource;
  }

  @doc("The mode used to expose a telephony call as a customer-facing Foundry trace.")
  union TelephonyCallTraceMode {
    string,

    @doc("The trace was created while the voice-agent conversation was live.")
    live: "live",

    @doc("The trace summarizes a validated, customer-owned call that ended before a live voice-agent conversation was created.")
    post_call: "post_call",
  }

  @doc("The availability status of a customer-facing telephony call trace.")
  union TelephonyCallTraceStatus {
    string,

    @doc("Trace creation has not completed.")
    pending: "pending",

    @doc("Trace creation is in progress.")
    emitting: "emitting",

    @doc("The trace is available.")
    available: "available",

    @doc("Tracing was disabled or no trace listener recorded the call.")
    not_recorded: "not_recorded",

    @doc("The call was not eligible for a customer-facing trace.")
    not_applicable: "not_applicable",

    @doc("Trace creation failed.")
    failed: "failed",
  }

  @doc("Correlation from a durable telephony call record to its customer-facing Foundry trace.")
  model TelephonyCallTrace {
    @doc("The trace availability status.")
    status: TelephonyCallTraceStatus;

    @doc("The W3C trace identifier, when a trace was recorded.")
    @pattern("^[0-9a-f]{32}$")
    trace_id?: string;

    @doc("The root span identifier, when a trace was recorded.")
    @pattern("^[0-9a-f]{16}$")
    root_span_id?: string;

    @doc("The voice-agent conversation identifier, when a conversation was created.")
    @maxLength(256)
    conversation_id?: string;

    @doc("Whether the trace was emitted live or after the call ended.")
    mode?: TelephonyCallTraceMode;
  }

  @doc("The outcome of one telephony lifecycle observation.")
  union TelephonyCallLifecycleEventOutcome {
    string,

    @doc("The event was observed without a success or failure result.")
    observed: "observed",

    @doc("The operation started.")
    started: "started",

    @doc("The operation succeeded.")
    succeeded: "succeeded",

    @doc("The operation failed.")
    failed: "failed",

    @doc("The operation or call was rejected.")
    rejected: "rejected",

    @doc("The operation was cancelled.")
    cancelled: "cancelled",
  }

  @doc("The component that supplied a telephony lifecycle observation.")
  union TelephonyCallLifecycleEventSource {
    string,

    @doc("The Foundry telephony gateway supplied the observation.")
    gateway: "gateway",

    @doc("Microsoft Teams Phone extensibility supplied the observation.")
    teams_phone_extensibility: "teams_phone_extensibility",

    @doc("Twilio supplied the observation.")
    twilio: "twilio",

    @doc("The voice-agent runtime supplied the observation.")
    voice_agent: "voice_agent",
  }

  @doc("A provider-neutral lifecycle event name. Known values are stable; additional values may be added over time.")
  @extension("x-ms-foundry-meta", VoiceAgentConditionalPreview)
  union TelephonyCallLifecycleEventName {
    string,

    @doc("The provider webhook was received.")
    webhook_received: "telephony.webhook.received",

    @doc("The provider webhook was validated.")
    webhook_validation: "telephony.webhook.validation",

    @doc("The service attempted to resolve the agent binding.")
    binding_resolve: "telephony.binding.resolve",

    @doc("The service requested or observed provider answer state.")
    provider_answer: "telephony.provider.answer",

    @doc("The provider media channel changed connection state.")
    media_connect: "telephony.media.connect",

    @doc("The voice-agent session changed connection state.")
    agent_session_connect: "telephony.agent_session.connect",

    @doc("The first caller audio was observed.")
    first_caller_audio: "telephony.media.first_caller_audio",

    @doc("The first agent audio was observed.")
    first_agent_audio: "telephony.media.first_agent_audio",

    @doc("A call transfer changed state.")
    call_transfer: "telephony.call.transfer",

    @doc("A call hang-up changed state.")
    call_hangup: "telephony.call.hangup",

    @doc("The call disconnected.")
    call_disconnect: "telephony.call.disconnect",

    @doc("One settled called-party turn from outbound answering-machine detection. In preview and requires `VoiceAgents=V1Preview`.")
    amd_prediction: "amd_prediction",

    @doc("An automated menu offered explicit keypad options on an outbound call. Option text requires access to the persisted conversation. In preview and requires `VoiceAgents=V1Preview`.")
    amd_menu_observed: "amd_menu_observed",

    @doc("One terminal outcome for outbound answering-machine detection. In preview and requires `VoiceAgents=V1Preview`.")
    amd_completed: "amd_completed",
  }

  @doc("Known service-generated reasons for a telephony lifecycle event. An event reason does not necessarily describe the final outcome of the call. Additional string codes may be returned.")
  union TelephonyCallLifecycleEventReason {
    string,

    @doc("The provider webhook payload was invalid.")
    invalid_webhook_payload: "invalid_webhook_payload",

    @doc("Validation of the provider webhook failed.")
    webhook_validation_failed: "webhook_validation_failed",

    @doc("No matching telephony binding was found.")
    binding_not_found: "binding_not_found",

    @doc("The telephony binding was suspended.")
    binding_suspended: "binding_suspended",

    @doc("The call was rejected by admission policy.")
    admission_rejected: "admission_rejected",

    @doc("The service could not complete the call admission check.")
    admission_check_failed: "admission_check_failed",

    @doc("The webhook route did not match the resolved voice agent.")
    route_agent_mismatch: "route_agent_mismatch",

    @doc("The telephony binding configuration was invalid.")
    invalid_binding_configuration: "invalid_binding_configuration",

    @doc("The service could not resolve the telephony provider credentials.")
    credential_resolution_failed: "credential_resolution_failed",

    @doc("The provider resource did not match the configured telephony resource.")
    provider_resource_mismatch: "provider_resource_mismatch",

    @doc("The service could not resolve the endpoint needed to handle the call.")
    endpoint_resolution_failed: "endpoint_resolution_failed",

    @doc("The service could not set up the incoming call.")
    ingress_setup_failed: "ingress_setup_failed",

    @doc("The call conflicted with an existing live call.")
    live_call_conflict: "live_call_conflict",

    @doc("The service could not persist the live call state.")
    live_call_persistence_failed: "live_call_persistence_failed",

    @doc("The attempt to answer the provider call failed.")
    answer_failed: "answer_failed",

    @doc("The provider reported that the call disconnected.")
    provider_disconnected: "provider_disconnected",

    @doc("The provider reported that the destination was busy.")
    provider_busy: "provider_busy",

    @doc("The provider reported that the call was not answered.")
    provider_no_answer: "provider_no_answer",

    @doc("The provider reported that the call was cancelled.")
    provider_cancelled: "provider_cancelled",

    @doc("The provider reported that the call failed.")
    provider_failed: "provider_failed",

    @doc("The provider reported a media-stream error.")
    provider_stream_error: "provider_stream_error",

    @doc("The provider reported that the media stream stopped.")
    provider_stream_stopped: "provider_stream_stopped",

    @doc("The call could not connect to the voice-agent session.")
    agent_session_connect_failed: "agent_session_connect_failed",

    @doc("The call's media stream ended.")
    media_stream_ended: "media_stream_ended",

    @doc("The telephony media bridge was cancelled.")
    bridge_cancelled: "bridge_cancelled",

    @doc("The telephony media bridge failed.")
    bridge_failed: "bridge_failed",

    @doc("A managed call hang-up command succeeded.")
    managed_hangup: "managed_hangup",

    @doc("A managed call-transfer command succeeded.")
    managed_transfer: "managed_transfer",

    @doc("A managed call hang-up command failed.")
    manage_hangup_failed: "manage_hangup_failed",

    @doc("A managed call-transfer command failed.")
    manage_transfer_failed: "manage_transfer_failed",
  }

  @doc("A bounded durable observation in the lifecycle of one telephony call.")
  model TelephonyCallLifecycleEvent {
    @doc("The service-assigned order of the event within the call record.")
    @key
    @visibility(Lifecycle.Read)
    @minValue(1)
    sequence: int64;

    @doc("The stable provider-neutral event name.")
    name: TelephonyCallLifecycleEventName;

    @doc("The component that supplied the observation.")
    source: TelephonyCallLifecycleEventSource;

    @doc("The outcome of the observed lifecycle operation.")
    outcome: TelephonyCallLifecycleEventOutcome;

    @doc("The Unix timestamp (in seconds) for when the service observed the event.")
    observed_at: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when the event occurred according to the provider.")
    occurred_at?: FoundryTimestamp;

    @doc("The source of the event timestamp.")
    timestamp_source: TelephonyCallTimestampSource;

    @doc("A stable service-generated reason associated with this lifecycle event, not necessarily the final outcome of the call. Additional string codes may be returned.")
    @maxLength(128)
    reason?: TelephonyCallLifecycleEventReason;

    @doc("The provider event identifier used for idempotency, when supplied.")
    @maxLength(256)
    provider_event_id?: string;

    @doc("The provider event sequence, when supplied.")
    @minValue(0)
    provider_sequence?: int64;

    @doc("The provider status code associated with the event.")
    @minValue(0)
    provider_status_code?: int32;

    @doc("The provider subcode associated with the event.")
    @minValue(0)
    provider_sub_code?: int32;

    @doc("Answering-party observation, present when the event belongs to outbound answering-machine detection. In preview and requires `VoiceAgents=V1Preview`.")
    @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
    amd?: TelephonyAmdEvent;
  }

  @doc("Answering-party classification emitted by outbound answering-machine detection. Additional string codes may be returned.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  union TelephonyAmdCategory {
    string,

    @doc("A live human answered the call.")
    human: "human",

    @doc("An automated call-screening prompt answered the call.")
    machine_screening: "machine-screening",

    @doc("An automated IVR menu answered the call.")
    machine_ivr: "machine-ivr",

    @doc("A voicemail greeting answered the call.")
    machine_vm: "machine-vm",

    @doc("The detector needs more audio before classifying.")
    wait: "wait",

    @doc("The detector could not classify the turn conclusively.")
    uncertain: "uncertain",

    @doc("The called party is unreachable or has an unavailable/unconfigured mailbox.")
    machine_unavailable: "machine-unavailable",
  }

  @doc("Current machine stage established during outbound answering-machine detection.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  union TelephonyAmdStage {
    string,

    @doc("Automated call screening.")
    machine_screening: "machine-screening",

    @doc("Automated IVR menu.")
    machine_ivr: "machine-ivr",

    @doc("Voicemail greeting.")
    machine_vm: "machine-vm",
  }

  @doc("Voicemail message playback outcome reported when outbound AMD completes.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  union TelephonyAmdVoicemailPlayout {
    string,

    @doc("No voicemail playback was attempted.")
    not_attempted: "not_attempted",

    @doc("Playback was attempted or requested but no message was played.")
    not_played: "not_played",

    @doc("A voicemail message was played.")
    played: "played",

    @doc("The playback outcome could not be confirmed.")
    `unknown`: "unknown",
  }

  @doc("Content-free observation of a settled called-party utterance.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model TelephonyAmdPrediction {
    @doc("Monotonic called-party turn number.")
    @minValue(1)
    turn_id: int64;

    @doc("Answering-party classification for this turn.")
    category: TelephonyAmdCategory;

    @doc("Current machine stage, if one has been established.")
    stage: TelephonyAmdStage | null;

    @doc("Why this prediction was emitted (for example `prediction`, `inference_timeout`, `inference_error`, or `reused`).")
    reason: string;

    @doc("Measured duration of the called-party audio in milliseconds, when available.")
    @minValue(0)
    speech_duration_ms: int64 | null;

    @doc("Time between evidence arrival and classification in milliseconds, when available.")
    @minValue(0)
    delay_ms: int64 | null;

    @doc("Time spent on inference in milliseconds, when available.")
    @minValue(0)
    inference_duration_ms: int64 | null;
  }

  @doc("A keypad option explicitly offered by a called-party menu.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model TelephonyAmdMenuOption {
    @doc("The option as described by the called party.")
    label: string;

    @doc("One telephone keypad digit.")
    dtmf: string;
  }

  @doc("A menu observed on the current outbound call leg.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model TelephonyAmdMenu {
    @doc("Opaque identifier, stable for a repeat of this menu on this detection.")
    menu_id: string;

    @doc("Called-party turn that offered these options.")
    @minValue(1)
    turn_id: int64;

    @doc("Offered choices, returned only when persisted (`store: true`) and authorized for this reader's voice-session access.")
    options?: TelephonyAmdMenuOption[];
  }

  @doc("An answering-machine detection observation attached to an authorized telephony call record.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model TelephonyAmdEvent {
    @doc("Identifies one detector instance on this call.")
    detection_id: string;

    @doc("Monotonic sequence number within this detector.")
    @minValue(1)
    event_seq: int64;

    @doc("Decisive classification on success, or null when detection ends without a decisive classification.")
    category: TelephonyAmdCategory | null;

    @doc("Why the event was reported (for example `prediction`, `menu_observed`, `finished`, `application_handoff`, `inference_timeout`, `max_uncertain_turns`, `idle_timeout`, `timeout`, `participant_disconnected`, or `internal_error`).")
    reason: string;

    @doc("This turn's observation, or the last reported turn when detection ends.")
    prediction: TelephonyAmdPrediction | null;

    @doc("Present on `amd_menu_observed` events.")
    menu?: TelephonyAmdMenu;

    @doc("Voicemail playback outcome on completion; observation mode never initiates playback.")
    voicemail_playout: TelephonyAmdVoicemailPlayout | null;
  }

  @doc("Known service-generated reasons that one telephony call ended, rather than reasons for an overall outbound call job. Additional string codes may be returned.")
  union TelephonyCallEndReason {
    string,

    @doc("The provider webhook payload was invalid.")
    invalid_webhook_payload: "invalid_webhook_payload",

    @doc("Validation of the provider webhook failed.")
    webhook_validation_failed: "webhook_validation_failed",

    @doc("No matching telephony binding was found.")
    binding_not_found: "binding_not_found",

    @doc("The telephony binding was suspended.")
    binding_suspended: "binding_suspended",

    @doc("The call was rejected by admission policy.")
    admission_rejected: "admission_rejected",

    @doc("The service could not complete the call admission check.")
    admission_check_failed: "admission_check_failed",

    @doc("The webhook route did not match the resolved voice agent.")
    route_agent_mismatch: "route_agent_mismatch",

    @doc("The telephony binding configuration was invalid.")
    invalid_binding_configuration: "invalid_binding_configuration",

    @doc("The service could not resolve the telephony provider credentials.")
    credential_resolution_failed: "credential_resolution_failed",

    @doc("The provider resource did not match the configured telephony resource.")
    provider_resource_mismatch: "provider_resource_mismatch",

    @doc("The service could not resolve the endpoint needed to handle the call.")
    endpoint_resolution_failed: "endpoint_resolution_failed",

    @doc("The service could not set up the incoming call.")
    ingress_setup_failed: "ingress_setup_failed",

    @doc("The call conflicted with an existing live call.")
    live_call_conflict: "live_call_conflict",

    @doc("The service could not persist the live call state.")
    live_call_persistence_failed: "live_call_persistence_failed",

    @doc("The attempt to answer the provider call failed.")
    answer_failed: "answer_failed",

    @doc("The provider reported that the call disconnected.")
    provider_disconnected: "provider_disconnected",

    @doc("The provider reported that the destination was busy.")
    provider_busy: "provider_busy",

    @doc("The provider reported that the call was not answered.")
    provider_no_answer: "provider_no_answer",

    @doc("The provider reported that the call was cancelled.")
    provider_cancelled: "provider_cancelled",

    @doc("The provider reported that the call failed.")
    provider_failed: "provider_failed",

    @doc("The provider reported a media-stream error.")
    provider_stream_error: "provider_stream_error",

    @doc("The provider reported that the media stream stopped.")
    provider_stream_stopped: "provider_stream_stopped",

    @doc("The call could not connect to the voice-agent session.")
    agent_session_connect_failed: "agent_session_connect_failed",

    @doc("The call's media stream ended.")
    media_stream_ended: "media_stream_ended",

    @doc("The telephony media bridge was cancelled.")
    bridge_cancelled: "bridge_cancelled",

    @doc("The telephony media bridge failed.")
    bridge_failed: "bridge_failed",

    @doc("A managed call hang-up command succeeded.")
    managed_hangup: "managed_hangup",

    @doc("A managed call-transfer command succeeded.")
    managed_transfer: "managed_transfer",

    @doc("A managed call hang-up command failed.")
    manage_hangup_failed: "manage_hangup_failed",

    @doc("A managed call-transfer command failed.")
    manage_transfer_failed: "manage_transfer_failed",
  }

  @doc("A summary of a durable inbound call to a voice agent.")
  model TelephonyCallSummary {
    @doc("The service-generated call identifier.")
    id: TelephonyCallId;

    @doc("The telephony provider.")
    provider: TelephonyProvider;

    @doc("The provider-assigned call identifier, when available.")
    @maxLength(256)
    provider_call_id?: string;

    @doc("The caller's phone number, when supplied by the provider.")
    @maxLength(64)
    caller_number?: string;

    @doc("The Teams Phone extensibility or Twilio number that received the call.")
    @maxLength(64)
    provider_number?: string;

    @doc("The lifecycle status of the call.")
    status: TelephonyCallStatus;

    @doc("The provider-neutral lifecycle phase reached by the call.")
    phase: TelephonyCallPhase;

    @doc("The Unix timestamp (in seconds) for when the inbound webhook was received.")
    started_at: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when the provider reported the call as answered.")
    answered_at?: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when the provider media channel connected.")
    media_connected_at?: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when the voice-agent session became ready.")
    agent_session_ready_at?: FoundryTimestamp;

    @doc("The Unix timestamp (in seconds) for when the call ended.")
    ended_at?: FoundryTimestamp;

    @doc("The call duration.")
    duration_ms?: FoundryDurationMilliseconds;

    @doc("The service-generated reason that this single call ended, rather than the outcome of an overall outbound call job. Additional string codes may be returned.")
    @maxLength(128)
    end_reason?: TelephonyCallEndReason;

    @doc("The provider status code associated with the terminal result.")
    @minValue(0)
    provider_status_code?: int32;

    @doc("The provider subcode associated with the terminal result.")
    @minValue(0)
    provider_sub_code?: int32;

    @doc("The provider message associated with the terminal result.")
    @maxLength(2048)
    provider_message?: string;
  }

  @doc("Detailed diagnostics for a durable inbound call to a voice agent.")
  model TelephonyCallRecord {
    ...TelephonyCallSummary;

    @doc("Detailed provider-neutral call timing.")
    timing: TelephonyCallTiming;

    @doc("Correlation to the customer-facing Foundry trace.")
    trace?: TelephonyCallTrace;

    @doc("The lifecycle timeline.")
    events: TelephonyCallLifecycleEvent[];

    @doc("Whether older lifecycle events were omitted from the timeline.")
    events_truncated: boolean;
  }

  @doc("A request to transfer an active telephony call to a configured target.")
  @clientName("TelephonyCallTransferContent", "csharp")
  model TelephonyCallTransferRequest {
    @doc("The name of a transfer target configured for the voice agent.")
    target: TelephonyTransferTargetName;
  }

  @doc("The telephony transfer targets configured for one voice agent.")
  model TelephonyTransferTargets {
    @doc("The complete set of destinations to which the voice agent may transfer calls. An empty array clears all targets when replacing the configuration.")
    transfer_targets: TelephonyTransferTarget[];
  }

  /** The entity tag and transfer targets configured for one voice agent. */
  alias TelephonyTransferTargetsResponse = TelephonyTransferTargets & {
    @doc("The entity tag to send in the `If-Match` header when replacing the transfer targets.")
    @header("ETag")
    etag: Azure.Core.eTag;
  };

  // ============================================================================
  // Outbound telephony
  // ============================================================================

  @doc("A service-generated durable outbound call-job identifier.")
  scalar TelephonyCallJobId extends string;

  @doc("The retry strategy for an outbound call.")
  union TelephonyOutboundRetryPolicyType {
    string,

    @doc("Retry after a fixed interval between attempts.")
    fixed_interval: "fixed_interval",
  }

  @doc("The retry policy for one durable outbound call intent. `max_attempts` includes the first attempt. Strategy-specific settings are defined by the derived policy.")
  @discriminator("type")
  model TelephonyOutboundRetryPolicy {
    @doc("The retry strategy. Only fixed-interval retries are currently supported.")
    type: TelephonyOutboundRetryPolicyType;

    @doc("The maximum number of provider attempts, including the first attempt. Defaults to 1.")
    @minValue(1)
    @maxValue(5)
    max_attempts?: int32 = 1;
  }

  @doc("Shared direct-call/Campaign retry policy. Omission means one attempt; CallJobs return max_attempts=1 and interval=0 seconds.")
  model FixedIntervalRetryPolicy extends TelephonyOutboundRetryPolicy {
    @doc("The fixed-interval retry strategy.")
    type: TelephonyOutboundRetryPolicyType.fixed_interval;

    @doc("The nonnegative delay between attempts, from 0 to 2147483647 seconds. Zero permits an immediate retry, subject to scheduling and capacity.")
    interval: FoundryDurationSeconds;
  }

  @doc("The optional execution window for a direct outbound call.")
  model TelephonyCallJobSchedule {
    @doc("The earliest instant at which dispatch may begin.")
    not_before?: FoundryTimestamp;

    @doc("The instant after which the call job expires without dispatch.")
    expires_at?: FoundryTimestamp;
  }

  @doc("Extensible endpoint address kinds. Address type describes the endpoint independently of the provider.")
  @extension("x-ms-foundry-meta", VoiceAgentConditionalPreview)
  union TelephonyAddressType {
    string,

    @doc("An E.164 phone number.")
    phone_number: "phone_number",

    @doc("A Microsoft Teams identity. Source addresses require a nonempty resource-account object GUID; transfer destinations also support 28:orgid:{guid}.")
    teams: "teams",

    @doc("A SIP or SIPS destination for transfer. SIP is in preview and requires the `VoiceAgents=V1Preview` opt-in.")
    sip: "sip",
  }

  @doc("Shared source, recipient and transfer address. Connections validate each role before dialing; unsupported types fail. New types may be added.")
  @discriminator("type")
  model TelephonyAddress {
    @doc("Endpoint address type.")
    type: TelephonyAddressType;

    @doc("Concrete address value. Known variants apply their format constraints; unknown variants are rejected before dialing.")
    @minLength(1)
    value: string;
  }

  @doc("Phone-number address used by supported source and destination roles.")
  model PhoneNumber extends TelephonyAddress {
    @doc("The phone-number address type.")
    type: TelephonyAddressType.phone_number;

    @doc("E.164 phone number.")
    // ASCII digits and an absolute end assertion: $ alone also matches before a final newline.
    @pattern("^\\+[1-9][0-9]{1,14}(?![\\s\\S])")
    value: string;
  }

  @doc("Teams source/transfer identity, validated by role and provider. Not supported for outbound recipients.")
  model TeamsAddress extends TelephonyAddress {
    @doc("The Microsoft Teams address type.")
    type: TelephonyAddressType.teams;

    @doc("Source: nonempty resource-account GUID. Transfer: bare user/resource-account GUID, `8:{orgid|dod|gcch}:{guid}` (Teams user), or `28:{orgid|dod|gcch}:{guid}` (Teams app or resource account).")
    @minLength(1)
    @maxLength(256)
    value: string;
  }

  @doc("SIP/SIPS transfer address, subject to provider validation. SIP outbound sources and recipients use phone_number, not SIP URIs.")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  model SipAddress extends TelephonyAddress {
    @doc("The SIP address type.")
    type: TelephonyAddressType.sip;

    @doc("The SIP or SIPS URI to call.")
    @maxLength(2048)
    value: url;
  }

  alias TelephonyCallJobConfiguration = Azure.AI.ProjectsInternal.TelephonyCallJobConfiguration;

  @doc("The lifecycle status of a durable outbound call job.")
  union TelephonyCallJobStatus {
    string,
    accepted: "accepted",
    waiting_for_schedule: "waiting_for_schedule",
    queued: "queued",
    dispatching: "dispatching",
    in_progress: "in_progress",
    waiting_for_retry: "waiting_for_retry",
    cancellation_requested: "cancellation_requested",
    completed: "completed",
    blocked: "blocked",
    expired: "expired",
    failed: "failed",
    cancelled: "cancelled",
  }

  @doc("Known terminal reasons for an overall outbound call job, which can span multiple provider attempts. These are distinct from individual call lifecycle reasons. Additional string codes may be returned.")
  union TelephonyCallJobTerminalReason {
    string,

    @doc("The provider call ended before the service observed it as connected.")
    no_answer: "no_answer",

    @doc("The provider accepted the call, but no connection was observed before the timeout and cancellation was reconciled. This does not prove that the recipient never answered.")
    no_answer_timeout: "no_answer_timeout",

    @doc("The attempt to answer the provider call failed.")
    answer_failed: "answer_failed",

    @doc("The telephony media bridge was cancelled.")
    bridge_cancelled: "bridge_cancelled",

    @doc("The telephony media bridge failed.")
    bridge_failed: "bridge_failed",

    @doc("The voice-agent session configuration was invalid for outbound calling.")
    voice_session_configuration_invalid: "voice_session_configuration_invalid",

    @doc("The outbound call job's project context did not match its expected project.")
    connection_project_mismatch: "connection_project_mismatch",

    @doc("The resolved outbound connection or caller identity no longer matched the call job configuration.")
    outbound_connection_changed: "outbound_connection_changed",

    @doc("The configured outbound connection could not be resolved or used.")
    outbound_connection_unavailable: "outbound_connection_unavailable",

    @doc("The telephony binding was invalid for outbound calling.")
    telephony_binding_invalid: "telephony_binding_invalid",

    @doc("The telephony binding could not be found.")
    telephony_binding_not_found: "telephony_binding_not_found",

    @doc("The telephony binding was not active.")
    telephony_binding_inactive: "telephony_binding_inactive",

    @doc("The telephony binding changed after the call job was configured.")
    telephony_binding_changed: "telephony_binding_changed",

    @doc("The campaign associated with the call job could not be found.")
    campaign_not_found: "campaign_not_found",

    @doc("The campaign associated with the call job was cancelled.")
    campaign_cancelled: "campaign_cancelled",

    @doc("The campaign associated with the call job had already completed.")
    campaign_completed: "campaign_completed",

    @doc("The campaign associated with the call job had failed.")
    campaign_failed: "campaign_failed",

    @doc("The service could not record the guard against duplicate call origination.")
    origination_fence_not_recorded: "origination_fence_not_recorded",

    @doc("The service could not reconcile the outcome of call origination before the timeout.")
    origination_reconciliation_timeout: "origination_reconciliation_timeout",

    @doc("The service could not confirm the outcome of call cancellation before the timeout.")
    cancellation_reconciliation_timeout: "cancellation_reconciliation_timeout",

    @doc("Provider callbacks timed out, and the service could not confirm the subsequent cancellation before its reconciliation timeout.")
    provider_callback_timeout_cancellation_reconciliation_timeout: "provider_callback_timeout_cancellation_reconciliation_timeout",
  }

  @doc("A cancellation request recorded for an outbound call job.")
  model TelephonyCallJobCancellation {
    @doc("The authenticated principal that requested cancellation.")
    requested_by: string;

    @doc("The cancellation mode applied to the call job.")
    mode: string;

    @doc("The Unix timestamp in seconds when cancellation was requested.")
    requested_at: FoundryTimestamp;

    @doc("The call-job revision at which cancellation was recorded.")
    @minValue(0)
    revision: int64;
  }

  @doc("Immutable customer-chosen Campaign name within a project and Agent.")
  @minLength(1)
  @maxLength(64)
  @pattern("^[a-zA-Z0-9][a-zA-Z0-9_-]{0,63}(?![\\s\\S])")
  scalar TelephonyCampaignName extends string;

  @doc("A durable direct or campaign-created outbound call intent.")
  model TelephonyCallJob {
    ...OmitProperties<TelephonyCallJobConfiguration, "source">;

    @doc("The service-generated call-job identifier.")
    @visibility(Lifecycle.Read)
    id: TelephonyCallJobId;

    @doc("The name of the voice agent used at execution time.")
    @visibility(Lifecycle.Read)
    agent_name: string;

    @doc("The current call-job lifecycle status.")
    @visibility(Lifecycle.Read)
    status: TelephonyCallJobStatus;

    @doc("The recorded cancellation request, when cancellation was requested.")
    @visibility(Lifecycle.Read)
    cancellation?: TelephonyCallJobCancellation;

    @doc("Frozen retry policy. Omission at creation returns fixed_interval with max_attempts=1 and interval=0 seconds: one initial attempt, no retry.")
    retry_policy: TelephonyOutboundRetryPolicy;

    @doc("The number of provider attempts created so far.")
    @minValue(0)
    @visibility(Lifecycle.Read)
    attempt_count: int32;

    @doc("The Unix timestamp in seconds at which the next retry becomes eligible.")
    @visibility(Lifecycle.Read)
    next_attempt_at?: FoundryTimestamp;

    @doc("The stable service-generated reason for the overall outbound call job, which can span multiple provider attempts, when available. Interpret this with `status`: a queued job can retain a temporary dispatch-deferral reason. Additional string codes may be returned.")
    @visibility(Lifecycle.Read)
    terminal_reason?: TelephonyCallJobTerminalReason;

    @doc("The monotonically increasing optimistic-concurrency revision.")
    @minValue(0)
    @visibility(Lifecycle.Read)
    revision: int64;

    @doc("The Unix timestamp in seconds when the call job was created.")
    @visibility(Lifecycle.Read)
    created_at: FoundryTimestamp;

    @doc("The Unix timestamp in seconds when the call job was last updated.")
    @visibility(Lifecycle.Read)
    updated_at: FoundryTimestamp;

    // Preserve the existing SDK response order when appending Campaign fields.
    ...PickProperties<TelephonyCallJobConfiguration, "source">;

    @doc("Owning Campaign, absent for direct calls. Instance-bound despite name reuse; Campaign deletion hides then removes its jobs.")
    @visibility(Lifecycle.Read)
    campaign_name?: TelephonyCampaignName;
  }

  @doc("The direct outbound call to create.")
  model TelephonyCallJobCreate {
    ...OmitProperties<TelephonyCallJobConfiguration, "source">;
    ...OptionalProperties<PickProperties<TelephonyCallJob, "retry_policy">>;
    ...PickProperties<TelephonyCallJobConfiguration, "source">;
  }

  alias TelephonyCallJobResponse = {
    @doc("The current durable call-job resource.")
    @bodyRoot
    body: TelephonyCallJob;

    @doc("The current call-job entity tag. Send it in If-Match when requesting cancellation.")
    @header("ETag")
    etag: Azure.Core.eTag;
  };

  alias TelephonyCallJobAcceptedResponse = TypeSpec.Http.Response<202> &
    TelephonyCallJobResponse & {
      @doc("The URI for reading the accepted call-job resource and its execution status.")
      @header("Location")
      location: string;

      @doc("Suggested delay in seconds before reading the call-job resource again.")
      @header("Retry-After")
      retry_after: FoundryDurationSeconds;
    };
}
