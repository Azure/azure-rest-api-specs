# Voice conversation engines

## External conversation engines

A Realtime Voice Agent can select a customer-hosted conversation engine
with `conversation_engine.type: external_endpoint` and the required
`connection_name`. Use only the name of a Connection in the Voice Agent's own
project. Azure Resource Manager resource IDs are not supported. The supplied name
is preserved on readback.

External conversation engines are in preview. Creating or updating a Voice Agent
definition with `conversation_engine.type: external_endpoint` requires the
`Foundry-Features: VoiceAgents=V1Preview` request header (in Foundry SDKs such as
`azure-ai-projects`, set `allow_preview=True` on `AIProjectClient`). Reading a saved
definition (`GET`) remains a GA request and does not require a preview header.

The Connection must already exist and bind the complete public WSS endpoint to
its external-service credential. The schema requires a non-empty name of at most
2048 characters without `/` separators. The service must reject resource IDs
rather than extracting their final segment, resolve the name only in the authorized
project, and authorize Connection use. Connection existence and authorization
require runtime validation; the schema alone cannot verify them.

The external variant accepts only `type` and `connection_name`. It does not
accept Hosted Agent `name`/`version`, inline URLs or headers, credentials, or Hosted
Session allocation policies. Existing model/engine exclusivity rules still apply;
the external engine owns reasoning and application state while Voice Live owns speech.

The [external-engine example](../../examples/v1/Agents_CreateVoiceAgent_ExternalEndpoint.json)
includes `Foundry-Features: VoiceAgents=V1Preview`, assumes an authorized
`customer-ce` Connection, and preserves its name in the complete request and
response.

This contract does not deploy the external service or platform support. Matching
Vienna Connection resolution and Voice Live external transport support must be
available before use; Connection configuration is not a network proxy or proof of
reachability. Verify authorization, egress/TLS, endpoint authentication, and per-call
isolation in the target environment. No infrastructure or deployment configuration
is changed here.

## Hosted conversation-engine session allocation

`VoiceHostedAgentConversationEngine` supports two optional, nullable policy
objects under `conversation_engine.type: hosted_agent`:

- `session_prewarming` permits eligible calls to use service-managed prewarmed Hosted
  Sessions. It does not enable session sharing, Agent startup model warmup, or
  language-model inference warmup.
- `session_sharing` permits independent calls to share a compatible Hosted
  Session. The application must support concurrent connections and isolate mutable
  state per call.

Both policy properties are in preview. Creating or updating a Voice Agent definition
that sets `session_prewarming` or `session_sharing` requires the
`Foundry-Features: VoiceAgents=V1Preview` request header (set `allow_preview=True` on
`AIProjectClient` in Foundry SDKs). Reading a saved definition (`GET`) remains a GA
request and does not require a preview header.

For each property, omission or `null` disables the optimization;
`{"type": "auto"}` permits the service-managed optimization using existing
service and authorized target settings. The policies default to `null` and are
independent. Omission, explicit `null`, and policy objects remain distinct through
definition/version round-trips.

Each policy is modeled as a `type`-discriminated base (`VoiceAgentSessionPrewarmingPolicy`
and `VoiceAgentSessionSharingPolicy`) with an extensible strategy union and a closed
`auto` subtype (`VoiceAgentAutoSessionPrewarmingPolicy` and
`VoiceAgentAutoSessionSharingPolicy`). Currently only `type: auto` is supported;
empty objects, booleans, bare strings (including `"auto"`), unsupported types, and
additional object properties on the `auto` subtypes are rejected. Pool size and maximum
concurrent calls are not configurable through these objects in this revision.
The discriminated hierarchy allows future reviewed policy types and settings to be
introduced as new subtypes without breaking existing SDK types.

Neither property belongs on the Voice Agent root, the generic conversation-engine
base, a model-backed/native Live definition, a Hosted Agent manifest/protocol
record, or a Bridge message. The service rejects misplaced root properties even
when `null`. Only the policy names defined above are supported.

These are versioned definition settings selected before session acquisition.
Neither connection-time session overrides nor `session.update` may change them.
Saving a definition creates no Hosted Sessions; eligible runtime traffic drives
allocation. Updating the choices creates a new Voice Agent version and affects
new calls without terminating calls using older versions. Opt-in is not a
reservation, latency SLA, or guarantee of a warm/shared allocation. Existing
endpoint selection and protocol eligibility are unchanged.

Examples show [explicit allocation options](../../examples/v1/Agents_CreateVoiceAgent_HostedAgent_Gen.json),
[both options enabled](../../examples/v1/Agents_CreateVoiceAgent_HostedAgentSessionOptions.json),
and [omitted options](../../examples/v1/Agents_CreateVoiceAgent_HostedAgentLatest_Gen.json).
The two examples setting preview policy properties include
`Foundry-Features: VoiceAgents=V1Preview`, while the omitted-options GA Hosted example
omits the preview header. Request and response examples preserve explicit values and omission respectively.

### Runtime and rollout dependencies

This specification does not deploy Vienna, Voice Live, SDKs, or infrastructure.
The revised names and nullable-object shape require matching TypeSpec-derived
SDKs, Vienna serialization/materialization and policy-to-feature mapping, and
Voice Live definition recognition and independent allocation support. Deploy and
verify compatible receivers before sending definitions; schema
recognition alone does not establish runtime support. Matching nested-field
recognition also avoids advisory definition-validation errors.

Before enabling either optimization, verify existing target eligibility,
authorization/RBAC, networking, quota/capacity, and coordination TTL/index settings,
including the shared-candidate composite index
`used_slots DESC, created_at ASC, id ASC`. No new infrastructure configuration is
introduced here, and local schema validation is not deployment validation.
