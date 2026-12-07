import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./ResiliencyReview.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.Advisor;
/**
 * Triage recommendation data structure.
 */
@removed(Versions.v2026_03_01_preview)
@parentResource(ResiliencyReview)
model TriageRecommendation
  is Azure.ResourceManager.ProxyResource<TriageRecommendationProperties> {
  ...ResourceNameParameter<
    Resource = TriageRecommendation,
    KeyName = "recommendationId",
    SegmentName = "triageRecommendations",
    NamePattern = ""
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "Compatibility: preserves the legacy triage recommendation parameter and provider path shape in API versions 2025-05-01-preview and 2026-02-01-preview; changing it would alter the TriageRecommendationOps interface."
@removed(Versions.v2026_03_01_preview)
interface TriageRecommendationOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...Azure.ResourceManager.Legacy.Provider,

        /** Existing review id. This is a GUID-formatted string (e.g. 00000000-0000-0000-0000-000000000000). */
        @path
        @segment("resiliencyReviews")
        reviewId: string,
      },
      {
        /**
         * Existing triage recommendation id. This is a GUID-formatted string (e.g. 00000000-0000-0000-0000-000000000000).
         */
        @key
        @path
        @segment("providers/Microsoft.Advisor/triageRecommendations")
        recommendationId: string,
      }
    > {}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "Compatibility: preserves the legacy triage recommendation operation and action route shapes in API versions 2025-05-01-preview and 2026-02-01-preview; changing it would alter the TriageRecommendations interface."
@removed(Versions.v2026_03_01_preview)
interface TriageRecommendations {
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing GET operation uses /subscriptions/{subscriptionId}/providers/Microsoft.Advisor/resiliencyReviews/{reviewId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "Compatibility: preserves the legacy GET triage recommendation wire shape in API versions 2025-05-01-preview and 2026-02-01-preview; changing it would alter the triageRecommendations_Get operation."
  #deprecated "This operation is no longer supported. The Azure Advisor triage workflow has been retired and there is no replacement API. Clients should stop calling this operation."
  @doc("Deprecated: This operation is no longer supported. The Azure Advisor triage workflow has been retired and there is no replacement API. Clients should stop calling this operation.")
  @summary("Get an existing recommendation by id for an existing Resiliency Review Id.")
  @operationId("triageRecommendations_Get")
  get is TriageRecommendationOps.Read<TriageRecommendation>;

  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing GET operation uses /subscriptions/{subscriptionId}/providers/Microsoft.Advisor/resiliencyReviews/{reviewId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "Compatibility: preserves the legacy list triage recommendations wire shape in API versions 2025-05-01-preview and 2026-02-01-preview; changing it would alter the triageRecommendations_List operation."
  #deprecated "This operation is no longer supported. The Azure Advisor triage workflow has been retired and there is no replacement API. Clients should stop calling this operation."
  @doc("Deprecated: This operation is no longer supported. The Azure Advisor triage workflow has been retired and there is no replacement API. Clients should stop calling this operation.")
  @summary("Get list of recommendations for an existing Resiliency Review Id.")
  @segment("providers/Microsoft.Advisor/triageRecommendations")
  @operationId("triageRecommendations_List")
  list is TriageRecommendationOps.List<
    TriageRecommendation,
    Parameters = {
      /**
       * The number of items to be included in the result.
       */
      @query("$top")
      $top?: int32;

      /**
       * The number of items to skip before starting to collect the result set.
       */
      @query("$skip")
      $skip?: int32;
    },
    Response = ArmResponse<TriageRecommendationCollection>
  >;

  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing POST operation uses /subscriptions/{subscriptionId}/providers/Microsoft.Advisor/resiliencyReviews/{reviewId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "Compatibility: preserves the legacy approve action wire shape in API versions 2025-05-01-preview and 2026-02-01-preview; changing it would alter the triageRecommendations_ApproveTriageRecommendation operation."
  #deprecated "This operation is no longer supported. The Azure Advisor triage workflow has been retired and there is no replacement API. Clients should stop calling this operation."
  @doc("Deprecated: This operation is no longer supported. The Azure Advisor triage workflow has been retired and there is no replacement API. Clients should stop calling this operation.")
  @summary("Approve triage recommendation by id.")
  @operationId("triageRecommendations_ApproveTriageRecommendation")
  @action("approve")
  approveTriageRecommendation is TriageRecommendationOps.ActionSync<
    TriageRecommendation,
    void,
    OkResponse
  >;

  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing POST operation uses /subscriptions/{subscriptionId}/providers/Microsoft.Advisor/resiliencyReviews/{reviewId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "Compatibility: preserves the legacy reject action wire shape in API versions 2025-05-01-preview and 2026-02-01-preview; changing it would alter the triageRecommendations_RejectTriageRecommendation operation."
  #deprecated "This operation is no longer supported. The Azure Advisor triage workflow has been retired and there is no replacement API. Clients should stop calling this operation."
  @doc("Deprecated: This operation is no longer supported. The Azure Advisor triage workflow has been retired and there is no replacement API. Clients should stop calling this operation.")
  @summary("Reject existing triage recommendation by id.")
  @operationId("triageRecommendations_RejectTriageRecommendation")
  @action("reject")
  rejectTriageRecommendation is TriageRecommendationOps.ActionSync<
    TriageRecommendation,
    RecommendationRejectBody,
    OkResponse
  >;

  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing POST operation uses /subscriptions/{subscriptionId}/providers/Microsoft.Advisor/resiliencyReviews/{reviewId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "Compatibility: preserves the legacy reset action wire shape in API versions 2025-05-01-preview and 2026-02-01-preview; changing it would alter the triageRecommendations_ResetTriageRecommendation operation."
  #deprecated "This operation is no longer supported. The Azure Advisor triage workflow has been retired and there is no replacement API. Clients should stop calling this operation."
  @doc("Deprecated: This operation is no longer supported. The Azure Advisor triage workflow has been retired and there is no replacement API. Clients should stop calling this operation.")
  @summary("Reset existing triage recommendation by id.")
  @operationId("triageRecommendations_ResetTriageRecommendation")
  @action("reset")
  resetTriageRecommendation is TriageRecommendationOps.ActionSync<
    TriageRecommendation,
    void,
    OkResponse,
    Parameters = {}
  >;
}

@@doc(
  TriageRecommendation.name,
  "Existing triage recommendation id. This is a GUID-formatted string (e.g. 00000000-0000-0000-0000-000000000000)."
);
@@doc(TriageRecommendation.properties, "Advisor resiliency review properties.");
@@doc(
  TriageRecommendations.rejectTriageRecommendation::parameters.body,
  "JSON object that contains reason for rejecting triage recommendation."
);
