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
 * Security ML Analytics Setting
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@discriminator("kind")
model SecurityMLAnalyticsSetting
  is Azure.ResourceManager.Legacy.DiscriminatedProxyResource<SecurityMLAnalyticsSettingsKind> {
  ...ResourceNameParameter<
    Resource = SecurityMLAnalyticsSetting,
    KeyName = "settingsResourceName",
    SegmentName = "securityMLAnalyticsSettings",
    NamePattern = ""
  >;

  /**
   * Etag of the azure resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  etag?: string;
}

#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations(#{ omitTags: true })
interface SecurityMLAnalyticsSettings {
  /**
   * Gets the Security ML Analytics Settings.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Security ML Analytics Settings")
  get is Extension.Read<
    OperationalInsights,
    SecurityMLAnalyticsSetting,
    Error = CloudError
  >;

  /**
   * Creates or updates the Security ML Analytics Settings.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published PUT operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Security ML Analytics Settings")
  createOrUpdate is Extension.CreateOrReplaceSync<
    OperationalInsights,
    SecurityMLAnalyticsSetting,
    Error = CloudError
  >;

  /**
   * Delete the Security ML Analytics Settings.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published DELETE operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Security ML Analytics Settings")
  delete is Extension.DeleteSync<
    OperationalInsights,
    SecurityMLAnalyticsSetting,
    Error = CloudError
  >;

  /**
   * Gets all Security ML Analytics Settings.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Security ML Analytics Settings")
  list is Extension.ListByTarget<
    OperationalInsights,
    SecurityMLAnalyticsSetting,
    Response = ArmResponse<SecurityMLAnalyticsSettingsList>,
    Error = CloudError
  >;
}

@@doc(
  SecurityMLAnalyticsSetting.name,
  "Security ML Analytics Settings resource name"
);
@@doc(
  SecurityMLAnalyticsSettings.createOrUpdate::parameters.resource,
  "The security ML Analytics setting"
);
