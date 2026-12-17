import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Workspace.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.MachineLearningServices;
/**
 * Azure Resource Manager resource envelope.
 */
@parentResource(Workspace)
model FeaturestoreEntityContainer is Azure.ResourceManager.ProxyResource<
  FeaturestoreEntityContainerProperties,
  false
> {
  ...ResourceNameParameter<
    Resource = FeaturestoreEntityContainer,
    KeyName = "name",
    SegmentName = "featurestoreEntities",
    NamePattern = ""
  >;
}

alias FeaturestoreEntityContainersListParameters = {
  /**
   * Continuation token for pagination.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skip query parameter in the operation contract."
  @query("$skip")
  $skip?: string;

  /**
   * Comma-separated list of tag names (and optionally values). Example: tag1,tag2=value2
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing tags query parameter in the operation contract."
  @query("tags")
  tags?: string;

  /**
   * [ListViewType.ActiveOnly, ListViewType.ArchivedOnly, ListViewType.All]View type for including/excluding (for example) archived entities.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing listViewType query parameter in the operation contract."
  @query("listViewType")
  listViewType?: ListViewType = ListViewType.ActiveOnly;

  /**
   * page size
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing pageSize query parameter in the operation contract."
  @query("pageSize")
  pageSize?: int32 = 20;

  /**
   * name for the featurestore entity
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing name query parameter in the operation contract."
  @query("name")
  name?: string;

  /**
   * description for the featurestore entity
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing description query parameter in the operation contract."
  @query("description")
  description?: string;

  /**
   * createdBy user name
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing createdBy query parameter in the operation contract."
  @query("createdBy")
  createdBy?: string;
};

@armResourceOperations
interface FeaturestoreEntityContainers {
  /**
   * Get container.
   */
  @summary("Get container.")
  getEntity is ArmResourceRead<FeaturestoreEntityContainer>;

  /**
   * Create or update container.
   */
  @summary("Create or update container.")
  @Azure.Core.useFinalStateVia("original-uri")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    FeaturestoreEntityContainer,
    Response =
      | ArmResourceUpdatedResponse<FeaturestoreEntityContainer>
      | (ArmResourceCreatedResponse<
          FeaturestoreEntityContainer,
          ArmAsyncOperationHeader
        > &
          Azure.Core.Foundations.RetryAfterHeader & {
            /**
             * Timeout for the client to use when polling the asynchronous operation.
             */
            @header("x-ms-async-operation-timeout")
            timeout: duration;
          })
  >;

  /**
   * Delete container.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "Existing API returns additional response codes for LRO delete"
  @summary("Delete container.")
  delete is ArmResourceDeleteWithoutOkAsync<
    FeaturestoreEntityContainer,
    Response =
      | ArmDeletedResponse
      | (ArmDeleteAcceptedLroResponse & {
          /**
           * Timeout for the client to use when polling the asynchronous operation.
           */
          @header("x-ms-async-operation-timeout")
          timeout: duration;
        })
      | ArmDeletedNoContentResponse
  >;

  /**
   * List featurestore entity containers.
   */
  @summary("List featurestore entity containers.")
  list is ArmResourceListByParent<
    FeaturestoreEntityContainer,
    Parameters = FeaturestoreEntityContainersListParameters,
    Response = ArmResponse<FeaturestoreEntityContainerResourceArmPaginatedResult>
  >;
}

@@doc(
  FeaturestoreEntityContainer.name,
  "Container name. This is case-sensitive."
);
@@doc(
  FeaturestoreEntityContainer.properties,
  "[Required] Additional attributes of the entity."
);
@@doc(
  FeaturestoreEntityContainers.createOrUpdate::parameters.resource,
  "Container entity to create or update."
);
