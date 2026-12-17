import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./NspProfile.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * The NSP access rule resource
 */
@featureFile(Features.networkSecurityPerimeter)
@parentResource(NspProfile)
model NspAccessRule
  is SecurityPerimeterProxyResourceInstance<NspAccessRuleProperties> {
  /**
   * The name of the resource.
   */
  @visibility(Lifecycle.Read)
  @path
  @key("accessRuleName")
  @segment("accessRules")
  @pattern("(^[a-zA-Z0-9]+[a-zA-Z0-9_.-]*[a-zA-Z0-9_]+$)|(^[a-zA-Z0-9]$)")
  name: string;
}

@@doc(NspAccessRule.name, "The name of the resource");

@featureFile(Features.networkSecurityPerimeter)
@armResourceOperations(#{ omitTags: true })
interface NspAccessRules {
  /**
   * Gets the specified NSP access rule by name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkSecurityPerimeterAccessRules")
  get is ArmResourceRead<NspAccessRule, Error = CloudError>;

  /**
   * Creates or updates a network access rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkSecurityPerimeterAccessRules")
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    NspAccessRule,
    Error = CloudError
  >;

  /**
   * Deletes an NSP access rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkSecurityPerimeterAccessRules")
  delete is ArmResourceDeleteSync<NspAccessRule, Error = CloudError>;

  /**
   * Lists the NSP access rules in the specified NSP profile.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkSecurityPerimeterAccessRules")
  list is ArmResourceListByParent<
    NspAccessRule,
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

  /**
   * Reconcile NSP access rules
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-model-request-body" "Back compat: Existing reconcile retains its request-body shape; preserve wire compatibility."
  @tag("NetworkSecurityPerimeterAccessRules")
  reconcile is ArmResourceActionSync<
    NspAccessRule,
    unknown,
    ArmResponse<unknown>,
    Error = CloudError
  >;
}

@@maxLength(NspAccessRule.name, 80);
@@doc(NspAccessRule.name, "The name of the NSP access rule.");
@@doc(NspAccessRule.properties, "Properties of the NSP access rule.");
@@doc(
  NspAccessRules.createOrUpdate::parameters.resource,
  "Parameters that hold the NspAccessRule resource to be created/updated."
);
@@doc(
  NspAccessRules.reconcile::parameters.body,
  "Parameters for NSP access rule reconcile"
);
