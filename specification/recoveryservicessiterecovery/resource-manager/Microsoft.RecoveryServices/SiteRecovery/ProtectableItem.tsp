import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./ProtectionContainer.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.RecoveryServices;
/**
 * Replication protected item.
 */
@parentResource(ProtectionContainer)
model ProtectableItem
  is Azure.ResourceManager.ProxyResource<ProtectableItemProperties> {
  ...ResourceNameParameter<
    Resource = ProtectableItem,
    KeyName = "protectableItemName",
    SegmentName = "replicationProtectableItems",
    NamePattern = ""
  >;

  /**
   * Resource Location
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  location?: string;
}

@armResourceOperations
@tag("ReplicationProtectableItems")
interface ProtectableItems {
  /**
   * The operation to get the details of a protectable item.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation does not define an error response."
  @summary("Gets the details of a protectable item.")
  get is ArmResourceRead<ProtectableItem, Error = never>;

  /**
   * Lists the protectable items in a protection container.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation does not define an error response."
  @summary("Gets the list of protectable items.")
  listByReplicationProtectionContainers is ArmResourceListByParent<
    ProtectableItem,
    Parameters = {
      /**
       * OData filter options.
       */
      @query("$filter")
      $filter?: string;

      /**
       * take OData query parameter.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $take query parameter in the operation contract."
      @query("$take")
      $take?: string;

      /**
       * skipToken OData query parameter.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skipToken query parameter in the operation contract."
      @query("$skipToken")
      $skipToken?: string;
    },
    Response = ArmResponse<ProtectableItemCollection>,
    Error = never
  >;
}

@@doc(ProtectableItem.name, "Protectable item name.");
@@doc(ProtectableItem.properties, "The custom data.");
