// FIXME: Operations in this file are not detected as a resource operation, please confirm the conversion result manually

import "@azure-tools/typespec-azure-core";
import "@typespec/rest";
import "./models.tsp";
import "@azure-tools/typespec-azure-resource-manager";
using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using PolicyInsightsCommon;
namespace PolicyInsightsApi;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface RemediationsOperationGroup {
  /**
   * Gets all deployments for a remediation at management group scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @route("/providers/{managementGroupsNamespace}/managementGroups/{managementGroupId}/providers/Microsoft.PolicyInsights/remediations/{remediationName}/listDeployments")
  @list
  @post
  listDeploymentsAtManagementGroup(
    ...ApiVersionParameter,

    /**
     * The namespace for Microsoft Management RP; only "Microsoft.Management" is allowed.
     */
    @path
    managementGroupsNamespace: "Microsoft.Management",

    /**
     * Management group ID.
     */
    @path
    managementGroupId: string,

    /**
     * The name of the remediation.
     */
    @path
    remediationName: string,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listDeploymentsAtManagementGroup POST contract uses $top in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
    @query("$top")
    @minValue(0)
    Top?: int32,
  ): RemediationDeploymentsListResult | ErrorResponse;
  /**
   * Cancels a remediation at management group scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @route("/providers/{managementGroupsNamespace}/managementGroups/{managementGroupId}/providers/Microsoft.PolicyInsights/remediations/{remediationName}/cancel")
  @post
  cancelAtManagementGroup(
    ...ApiVersionParameter,

    /**
     * The namespace for Microsoft Management RP; only "Microsoft.Management" is allowed.
     */
    @path
    managementGroupsNamespace: "Microsoft.Management",

    /**
     * Management group ID.
     */
    @path
    managementGroupId: string,

    /**
     * The name of the remediation.
     */
    @path
    remediationName: string,
  ): Remediation | ErrorResponse;
}

model PolicyEventsListQueryResultsForPolicySetDefinitionBaseParam
  is Azure.ResourceManager.Foundations.SubscriptionBaseParameters;

model PolicyEventsListQueryResultsForPolicyDefinitionBaseParam
  is Azure.ResourceManager.Foundations.SubscriptionBaseParameters;

model PolicyEventsListQueryResultsForSubscriptionLevelPolicyAssignmentBaseParam
  is Azure.ResourceManager.Foundations.SubscriptionBaseParameters;

model PolicyEventsListQueryResultsForResourceGroupLevelPolicyAssignmentBaseParam
  is Azure.ResourceManager.Foundations.SubscriptionBaseParameters;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface PolicyEventsOperationGroup {
  /**
   * Queries policy events for the resources under the management group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/providers/{managementGroupsNamespace}/managementGroups/{managementGroupName}/providers/Microsoft.PolicyInsights/policyEvents/{policyEventsResource}/queryResults")
  @list
  @post
  listQueryResultsForManagementGroup(
    ...ApiVersionParameter,

    /**
     * The name of the virtual resource under PolicyEvents resource type; only "default" is allowed.
     */
    @path
    policyEventsResource: PolicyEventsResourceType,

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
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $top in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $orderby in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $select in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $from in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $to in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $apply in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
    @query("$apply")
    Apply?: string,

    /**
     * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $skiptoken in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
    @query("$skiptoken")
    SkipToken?: string,
  ): PolicyEventsQueryResults | QueryFailure;
  /**
   * Queries policy events for the resources under the subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @autoRoute
  @list
  @action("queryResults")
  listQueryResultsForSubscription is ArmProviderActionSync<
    Response = PolicyEventsQueryResults,
    Scope = SubscriptionActionScope,
    Error = QueryFailure,
    Parameters = {
      /**
       * The name of the virtual resource under PolicyEvents resource type; only "default" is allowed.
       */
      @path
      @segment("policyEvents")
      policyEventsResource: PolicyEventsResourceType;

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
       * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $orderby in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
      @query("$orderby")
      OrderBy?: string;

      /**
       * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $select in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
      @query("$select")
      Select?: string;

      /**
       * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $from in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
      @query("$from")
      From?: utcDateTime;

      /**
       * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $to in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
      @query("$to")
      To?: utcDateTime;

      /**
       * OData filter expression.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $filter in the query; preserve wire compatibility."
      @query("$filter")
      Filter?: string;

      /**
       * OData apply expression for aggregations.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $apply in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
      @query("$apply")
      Apply?: string;

      /**
       * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $skiptoken in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
      @query("$skiptoken")
      SkipToken?: string;
    }
  >;
  /**
   * Queries policy events for the resources under the resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @autoRoute
  @list
  @action("queryResults")
  listQueryResultsForResourceGroup is ArmProviderActionSync<
    Response = PolicyEventsQueryResults,
    Scope = Extension.ResourceGroup,
    Error = QueryFailure,
    Parameters = {
      /**
       * The name of the virtual resource under PolicyEvents resource type; only "default" is allowed.
       */
      @path
      @segment("policyEvents")
      policyEventsResource: PolicyEventsResourceType;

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
       * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $orderby in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
      @query("$orderby")
      OrderBy?: string;

      /**
       * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $select in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
      @query("$select")
      Select?: string;

      /**
       * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $from in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
      @query("$from")
      From?: utcDateTime;

      /**
       * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $to in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
      @query("$to")
      To?: utcDateTime;

      /**
       * OData filter expression.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $filter in the query; preserve wire compatibility."
      @query("$filter")
      Filter?: string;

      /**
       * OData apply expression for aggregations.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $apply in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
      @query("$apply")
      Apply?: string;

      /**
       * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $skiptoken in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
      @query("$skiptoken")
      SkipToken?: string;
    }
  >;
  /**
   * Queries policy events for the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/{+resourceId}/providers/Microsoft.PolicyInsights/policyEvents/{policyEventsResource}/queryResults")
  @list
  @post
  listQueryResultsForResource(
    ...ApiVersionParameter,

    /**
     * The name of the virtual resource under PolicyEvents resource type; only "default" is allowed.
     */
    @path
    policyEventsResource: PolicyEventsResourceType,

    /**
     * Resource ID.
     */
    @path
    resourceId: string,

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
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $orderby in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $select in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $from in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $to in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $apply in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
    @query("$apply")
    Apply?: string,

    /**
     * The $expand query parameter. For example, to expand components use $expand=components
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $expand in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $expand query parameter in the operation contract."
    @query("$expand")
    Expand?: string,

    /**
     * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $skiptoken in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
    @query("$skiptoken")
    SkipToken?: string,
  ): PolicyEventsQueryResults | QueryFailure;
  /**
   * Queries policy events for the subscription level policy set definition.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/subscriptions/{subscriptionId}/providers/{authorizationNamespace}/policySetDefinitions/{policySetDefinitionName}/providers/Microsoft.PolicyInsights/policyEvents/{policyEventsResource}/queryResults")
  @list
  @post
  listQueryResultsForPolicySetDefinition(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    /**
     * The name of the virtual resource under PolicyEvents resource type; only "default" is allowed.
     */
    @path
    policyEventsResource: PolicyEventsResourceType,

    /**
     * The namespace for Microsoft Authorization resource provider; only "Microsoft.Authorization" is allowed.
     */
    @path
    authorizationNamespace: "Microsoft.Authorization",

    /**
     * Policy set definition name.
     */
    @path
    policySetDefinitionName: string,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $top in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $orderby in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $select in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $from in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $to in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $apply in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
    @query("$apply")
    Apply?: string,

    /**
     * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $skiptoken in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
    @query("$skiptoken")
    SkipToken?: string,
  ): PolicyEventsQueryResults | QueryFailure;
  /**
   * Queries policy events for the subscription level policy definition.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/subscriptions/{subscriptionId}/providers/{authorizationNamespace}/policyDefinitions/{policyDefinitionName}/providers/Microsoft.PolicyInsights/policyEvents/{policyEventsResource}/queryResults")
  @list
  @post
  listQueryResultsForPolicyDefinition(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    /**
     * The name of the virtual resource under PolicyEvents resource type; only "default" is allowed.
     */
    @path
    policyEventsResource: PolicyEventsResourceType,

    /**
     * The namespace for Microsoft Authorization resource provider; only "Microsoft.Authorization" is allowed.
     */
    @path
    authorizationNamespace: "Microsoft.Authorization",

    /**
     * Policy definition name.
     */
    @path
    policyDefinitionName: string,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $top in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $orderby in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $select in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $from in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $to in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $apply in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
    @query("$apply")
    Apply?: string,

    /**
     * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $skiptoken in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
    @query("$skiptoken")
    SkipToken?: string,
  ): PolicyEventsQueryResults | QueryFailure;
  /**
   * Queries policy events for the subscription level policy assignment.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/subscriptions/{subscriptionId}/providers/{authorizationNamespace}/policyAssignments/{policyAssignmentName}/providers/Microsoft.PolicyInsights/policyEvents/{policyEventsResource}/queryResults")
  @list
  @post
  listQueryResultsForSubscriptionLevelPolicyAssignment(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    /**
     * The name of the virtual resource under PolicyEvents resource type; only "default" is allowed.
     */
    @path
    policyEventsResource: PolicyEventsResourceType,

    /**
     * The namespace for Microsoft Authorization resource provider; only "Microsoft.Authorization" is allowed.
     */
    @path
    authorizationNamespace: "Microsoft.Authorization",

    /**
     * Policy assignment name.
     */
    @path
    policyAssignmentName: string,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $top in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $orderby in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $select in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $from in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $to in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $apply in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
    @query("$apply")
    Apply?: string,

    /**
     * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $skiptoken in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
    @query("$skiptoken")
    SkipToken?: string,
  ): PolicyEventsQueryResults | QueryFailure;
  /**
   * Queries policy events for the resource group level policy assignment.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: this published policy assignment operation uses the resourcegroups path segment."
  @route("/subscriptions/{subscriptionId}/resourcegroups/{resourceGroupName}/providers/{authorizationNamespace}/policyAssignments/{policyAssignmentName}/providers/Microsoft.PolicyInsights/policyEvents/{policyEventsResource}/queryResults")
  @list
  @post
  listQueryResultsForResourceGroupLevelPolicyAssignment(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    /**
     * Resource group name.
     */
    @path
    resourceGroupName: string,

    /**
     * The name of the virtual resource under PolicyEvents resource type; only "default" is allowed.
     */
    @path
    policyEventsResource: PolicyEventsResourceType,

    /**
     * The namespace for Microsoft Authorization resource provider; only "Microsoft.Authorization" is allowed.
     */
    @path
    authorizationNamespace: "Microsoft.Authorization",

    /**
     * Policy assignment name.
     */
    @path
    policyAssignmentName: string,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $top in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $orderby in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $select in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $from in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $to in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $apply in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
    @query("$apply")
    Apply?: string,

    /**
     * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $skiptoken in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
    @query("$skiptoken")
    SkipToken?: string,
  ): PolicyEventsQueryResults | QueryFailure;
}

model PolicyStatesListQueryResultsForPolicySetDefinitionBaseParam
  is Azure.ResourceManager.Foundations.SubscriptionBaseParameters;

model PolicyStatesSummarizeForPolicySetDefinitionBaseParam
  is Azure.ResourceManager.Foundations.SubscriptionBaseParameters;

model PolicyStatesListQueryResultsForPolicyDefinitionBaseParam
  is Azure.ResourceManager.Foundations.SubscriptionBaseParameters;

model PolicyStatesSummarizeForPolicyDefinitionBaseParam
  is Azure.ResourceManager.Foundations.SubscriptionBaseParameters;

model PolicyStatesListQueryResultsForSubscriptionLevelPolicyAssignmentBaseParam
  is Azure.ResourceManager.Foundations.SubscriptionBaseParameters;

model PolicyStatesSummarizeForSubscriptionLevelPolicyAssignmentBaseParam
  is Azure.ResourceManager.Foundations.SubscriptionBaseParameters;

model PolicyStatesListQueryResultsForResourceGroupLevelPolicyAssignmentBaseParam
  is Azure.ResourceManager.Foundations.SubscriptionBaseParameters;

model PolicyStatesSummarizeForResourceGroupLevelPolicyAssignmentBaseParam
  is Azure.ResourceManager.Foundations.SubscriptionBaseParameters;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface PolicyStatesOperationGroup {
  /**
   * Queries policy states for the resources under the management group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/providers/{managementGroupsNamespace}/managementGroups/{managementGroupName}/providers/Microsoft.PolicyInsights/policyStates/{policyStatesResource}/queryResults")
  @list
  @post
  listQueryResultsForManagementGroup(
    ...ApiVersionParameter,

    /**
     * The virtual resource under PolicyStates resource type. In a given time range, 'latest' represents the latest policy state(s), whereas 'default' represents all policy state(s).
     */
    @path
    policyStatesResource: PolicyStatesResource,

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
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $top in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $orderby in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $select in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $from in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $to in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $apply in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
    @query("$apply")
    Apply?: string,

    /**
     * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForManagementGroup POST contract uses $skiptoken in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
    @query("$skiptoken")
    SkipToken?: string,
  ): PolicyStatesQueryResults | QueryFailure;
  /**
   * Summarizes policy states for the resources under the management group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/providers/{managementGroupsNamespace}/managementGroups/{managementGroupName}/providers/Microsoft.PolicyInsights/policyStates/{policyStatesSummaryResource}/summarize")
  @post
  summarizeForManagementGroup(
    ...ApiVersionParameter,

    /**
     * The virtual resource under PolicyStates resource type for summarize action. In a given time range, 'latest' represents the latest policy state(s) and is the only allowed value.
     */
    @path
    policyStatesSummaryResource: PolicyStatesSummaryResourceType,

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
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForManagementGroup POST contract uses $top in the query; preserve wire compatibility."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForManagementGroup POST contract uses $from in the query; preserve wire compatibility."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForManagementGroup POST contract uses $to in the query; preserve wire compatibility."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForManagementGroup POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,
  ): SummarizeResults | QueryFailure;
  /**
   * Queries policy states for the resources under the subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @autoRoute
  @list
  @action("queryResults")
  listQueryResultsForSubscription is ArmProviderActionSync<
    Response = PolicyStatesQueryResults,
    Scope = SubscriptionActionScope,
    Error = QueryFailure,
    Parameters = {
      /**
       * The virtual resource under PolicyStates resource type. In a given time range, 'latest' represents the latest policy state(s), whereas 'default' represents all policy state(s).
       */
      @path
      @segment("policyStates")
      policyStatesResource: PolicyStatesResource;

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
       * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $orderby in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
      @query("$orderby")
      OrderBy?: string;

      /**
       * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $select in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
      @query("$select")
      Select?: string;

      /**
       * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $from in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
      @query("$from")
      From?: utcDateTime;

      /**
       * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $to in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
      @query("$to")
      To?: utcDateTime;

      /**
       * OData filter expression.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $filter in the query; preserve wire compatibility."
      @query("$filter")
      Filter?: string;

      /**
       * OData apply expression for aggregations.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $apply in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
      @query("$apply")
      Apply?: string;

      /**
       * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscription POST contract uses $skiptoken in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
      @query("$skiptoken")
      SkipToken?: string;
    }
  >;
  /**
   * Summarizes policy states for the resources under the subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @autoRoute
  @action("summarize")
  summarizeForSubscription is ArmProviderActionSync<
    Response = SummarizeResults,
    Scope = SubscriptionActionScope,
    Error = QueryFailure,
    Parameters = {
      /**
       * The virtual resource under PolicyStates resource type for summarize action. In a given time range, 'latest' represents the latest policy state(s) and is the only allowed value.
       */
      @path
      @segment("policyStates")
      policyStatesSummaryResource: PolicyStatesSummaryResourceType;

      /**
       * Maximum number of records to return.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForSubscription POST contract uses $top in the query; preserve wire compatibility."
      @query("$top")
      @minValue(0)
      Top?: int32;

      /**
       * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForSubscription POST contract uses $from in the query; preserve wire compatibility."
      @query("$from")
      From?: utcDateTime;

      /**
       * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForSubscription POST contract uses $to in the query; preserve wire compatibility."
      @query("$to")
      To?: utcDateTime;

      /**
       * OData filter expression.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForSubscription POST contract uses $filter in the query; preserve wire compatibility."
      @query("$filter")
      Filter?: string;
    }
  >;
  /**
   * Queries policy states for the resources under the resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @autoRoute
  @list
  @action("queryResults")
  listQueryResultsForResourceGroup is ArmProviderActionSync<
    Response = PolicyStatesQueryResults,
    Scope = Extension.ResourceGroup,
    Error = QueryFailure,
    Parameters = {
      /**
       * The virtual resource under PolicyStates resource type. In a given time range, 'latest' represents the latest policy state(s), whereas 'default' represents all policy state(s).
       */
      @path
      @segment("policyStates")
      policyStatesResource: PolicyStatesResource;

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
       * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $orderby in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
      @query("$orderby")
      OrderBy?: string;

      /**
       * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $select in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
      @query("$select")
      Select?: string;

      /**
       * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $from in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
      @query("$from")
      From?: utcDateTime;

      /**
       * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $to in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
      @query("$to")
      To?: utcDateTime;

      /**
       * OData filter expression.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $filter in the query; preserve wire compatibility."
      @query("$filter")
      Filter?: string;

      /**
       * OData apply expression for aggregations.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $apply in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
      @query("$apply")
      Apply?: string;

      /**
       * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroup POST contract uses $skiptoken in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
      @query("$skiptoken")
      SkipToken?: string;
    }
  >;
  /**
   * Summarizes policy states for the resources under the resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @autoRoute
  @action("summarize")
  summarizeForResourceGroup is ArmProviderActionSync<
    Response = SummarizeResults,
    Scope = Extension.ResourceGroup,
    Error = QueryFailure,
    Parameters = {
      /**
       * The virtual resource under PolicyStates resource type for summarize action. In a given time range, 'latest' represents the latest policy state(s) and is the only allowed value.
       */
      @path
      @segment("policyStates")
      policyStatesSummaryResource: PolicyStatesSummaryResourceType;

      /**
       * Maximum number of records to return.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForResourceGroup POST contract uses $top in the query; preserve wire compatibility."
      @query("$top")
      @minValue(0)
      Top?: int32;

      /**
       * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForResourceGroup POST contract uses $from in the query; preserve wire compatibility."
      @query("$from")
      From?: utcDateTime;

      /**
       * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForResourceGroup POST contract uses $to in the query; preserve wire compatibility."
      @query("$to")
      To?: utcDateTime;

      /**
       * OData filter expression.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForResourceGroup POST contract uses $filter in the query; preserve wire compatibility."
      @query("$filter")
      Filter?: string;
    }
  >;
  /**
   * Queries policy states for the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/{+resourceId}/providers/Microsoft.PolicyInsights/policyStates/{policyStatesResource}/queryResults")
  @list
  @post
  listQueryResultsForResource(
    ...ApiVersionParameter,

    /**
     * The virtual resource under PolicyStates resource type. In a given time range, 'latest' represents the latest policy state(s), whereas 'default' represents all policy state(s).
     */
    @path
    policyStatesResource: PolicyStatesResource,

    /**
     * Resource ID.
     */
    @path
    resourceId: string,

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
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $orderby in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $select in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $from in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $to in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $apply in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
    @query("$apply")
    Apply?: string,

    /**
     * The $expand query parameter. For example, to expand components use $expand=components
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $expand in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $expand query parameter in the operation contract."
    @query("$expand")
    Expand?: string,

    /**
     * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $skiptoken in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
    @query("$skiptoken")
    SkipToken?: string,
  ): PolicyStatesQueryResults | QueryFailure;
  /**
   * Summarizes policy states for the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/{+resourceId}/providers/Microsoft.PolicyInsights/policyStates/{policyStatesSummaryResource}/summarize")
  @post
  summarizeForResource(
    ...ApiVersionParameter,

    /**
     * The virtual resource under PolicyStates resource type for summarize action. In a given time range, 'latest' represents the latest policy state(s) and is the only allowed value.
     */
    @path
    policyStatesSummaryResource: PolicyStatesSummaryResourceType,

    /**
     * Resource ID.
     */
    @path
    resourceId: string,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForResource POST contract uses $top in the query; preserve wire compatibility."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForResource POST contract uses $from in the query; preserve wire compatibility."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForResource POST contract uses $to in the query; preserve wire compatibility."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForResource POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,
  ): SummarizeResults | QueryFailure;

  /**
   * Triggers a policy evaluation scan for all the resources under the subscription
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @route("/subscriptions/{subscriptionId}/providers/Microsoft.PolicyInsights/policyStates/latest/triggerEvaluation")
  @post
  triggerSubscriptionEvaluation(
    ...ApiVersionParameter,

    /** The ID of the target subscription. The value must be an UUID. */
    @path
    @segment("subscriptions")
    @minLength(1)
    subscriptionId: Azure.Core.uuid,
  ):
    | {
        @statusCode statusCode: 200;
      }
    | ArmAcceptedLroResponse<
        "The scan was successfully triggered.",
        LroHeaders = ArmLroLocationHeader &
          Azure.Core.Foundations.RetryAfterHeader
      >
    | QueryFailure;

  /**
   * Triggers a policy evaluation scan for all the resources under the resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.PolicyInsights/policyStates/latest/triggerEvaluation")
  @post
  triggerResourceGroupEvaluation(
    ...ApiVersionParameter,

    /** The ID of the target subscription. The value must be an UUID. */
    @path
    @segment("subscriptions")
    @minLength(1)
    subscriptionId: Azure.Core.uuid,

    /**
     * Resource group name.
     */
    @path
    resourceGroupName: string,
  ):
    | {
        @statusCode statusCode: 200;
      }
    | ArmAcceptedLroResponse<
        "The scan was successfully triggered.",
        LroHeaders = ArmLroLocationHeader &
          Azure.Core.Foundations.RetryAfterHeader
      >
    | QueryFailure;

  /**
   * Queries policy states for the subscription level policy set definition.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/subscriptions/{subscriptionId}/providers/{authorizationNamespace}/policySetDefinitions/{policySetDefinitionName}/providers/Microsoft.PolicyInsights/policyStates/{policyStatesResource}/queryResults")
  @list
  @post
  listQueryResultsForPolicySetDefinition(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    /**
     * The virtual resource under PolicyStates resource type. In a given time range, 'latest' represents the latest policy state(s), whereas 'default' represents all policy state(s).
     */
    @path
    policyStatesResource: PolicyStatesResource,

    /**
     * The namespace for Microsoft Authorization resource provider; only "Microsoft.Authorization" is allowed.
     */
    @path
    authorizationNamespace: "Microsoft.Authorization",

    /**
     * Policy set definition name.
     */
    @path
    policySetDefinitionName: string,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $top in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $orderby in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $select in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $from in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $to in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $apply in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
    @query("$apply")
    Apply?: string,

    /**
     * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicySetDefinition POST contract uses $skiptoken in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
    @query("$skiptoken")
    SkipToken?: string,
  ): PolicyStatesQueryResults | QueryFailure;

  /**
   * Summarizes policy states for the subscription level policy set definition.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/subscriptions/{subscriptionId}/providers/{authorizationNamespace}/policySetDefinitions/{policySetDefinitionName}/providers/Microsoft.PolicyInsights/policyStates/{policyStatesSummaryResource}/summarize")
  @post
  summarizeForPolicySetDefinition(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    /**
     * The virtual resource under PolicyStates resource type for summarize action. In a given time range, 'latest' represents the latest policy state(s) and is the only allowed value.
     */
    @path
    policyStatesSummaryResource: PolicyStatesSummaryResourceType,

    /**
     * The namespace for Microsoft Authorization resource provider; only "Microsoft.Authorization" is allowed.
     */
    @path
    authorizationNamespace: "Microsoft.Authorization",

    /**
     * Policy set definition name.
     */
    @path
    policySetDefinitionName: string,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForPolicySetDefinition POST contract uses $top in the query; preserve wire compatibility."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForPolicySetDefinition POST contract uses $from in the query; preserve wire compatibility."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForPolicySetDefinition POST contract uses $to in the query; preserve wire compatibility."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForPolicySetDefinition POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,
  ): SummarizeResults | QueryFailure;

  /**
   * Queries policy states for the subscription level policy definition.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/subscriptions/{subscriptionId}/providers/{authorizationNamespace}/policyDefinitions/{policyDefinitionName}/providers/Microsoft.PolicyInsights/policyStates/{policyStatesResource}/queryResults")
  @list
  @post
  listQueryResultsForPolicyDefinition(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    /**
     * The virtual resource under PolicyStates resource type. In a given time range, 'latest' represents the latest policy state(s), whereas 'default' represents all policy state(s).
     */
    @path
    policyStatesResource: PolicyStatesResource,

    /**
     * The namespace for Microsoft Authorization resource provider; only "Microsoft.Authorization" is allowed.
     */
    @path
    authorizationNamespace: "Microsoft.Authorization",

    /**
     * Policy definition name.
     */
    @path
    policyDefinitionName: string,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $top in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $orderby in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $select in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $from in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $to in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $apply in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
    @query("$apply")
    Apply?: string,

    /**
     * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $skiptoken in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
    @query("$skiptoken")
    SkipToken?: string,
  ): PolicyStatesQueryResults | QueryFailure;

  /**
   * Summarizes policy states for the subscription level policy definition.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/subscriptions/{subscriptionId}/providers/{authorizationNamespace}/policyDefinitions/{policyDefinitionName}/providers/Microsoft.PolicyInsights/policyStates/{policyStatesSummaryResource}/summarize")
  @post
  summarizeForPolicyDefinition(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    /**
     * The virtual resource under PolicyStates resource type for summarize action. In a given time range, 'latest' represents the latest policy state(s) and is the only allowed value.
     */
    @path
    policyStatesSummaryResource: PolicyStatesSummaryResourceType,

    /**
     * The namespace for Microsoft Authorization resource provider; only "Microsoft.Authorization" is allowed.
     */
    @path
    authorizationNamespace: "Microsoft.Authorization",

    /**
     * Policy definition name.
     */
    @path
    policyDefinitionName: string,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForPolicyDefinition POST contract uses $top in the query; preserve wire compatibility."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForPolicyDefinition POST contract uses $from in the query; preserve wire compatibility."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForPolicyDefinition POST contract uses $to in the query; preserve wire compatibility."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForPolicyDefinition POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,
  ): SummarizeResults | QueryFailure;

  /**
   * Queries policy states for the subscription level policy assignment.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/subscriptions/{subscriptionId}/providers/{authorizationNamespace}/policyAssignments/{policyAssignmentName}/providers/Microsoft.PolicyInsights/policyStates/{policyStatesResource}/queryResults")
  @list
  @post
  listQueryResultsForSubscriptionLevelPolicyAssignment(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    /**
     * The virtual resource under PolicyStates resource type. In a given time range, 'latest' represents the latest policy state(s), whereas 'default' represents all policy state(s).
     */
    @path
    policyStatesResource: PolicyStatesResource,

    /**
     * The namespace for Microsoft Authorization resource provider; only "Microsoft.Authorization" is allowed.
     */
    @path
    authorizationNamespace: "Microsoft.Authorization",

    /**
     * Policy assignment name.
     */
    @path
    policyAssignmentName: string,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $top in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $orderby in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $select in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $from in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $to in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $apply in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
    @query("$apply")
    Apply?: string,

    /**
     * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $skiptoken in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
    @query("$skiptoken")
    SkipToken?: string,
  ): PolicyStatesQueryResults | QueryFailure;

  /**
   * Summarizes policy states for the subscription level policy assignment.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  @route("/subscriptions/{subscriptionId}/providers/{authorizationNamespace}/policyAssignments/{policyAssignmentName}/providers/Microsoft.PolicyInsights/policyStates/{policyStatesSummaryResource}/summarize")
  @post
  summarizeForSubscriptionLevelPolicyAssignment(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    /**
     * The virtual resource under PolicyStates resource type for summarize action. In a given time range, 'latest' represents the latest policy state(s) and is the only allowed value.
     */
    @path
    policyStatesSummaryResource: PolicyStatesSummaryResourceType,

    /**
     * The namespace for Microsoft Authorization resource provider; only "Microsoft.Authorization" is allowed.
     */
    @path
    authorizationNamespace: "Microsoft.Authorization",

    /**
     * Policy assignment name.
     */
    @path
    policyAssignmentName: string,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForSubscriptionLevelPolicyAssignment POST contract uses $top in the query; preserve wire compatibility."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForSubscriptionLevelPolicyAssignment POST contract uses $from in the query; preserve wire compatibility."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForSubscriptionLevelPolicyAssignment POST contract uses $to in the query; preserve wire compatibility."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForSubscriptionLevelPolicyAssignment POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,
  ): SummarizeResults | QueryFailure;

  /**
   * Queries policy states for the resource group level policy assignment.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: this published policy assignment operation uses the resourcegroups path segment."
  @route("/subscriptions/{subscriptionId}/resourcegroups/{resourceGroupName}/providers/{authorizationNamespace}/policyAssignments/{policyAssignmentName}/providers/Microsoft.PolicyInsights/policyStates/{policyStatesResource}/queryResults")
  @list
  @post
  listQueryResultsForResourceGroupLevelPolicyAssignment(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    /**
     * Resource group name.
     */
    @path
    resourceGroupName: string,

    /**
     * The virtual resource under PolicyStates resource type. In a given time range, 'latest' represents the latest policy state(s), whereas 'default' represents all policy state(s).
     */
    @path
    policyStatesResource: PolicyStatesResource,

    /**
     * The namespace for Microsoft Authorization resource provider; only "Microsoft.Authorization" is allowed.
     */
    @path
    authorizationNamespace: "Microsoft.Authorization",

    /**
     * Policy assignment name.
     */
    @path
    policyAssignmentName: string,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $top in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $orderby in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $orderby query parameter in the operation contract."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $select in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $select query parameter in the operation contract."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $from in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $from query parameter in the operation contract."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $to in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $to query parameter in the operation contract."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $apply in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $apply query parameter in the operation contract."
    @query("$apply")
    Apply?: string,

    /**
     * Skiptoken is only provided if a previous response returned a partial result as a part of nextLink element.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $skiptoken in the query; preserve wire compatibility."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skiptoken query parameter in the operation contract."
    @query("$skiptoken")
    SkipToken?: string,
  ): PolicyStatesQueryResults | QueryFailure;

  /**
   * Summarizes policy states for the resource group level policy assignment.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses QueryFailure for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: this published policy assignment operation uses the resourcegroups path segment."
  @route("/subscriptions/{subscriptionId}/resourcegroups/{resourceGroupName}/providers/{authorizationNamespace}/policyAssignments/{policyAssignmentName}/providers/Microsoft.PolicyInsights/policyStates/{policyStatesSummaryResource}/summarize")
  @post
  summarizeForResourceGroupLevelPolicyAssignment(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    /**
     * Resource group name.
     */
    @path
    resourceGroupName: string,

    /**
     * The virtual resource under PolicyStates resource type for summarize action. In a given time range, 'latest' represents the latest policy state(s) and is the only allowed value.
     */
    @path
    policyStatesSummaryResource: PolicyStatesSummaryResourceType,

    /**
     * The namespace for Microsoft Authorization resource provider; only "Microsoft.Authorization" is allowed.
     */
    @path
    authorizationNamespace: "Microsoft.Authorization",

    /**
     * Policy assignment name.
     */
    @path
    policyAssignmentName: string,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForResourceGroupLevelPolicyAssignment POST contract uses $top in the query; preserve wire compatibility."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForResourceGroupLevelPolicyAssignment POST contract uses $from in the query; preserve wire compatibility."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForResourceGroupLevelPolicyAssignment POST contract uses $to in the query; preserve wire compatibility."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing summarizeForResourceGroupLevelPolicyAssignment POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,
  ): SummarizeResults | QueryFailure;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface PolicyMetadataNonResourceOperationGroup {
  /**
   * Get a list of the policy metadata resources.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @autoRoute
  @list
  @get
  @action("policyMetadata")
  list is ArmProviderActionSync<
    Response = PolicyMetadataCollection,
    Parameters = {
      /**
       * Maximum number of records to return.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      @minValue(0)
      Top?: int32;
    },
    Error = ErrorResponse
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface PolicyRestrictionsOperationGroup {
  /**
   * Checks what restrictions Azure Policy will place on a resource within a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @autoRoute
  @action("checkPolicyRestrictions")
  checkAtSubscriptionScope is ArmProviderActionSync<
    Request = CheckRestrictionsRequest,
    Response = CheckRestrictionsResult,
    Scope = SubscriptionActionScope,
    Error = ErrorResponse
  >;
  /**
   * Checks what restrictions Azure Policy will place on a resource within a resource group. Use this when the resource group the resource will be created in is already known.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @autoRoute
  @action("checkPolicyRestrictions")
  checkAtResourceGroupScope is ArmProviderActionSync<
    Request = CheckRestrictionsRequest,
    Response = CheckRestrictionsResult,
    Scope = Extension.ResourceGroup,
    Error = ErrorResponse
  >;
  /**
   * Checks what restrictions Azure Policy will place on resources within a management group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @route("/providers/{managementGroupsNamespace}/managementGroups/{managementGroupId}/providers/Microsoft.PolicyInsights/checkPolicyRestrictions")
  @post
  checkAtManagementGroupScope(
    ...ApiVersionParameter,

    /**
     * The namespace for Microsoft Management RP; only "Microsoft.Management" is allowed.
     */
    @path
    managementGroupsNamespace: "Microsoft.Management",

    /**
     * Management group ID.
     */
    @path
    managementGroupId: string,

    /**
     * The check policy restrictions parameters.
     */
    @body
    body: CheckManagementGroupRestrictionsRequest,
  ): CheckRestrictionsResult | ErrorResponse;
}

model ComponentPolicyStatesListQueryResultsForPolicyDefinitionBaseParam
  is Azure.ResourceManager.Foundations.SubscriptionBaseParameters;

model ComponentPolicyStatesListQueryResultsForSubscriptionLevelPolicyAssignmentBaseParam
  is Azure.ResourceManager.Foundations.SubscriptionBaseParameters;

model ComponentPolicyStatesListQueryResultsForResourceGroupLevelPolicyAssignmentBaseParam
  is Azure.ResourceManager.Foundations.SubscriptionBaseParameters;

alias listQueryResultsParameters = {
  /**
   * The virtual resource under ComponentPolicyStates resource type. In a given time range, 'latest' represents the latest component policy state(s).
   */
  @path
  @segment("componentPolicyStates")
  componentPolicyStatesResource: ComponentPolicyStatesResource;

  /**
   * Maximum number of records to return.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing POST contracts using listQueryResultsParameters.Top retain the $top query parameter for wire compatibility."
  @query("$top")
  @minValue(0)
  Top?: int32;

  /**
   * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing POST contracts using listQueryResultsParameters.OrderBy retain the $orderby query parameter for wire compatibility."
  @query("$orderby")
  OrderBy?: string;

  /**
   * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing POST contracts using listQueryResultsParameters.Select retain the $select query parameter for wire compatibility."
  @query("$select")
  Select?: string;

  /**
   * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing POST contracts using listQueryResultsParameters.From retain the $from query parameter for wire compatibility."
  @query("$from")
  From?: utcDateTime;

  /**
   * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing POST contracts using listQueryResultsParameters.To retain the $to query parameter for wire compatibility."
  @query("$to")
  To?: utcDateTime;

  /**
   * OData filter expression.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing POST contracts using listQueryResultsParameters.Filter retain the $filter query parameter for wire compatibility."
  @query("$filter")
  Filter?: string;

  /**
   * OData apply expression for aggregations.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing POST contracts using listQueryResultsParameters.Apply retain the $apply query parameter for wire compatibility."
  @query("$apply")
  Apply?: string;
};
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface ComponentPolicyStatesOperationGroup {
  /**
   * Queries component policy states under subscription scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @autoRoute
  @action("queryResults")
  listQueryResultsForSubscription is ArmProviderActionSync<
    Response = ComponentPolicyStatesQueryResults,
    Scope = SubscriptionActionScope,
    Parameters = listQueryResultsParameters,
    Error = ErrorResponse
  >;
  /**
   * Queries component policy states under resource group scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @autoRoute
  @action("queryResults")
  listQueryResultsForResourceGroup is ArmProviderActionSync<
    Response = ComponentPolicyStatesQueryResults,
    Scope = Extension.ResourceGroup,
    Parameters = listQueryResultsParameters,
    Error = ErrorResponse
  >;
  /**
   * Queries component policy states for the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @route("/{+resourceId}/providers/Microsoft.PolicyInsights/componentPolicyStates/{componentPolicyStatesResource}/queryResults")
  @post
  listQueryResultsForResource(
    ...ApiVersionParameter,

    /**
     * Resource ID.
     */
    @path
    resourceId: string,

    /**
     * The virtual resource under ComponentPolicyStates resource type. In a given time range, 'latest' represents the latest component policy state(s).
     */
    @path
    componentPolicyStatesResource: ComponentPolicyStatesResource,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $top in the query; preserve wire compatibility."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $orderby in the query; preserve wire compatibility."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $select in the query; preserve wire compatibility."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $from in the query; preserve wire compatibility."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $to in the query; preserve wire compatibility."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $apply in the query; preserve wire compatibility."
    @query("$apply")
    Apply?: string,

    /**
     * The $expand query parameter.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResource POST contract uses $expand in the query; preserve wire compatibility."
    @query("$expand")
    Expand?: string,
  ): ComponentPolicyStatesQueryResults | ErrorResponse;
  /**
   * Queries component policy states for the subscription level policy definition.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @route("/subscriptions/{subscriptionId}/providers/{authorizationNamespace}/policyDefinitions/{policyDefinitionName}/providers/Microsoft.PolicyInsights/componentPolicyStates/{componentPolicyStatesResource}/queryResults")
  @post
  listQueryResultsForPolicyDefinition(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    /**
     * The namespace for Microsoft Authorization resource provider; only "Microsoft.Authorization" is allowed.
     */
    @path
    authorizationNamespace: "Microsoft.Authorization",

    /**
     * Policy definition name.
     */
    @maxLength(64)
    @minLength(1)
    @pattern("^[^<>%&:\\\\?/#]*$")
    @path
    policyDefinitionName: string,

    /**
     * The virtual resource under ComponentPolicyStates resource type. In a given time range, 'latest' represents the latest component policy state(s).
     */
    @path
    componentPolicyStatesResource: ComponentPolicyStatesResource,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $top in the query; preserve wire compatibility."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $orderby in the query; preserve wire compatibility."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $select in the query; preserve wire compatibility."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $from in the query; preserve wire compatibility."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $to in the query; preserve wire compatibility."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForPolicyDefinition POST contract uses $apply in the query; preserve wire compatibility."
    @query("$apply")
    Apply?: string,
  ): ComponentPolicyStatesQueryResults | ErrorResponse;
  /**
   * Queries component policy states for the subscription level policy assignment.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @route("/subscriptions/{subscriptionId}/providers/{authorizationNamespace}/policyAssignments/{policyAssignmentName}/providers/Microsoft.PolicyInsights/componentPolicyStates/{componentPolicyStatesResource}/queryResults")
  @post
  listQueryResultsForSubscriptionLevelPolicyAssignment(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    /**
     * The namespace for Microsoft Authorization resource provider; only "Microsoft.Authorization" is allowed.
     */
    @path
    authorizationNamespace: "Microsoft.Authorization",

    /**
     * Policy assignment name.
     */
    @maxLength(64)
    @minLength(1)
    @pattern("^[^<>%&:\\\\?/#]*$")
    @path
    policyAssignmentName: string,

    /**
     * The virtual resource under ComponentPolicyStates resource type. In a given time range, 'latest' represents the latest component policy state(s).
     */
    @path
    componentPolicyStatesResource: ComponentPolicyStatesResource,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $top in the query; preserve wire compatibility."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $orderby in the query; preserve wire compatibility."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $select in the query; preserve wire compatibility."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $from in the query; preserve wire compatibility."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $to in the query; preserve wire compatibility."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForSubscriptionLevelPolicyAssignment POST contract uses $apply in the query; preserve wire compatibility."
    @query("$apply")
    Apply?: string,
  ): ComponentPolicyStatesQueryResults | ErrorResponse;
  /**
   * Queries component policy states for the resource group level policy assignment.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/{authorizationNamespace}/policyAssignments/{policyAssignmentName}/providers/Microsoft.PolicyInsights/componentPolicyStates/{componentPolicyStatesResource}/queryResults")
  @post
  listQueryResultsForResourceGroupLevelPolicyAssignment(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    /**
     * Resource group name.
     */
    @path
    resourceGroupName: string,

    /**
     * The namespace for Microsoft Authorization resource provider; only "Microsoft.Authorization" is allowed.
     */
    @path
    authorizationNamespace: "Microsoft.Authorization",

    /**
     * Policy assignment name.
     */
    @maxLength(64)
    @minLength(1)
    @pattern("^[^<>%&:\\\\?/#]*$")
    @path
    policyAssignmentName: string,

    /**
     * The virtual resource under ComponentPolicyStates resource type. In a given time range, 'latest' represents the latest component policy state(s).
     */
    @path
    componentPolicyStatesResource: ComponentPolicyStatesResource,

    /**
     * Maximum number of records to return.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $top in the query; preserve wire compatibility."
    @query("$top")
    @minValue(0)
    Top?: int32,

    /**
     * Ordering expression using OData notation. One or more comma-separated column names with an optional "desc" (the default) or "asc", e.g. "$orderby=PolicyAssignmentId, ResourceId asc".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $orderby in the query; preserve wire compatibility."
    @query("$orderby")
    OrderBy?: string,

    /**
     * Select expression using OData notation. Limits the columns on each record to just those requested, e.g. "$select=PolicyAssignmentId, ResourceId".
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $select in the query; preserve wire compatibility."
    @query("$select")
    Select?: string,

    /**
     * ISO 8601 formatted timestamp specifying the start time of the interval to query. When not specified, the service uses ($to - 1-day).
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $from in the query; preserve wire compatibility."
    @query("$from")
    From?: utcDateTime,

    /**
     * ISO 8601 formatted timestamp specifying the end time of the interval to query. When not specified, the service uses request time.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $to in the query; preserve wire compatibility."
    @query("$to")
    To?: utcDateTime,

    /**
     * OData filter expression.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    Filter?: string,

    /**
     * OData apply expression for aggregations.
     */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listQueryResultsForResourceGroupLevelPolicyAssignment POST contract uses $apply in the query; preserve wire compatibility."
    @query("$apply")
    Apply?: string,
  ): ComponentPolicyStatesQueryResults | ErrorResponse;
}
