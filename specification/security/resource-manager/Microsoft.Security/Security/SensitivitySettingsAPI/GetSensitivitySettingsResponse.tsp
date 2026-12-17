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

namespace SensitivitySettingsAPI;
/**
 * Data sensitivity settings for sensitive data discovery
 */
@singleton("current")
@tenantResource
model GetSensitivitySettingsResponse
  is Azure.ResourceManager.ProxyResource<GetSensitivitySettingsResponseProperties> {
  ...ResourceNameParameter<
    Resource = GetSensitivitySettingsResponse,
    KeyName = "sensitivitySetting",
    SegmentName = "sensitivitySettings",
    NamePattern = ""
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations(#{ omitTags: true })
interface GetSensitivitySettingsResponses {
  /**
   * Gets data sensitivity settings for sensitive data discovery
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("sensitivitySettings")
  get is ArmResourceRead<
    GetSensitivitySettingsResponse,
    BaseParameters = Azure.ResourceManager.Foundations.TenantBaseParameters,
    Error = CloudError
  >;

  /**
   * Create or update data sensitivity settings for sensitive data discovery
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing PUT request payload for backward compatibility."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: sensitivity settings use the existing sensitivitySettings/current singleton PUT path."
  @tag("sensitivitySettings")
  createOrUpdate is Azure.ResourceManager.Legacy.CreateOrUpdateSync<
    GetSensitivitySettingsResponse,
    Request = UpdateSensitivitySettingsRequest,
    BaseParameters = Azure.ResourceManager.Foundations.TenantBaseParameters,
    Response = ArmResourceUpdatedResponse<GetSensitivitySettingsResponse>,
    Error = CloudError
  >;

  /**
   * Gets a list with a single sensitivity settings resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is Azure.ResourceManager.Legacy.ArmListSinglePageByParent<
    GetSensitivitySettingsResponse,
    BaseParameters = Azure.ResourceManager.Foundations.TenantBaseParameters,
    Response = ArmResponse<GetSensitivitySettingsListResponse>,
    Error = CloudError
  >;
}

@@doc(GetSensitivitySettingsResponse.name, "");
@@doc(
  GetSensitivitySettingsResponse.properties,
  "The sensitivity settings properties"
);
@@doc(
  GetSensitivitySettingsResponses.createOrUpdate::parameters.resource,
  "The data sensitivity settings to update"
);
