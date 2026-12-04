import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./LoadBalancer.tsp";
import "./FrontendIPConfiguration.models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;

@featureFile(Features.loadBalancer)
@armResourceOperations(#{ omitTags: true })
interface FrontendIPConfigurations {
  /**
   * Gets load balancer frontend IP configuration.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("LoadBalancers")
  get is ArmResourceRead<FrontendIPConfiguration, Error = CloudError>;

  /**
   * Gets all the load balancer frontend IP configurations.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("LoadBalancers")
  list is ArmResourceListByParent<
    FrontendIPConfiguration,
    Response = LoadBalancerFrontendIPConfigurationListResult,
    Error = CloudError
  >;
}

@@doc(
  FrontendIPConfiguration.name,
  "The name of the frontend IP configuration."
);
@@doc(
  FrontendIPConfiguration.name,
  "The name of the resource that is unique within the set of frontend IP configurations used by the load balancer. This name can be used to access the resource."
);
@@doc(
  FrontendIPConfiguration.properties,
  "Properties of the load balancer probe."
);
