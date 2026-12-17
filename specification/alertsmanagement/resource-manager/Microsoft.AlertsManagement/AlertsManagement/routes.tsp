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

namespace Microsoft.AlertsManagement;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface AlertsOperationGroup {
  /**
   * List alerts meta data information based on value of identifier parameter.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: Preserve the published AlertsManagementErrorResponse payload."
  @autoRoute
  @get
  @action("alertsMetaData")
  metaData is ArmProviderActionSync<
    Response = AlertsMetaData,
    Parameters = {
      /**
       * Identification of the information to be retrieved by API call.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing identifier query parameter in the operation contract."
      @query("identifier")
      identifier: Identifier;
    },
    Error = AlertsManagementErrorResponse
  >;
  /**
   * Get a summarized count of your alerts grouped by various parameters (e.g. grouping by 'Severity' returns the count of alerts for each severity).
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: Preserve the published AlertsManagementErrorResponse payload."
  @autoRoute
  @get
  @action("alertsSummary")
  getSummary is ArmProviderActionSync<
    Response = AlertsSummary,
    Scope = ExtensionActionScope,
    Parameters = {
      /**
       * This parameter allows the result set to be grouped by input fields. For example, groupby=severity,alertstate.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing groupby query parameter in the operation contract."
      @query("groupby")
      groupby: AlertsSummaryGroupByFields;

      /**
       * Include count of the SmartGroups as part of the summary. Default value is 'false'.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing includeSmartGroupsCount query parameter in the operation contract."
      @query("includeSmartGroupsCount")
      includeSmartGroupsCount?: boolean;

      /**
       * Filter by target resource( which is full ARM ID) Default value is select all.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing targetResource query parameter in the operation contract."
      @query("targetResource")
      targetResource?: string;

      /**
       * Filter by target resource type. Default value is select all.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing targetResourceType query parameter in the operation contract."
      @query("targetResourceType")
      targetResourceType?: string;

      /**
       * Filter by target resource group name. Default value is select all.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing targetResourceGroup query parameter in the operation contract."
      @query("targetResourceGroup")
      targetResourceGroup?: string;

      /**
       * Filter by monitor service which generates the alert instance. Default value is select all.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing monitorService query parameter in the operation contract."
      @query("monitorService")
      monitorService?: MonitorService;

      /**
       * Filter by monitor condition which is either 'Fired' or 'Resolved'. Default value is to select all.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing monitorCondition query parameter in the operation contract."
      @query("monitorCondition")
      monitorCondition?: MonitorCondition;

      /**
       * Filter by severity.  Default value is select all.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing severity query parameter in the operation contract."
      @query("severity")
      severity?: Severity;

      /**
       * Filter by state of the alert instance. Default value is to select all.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing alertState query parameter in the operation contract."
      @query("alertState")
      alertState?: AlertState;

      /**
       * Filter by specific alert rule.  Default value is to select all.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing alertRule query parameter in the operation contract."
      @query("alertRule")
      alertRule?: string;

      /**
       * Filter by time range by below listed values. Default value is 1 day.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing timeRange query parameter in the operation contract."
      @query("timeRange")
      timeRange?: TimeRange;

      /**
       * Filter by custom time range in the format <start-time>/<end-time>  where time is in (ISO-8601 format)'. Permissible values is within 30 days from  query time. Either timeRange or customTimeRange could be used but not both. Default is none.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing customTimeRange query parameter in the operation contract."
      @query("customTimeRange")
      customTimeRange?: string;
    },
    Error = AlertsManagementErrorResponse
  >;
}
