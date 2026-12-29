import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Factory.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.DataFactory;
/**
 * Linked service resource type.
 */
@parentResource(Factory)
model LinkedServiceResource is Azure.ResourceManager.ProxyResource<
  LinkedService,
  false
> {
  ...ResourceNameParameter<
    Resource = LinkedServiceResource,
    KeyName = "linkedServiceName",
    SegmentName = "linkedservices",
    NamePattern = "^[A-Za-z0-9_][^<>*#.%&:\\\\+?/]*$"
  >;
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  ...Azure.ResourceManager.Legacy.EntityTagProperty;
}

@armResourceOperations(#{ omitTags: true })
interface LinkedServiceResources {
  /**
   * Gets a linked service.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("linkedServices")
  get is ArmResourceRead<
    LinkedServiceResource,
    Parameters = {
      /**
       * ETag of the linked service entity. Should only be specified for get. If the ETag matches the existing entity tag, or if * was provided, then no content will be returned.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header
      `If-None-Match`?: string;
    },
    Response = ArmResponse<LinkedServiceResource> | NotModifiedResponse,
    Error = CloudError
  >;

  /**
   * Creates or updates a linked service.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("linkedServices")
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    LinkedServiceResource,
    Parameters = {
      /**
       * ETag of the linkedService entity.  Should only be specified for update, for which it should match existing entity or can be * for unconditional update.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header
      `If-Match`?: string;
    },
    Response = ArmResourceUpdatedResponse<LinkedServiceResource>,
    Error = CloudError
  >;

  /**
   * Deletes a linked service.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("linkedServices")
  delete is ArmResourceDeleteSync<LinkedServiceResource, Error = CloudError>;

  /**
   * Lists linked services.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("linkedServices")
  listByFactory is ArmResourceListByParent<
    LinkedServiceResource,
    Response = ArmResponse<LinkedServiceListResponse>,
    Error = CloudError
  >;
}

@@maxLength(LinkedServiceResource.name, 260);
@@minLength(LinkedServiceResource.name, 1);
@@doc(LinkedServiceResource.name, "The linked service name.");
@@doc(LinkedServiceResource.properties, "Properties of linked service.");
@@doc(
  LinkedServiceResources.createOrUpdate::parameters.resource,
  "Linked service resource definition."
);
