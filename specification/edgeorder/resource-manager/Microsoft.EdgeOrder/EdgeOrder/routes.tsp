// FIXME: Operations in this file are not detected as a resource operation, please confirm the conversion result manually

import "@azure-tools/typespec-azure-core";
import "@typespec/rest";
import "./models.tsp";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using TypeSpec.OpenAPI;

namespace Microsoft.EdgeOrder;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface ProductsAndConfigurationsOperationGroup {
  /**
   * List configurations for the given product family, product line and product for the given subscription.
   */
  @autoRoute
  @list
  listConfigurations is ArmProviderActionSync<
    Request = ConfigurationsRequest,
    Response = Configurations,
    Scope = SubscriptionActionScope,
    Parameters = {
      /**
       * $skipToken is supported on list of configurations, which provides the next page in the list of configurations.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listConfigurations POST contract uses $skipToken in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skipToken query parameter in the operation contract."
      @query("$skipToken")
      $skipToken?: string;
    }
  >;
  /**
   * List product families for the given subscription.
   */
  @autoRoute
  @list
  listProductFamilies is ArmProviderActionSync<
    Request = ProductFamiliesRequest,
    Response = ProductFamilies,
    Scope = SubscriptionActionScope,
    Parameters = {
      /**
       * $expand is supported on configurations parameter for product, which provides details on the configurations for the product.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listProductFamilies POST contract uses $expand in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $expand query parameter in the operation contract."
      @query("$expand")
      $expand?: string;

      /**
       * $skipToken is supported on list of product families, which provides the next page in the list of product families.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listProductFamilies POST contract uses $skipToken in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skipToken query parameter in the operation contract."
      @query("$skipToken")
      $skipToken?: string;
    }
  >;
  /**
   * List product families metadata for the given subscription.
   */
  @autoRoute
  @action("productFamiliesMetadata")
  @list
  listProductFamiliesMetadata is ArmProviderActionSync<
    Response = ProductFamiliesMetadata,
    Scope = SubscriptionActionScope,
    Parameters = {
      /**
       * $skipToken is supported on list of product families metadata, which provides the next page in the list of product families metadata.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listProductFamiliesMetadata POST contract uses $skipToken in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skipToken query parameter in the operation contract."
      @query("$skipToken")
      $skipToken?: string;
    }
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface OrdersOperationGroup {
  /**
   * List orders at subscription level.
   */
  @autoRoute
  @get
  @action("orders")
  @list
  listBySubscription is ArmProviderActionSync<
    Response = OrderResourceList,
    Scope = SubscriptionActionScope,
    Parameters = {
      /**
       * $skipToken is supported on Get list of orders, which provides the next page in the list of orders.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skipToken query parameter in the operation contract."
      @query("$skipToken")
      $skipToken?: string;

      /**
       * $top is supported on fetching list of resources. $top=10 means that the first 10 items in the list will be returned to the API caller.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      $top?: int32;
    }
  >;
  /**
   * List orders at resource group level.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.EdgeOrder/orders")
  @get
  @list
  listByResourceGroup(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ResourceGroupParameter,

    /**
     * $skipToken is supported on Get list of orders, which provides the next page in the list of orders.
     */
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skipToken query parameter in the operation contract."
    @query("$skipToken")
    $skipToken?: string,

    /**
     * $top is supported on fetching list of resources. $top=10 means that the first 10 items in the list will be returned to the API caller.
     */
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
    @query("$top")
    $top?: int32,
  ): ArmResponse<OrderResourceList> | ErrorResponse;
}
@@doc(
  ProductsAndConfigurationsOperationGroup.listConfigurations::parameters.body,
  "Filters for showing the configurations."
);
@@doc(
  ProductsAndConfigurationsOperationGroup.listProductFamilies::parameters.body,
  "Filters for showing the product families."
);
