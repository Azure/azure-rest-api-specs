import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Gallery.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Common;

namespace ComputeGallery;
/**
 * Specifies information about the gallery Application Definition that you want to create or update.
 */
@parentResource(Gallery)
model GalleryApplication
  is Azure.ResourceManager.TrackedResource<GalleryApplicationProperties> {
  ...ResourceNameParameter<
    Resource = GalleryApplication,
    KeyName = "galleryApplicationName",
    SegmentName = "applications",
    NamePattern = ""
  >;
}

@armResourceOperations
interface GalleryApplications {
  /**
   * Retrieves information about a gallery Application Definition.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ComputeResourceRead<GalleryApplication>;

  /**
   * Create or update a gallery Application Definition.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "For backward compatibility"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "For backward compatibility"
  createOrUpdate is ComputeResourceCreateOrReplaceAsync<
    GalleryApplication,
    Response =
      | ArmResourceUpdatedResponse<GalleryApplication>
      | ArmResourceCreatedResponse<
          GalleryApplication,
          ArmLroLocationHeader<FinalResult = GalleryApplication> &
            Azure.Core.Foundations.RetryAfterHeader
        >
      | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = GalleryApplication> &
          Azure.Core.Foundations.RetryAfterHeader> & {
          @bodyRoot
          _: GalleryApplication;
        })
  >;

  /**
   * Update a gallery Application Definition.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @patch(#{ implicitOptionality: false })
  update is ComputeCustomPatchAsync<
    GalleryApplication,
    PatchModel = GalleryApplicationUpdate,
    Response = ArmResponse<GalleryApplication> &
      ArmLroLocationHeader<FinalResult = GalleryApplication> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * Delete a gallery Application.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "For backward compatibility"
  delete is ComputeResourceDeleteAsync<
    GalleryApplication,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse
  >;

  /**
   * List gallery Application Definitions in a gallery.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByGallery is ComputeResourceListByParent<
    GalleryApplication,
    Response = ArmResponse<GalleryApplicationList>
  >;
}

@@doc(
  GalleryApplication.name,
  "The name of the gallery Application Definition to be retrieved."
);
@@doc(
  GalleryApplication.properties,
  "Describes the properties of a gallery Application Definition."
);
@@doc(
  GalleryApplications.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update gallery Application operation."
);
@@doc(
  GalleryApplications.update::parameters.properties,
  "Parameters supplied to the update gallery Application operation."
);
