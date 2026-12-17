import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Quota;
/**
 * List of quota requests with details.
 */
model QuotaRequestDetails
  is Azure.ResourceManager.ExtensionResource<QuotaRequestProperties> {
  ...ResourceNameParameter<
    Resource = QuotaRequestDetails,
    KeyName = "id",
    SegmentName = "quotaRequests",
    NamePattern = ""
  >;
}

@armResourceOperations
interface QuotaRequestStatus {
  /**
   * Get the quota request details and status by quota request ID for the resources of the resource provider at a specific location. The quota request ID **id** is returned in the response of the PUT operation.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ExceptionResponse for its error response."
  get is Extension.Read<
    Extension.ScopeParameter,
    QuotaRequestDetails,
    Error = ExceptionResponse
  >;

  /**
   * For the specified scope, get the current quota requests for a one year period ending at the time is made. Use the **oData** filter to select quota requests.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ExceptionResponse for its error response."
  list is Extension.ListByTarget<
    Extension.ScopeParameter,
    QuotaRequestDetails,
    Parameters = {
      /**
       * | Field                    | Supported operators
       * |---------------------|------------------------
       *
       * |requestSubmitTime | ge, le, eq, gt, lt
       *  |provisioningState eq {QuotaRequestState}
       *  |resourceName eq {resourceName}
       *
       */
      @query("$filter")
      $filter?: string;

      /**
       * Number of records to return.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @minValue(1)
      @query("$top")
      $top?: int32;

      /**
       * The **Skiptoken** parameter is used only if a previous operation returned a partial result. If a previous response contains a **nextLink** element, its value includes a **skiptoken** parameter that specifies a starting point to use for subsequent calls.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
      @query("$skiptoken")
      $skiptoken?: string;
    },
    Response = ArmResponse<QuotaRequestDetailsList>,
    Error = ExceptionResponse
  >;
}

@@doc(QuotaRequestDetails.name, "Quota request ID.");
@@doc(QuotaRequestDetails.properties, "Quota request details.");
