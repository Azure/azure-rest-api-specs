import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.Network;
/**
 * ExpressRoute gateway resource.
 */
@featureFile(Features.virtualWAN)
model ExpressRouteGateway is ResourceInstance<ExpressRouteGatewayProperties> {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("expressRouteGatewayName")
  @segment("expressRouteGateways")
  name: string;

  /** A unique read-only string that changes whenever the resource is updated. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;
}

alias ExpressRouteGatewaysListOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;
  },
  {},
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteGateways",
  }
>;

alias ExpressRouteGatewaysListBySubOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
  },
  {},
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/providers/Microsoft.Network/expressRouteGateways",
  }
>;

alias ExpressRouteConnectionOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    /** The name of the express route gateway. */
    @path
    @segment("expressRouteGateways")
    @key
    expressRouteGatewayName: string;
  },
  {
    /** The name of the express route connection. */
    @path
    @segment("expressRouteConnections")
    @key
    connectionName: string;
  },
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteGateways/{expressRouteGatewayName}/expressRouteConnections/{connectionName}",
  }
>;

@featureFile(Features.virtualWAN)
@armResourceOperations(#{ allowStaticRoutes: true, omitTags: true })
interface ExpressRouteGateways {
  /**
   * Fetches the details of a ExpressRoute gateway in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteGateways")
  @autoRoute
  get is ArmResourceRead<ExpressRouteGateway, Error = CloudError>;

  /**
   * Creates or updates a ExpressRoute gateway in a specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteGateways")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    ExpressRouteGateway,
    Error = CloudError
  >;

  /**
   * Updates express route gateway tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ExpressRouteGateways")
  @patch(#{ implicitOptionality: false })
  @autoRoute
  updateTags is ArmCustomPatchAsync<
    ExpressRouteGateway,
    PatchModel = TagsObject,
    LroHeaders = ArmAsyncOperationHeader<FinalResult = ExpressRouteGateway> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Deletes the specified ExpressRoute gateway in a resource group. An ExpressRoute gateway resource can only be deleted when there are no connection subresources.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ExpressRouteGateways")
  @autoRoute
  delete is ArmResourceDeleteWithoutOkAsync<
    ExpressRouteGateway,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Lists ExpressRoute gateways in a given resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.ExpressRouteGateways.listByResourceGroup and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteGateways")
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteGateways")
  @get
  listByResourceGroup is ExpressRouteGatewaysListOps.ActionSync<
    ExpressRouteGateway,
    void,
    ArmResponse<ExpressRouteGatewayList>,
    OverrideErrorType = CloudError
  >;

  /**
   * Lists ExpressRoute gateways under a given subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.ExpressRouteGateways.listBySubscription and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteGateways")
  @route("/subscriptions/{subscriptionId}/providers/Microsoft.Network/expressRouteGateways")
  @get
  listBySubscription is ExpressRouteGatewaysListBySubOps.ActionSync<
    ExpressRouteGateway,
    void,
    ArmResponse<ExpressRouteGatewayList>,
    OverrideErrorType = CloudError
  >;

  /**
   * Creates a connection between an ExpressRoute gateway and an ExpressRoute circuit.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped PUT operation Microsoft.Network.ExpressRouteGateways.expressRouteConnectionsCreateOrUpdate and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/invalid-final-state" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ExpressRouteConnections")
  @put
  @Azure.Core.useFinalStateVia("azure-async-operation")
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteGateways/{expressRouteGatewayName}/expressRouteConnections/{connectionName}")
  expressRouteConnectionsCreateOrUpdate is ExpressRouteConnectionOps.ActionAsync<
    ExpressRouteGateway,
    ExpressRouteConnection,
    void,
    Response =
      | ArmResponse<ExpressRouteConnection>
      | ArmResourceCreatedResponse<
          ExpressRouteConnection,
          LroHeaders = ArmAsyncOperationHeader<FinalResult = ExpressRouteConnection> &
            Azure.Core.Foundations.RetryAfterHeader
        >,
    OverrideErrorType = CloudError
  >;

  /**
   * Gets the specified ExpressRouteConnection.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.ExpressRouteGateways.expressRouteConnectionsGet and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteConnections")
  @get
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteGateways/{expressRouteGatewayName}/expressRouteConnections/{connectionName}")
  expressRouteConnectionsGet is ExpressRouteConnectionOps.ActionSync<
    ExpressRouteGateway,
    void,
    Response = ArmResponse<ExpressRouteConnection>,
    OverrideErrorType = CloudError
  >;

  /**
   * Deletes a connection to a ExpressRoute circuit.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped DELETE operation Microsoft.Network.ExpressRouteGateways.expressRouteConnectionsDelete and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteConnections")
  @delete
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteGateways/{expressRouteGatewayName}/expressRouteConnections/{connectionName}")
  expressRouteConnectionsDelete is ExpressRouteConnectionOps.ActionAsync<
    ExpressRouteGateway,
    void,
    void,
    Response =
      | {
          @body body: void;
        }
      | ArmAcceptedLroResponse<LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
          ArmLroLocationHeader<FinalResult = void>>
      | NoContentResponse,
    OverrideErrorType = CloudError
  >;

  /**
   * Lists ExpressRouteConnections.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.ExpressRouteGateways.list and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteConnections")
  @get
  @action("expressRouteConnections")
  list is ArmResourceActionSync<
    ExpressRouteGateway,
    void,
    ArmResponse<ExpressRouteConnectionList>,
    Error = CloudError
  >;

  /**
   * Retrieves the details of all the failover tests performed on the ExpressRoute gateway for different peering locations.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteGateways")
  @action("getFailoverAllTestsDetails")
  @added(Versions.v2025_07_01)
  getFailoverAllTestsDetails is ArmResourceActionAsync<
    ExpressRouteGateway,
    void,
    Response = {
      #suppress "@azure-tools/typespec-azure-resource-manager/missing-x-ms-identifiers" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @body body: ExpressRouteFailoverAllTestDetails;
    },
    Parameters = {
      /**
       * The type of failover test.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getFailoverAllTestsDetails POST contract uses type in the query; preserve wire compatibility."
      @query("type")
      type?: string;

      /**
       * Fetch only the latest tests for each peering location.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getFailoverAllTestsDetails POST contract uses fetchLatest in the query; preserve wire compatibility."
      @query("fetchLatest")
      fetchLatest?: boolean;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = ExpressRouteFailoverAllTestDetails> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Retrieves the details of a particular failover test performed on the ExpressRoute gateway based on the test Guid.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteGateways")
  @added(Versions.v2025_07_01)
  getFailoverSingleTestDetails is ArmResourceActionAsync<
    ExpressRouteGateway,
    void,
    Response = {
      #suppress "@azure-tools/typespec-azure-resource-manager/missing-x-ms-identifiers" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @body body: ExpressRouteFailoverSingleTestDetailsObject;
    },
    Parameters = {
      /**
       * Peering location of the test.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getFailoverSingleTestDetails POST contract uses peeringLocation in the query; preserve wire compatibility."
      @query("peeringLocation")
      peeringLocation: string;

      /**
       * The unique Guid value which identifies the test.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getFailoverSingleTestDetails POST contract uses failoverTestId in the query; preserve wire compatibility."
      @query("failoverTestId")
      failoverTestId: string;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = ExpressRouteFailoverSingleTestDetailsObject> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Starts failover simulation on the ExpressRoute gateway for the specified peering location.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteGateways")
  @action("startSiteFailoverTest")
  @added(Versions.v2025_07_01)
  startSiteFailoverTest is ArmResourceActionAsync<
    ExpressRouteGateway,
    void,
    {
      @body body: stringApplicationJson;
    },
    Parameters = {
      /**
       * Peering location of the test.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing startSiteFailoverTest POST contract uses peeringLocation in the query; preserve wire compatibility."
      @query("peeringLocation")
      peeringLocation: string;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = stringApplicationJson> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Stops failover simulation on the ExpressRoute gateway for the specified peering location.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteGateways")
  @action("stopSiteFailoverTest")
  @added(Versions.v2025_07_01)
  stopSiteFailoverTest is ArmResourceActionAsync<
    ExpressRouteGateway,
    {
      /** Parameters supplied to stop the failover simulation on the express route gateway. */
      @bodyRoot stopParameters: ExpressRouteFailoverStopApiParameters;
    },
    {
      @body body: stringApplicationJson;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = stringApplicationJson> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Retrieves the route sets information for the ExpressRoute gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteGateways")
  @action("getRoutesInformation")
  @added(Versions.v2025_07_01)
  getRoutesInformation is ArmResourceActionAsync<
    ExpressRouteGateway,
    void,
    ArmResponse<GatewayRouteSetsInformation>,
    Parameters = {
      /**
       * Whether to attempt a refresh of the route sets.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getRoutesInformation POST contract uses attemptRefresh in the query; preserve wire compatibility."
      @query("attemptRefresh")
      attemptRefresh?: boolean;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = GatewayRouteSetsInformation> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Retrieves the resiliency information for the ExpressRoute gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteGateways")
  @action("getResiliencyInformation")
  @added(Versions.v2025_07_01)
  getResiliencyInformation is ArmResourceActionAsync<
    ExpressRouteGateway,
    void,
    ArmResponse<GatewayResiliencyInformation>,
    Parameters = {
      /**
       * Whether to attempt a refresh of the resiliency information.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getResiliencyInformation POST contract uses attemptRefresh in the query; preserve wire compatibility."
      @query("attemptRefresh")
      attemptRefresh?: boolean;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = GatewayResiliencyInformation> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;
}

@@doc(ExpressRouteGateway.name, "The name of the ExpressRoute gateway.");
@@doc(
  ExpressRouteGateway.properties,
  "Properties of the express route gateway."
);
@@doc(
  ExpressRouteGateways.createOrUpdate::parameters.resource,
  "Parameters required in an ExpressRoute gateway PUT operation."
);
@@doc(
  ExpressRouteGateways.updateTags::parameters.properties,
  "Parameters supplied to update a virtual wan express route gateway tags."
);
@@doc(
  ExpressRouteGateways.expressRouteConnectionsCreateOrUpdate::parameters.body,
  "Parameters required in an ExpressRouteConnection PUT operation."
);
