import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./GalleryImage.tsp";

using TypeSpec.Rest;
using Versioning;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Common;

namespace ComputeGallery;
/**
 * Specifies information about the gallery image version that you want to create or update.
 */
@parentResource(GalleryImage)
model GalleryImageVersion
  is Azure.ResourceManager.TrackedResource<GalleryImageVersionProperties> {
  ...ResourceNameParameter<
    Resource = GalleryImageVersion,
    KeyName = "galleryImageVersionName",
    SegmentName = "versions",
    NamePattern = ""
  >;
}

@armResourceOperations
interface GalleryImageVersions {
  /**
   * Retrieves information about a gallery image version.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ComputeResourceRead<
    GalleryImageVersion,
    Parameters = {
      /**
       * The expand expression to apply on the operation.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing GalleryImageVersions.get.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: ReplicationStatusTypes;
    }
  >;

  /**
   * Create or update a gallery image version.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "For backward compatibility"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "For backward compatibility"
  createOrUpdate is ComputeResourceCreateOrReplaceAsync<
    GalleryImageVersion,
    Response =
      | ArmResourceUpdatedResponse<GalleryImageVersion>
      | ArmResourceCreatedResponse<
          GalleryImageVersion,
          ArmLroLocationHeader<FinalResult = GalleryImageVersion> &
            Azure.Core.Foundations.RetryAfterHeader
        >
      | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = GalleryImageVersion> &
          Azure.Core.Foundations.RetryAfterHeader> & {
          @bodyRoot
          _: GalleryImageVersion;
        })
  >;

  /**
   * Update a gallery image version.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @patch(#{ implicitOptionality: false })
  update is ComputeCustomPatchAsync<
    GalleryImageVersion,
    PatchModel = GalleryImageVersionUpdate,
    Response = ArmResponse<GalleryImageVersion> &
      ArmLroLocationHeader<FinalResult = GalleryImageVersion> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * Delete a gallery image version.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "For backward compatibility"
  delete is ComputeResourceDeleteAsync<
    GalleryImageVersion,
    Parameters = {
      /**
       * Specifies whether to bypass the gallery's soft-delete policy and permanently delete the gallery image version. If true, the version is not retained in the recycle bin and cannot be restored. If false or omitted, the version is soft-deleted when the gallery's soft-delete policy is enabled and permanently deleted when the policy is disabled.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing GalleryImageVersions.delete.bypassSoftDelete retains the bypassSoftDelete query parameter for DELETE operations; preserve wire compatibility."
      @added(Versions.v2026_03_03)
      @query("bypassSoftDelete")
      bypassSoftDelete?: boolean;
    },
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse
  >;

  /**
   * List gallery image versions in a gallery image definition.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByGalleryImage is ComputeResourceListByParent<
    GalleryImageVersion,
    Response = ArmResponse<GalleryImageVersionList>
  >;
}

@@doc(
  GalleryImageVersion.name,
  "The name of the gallery image version to be retrieved."
);
@@doc(
  GalleryImageVersion.properties,
  "Describes the properties of a gallery image version."
);
@@doc(
  GalleryImageVersions.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update gallery image version operation."
);
@@doc(
  GalleryImageVersions.update::parameters.properties,
  "Parameters supplied to the update gallery image version operation."
);
