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
 * The Network Security Perimeter resource
 */
@featureFile(Features.networkSecurityPerimeter)
model NetworkSecurityPerimeter
  is SecurityPerimeterTrackedResourceInstance<NetworkSecurityPerimeterProperties> {
  /**
   * The name of the resource.
   */
  @visibility(Lifecycle.Read)
  @path
  @key("networkSecurityPerimeterName")
  @segment("networkSecurityPerimeters")
  @pattern("(^[a-zA-Z0-9]+[a-zA-Z0-9_.-]*[a-zA-Z0-9_]+$)|(^[a-zA-Z0-9]$)")
  name: string;
}

@@doc(NetworkSecurityPerimeter.name, "The name of the resource");

@featureFile(Features.networkSecurityPerimeter)
@armResourceOperations
interface NetworkSecurityPerimeters {
  /**
   * Gets the specified network security perimeter by the name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<NetworkSecurityPerimeter, Error = CloudError>;

  /**
   * Creates or updates a Network Security Perimeter.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @removed(Versions.v2026_07_01)
  @renamedFrom(Versions.v2026_07_01, "createOrUpdate")
  @sharedRoute
  createOrUpdateSync is ArmResourceCreateOrReplaceSync<
    NetworkSecurityPerimeter,
    Error = CloudError
  >;

  /**
   * Creates or updates a Network Security Perimeter.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "The service returns 202 Accepted because perimeter creation is asynchronous when business continuity and disaster recovery is enabled for the subscription."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "The service includes the network security perimeter in its 202 Accepted response."
  @added(Versions.v2026_07_01)
  @sharedRoute
  @Azure.Core.useFinalStateVia("azure-async-operation")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    NetworkSecurityPerimeter,
    Response =
      | ArmResourceUpdatedResponse<NetworkSecurityPerimeter>
      | ArmResourceCreatedSyncResponse<NetworkSecurityPerimeter>
      | {
          ...ArmAcceptedLroResponse<
            "Network security perimeter creation accepted.",
            ArmAsyncOperationHeader<FinalResult = NetworkSecurityPerimeter> &
              Azure.Core.Foundations.RetryAfterHeader
          >;

          /**
           * The URL where the status of the long-running operation can be checked.
           */
          @header("Location")
          location?: string;

          /**
           * The network security perimeter being created.
           */
          @bodyRoot
          body: NetworkSecurityPerimeter;
        },
    Error = CloudError
  >;

  /**
   * Patch Tags for a Network Security Perimeter.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @patch(#{ implicitOptionality: false })
  patch is ArmCustomPatchSync<
    NetworkSecurityPerimeter,
    PatchModel = UpdateTagsRequest,
    Error = CloudError
  >;

  /**
   * Deletes a network security perimeter.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteWithoutOkAsync<
    NetworkSecurityPerimeter,
    Parameters = {
      /**
       * Deletes the resource even if it contains any child associations.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing NetworkSecurityPerimeters.delete.forceDeletion retains the forceDeletion query parameter for DELETE operations; preserve wire compatibility."
      @query("forceDeletion")
      forceDeletion?: boolean;
    },
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse<ArmAsyncOperationHeader &
          Azure.Core.Foundations.RetryAfterHeader>
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * List network security perimeters in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is ArmResourceListByParent<
    NetworkSecurityPerimeter,
    Parameters = {
      /**
       * An optional query parameter which specifies the maximum number of records to be returned by the server.
       */
      @maxValue(20)
      @minValue(1)
      @query("$top")
      $top?: int32;

      /**
       * SkipToken is only used if a previous operation returned a partial result. If a previous response contains a nextLink element, the value of the nextLink element will include a skipToken parameter that specifies a starting point to use for subsequent calls.
       */
      @query("$skipToken")
      $skipToken?: string;
    },
    Error = CloudError
  >;

  /**
   * List all network security perimeters in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listBySubscription is ArmListBySubscriptionWithResourceName<
    NetworkSecurityPerimeter,
    OverrideResourceName = "NetworkSecurityPerimeter",
    Parameters = {
      /**
       * An optional query parameter which specifies the maximum number of records to be returned by the server.
       */
      @maxValue(20)
      @minValue(1)
      @query("$top")
      $top?: int32;

      /**
       * SkipToken is only used if a previous operation returned a partial result. If a previous response contains a nextLink element, the value of the nextLink element will include a skipToken parameter that specifies a starting point to use for subsequent calls.
       */
      @query("$skipToken")
      $skipToken?: string;
    },
    Error = CloudError
  >;
}

@@maxLength(NetworkSecurityPerimeter.name, 80);
@@doc(
  NetworkSecurityPerimeter.name,
  "The name of the network security perimeter."
);
@@doc(
  NetworkSecurityPerimeter.properties,
  "The network security perimeter properties"
);
@@doc(
  NetworkSecurityPerimeters.createOrUpdateSync::parameters.resource,
  "Parameter supplied to create or update the network security perimeter."
);
@@doc(
  NetworkSecurityPerimeters.createOrUpdate::parameters.resource,
  "Parameter supplied to create or update the network security perimeter."
);
@@doc(
  NetworkSecurityPerimeters.patch::parameters.properties,
  "Parameter supplied to the network security perimeter."
);
