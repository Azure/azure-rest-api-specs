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
// FIXME: Settings has no properties property
/**
 * The Setting.
 */
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@discriminator("kind")
model Settings
  is Azure.ResourceManager.Legacy.DiscriminatedProxyResource<SettingKind> {
  ...ResourceNameParameter<
    Resource = Settings,
    KeyName = "settingsName",
    SegmentName = "settings",
    NamePattern = "^[a-zA-Z][a-zA-Z0-9]*$"
  >;

  /**
   * Etag of the azure resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  etag?: string;
}

@armResourceOperations(#{ omitTags: true })
interface ProductSettings {
  /**
   * Gets a setting.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Settings")
  get is Extension.Read<
    workspaceExternalResource,
    Settings,
    Error = CloudError
  >;

  /**
   * Updates setting.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published PUT operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Settings")
  update is Extension.CreateOrReplaceSync<
    workspaceExternalResource,
    Settings,
    Error = CloudError
  >;

  /**
   * Delete setting of the product.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published DELETE operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Settings")
  delete is Extension.DeleteSync<
    workspaceExternalResource,
    Settings,
    Error = CloudError
  >;

  /**
   * List of all the settings
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Settings")
  list is Extension.ListByTarget<
    workspaceExternalResource,
    Settings,
    Response = ArmResponse<SettingList>,
    Error = CloudError
  >;
}

@@doc(
  Settings.name,
  "The setting name. Supports - Anomalies, EyesOn, EntityAnalytics, Ueba"
);
@@doc(ProductSettings.update::parameters.resource, "The setting");

@@added(Settings, Versions.v2025_10_01_preview);
@@added(ProductSettings, Versions.v2025_10_01_preview);
