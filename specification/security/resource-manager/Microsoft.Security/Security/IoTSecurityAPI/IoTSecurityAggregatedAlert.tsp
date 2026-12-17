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
 * Security Solution Aggregated Alert information
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@parentResource(IoTSecuritySolutionAnalyticsModel)
model IoTSecurityAggregatedAlert
  is Azure.ResourceManager.ProxyResource<IoTSecurityAggregatedAlertProperties> {
  ...ResourceNameParameter<
    Resource = IoTSecurityAggregatedAlert,
    KeyName = "aggregatedAlertName",
    SegmentName = "aggregatedAlerts",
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
interface IoTSecurityAggregatedAlerts {
  /**
   * Use this method to get a single the aggregated alert of yours IoT Security solution. This aggregation is performed by alert name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("Aggregated Alert")
  get is ArmResourceRead<IoTSecurityAggregatedAlert, Error = CloudError>;

  /**
   * Use this method to get the aggregated alert list of yours IoT Security solution.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("Aggregated Alert")
  list is ArmResourceListByParent<
    IoTSecurityAggregatedAlert,
    Parameters = {
      /**
       * Number of results to retrieve.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      $top?: int32;
    },
    Response = ArmResponse<IoTSecurityAggregatedAlertList>,
    Error = CloudError
  >;

  /**
   * Use this method to dismiss an aggregated IoT Security Solution Alert.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published IotSecuritySolutionsAnalyticsAggregatedAlert_Dismiss POST response is HTTP 200 without a body."
  @tag("Aggregated Alert")
  dismiss is ArmResourceActionSync<
    IoTSecurityAggregatedAlert,
    void,
    OkResponse,
    Error = CloudError
  >;
}

@@doc(IoTSecurityAggregatedAlert.name, "Identifier of the aggregated alert.");
@@doc(
  IoTSecurityAggregatedAlert.properties,
  "IoT Security solution aggregated alert details."
);
