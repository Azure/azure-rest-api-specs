import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * Definition of the ExpressRoutePorts peering location resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
@featureFile(Features.expressRoute)
@subscriptionResource
@summary("ExpressRoutePorts Peering Location")
model ExpressRoutePortsLocation
  is ResourceInstance<ExpressRoutePortsLocationPropertiesFormat> {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("locationName")
  @segment("ExpressRoutePortsLocations")
  name: string;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published ExpressRoutePortsLocation tracked resource does not expose a PATCH/PUT operation."
@featureFile(Features.expressRoute)
@armResourceOperations
interface ExpressRoutePortsLocations {
  /**
   * Retrieves a single ExpressRoutePort peering location, including the list of available bandwidths available at said peering location.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<
    ExpressRoutePortsLocation,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Error = CloudError
  >;

  /**
   * Retrieves all ExpressRoutePort peering locations. Does not return available bandwidths for each location. Available bandwidths can only be obtained when retrieving a specific peering location.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is ArmResourceListByParent<
    ExpressRoutePortsLocation,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Response = ExpressRoutePortsLocationListResult,
    Error = CloudError
  >;
}

@@doc(
  ExpressRoutePortsLocation.name,
  "Name of the requested ExpressRoutePort peering location."
);
@@doc(
  ExpressRoutePortsLocation.properties,
  "ExpressRoutePort peering location properties."
);
