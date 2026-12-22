import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./FirewallPolicy.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * Contains all specific policy signatures overrides for the IDPS
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published SignaturesOverrides resource does not expose the standard ARM LIST operation."
@featureFile(Features.firewallPolicy)
@singleton("default")
@parentResource(FirewallPolicy)
model SignaturesOverrides
  is WritableResourceInstance<SignaturesOverridesProperties> {
  /**
   * The name of the resource.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-key-invalid-chars" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("SignaturesOverridesName")
  @segment("signatureOverrides")
  name: string;
}

@@doc(SignaturesOverrides.name, "Contains the name of the resource (default)");

alias FirewallPolicyIdpsSignaturesOverridesListOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    /** The name of the Firewall Policy. */
    @path
    @segment("firewallPolicies")
    @key
    firewallPolicyName: string;
  },
  {},
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/signatureOverrides",
  }
>;

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@featureFile(Features.firewallPolicy)
@armResourceOperations(#{ allowStaticRoutes: true, omitTags: true })
interface FirewallPolicyIdpsSignaturesOverrides {
  /**
   * Returns all signatures overrides for a specific policy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<SignaturesOverrides, Error = CloudError>;

  /**
   * Will override/create a new signature overrides for the policy's IDPS
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  put is ArmResourceCreateOrReplaceSync<
    SignaturesOverrides,
    Response = ArmResourceUpdatedResponse<SignaturesOverrides>,
    Error = CloudError
  >;

  /**
   * Will update the status of policy's signature overrides for IDPS
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @patch(#{ implicitOptionality: false })
  patch is ArmCustomPatchSync<
    SignaturesOverrides,
    PatchModel = SignaturesOverrides,
    Error = CloudError
  >;

  /**
   * Returns all signatures overrides objects for a specific policy as a list containing a single value.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/firewallPolicies/{firewallPolicyName}/signatureOverrides")
  @get
  list is FirewallPolicyIdpsSignaturesOverridesListOps.ActionSync<
    SignaturesOverrides,
    void,
    ArmResponse<SignaturesOverridesList>,
    OverrideErrorType = CloudError
  >;
}

@@doc(SignaturesOverrides.name, "");
@@doc(
  SignaturesOverrides.properties,
  "Will contain the properties of the resource (the actual signature overrides)"
);
@@doc(
  FirewallPolicyIdpsSignaturesOverrides.put::parameters.resource,
  "Will contain all properties of the object to put"
);
@@doc(
  FirewallPolicyIdpsSignaturesOverrides.patch::parameters.properties,
  "Will contain all properties of the object to put"
);
