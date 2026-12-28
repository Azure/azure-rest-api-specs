import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./NetworkVirtualAppliance.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * Virtual Appliance Site resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
@featureFile(Features.virtualNetwork)
@parentResource(NetworkVirtualAppliance)
model VirtualApplianceSite
  is SubResourceInstance<VirtualApplianceSiteProperties> {
  /**
   * The name of the resource that is unique within a resource group. This name can be used to access the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("siteName")
  @segment("virtualApplianceSites")
  name: string;

  /**
   * A unique read-only string that changes whenever the resource is updated.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;
}

@featureFile(Features.virtualNetwork)
@armResourceOperations
interface VirtualApplianceSites {
  /**
   * Gets the specified Virtual Appliance Site.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<VirtualApplianceSite, Error = CloudError>;

  /**
   * Creates or updates the specified Network Virtual Appliance Site.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    VirtualApplianceSite,
    Error = CloudError
  >;

  /**
   * Deletes the specified site from a Virtual Appliance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteWithoutOkAsync<
    VirtualApplianceSite,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Lists all Network Virtual Appliance Sites in a Network Virtual Appliance resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is ArmResourceListByParent<
    VirtualApplianceSite,
    Response = NetworkVirtualApplianceSiteListResult,
    Error = CloudError
  >;
}

@@doc(
  VirtualApplianceSite.name,
  "The name of the resource that is unique within a resource group. This name can be used to access the resource."
);
@@doc(
  VirtualApplianceSite.properties,
  "The properties of the Virtual Appliance Sites."
);
@@doc(
  VirtualApplianceSites.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update Network Virtual Appliance Site operation."
);
