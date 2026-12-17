import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./IoTSecuritySolutionAnalyticsModel.tsp";
import "../Common/main.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Common;

namespace IoTSecurityAPI;
/**
 * IoT Security solution recommendation information.
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@parentResource(IoTSecuritySolutionAnalyticsModel)
model IoTSecurityAggregatedRecommendation
  is Azure.ResourceManager.ProxyResource<IoTSecurityAggregatedRecommendationProperties> {
  ...ResourceNameParameter<
    Resource = IoTSecurityAggregatedRecommendation,
    KeyName = "aggregatedRecommendationName",
    SegmentName = "aggregatedRecommendations",
    NamePattern = ""
  >;

  /**
   * Resource tags
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  tags?: Record<string>;
}

#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations(#{ omitTags: true })
interface IoTSecurityAggregatedRecommendations {
  /**
   * Use this method to get the aggregated security analytics recommendation of yours IoT Security solution. This aggregation is performed by recommendation name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("Aggregated Recommendation")
  get is ArmResourceRead<
    IoTSecurityAggregatedRecommendation,
    Error = CloudError
  >;

  /**
   * Use this method to get the list of aggregated security analytics recommendations of yours IoT Security solution.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("Aggregated Recommendation")
  list is ArmResourceListByParent<
    IoTSecurityAggregatedRecommendation,
    Parameters = {
      /**
       * Number of results to retrieve.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      $top?: int32;
    },
    Response = ArmResponse<IoTSecurityAggregatedRecommendationList>,
    Error = CloudError
  >;
}

@@doc(
  IoTSecurityAggregatedRecommendation.name,
  "Name of the recommendation aggregated for this query."
);
@@doc(IoTSecurityAggregatedRecommendation.properties, "Security Solution data");
