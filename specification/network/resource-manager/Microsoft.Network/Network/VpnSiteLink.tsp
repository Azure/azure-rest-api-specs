import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./VpnSite.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * VpnSiteLink Resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
@featureFile(Features.virtualWAN)
@parentResource(VpnSite)
model VpnSiteLink is SubResourceInstance<VpnSiteLinkProperties> {
  /**
   * The name of the resource that is unique within a resource group. This name can be used to access the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("vpnSiteLinkName")
  @segment("vpnSiteLinks")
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
interface VpnSiteLinks {
  /**
   * Retrieves the details of a VPN site link.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<VpnSiteLink, Error = CloudError>;

  /**
   * Lists all the vpnSiteLinks in a resource group for a vpn site.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByVpnSite is ArmResourceListByParent<
    VpnSiteLink,
    Response = ArmResponse<ListVpnSiteLinksResult>,
    Error = CloudError
  >;
}

@@doc(
  VpnSiteLink.name,
  "The name of the resource that is unique within a resource group. This name can be used to access the resource."
);
@@doc(VpnSiteLink.properties, "Properties of the VPN site link.");
