import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace DataCollectionApi;
/**
 * Definition of ARM tracked top level resource.
 */
model DataCollectionRuleResource
  is Azure.ResourceManager.TrackedResource<DataCollectionRuleResourceProperties> {
  ...ResourceNameParameter<
    Resource = DataCollectionRuleResource,
    KeyName = "dataCollectionRuleName",
    SegmentName = "dataCollectionRules",
    NamePattern = ""
  >;

  /**
   * The kind of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  kind?: KnownDataCollectionRuleResourceKind;

  /**
   * The SKU of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  sku?: DataCollectionRuleResourceSku;

  /**
   * Managed service identity of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  identity?: DataCollectionRuleResourceIdentity;

  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  ...Azure.ResourceManager.Legacy.EntityTagProperty;
}

@armResourceOperations(#{ omitTags: true })
interface DataCollectionRuleResources {
  /**
   * Returns the specified data collection rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponseCommonV2 for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  @tag("DataCollectionRules")
  @summary("Returns the specified data collection rule.")
  get is ArmResourceRead<
    DataCollectionRuleResource,
    Error = ErrorResponseCommonV2
  >;

  /**
   * Creates or updates a data collection rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponseCommonV2 for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  @tag("DataCollectionRules")
  @summary("Creates or updates a data collection rule.")
  create is Azure.ResourceManager.Legacy.CreateOrReplaceSync<
    DataCollectionRuleResource,
    OptionalRequestBody = true,
    Error = ErrorResponseCommonV2
  >;

  /**
   * Updates part of a data collection rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponseCommonV2 for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  @patch(#{ implicitOptionality: false })
  @tag("DataCollectionRules")
  @summary("Updates part of a data collection rule.")
  update is Azure.ResourceManager.Legacy.CustomPatchSync<
    DataCollectionRuleResource,
    PatchModel = ResourceForUpdate,
    OptionalRequestBody = true,
    Error = ErrorResponseCommonV2
  >;

  /**
   * Deletes a data collection rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponseCommonV2 for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  @tag("DataCollectionRules")
  @summary("Deletes a data collection rule.")
  delete is ArmResourceDeleteSync<
    DataCollectionRuleResource,
    Parameters = {
      /**
       * If set to 'true' then all associations of this data collection rule will also be deleted
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing DataCollectionRuleResources.delete.deleteAssociations retains the deleteAssociations query parameter for DELETE operations; preserve wire compatibility."
      @query("deleteAssociations")
      deleteAssociations?: boolean = false;
    },
    Error = ErrorResponseCommonV2
  >;

  /**
   * Lists all data collection rules in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponseCommonV2 for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  @tag("DataCollectionRules")
  @summary("Lists all data collection rules in the specified resource group.")
  listByResourceGroup is ArmResourceListByParent<
    DataCollectionRuleResource,
    Error = ErrorResponseCommonV2
  >;

  /**
   * Lists all data collection rules in the specified subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponseCommonV2 for its error response."
  @tag("DataCollectionRules")
  @summary("Lists all data collection rules in the specified subscription.")
  listBySubscription is ArmListBySubscription<
    DataCollectionRuleResource,
    Error = ErrorResponseCommonV2
  >;

  /**
   * Lists associations for the specified data collection rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponseCommonV2 for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  @list
  @get
  @action("associations")
  @tag("DataCollectionRuleAssociations")
  @summary("Lists associations for the specified data collection rule.")
  listByRule is ArmResourceActionSync<
    DataCollectionRuleResource,
    void,
    ArmResponse<ResourceListResult<DataCollectionRuleAssociationProxyOnlyResource>>,
    Parameters = {
      /**
       * (Optional) The continuation token for paginated responses
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skipToken query parameter in the operation contract."
      @query("$skipToken")
      $skipToken?: string;

      /**
       * (Optional) The max number of items to return per page
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      $top?: int32;
    },
    Error = ErrorResponseCommonV2
  >;
}

@@doc(
  DataCollectionRuleResource.name,
  "The name of the data collection rule. The name is case insensitive."
);
@@doc(DataCollectionRuleResource.properties, "");
@@doc(DataCollectionRuleResources.create::parameters.resource, "The payload");
@@doc(DataCollectionRuleResources.update::parameters.properties, "The payload");
