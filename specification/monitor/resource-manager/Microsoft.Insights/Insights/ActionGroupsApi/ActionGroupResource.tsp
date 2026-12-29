import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Microsoft.Common;

namespace ActionGroupsApi;
/**
 * An action group resource.
 */
model ActionGroupResource
  is Azure.ResourceManager.TrackedResource<ActionGroup> {
  ...ResourceNameParameter<
    Resource = ActionGroupResource,
    KeyName = "actionGroupName",
    SegmentName = "actionGroups",
    NamePattern = ""
  >;
  ...Azure.ResourceManager.ManagedServiceIdentityProperty;
}

alias ActionGroupResourcesOps = Azure.ResourceManager.Legacy.RoutedOperations<
  ActionGroupResourcesParentParameters,
  ActionGroupResourcesParameters,
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/microsoft.Insights/actionGroups/{actionGroupName}/notificationStatus/{notificationId}",
  }
>;

alias ActionGroupResourcesParentParameters = {
  ...ApiVersionParameter;
  ...SubscriptionIdParameter;
  ...ResourceGroupParameter;

  /**
   * The name of the action group.
   */
  @path
  @segment("actionGroups")
  @key
  actionGroupName: string;
};

alias ActionGroupResourcesParameters = {
  /**
   * The notification id
   */
  @path
  @key
  @segment("notificationStatus")
  notificationId: string;
};

@armResourceOperations(#{ omitTags: true, allowStaticRoutes: true })
interface ActionGroupResources {
  /**
   * Get an action group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  get is ArmResourceRead<
    ActionGroupResource,
    Error = Microsoft.Common.ErrorResponse
  >;

  /**
   * Create a new action group or update an existing one.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    ActionGroupResource,
    Error = Microsoft.Common.ErrorResponse
  >;

  /**
   * Updates an existing action group's tags. To update other fields use the CreateOrUpdate method.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchSync<
    ActionGroupResource,
    PatchModel = ActionGroupPatchBody,
    Error = Microsoft.Common.ErrorResponse
  >;

  /**
   * Delete an action group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  delete is ArmResourceDeleteSync<
    ActionGroupResource,
    Error = Microsoft.Common.ErrorResponse
  >;

  /**
   * Get a list of all action groups in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  listByResourceGroup is ArmResourceListByParent<
    ActionGroupResource,
    Response = ArmResponse<ActionGroupList>,
    Error = Microsoft.Common.ErrorResponse
  >;

  /**
   * Get a list of all action groups in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  listBySubscriptionId is ArmListBySubscription<
    ActionGroupResource,
    Response = ArmResponse<ActionGroupList>,
    Error = Microsoft.Common.ErrorResponse
  >;

  /**
   * Send test notifications to a set of provided receivers
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method ActionGroups.createNotificationsAtActionGroupResourceLevel."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  @action("createNotifications")
  createNotificationsAtActionGroupResourceLevel is ArmResourceActionAsync<
    ActionGroupResource,
    NotificationRequestBody,
    Response = TestNotificationDetailsResponse,
    Error = Microsoft.Common.ErrorResponse
  >;

  /**
   * Get the test notifications by the notification id
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method ActionGroups.getTestNotificationsAtActionGroupResourceLevel."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @get
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Insights/actionGroups/{actionGroupName}/notificationStatus/{notificationId}")
  getTestNotificationsAtActionGroupResourceLevel is ActionGroupResourcesOps.ActionSync<
    ActionGroupResource,
    void,
    Response = TestNotificationDetailsResponse,
    OverrideErrorType = Microsoft.Common.ErrorResponse
  >;

  /**
   * Enable a receiver in an action group. This changes the receiver's status from Disabled to Enabled. This operation is only supported for Email or SMS receivers.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse and returns HTTP 409 without an error response body."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published ActionGroups_EnableReceiver POST response is HTTP 200 without a body."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("subscribe")
  enableReceiver is ArmResourceActionSync<
    ActionGroupResource,
    EnableRequest,
    Response = OkResponse | ArmConflictErrorResponse,
    Error = Microsoft.Common.ErrorResponse
  >;
}

@@doc(ActionGroupResource.name, "The name of the action group.");
@@doc(
  ActionGroupResource.properties,
  "The action groups properties of the resource."
);
@@doc(
  ActionGroupResources.createOrUpdate::parameters.resource,
  "The action group to create or use for the update."
);
@@doc(
  ActionGroupResources.update::parameters.properties,
  "Parameters supplied to the operation."
);
@@doc(
  ActionGroupResources.createNotificationsAtActionGroupResourceLevel::parameters.body,
  "The notification request body which includes the contact details"
);
@@doc(
  ActionGroupResources.enableReceiver::parameters.body,
  "The receiver to re-enable."
);
