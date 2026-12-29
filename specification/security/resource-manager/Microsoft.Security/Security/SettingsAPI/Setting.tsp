import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "../Common/main.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Common;

namespace SettingsAPI;
// FIXME: Setting has no properties property
/**
 * The kind of the security setting
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-resource-manager/no-empty-model" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Deprecated pattern in legacy API"
@subscriptionResource
@discriminator("kind")
model Setting
  is Azure.ResourceManager.Legacy.DiscriminatedProxyResource<KindType = SettingKind> {
  ...ResourceNameParameter<
    Resource = Setting,
    KeyName = "settingName",
    SegmentName = "settings",
    NamePattern = "",
    Type = SettingName
  >;
}

@@doc(Setting.kind, "the kind of the settings string");
@@pattern(Setting.kind, "");
@@visibility(Setting.kind, Lifecycle.Update);

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations
interface Settings {
  /**
   * Settings of different configurations in Microsoft Defender for Cloud
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<
    Setting,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Error = CloudError
  >;

  /**
   * updating settings about different configurations in Microsoft Defender for Cloud
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  update is ArmResourceCreateOrReplaceSync<
    Setting,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Response = ArmResourceUpdatedResponse<Setting>,
    Error = CloudError
  >;

  /**
   * Settings about different configurations in Microsoft Defender for Cloud
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is ArmResourceListByParent<
    Setting,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Response = ArmResponse<SettingsList>,
    Error = CloudError
  >;
}

@@doc(Setting.name, "The name of the setting");
@@doc(Settings.update::parameters.resource, "Setting object");
