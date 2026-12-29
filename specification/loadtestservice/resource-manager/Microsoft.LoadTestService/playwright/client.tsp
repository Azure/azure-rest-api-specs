import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Playwright.Management;

@@clientName(Playwright.Management, "PlaywrightMgmtClient", "python");
@@clientName(Playwright.Management, "PlaywrightManagementClient", "javascript");

@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityResponse,
  "PlaywrightNameAvailabilityResult",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityResponse.nameAvailable,
  "IsNameAvailable",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityRequest,
  "PlaywrightNameAvailabilityContent",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityReason,
  "PlaywrightNameUnavailableReason",
  "csharp"
);
@@clientName(
  PlaywrightWorkspaces.checkNameAvailability,
  "CheckPlaywrightNameAvailability",
  "csharp"
);

@@clientName(QuotaName, "PlaywrightQuotaName", "csharp");
@@clientName(ProvisioningState, "PlaywrightProvisioningState", "csharp");
@@clientName(EnablementStatus, "PlaywrightEnablementStatus", "csharp");
@@clientName(FreeTrialProperties, "PlaywrightFreeTrialProperties", "csharp");
@@clientName(FreeTrialState, "PlaywrightFreeTrialState", "csharp");

// The service model abbreviates authentication; expand the C# type name without changing the wire contract.
@@clientName(WebBotAuthSettings, "WebBotAuthenticationSettings", "csharp");
// The service's Update model is a PATCH-only payload; expand authentication and use Patch to describe partial updates.
@@clientName(
  WebBotAuthSettingsUpdate,
  "WebBotAuthenticationSettingsPatch",
  "csharp"
);
// Expand the signing-key type's service abbreviation consistently with the authentication settings.
@@clientName(WebBotAuthSigningKey, "WebBotAuthenticationSigningKey", "csharp");
// Preserve the webBotAuth JSON name while expanding the public C# property and model-factory parameter.
@@clientName(
  PlaywrightWorkspaceProperties.webBotAuth,
  "WebBotAuthentication",
  "csharp"
);
// PATCH declares a separate property, so it needs the same C# rename to avoid retaining the abbreviated API.
@@clientName(
  PlaywrightWorkspacePatchProperties.webBotAuth,
  "WebBotAuthentication",
  "csharp"
);

// This service-specific identity reference differs from ARM's ManagedServiceIdentity; qualify its otherwise generic C# name.
@@clientName(ManagedIdentity, "PlaywrightManagedIdentity", "csharp");
// The service's generic type field would expose an ambiguous C# Type property; name the identity kind explicitly without changing JSON.
@@clientName(ManagedIdentity.type, "IdentityType", "csharp");
// The generic service enum name collides with other management SDKs; qualify it to match the identity reference.
@@clientName(IdentityType, "PlaywrightManagedIdentityType", "csharp");
