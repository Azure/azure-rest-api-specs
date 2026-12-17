import "@azure-tools/typespec-azure-core";
import "@typespec/rest";
import "./models.tsp";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using TypeSpec.OpenAPI;

namespace Microsoft.Batch;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "Legacy desgin"
@tag("Location")
interface LocationOperationGroup {
  /**
   * Gets the Batch service quotas for the specified subscription at the given location.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @autoRoute
  @get
  @action("quotas")
  getQuotas is ArmProviderActionSync<
    Response = BatchLocationQuota,
    Scope = SubscriptionActionScope,
    Parameters = QuotasLocationParameter,
    Error = CloudError
  >;
  /**
   * Gets the list of Batch supported Virtual Machine VM sizes available at the given location.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @autoRoute
  @list
  @get
  @action("virtualMachineSkus")
  listSupportedVirtualMachineSkus is ArmProviderActionSync<
    Response = SupportedSkusResult,
    Scope = SubscriptionActionScope,
    Parameters = {
      ...SKUsLocationParameter;

      /**
       * The maximum number of items to return in the response.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing maxresults query parameter in the operation contract."
      @query("maxresults")
      maxresults?: int32;

      /**
       * OData filter expression. Valid properties for filtering are "familyName".
       */
      @query("$filter")
      $filter?: string;
    },
    Error = CloudError
  >;
  /**
   * Checks whether the Batch account name is available in the specified region.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @autoRoute
  checkNameAvailability is ArmProviderActionSync<
    Request = CheckNameAvailabilityParameters,
    Response = CheckNameAvailabilityResult,
    Scope = SubscriptionActionScope,
    Parameters = CheckNameLocationParameter,
    Error = CloudError
  >;
}

alias QuotasLocationParameter = {
  /**
   * The region for which to retrieve Batch service quotas.
   */
  @path
  @segment("locations")
  locationName: string;
};

alias SKUsLocationParameter = {
  /**
   * The region for which to retrieve Batch service supported SKUs.
   */
  @path
  @segment("locations")
  locationName: string;
};

alias CheckNameLocationParameter = {
  /**
   * The desired region for the name check.
   */
  @path
  @segment("locations")
  locationName: string;
};

@@doc(
  LocationOperationGroup.checkNameAvailability::parameters.body,
  "Properties needed to check the availability of a name."
);
