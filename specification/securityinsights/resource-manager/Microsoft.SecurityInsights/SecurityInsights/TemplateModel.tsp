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
 * Template resource definition.
 */
model TemplateModel is Azure.ResourceManager.ProxyResource<TemplateProperties> {
  ...ResourceNameParameter<
    Resource = TemplateModel,
    KeyName = "templateId",
    SegmentName = "contentTemplates",
    NamePattern = ""
  >;

  /**
   * Etag of the azure resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  etag?: string;
}

@armResourceOperations(#{ omitTags: true })
interface TemplateModels {
  /**
   * Gets a template byt its identifier.
   * Expandable properties:
   * - properties/mainTemplate
   * - properties/dependantTemplates
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ContentTemplates")
  get is Extension.Read<OperationalInsights, TemplateModel, Error = CloudError>;

  /**
   * Install a template.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ContentTemplates")
  install is Extension.CreateOrReplaceSync<
    OperationalInsights,
    TemplateModel,
    Error = CloudError
  >;

  /**
   * Delete an installed template.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ContentTemplates")
  delete is Extension.DeleteSync<
    OperationalInsights,
    TemplateModel,
    Error = CloudError
  >;

  /**
   * Gets all installed templates.
   * Expandable properties:
   * - properties/mainTemplate
   * - properties/dependantTemplates
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ContentTemplates")
  list is Extension.ListByTarget<
    OperationalInsights,
    TemplateModel,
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
       * Expands the object with optional fiends that are not included by default. Optional.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $expand query parameter in the operation contract."
      @query("$expand")
      $expand?: string;

      /**
       * Searches for a substring in the response. Optional.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $search query parameter in the operation contract."
      @query("$search")
      $search?: string;

      /**
       * Instructs the server to return only object count without actual body. Optional.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $count query parameter in the operation contract."
      @query("$count")
      $count?: boolean;

      /**
       * Returns only the first n results. Optional.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      $top?: int32;

      /**
       * Used to skip n elements in the OData query (offset). Returns a nextLink to the next page of results if there are any left.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skip query parameter in the operation contract."
      @query("$skip")
      $skip?: int32;

      /**
       * Skiptoken is only used if a previous operation returned a partial result. If a previous response contains a nextLink element, the value of the nextLink element will include a skiptoken parameter that specifies a starting point to use for subsequent calls. Optional.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skipToken query parameter in the operation contract."
      @query("$skipToken")
      $skipToken?: string;
    },
    Response = ArmResponse<TemplateList>,
    Error = CloudError
  >;
}

@@doc(TemplateModel.name, "template Id");
@@doc(TemplateModel.properties, "template properties");
@@doc(
  TemplateModels.install::parameters.resource,
  "Template installation properties"
);
