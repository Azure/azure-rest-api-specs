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
 * VpnSite Resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
@featureFile(Features.virtualWAN)
model VpnSite
  is TrackedResourceWithSettableIdOptionalLocationInstance<VpnSiteProperties> {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("vpnSiteName")
  @segment("vpnSites")
  name: string;

  /**
   * A unique read-only string that changes whenever the resource is updated.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;
}

@featureFile(Features.virtualWAN)
@armResourceOperations(#{ omitTags: true })
interface VpnSites {
  /**
   * Retrieves the details of a VPN site.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<VpnSite, Error = CloudError>;

  /**
   * Creates a VpnSite resource if it doesn't exist else updates the existing VpnSite.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    VpnSite,
    Error = CloudError
  >;

  /**
   * Updates VpnSite tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VpnSites")
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchSync<
    VpnSite,
    PatchModel = TagsObject,
    Error = CloudError
  >;

  /**
   * Deletes a VpnSite.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteWithoutOkAsync<
    VpnSite,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Lists all the vpnSites in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByResourceGroup is ArmResourceListByParent<
    VpnSite,
    Response = ArmResponse<ListVpnSitesResult>,
    Error = CloudError
  >;

  /**
   * Lists all the VpnSites in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is ArmListBySubscriptionWithResourceName<
    VpnSite,
    OverrideResourceName = "VpnSite",
    Response = ArmResponse<ListVpnSitesResult>,
    Error = CloudError
  >;
}

@@doc(VpnSite.name, "The name of the VpnSite being retrieved.");
@@doc(VpnSite.properties, "Properties of the VPN site.");
@@doc(
  VpnSites.createOrUpdate::parameters.resource,
  "Parameters supplied to create or update VpnSite."
);
@@doc(
  VpnSites.updateTags::parameters.properties,
  "Parameters supplied to update VpnSite tags."
);
