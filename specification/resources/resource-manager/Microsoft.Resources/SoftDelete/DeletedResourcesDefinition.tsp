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
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  @operationId("DeletedResources_Get")
  get is ArmResourceRead<DeletedResourcesDefinition>;

  /**
   * Get deleted resources by resource group name
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  @operationId("DeletedResourcesByResourceGroupName_List")
  list is ArmResourceListByParent<
    DeletedResourcesDefinition,
    Response = ArmResponse<DeletedResourcesListResult>
  >;

  /**
   * Get deleted resources by subscription id
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  @operationId("DeletedResourcesBySubscriptionId_List")
  deletedResourcesBySubscriptionIdList is ArmListBySubscription<
    DeletedResourcesDefinition,
    Response = ArmResponse<DeletedResourcesListResult>
  >;

  /**
   * Deletes soft deleted resource.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  @operationId("DeletedResource_Purge")
  purge is ArmResourceActionSync<DeletedResourcesDefinition, void, OkResponse>;

  /**
   * Recovers soft deleted resource.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  @operationId("DeletedResource_Undelete")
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
#suppress "@azure-tools/typespec-azure-core/friendly-name" "Pinning the original hand-written list-result model name to avoid a breaking rename."
@friendlyName("DeletedResourcesListResult")
model DeletedResourcesListResult {
  @doc("The DeletedResourcesDefinition items on this page")
  @pageItems
  value?: DeletedResourcesDefinition[];

  @doc("The link to the next page of items")
  @TypeSpec.Versioning.typeChangedFrom(Versions.v2026_10_01_preview, string)
  @nextLink
  nextLink?: url;
}
