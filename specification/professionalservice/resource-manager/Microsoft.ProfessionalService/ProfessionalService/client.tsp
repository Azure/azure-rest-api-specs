import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Azure.Core;
using Microsoft.ProfessionalService;

@@clientName(
  Microsoft.ProfessionalService,
  "MarketPlaceProfessionalServiceMgmtClient",
  "python"
);

@@clientName(UnsubscribeOptions, "UnsubscribeConfig", "csharp");
@@clientName(ProfessionalServiceResource, "ProfessionalService", "csharp");
@@clientName(
  ProfessionalServiceResourceProperties.autoRenew,
  "IsAutoRenew",
  "csharp"
);

@@clientName(
  UnsubscribeOptions,
  "ProfessionalServiceUnsubscribeContent",
  "csharp"
);
@@clientName(UnsubscribeOptions.unsubscribeOnly, "IsUnsubscribeOnly", "csharp");

@@clientName(
  ProfessionalServicePurchaseValidationRequest,
  "ProfessionalServicePurchaseValidationContent",
  "csharp"
);
@@clientName(
  ResourceValidationResult,
  "ProfessionalServiceValidationResult",
  "csharp"
);
@@clientName(
  ResourceValidationError,
  "ProfessionalServiceValidationError",
  "csharp"
);

@@clientName(DeletionSource, "ProfessionalServiceDeletionSource", "csharp");
@@clientName(
  SubscriptionStatusReason,
  "ProfessionalServiceSubscriptionStatusReason",
  "csharp"
);
@@clientName(
  ProfessionalServiceResourceStatus,
  "ProfessionalServiceSubscriptionStatus",
  "csharp"
);

@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityRequest,
  "ProfessionalServiceNameAvailabilityContent",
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
  "ProfessionalServiceNameAvailabilityResult",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityResponse.nameAvailable,
  "IsNameAvailable",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityReason,
  "ProfessionalServiceNameUnavailableReason",
  "csharp"
);
@@clientName(
  ProfessionalServiceSubscriptionLevelGlobal.checkNameAvailability,
  "CheckProfessionalServiceNameAvailability",
  "csharp"
);
// Hide LRO polling operation status endpoint from C# SDK public API
@@scope(
  ProfessionalServiceOperationStatuses.getSubscriptionOperationStatus,
  "!csharp"
);

@@clientDoc(
  ProfessionalServiceResourceProperties.purchaserEmail,
  """
    The purchaser email. Server-derived from authenticated identity. Read-only.
    Customer data (PII) is never returned in list, PUT, PATCH, or default point GET
    responses. It is returned exclusively on single-resource point GET when the
    caller explicitly passes `$expandCustomerData=true` (per `ARG002`). Callers must
    have appropriate authorization and handle the value per GDPR requirements.
    This optional property is on the shared resource model because `RPC-Get-V1-10`
    requires collection GET `value[]` to use the same schema as point GET.
    The `@secret` annotation provides SDK secret metadata, but does not redact raw
    HTTP response bodies in .NET diagnostic content logs. Keep
    `ArmClientOptions.Diagnostics.IsLoggingContentEnabled` disabled when requesting
    customer data.
    """,
  DocumentationMode.replace,
  "csharp"
);
@@clientDoc(
  ProfessionalServicePurchaseValidationProperties.purchaserEmail,
  """
    The purchaser email. Server-derived from authenticated identity. Read-only.
    Customer data (PII) is never returned in list, PUT, PATCH, or default point GET
    responses. It is returned exclusively on single-resource point GET when the
    caller explicitly passes `$expandCustomerData=true` (per `ARG002`). Callers must
    have appropriate authorization and handle the value per GDPR requirements.
    This optional property is on the shared resource model because `RPC-Get-V1-10`
    requires collection GET `value[]` to use the same schema as point GET.
    The `@secret` annotation provides SDK secret metadata, but does not redact raw
    HTTP response bodies in .NET diagnostic content logs. Keep
    `ArmClientOptions.Diagnostics.IsLoggingContentEnabled` disabled when requesting
    customer data.
    """,
  DocumentationMode.replace,
  "csharp"
);
