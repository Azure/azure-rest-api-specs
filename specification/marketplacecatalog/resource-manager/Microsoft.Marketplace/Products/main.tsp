import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./product.tsp";
import "./parameters.tsp";

using Http;
using Rest;
using Versioning;
using Azure.ResourceManager;

/** Microsoft.Marketplace Resource Provider management API. */
@armProviderNamespace
@service(#{ title: "Microsoft.Marketplace management service" })
@versioned(Versions)
namespace Microsoft.Marketplace;

/** The available API versions. */
enum Versions {
  @armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v5)
  v2025_05_01: "2025-05-01",
}

/** Product resource */
model Products is ProxyResource<ProductSummary> {
  ...ResourceNameParameter<Products>;
}

/** Product resource */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published ProductSingle resource does not expose the standard ARM LIST operation."
model ProductSingle is ProxyResource<ProductDetails> {
  ...ResourceNameParameter<ProductSingle>;
}

interface Operations extends Azure.ResourceManager.Operations {}

@armResourceOperations(Products)
interface ProductList {
  /** Lists products for tenant. */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DiscoveryErrorPayload for its error response."
  @route("/providers/Microsoft.Marketplace/products")
  @get
  @armResourceList(ProductSummary)
  listByTenant(
    ...ApiVersionParameter,

    #suppress "@azure-tools/typespec-azure-core/no-localized-doc-links" "Back compat: Existing documentation link contains a locale segment; kept unchanged to avoid emitted OpenAPI diffs."
    @doc(MarketParameterDescription)
    @query
    market?: string,

    @doc(LanguageParameterDescription)
    @query
    language?: string = "en",

    @doc(ExcludePublicParameterDescription)
    @query
    excludePublicOffersAndPublicPlans?: boolean = false,

    @doc(FilterOdataParameterDescription)
    @query
    $filter?: string,

    @doc(SelectOdataParameterDescription)
    @query
    $select?: string,

    @doc(ExpandOdataParameterDescription)
    @query
    $expand?: string,

    @doc(OrderByOdataParameterDescription)
    @query
    $orderBy?: string,

    @doc(SearchParameterDescription)
    @query
    $search?: string,
  ):
    | ArmResponse<ResourceListCustomResult<ProductSummary>>
    | DiscoveryErrorPayload;

  /** Lists products for subscription. */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DiscoveryErrorPayload for its error response."
  listBySubscription is ArmListBySubscriptionCustom<
    Products,
    Parameters = {
      @doc(LanguageParameterDescription)
      @query
      language?: string = "en";

      @doc(ExcludePublicParameterDescription)
      @query
      excludePublicOffersAndPublicPlans?: boolean = false;

      @doc(FilterOdataParameterDescription)
      @query
      $filter?: string;

      @doc(SelectOdataParameterDescription)
      @query
      $select?: string;

      @doc(ExpandOdataParameterDescription)
      @query
      $expand?: string;

      @doc(OrderByOdataParameterDescription)
      @query
      $orderBy?: string;

      @doc(SearchParameterDescription)
      @query
      $search?: string;
    },
    Response = ResourceListCustomResult<ProductSummary>
  >;

  /** Lists products for billing account. */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DiscoveryErrorPayload for its error response."
  listByBillingAccount is ArmListByBillingAccount<
    Products,
    Parameters = {
      @doc(LanguageParameterDescription)
      @query
      language?: string = "en";

      @doc(ExcludePublicParameterDescription)
      @query
      excludePublicOffersAndPublicPlans?: boolean = false;

      @doc(LocationsarameterDescription)
      @query
      locations?: string;

      @doc(FilterOdataParameterDescription)
      @query
      $filter?: string;

      @doc(SelectOdataParameterDescription)
      @query
      $select?: string;

      @doc(ExpandOdataParameterDescription)
      @query
      $expand?: string;

      @doc(OrderByOdataParameterDescription)
      @query
      $orderBy?: string;

      @doc(SearchParameterDescription)
      @query
      $search?: string;
    },
    Response = ResourceListCustomResult<ProductSummary>
  >;

  /** Lists products for billing profile. */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DiscoveryErrorPayload for its error response."
  listByBillingProfile is ArmListByBillingProfile<
    Products,
    Parameters = {
      @doc(LanguageParameterDescription)
      @query
      language?: string = "en";

      @doc(ExcludePublicParameterDescription)
      @query
      excludePublicOffersAndPublicPlans?: boolean = false;

      @doc(LocationsarameterDescription)
      @query
      locations?: string;

      @doc(FilterOdataParameterDescription)
      @query
      $filter?: string;

      @doc(SelectOdataParameterDescription)
      @query
      $select?: string;

      @doc(ExpandOdataParameterDescription)
      @query
      $expand?: string;

      @doc(OrderByOdataParameterDescription)
      @query
      $orderBy?: string;

      @doc(SearchParameterDescription)
      @query
      $search?: string;
    },
    Response = ResourceListCustomResult<ProductSummary>
  >;
}

@armResourceOperations(ProductSingle)
interface ProductGet {
  /** Gets a single product by tenant. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing resource response contract for backward compatibility."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DiscoveryErrorPayload for its error response."
  @autoRoute
  @get
  @armResourceRead(ProductSingle)
  getByTenant(
    ...ApiVersionParameter,
    ...ProductIdParameter,

    #suppress "@azure-tools/typespec-azure-core/no-localized-doc-links" "Back compat: Existing documentation link contains a locale segment; kept unchanged to avoid emitted OpenAPI diffs."
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByTenant.market retains the market query parameter for GET operations; preserve wire compatibility."
    @doc(MarketSingleParameterDescription)
    @query
    market: string,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByTenant.includeStopSoldPlans retains the includeStopSoldPlans query parameter for GET operations; preserve wire compatibility."
    @doc(IncludeStopSoldPlansParameterDescription)
    @query
    includeStopSoldPlans?: boolean = false,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByTenant.language retains the language query parameter for GET operations; preserve wire compatibility."
    @doc(LanguageParameterDescription)
    @query
    language?: string,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByTenant.pricingAudience retains the pricingAudience query parameter for GET operations; preserve wire compatibility."
    @doc(PricingAudienceParameterDescription)
    @query
    pricingAudience?: string,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByTenant.includeHiddenPlans retains the includeHiddenPlans query parameter for GET operations; preserve wire compatibility."
    @doc(IncludeHiddenPlansParameterDescription)
    @query
    includeHiddenPlans?: boolean = false,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByTenant.includeServiceInstructionTemplates retains the includeServiceInstructionTemplates query parameter for GET operations; preserve wire compatibility."
    @doc(IncludeServiceInstructionTemplatesParameterDescription)
    @query
    includeServiceInstructionTemplates?: boolean = false,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByTenant.planId retains the planId query parameter for GET operations; preserve wire compatibility."
    @doc(PlanIdParameterDescription)
    @query
    planId?: string,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByTenant.skuId retains the skuId query parameter for GET operations; preserve wire compatibility."
    @doc(SkuIdParameterDescription)
    @query
    skuId?: string,
  ): ArmResponse<ProductDetails> | DiscoveryErrorPayload;

  /** Gets a single product by subscription. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing resource response contract for backward compatibility."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DiscoveryErrorPayload for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-resource-name-conflict" "Back compat: Preserve the existing logical resource name to avoid changing generated SDK resource and collection names."
  @autoRoute
  @get
  @armResourceRead(ProductSingle)
  getBySubscription(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ProductIdParameter,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getBySubscription.includeStopSoldPlans retains the includeStopSoldPlans query parameter for GET operations; preserve wire compatibility."
    @doc(IncludeStopSoldPlansParameterDescription)
    @query
    includeStopSoldPlans?: boolean,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getBySubscription.language retains the language query parameter for GET operations; preserve wire compatibility."
    @doc(LanguageParameterDescription)
    @query
    language?: string,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getBySubscription.includeHiddenPlans retains the includeHiddenPlans query parameter for GET operations; preserve wire compatibility."
    @doc(IncludeHiddenPlansParameterDescription)
    @query
    includeHiddenPlans?: boolean = false,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getBySubscription.includeServiceInstructionTemplates retains the includeServiceInstructionTemplates query parameter for GET operations; preserve wire compatibility."
    @doc(IncludeServiceInstructionTemplatesParameterDescription)
    @query
    includeServiceInstructionTemplates?: boolean = false,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getBySubscription.planId retains the planId query parameter for GET operations; preserve wire compatibility."
    @doc(PlanIdParameterDescription)
    @query
    planId?: string,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getBySubscription.skuId retains the skuId query parameter for GET operations; preserve wire compatibility."
    @doc(SkuIdParameterDescription)
    @query
    skuId?: string,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getBySubscription.lookUpOfferInTenantLevel retains the lookUpOfferInTenantLevel query parameter for GET operations; preserve wire compatibility."
    @doc(LookUpOfferInTenantLevelParameterDescription)
    @query
    lookUpOfferInTenantLevel?: boolean = false,
  ): ArmResponse<ProductDetails> | DiscoveryErrorPayload;

  /** Gets a single product by billing account. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing resource response contract for backward compatibility."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DiscoveryErrorPayload for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-resource-name-conflict" "Back compat: Preserve the existing logical resource name to avoid changing generated SDK resource and collection names."
  @autoRoute
  @get
  @armResourceRead(ProductSingle)
  getByBillingAccount(
    ...ApiVersionParameter,
    ...BillingAccountIdParameter,
    ...ProductIdParameter,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByBillingAccount.includeStopSoldPlans retains the includeStopSoldPlans query parameter for GET operations; preserve wire compatibility."
    @doc(IncludeStopSoldPlansParameterDescription)
    @query
    includeStopSoldPlans?: boolean,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByBillingAccount.language retains the language query parameter for GET operations; preserve wire compatibility."
    @doc(LanguageParameterDescription)
    @query
    language?: string,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByBillingAccount.includeHiddenPlans retains the includeHiddenPlans query parameter for GET operations; preserve wire compatibility."
    @doc(IncludeHiddenPlansParameterDescription)
    @query
    includeHiddenPlans?: boolean = false,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByBillingAccount.includeServiceInstructionTemplates retains the includeServiceInstructionTemplates query parameter for GET operations; preserve wire compatibility."
    @doc(IncludeServiceInstructionTemplatesParameterDescription)
    @query
    includeServiceInstructionTemplates?: boolean = false,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByBillingAccount.planId retains the planId query parameter for GET operations; preserve wire compatibility."
    @doc(PlanIdParameterDescription)
    @query
    planId?: string,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByBillingAccount.skuId retains the skuId query parameter for GET operations; preserve wire compatibility."
    @doc(SkuIdParameterDescription)
    @query
    skuId?: string,
  ): ArmResponse<ProductDetails> | DiscoveryErrorPayload;

  /** Gets a single product by billing profile. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing resource response contract for backward compatibility."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DiscoveryErrorPayload for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-resource-name-conflict" "Back compat: Preserve the existing logical resource name to avoid changing generated SDK resource and collection names."
  @autoRoute
  @get
  @armResourceRead(ProductSingle)
  getByBillingProfile(
    ...ApiVersionParameter,
    ...BillingAccountIdParameter,
    ...BillingProfileIdParameter,
    ...ProductIdParameter,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByBillingProfile.includeStopSoldPlans retains the includeStopSoldPlans query parameter for GET operations; preserve wire compatibility."
    @doc(IncludeStopSoldPlansParameterDescription)
    @query
    includeStopSoldPlans?: boolean,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByBillingProfile.language retains the language query parameter for GET operations; preserve wire compatibility."
    @doc(LanguageParameterDescription)
    @query
    language?: string,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByBillingProfile.includeHiddenPlans retains the includeHiddenPlans query parameter for GET operations; preserve wire compatibility."
    @doc(IncludeHiddenPlansParameterDescription)
    @query
    includeHiddenPlans?: boolean = false,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByBillingProfile.includeServiceInstructionTemplates retains the includeServiceInstructionTemplates query parameter for GET operations; preserve wire compatibility."
    @doc(IncludeServiceInstructionTemplatesParameterDescription)
    @query
    includeServiceInstructionTemplates?: boolean = false,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByBillingProfile.planId retains the planId query parameter for GET operations; preserve wire compatibility."
    @doc(PlanIdParameterDescription)
    @query
    planId?: string,

    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProductGet.getByBillingProfile.skuId retains the skuId query parameter for GET operations; preserve wire compatibility."
    @doc(SkuIdParameterDescription)
    @query
    skuId?: string,
  ): ArmResponse<ProductDetails> | DiscoveryErrorPayload;
}

/** The operation to list products by subscription. */
@listsResource(Resource)
@segmentOf(Resource)
@armResourceList(Resource)
@autoRoute
op ArmListBySubscriptionCustom<
  Resource extends Azure.ResourceManager.Foundations.Resource,
  Parameters extends {} = {},
  Response extends {} = ArmResponse<ResourceListResult<ProductSummary>>,
  Error extends {} = DiscoveryErrorPayload
> is Azure.ResourceManager.Foundations.ArmReadOperation<
  Azure.ResourceManager.Foundations.SubscriptionScope<Resource> & Parameters,
  Response,
  Error
>;

/** The operation to list products by billing account. */
@listsResource(Resource)
@segmentOf(Resource)
@armResourceList(Resource)
@autoRoute
op ArmListByBillingAccount<
  Resource extends Azure.ResourceManager.Foundations.Resource,
  Parameters extends {} = {},
  Response extends {} = ArmResponse<ResourceListResult<ProductSummary>>,
  Error extends {} = DiscoveryErrorPayload
> is Azure.ResourceManager.Foundations.ArmReadOperation<
  BillingAccountScope<Resource> & Parameters,
  Response,
  Error
>;

/** The operation to list products by billing account. */
@listsResource(Resource)
@segmentOf(Resource)
@armResourceList(Resource)
@autoRoute
op ArmListByBillingProfile<
  Resource extends Azure.ResourceManager.Foundations.Resource,
  Parameters extends {} = {},
  Response extends {} = ArmResponse<ResourceListResult<ProductSummary>>,
  Error extends {} = DiscoveryErrorPayload
> is Azure.ResourceManager.Foundations.ArmReadOperation<
  BillingProfileScope<Resource> & Parameters,
  Response,
  Error
>;

/**
 * Parameter model for listing a resource at the billing scope
 * @template Resource The type of the resource.
 */
model BillingAccountScope<Resource extends Azure.ResourceManager.Foundations.Resource> is ResourceParentParameters<
  Resource,
  BillingAccountBaseParameters
>;

/**
 * Parameter model for listing a resource at the billing scope
 * @template Resource The type of the resource.
 */
model BillingProfileScope<Resource extends Azure.ResourceManager.Foundations.Resource> is ResourceParentParameters<
  Resource,
  BillingProfileBaseParameters
>;

/**
 * The static parameters for a billing based resource
 */
model BillingAccountBaseParameters
  is Azure.ResourceManager.Foundations.TenantBaseParameters {
  ...BillingAccountIdParameter;
}

/**
 * The static parameters for a billing based resource
 */
model BillingProfileBaseParameters
  is Azure.ResourceManager.Foundations.TenantBaseParameters {
  ...BillingAccountIdParameter;
  ...BillingProfileIdParameter;
}

// Error payload definitions
@doc("Error payload returned by Marketplace Discovery APIs")
@error
model DiscoveryErrorPayload {
  @doc("The error details object")
  error: DiscoveryErrorDetails;
}

@doc("Error details returned in DiscoveryErrorPayload")
model DiscoveryErrorDetails {
  @doc("The HTTP error code")
  code: string;

  @doc("The error message")
  message: string;
}
