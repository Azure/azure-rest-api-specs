import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./VirtualNetworkGateway.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * VirtualNetworkGatewayNatRule Resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
@featureFile(Features.networkGateway)
@parentResource(VirtualNetworkGateway)
model VirtualNetworkGatewayNatRule
  is SubResourceInstance<VirtualNetworkGatewayNatRuleProperties> {
  /**
   * The name of the resource that is unique within a resource group. This name can be used to access the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("natRuleName")
  @segment("natRules")
  name: string;

  /**
   * A unique read-only string that changes whenever the resource is updated.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;
}

@featureFile(Features.networkGateway)
@armResourceOperations(#{ omitTags: true })
interface VirtualNetworkGatewayNatRules {
  /**
   * Retrieves the details of a nat rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<VirtualNetworkGatewayNatRule, Error = CloudError>;

  /**
   * Creates a nat rule to a scalable virtual network gateway if it doesn't exist else updates the existing nat rules.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    VirtualNetworkGatewayNatRule,
    Error = CloudError
  >;

  /**
   * Deletes a nat rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteWithoutOkAsync<
    VirtualNetworkGatewayNatRule,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Retrieves all nat rules for a particular virtual network gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByVirtualNetworkGateway is ArmResourceListByParent<
    VirtualNetworkGatewayNatRule,
    Response = ArmResponse<ListVirtualNetworkGatewayNatRulesResult>,
    Error = CloudError
  >;
}

@@doc(
  VirtualNetworkGatewayNatRule.name,
  "The name of the resource that is unique within a resource group. This name can be used to access the resource."
);
@@doc(
  VirtualNetworkGatewayNatRule.properties,
  "Properties of the Virtual Network Gateway NAT rule."
);
@@doc(
  VirtualNetworkGatewayNatRules.createOrUpdate::parameters.resource,
  "Parameters supplied to create or Update a Nat Rule."
);
