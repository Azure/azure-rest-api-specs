import "./main.tsp";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Azure.Core;
using Azure.ResourceManager;
using Microsoft.SaaS;

@@clientName(Microsoft.SaaS, "MarketPlaceSaaSMgmtClient", "python");

// Name availability
@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityRequest,
  "SaasNameAvailabilityContent",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityRequest.type,
  "ResourceType",
  "csharp"
);
@@alternateType(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityRequest.type,
  armResourceType,
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityResponse,
  "SaasNameAvailabilityResult",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityResponse.nameAvailable,
  "IsNameAvailable",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityReason,
  "SaasNameUnavailableReason",
  "csharp"
);
@@clientName(
  SaasSubscriptionLevelGlobal.checkNameAvailability,
  "CheckSaasNameAvailability",
  "csharp"
);

// Access token
@@clientName(AccessTokenResult, "SaasAccessTokenResult", "csharp");
@@alternateType(AccessTokenResult.publisherOfferBaseUri, url, "csharp");
@@alternateType(AccessTokenResult.offerUriWithToken, url, "csharp");

// Validation
@@clientName(
  SaasBillingPurchaseValidationRequest,
  "SaasBillingPurchaseValidationContent",
  "csharp"
);
@@clientName(
  SaasBillingAccountLevel.validatePurchase,
  "ValidateSaasBillingPurchase",
  "csharp"
);
@@clientName(
  SaasPurchaseValidationRequest,
  "SaasPurchaseValidationContent",
  "csharp"
);
@@clientName(
  ResourceValidationResult,
  "SaasResourceValidationResult",
  "csharp"
);
@@clientName(ResourceValidationError, "SaasResourceValidationError", "csharp");

// Enums / unions
@@clientName(
  SubscriptionStatusReason,
  "SaasSubscriptionStatusReason",
  "csharp"
);
@@clientName(DeletionSource, "SaasDeletionSource", "csharp");
@@clientName(PatchIntent, "SaasPatchIntent", "csharp");

// Unsubscribe
@@clientName(UnsubscribeOptions, "SaasUnsubscribeConfig", "csharp");
@@clientName(UnsubscribeOptions.unsubscribeOnly, "IsUnsubscribeOnly", "csharp");

// Properties
@@clientName(SaasResourceProperties.autoRenew, "IsAutoRenew", "csharp");

// Resources (remove Resource infix from Data/Collection)
@@clientName(SaasResource, "Saas", "csharp");
@@clientName(SaasTenantResource, "SaasTenant", "csharp");
@@clientName(SaasBillingResource, "SaasBilling", "csharp");
@@clientName(SaasBillingResourceUpdate, "SaasBillingPatch", "csharp");

// Hide LRO polling operation status endpoints from C# SDK public API
@@scope(SaasOperationStatuses.getTenantOperationStatus, "!csharp");
@@scope(SaasOperationStatuses.getSubscriptionOperationStatus, "!csharp");
