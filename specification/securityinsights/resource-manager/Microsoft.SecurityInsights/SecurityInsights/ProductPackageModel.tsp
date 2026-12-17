import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./VirtualResource.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.SecurityInsights;
/**
 * Represents a Package in Azure Security Insights.
 */
model ProductPackageModel
  is Azure.ResourceManager.ProxyResource<ProductPackageProperties> {
  ...ResourceNameParameter<
    Resource = ProductPackageModel,
    KeyName = "packageId",
    SegmentName = "contentProductPackages",
    NamePattern = ""
  >;

  /**
   * Etag of the azure resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  etag?: string;
}

@armResourceOperations(#{ omitTags: true })
interface ProductPackageModels {
  /**
   * Gets a package by its identifier from the catalog.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ContentProductPackages")
  get is Extension.Read<
    OperationalInsights,
    ProductPackageModel,
    Error = CloudError
  >;

  /**
   * Gets all packages from the catalog.
   * Expandable properties:
   * - properties/installed
   * - properties/packagedContent
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ContentProductPackages")
  list is Extension.ListByTarget<
    OperationalInsights,
    ProductPackageModel,
    Parameters = {
      /**
       * Filters the results, based on a Boolean condition. Optional.
       */
      @query("$filter")
      $filter?: string;

      /**
       * Sorts the results. Optional.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
      @query("$orderby")
      $orderby?: string;

      /**
       * Returns only the first n results. Optional.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      $top?: int32;

      /**
       * Skiptoken is only used if a previous operation returned a partial result. If a previous response contains a nextLink element, the value of the nextLink element will include a skiptoken parameter that specifies a starting point to use for subsequent calls. Optional.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skipToken query parameter in the operation contract."
      @query("$skipToken")
      $skipToken?: string;

      /**
       * Searches for a substring in the response. Optional.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $search query parameter in the operation contract."
      @query("$search")
      $search?: string;
    },
    Response = ArmResponse<ProductPackageList>,
    Error = CloudError
  >;
}

@@doc(ProductPackageModel.name, "package Id");
@@doc(ProductPackageModel.properties, "package properties");
