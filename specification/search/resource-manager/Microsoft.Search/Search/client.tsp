// NOTE: Operations in this file are client customizations/overrides, intentionally not modeled as standard ARM resource operations.

import "@azure-tools/typespec-azure-core";
import "@typespec/rest";
import "./models.tsp";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "./routes.tsp";
import "@azure-tools/typespec-client-generator-core";
import "./main.tsp";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.Core;
using Azure.ResourceManager;
using Azure.ClientGenerator.Core;
using TypeSpec.OpenAPI;
using Microsoft.Search;

namespace Customizations;

#suppress "@azure-tools/typespec-azure-core/documentation-required" "Purpose described by consuming operations."
#suppress "@azure-tools/typespec-azure-core/casing-style" "Pre-existing API contract: x-ms-parameter-grouping name."
model `search-management-request-options` {
  /**
   * A client-generated GUID value that identifies this request. If specified, this will be included in response information as a way to track the request.
   */
  @header("x-ms-client-request-id")
  clientRequestId?: string;
}

/**
 * Checks whether or not the given search service name is available for use. Search service names must be globally unique since they are part of the service URI (https://<name>.search.windows.net).
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-action-verb" "Client-only override: retains existing action verb."
@autoRoute
@action("servicesCheckNameAvailability")
op servicesCheckNameAvailabilityCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /**
   * The resource name and type to check.
   */
  body: CheckNameAvailabilityInput,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<CheckNameAvailabilityOutput> | CloudError;

/**
 * Checks whether or not the given search service name is available for use. Search service names must be globally unique since they are part of the service URI (https://<name>.search.windows.net).
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-action-verb" "Client-only override: retains existing action verb."
@autoRoute
op servicesCheckNameAvailabilityCustomizationForJs(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /**
   * The search service name to validate. Search service names must only contain lowercase letters, digits or dashes, cannot use dash as the first two or last one characters, cannot contain consecutive dashes, and must be between 2 and 60 characters in length.
   */
  name: string,

  /**
   * The type of the resource whose name is to be validated. This value must always be 'searchServices'.
   */
  type: "searchServices",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<CheckNameAvailabilityOutput> | CloudError;

/**
 * Get a list of all Azure AI Search quota usages across the subscription.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-action-verb" "Client-only override: retains existing action verb."
@autoRoute
@action("usagesListBySubscription")
op usagesListBySubscriptionCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...SubscriptionActionScope,
  ...Azure.ResourceManager.Legacy.Provider,
  ...LocationResourceParameter,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "No request body."
  body: void,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<QuotaUsagesListResult> | CloudError;

/**
 * Gets the quota usage for a search SKU in the given subscription.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
@autoRoute
op usageBySubscriptionSkuCustomization(
  ...ApiVersionParameter,
  ...LocationResourceParameter,
  ...SubscriptionIdParameter,

  /**
   * The unique SKU name that identifies a billable tier.
   */
  @path
  skuName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<QuotaUsageResult> | CloudError;

/**
 * Gets a list of all Search services in the given subscription.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-action-verb" "Client-only override: retains existing action verb."
@autoRoute
@action("searchServicesListBySubscription")
op searchServicesListBySubscriptionCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...Azure.ResourceManager.Legacy.Provider,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<SearchServiceListResult> | CloudError;

/**
 * Gets a list of all Search services in the given resource group.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
@autoRoute
op searchServicesListByResourceGroupCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<SearchServiceListResult> | CloudError;

/**
 * Gets the search service with the given name in the given resource group.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-core/no-request-body" "Back compatibility: Retain the client-only GET signature whose request options carry a header rather than a wire payload."
@autoRoute
@get
@action("searchGetCustomization")
op searchGetCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<SearchService> | CloudError;

/**
 * Creates or updates a search service in the given resource group. If the search service already exists, all properties will be updated with the given values.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-action-verb" "Client-only override: retains existing action verb."
#suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: the SDK-only search service customization uses a synthetic PUT action route."
@autoRoute
@put
@action("searchCreateOrUpdateCustomization")
op searchCreateOrUpdateCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  /**
   * The definition of the search service to create or update.
   */
  resource: SearchService,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<SearchService> | CloudError;

/**
 * Updates an existing search service in the given resource group.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-action-verb" "Client-only override: retains existing action verb."
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-patch" "Client-only override: retains PATCH payload."
@autoRoute
@patch(#{ implicitOptionality: false })
@action("searchUpdateCustomization")
op searchUpdateCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  /**
   * The definition of the search service to update.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  properties: SearchServiceUpdate,

  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<SearchService> | CloudError;

/**
 * Deletes a search service in the given resource group, along with its associated resources.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/require-error-decorator" "Back compat: Published error response model is not marked with @error."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-action-verb" "Client-only override: retains existing action verb."
#suppress "@azure-tools/typespec-azure-core/no-request-body" "Back compatibility: Retain the client-only service DELETE signature whose request options carry a header rather than a wire payload."
@autoRoute
@delete
@action("searchDeleteCustomization")
op searchDeleteCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): OkResponse | NoContentResponse | NotFoundResponse | CloudError;

/**
 * Generates a new query key for the specified search service. You can create up to 50 query keys per service.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
@autoRoute
@post
op queryKeysCreateCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  /**
   * The name of the new query API key.
   */
  @path
  name: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "No request body."
  resource: void,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<QueryKey> | CloudError;

/**
 * Deletes the specified query key. Unlike admin keys, query keys are not regenerated. The process for regenerating a query key is to delete and then recreate it.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/require-error-decorator" "Back compat: Published error response model is not marked with @error."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-core/no-request-body" "Back compatibility: Retain the client-only query-key DELETE signature with its explicit void body placeholder."
@autoRoute
@delete
op queryKeysDeleteCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  /**
   * The query key to be deleted. Query keys are identified by value, not by name.
   */
  @path
  key: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "No request body."
  body: void,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): OkResponse | NoContentResponse | NotFoundResponse | CloudError;

/**
 * Gets the primary and secondary admin API keys for the specified Azure AI Search service.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
@autoRoute
@post
op adminKeysGetCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "No request body."
  body: void,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<AdminKeyResult> | CloudError;

/**
 * Returns the list of query API keys for the given Azure AI Search service.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
@autoRoute
@post
@action("queryKeysListBySearchService")
op queryKeysListBySearchServiceCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "No request body."
  body: void,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<ListQueryKeysResult> | CloudError;

/**
 * Gets a list of all private endpoint connections in the given service.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-core/no-request-body" "Back compatibility: Retain the client-only list signature whose request options carry a header rather than a wire payload."
@autoRoute
@get
@action("privateEndpointConnectionsListByService")
op privateEndpointConnectionsListByServiceCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): PrivateEndpointConnectionListResult | CloudError;

/**
 * Gets the details of the private endpoint connection to the search service in the given resource group.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-core/no-request-body" "Back compatibility: Retain the client-only GET signature whose request options carry a header rather than a wire payload."
@autoRoute
@get
op privateEndpointConnectionsGetCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  /**
   * The name of the private endpoint connection to the Azure AI Search service with the specified resource group.
   */
  @path
  privateEndpointConnectionName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<Microsoft.Search.PrivateEndpointConnection> | CloudError;

/**
 * Updates a private endpoint connection to the search service in the given resource group.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: the SDK-only private endpoint update retains its custom client route."
@autoRoute
@put
op privateEndpointConnectionsUpdateCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  /**
   * The name of the private endpoint connection to the Azure AI Search service with the specified resource group.
   */
  @path
  privateEndpointConnectionName: string,

  /**
   * The definition of the private endpoint connection to update.
   */
  resource: Microsoft.Search.PrivateEndpointConnection,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
):
  | ArmResourceUpdatedResponse<Microsoft.Search.PrivateEndpointConnection>
  | CloudError;

/**
 * Disconnects the private endpoint connection and deletes it from the search service.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/require-error-decorator" "Back compat: Published error response model is not marked with @error."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-core/no-request-body" "Back compatibility: Retain the client-only private endpoint DELETE signature whose request options carry a header rather than a wire payload."
#suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "Existing DELETE 200 response body is retained for backward compatibility."
@autoRoute
@delete
op privateEndpointConnectionsDeleteCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  /**
   * The name of the private endpoint connection to the Azure AI Search service with the specified resource group.
   */
  @path
  privateEndpointConnectionName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
):
  | ArmResponse<Microsoft.Search.PrivateEndpointConnection>
  | NotFoundResponse
  | CloudError;

/**
 * Gets a list of all supported private link resource types for the given service.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-core/no-request-body" "Back compatibility: Retain the client-only list signature with its explicit void body placeholder."
@autoRoute
@get
@action("privateLinkResourcesCustomization")
op privateLinkResourcesListSupportedCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "No request body."
  body: void,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<PrivateLinkResourcesResult> | CloudError;

/**
 * Regenerates either the primary or secondary admin API key. You can only regenerate one key at a time.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
@autoRoute
@post
op privateLinkResourcesRegenerateCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  /**
   * Specifies which key to regenerate. Valid values include 'primary' and 'secondary'.
   */
  @path
  keyKind: AdminKeyKind,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "No request body."
  body: void,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<AdminKeyResult> | CloudError;

/**
 * Gets a list of all shared private link resources managed by the given service.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-core/no-request-body" "Back compatibility: Retain the client-only list signature whose request options carry a header rather than a wire payload."
#suppress "@azure-tools/typespec-azure-core/casing-style" "Client-only override: retains client method name."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
@autoRoute
@get
@action("sharedPrivateLinkResourcesCustomization")
op SharedPrivateLinkResourcesListByServiceCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): SharedPrivateLinkResourceListResult | CloudError;

/**
 * Gets the details of the shared private link resource managed by the search service in the given resource group.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-core/no-request-body" "Back compatibility: Retain the client-only GET signature whose request options carry a header rather than a wire payload."
#suppress "@azure-tools/typespec-azure-core/casing-style" "Client-only override: retains client method name."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
@autoRoute
@get
op SharedPrivateLinkResourcesGetCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  /**
   * The name of the shared private link resource managed by the Azure AI Search service within the specified resource group.
   */
  @path
  sharedPrivateLinkResourceName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
): ArmResponse<SharedPrivateLinkResource> | CloudError;

/**
 * Initiates the creation or update of a shared private link resource managed by the search service in the given resource group.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-core/casing-style" "Client-only override: retains client method name."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "Client-only override: retains async operation headers."
#suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: the SDK-only shared private link update retains its custom client route."
@autoRoute
@put
op SharedPrivateLinkResourcesCreateOrUpdateCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  /**
   * The name of the shared private link resource managed by the Azure AI Search service within the specified resource group.
   */
  @path
  sharedPrivateLinkResourceName: string,

  /**
   * The definition of the shared private link resource to create or update.
   */
  resource: SharedPrivateLinkResource,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
):
  | ArmResourceUpdatedResponse<SharedPrivateLinkResource>
  | ArmAcceptedLroResponse<
      "Resource operation accepted.",
      ArmAsyncOperationHeader<
        ArmOperationStatus<never, ResourceProvisioningState>,
        string,
        SharedPrivateLinkResource
      >
    >
  | CloudError;

/**
 * Initiates the deletion of the shared private link resource from the search service.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/require-error-decorator" "Back compat: Published error response model is not marked with @error."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-core/no-request-body" "Back compatibility: Retain the client-only shared private link DELETE signature whose request options carry a header rather than a wire payload."
#suppress "@azure-tools/typespec-azure-core/casing-style" "Client-only override: retains client method name."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Client-only override, not an ARM resource operation."
#suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "Client-only override: retains async operation headers."
#suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "Client-only override: retains response contract."
@autoRoute
@delete
op SharedPrivateLinkResourcesDeleteCustomization(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...CommonTypes.ResourceGroupNameParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  /** The name of the Azure AI Search service associated with the specified resource group. */
  @path
  @segment("searchServices")
  @key
  @pattern("^(?=.{2,60}$)[a-z0-9][a-z0-9]+(-[a-z0-9]+)*$")
  searchServiceName: string,

  /**
   * The name of the shared private link resource managed by the Azure AI Search service within the specified resource group.
   */
  @path
  sharedPrivateLinkResourceName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Documented on the request-options model."
  params?: `search-management-request-options`,
):
  | ArmAcceptedLroResponse<
      "Resource operation accepted.",
      {
        azureAsyncOperation: string;
        retryAfter: int32;
      }
    >
  | NoContentResponse
  | NotFoundResponse
  | CloudError;

@@clientName(
  privateEndpointConnectionsUpdateCustomization::parameters.resource,
  "privateEndpointConnection",
  "go,javascript"
);
@@clientName(
  SharedPrivateLinkResourcesCreateOrUpdateCustomization::parameters.resource,
  "sharedPrivateLinkResource",
  "go,javascript"
);
@@clientName(
  servicesCheckNameAvailabilityCustomization::parameters.body,
  "checkNameAvailabilityInput",
  "go"
);
@@clientName(
  searchCreateOrUpdateCustomization::parameters.resource,
  "service",
  "javascript"
);
@@clientName(
  searchUpdateCustomization::parameters.properties,
  "service",
  "javascript"
);

@@Azure.ClientGenerator.Core.override(
  ServicesOperationGroup.checkNameAvailability,
  servicesCheckNameAvailabilityCustomization,
  "go,csharp"
);
@@Azure.ClientGenerator.Core.override(
  ServicesOperationGroup.checkNameAvailability,
  servicesCheckNameAvailabilityCustomizationForJs,
  "javascript"
);

@@Azure.ClientGenerator.Core.override(
  UsagesOperationGroup.listBySubscription,
  usagesListBySubscriptionCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  usageBySubscriptionSku,
  usageBySubscriptionSkuCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SearchServices.listBySubscription,
  searchServicesListBySubscriptionCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SearchServices.listByResourceGroup,
  searchServicesListByResourceGroupCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SearchServices.get,
  searchGetCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SearchServices.createOrUpdate,
  searchCreateOrUpdateCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SearchServices.update,
  searchUpdateCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SearchServices.delete,
  searchDeleteCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SearchServices.create,
  queryKeysCreateCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SearchServices.queryKeysDelete,
  queryKeysDeleteCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SearchServices.adminKeysGet,
  adminKeysGetCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SearchServices.listBySearchService,
  queryKeysListBySearchServiceCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  PrivateEndpointConnections.listByService,
  privateEndpointConnectionsListByServiceCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  PrivateEndpointConnections.get,
  privateEndpointConnectionsGetCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  PrivateEndpointConnections.update,
  privateEndpointConnectionsUpdateCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  PrivateEndpointConnections.delete,
  privateEndpointConnectionsDeleteCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SearchServices.listSupported,
  privateLinkResourcesListSupportedCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SearchServices.regenerate,
  privateLinkResourcesRegenerateCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SharedPrivateLinkResources.listByService,
  SharedPrivateLinkResourcesListByServiceCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SharedPrivateLinkResources.get,
  SharedPrivateLinkResourcesGetCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SharedPrivateLinkResources.createOrUpdate,
  SharedPrivateLinkResourcesCreateOrUpdateCustomization,
  "go,csharp,javascript"
);
@@Azure.ClientGenerator.Core.override(
  SharedPrivateLinkResources.delete,
  SharedPrivateLinkResourcesDeleteCustomization,
  "go,csharp,javascript"
);

@@clientName(
  Microsoft.Search,
  "SearchManagementClient",
  "python,javascript,java"
);

@@clientName(
  servicesCheckNameAvailabilityCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp"
);
@@clientName(
  servicesCheckNameAvailabilityCustomizationForJs::parameters.params,
  "searchManagementRequestOptions",
  "javascript"
);
@@clientName(
  usagesListBySubscriptionCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  usageBySubscriptionSkuCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  searchServicesListBySubscriptionCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  searchServicesListByResourceGroupCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  searchGetCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  searchCreateOrUpdateCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  searchUpdateCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  searchDeleteCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  queryKeysCreateCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  queryKeysDeleteCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);

@@clientName(
  adminKeysGetCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  queryKeysListBySearchServiceCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  privateEndpointConnectionsListByServiceCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  privateEndpointConnectionsGetCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  privateEndpointConnectionsUpdateCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  privateEndpointConnectionsDeleteCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  privateLinkResourcesListSupportedCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  privateLinkResourcesRegenerateCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  SharedPrivateLinkResourcesListByServiceCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  SharedPrivateLinkResourcesGetCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  SharedPrivateLinkResourcesCreateOrUpdateCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientName(
  SharedPrivateLinkResourcesDeleteCustomization::parameters.params,
  "searchManagementRequestOptions",
  "go,csharp,javascript"
);
@@clientLocation(usageBySubscriptionSku, "ManagementClient", "go");
/** Network security perimeter configuration */
model AccessRulePropertiesSubscriptionsItem {
  /** The fully qualified Azure resource ID of the subscription e.g. ('/subscriptions/00000000-0000-0000-0000-000000000000') */
  id?: Azure.Core.armResourceIdentifier;
}
@@alternateType(
  Azure.ResourceManager.CommonTypes.AccessRuleProperties.subscriptions,
  AccessRulePropertiesSubscriptionsItem[],
  "go,python,javascript,java"
);

@@clientName(SearchServiceProperties.eTag, "etag", "java");

@@clientName(
  SearchResourceEncryptionKey.keyVaultKeyName,
  "keyName",
  "!autorest"
);
@@clientName(
  SearchResourceEncryptionKey.keyVaultKeyVersion,
  "keyVersion",
  "!autorest"
);
@@clientName(SearchResourceEncryptionKey.keyVaultUri, "vaultUri", "!autorest");

// C# settings
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "flatten sku for backward compat with C# SDK"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  SearchServiceUpdate.sku,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "flatten sku for backward compat with C# SDK"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  SearchService.sku,
  "csharp"
);
@@clientName(HostingMode, "SearchServiceHostingMode", "csharp");
@@clientName(ComputeType, "SearchServiceComputeType", "csharp");
@@clientName(ProvisioningState, "SearchServiceProvisioningState", "csharp");
@@clientName(IpRule, "SearchServiceIPRule", "csharp");
@@clientName(
  DataPlaneAuthOptions,
  "SearchAadAuthDataPlaneAuthOptions",
  "csharp"
);
@@clientName(NetworkRuleSet, "SearchServiceNetworkRuleSet", "csharp");
@@clientName(
  PublicNetworkAccess,
  "SearchServicePublicInternetAccess",
  "csharp"
);
@@clientName(SkuName, "SearchServiceSkuName", "csharp");
@@clientName(AdminKeyKind, "SearchServiceAdminKeyKind", "csharp");
@@clientName(AdminKeyResult, "SearchServiceAdminKeyResult", "csharp");
@@clientName(QueryKey, "SearchServiceQueryKey", "csharp");
@@clientName(
  CheckNameAvailabilityInput,
  "SearchServiceNameAvailabilityContent",
  "csharp"
);
@@clientName(
  CheckNameAvailabilityOutput,
  "SearchServiceNameAvailabilityResult",
  "csharp"
);
@@clientName(UpgradeAvailable, "SearchServiceUpgradeAvailable", "csharp");
@@clientName(
  SharedPrivateLinkResource,
  "SharedSearchServicePrivateLinkResource",
  "csharp"
);
@@clientName(
  SharedPrivateLinkResourceProperties,
  "SharedSearchServicePrivateLinkResourceProperties",
  "csharp"
);
@@alternateType(
  SharedPrivateLinkResourceProperties.privateLinkResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  SharedPrivateLinkResourceProperties.resourceRegion,
  azureLocation,
  "csharp"
);
@@clientName(
  SharedPrivateLinkResourceProperties.status,
  "SharedPrivateLinkResourceStatus",
  "csharp"
);
@@clientName(
  SharedPrivateLinkResourceProperties.provisioningState,
  "SharedPrivateLinkResourceProvisioningState",
  "csharp"
);
@@clientName(
  SharedPrivateLinkResourceStatus,
  "SearchServiceSharedPrivateLinkResourceStatus",
  "csharp"
);
@@clientName(
  SharedPrivateLinkResourceProvisioningState,
  "SearchServiceSharedPrivateLinkResourceProvisioningState",
  "csharp"
);
@@clientName(
  ShareablePrivateLinkResourceProperties,
  "ShareableSearchServicePrivateLinkResourceProperties",
  "csharp"
);
@@clientName(
  ShareablePrivateLinkResourceProperties.type,
  "ShareablePrivateLinkResourcePropertiesType",
  "csharp"
);
@@clientName(
  ShareablePrivateLinkResourceType,
  "ShareableSearchServicePrivateLinkResourceType",
  "csharp"
);
@@clientName(
  Microsoft.Search.PrivateEndpointConnectionProperties,
  "SearchServicePrivateEndpointConnectionProperties",
  "csharp"
);
@@clientName(
  Microsoft.Search.PrivateEndpointConnectionProperties.privateLinkServiceConnectionState,
  "ConnectionState",
  "csharp"
);
@@alternateType(
  PrivateEndpointConnectionPropertiesPrivateEndpoint.id,
  armResourceIdentifier,
  "csharp"
);
@@clientName(
  PrivateEndpointConnectionPropertiesPrivateLinkServiceConnectionState,
  "SearchServicePrivateLinkServiceConnectionState",
  "csharp"
);
@@usage(
  NetworkSecurityPerimeterConfiguration,
  Usage.input | Usage.output,
  "csharp"
);
@@clientName(
  NetworkSecurityPerimeterConfiguration,
  "SearchServiceNetworkSecurityPerimeterConfiguration",
  "csharp"
);
@@clientName(
  SearchServiceProperties.disableLocalAuth,
  "IsLocalAuthDisabled",
  "csharp"
);
@@clientName(
  SearchServiceProperties.publicNetworkAccess,
  "PublicInternetAccess",
  "csharp"
);
@@clientName(
  SearchServiceProperties.upgradeAvailable,
  "IsUpgradeAvailable",
  "csharp"
);
@@clientName(
  SearchServiceProperties.knowledgeRetrieval,
  "KnowledgeRetrievalBillingPlan",
  "csharp"
);
@@clientName(NetworkRuleSet.ipRules, "IPRules", "csharp");
@@clientName(Sku.name, "SearchSkuName", "csharp");
@@clientName(SearchServices.adminKeysGet, "GetAdminKey", "csharp");
@@clientName(SearchServices.regenerate, "RegenerateAdminKey", "csharp");
@@clientName(SearchServices.create, "CreateQueryKey", "csharp");
@@clientName(
  SearchServices.listBySearchService,
  "GetQueryKeysBySearchService",
  "csharp"
);
@@clientName(SearchServices.queryKeysDelete, "DeleteQueryKey", "csharp");
@@clientName(
  SearchServices.listSupported,
  "GetSupportedPrivateLinkResources",
  "csharp"
);
@@alternateType(SearchServiceProperties.eTag, eTag, "csharp");
@@clientName(AadAuthFailureMode, "SearchAadAuthFailureMode", "csharp");
@@clientName(
  SearchEncryptionWithCmk,
  "SearchEncryptionWithCmkEnforcement",
  "csharp"
);
@@clientName(
  UnavailableNameReason,
  "SearchServiceNameUnavailableReason",
  "csharp"
);
@@clientName(
  PrivateLinkServiceConnectionProvisioningState,
  "SearchPrivateLinkServiceConnectionProvisioningState",
  "csharp"
);
@@clientName(
  PrivateLinkServiceConnectionStatus,
  "SearchServicePrivateLinkServiceConnectionStatus",
  "csharp"
);
@@clientName(
  Microsoft.Search.PrivateEndpointConnection,
  "SearchPrivateEndpointConnection",
  "csharp"
);
@@clientName(EncryptionWithCmk, "SearchEncryptionWithCmk", "csharp");
@@clientName(
  ServicesOperationGroup.checkNameAvailability,
  "CheckSearchServiceNameAvailability",
  "csharp"
);
@@clientName(
  UsagesOperationGroup.listBySubscription,
  "GetUsagesBySubscription",
  "csharp"
);
@@alternateType(
  Azure.ResourceManager.LocationParameter.location,
  azureLocation,
  "csharp"
);
@@alternateType(
  SearchService.identity,
  Azure.ResourceManager.CommonTypes.ManagedServiceIdentity,
  "csharp"
);
@@alternateType(
  SearchServiceUpdate.identity,
  Azure.ResourceManager.CommonTypes.ManagedServiceIdentity,
  "csharp"
);
@@alternateType(
  `search-management-request-options`.clientRequestId,
  uuid,
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "RBAC roles for provisioning"
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "RBAC roles for provisioning"
@@clientOption(
  SearchService,
  "resource-rbac-roles",
  #{
    SearchIndexDataContributor: "8ebe5a00-799e-43f5-93ac-243d3dce84a7",
    SearchIndexDataReader: "1407120a-92aa-4202-b7e9-c0e197c71c8f",
    SearchServiceContributor: "7ca78c08-252a-4471-8644-bb5ff32d4ba0",
  },
  "csharp"
);
@@alternateType(QuotaUsageResult.id, armResourceIdentifier, "csharp");
@@clientName(
  Azure.ResourceManager.CommonTypes.NetworkSecurityPerimeterConfigurationProperties,
  "SearchServiceNetworkSecurityPerimeterConfigurationProperties",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.AccessRule,
  "SearchServiceNetworkSecurityPerimeterAccessRule",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.AccessRuleDirection,
  "SearchServiceNetworkSecurityPerimeterAccessRuleDirection",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.AccessRuleProperties,
  "SearchServiceNetworkSecurityPerimeterAccessRuleProperties",
  "csharp"
);
/** Subscriptions for inbound rules */
model SearchServiceNetworkSecurityPerimeterInboundRuleSubscription {
  /** The fully qualified Azure resource ID of the subscription e.g. ('/subscriptions/00000000-0000-0000-0000-000000000000') */
  id?: Azure.Core.armResourceIdentifier;
}
@@alternateType(
  Azure.ResourceManager.CommonTypes.AccessRuleProperties.subscriptions,
  SearchServiceNetworkSecurityPerimeterInboundRuleSubscription[],
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.NetworkSecurityPerimeter,
  "SearchServiceNetworkSecurityPerimeter",
  "csharp"
);
// CSharp SDK: Preserve API compatibility — output-only model was previously round-trip
@@usage(
  Azure.ResourceManager.CommonTypes.NetworkSecurityPerimeter,
  Usage.input,
  "csharp"
);
@@usage(Azure.ResourceManager.CommonTypes.AccessRule, Usage.input, "csharp");
@@usage(
  Azure.ResourceManager.CommonTypes.AccessRuleProperties,
  Usage.input,
  "csharp"
);
@@alternateType(
  Azure.ResourceManager.CommonTypes.NetworkSecurityPerimeter.location,
  azureLocation,
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.NetworkSecurityPerimeterConfigurationProperties,
  "SearchServiceNetworkSecurityPerimeterConfigurationProperties",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.NetworkSecurityPerimeterConfigurationProvisioningState,
  "SearchServiceNetworkSecurityPerimeterConfigurationProvisioningState",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.NetworkSecurityProfile,
  "SearchNetworkSecurityProfile",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.ProvisioningIssue,
  "SearchServiceNetworkSecurityPerimeterProvisioningIssue",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.ProvisioningIssueProperties,
  "SearchServiceNetworkSecurityPerimeterProvisioningIssueProperties",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.IssueType,
  "SearchServiceNetworkSecurityPerimeterProvisioningIssueType",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.ResourceAssociation,
  "SearchServiceNetworkSecurityPerimeterResourceAssociation",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.ResourceAssociationAccessMode,
  "SearchServiceNetworkSecurityPerimeterResourceAssociationAccessMode",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.Severity,
  "SearchServiceNetworkSecurityPerimeterProvisioningIssueSeverity",
  "csharp"
);
@@clientName(DataIdentity, "SearchDataIdentity", "csharp");
@@clientName(DataNoneIdentity, "SearchDataNoneIdentity", "csharp");
@@clientName(
  KnowledgeRetrieval,
  "SearchKnowledgeRetrievalBillingPlan",
  "csharp"
);
@@clientName(
  DataUserAssignedIdentity,
  "SearchDataUserAssignedIdentity",
  "csharp"
);
@@clientName(
  AzureActiveDirectoryApplicationCredentials,
  "SearchAadApplicationCredentials",
  "csharp"
);
@@clientName(FeatureOffering, "SearchFeatureOffering", "csharp");
@@clientName(OfferingsByRegion, "SearchOfferingsByRegion", "csharp");
@@clientName(SkuOffering, "SearchSkuOffering", "csharp");
@@clientName(SkuLimits, "SearchSkuLimits", "csharp");
@@clientName(Offerings.list, "GetOfferings", "csharp");
@@clientName(Offerings.fetch, "FetchOfferings", "csharp");
@@clientName(OfferingsResult, "SearchOfferingsResult", "csharp");
@@clientName(
  AutoGeneratedDomainNameLabelScope,
  "SearchDomainNameLabelScope",
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Back compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  SearchServiceUpdate,
  Azure.ResourceManager.Foundations.TrackedResource,
  "csharp"
);
