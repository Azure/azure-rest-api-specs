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

namespace Microsoft.Elastic;
/**
 * Monitor resource.
 */
model ElasticMonitorResource
  is Azure.ResourceManager.TrackedResource<MonitorProperties> {
  ...ResourceNameParameter<
    Resource = ElasticMonitorResource,
    KeyName = "monitorName",
    SegmentName = "monitors",
    NamePattern = "^.*$"
  >;

  /**
   * The kind of the Elastic resource - observability, security, search etc.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  kind?: string;

  /**
   * SKU of the monitor resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  sku?: ResourceSku;

  /**
   * Identity properties of the monitor resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  identity?: IdentityProperties;
}

/**
 * Represents the SKU of a resource.
 */
model ResourceSku {
  /**
   * The name of the SKU.
   */
  name: string;
}
@armResourceOperations
interface ElasticMonitorResources {
  /**
   * Get detailed properties of a specific Elastic monitor resource, helping you manage observability and performance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  get is ArmResourceRead<
    ElasticMonitorResource,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Create a new Elastic monitor resource in your Azure subscription, enabling observability and monitoring of your Azure resources through Elastic.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  create is Azure.ResourceManager.Legacy.CreateOrReplaceAsync<
    ElasticMonitorResource,
    Error = ResourceProviderDefaultErrorResponse,
    OptionalRequestBody = true
  >;

  /**
   * Update an existing Elastic monitor resource in your Azure subscription, ensuring optimal observability and performance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @patch(#{ implicitOptionality: false })
  update is Azure.ResourceManager.Legacy.CustomPatchAsync<
    ElasticMonitorResource,
    PatchModel = ElasticMonitorResourceUpdateParameters,
    Response =
      | ArmResponse<ElasticMonitorResource>
      | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = ElasticMonitorResource>> & {
          @bodyRoot
          _: ElasticMonitorResource;
        }),
    OptionalRequestBody = true
  >;

  /**
   * Delete an existing Elastic monitor resource from your Azure subscription, removing its observability and monitoring capabilities.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteWithoutOkAsync<
    ElasticMonitorResource,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Parameters = {
      /**
       * Indicates whether to perform a soft delete. When set to true, the Azure resource (Liftr integration) only is deleted and not the Partner Cloud resource. When set to false (default), the resource is permanently deleted from both Azure and the Partner Cloud.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing monitor DELETE requests use softDelete to retain the partner cloud resource when deleting the Azure integration."
      @added(Versions.v2026_11_01_preview)
      @query("softDelete")
      softDelete?: boolean = false;
    },
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * List all Elastic monitor resources within a specified resource group of the subscription, helping you audit and manage your monitoring setup.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  listByResourceGroup is ArmResourceListByParent<
    ElasticMonitorResource,
    Response = ArmResponse<ElasticMonitorResourceListResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * List all Elastic monitor resources within a specified subscription, helping you audit and manage your monitoring setup.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  list is ArmListBySubscription<
    ElasticMonitorResource,
    Response = ArmResponse<ElasticMonitorResourceListResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * List all resources currently being monitored by the Elastic monitor resource, helping you manage observability.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  @list
  @action("listMonitoredResources")
  monitoredResourcesList is ArmResourceActionSync<
    ElasticMonitorResource,
    void,
    ArmResponse<MonitoredResourceListResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Fetch detailed information about Elastic cloud deployments corresponding to the Elastic monitor resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  @action("listDeploymentInfo")
  deploymentInfoList is ArmResourceActionSync<
    ElasticMonitorResource,
    void,
    ArmResponse<DeploymentInfoResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Create or update external user configurations for your Elastic monitor resource, enabling access and management by external users.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  @action("createOrUpdateExternalUser")
  createOrUpdate is ArmResourceActionSync<
    ElasticMonitorResource,
    ExternalUserInfo,
    ArmResponse<ExternalUserCreationResponse>,
    Error = ResourceProviderDefaultErrorResponse,
    OptionalRequestBody = true
  >;

  /**
   * Retrieve marketplace and organization billing information mapped to the given Elastic monitor resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  @action("getBillingInfo")
  billingInfoGet is ArmResourceActionSync<
    ElasticMonitorResource,
    void,
    ArmResponse<BillingInfoResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * List all active deployments associated with the marketplace subscription linked to the given Elastic monitor resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  @list
  @action("listConnectedPartnerResources")
  connectedPartnerResourcesList is ArmResourceActionSync<
    ElasticMonitorResource,
    void,
    ArmResponse<ConnectedPartnerResourcesListResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * List all VM resources currently being monitored by the Elastic monitor resource, helping you manage observability.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("listVMHost")
  @list
  vMHostList is ArmResourceActionSync<
    ElasticMonitorResource,
    void,
    ArmResponse<VMHostListResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * List detailed information about VM ingestion that will be monitored by the Elastic monitor resource, ensuring optimal observability and performance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  @action("vmIngestionDetails")
  details is ArmResourceActionSync<
    ElasticMonitorResource,
    void,
    ArmResponse<VMIngestionDetailsResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Update the VM details that will be monitored by the Elastic monitor resource, ensuring optimal observability and performance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published VMCollection_Update POST response is HTTP 200 without a body."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("vmCollectionUpdate")
  vMCollectionUpdate is ArmResourceActionSync<
    ElasticMonitorResource,
    VMCollectionUpdate,
    OkResponse,
    Error = ResourceProviderDefaultErrorResponse,
    OptionalRequestBody = true
  >;

  /**
   * List all upgradable versions for your Elastic monitor resource, helping you plan and execute upgrades.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  @action("listUpgradableVersions")
  upgradableVersionsDetails is ArmResourceActionSync<
    ElasticMonitorResource,
    void,
    ArmResponse<UpgradableVersionsList>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Upgrade the Elastic monitor resource to a newer version, ensuring optimal observability and performance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  upgrade is ArmResourceActionAsyncBase<
    ElasticMonitorResource,
    ElasticMonitorUpgrade,
    ArmAcceptedLroResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<ElasticMonitorResource>,
    Error = ResourceProviderDefaultErrorResponse,
    OptionalRequestBody = true
  >;

  /**
   * List all traffic filters associated with your Elastic monitor resource, helping you manage network traffic control.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("listAllTrafficFilters")
  @operationId("AllTrafficFilters_list")
  allTrafficFiltersList is ArmResourceActionSync<
    ElasticMonitorResource,
    void,
    ArmResponse<ElasticTrafficFilterResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * List all traffic filters associated with your Elastic monitor resource, helping you manage network traffic control.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("listAssociatedTrafficFilters")
  @operationId("listAssociatedTrafficFilters_list")
  listAssociatedTrafficFiltersList is ArmResourceActionSync<
    ElasticMonitorResource,
    void,
    ArmResponse<ElasticTrafficFilterResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Create and associate an IP filter with your Elastic monitor resource to control and manage network traffic.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("createAndAssociateIPFilter")
  @operationId("createAndAssociateIPFilter_Create")
  createAndAssociateIPFilterCreate is ArmResourceActionAsync<
    ElasticMonitorResource,
    void,
    {
      @body body: void;
    },
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmLroLocationHeader<FinalResult = void>,
    Parameters = {
      /**
       * List of ips
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing createAndAssociateIPFilterCreate POST contract uses ips in the query; preserve wire compatibility."
      @query("ips")
      ips?: string;

      /**
       * Name of the traffic filter
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing createAndAssociateIPFilterCreate POST contract uses name in the query; preserve wire compatibility."
      @query("name")
      name?: string;
    },
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Create and associate a PL filter with your Elastic monitor resource to control and manage network traffic.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("createAndAssociatePLFilter")
  @operationId("createAndAssociatePLFilter_Create")
  createAndAssociatePLFilterCreate is ArmResourceActionAsync<
    ElasticMonitorResource,
    void,
    {
      @body body: void;
    },
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmLroLocationHeader<FinalResult = void>,
    Parameters = {
      /**
       * Name of the traffic filter
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing createAndAssociatePLFilterCreate POST contract uses name in the query; preserve wire compatibility."
      @query("name")
      name?: string;

      /**
       * Guid of the private endpoint
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing createAndAssociatePLFilterCreate POST contract uses privateEndpointGuid in the query; preserve wire compatibility."
      @query("privateEndpointGuid")
      privateEndpointGuid?: string;

      /**
       * Name of the private endpoint
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing createAndAssociatePLFilterCreate POST contract uses privateEndpointName in the query; preserve wire compatibility."
      @query("privateEndpointName")
      privateEndpointName?: string;
    },
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Associate a traffic filter with your Elastic monitor resource to control and manage network traffic.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  @action("associateTrafficFilter")
  associate is ArmResourceActionAsyncBase<
    ElasticMonitorResource,
    void,
    ArmAcceptedLroResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<ElasticMonitorResource>,
    Parameters = {
      /**
       * Ruleset Id of the filter
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing associate POST contract uses rulesetId in the query; preserve wire compatibility."
      @query("rulesetId")
      rulesetId?: string;
    },
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Detach and delete an existing traffic filter from your Elastic monitor resource, removing its network traffic control capabilities.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published DetachAndDeleteTrafficFilter_Delete POST response is HTTP 200 without a body."
  @action("detachAndDeleteTrafficFilter")
  detachAndDeleteTrafficFilterDelete is ArmResourceActionSync<
    ElasticMonitorResource,
    void,
    OkResponse,
    Parameters = {
      /**
       * Ruleset Id of the filter
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing detachAndDeleteTrafficFilterDelete POST contract uses rulesetId in the query; preserve wire compatibility."
      @query("rulesetId")
      rulesetId?: string;
    },
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Detach an existing traffic filter from your Elastic monitor resource, removing its network traffic control capabilities.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  @action("detachTrafficFilter")
  detachTrafficFilterUpdate is ArmResourceActionAsyncBase<
    ElasticMonitorResource,
    void,
    ArmAcceptedLroResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<ElasticMonitorResource>,
    Parameters = {
      /**
       * Ruleset Id of the filter
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing detachTrafficFilterUpdate POST contract uses rulesetId in the query; preserve wire compatibility."
      @query("rulesetId")
      rulesetId?: string;
    },
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Delete an existing traffic filter associated with your Elastic monitor resource, removing its network traffic control capabilities.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published TrafficFilters_Delete POST response is HTTP 200 without a body."
  @action("deleteTrafficFilter")
  trafficFiltersDelete is ArmResourceActionSync<
    ElasticMonitorResource,
    void,
    OkResponse,
    Parameters = {
      /**
       * Ruleset Id of the filter
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing trafficFiltersDelete POST contract uses rulesetId in the query; preserve wire compatibility."
      @query("rulesetId")
      rulesetId?: string;
    },
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Resubscribe the Elasticsearch Organization.
   */
  resubscribe is ArmResourceActionAsync<
    ElasticMonitorResource,
    ResubscribeProperties,
    ElasticMonitorResource,
    OptionalRequestBody = true
  >;

  /**
   * Get the Marketplace SaaS resource currently linked to the monitor's Elastic organization.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "The latestLinkedSaaS endpoint returns the Elastic provider's existing error payload, ResourceProviderDefaultErrorResponse."
  @added(Versions.v2026_11_01_preview)
  @action("latestLinkedSaaS")
  latestLinkedSaaS is ArmResourceActionSync<
    ElasticMonitorResource,
    void,
    ArmResponse<LatestLinkedSaasResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Replace the Marketplace SaaS resource linked to the monitor's Elastic organization.
   */
  @added(Versions.v2026_11_01_preview)
  @action("linkSaaS")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  linkSaaS is ArmResourceActionAsync<
    ElasticMonitorResource,
    LinkSaasRequest,
    ArmResponse<ElasticMonitorResource>,
    LroHeaders = ArmCombinedLroHeaders<FinalResult = ElasticMonitorResource> &
      Azure.Core.Foundations.RetryAfterHeader
  >;
}

@@doc(ElasticMonitorResource.name, "Monitor resource name");
@@doc(ElasticMonitorResource.properties, "Properties of the monitor resource.");
@@doc(
  ElasticMonitorResources.create::parameters.resource,
  "Elastic monitor resource model"
);
@@doc(
  ElasticMonitorResources.update::parameters.properties,
  "Elastic resource model update parameters."
);
@@doc(
  ElasticMonitorResources.createOrUpdate::parameters.body,
  "Elastic External User Creation Parameters"
);
@@doc(
  ElasticMonitorResources.vMCollectionUpdate::parameters.body,
  "VM resource Id"
);
@@doc(
  ElasticMonitorResources.upgrade::parameters.body,
  "Elastic Monitor Upgrade Parameters"
);
@@doc(
  ElasticMonitorResources.resubscribe::parameters.body,
  "Resubscribe Properties"
);
