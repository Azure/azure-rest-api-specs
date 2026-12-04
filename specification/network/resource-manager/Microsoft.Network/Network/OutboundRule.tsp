import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./OutboundRule.models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;

@featureFile(Features.loadBalancer)
@armResourceOperations(#{ omitTags: true })
interface OutboundRules {
  /**
   * Gets the specified load balancer outbound rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("LoadBalancers")
  get is ArmResourceRead<OutboundRule, Error = CloudError>;

  /**
   * Gets all the outbound rules in a load balancer.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("LoadBalancers")
  list is ArmResourceListByParent<
    OutboundRule,
    Response = LoadBalancerOutboundRuleListResult,
    Error = CloudError
  >;
}

@@doc(OutboundRule.name, "The name of the outbound rule.");
@@doc(OutboundRule.properties, "Properties of load balancer outbound rule.");
