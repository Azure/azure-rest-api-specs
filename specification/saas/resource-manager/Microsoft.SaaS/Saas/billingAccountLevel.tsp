import "@typespec/rest";
import "@typespec/http";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.Core;
using Azure.ResourceManager;

namespace Microsoft.SaaS;

/** A Microsoft Customer Agreement billing account in accountId:organizationId format. */
alias SaasBillingAccount = Extension.ExternalResource<
  "Microsoft.Billing",
  "billingAccounts",
  "billingAccountName",
  NamePattern = "^[a-zA-Z0-9-]+:[a-zA-Z0-9-]+$",
  Description = "The Microsoft Customer Agreement billing account name in accountId:organizationId format.",
  ParentType = "Tenant"
>;

/** The billing profile used to pay for the SaaS purchase. */
alias SaasBillingProfile = Extension.ExternalChildResource<
  SaasBillingAccount,
  "billingProfiles",
  "billingProfileName",
  NamePattern = "^[a-zA-Z0-9-]+$",
  Description = "The billing profile name within the billing account."
>;

/** The invoice section charged for the SaaS purchase. */
alias SaasInvoiceSection = Extension.ExternalChildResource<
  SaasBillingProfile,
  "invoiceSections",
  "invoiceSectionName",
  NamePattern = "^[a-zA-Z0-9-]+$",
  Description = "The invoice section name within the billing profile."
>;

/** A subscription-less SaaS purchase billed to a Microsoft Customer Agreement invoice section. Use properties.assetId to address the existing tenant-level management API after purchase. */
model SaasBillingResource is ExtensionResource<SaasResourceProperties> {
  ...ResourceNameParameter<
    Resource = SaasBillingResource,
    KeyName = "resourceName",
    SegmentName = "saasresources",
    NamePattern = "^[a-zA-Z0-9-]{3,50}$"
  >;
}

/** Request payload for validating mutable billing-scoped SaaS properties without modifying the resource. */
model SaasBillingValidationRequest is Azure.ResourceManager.Foundations.ResourceUpdateModel<
  SaasBillingResource,
  SaasResourceProperties
>;

/** Purchase and activation operations for SaaS resources at invoice-section scope. Callers must have the corresponding purchase, read, or token-generation permission on the billing scope. */
@armResourceOperations
interface SaasBillingAccountLevel {
  /** Gets a billing-scoped SaaS resource by its caller-chosen name. */
  get is Extension.Read<
    SaasInvoiceSection,
    SaasBillingResource,
    Parameters = ExpandCustomerDataQueryParameter
  >;

  /** Creates or replaces a billing-scoped SaaS resource asynchronously. A valid entitlement productCode is required for a purchase; custom-meter offers are not supported. Repeating an identical request does not create another purchase. Poll the Azure-AsyncOperation URL, then get this resource to retrieve properties.assetId. */
  createOrUpdate is Extension.CreateOrReplaceAsync<
    SaasInvoiceSection,
    SaasBillingResource
  >;

  /** Deletes a billing-scoped SaaS resource asynchronously. Repeating deletion of an absent resource succeeds. */
  delete is Extension.DeleteWithoutOkAsync<
    SaasInvoiceSection,
    SaasBillingResource,
    LroHeaders = ArmCombinedLroHeaders<FinalResult = void> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /** Generates a short-lived publisher fulfillment token for an existing billing-scoped SaaS resource. Requires authorization to generate a token for the purchase's billing scope. */
  listAccessToken is Extension.ActionSync<
    SaasInvoiceSection,
    SaasBillingResource,
    void,
    AccessTokenResult
  >;

  /** Validates a proposed update to an existing billing-scoped SaaS resource without modifying the resource. */
  @action("validate")
  validateUpdate is Extension.ActionSync<
    SaasInvoiceSection,
    SaasBillingResource,
    SaasBillingValidationRequest,
    ResourceValidationResult
  >;
}
