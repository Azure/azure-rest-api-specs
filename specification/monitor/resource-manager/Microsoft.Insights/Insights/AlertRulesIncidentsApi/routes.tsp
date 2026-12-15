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
using Microsoft.Common;

namespace AlertRulesIncidentsApi;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface AlertRuleIncidentsOperationGroup {
  /**
   * Gets an incident associated to an alert rule
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: this published Monitor operation uses the resourcegroups path segment."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @route("/subscriptions/{subscriptionId}/resourcegroups/{resourceGroupName}/providers/microsoft.insights/alertrules/{ruleName}/incidents/{incidentName}")
  @get
  @tag("AlertRuleIncidents")
  get(
    ...ApiVersionParameter,
    ...ResourceGroupParameter,

    /**
     * The name of the rule.
     */
    @path
    ruleName: string,

    /**
     * The name of the incident to retrieve.
     */
    @path
    incidentName: string,

    ...SubscriptionIdParameter,
  ): ArmResponse<Incident> | Microsoft.Common.ErrorResponse;

  /**
   * Gets a list of incidents associated to an alert rule
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: this published Monitor operation uses the resourcegroups path segment."
  @autoRoute
  @get
  @action("incidents")
  @tag("AlertRuleIncidents")
  @list
  listByAlertRule is ArmProviderActionSync<
    Response = IncidentListResult,
    Scope = Extension.ResourceGroup,
    Parameters = {
      /**
       * The name of the rule.
       */
      @path
      @segment("alertrules")
      ruleName: string;
    }
  >;
}
