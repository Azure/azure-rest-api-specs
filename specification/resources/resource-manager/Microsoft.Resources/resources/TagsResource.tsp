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
 * Wrapper resource for tags API requests and responses.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published TagsResource resource does not expose the standard ARM LIST operation."
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-duplicate-base-parameter" "For backward compatibility"
@singleton("default")
@extensionResource
model TagsResource is Azure.ResourceManager.ExtensionResource<Tags, false> {
  ...ResourceNameParameter<
    Resource = TagsResource,
    KeyName = "tag",
    SegmentName = "tags",
    NamePattern = ""
  >;
}

@armResourceOperations(#{ omitTags: true })
interface TagsResources {
  /**
   * Gets the entire set of tags on a resource or subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("Tags")
  @summary("Gets the entire set of tags on a resource or subscription.")
  getAtScope is Extension.Read<
    Extension.ScopeParameter,
    TagsResource,
    Error = CloudError
  >;

  /**
   * This operation allows adding or replacing the entire set of tags on the specified resource or subscription. The specified entity can have a maximum of 50 tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "Extension decorator for LRO options"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "For backward compatibility"
  @tag("Tags")
  @summary("Creates or updates the entire set of tags on a resource or subscription.")
  createOrUpdateAtScope is Extension.CreateOrReplaceAsync<
    Extension.ScopeParameter,
    TagsResource,
    Response =
      | ArmResourceUpdatedResponse<TagsResource>
      | ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = TagsResource> &
          Azure.Core.Foundations.RetryAfterHeader>,
    Error = CloudError
  >;

  /**
   * This operation allows replacing, merging or selectively deleting tags on the specified resource or subscription. The specified entity can have a maximum of 50 tags at the end of the operation. The 'replace' option replaces the entire set of existing tags with a new set. The 'merge' option allows adding tags with new names and updating the values of tags with existing names. The 'delete' option allows selectively deleting tags based on given names or name/value pairs.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-patch" "For backward compatibility"
  @tag("Tags")
  @summary("Selectively updates the set of tags on a resource or subscription.")
  @patch(#{ implicitOptionality: false })
  updateAtScope is Extension.CustomPatchAsync<
    Extension.ScopeParameter,
    TagsResource,
    PatchModel = TagsPatchResource,
    Error = CloudError
  >;

  /**
   * Deletes the entire set of tags on a resource or subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "For backward compatibility"
  @tag("Tags")
  @summary("Deletes the entire set of tags on a resource or subscription.")
  deleteAtScope is Extension.DeleteWithoutOkAsync<
    Extension.ScopeParameter,
    TagsResource,
    Response = ArmDeletedResponse | ArmDeleteAcceptedLroResponse,
    Error = CloudError
  >;
}

@@doc(TagsResource.name, "");
@@doc(TagsResource.properties, "The set of tags.");
@@doc(TagsResources.createOrUpdateAtScope::parameters.resource, "");
@@doc(TagsResources.updateAtScope::parameters.properties, "");
