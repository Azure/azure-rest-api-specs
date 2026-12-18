import "@typespec/http";
import "@typespec/openapi";
import "@azure-tools/typespec-client-generator-core";
import "@azure-tools/typespec-azure-core";
import "../common/servicepatterns.tsp";
import "../agents/models.tsp";
import "./protocol.tsp";
using TypeSpec.OpenAPI;
using Azure.ClientGenerator.Core;

namespace Azure.AI.Projects;

const VoiceAgentLifecycleRequiredPreview = #{
  required_previews: #[AgentDefinitionOptInKeys.voice_agents_v1_preview],
};

alias VoiceAgentLifecycleServerEventUsage = Usage.output | Usage.json;

// ============================================================================
// Session lifecycle policy. Every part is off when it is omitted or null, and
// the service never fills in defaults for omitted parts.
// ============================================================================

@doc("""
  A session lifecycle policy that bounds caller silence and session length. Each part is disabled when it is omitted or
  null. When `graceful_ending` is set, `max_duration.near_end.lead_time_seconds` must be greater than 10.
  """)
@extension("x-ms-foundry-meta", VoiceAgentLifecycleRequiredPreview)
model VoiceAgentLifecycleConfig {
  @doc("What happens when the caller stays silent. Silence is counted only while the agent waits for the caller.")
  idle?: VoiceAgentLifecycleIdle | null;

  @doc("A hard session-length limit counted from session creation. Caller input does not extend it.")
  max_duration?: VoiceAgentLifecycleMaxDuration | null;

  @doc("""
    When present, even as an empty object, idle and maximum-duration endings say a model-generated farewell before the
    session closes.
    """)
  graceful_ending?: VoiceAgentLifecycleGracefulEnding | null;
}

@doc("Idle settings. At least one of `timeout_seconds` and `engagement` must be set.")
@extension("x-ms-foundry-meta", VoiceAgentLifecycleRequiredPreview)
model VoiceAgentLifecycleIdle {
  @doc("The accumulated caller silence, in seconds, after which the session ends with reason `idle_timeout`.")
  @encode(DurationKnownEncoding.seconds, int32)
  @minValue(duration.fromISO("PT10S"))
  @maxValue(duration.fromISO("PT1H"))
  timeout_seconds?: duration | null;

  @doc("Proactive check-ins during caller silence.")
  engagement?: VoiceAgentLifecycleIdleEngagement | null;
}

@doc("Proactive check-ins during one silence episode.")
@extension("x-ms-foundry-meta", VoiceAgentLifecycleRequiredPreview)
model VoiceAgentLifecycleIdleEngagement {
  @doc("The caller silence, in seconds, before each check-in. Must be less than `idle.timeout_seconds` when both are set.")
  @encode(DurationKnownEncoding.seconds, int32)
  @minValue(duration.fromISO("PT5S"))
  @maxValue(duration.fromISO("PT5M"))
  after_seconds: duration;

  @doc("The maximum number of check-ins in one silence episode.")
  @minValue(1)
  @maxValue(5)
  max_count?: int32 = 1;

  @doc("Optional literal instructions for generating check-ins. Must not be blank.")
  @minLength(1)
  instructions?: string | null;
}

@doc("A hard session-length limit with an optional silent wrap-up hint.")
@extension("x-ms-foundry-meta", VoiceAgentLifecycleRequiredPreview)
model VoiceAgentLifecycleMaxDuration {
  @doc("The maximum session length in seconds, counted from session creation.")
  @encode(DurationKnownEncoding.seconds, int32)
  @minValue(duration.fromISO("PT3M"))
  @maxValue(duration.fromISO("PT1H"))
  seconds: duration;

  @doc("A silent wrap-up hint added to the model context before the deadline. It produces no audio and no event.")
  near_end?: VoiceAgentLifecycleNearEnd | null;
}

@doc("A silent wrap-up hint added to the model context before the maximum-duration deadline.")
@extension("x-ms-foundry-meta", VoiceAgentLifecycleRequiredPreview)
model VoiceAgentLifecycleNearEnd {
  @doc("How many seconds before the deadline the hint is added. Must be less than `max_duration.seconds`.")
  @encode(DurationKnownEncoding.seconds, int32)
  @minValue(duration.fromISO("PT1S"))
  @maxValue(duration.fromISO("PT10M"))
  lead_time_seconds: duration;

  @doc("Optional literal wrap-up instructions. Must not be blank.")
  @minLength(1)
  instructions?: string | null;
}

@doc("A farewell said before idle and maximum-duration endings.")
@extension("x-ms-foundry-meta", VoiceAgentLifecycleRequiredPreview)
model VoiceAgentLifecycleGracefulEnding {
  @doc("""
    Optional literal farewell instructions. They also apply to the `end_conversation` system tool, so they cannot be
    combined with a custom `end_conversation` description. Must not be blank.
    """)
  @minLength(1)
  instructions?: string | null;
}

// ============================================================================
// Session lifecycle server events. All value sets are open: clients must
// tolerate values they do not recognize.
// ============================================================================

@doc("Why a voice-agent session ended or is ending.")
@extension("x-ms-foundry-meta", VoiceAgentLifecycleRequiredPreview)
union VoiceAgentSessionEndReason {
  string,

  @doc("The session reached `max_duration.seconds`.")
  max_duration: "max_duration",

  @doc("Caller silence reached `idle.timeout_seconds`.")
  idle_timeout: "idle_timeout",

  @doc("The model called the `end_conversation` system tool.")
  end_conversation: "end_conversation",

  @doc("A model or tool step exceeded the processing watchdog.")
  processing_timeout: "processing_timeout",

  @doc("The client sent `session.close`.")
  client_closed: "client_closed",

  @doc("The client transport was lost without a `session.close`.")
  client_disconnected: "client_disconnected",

  @doc("The platform session limit was reached.")
  platform_limit: "platform_limit",

  @doc("The transport was idle for too long.")
  transport_idle: "transport_idle",

  @doc("The call was transferred.")
  transfer: "transfer",

  @doc("The session ended because of an error.")
  error: "error",
}

@doc("How a session ending finished.")
@extension("x-ms-foundry-meta", VoiceAgentLifecycleRequiredPreview)
union VoiceAgentSessionEndOutcome {
  string,

  @doc("The ending finished, including any farewell.")
  graceful: "graceful",

  @doc("The session closed at the farewell deadline.")
  deadline: "deadline",
}

@doc("Which side initiated a session ending.")
@extension("x-ms-foundry-meta", VoiceAgentLifecycleRequiredPreview)
union VoiceAgentSessionEndInitiator {
  string,

  @doc("The service initiated the ending.")
  server: "server",

  @doc("The client initiated the ending.")
  client: "client",
}

@doc("Why a pending session ending was withdrawn.")
@extension("x-ms-foundry-meta", VoiceAgentLifecycleRequiredPreview)
union VoiceAgentSessionEndCancelReason {
  string,

  @doc("Meaningful caller input arrived before the close was committed.")
  user_input: "user_input",
}

@doc("Fields shared by server events that report one session ending.")
@extension("x-ms-foundry-meta", VoiceAgentLifecycleRequiredPreview)
model VoiceAgentServerEventSessionLifecycleBase {
  @doc("The server-generated event identifier.")
  event_id: string;

  @doc("The identifier that ties together the events of one ending.")
  ending_id: string;

  @doc("Why the session is ending.")
  reason: VoiceAgentSessionEndReason;
}

#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Add the named Voice-only discriminator while preserving the imported OpenAI event hierarchy."
@doc("The `session.lifecycle.ending` server event. A `session.lifecycle.ended` or `session.lifecycle.cancelled` event with the same `ending_id` follows.")
@usage(VoiceAgentLifecycleServerEventUsage)
@extension("x-ms-foundry-meta", VoiceAgentLifecycleRequiredPreview)
@Azure.Core.Experimental.copyProperties({
  @doc("The event type. Always `session.lifecycle.ending`.")
  type: VoiceAgentServerEventTypeExtension.session_lifecycle_ending,
})
model VoiceAgentServerEventSessionLifecycleEnding
  extends OpenAI.RealtimeServerEvent {
  ...VoiceAgentServerEventSessionLifecycleBase;

  @doc("Whether the service will attempt a farewell before closing.")
  grace_attempted: boolean;

  @doc("Whether meaningful caller input can still cancel this ending.")
  cancellable: boolean;

  @doc("The `end_conversation` function-call identifier, when `reason` is `end_conversation`.")
  tool_call_id?: string;
}

#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Add the named Voice-only discriminator while preserving the imported OpenAI event hierarchy."
@doc("The `session.lifecycle.cancelled` server event. A pending idle ending was withdrawn and the session continues.")
@usage(VoiceAgentLifecycleServerEventUsage)
@extension("x-ms-foundry-meta", VoiceAgentLifecycleRequiredPreview)
@Azure.Core.Experimental.copyProperties({
  @doc("The event type. Always `session.lifecycle.cancelled`.")
  type: VoiceAgentServerEventTypeExtension.session_lifecycle_cancelled,
})
model VoiceAgentServerEventSessionLifecycleCancelled
  extends OpenAI.RealtimeServerEvent {
  ...VoiceAgentServerEventSessionLifecycleBase;

  @doc("Why the ending was withdrawn.")
  cancel_reason: VoiceAgentSessionEndCancelReason;
}

#suppress "@azure-tools/typespec-azure-core/experimental-feature" "Add the named Voice-only discriminator while preserving the imported OpenAI event hierarchy."
@doc("The `session.lifecycle.ended` server event, sent just before the service closes the connection.")
@usage(VoiceAgentLifecycleServerEventUsage)
@extension("x-ms-foundry-meta", VoiceAgentLifecycleRequiredPreview)
@Azure.Core.Experimental.copyProperties({
  @doc("The event type. Always `session.lifecycle.ended`.")
  type: VoiceAgentServerEventTypeExtension.session_lifecycle_ended,
})
model VoiceAgentServerEventSessionLifecycleEnded
  extends OpenAI.RealtimeServerEvent {
  ...VoiceAgentServerEventSessionLifecycleBase;

  @doc("How the ending finished.")
  outcome: VoiceAgentSessionEndOutcome;

  @doc("The session duration, counted from session creation.")
  duration_ms: FoundryDurationMilliseconds;

  @doc("The total number of idle check-ins in the session.")
  @minValue(0)
  engagement_count: int32;

  @doc("Which side initiated the ending.")
  initiator: VoiceAgentSessionEndInitiator;

  @doc("The `end_conversation` function-call identifier, when `reason` is `end_conversation`.")
  tool_call_id?: string;
}
