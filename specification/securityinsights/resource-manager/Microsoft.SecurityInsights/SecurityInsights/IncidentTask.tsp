import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Incident.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.SecurityInsights;
/**
 * Describes incident task properties
 */
@parentResource(Incident)
model IncidentTask is Azure.ResourceManager.ProxyResource<
  IncidentTaskProperties,
  false
> {
  ...ResourceNameParameter<
    Resource = IncidentTask,
    KeyName = "incidentTaskId",
    SegmentName = "tasks",
    NamePattern = ""
  >;

  /**
   * Etag of the azure resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  etag?: string;
}

@armResourceOperations
interface IncidentTasks {
  /**
   * Gets an incident task.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  get is Extension.Read<OperationalInsights, IncidentTask, Error = CloudError>;

  /**
   * Creates or updates the incident task.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published PUT operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  createOrUpdate is Extension.CreateOrReplaceSync<
    OperationalInsights,
    IncidentTask,
    Error = CloudError
  >;

  /**
   * Delete the incident task.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published DELETE operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  delete is Extension.DeleteSync<
    OperationalInsights,
    IncidentTask,
    Error = CloudError
  >;

  /**
   * Gets all incident tasks.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  list is Extension.ListByTarget<
    OperationalInsights,
    IncidentTask,
    Response = ArmResponse<IncidentTaskList>,
    Error = CloudError
  >;
}

@@doc(IncidentTask.name, "Incident task ID");
@@doc(IncidentTask.properties, "Describes the properties of an incident task");
@@doc(IncidentTasks.createOrUpdate::parameters.resource, "The incident task");
