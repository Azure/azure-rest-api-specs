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
 * Consent for Office365 tenant that already made.
 */
model OfficeConsent
  is Azure.ResourceManager.ProxyResource<OfficeConsentProperties> {
  ...ResourceNameParameter<
    Resource = OfficeConsent,
    KeyName = "consentId",
    SegmentName = "officeConsents",
    NamePattern = ""
  >;
}

@armResourceOperations(#{ omitTags: true })
interface OfficeConsents {
  /**
   * Gets an office365 consent.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Office Consents")
  get is Extension.Read<
    workspaceExternalResource,
    OfficeConsent,
    Error = CloudError
  >;

  /**
   * Delete the office365 consent.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published DELETE operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Office Consents")
  delete is Extension.DeleteSync<
    workspaceExternalResource,
    OfficeConsent,
    Error = CloudError
  >;

  /**
   * Gets all office365 consents.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Office Consents")
  list is Extension.ListByTarget<
    workspaceExternalResource,
    OfficeConsent,
    Response = ArmResponse<OfficeConsentList>,
    Error = CloudError
  >;
}

@@doc(OfficeConsent.name, "consent ID");
@@doc(OfficeConsent.properties, "Office consent properties");

@@added(OfficeConsent, Versions.v2025_10_01_preview);
@@added(OfficeConsents, Versions.v2025_10_01_preview);
