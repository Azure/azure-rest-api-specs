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
 * The network security perimeter profile resource
 */
@featureFile(Features.networkSecurityPerimeter)
@parentResource(NetworkSecurityPerimeter)
model NspProfile
  is SecurityPerimeterProxyResourceInstance<NspProfileProperties> {
  /**
   * The name of the resource.
   */
  @visibility(Lifecycle.Read)
  @path
  @key("profileName")
  @segment("profiles")
  @pattern("(^[a-zA-Z0-9]+[a-zA-Z0-9_.-]*[a-zA-Z0-9_]+$)|(^[a-zA-Z0-9]$)")
  name: string;
}

@@doc(NspProfile.name, "The name of the resource");

@featureFile(Features.networkSecurityPerimeter)
@armResourceOperations(#{ omitTags: true })
interface NspProfiles {
  /**
   * Gets the specified NSP profile.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkSecurityPerimeterProfiles")
  get is ArmResourceRead<NspProfile, Error = CloudError>;

  /**
   * Creates or updates a network profile.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkSecurityPerimeterProfiles")
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    NspProfile,
    Error = CloudError
  >;

  /**
   * Deletes an NSP profile.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkSecurityPerimeterProfiles")
  delete is ArmResourceDeleteSync<NspProfile, Error = CloudError>;

  /**
   * Lists the NSP profiles in the specified network security perimeter.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkSecurityPerimeterProfiles")
  list is ArmResourceListByParent<
    NspProfile,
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

@@maxLength(NspProfile.name, 80);
@@doc(NspProfile.name, "The name of the NSP profile.");
@@doc(
  NspProfile.properties,
  "Properties of the network security perimeter profile"
);
@@doc(
  NspProfiles.createOrUpdate::parameters.resource,
  "Parameters that hold the NspProfile resource to be created/updated."
);
