import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.Network;
/**
 * FirewallPolicy Resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
@featureFile(Features.firewallPolicy)
model FirewallPolicy is ResourceInstance<FirewallPolicyPropertiesFormat> {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("firewallPolicyName")
  @segment("firewallPolicies")
  name: string;

  /** A unique read-only string that changes whenever the resource is updated. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;

  /**
   * The identity of the firewall policy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  identity?: ManagedServiceIdentity;
}

@featureFile(Features.firewallPolicy)
@armResourceOperations(#{ omitTags: true })
interface FirewallPolicies {
  /**
   * Gets the specified Firewall Policy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("FirewallPolicies")
  get is ArmResourceRead<
    FirewallPolicy,
    Parameters = {
      /**
       * Expands referenced resources.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing FirewallPolicies.get.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    },
    Error = CloudError
  >;

  /**
   * Creates or updates the specified Firewall Policy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("FirewallPolicies")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    FirewallPolicy,
    Parameters = {
      /**
       * Indicates that the write originates from AFC (Azure Firewall for Containers) and is permitted to modify an AFC-managed Firewall Policy.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing FirewallPolicies.createOrUpdate.afcManagedSync retains the afcManagedSync query parameter for PUT operations; preserve wire compatibility."
      @added(Versions.v2025_09_01)
      @query("afcManagedSync")
      afcManagedSync?: boolean;
    },
    Error = CloudError
  >;

  /**
   * Updates tags of a Azure Firewall Policy resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("FirewallPolicies")
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchSync<
    FirewallPolicy,
    PatchModel = TagsObject,
    Error = CloudError
  >;

  /**
   * Deletes the specified Firewall Policy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("FirewallPolicies")
  delete is ArmResourceDeleteWithoutOkAsync<
    FirewallPolicy,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Lists all Firewall Policies in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("FirewallPolicies")
  list is ArmResourceListByParent<FirewallPolicy, Error = CloudError>;

  /**
   * Gets all the Firewall Policies in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("FirewallPolicies")
  listAll is ArmListBySubscriptionWithResourceName<
    FirewallPolicy,
    OverrideResourceName = "FirewallPolicy",
    Error = CloudError
  >;

  /**
   * Retrieves the current status of IDPS signatures for the relevant policy. Maximal amount of returned signatures is 1000.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @action("listIdpsSignatures")
  firewallPolicyIdpsSignaturesList is ArmResourceActionSync<
    FirewallPolicy,
    IdpsQueryObject,
    ArmResponse<QueryResults>,
    Error = CloudError
  >;

  /**
   * Retrieves the current filter values for the signatures overrides
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @action("listIdpsFilterOptions")
  firewallPolicyIdpsSignaturesFilterValuesList is ArmResourceActionSync<
    FirewallPolicy,
    SignatureOverridesFilterValuesQuery,
    ArmResponse<SignatureOverridesFilterValuesResponse>,
    Error = CloudError
  >;

  /**
   * Deploys the firewall policy draft and child rule collection group drafts.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @Azure.Core.useFinalStateVia("azure-async-operation")
  deploy is ArmResourceActionAsyncBase<
    FirewallPolicy,
    void,
    Response = ArmAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders &
      Azure.Core.Foundations.RetryAfterHeader>,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<FirewallPolicy>,
    Error = CloudError
  >;
}

@@doc(FirewallPolicy.name, "The name of the Firewall Policy.");
@@doc(FirewallPolicy.properties, "Properties of the firewall policy.");
@@doc(
  FirewallPolicies.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update Firewall Policy operation."
);
@@doc(
  FirewallPolicies.updateTags::parameters.properties,
  "Parameters supplied to update Azure Firewall Policy tags."
);
@@doc(FirewallPolicies.firewallPolicyIdpsSignaturesList::parameters.body, "");
@@doc(
  FirewallPolicies.firewallPolicyIdpsSignaturesFilterValuesList::parameters.body,
  ""
);
