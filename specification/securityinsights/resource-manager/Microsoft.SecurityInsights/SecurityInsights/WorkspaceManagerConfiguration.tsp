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
 * The workspace manager configuration
 */
model WorkspaceManagerConfiguration
  is Azure.ResourceManager.ProxyResource<WorkspaceManagerConfigurationProperties> {
  ...ResourceNameParameter<
    Resource = WorkspaceManagerConfiguration,
    KeyName = "workspaceManagerConfigurationName",
    SegmentName = "workspaceManagerConfigurations",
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
interface WorkspaceManagerConfigurations {
  /**
   * Gets a workspace manager configuration
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("workspaceManagerConfigurations")
  get is Extension.Read<
    workspaceExternalResource,
    WorkspaceManagerConfiguration
  >;

  /**
   * Creates or updates a workspace manager configuration.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published PUT operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("workspaceManagerConfigurations")
  createOrUpdate is Extension.CreateOrReplaceSync<
    workspaceExternalResource,
    WorkspaceManagerConfiguration
  >;

  /**
   * Deletes a workspace manager configuration
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published DELETE operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("workspaceManagerConfigurations")
  delete is Extension.DeleteSync<
    workspaceExternalResource,
    WorkspaceManagerConfiguration
  >;

  /**
   * Gets all workspace manager configurations for a Sentinel workspace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("workspaceManagerConfigurations")
  list is Extension.ListByTarget<
    workspaceExternalResource,
    WorkspaceManagerConfiguration,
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
    Response = ArmResponse<WorkspaceManagerConfigurationList>
  >;
}

@@doc(
  WorkspaceManagerConfiguration.name,
  "The name of the workspace manager configuration"
);
@@doc(
  WorkspaceManagerConfiguration.properties,
  "The workspace manager configuration object"
);
@@doc(
  WorkspaceManagerConfigurations.createOrUpdate::parameters.resource,
  "The workspace manager configuration"
);

@@added(WorkspaceManagerConfiguration, Versions.v2025_10_01_preview);
@@added(WorkspaceManagerConfigurations, Versions.v2025_10_01_preview);
