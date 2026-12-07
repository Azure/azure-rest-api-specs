import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.SecurityInsights;
/**
 * The workspace manager group
 */
model WorkspaceManagerGroup
  is Azure.ResourceManager.ProxyResource<WorkspaceManagerGroupProperties> {
  ...ResourceNameParameter<
    Resource = WorkspaceManagerGroup,
    KeyName = "workspaceManagerGroupName",
    SegmentName = "workspaceManagerGroups",
    NamePattern = "^[A-Za-z0-9][A-Za-z0-9-]+[A-Za-z0-9]$"
  >;

  /**
   * Resource Etag.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;
}

@armResourceOperations(#{ omitTags: true })
interface WorkspaceManagerGroups {
  /**
   * Gets a workspace manager group
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("workspaceManagerGroups")
  get is Extension.Read<workspaceExternalResource, WorkspaceManagerGroup>;

  /**
   * Creates or updates a workspace manager group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published PUT operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("workspaceManagerGroups")
  createOrUpdate is Extension.CreateOrReplaceSync<
    workspaceExternalResource,
    WorkspaceManagerGroup
  >;

  /**
   * Deletes a workspace manager group
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published DELETE operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("workspaceManagerGroups")
  delete is Extension.DeleteSync<
    workspaceExternalResource,
    WorkspaceManagerGroup
  >;

  /**
   * Gets all workspace manager groups in the Sentinel workspace manager
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("workspaceManagerGroups")
  list is Extension.ListByTarget<
    workspaceExternalResource,
    WorkspaceManagerGroup,
    Parameters = {
      /**
       * Sorts the results. Optional.
       */
      @query("$orderby")
      $orderby?: string;

      /**
       * Returns only the first n results. Optional.
       */
      @query("$top")
      $top?: int32;

      /**
       * Skiptoken is only used if a previous operation returned a partial result. If a previous response contains a nextLink element, the value of the nextLink element will include a skiptoken parameter that specifies a starting point to use for subsequent calls. Optional.
       */
      @query("$skipToken")
      $skipToken?: string;
    },
    Response = ArmResponse<WorkspaceManagerGroupList>
  >;
}

@@doc(WorkspaceManagerGroup.name, "The name of the workspace manager group");
@@doc(WorkspaceManagerGroup.properties, "The workspace manager group object");
@@doc(
  WorkspaceManagerGroups.createOrUpdate::parameters.resource,
  "The workspace manager group object"
);

@@added(WorkspaceManagerGroup, Versions.v2025_10_01_preview);
@@added(WorkspaceManagerGroups, Versions.v2025_10_01_preview);
