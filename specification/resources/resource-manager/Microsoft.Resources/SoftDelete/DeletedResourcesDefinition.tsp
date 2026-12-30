import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Resources;
/**
 * Deleted Resource information.
 */
model DeletedResourcesDefinition
  is Azure.ResourceManager.ProxyResource<DeletedResourcesProperties> {
  ...ResourceNameParameter<
    Resource = DeletedResourcesDefinition,
    KeyName = "deletedResourceId",
    SegmentName = "deletedResources",
    NamePattern = ""
  >;
}

/**
 * Retry-After header typed as string to preserve parity with the shipped 2025-03-01 contract.
 */
model RetryAfterStringHeader {
  /**
   * The Retry-After header can indicate how long the client should wait before polling the operation status.
   */
  @header("Retry-After")
  retryAfter?: string;
}

@armResourceOperations
interface DeletedResourcesDefinitions {
  /**
   * Get deleted resource.
   */
  get is ArmResourceRead<DeletedResourcesDefinition>;

  /**
   * Get deleted resources by resource group name
   */
  list is ArmResourceListByParent<
    DeletedResourcesDefinition,
    Response = ArmResponse<DeletedResourcesListResult>
  >;

  /**
   * Get deleted resources by subscription id
   */
  deletedResourcesBySubscriptionIdList is ArmListBySubscription<
    DeletedResourcesDefinition,
    Response = ArmResponse<DeletedResourcesListResult>
  >;

  /**
   * Deletes soft deleted resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "Purge contract implemented by ARM: 200 when purged synchronously, 202 with Location when purged asynchronously, 204 when not found."
  purge is ArmResourceActionAsync<
    DeletedResourcesDefinition,
    void,
    OkResponse | NoContentResponse,
    LroHeaders = ArmLroLocationHeader & Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * Recovers soft deleted resource.
   */
  undelete is ArmResourceActionNoResponseContentAsync<
    DeletedResourcesDefinition,
    void,
    LroHeaders = ArmCombinedLroHeaders<
      StatusMonitor = ArmOperationStatus,
      PollingUrlValue = string
    > &
      RetryAfterStringHeader
  >;
}

@@doc(DeletedResourcesDefinition.name, "The deleted resource id.");
@@doc(DeletedResourcesDefinition.properties, "Deleted Resource properties");

/**
 * The response of a DeletedResourcesDefinition list operation.
 */
model DeletedResourcesListResult {
  @doc("The DeletedResourcesDefinition items on this page")
  @pageItems
  value?: DeletedResourcesDefinition[];

  @doc("The link to the next page of items")
  @TypeSpec.Versioning.typeChangedFrom(Versions.v2026_10_01_preview, string)
  @nextLink
  nextLink?: url;
}
