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

/** The mutable properties of a billing-scoped SaaS resource, without location or tags. */
model SaasBillingResourceUpdate is Azure.ResourceManager.Foundations.ResourceUpdateModel<
  SaasBillingResource,
  SaasResourceProperties
>;

/** Request payload for validating mutable billing-scoped SaaS properties without modifying the resource. */
model SaasBillingValidationRequest is SaasBillingResourceUpdate;

/** Proposed billing-scoped SaaS purchase properties, including the caller-chosen resource name. */
model SaasBillingPurchaseValidationProperties {
  ...SaasResourceProperties;

  /** The proposed SaaS resource name within the invoice section. */
  @pattern("^[a-zA-Z0-9-]{3,50}$")
  @minLength(3)
  @maxLength(50)
  name: string;
}

/** Request payload for validating a billing-scoped SaaS purchase before creating the resource. */
model SaasBillingPurchaseValidationRequest {
  /** The proposed purchase properties and resource name. */
  properties: SaasBillingPurchaseValidationProperties;
}

/** Purchase and lifecycle operations for SaaS resources at invoice-section scope. Callers must have the corresponding permission on the billing scope. */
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

  /** Updates mutable properties on an existing billing-scoped SaaS resource asynchronously. */
  update is Extension.CustomPatchAsync<
    SaasInvoiceSection,
    SaasBillingResource,
    SaasBillingResourceUpdate,
    LroHeaders = ArmCombinedLroHeaders<FinalResult = SaasBillingResource> &
      Azure.Core.Foundations.RetryAfterHeader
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

  /** Unsubscribes from a billing-scoped SaaS subscription asynchronously, optionally providing a reason and feedback. The resource remains in Azure but the subscription is cancelled. */
  unsubscribe is Extension.ActionAsync<
    SaasInvoiceSection,
    SaasBillingResource,
    UnsubscribeOptions,
    SaasBillingResource,
    LroHeaders = ArmCombinedLroHeaders<FinalResult = SaasBillingResource> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /** Validates a proposed update to an existing billing-scoped SaaS resource without modifying the resource. */
  @action("validate")
  validateUpdate is Extension.ActionSync<
    SaasInvoiceSection,
    SaasBillingResource,
    SaasBillingValidationRequest,
    ResourceValidationResult
  >;

  /** Validates a proposed SaaS purchase at invoice-section scope without creating a resource. */
  @autoRoute
  @action("validate")
  @armResourceCollectionAction
  @post
  validatePurchase(
    ...Extension.ExtensionParentParameters<
      SaasInvoiceSection,
      SaasBillingResource
    >,

    /** The proposed purchase request to validate. */
    @bodyRoot body: SaasBillingPurchaseValidationRequest,
  ): ArmResponse<ResourceValidationResult> | ErrorResponse;
}
