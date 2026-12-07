import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./AlertRule.tsp";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;

namespace Microsoft.SecurityInsights;
/**
 * Action for alert rule.
 */
@parentResource(AlertRule)
model ActionResponse
  is Azure.ResourceManager.ProxyResource<ActionResponseProperties> {
  ...ResourceNameParameter<
    Resource = ActionResponse,
    KeyName = "actionId",
    SegmentName = "actions",
    NamePattern = ""
  >;

  /**
   * Etag of the action.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  etag?: string;
}

@armResourceOperations(#{ omitTags: true })
interface ActionResponses {
  /**
   * Gets the action of alert rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Actions")
  get is Extension.Read<
    OperationalInsights,
    ActionResponse,
    Error = CloudError
  >;

  /**
   * Creates or updates the action of alert rule.
   */
  // Customized resource creation, since request body isn't the resource itself
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published PUT operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @autoRoute
  @put
  @tag("Actions")
  createOrUpdate is Azure.ResourceManager.Foundations.ArmCreateOperation<
    Azure.ResourceManager.Extension.ExtensionInstanceParameters<
      OperationalInsights,
      ActionResponse
    >,
    ActionRequest,
    | ArmResourceUpdatedResponse<ActionResponse>
    | ArmResourceCreatedSyncResponse<ActionResponse>,
    ErrorResponse = CloudError
  >;

  /**
   * Delete the action of alert rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published DELETE operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Actions")
  delete is Extension.DeleteSync<
    OperationalInsights,
    ActionResponse,
    Error = CloudError
  >;

  /**
   * Gets all actions of alert rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Actions")
  listByAlertRule is Extension.ListByTarget<
    OperationalInsights,
    ActionResponse,
    Response = ArmResponse<ActionsList>,
    Error = CloudError
  >;
}

@@doc(ActionResponse.name, "Action ID");
@@doc(ActionResponse.properties, "Action properties for get request");
@@doc(ActionResponses.createOrUpdate::parameters.resource, "The action");
