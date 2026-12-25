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
 * Response for ApplicationGatewayAvailableSslOptions API service call.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published ApplicationGatewayAvailableSslOptions resource does not expose the standard ARM LIST operation."
@featureFile(Features.applicationGateway)
@singleton("default")
@subscriptionResource
model ApplicationGatewayAvailableSslOptions
  is ResourceInstance<ApplicationGatewayAvailableSslOptionsPropertiesFormat> {
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("applicationGatewayAvailableSslOption")
  @segment("applicationGatewayAvailableSslOptions")
  name: string;
}

alias ApplicationGatewayAvailableSslOptionsOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
  },
  {
    /** The name of the ssl predefined policy. */
    @path
    @segment("predefinedPolicies")
    @key
    predefinedPolicyName: string;
  },
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/providers/microsoft.Network/applicationGatewayAvailableSslOptions/{applicationGatewayAvailableSslOption}/predefinedPolicies",
  }
>;

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published ApplicationGatewayAvailableSslOptions tracked resource does not expose a PATCH/PUT operation."
@featureFile(Features.applicationGateway)
@armResourceOperations(#{ allowStaticRoutes: true, omitTags: true })
interface ApplicationGatewayAvailableSslOptionsOperationGroup {
  /**
   * Lists available Ssl options for configuring Ssl policy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ApplicationGateways")
  @autoRoute
  listAvailableSslOptions is ArmResourceRead<
    ApplicationGatewayAvailableSslOptions,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Error = CloudError
  >;

  /**
   * Lists all SSL predefined policies for configuring Ssl policy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ApplicationGateways")
  @list
  @get
  @action("predefinedPolicies")
  @autoRoute
  listAvailableSslPredefinedPolicies is ArmResourceActionSync<
    ApplicationGatewayAvailableSslOptions,
    void,
    ArmResponse<ApplicationGatewayAvailableSslPredefinedPolicies>,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Error = CloudError
  >;

  /**
   * Gets Ssl predefined policy with the specified policy name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ApplicationGateways")
  @get
  @route("/subscriptions/{subscriptionId}/providers/Microsoft.Network/applicationGatewayAvailableSslOptions/default/predefinedPolicies/{predefinedPolicyName}")
  getSslPredefinedPolicy is ApplicationGatewayAvailableSslOptionsOps.ActionSync<
    ApplicationGatewayAvailableSslOptions,
    void,
    Response = ArmResponse<ApplicationGatewaySslPredefinedPolicy>,
    OverrideErrorType = CloudError
  >;
}

@@doc(ApplicationGatewayAvailableSslOptions.name, "");
@@doc(
  ApplicationGatewayAvailableSslOptions.properties,
  "Properties of the application gateway available SSL options."
);
