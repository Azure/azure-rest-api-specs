import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./FeaturesetContainer.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.MachineLearningServices;
/**
 * Azure Resource Manager resource envelope.
 */
@parentResource(FeaturesetContainer)
model FeaturesetVersion is Azure.ResourceManager.ProxyResource<
  FeaturesetVersionProperties,
  false
> {
  ...ResourceNameParameter<
    Resource = FeaturesetVersion,
    KeyName = "version",
    SegmentName = "versions",
    NamePattern = ""
  >;
}

alias FeaturesetVersionsListParameters = {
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
   * name for the featureset version
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing versionName query parameter in the operation contract."
  @query("versionName")
  versionName?: string;

  /**
   * featureset version
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing version query parameter in the operation contract."
  @query("version")
  version?: string;

  /**
   * description for the feature set version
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

  /**
   * Specifies the featurestore stage
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing stage query parameter in the operation contract."
  @query("stage")
  stage?: string;
};

@armResourceOperations
interface FeaturesetVersions {
  /**
   * Get version.
   */
  @summary("Get version.")
  get is ArmResourceRead<FeaturesetVersion>;

  /**
   * Create or update version.
   */
  @summary("Create or update version.")
  @Azure.Core.useFinalStateVia("original-uri")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    FeaturesetVersion,
    Response =
      | ArmResourceUpdatedResponse<FeaturesetVersion>
      | (ArmResourceCreatedResponse<
          FeaturesetVersion,
          LroHeaders = ArmAsyncOperationHeader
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
   * Delete version.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "Existing API returns additional response codes for LRO delete"
  @summary("Delete version.")
  delete is ArmResourceDeleteWithoutOkAsync<
    FeaturesetVersion,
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
   * List versions.
   */
  @summary("List versions.")
  list is ArmResourceListByParent<
    FeaturesetVersion,
    Parameters = FeaturesetVersionsListParameters,
    Response = ArmResponse<FeaturesetVersionResourceArmPaginatedResult>
  >;

  /**
   * Backfill.
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  @summary("Backfill.")
  backfill is ArmResourceActionAsync<
    FeaturesetVersion,
    FeaturesetVersionBackfillRequest,
    FeaturesetVersionBackfillResponse
  >;
}

@@doc(FeaturesetVersion.name, "Version identifier. This is case-sensitive.");
@@doc(
  FeaturesetVersion.properties,
  "[Required] Additional attributes of the entity."
);
@@doc(
  FeaturesetVersions.createOrUpdate::parameters.resource,
  "Version entity to create or update."
);
@@doc(
  FeaturesetVersions.backfill::parameters.body,
  "Feature set version backfill request entity."
);
