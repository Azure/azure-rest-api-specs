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

@armResourceOperations
interface DeletedResourcesDefinitions {
  /**
   * Get deleted resource.
   */
  get is ArmResourceRead<DeletedResourcesDefinition>;

  /**
   * List deleted resources in a resource group.
   */
  list is ArmResourceListByParent<
    DeletedResourcesDefinition,
    Response = ArmResponse<DeletedResourcesListResult>
  >;

  /**
   * List deleted resources in a subscription.
   */
  deletedResourcesBySubscriptionIdList is ArmListBySubscription<
    DeletedResourcesDefinition,
    Response = ArmResponse<DeletedResourcesListResult>
  >;

  /**
   * Permanently purges a soft-deleted resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "Purge contract implemented by ARM: 200 when purged synchronously, 202 with Location and Retry-After when accepted for asynchronous purge, 204 when there is nothing to purge."
  purge is ArmResourceActionAsync<
    DeletedResourcesDefinition,
    void,
    OkResponse | NoContentResponse,
    LroHeaders = ArmLroLocationHeader & Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * Recovers soft deleted resource.
   */
  undelete is ArmResourceActionAsync<
    DeletedResourcesDefinition,
    void,
    ArmResponse<DeletedResourceUndeleteResult>,
    LroHeaders = ArmLroLocationHeader<FinalResult = DeletedResourceUndeleteResult> &
      Azure.Core.Foundations.RetryAfterHeader
  >;
}

/** Status of a deleted resource undelete (recovery) operation. */
union DeletedResourceUndeleteStatus {
  string,

  /** The operation has been accepted and is in progress. */
  Accepted: "Accepted",

  /** The operation completed successfully. */
  Succeeded: "Succeeded",

  /** The operation failed. */
  Failed: "Failed",

  /** The operation was canceled. */
  Canceled: "Canceled",
}

/** Result of a deleted resource undelete (recovery) operation. */
model DeletedResourceUndeleteResult {
  /** The fully qualified ID of the resource being recovered. */
  id: Azure.Core.armResourceIdentifier;

  /** The status of the undelete operation. */
  status: DeletedResourceUndeleteStatus;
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
