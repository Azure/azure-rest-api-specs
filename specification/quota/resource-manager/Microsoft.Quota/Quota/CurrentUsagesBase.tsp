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
 * Resource usage.
 */
model CurrentUsagesBase
  is Azure.ResourceManager.ExtensionResource<UsagesProperties> {
  ...ResourceNameParameter<
    Resource = CurrentUsagesBase,
    KeyName = "resourceName",
    SegmentName = "usages",
    NamePattern = ""
  >;
}

@armResourceOperations
interface CurrentUsagesBases {
  /**
   * Get the current usage of a resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ExceptionResponse for its error response."
  get is Extension.Read<
    Extension.ScopeParameter,
    CurrentUsagesBase,
    Response = ArmResponse<CurrentUsagesBase> & ResponseETagHeader,
    Error = ExceptionResponse
  >;

  /**
   * Get a list of current usage for all resources for the scope specified.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ExceptionResponse for its error response."
  list is Extension.ListByTarget<
    Extension.ScopeParameter,
    CurrentUsagesBase,
    Response = ArmResponse<UsagesLimits> & ResponseETagHeader,
    Error = ExceptionResponse
  >;
}

@@doc(
  CurrentUsagesBase.name,
  """
    Resource name for a given resource provider. For example:
    - SKU name for Microsoft.Compute
    - SKU or TotalLowPriorityCores for Microsoft.MachineLearningServices
     For Microsoft.Network PublicIPAddresses.
    """
);
@@doc(
  CurrentUsagesBase.properties,
  "Usage properties for the specified resource."
);
