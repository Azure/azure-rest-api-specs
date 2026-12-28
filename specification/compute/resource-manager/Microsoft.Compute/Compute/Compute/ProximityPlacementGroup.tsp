import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Common;

namespace Compute;
/**
 * Specifies information about the proximity placement group.
 */
model ProximityPlacementGroup
  is Azure.ResourceManager.TrackedResource<ProximityPlacementGroupProperties> {
  ...ResourceNameParameter<
    Resource = ProximityPlacementGroup,
    KeyName = "proximityPlacementGroupName",
    SegmentName = "proximityPlacementGroups",
    NamePattern = ""
  >;
  ...Azure.ResourceManager.AvailabilityZonesProperty;
}

@armResourceOperations
interface ProximityPlacementGroups {
  /**
   * Retrieves information about a proximity placement group .
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ComputeResourceRead<
    ProximityPlacementGroup,
    Parameters = {
      /**
       * includeColocationStatus=true enables fetching the colocation status of all the resources in the proximity placement group.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProximityPlacementGroups.get.includeColocationStatus retains the includeColocationStatus query parameter for GET operations; preserve wire compatibility."
      @query("includeColocationStatus")
      includeColocationStatus?: string;
    }
  >;

  /**
   * Create or update a proximity placement group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createOrUpdate is ComputeResourceCreateOrReplaceSync<ProximityPlacementGroup>;

  /**
   * Update a proximity placement group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @patch(#{ implicitOptionality: false })
  update is ComputeCustomPatchSync<
    ProximityPlacementGroup,
    ProximityPlacementGroupUpdate
  >;

  /**
   * Delete a proximity placement group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "For backward compatibility"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes"
  delete is ComputeResourceDeleteSync<
    ProximityPlacementGroup,
    Response = ArmDeletedResponse
  >;

  /**
   * Lists all proximity placement groups in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByResourceGroup is ComputeResourceListByParent<
    ProximityPlacementGroup,
    Response = ProximityPlacementGroupListResult
  >;

  /**
   * Lists all proximity placement groups in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listBySubscription is ComputeListBySubscription<
    ProximityPlacementGroup,
    Response = ProximityPlacementGroupListResult
  >;
}

@@doc(
  ProximityPlacementGroup.name,
  "The name of the proximity placement group."
);
@@doc(
  ProximityPlacementGroup.properties,
  "Describes the properties of a Proximity Placement Group."
);
@@doc(
  ProximityPlacementGroups.createOrUpdate::parameters.resource,
  "Parameters supplied to the Create Proximity Placement Group operation."
);
@@doc(
  ProximityPlacementGroups.update::parameters.properties,
  "Parameters supplied to the Update Proximity Placement Group operation."
);
