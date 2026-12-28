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
 * The source user image virtual hard disk. The virtual hard disk will be copied before being attached to the virtual machine. If SourceImage is provided, the destination virtual hard drive must not exist.
 */
model Image is Azure.ResourceManager.TrackedResource<ImageProperties> {
  ...ResourceNameParameter<
    Resource = Image,
    KeyName = "imageName",
    SegmentName = "images",
    NamePattern = ""
  >;

  /**
   * The extended location of the Image.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property"
  extendedLocation?: ExtendedLocation;
}

@armResourceOperations
interface Images {
  /**
   * Gets an image.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ComputeResourceRead<
    Image,
    Parameters = {
      /**
       * The expand expression to apply on the operation.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing Images.get.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    }
  >;

  /**
   * Create or update an image.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createOrUpdate is ComputeResourceCreateOrReplaceAsync<
    Image,
    LroHeaders = ArmLroLocationHeader<FinalResult = Image> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * Update an image.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @patch(#{ implicitOptionality: false })
  update is ComputeCustomPatchAsync<
    Image,
    ImageUpdate,
    Response =
      | ArmResponse<Image>
      | ArmResourceCreatedResponse<
          Image,
          LroHeaders = ArmLroLocationHeader<FinalResult = Image> &
            Azure.Core.Foundations.RetryAfterHeader
        >
  >;

  /**
   * Deletes an Image.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "deprecated" "For backward compatibility"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "For backward compatibility"
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "For backward compatibility"
  delete is ComputeResourceDeleteAsync<Image>;

  /**
   * Gets the list of images under a resource group. Use nextLink property in the response to get the next page of Images. Do this till nextLink is null to fetch all the Images.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByResourceGroup is ComputeResourceListByParent<
    Image,
    Response = ImageListResult
  >;

  /**
   * Gets the list of Images in the subscription. Use nextLink property in the response to get the next page of Images. Do this till nextLink is null to fetch all the Images.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is ComputeListBySubscription<Image, Response = ImageListResult>;
}

@@doc(Image.name, "The name of the image.");
@@doc(Image.properties, "Describes the properties of an Image.");
@@doc(
  Images.createOrUpdate::parameters.resource,
  "Parameters supplied to the Create Image operation."
);
@@doc(
  Images.update::parameters.properties,
  "Parameters supplied to the Update Image operation."
);
