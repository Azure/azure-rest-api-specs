import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./NetworkSecurityPerimeter.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * The network security perimeter linkReference resource
 */
@featureFile(Features.networkSecurityPerimeter)
@parentResource(NetworkSecurityPerimeter)
model NspLinkReference
  is SecurityPerimeterProxyResourceInstance<NspLinkReferenceProperties> {
  /**
   * The name of the resource.
   */
  @visibility(Lifecycle.Read)
  @path
  @key("linkReferenceName")
  @segment("linkReferences")
  @pattern("(^[a-zA-Z0-9]+[a-zA-Z0-9_.-]*[a-zA-Z0-9_]+$)|(^[a-zA-Z0-9]$)")
  name: string;
}

@@doc(NspLinkReference.name, "The name of the resource");

@featureFile(Features.networkSecurityPerimeter)
@armResourceOperations(#{ omitTags: true })
interface NspLinkReferences {
  /**
   * Gets the specified NSP linkReference resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkSecurityPerimeterLinkReferences")
  get is ArmResourceRead<NspLinkReference, Error = CloudError>;

  /**
   * Deletes an NSP LinkReference resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NetworkSecurityPerimeterLinkReferences")
  delete is ArmResourceDeleteWithoutOkAsync<
    NspLinkReference,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Lists the NSP LinkReference resources in the specified network security perimeter.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkSecurityPerimeterLinkReferences")
  list is ArmResourceListByParent<
    NspLinkReference,
    Parameters = {
      /**
       * An optional query parameter which specifies the maximum number of records to be returned by the server.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @maxValue(20)
      @minValue(1)
      @query("$top")
      $top?: int32;

      /**
       * SkipToken is only used if a previous operation returned a partial result. If a previous response contains a nextLink element, the value of the nextLink element will include a skipToken parameter that specifies a starting point to use for subsequent calls.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skipToken query parameter in the operation contract."
      @query("$skipToken")
      $skipToken?: string;
    },
    Error = CloudError
  >;
}

@@maxLength(NspLinkReference.name, 80);
@@doc(NspLinkReference.name, "The name of the NSP linkReference.");
@@doc(
  NspLinkReference.properties,
  "Properties of the network security perimeter linkReference resource."
);
