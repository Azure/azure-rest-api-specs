import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.PowerBIDedicated;
/**
 * Represents an instance of a Dedicated Capacity resource.
 */
model DedicatedCapacity is Azure.ResourceManager.TrackedResource<
  DedicatedCapacityProperties,
  true
> {
  ...ResourceNameParameter<
    Resource = DedicatedCapacity,
    KeyName = "dedicatedCapacityName",
    SegmentName = "capacities",
    NamePattern = "^[a-z][a-z0-9]*$"
  >;

  /**
   * The SKU of the PowerBI Dedicated capacity resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  sku: CapacitySku;
}

@armResourceOperations
interface Capacities {
  /**
   * Gets details about the specified dedicated capacity.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  getDetails is ArmResourceRead<DedicatedCapacity, Error = ErrorResponse>;

  /**
   * Provisions the specified Dedicated capacity based on the configuration specified in the request.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  create is ArmResourceCreateOrReplaceAsync<
    DedicatedCapacity,
    LroHeaders = ArmLroLocationHeader<FinalResult = DedicatedCapacity> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = ErrorResponse
  >;

  /**
   * Updates the current state of the specified Dedicated capacity.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchAsync<
    DedicatedCapacity,
    PatchModel = DedicatedCapacityUpdateParameters,
    Response =
      | ArmResponse<DedicatedCapacity>
      | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = DedicatedCapacity> &
          Azure.Core.Foundations.RetryAfterHeader> & {
          @bodyRoot
          _: DedicatedCapacity;
        }),
    Error = ErrorResponse
  >;

  /**
   * Deletes the specified Dedicated capacity.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteWithoutOkAsync<
    DedicatedCapacity,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = ErrorResponse
  >;

  /**
   * Gets all the Dedicated capacities for the given resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  listByResourceGroup is ArmResourceListByParent<
    DedicatedCapacity,
    Response = ArmResponse<DedicatedCapacities>,
    Error = ErrorResponse
  >;

  /**
   * Lists all the Dedicated capacities for the given subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  list is ArmListBySubscription<
    DedicatedCapacity,
    Response = ArmResponse<DedicatedCapacities>,
    Error = ErrorResponse
  >;

  /**
   * Suspends operation of the specified dedicated capacity instance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  suspend is ArmResourceActionAsync<
    DedicatedCapacity,
    void,
    {
      @body body: void;
    },
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmLroLocationHeader<FinalResult = void>,
    Error = ErrorResponse
  >;

  /**
   * Resumes operation of the specified Dedicated capacity instance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  resume is ArmResourceActionAsync<
    DedicatedCapacity,
    void,
    {
      @body body: void;
    },
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmLroLocationHeader<FinalResult = void>,
    Error = ErrorResponse
  >;

  /**
   * Lists eligible SKUs for a PowerBI Dedicated resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @get
  @action("skus")
  listSkusForCapacity is ArmResourceActionSync<
    DedicatedCapacity,
    void,
    ArmResponse<SkuEnumerationForExistingResourceResult>,
    Error = ErrorResponse
  >;
}

@@maxLength(DedicatedCapacity.name, 63);
@@minLength(DedicatedCapacity.name, 3);
@@doc(
  DedicatedCapacity.name,
  "The name of the dedicated capacity. It must be a minimum of 3 characters, and a maximum of 63."
);
@@doc(
  DedicatedCapacity.properties,
  "Properties of the provision operation request."
);
@@doc(
  Capacities.create::parameters.resource,
  "Contains the information used to provision the Dedicated capacity."
);
@@doc(
  Capacities.update::parameters.properties,
  "Request object that contains the updated information for the capacity."
);
