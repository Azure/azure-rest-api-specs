import "@typespec/versioning";
import "../common/models.tsp";
import "../common/servicepatterns.tsp";
import "../openai/responses/models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Azure.AI.Projects;

const ModelRouterRankRequiredPreviews = #{
  required_previews: #[FoundryFeaturesOptInKeys.rank_v1_preview],
};

/** The provider-native request format of a Rank payload. */
@extension("x-ms-foundry-meta", ModelRouterRankRequiredPreviews)
@removed(Versions.v1)
union RankPayloadFormat {
  string,

  /** An OpenAI Chat Completions request body. */
  chat_completions: "chat_completions",

  /** An OpenAI Responses request body. */
  responses: "responses",

  /** An Anthropic Messages request body. */
  messages: "messages",
}

/** Session affinity strategies supported by a Rank request. */
@extension("x-ms-foundry-meta", ModelRouterRankRequiredPreviews)
@removed(Versions.v1)
union RankSessionAffinityStrategy {
  string,

  /** Chooses between the previously served model and a newly ranked model by balancing expected quality and cache benefit. */
  adaptive: "adaptive",

  /** Disables session affinity for this request. */
  none: "none",
}

/** Reason codes for an offered model that Rank excluded. */
@extension("x-ms-foundry-meta", ModelRouterRankRequiredPreviews)
@removed(Versions.v1)
union RankExclusionReasonCode {
  string,

  /** The ranker does not recognize or support the model. */
  unsupported_by_ranker: "unsupported_by_ranker",

  /** The model cannot satisfy capability or parameter/value requirements under the selected policy. */
  unsupported_by_model_capability: "unsupported_by_model_capability",
}

/** Inline feedback about the model that served the previous successful turn, including a fallback. */
@extension("x-ms-foundry-meta", ModelRouterRankRequiredPreviews)
@removed(Versions.v1)
model RankPreviousOutcome {
  /** The canonical ID of the model that served the previous turn. */
  served_model: string;

  /** The Unix timestamp (seconds) when inference for the previous turn started. */
  started_at?: FoundryTimestamp;

  /**
   * The final provider-native `usage` object from the previous inference response, copied unchanged.
   * The previous inference must use the same protocol as `payload_format`. Omit it when unavailable,
   * including when a stream is interrupted.
   */
  usage?: Record<unknown>;
}

/** Session affinity settings for a Rank request. */
@extension("x-ms-foundry-meta", ModelRouterRankRequiredPreviews)
@removed(Versions.v1)
model RankSessionAffinityConfiguration {
  /** The session affinity strategy for this request. */
  strategy: RankSessionAffinityStrategy;

  /** Inline feedback about the previous turn. Supported only with the `adaptive` strategy. */
  previous_outcome?: RankPreviousOutcome;
}

/** Routing settings for a Rank request. */
@extension("x-ms-foundry-meta", ModelRouterRankRequiredPreviews)
@removed(Versions.v1)
model RankRoutingConfiguration {
  /** The canonical model IDs that Rank may return. Deployment names and aliases are not accepted. */
  @minItems(1)
  models: string[];

  /** The routing objective. If omitted, `balanced` is used. */
  mode?: ModelRouterMode = ModelRouterMode.balanced;

  /** The maximum number of ranked candidates to return. */
  @minValue(1)
  @maxValue(3)
  max_candidate?: int32 = 1;

  /**
   * When true, excludes models without confirmed support for the tools, structured output, or
   * input modalities that the request requires. Set to false to allow models whose support is not confirmed.
   */
  require_parameters?: boolean = true;

  /** Session affinity settings. */
  session_affinity?: RankSessionAffinityConfiguration;
}

/** A request to rank offered models for one provider-native inference request. */
@extension("x-ms-foundry-meta", ModelRouterRankRequiredPreviews)
@Azure.ClientGenerator.Core.clientName("ModelRouterRankContent", "csharp")
@removed(Versions.v1)
model ModelRouterRankRequest {
  /** The provider-native format of `payload`. */
  payload_format: RankPayloadFormat;

  /** Routing settings for this request. */
  routing_config: RankRoutingConfiguration;

  /** The unchanged provider-native inference request body. Rank does not drop or rewrite parameters. */
  payload: Record<unknown>;
}

/** A ranked, eligible model. */
@extension("x-ms-foundry-meta", ModelRouterRankRequiredPreviews)
@removed(Versions.v1)
model RankCandidate {
  /** The one-based position of this candidate. */
  @minValue(1)
  rank: int32;

  /** The canonical model ID. */
  `model`: string;

  /** The model version, when available. */
  version?: string;
}

/** An offered model that is not eligible for the request. */
@extension("x-ms-foundry-meta", ModelRouterRankRequiredPreviews)
@removed(Versions.v1)
model RankExclusion {
  /** The excluded canonical model ID. */
  `model`: string;

  /** Why the model was excluded. Treat unknown values as exclusions. */
  reason_code: RankExclusionReasonCode;

  /**
    * Blocking parameter paths when parameters caused the exclusion, without parameter values.
    * Omit for non-parameter exclusions, rather than returning an empty list.
    * This rule applies to successful Rank responses and error.additionalInfo.exclusions diagnostics.
   */
  incompatible_parameters?: string[];
}

/** Effective session affinity for a Rank response. */
@extension("x-ms-foundry-meta", ModelRouterRankRequiredPreviews)
@removed(Versions.v1)
model RankSessionAffinityDetails {
  /** The effective session affinity strategy. */
  strategy: SessionAffinityStrategy;

  /** The affinity outcome for the first candidate. This is not a receipt for `previous_outcome` feedback. */
  decision?: SessionAffinityDecision;
}

/** The result of a Rank request. */
@extension("x-ms-foundry-meta", ModelRouterRankRequiredPreviews)
@removed(Versions.v1)
model ModelRouterRankResult {
  /** The service-generated request ID. It matches the `x-ms-request-id` response header. */
  id: string;

  /** The Unix timestamp (seconds) when the response was created. */
  created_at: FoundryTimestamp;

  /** The effective routing mode. */
  mode: ModelRouterMode;

  /** Eligible models from the offered pool, ordered best first. Contains between one and `max_candidate` entries. */
  @minItems(1)
  candidates: RankCandidate[];

  /** Offered models that are not eligible. Models omitted only because of `max_candidate` are not listed. */
  exclusions: RankExclusion[];

  /** Effective session affinity. Returned only when session affinity was requested. */
  session_affinity?: RankSessionAffinityDetails;
}

/** A model that Rank supports. */
@extension("x-ms-foundry-meta", ModelRouterRankRequiredPreviews)
@removed(Versions.v1)
model ModelRouterSupportedModel {
  /** The canonical model ID to use in `routing_config.models`. */
  `model`: string;

  /** The model version that Rank uses. */
  version: string;
}

/** Parameters for listing the models that Rank supports. */
@removed(Versions.v1)
model ListModelRouterModelsParameters {
  ...CommonPageQueryParameters;
}
