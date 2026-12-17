import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;

namespace Microsoft.DevTestLab;
/**
 * A custom image.
 */
@parentResource(Lab)
model CustomImage is Azure.ResourceManager.ProxyResource<
  CustomImageProperties,
  false
> {
  ...ResourceNameParameter<
    Resource = CustomImage,
    KeyName = "customImageName",
    SegmentName = "customimages",
    NamePattern = ""
  >;
  ...Azure.ResourceManager.Foundations.ArmTagsProperty;

  /**
   * The geo-location where the resource lives
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "Day 0 Property"
  @visibility(Lifecycle.Create, Lifecycle.Read)
  location?: string;
}

@armResourceOperations
interface CustomImageOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,

        /** The name of the lab. */
        @path @segment("labs") labName: string,
      },
      KeysOf<ResourceNameParameter<
        Resource = CustomImage,
        KeyName = "name",
        SegmentName = "customimages",
        NamePattern = ""
      >>
    > {}

@armResourceOperations
interface CustomImages {
  /**
   * Get custom image.
   */
  get is CustomImageOps.Read<
    CustomImage,
    Parameters = {
      /**
       * Specify the $expand query. Example: 'properties($select=vm)'
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing CustomImages.get.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    }
  >;

  /**
   * Create or replace an existing custom image. This operation can take a while to complete.
   */
  createOrUpdate is CustomImageOps.CreateOrUpdateAsync<
    CustomImage,
    LroHeaders = ArmLroLocationHeader<FinalResult = CustomImage> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * Allows modifying tags of custom images. All other properties will be ignored.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-patch" "CustomImageFragment contains tags as expected by the patch operation."
  @patch(#{ implicitOptionality: false })
  update is CustomImageOps.CustomPatchSync<
    CustomImage,
    PatchModel = CustomImageFragment
  >;

  /**
   * Delete custom image. This operation can take a while to complete.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "For backward compatibility"
  delete is CustomImageOps.DeleteWithoutOkAsync<
    CustomImage,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse
  >;

  /**
   * List custom images in a given lab.
   */
  list is CustomImageOps.List<
    CustomImage,
    Parameters = {
      /**
       * Specify the $expand query. Example: 'properties($select=vm)'
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $expand query parameter in the operation contract."
      @query("$expand")
      $expand?: string;

      /**
       * The filter to apply to the operation. Example: '$filter=contains(name,'myName')
       */
      @query("$filter")
      $filter?: string;

      /**
       * The maximum number of resources to return from the operation. Example: '$top=10'
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      $top?: int32;

      /**
       * The ordering expression for the results, using OData notation. Example: '$orderby=name desc'
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
      @query("$orderby")
      $orderby?: string;
    },
    Response = ArmResponse<CustomImageList>
  >;
}

@@doc(CustomImage.name, "The name of the custom image.");
@@doc(CustomImage.properties, "The properties of the resource.");
@@doc(CustomImages.createOrUpdate::parameters.resource, "A custom image.");
@@doc(CustomImages.update::parameters.properties, "A custom image.");
