import "../common/models.tsp";
import "../agents/models.tsp";
import "./models.tsp";
import "./protocol.tsp";
import "./campaign-routes.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;
using Azure.Core;

namespace Azure.AI.Projects;

const VoiceAgentConversationRequiredPreviews = #{
  required_previews: #[AgentDefinitionOptInKeys.voice_agents_v1_preview],
};

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Keeping for consistency with VoiceAudioItemResponse."
@doc("""
  Metadata for a conversation item's generated audio. For bring-your-own-storage (BYOS), the response includes
  `blob_uri`, a direct customer-storage URI without a SAS token, that the customer accesses with their own
  credentials. For Foundry-managed storage, `blob_uri` is absent and the bytes are streamed through the item's
  `/audio/generated/content` route.
  """)
model VoiceGeneratedAudioItem {
  ...OmitProperties<VoiceAudioItem, "blob_uri">;

  @doc("For bring-your-own-storage (BYOS) recordings only: the URI of the generated audio in the customer's own storage, without a SAS token. The customer downloads it using their own storage credentials. Absent for Foundry-managed storage, where the bytes are streamed via the item's `/audio/generated/content` route instead.")
  blob_uri?: url;
}

/**
 * Establishes a service-terminated WebSocket for a voice-agent session. The service applies the persisted
 * agent definition, resolves configured tools, sends the initial session configuration, and then exchanges
 * OpenAI Realtime GA JSON events with the client. Audio bytes are base64-encoded in JSON event fields.
 */
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "A WebSocket protocol upgrade does not match a standard resource operation template."
@tag("Voice Agent WebSocket")
interface VoiceAgentWebSocket {
  /**
   * Connects to a voice agent over WebSocket. The client must send an HTTP GET with `Upgrade: websocket`
   * headers. The only negotiated subprotocol is `realtime`. The `VoiceAgents=V1Preview` opt-in is required when
   * connecting with a client secret or when the agent's definition uses a preview feature, such as Handoff
   * (inline subagents), SIP transfer destinations, or post-call delivery. Send it in the `Foundry-Features`
   * header, or use the existing `foundry_features` query parameter if the client cannot set headers.
   * If both are present, the header takes precedence.
   *
   * Handshake failures are evaluated in the following order, independent of the requested `transport`:
   *
   * 1. Agent enablement (any transport): if the target agent is disabled, the handshake fails before the
   *    `101 Switching Protocols` upgrade with `409 Conflict`, using the shared Foundry `ApiErrorResponse` shape
   *    with `error.code = agent_disabled`. This failure is terminal until the caller enables the agent, and it
   *    takes precedence over the WebRTC-specific checks below.
   * 2. WebRTC availability (only when `transport=webrtc`, and only once the agent itself is enabled): the agent
   *    must have the WebRTC transport capability configured. If the agent is enabled but WebRTC is not available
   *    for it, the handshake fails with `404 Not Found`. This is distinct from the `409 agent_disabled` case
   *    above, which concerns the agent itself rather than its WebRTC capability.
   * 3. WebRTC compatibility (only when `transport=webrtc`): WebRTC does not support bring-your-own-model (BYOM)
   *    or hosted-agent voice agents; those requests fail with `400 Bad Request`.
   *
   * Authentication: send a Microsoft Entra token or a client secret from `createVoiceClientSecret`. Send the
   * secret in one place only: the `Authorization: Bearer <value>` header, the WebSocket subprotocol
   * `authorization.bearer.<value>` alongside `realtime`, or, if neither can be set, the
   * `authorization=Bearer%20<value>` query parameter. Prefer the header or subprotocol because URLs can appear
   * in logs.
   *
   * A client secret is single-use, is scoped to the project, agent, and issuing user, and must be redeemed
   * within 60 seconds of issuance and before its `expires_at` deadline. The deadline does not limit the
   * connected session's lifetime. Existing connection options, events, and WebRTC signaling still apply.
   * For agents that require caller-supplied isolation headers, client-secret sessions do not persist
   * conversations. Client secrets are not accepted on the native GPT Live session route.
   *
   * Credential failures occur before the `101 Switching Protocols` upgrade. An invalid, expired, already used,
   * or mis-scoped secret results in `401` (`invalid_voice_credential`); the gateway can return it without a
   * body, and browser WebSockets report only a failed handshake. `403` (`user_delegation_unavailable`) means
   * the user needs to sign in again. `404` (`voice_credentials_disabled`) means client secrets are unavailable
   * for the region or subscription. On `429`, honor `Retry-After` when provided. On `503`
   * (`voice_credential_unavailable`), retry with backoff. A timeout during redemption can consume the secret;
   * if a retry returns `401`, request a new secret.
   */
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "A successful WebSocket 101 protocol switch has no HTTP entity body; messages begin as WebSocket frames after the upgrade."
  @summary("Connect to a voice agent")
  @get
  @sharedRoute
  @route("/agents/{agent_name}/endpoint/protocols/voice")
  @extension("x-ms-foundry-meta", VoiceAgentConditionalPreview)
  connectVoiceAgent is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the voice agent. */
      @path agent_name: string;

      /**
       * A query alternative to the `Foundry-Features` header for clients that cannot set headers during a
       * WebSocket handshake. Set this to `VoiceAgents=V1Preview` when connecting with a client secret or when
       * the agent uses a preview feature. If the header is also present, the header takes precedence.
       */
      @query("foundry_features")
      foundry_features_query?: AgentDefinitionOptInKeys.voice_agents_v1_preview;

      /**
       * Selects the connection transport. Omit or send `websocket` for the default, where signaling and audio are
       * exchanged as JSON events over this WebSocket. Send `webrtc` to negotiate a WebRTC connection: the WebSocket
       * then carries only SDP signaling (`rtc.call.sdp.create` / `rtc.call.sdp.created`) while media and JSON event
       * messages are exchanged peer-to-peer over the WebRTC data channel.
       */
      @query transport?: VoiceAgentTransport;

      /**
       * Whether to persist the conversation created by this WebSocket session. If omitted, the service honors the
       * persisted voice agent definition's configured `store` value. If supplied, this value overrides the
       * definition's `store` setting for this session only.
       */
      @query store?: boolean;

      /**
       * Per-session values for the voice agent's declared `structured_inputs`, serialized as a JSON object and
       * URL-encoded as this query parameter. Supplied values override definition defaults when rendering the
       * agent's instructions and session-start greeting for this session only. The decoded value must be a JSON
       * object no larger than 32 KiB with a maximum nesting depth of 16.
       */
      @query structured_inputs?: string;

      /** Selects a specific version of the voice agent for this session. */
      @query agent_version_override?: string;

      /**
       * The comma-separated list of requested WebSocket subprotocols. Omit this header or request `realtime`.
       * A browser that presents a client secret also lists `authorization.bearer.<value>`. That entry carries
       * the credential only and is never negotiated.
       */
      @header("Sec-WebSocket-Protocol")
      websocket_subprotocol?: string;
    },
    VoiceAgentWebSocketUpgradeResponse
  >;
}

alias VoiceClientSecretResponse = VoiceClientSecret & {
  /** Prevents caches from storing the client secret. */
  @header("Cache-Control")
  cache_control: "no-store";
};

/** Single-use client secrets that let an untrusted client, such as a browser, connect to a voice agent. */
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "An action on the agent's voice endpoint that issues a credential; it does not match a standard resource operation template."
@tag("Voice Agent WebSocket")
@extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
interface VoiceAgentClientSecrets {
  /**
   * Creates a single-use client secret that a browser or other untrusted client can use to open one connection to
   * this voice agent, without receiving the caller's Microsoft Entra access token. Call it from a trusted backend
   * with a delegated user token: application and managed-identity tokens are rejected with `403` and
   * `user_delegation_required`, and a user whose delegation can no longer be used receives `403` with
   * `user_delegation_unavailable`. API keys cannot create client secrets. Send the preview opt-in in the
   * `Foundry-Features` header; the connection's query alias does not apply to issuance.
   *
   * The secret is bound to the project, agent, and calling user, not to an agent version, transport, or
   * session configuration. Redeem it once before its `expires_at` deadline by opening the voice agent's
   * WebSocket connection (`GET /agents/{agent_name}/endpoint/protocols/voice`) with `VoiceAgents=V1Preview`.
   * Use the Authorization header or WebSocket subprotocol, or the `authorization` query parameter only if
   * neither can be set.
   * Returns `404` (`voice_credentials_disabled`) when client secrets are unavailable for the region or
   * subscription. On `429`, honor `Retry-After` when provided. On `503`
   * (`voice_credential_unavailable`), retry with backoff. Failed issuance does not create a secret.
   */
  @summary("Create a voice agent client secret")
  @opExample(
    #{
      returnType: #{
        cache_control: "no-store",
        value: "<opaque-client-secret>",
        expires_at: utcDateTime.fromISO("2026-01-01T00:01:00Z"),
      },
    },
    #{ title: "Issue a single-use client secret" }
  )
  @post
  @route("/agents/{agent_name}/endpoint/protocols/voice/client_secrets")
  @extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
  createVoiceClientSecret is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the voice agent. */
      @path agent_name: string;

      /** The request. It has no properties. */
      @body body: CreateVoiceClientSecretRequest;
    },
    VoiceClientSecretResponse
  >;
}

/** A successful Live WebSocket upgrade. */
@extension("x-ms-foundry-meta", VoiceAgentRequiredPreview)
model VoiceAgentLiveWebSocketUpgradeResult {
  @statusCode
  status_code: 101;
}

/** WebSocket sessions for Live voice agents. */
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "A WebSocket protocol upgrade does not match a standard resource operation template."
@tag("Voice Agent Live WebSocket")
interface VoiceAgentLiveWebSocket {
  /**
   * Opens a Live session. Foundry sends session.start; clients wait for session.started.
   * Do not negotiate the realtime WebSocket subprotocol on this route.
   * session.update changes backend settings, not the Foundry delegation target.
   * Foundry translates validated [thinking]/[commentary] sections into session.thinking.append/
   * session.commentary.append; permitted backend events use response.event.
   * Credentials and private reasoning are not forwarded.
   * response.item.create and response.create are Responses-delegation-only commands.
   */
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "The successful WebSocket 101 upgrade has no HTTP entity body."
  @summary("Connect to a GPT Live voice agent")
  @get
  @sharedRoute
  @route("/agents/{agent_name}/endpoint/protocols/voice/live/sessions")
  connectLiveVoiceAgent is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** Live voice agent name in this project. */
      @path agent_name: string;

      /** Query alternative to the Foundry-Features opt-in header. */
      @query("foundry_features")
      foundry_features_query?: AgentDefinitionOptInKeys.voice_agents_v1_preview;

      /** Selects a specific version of the voice agent for this session. */
      @query agent_version_override?: string;

      /** URL-encoded JSON values for instruction and greeting templates. */
      @query structured_inputs?: string;

      /** Overrides Foundry conversation and audio persistence for this session. */
      @query store?: boolean;
    },
    VoiceAgentLiveWebSocketUpgradeResult
  >;
}

/**
 * Read-only, endpoint-scoped retrieval of the conversations, responses, transcript items, per-turn
 * metrics, and audio recorded by a voice agent. For a `voice` agent, the service is the sole writer of
 * responses and items, so only
 * reads plus a cascading conversation delete are exposed — there are no response/item create, update, or
 * delete routes. All persistence is governed by the definition's `store` flag: when `store = false` (the
 * default) nothing is persisted, so these routes return `404`. The merged-recording routes additionally
 * require the session to have ended and return `409` while it is still in progress.
 */
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "The endpoint-scoped, read-only voice conversation projection and its nested response, item, and audio routes do not match a standard resource operation template."
@tag("Agent Conversations")
interface AgentEndpointConversations {
  /**
   * Returns the conversations persisted for the specified voice agent endpoint.
   * Conversations are present when the session's effective `store` setting is `true`, whether inherited from the
   * agent definition or enabled by the WebSocket session override.
   */
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Preserve the existing listAgentConversations response contract for backward compatibility."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.listAgentConversations; renaming it would change the client API."
  @summary("List voice agent conversations")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/conversations")
  @list
  listAgentConversations is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      ...CommonPageQueryParameters;
    },
    AgentsPagedResult<VoiceConversation>
  >;

  /**
   * Retrieves a single conversation recorded for the specified voice agent endpoint by its id.
   * Returns `404` when the conversation was not persisted (`store = false`) or does not exist.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.getAgentConversation; renaming it would change the client API."
  @summary("Get a voice agent conversation")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/conversations/{conversation_id}")
  getAgentConversation is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The id of the conversation to retrieve. */
      @path conversation_id: string;
    },
    VoiceConversation
  >;

  /**
   * Deletes a conversation and all of its stored data — responses, items, and any audio (cascade). This is
   * the customer's explicit data-deletion control for voice conversations.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.deleteAgentConversation; renaming it would change the client API."
  @summary("Delete a voice agent conversation")
  @delete
  @route("/agents/{agent_name}/endpoint/protocols/voice/conversations/{conversation_id}")
  deleteAgentConversation is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The id of the conversation to delete. */
      @path conversation_id: string;
    },
    NoContentResponse
  >;

  /**
   * Returns a paged collection of the responses (model inference turns) recorded for the specified
   * conversation. The per-response `output` projection may be omitted here; use the response-items route
   * for the canonical paged output. Returns `404` when the conversation was not persisted (`store = false`).
   */
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Preserve the existing listAgentConversationResponses response contract for backward compatibility."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.listAgentConversationResponses; renaming it would change the client API."
  @summary("List responses in a voice agent conversation")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/conversations/{conversation_id}/responses")
  @list
  listAgentConversationResponses is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The id of the conversation whose responses are listed. */
      @path conversation_id: string;

      ...CommonPageQueryParameters;
    },
    AgentsPagedResult<VoiceResponse>
  >;

  /**
   * Retrieves a single response from the specified conversation by its id, including its `output` items,
   * `usage`, and status. Returns `404` when the conversation or response was not persisted (`store = false`).
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.getAgentConversationResponse; renaming it would change the client API."
  @summary("Get a voice agent conversation response")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/conversations/{conversation_id}/responses/{response_id}")
  getAgentConversationResponse is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The id of the conversation that contains the response. */
      @path conversation_id: string;

      /** The id of the response to retrieve. */
      @path response_id: string;
    },
    VoiceResponse
  >;

  /**
   * Returns a paged collection of the output items produced by a specific response (the response's output
   * projection). For the complete ordered conversation history — including user input and client-created
   * tool outputs — use the conversation items route instead. Returns `404` when the conversation or
   * response was not persisted (`store = false`).
   */
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Preserve the existing listAgentConversationResponseItems response contract for backward compatibility."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.listAgentConversationResponseItems; renaming it would change the client API."
  @summary("List items produced by a voice agent conversation response")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/conversations/{conversation_id}/responses/{response_id}/items")
  @list
  listAgentConversationResponseItems is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The id of the conversation that contains the response. */
      @path conversation_id: string;

      /** The id of the response whose output items are listed. */
      @path response_id: string;

      ...CommonPageQueryParameters;
    },
    AgentsPagedResult<OpenAI.RealtimeConversationItem>
  >;

  /**
   * Returns a paged collection of items — the complete ordered conversation history, including user input,
   * assistant output, and client-created tool outputs (transcripts + tool events). Returns `404` when the
   * conversation was not persisted (`store = false`).
   */
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Preserve the existing listAgentConversationItems response contract for backward compatibility."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.listAgentConversationItems; renaming it would change the client API."
  @summary("List items in a voice agent conversation")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/conversations/{conversation_id}/items")
  @list
  listAgentConversationItems is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The id of the conversation whose items are listed. */
      @path conversation_id: string;

      ...CommonPageQueryParameters;
    },
    AgentsPagedResult<OpenAI.RealtimeConversationItem>
  >;

  /**
   * Retrieves a single item from the specified conversation by its id, including its transcript. An
   * `input_audio`/`output_audio` content part indicates that audio is available for the item; the canonical per-item
   * audio metadata is the `/items/{item_id}/audio` resource, and the bytes are streamed by
   * `/items/{item_id}/audio/content`. Returns `404` when the conversation or item was not persisted
   * (`store = false`).
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.getAgentConversationItem; renaming it would change the client API."
  @summary("Get a voice agent conversation item")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/conversations/{conversation_id}/items/{item_id}")
  getAgentConversationItem is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The id of the conversation that contains the item. */
      @path conversation_id: string;

      /** The id of the conversation item to retrieve. */
      @path item_id: string;
    },
    OpenAI.RealtimeConversationItem
  >;

  /**
   * Returns metadata for a single conversation item's audio segment, including the common playback facts
   * (role, format/codec, sample rate, channels, offset, duration) for both Foundry-managed and
   * bring-your-own-storage (BYOS) recordings; for BYOS the response additionally includes `blob_uri`, the URI
   * of the recording in the customer's own storage (no SAS) that the customer downloads with their own credentials.
   * Requires the conversation to have persisted audio (`store = true`); returns `404` when the conversation,
   * item, or its audio was not persisted.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.getAgentConversationAudioItem; renaming it would change the client API."
  @summary("Get a voice agent conversation item's audio metadata")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/conversations/{conversation_id}/items/{item_id}/audio")
  getAgentConversationAudioItem is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The id of the conversation that contains the item. */
      @path conversation_id: string;

      /** The id of the conversation item whose audio metadata is retrieved. */
      @path item_id: string;
    },
    VoiceAudioItem
  >;

  /**
   * Streams a single conversation item's audio as a WAV (`audio/wav`) byte stream through the service (no SAS
   * URL). This route serves Foundry-managed storage only. For bring-your-own-storage (BYOS) recordings the
   * bytes are not proxied — the caller must download directly from customer storage using the `blob_uri`
   * returned by the item's `/audio` metadata route — so this route returns `409 Conflict` for BYOS recordings.
   * Returns `404` when the conversation, item, or its audio was not persisted (`store = false`).
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.getAgentConversationAudioItemContent; renaming it would change the client API."
  @summary("Stream a voice agent conversation item's audio")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/conversations/{conversation_id}/items/{item_id}/audio/content")
  getAgentConversationAudioItemContent is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The id of the conversation that contains the item. */
      @path conversation_id: string;

      /** The id of the conversation item whose audio is streamed. */
      @path item_id: string;
    },
    VoiceAudioStream
  >;

  /**
   * Returns metadata for a conversation item's generated audio. This subordinate artifact is separate from the
   * canonical heard-audio segment and exists only when playback was interrupted and the service rendered more audio
   * than the listener heard, including when the response ends as cancelled. Returns `404` when the conversation or
   * item was not persisted, or when no generated audio exists beyond the heard segment.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.getAgentConversationGeneratedAudioItem; renaming it would change the client API."
  @summary("Get a voice agent conversation item's generated audio metadata")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/conversations/{conversation_id}/items/{item_id}/audio/generated")
  getAgentConversationGeneratedAudioItem is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The id of the conversation that contains the item. */
      @path conversation_id: string;

      /** The id of the conversation item whose generated audio metadata is retrieved. */
      @path item_id: string;
    },
    VoiceGeneratedAudioItem
  >;

  /**
   * Streams a conversation item's generated audio as a WAV (`audio/wav`) byte stream through the service. This
   * subordinate artifact exists only when playback was interrupted and the service rendered more audio than the
   * listener heard, including when the response ends as cancelled. This route serves Foundry-managed storage only.
   * For bring-your-own-storage (BYOS) recordings the bytes are not proxied, so this route returns `409 Conflict`.
   * Returns `404` when the conversation or item was not persisted, or when no generated audio exists beyond the
   * heard segment.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.getAgentConversationGeneratedAudioItemContent; renaming it would change the client API."
  @summary("Stream a voice agent conversation item's generated audio")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/conversations/{conversation_id}/items/{item_id}/audio/generated/content")
  getAgentConversationGeneratedAudioItemContent is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The id of the conversation that contains the item. */
      @path conversation_id: string;

      /** The id of the conversation item whose generated audio is streamed. */
      @path item_id: string;
    },
    VoiceAudioStream
  >;

  /**
   * Returns metadata for the whole-call merged stereo recording (user audio on the left channel, agent audio
   * on the right). The common metadata (format, sample rate, channels, channel layout, duration) is returned
   * for both Foundry-managed and bring-your-own-storage (BYOS) recordings; for BYOS the response additionally
   * includes `blob_uri`, the URI of the recording in the customer's own storage (no SAS) that the customer downloads
   * with their own credentials. The recording is built once from the per-turn segments after persistence
   * finalization succeeds. While the conversation is `in_progress`, this route returns retriable `409 Conflict`
   * with `error.code = recording_not_ready` and a `Retry-After` header when retry guidance is available. When the
   * conversation is `failed`, it returns terminal `409 Conflict` with `error.code = recording_unavailable`.
   * For a `completed` conversation, metadata is available subject to the existing BYOS behavior. Requires the
   * conversation to have persisted audio (`store = true`); otherwise returns `404`.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.getAgentConversationAudio; renaming it would change the client API."
  @summary("Get a voice agent conversation's merged recording metadata")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/conversations/{conversation_id}/audio")
  getAgentConversationAudio is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The id of the conversation whose merged recording metadata is retrieved. */
      @path conversation_id: string;
    },
    VoiceRecording
  >;

  /**
   * Streams the whole-call merged stereo recording as a WAV (`audio/wav`) byte stream through the service
   * (no SAS URL). This route serves Foundry-managed storage only. For bring-your-own-storage (BYOS)
   * recordings the bytes are not proxied — the caller must download directly from customer storage using the
   * `blob_uri` returned by the metadata route — so this route returns `409 Conflict` for BYOS recordings.
   * While the conversation is `in_progress`, this route returns retriable `409 Conflict` with
   * `error.code = recording_not_ready` and a `Retry-After` header when retry guidance is available. When the
   * conversation is `failed`, it returns terminal `409 Conflict` with `error.code = recording_unavailable`.
   * For a `completed` conversation, content is available subject to the existing BYOS behavior. A conversation
   * without persisted audio (`store = false`) returns `404`.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Conversations.getAgentConversationAudioContent; renaming it would change the client API."
  @summary("Stream a voice agent conversation's merged recording")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/conversations/{conversation_id}/audio/content")
  getAgentConversationAudioContent is FoundryDataPlaneOperation<
    {
      /** The name of the agent. */
      @path agent_name: string;

      /** The id of the conversation whose merged recording is streamed. */
      @path conversation_id: string;
    },
    VoiceAudioStream
  >;
}

/** Read or delete stored Live conversations and captured audio; no item writes or native turn resources. */
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "The Live endpoint-scoped read-only conversation, item, and audio projection does not match a standard resource operation template."
@tag("Agent Live Conversations")
@extension("x-ms-foundry-meta", VoiceAgentConversationRequiredPreviews)
interface AgentEndpointLiveConversations {
  /** Lists stored Live conversations for this agent, including sessions stored via an override. */
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Preserve the existing listLiveAgentConversations response contract for backward compatibility."
  @summary("List Live voice agent conversations")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/live/conversations")
  @list
  @extension("x-ms-foundry-meta", VoiceAgentConversationRequiredPreviews)
  listLiveAgentConversations is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the Live voice agent. */
      @path agent_name: string;

      ...CommonPageQueryParameters;
    },
    AgentsPagedResult<VoiceAgentLiveConversation>
  >;

  /** Gets a stored Live conversation; fetch items separately. Returns 404 if absent or not stored. */
  @summary("Get a Live voice agent conversation")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/live/conversations/{conversation_id}")
  @extension("x-ms-foundry-meta", VoiceAgentConversationRequiredPreviews)
  getLiveAgentConversation is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the Live voice agent. */
      @path agent_name: string;

      /** The Foundry conversation ID returned in session.started.conversation_id. */
      @path conversation_id: string;
    },
    VoiceAgentLiveConversation
  >;

  /** Deletes the stored conversation and its items/audio, without closing the Live session. */
  @summary("Delete a Live voice agent conversation")
  @delete
  @route("/agents/{agent_name}/endpoint/protocols/voice/live/conversations/{conversation_id}")
  @extension("x-ms-foundry-meta", VoiceAgentConversationRequiredPreviews)
  deleteLiveAgentConversation is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the Live voice agent. */
      @path agent_name: string;

      /** The Foundry conversation ID returned in session.started.conversation_id. */
      @path conversation_id: string;
    },
    NoContentResponse
  >;

  /** Lists stored speech and delegation items in order; cursors use item IDs. Returns 404 if the conversation is absent or not stored. */
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Preserve the existing listLiveAgentConversationItems response contract for backward compatibility."
  @summary("List items in a Live voice agent conversation")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/live/conversations/{conversation_id}/items")
  @list
  @extension("x-ms-foundry-meta", VoiceAgentConversationRequiredPreviews)
  listLiveAgentConversationItems is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the Live voice agent. */
      @path agent_name: string;

      /** The Foundry conversation ID returned in session.started.conversation_id. */
      @path conversation_id: string;

      ...CommonPageQueryParameters;
    },
    AgentsPagedResult<VoiceAgentLiveConversationItem>
  >;

  /** Gets a stored item by ID. Returns 404 if the item or conversation is absent. */
  @summary("Get a Live voice agent conversation item")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/live/conversations/{conversation_id}/items/{item_id}")
  @extension("x-ms-foundry-meta", VoiceAgentConversationRequiredPreviews)
  getLiveAgentConversationItem is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the Live voice agent. */
      @path agent_name: string;

      /** The Foundry conversation ID returned in session.started.conversation_id. */
      @path conversation_id: string;

      /** The id returned on the persisted item. */
      @path item_id: string;
    },
    VoiceAgentLiveConversationItem
  >;

  /** Gets captured speech-audio metadata. BYOS uses unsigned blob_uri. Returns 404 for missing audio, conversations not stored, or delegation items. */
  @summary("Get a Live conversation item's audio metadata")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/live/conversations/{conversation_id}/items/{item_id}/audio")
  @extension("x-ms-foundry-meta", VoiceAgentConversationRequiredPreviews)
  getLiveAgentConversationAudioItem is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the Live voice agent. */
      @path agent_name: string;

      /** The Foundry conversation ID returned in session.started.conversation_id. */
      @path conversation_id: string;

      /** The id returned on the persisted item. */
      @path item_id: string;
    },
    VoiceAudioItem
  >;

  /** Streams captured speech as WAV. BYOS returns 409; use blob_uri. Returns 404 for missing audio, conversations not stored, or delegation items. */
  @summary("Stream a Live conversation item's audio")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/live/conversations/{conversation_id}/items/{item_id}/audio/content")
  @extension("x-ms-foundry-meta", VoiceAgentConversationRequiredPreviews)
  getLiveAgentConversationAudioItemContent is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the Live voice agent. */
      @path agent_name: string;

      /** The Foundry conversation ID returned in session.started.conversation_id. */
      @path conversation_id: string;

      /** The id returned on the persisted item. */
      @path item_id: string;
    },
    VoiceAudioStream
  >;

  /** Gets merged stereo recording metadata (user left, assistant right). BYOS uses unsigned blob_uri. Returns 404 for no audio, or 409 recording_not_ready/recording_unavailable for pending/failed finalization; pending responses may include Retry-After. */
  @summary("Get a Live conversation's merged recording metadata")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/live/conversations/{conversation_id}/audio")
  @extension("x-ms-foundry-meta", VoiceAgentConversationRequiredPreviews)
  getLiveAgentConversationAudio is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the Live voice agent. */
      @path agent_name: string;

      /** The Foundry conversation ID returned in session.started.conversation_id. */
      @path conversation_id: string;
    },
    VoiceRecording
  >;

  /** Streams the merged stereo WAV. BYOS returns 409; use blob_uri. Returns 404 for no audio, or 409 recording_not_ready/recording_unavailable for pending/failed finalization. */
  @summary("Stream a Live conversation's merged recording")
  @get
  @route("/agents/{agent_name}/endpoint/protocols/voice/live/conversations/{conversation_id}/audio/content")
  @extension("x-ms-foundry-meta", VoiceAgentConversationRequiredPreviews)
  getLiveAgentConversationAudioContent is FoundryDataPlaneRequiredPreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the Live voice agent. */
      @path agent_name: string;

      /** The Foundry conversation ID returned in session.started.conversation_id. */
      @path conversation_id: string;
    },
    VoiceAudioStream
  >;
}

/** Time filters for listing durable inbound telephony calls. */
alias TelephonyCallListTimeQueryParameters = {
  /** Includes calls that started at or after this Unix timestamp in seconds. */
  @query started_after?: FoundryTimestamp;

  /** Includes calls that started at or before this Unix timestamp in seconds. */
  @query started_before?: FoundryTimestamp;
};

#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "This interface combines agent-contained binding and call resources, call actions, and a singleton transfer-target collection, so it does not map to one standard resource operation template."
@tag("Agent Telephony")
interface AgentTelephony {
  /** Creates a telephony binding for the voice agent named in the path. Creating a SIP binding requires the `VoiceAgents=V1Preview` opt-in. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.createTelephonyBinding; renaming it would change the client API."
  @summary("Create an agent telephony binding")
  @parameterVisibility(Lifecycle.Create)
  @post
  @route("/agents/{agent_name}/telephony/bindings")
  @extension("x-ms-foundry-meta", VoiceAgentConditionalPreview)
  createTelephonyBinding is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the voice agent that owns the binding. */
      @path agent_name: string;

      ...Azure.Core.RepeatabilityRequestHeaders;

      /** The provider-specific binding to create. */
      @body binding: TelephonyBinding;
    },
    TelephonyBindingCreatedResponse
  >;

  /** Returns the telephony bindings owned by the voice agent named in the path. */
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Preserve the existing listTelephonyBindings response contract for backward compatibility."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.listTelephonyBindings; renaming it would change the client API."
  @summary("List agent telephony bindings")
  @get
  @list
  @route("/agents/{agent_name}/telephony/bindings")
  listTelephonyBindings is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the voice agent whose bindings are listed. */
      @path agent_name: string;

      /** Filters bindings by provider. */
      @query provider?: TelephonyProvider;

      ...CommonPageQueryParameters;
    },
    AgentsPagedResult<TelephonyBindingListItem>
  >;

  /** Retrieves a telephony binding owned by the voice agent named in the path. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.getTelephonyBinding; renaming it would change the client API."
  @summary("Get an agent telephony binding")
  @get
  @route("/agents/{agent_name}/telephony/bindings/{binding_id}")
  getTelephonyBinding is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the voice agent that owns the binding. */
      @path agent_name: string;

      /** The service-generated binding identifier. */
      @path binding_id: TelephonyBindingId;
    },
    TelephonyBindingResponse
  >;

  /** Updates a telephony binding owned by the voice agent named in the path. Updating a SIP binding requires the `VoiceAgents=V1Preview` opt-in. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.updateTelephonyBinding; renaming it would change the client API."
  @summary("Update an agent telephony binding")
  @patch
  @route("/agents/{agent_name}/telephony/bindings/{binding_id}")
  @extension("x-ms-foundry-meta", VoiceAgentConditionalPreview)
  updateTelephonyBinding is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the voice agent that owns the binding. */
      @path agent_name: string;

      /** The service-generated binding identifier. */
      @path binding_id: TelephonyBindingId;

      /** The content type for the JSON Merge Patch body. */
      @header("Content-Type") contentType: "application/merge-patch+json";

      ...TelephonyIfMatchHeader;

      /** The binding properties to update. */
      @body body: UpdateTelephonyBindingRequest;
    },
    TelephonyBindingResponse
  >;

  /** Deletes a telephony binding owned by the voice agent named in the path. Deleting a SIP binding requires the `VoiceAgents=V1Preview` opt-in. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.deleteTelephonyBinding; renaming it would change the client API."
  @summary("Delete an agent telephony binding")
  @delete
  @route("/agents/{agent_name}/telephony/bindings/{binding_id}")
  @extension("x-ms-foundry-meta", VoiceAgentConditionalPreview)
  deleteTelephonyBinding is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the voice agent that owns the binding. */
      @path agent_name: string;

      /** The service-generated binding identifier. */
      @path binding_id: TelephonyBindingId;

      ...TelephonyIfMatchHeader;
    },
    NoContentResponse
  >;

  /** Returns the durable inbound call history for the voice agent named in the path. */
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Preserve the existing listTelephonyCalls response contract for backward compatibility."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.listTelephonyCalls; renaming it would change the client API."
  @summary("List agent telephony calls")
  @get
  @list
  @route("/agents/{agent_name}/telephony/calls")
  listTelephonyCalls is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the voice agent whose calls are listed. */
      @path agent_name: string;

      /** Filters calls by provider. */
      @query provider?: TelephonyProvider;

      /** Filters calls by lifecycle status. */
      @query status?: TelephonyCallStatus;

      ...TelephonyCallListTimeQueryParameters;
      ...CommonPageQueryParameters;
    },
    AgentsPagedResult<TelephonyCallSummary>
  >;

  /** Retrieves a durable inbound call record owned by the voice agent named in the path. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.getTelephonyCall; renaming it would change the client API."
  @summary("Get an agent telephony call")
  @get
  @route("/agents/{agent_name}/telephony/calls/{call_id}")
  getTelephonyCall is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the voice agent that owns the call record. */
      @path agent_name: string;

      /** The service-generated call identifier. */
      @path call_id: TelephonyCallId;
    },
    TelephonyCallRecord
  >;

  /** Transfers an active inbound call to a configured target for the voice agent named in the path. Transferring a SIP call requires the `VoiceAgents=V1Preview` opt-in. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.transferTelephonyCall; renaming it would change the client API."
  @summary("Transfer an active agent telephony call")
  @post
  @route("/agents/{agent_name}/telephony/calls/{call_id}:transfer")
  @extension("x-ms-foundry-meta", VoiceAgentConditionalPreview)
  transferTelephonyCall is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the voice agent that owns the active call. */
      @path agent_name: string;

      /** The service-generated call identifier. */
      @path call_id: TelephonyCallId;

      ...TelephonyCallTransferRequest;
    },
    TelephonyCallRecord
  >;

  /** Ends an active inbound call owned by the voice agent named in the path. Ending a SIP call requires the `VoiceAgents=V1Preview` opt-in. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.endTelephonyCall; renaming it would change the client API."
  @summary("End an active agent telephony call")
  @post
  @route("/agents/{agent_name}/telephony/calls/{call_id}:end")
  @extension("x-ms-foundry-meta", VoiceAgentConditionalPreview)
  endTelephonyCall is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the voice agent that owns the active call. */
      @path agent_name: string;

      /** The service-generated call identifier. */
      @path call_id: TelephonyCallId;
    },
    TelephonyCallRecord
  >;

  /** Returns all transfer targets configured for the voice agent named in the path. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.getTelephonyTransferTargets; renaming it would change the client API."
  @summary("Get agent telephony transfer targets")
  @get
  @route("/agents/{agent_name}/telephony/transfer_targets")
  getTelephonyTransferTargets is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the voice agent whose transfer targets are retrieved. */
      @path agent_name: string;
    },
    TelephonyTransferTargetsResponse
  >;

  /** Replaces all transfer targets configured for the voice agent named in the path. Configuring a SIP destination requires the `VoiceAgents=V1Preview` opt-in. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.replaceTelephonyTransferTargets; renaming it would change the client API."
  @summary("Replace agent telephony transfer targets")
  @put
  @route("/agents/{agent_name}/telephony/transfer_targets")
  @extension("x-ms-foundry-meta", VoiceAgentConditionalPreview)
  replaceTelephonyTransferTargets is FoundryDataPlanePreviewOperation<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      /** The name of the voice agent whose transfer targets are replaced. */
      @path agent_name: string;

      ...TelephonyIfMatchHeader;
      ...TelephonyTransferTargets;
    },
    TelephonyTransferTargetsResponse
  >;

  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.createTelephonyCallJob; renaming it would change the client API."
  @doc("Creates one durable outbound CallJob. Each attempt pins the Agent endpoint's execution version for validation and its voice session. A call job over a `SipOutbound` connection requires the `VoiceAgents=V1Preview` opt-in.")
  @summary("Create an outbound telephony call job")
  @parameterVisibility(Lifecycle.Create)
  @post
  @route("/agents/{agent_name}/telephony_call_jobs")
  @extension("x-ms-foundry-meta", VoiceAgentConditionalPreview)
  createTelephonyCallJob is postJobPreview<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    TelephonyCallJob,
    {
      /** The name of the voice agent that executes the call. */
      @path agent_name: string;

      @doc("Customer retry key. Equivalent requests return the same job; retained keys for deleted jobs return 409 call_job_deleted, never redial.")
      @header("Idempotency-Key")
      @minLength(1)
      @maxLength(256)
      idempotency_key: string;

      /** The direct outbound call to create. */
      @body job: TelephonyCallJobCreate;
    },
    TelephonyCallJobAcceptedResponse
  >;

  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Preserve the existing listTelephonyCallJobs response contract for backward compatibility."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.listTelephonyCallJobs; renaming it would change the client API."
  @doc("Lists current direct/Campaign jobs, excluding deleted or superseded rounds. Pages are live. Campaign cursors survive boundary deletion/cancel, not replacement/name reuse (400 invalid_cursor).")
  @summary("List outbound telephony call jobs")
  @get
  @list
  @route("/agents/{agent_name}/telephony_call_jobs")
  listTelephonyCallJobs is FoundryDataPlaneOperation<
    {
      @doc("The owning voice agent. Authorization is applied before pagination.")
      @path
      agent_name: string;

      ...CommonPageQueryParameters;

      @doc("Optional lifecycle filter.")
      @query
      status?: TelephonyCallJobStatus;

      @doc("Current Campaign round: 404 if absent, empty while deleting. Omit for direct and Campaign jobs. Replacement/name reuse invalidates cursors.")
      @query
      campaign_name?: TelephonyCampaignName;
    },
    AgentsPagedResult<TelephonyCallJob>
  >;

  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.deleteTelephonyCallJob; renaming it would change the client API."
  @doc("Deletes a terminal, reconciled job (otherwise 409), without cancelling calls or removing Campaign outcomes/call history. Later GET returns 404; repeated DELETE returns 204. Deleting a SIP call job requires the `VoiceAgents=V1Preview` opt-in.")
  @summary("Delete an outbound telephony call job")
  @delete
  @route("/agents/{agent_name}/telephony_call_jobs/{call_job_id}")
  @extension("x-ms-foundry-meta", VoiceAgentConditionalPreview)
  deleteTelephonyCallJob is deleteJobPreview<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    {
      @doc("The owning voice agent.")
      @path
      agent_name: string;

      @doc("The call-job identifier.")
      @path
      call_job_id: TelephonyCallJobId;
    },
    NoContentResponse,
    WithConditionalFoundryPreviewHeader<AgentDefinitionOptInKeys.voice_agents_v1_preview>
  >;

  /** Retrieves a durable direct or campaign-created outbound call job. */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.getTelephonyCallJob; renaming it would change the client API."
  @summary("Get an outbound telephony call job")
  @get
  @route("/agents/{agent_name}/telephony_call_jobs/{call_job_id}")
  getTelephonyCallJob is queryJobStatusPreview<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    TelephonyCallJob,
    {
      @doc("The name of the voice agent that owns the call job.")
      @path
      agent_name: string;

      @doc("The service-generated identifier of the call job to retrieve.")
      @path
      call_job_id: TelephonyCallJobId;
    },
    TelephonyCallJobResponse
  >;

  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Telephony.cancelTelephonyCallJob; renaming it would change the client API."
  @doc("Cancels future attempts using If-Match; completion may be asynchronous. New cancellation after connection returns 409 and lets the active call finish. Cancelling a SIP call job requires the `VoiceAgents=V1Preview` opt-in.")
  @summary("Cancel an outbound telephony call job")
  @post
  @route("/agents/{agent_name}/telephony_call_jobs/{call_job_id}:cancel")
  @extension("x-ms-foundry-meta", VoiceAgentConditionalPreview)
  cancelTelephonyCallJob is cancelJobPreview<
    AgentDefinitionOptInKeys.voice_agents_v1_preview,
    TelephonyCallJob,
    {
      @doc("The name of the voice agent that owns the call job.")
      @path
      agent_name: string;

      @doc("The service-generated identifier of the call job to cancel.")
      @path
      call_job_id: TelephonyCallJobId;

      ...TelephonyIfMatchHeader;
    },
    TelephonyCallJobResponse | TelephonyCallJobAcceptedResponse
  >;
}
