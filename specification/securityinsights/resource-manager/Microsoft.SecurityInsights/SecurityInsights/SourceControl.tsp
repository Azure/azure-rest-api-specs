import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./VirtualResource.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.SecurityInsights;
/**
 * Represents a SourceControl in Azure Security Insights.
 */
model SourceControl is Azure.ResourceManager.ProxyResource<
  SourceControlProperties,
  false
> {
  ...ResourceNameParameter<
    Resource = SourceControl,
    KeyName = "sourceControlId",
    SegmentName = "sourcecontrols",
    NamePattern = ""
  >;

  /**
   * Etag of the azure resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  etag?: string;
}

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations
interface SourceControls {
  /**
   * Gets a source control byt its identifier.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  get is Extension.Read<OperationalInsights, SourceControl, Error = CloudError>;

  /**
   * Creates a source control.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published PUT operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  create is Extension.CreateOrReplaceSync<
    OperationalInsights,
    SourceControl,
    Error = CloudError
  >;

  /**
   * Gets all source controls, without source control items.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  list is Extension.ListByTarget<
    OperationalInsights,
    SourceControl,
    Response = ArmResponse<SourceControlList>,
    Error = CloudError
  >;

  /**
   * Delete a source control.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published POST operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  delete is Extension.ActionSync<
    OperationalInsights,
    SourceControl,
    RepositoryAccessProperties,
    ArmResponse<Warning>,
    Error = CloudError
  >;
}

@@doc(SourceControl.name, "Source control Id");
@@doc(SourceControl.properties, "source control properties");
@@doc(SourceControls.create::parameters.resource, "The SourceControl");
@@doc(
  SourceControls.delete::parameters.body,
  "The repository access credentials."
);
