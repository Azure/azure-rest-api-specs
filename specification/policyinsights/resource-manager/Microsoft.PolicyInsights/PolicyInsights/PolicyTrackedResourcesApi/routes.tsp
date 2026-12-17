// FIXME: Operations in this file are not detected as a resource operation, please confirm the conversion result manually

import "@azure-tools/typespec-azure-core";
import "@typespec/rest";
import "./models.tsp";
import "@azure-tools/typespec-azure-resource-manager";
using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using PolicyInsightsCommon;
namespace PolicyTrackedResourcesApi;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface PolicyTrackedResourcesOperationGroup {
  /**
   * Queries policy tracked resources under the management group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/providers/{managementGroupsNamespace}/managementGroups/{managementGroupName}/providers/Microsoft.PolicyInsights/policyTrackedResources/{policyTrackedResourcesResource}/queryResults")
  @list
  @post
  listQueryResultsForManagementGroup(
    ...ApiVersionParameter,

    /**
     * The namespace for Microsoft Management RP; only "Microsoft.Management" is allowed.
     */
    @path
    managementGroupsNamespace: "Microsoft.Management",

    /**
     * Management group name.
     */
    @path
    managementGroupName: string,

    /**
     * The name of the virtual resource under PolicyTrackedResources resource type; only "default" is allowed.
     */
    @path
    policyTrackedResourcesResource: PolicyTrackedResourcesResourceType,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $top in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,
  ): PolicyTrackedResourcesQueryResults | QueryFailure;
  /**
   * Queries policy tracked resources under the subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @autoRoute
  @list
  @action("queryResults")
  listQueryResultsForSubscription is ArmProviderActionSync<
    Response = PolicyTrackedResourcesQueryResults,
    Error = QueryFailure,
    Scope = SubscriptionActionScope,
    Parameters = {
      /**
       * The name of the virtual resource under PolicyTrackedResources resource type; only "default" is allowed.
       */
      @path
      @segment("policyTrackedResources")
      policyTrackedResourcesResource: PolicyTrackedResourcesResourceType;

      /**
       * Maximum number of records to return.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $top in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      @minValue(0)
      Top?: int32;

      /**
       * OData filter expression.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $filter in the query; preserve wire compatibility."
      @query("$filter")
      Filter?: string;
    }
  >;
  /**
   * Queries policy tracked resources under the resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @autoRoute
  @list
  @action("queryResults")
  listQueryResultsForResourceGroup is ArmProviderActionSync<
    Response = PolicyTrackedResourcesQueryResults,
    Error = QueryFailure,
    Scope = Extension.ResourceGroup,
    Parameters = {
      /**
       * The name of the virtual resource under PolicyTrackedResources resource type; only "default" is allowed.
       */
      @path
      @segment("policyTrackedResources")
      policyTrackedResourcesResource: PolicyTrackedResourcesResourceType;

      /**
       * Maximum number of records to return.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $top in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      @minValue(0)
      Top?: int32;

      /**
       * OData filter expression.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $filter in the query; preserve wire compatibility."
      @query("$filter")
      Filter?: string;
    }
  >;
  /**
   * Queries policy tracked resources under the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/{+resourceId}/providers/Microsoft.PolicyInsights/policyTrackedResources/{policyTrackedResourcesResource}/queryResults")
  @list
  @post
  listQueryResultsForResource(
    ...ApiVersionParameter,

    /**
     * Resource ID.
     */
    @path
    resourceId: string,

    /**
     * The name of the virtual resource under PolicyTrackedResources resource type; only "default" is allowed.
     */
    @path
    policyTrackedResourcesResource: PolicyTrackedResourcesResourceType,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $top in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,
  ): PolicyTrackedResourcesQueryResults | QueryFailure;
}
