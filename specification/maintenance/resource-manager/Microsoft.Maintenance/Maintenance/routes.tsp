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
using TypeSpec.Versioning;

namespace Microsoft.Maintenance;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "ScheduledEvents is not modeled as an ARM resource; this group only exposes custom action (POST) operations."
interface ScheduledEventOperationGroup {
  /**
   * Post ScheduledEvents Acknowledgement
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the published scheduled event acknowledgement endpoint uses the resourcegroups path segment."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Custom action POST that acknowledges a ScheduledEvent; not a standard ARM resource lifecycle operation."
  @summary("Post ScheduledEvents Acknowledgement")
  @route("/subscriptions/{subscriptionId}/resourcegroups/{resourceGroupName}/providers/Microsoft.Compute/{resourceType}/{resourceName}/providers/Microsoft.Maintenance/scheduledevents/{scheduledEventId}/acknowledge")
  @post
  acknowledge(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ResourceGroupParameter,

    /**
     * Resource type
     */
    @path
    resourceType: string,

    /**
     * Resource Name
     */
    @path
    resourceName: string,

    /**
     * ScheduledEvents Id. This is a GUID-formatted string (e.g. 00000000-0000-0000-0000-000000000000)
     */
    @path
    scheduledEventId: string,
  ): ArmResponse<ScheduledEventsApproveResponse> | MaintenanceError;

  /**
   * Post List of ScheduledEvents Acknowledgement
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ScheduledEventsListAcknowledgeError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the published scheduled events list acknowledgement endpoint uses the resourcegroups path segment."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Custom action POST that acknowledges a list of ScheduledEvents; not a standard ARM resource lifecycle operation."
  @added(Versions.v2025_10_01_preview)
  @summary("Post ScheduledEvents List Acknowledgement")
  @route("/subscriptions/{subscriptionId}/resourcegroups/{resourceGroupName}/providers/Microsoft.Compute/{resourceType}/{resourceName}/providers/Microsoft.Maintenance/scheduledevents")
  @post
  acknowledgeList(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ResourceGroupParameter,

    /**
     * Resource type
     */
    @path
    resourceType: string,

    /**
     * Resource name
     */
    @path
    resourceName: string,

    @body
    @doc("List of ScheduledEvents Id.")
    scheduledEventsIdList: ScheduledEventsIdList,
  ):
    | ArmResponse<ScheduledEventsApproveResponse>
    | ScheduledEventsListAcknowledgeError;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface ApplyUpdatesOperationGroup {
  /**
   * Apply maintenance updates to resource with parent
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the published apply updates endpoint for a resource with a parent uses the resourcegroups path segment."
  @summary("Apply Updates to resource with parent")
  @route("/subscriptions/{subscriptionId}/resourcegroups/{resourceGroupName}/providers/{providerName}/{resourceParentType}/{resourceParentName}/{resourceType}/{resourceName}/providers/Microsoft.Maintenance/applyUpdates/default")
  @put
  createOrUpdateParent(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ResourceGroupParameter,

    /**
     * Resource provider name
     */
    @path
    providerName: string,

    /**
     * Resource parent type
     */
    @path
    resourceParentType: string,

    /**
     * Resource parent identifier
     */
    @path
    resourceParentName: string,

    /**
     * Resource type
     */
    @path
    resourceType: string,

    /**
     * Resource identifier
     */
    @path
    resourceName: string,
  ):
    | ArmResponse<ApplyUpdate>
    | ArmCreatedResponse<ApplyUpdate>
    | MaintenanceError;

  /**
   * Apply maintenance updates to resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the published apply updates endpoint for a resource uses the resourcegroups path segment."
  @summary("Apply Updates to resource")
  @route("/subscriptions/{subscriptionId}/resourcegroups/{resourceGroupName}/providers/{providerName}/{resourceType}/{resourceName}/providers/Microsoft.Maintenance/applyUpdates/default")
  @put
  createOrUpdate(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ResourceGroupParameter,

    /**
     * Resource provider name
     */
    @path
    providerName: string,

    /**
     * Resource type
     */
    @path
    resourceType: string,

    /**
     * Resource identifier
     */
    @path
    resourceName: string,
  ):
    | ArmResponse<ApplyUpdate>
    | ArmCreatedResponse<ApplyUpdate>
    | MaintenanceError;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface ApplyUpdateForResourceGroupOperationGroup {
  /**
   * Get Configuration records within a subscription and resource group
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @summary("Get Configuration records within a subscription and resource group")
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Maintenance/applyUpdates")
  @get
  @list
  list(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ResourceGroupParameter,
  ): ArmResponse<ListApplyUpdate> | MaintenanceError;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "Suppress expected decorator errors"
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface ConfigurationAssignmentForResourceGroupOperationGroup {
  /**
   * Get Configuration records within a subscription and resource group
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the published resource-scoped configuration assignments list endpoint uses the resourcegroups path segment."
  @summary("Get Configuration records within a subscription and resource group")
  @route("/subscriptions/{subscriptionId}/resourcegroups/{resourceGroupName}/providers/{providerName}/{resourceType}/{resourceName}/providers/Microsoft.Maintenance/configurationAssignments")
  @get
  @list
  list(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ResourceGroupParameter,

    /**
     * Resource provider name
     */
    @path
    providerName: string,

    /**
     * Resource type
     */
    @path
    resourceType: string,

    /**
     * Resource identifier
     */
    @path
    resourceName: string,
  ): ArmResponse<ListConfigurationAssignmentsResult> | MaintenanceError;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface UpdatesOperationGroup {
  /**
   * Get updates to resources.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the published updates list endpoint for a resource with a parent uses the resourcegroups path segment."
  @summary("Get Updates to resource")
  @route("/subscriptions/{subscriptionId}/resourcegroups/{resourceGroupName}/providers/{providerName}/{resourceParentType}/{resourceParentName}/{resourceType}/{resourceName}/providers/Microsoft.Maintenance/updates")
  @get
  @list
  listParent(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ResourceGroupParameter,

    /**
     * Resource provider name
     */
    @path
    providerName: string,

    /**
     * Resource parent type
     */
    @path
    resourceParentType: string,

    /**
     * Resource parent identifier
     */
    @path
    resourceParentName: string,

    /**
     * Resource type
     */
    @path
    resourceType: string,

    /**
     * Resource identifier
     */
    @path
    resourceName: string,
  ): ArmResponse<ListUpdatesResult> | MaintenanceError;

  /**
   * Get updates to resources.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the published updates list endpoint for a resource uses the resourcegroups path segment."
  @summary("Get Updates to resource")
  @route("/subscriptions/{subscriptionId}/resourcegroups/{resourceGroupName}/providers/{providerName}/{resourceType}/{resourceName}/providers/Microsoft.Maintenance/updates")
  @get
  @list
  list(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ResourceGroupParameter,

    /**
     * Resource provider name
     */
    @path
    providerName: string,

    /**
     * Resource type
     */
    @path
    resourceType: string,

    /**
     * Resource identifier
     */
    @path
    resourceName: string,
  ): ArmResponse<ListUpdatesResult> | MaintenanceError;
}
