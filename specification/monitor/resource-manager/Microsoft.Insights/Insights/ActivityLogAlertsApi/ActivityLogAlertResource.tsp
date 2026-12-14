import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace ActivityLogAlertsApi;
/**
 * An Activity Log Alert rule resource.
 */
model ActivityLogAlertResource
  is Azure.ResourceManager.ProxyResource<AlertRuleProperties> {
  ...ResourceNameParameter<
    Resource = ActivityLogAlertResource,
    KeyName = "activityLogAlertName",
    SegmentName = "activityLogAlerts",
    NamePattern = "^[-\\w\\._\\(\\)]+$"
  >;

  /** The tags of the resource. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  tags?: Record<string>;

  /** The location of the resource. Azure Activity Log Alert rules are supported on Global, West Europe and North Europe regions. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read, Lifecycle.Create)
  location?: string;
}

@armResourceOperations(#{ omitTags: true })
interface ActivityLogAlertResources {
  /**
   * Get an Activity Log Alert rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ActivityLogAlertErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  get is ArmResourceRead<
    ActivityLogAlertResource,
    Error = ActivityLogAlertErrorResponse
  >;

  /**
   * Create a new Activity Log Alert rule or update an existing one.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ActivityLogAlertErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    ActivityLogAlertResource,
    Error = ActivityLogAlertErrorResponse
  >;

  /**
   * Updates 'tags' and 'enabled' fields in an existing Alert rule. This method is used to update the Alert rule tags, and to enable or disable the Alert rule. To update other fields use CreateOrUpdate operation.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ActivityLogAlertErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchSync<
    ActivityLogAlertResource,
    PatchModel = AlertRulePatchObject,
    Error = ActivityLogAlertErrorResponse
  >;

  /**
   * Delete an Activity Log Alert rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ActivityLogAlertErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  delete is ArmResourceDeleteSync<
    ActivityLogAlertResource,
    Error = ActivityLogAlertErrorResponse
  >;

  /**
   * Get a list of all Activity Log Alert rules in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ActivityLogAlertErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  listByResourceGroup is ArmResourceListByParent<
    ActivityLogAlertResource,
    Response = ArmResponse<AlertRuleList>,
    Error = ActivityLogAlertErrorResponse
  >;

  /**
   * Get a list of all Activity Log Alert rules in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ActivityLogAlertErrorResponse for its error response."
  listBySubscriptionId is ArmListBySubscription<
    ActivityLogAlertResource,
    Response = ArmResponse<AlertRuleList>,
    Error = ActivityLogAlertErrorResponse
  >;
}

@@doc(
  ActivityLogAlertResource.name,
  "The name of the Activity Log Alert rule."
);
@@doc(
  ActivityLogAlertResource.properties,
  "The Activity Log Alert rule properties of the resource."
);
@@doc(
  ActivityLogAlertResources.createOrUpdate::parameters.resource,
  "The Activity Log Alert rule to create or use for the update."
);
@@doc(
  ActivityLogAlertResources.update::parameters.properties,
  "Parameters supplied to the operation."
);
