import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./VirtualNetworkPeering.models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;

@featureFile(Features.virtualNetwork)
@armResourceOperations
interface VirtualNetworkPeerings {
  /**
   * Gets the specified virtual network peering.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<VirtualNetworkPeering, Error = CloudError>;

  /**
   * Creates or updates a peering in the specified virtual network.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    VirtualNetworkPeering,
    Parameters = {
      /**
       * Parameter indicates the intention to sync the peering with the current address space on the remote vNet after it's updated.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing VirtualNetworkPeerings.createOrUpdate.syncRemoteAddressSpace retains the syncRemoteAddressSpace query parameter for PUT operations; preserve wire compatibility."
      @query("syncRemoteAddressSpace")
      syncRemoteAddressSpace?: SyncRemoteAddressSpace;
    },
    Error = CloudError
  >;

  /**
   * Deletes the specified virtual network peering.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteWithoutOkAsync<
    VirtualNetworkPeering,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Gets all virtual network peerings in a virtual network.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is ArmResourceListByParent<VirtualNetworkPeering, Error = CloudError>;
}

@@doc(VirtualNetworkPeering.name, "The name of the virtual network peering.");
@@doc(
  VirtualNetworkPeering.properties,
  "Properties of the virtual network peering."
);
@@doc(
  VirtualNetworkPeerings.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update virtual network peering operation."
);
