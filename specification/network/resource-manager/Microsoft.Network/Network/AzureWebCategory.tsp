import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * Azure Web Category Resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
@featureFile(Features.azureWebCategory)
@subscriptionResource
model AzureWebCategory
  is ProxyResourceInstance<AzureWebCategoryPropertiesFormat> {
  /**
   * The name of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("name")
  @segment("azureWebCategories")
  name: string;
}

@featureFile(Features.azureWebCategory)
@armResourceOperations(#{ omitTags: true })
interface AzureWebCategories {
  /**
   * Gets the specified Azure Web Category.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("WebCategories")
  get is ArmResourceRead<
    AzureWebCategory,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Parameters = {
      /**
       * Expands resourceIds back referenced by the azureWebCategory resource.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing AzureWebCategories.get.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    },
    Error = CloudError
  >;

  /**
   * Gets all the Azure Web Categories in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("WebCategories")
  listBySubscription is ArmResourceListByParent<
    AzureWebCategory,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Response = AzureWebCategoryListResult,
    Error = CloudError
  >;
}

@@doc(AzureWebCategory.name, "The name of the azureWebCategory.");
@@doc(AzureWebCategory.properties, "Properties of the Azure Web Category.");
