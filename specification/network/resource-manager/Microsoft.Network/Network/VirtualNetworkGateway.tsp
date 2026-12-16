import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.Network;
/**
 * A common class for general resource information.
 */
@featureFile(Features.networkGateway)
model VirtualNetworkGateway is ResourceInstance<
  VirtualNetworkGatewayPropertiesFormat,
  false
> {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("virtualNetworkGatewayName")
  @segment("virtualNetworkGateways")
  name: string;

  /**
   * The extended location of type local virtual network gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  extendedLocation?: ExtendedLocation;

  /**
   * A unique read-only string that changes whenever the resource is updated.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;

  /**
   * The identity of the virtual network gateway, if configured.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  identity?: ManagedServiceIdentity;
}

@featureFile(Features.networkGateway)
@armResourceOperations(#{ omitTags: true })
interface VirtualNetworkGateways {
  /**
   * Gets the specified virtual network gateway by resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  get is ArmResourceRead<VirtualNetworkGateway, Error = CloudError>;

  /**
   * Creates or updates a virtual network gateway in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    VirtualNetworkGateway,
    Error = CloudError
  >;

  /**
   * Updates a virtual network gateway tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("VirtualNetworkGateways")
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchAsync<
    VirtualNetworkGateway,
    PatchModel = TagsObject,
    LroHeaders = ArmAsyncOperationHeader<FinalResult = VirtualNetworkGateway> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Deletes the specified virtual network gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("VirtualNetworkGateways")
  delete is ArmResourceDeleteWithoutOkAsync<
    VirtualNetworkGateway,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Gets all virtual network gateways by resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  list is ArmResourceListByParent<VirtualNetworkGateway, Error = CloudError>;

  /**
   * Gets all the connections in a virtual network gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.VirtualNetworkGateways.listConnections and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  @list
  @get
  @action("connections")
  listConnections is ArmResourceActionSync<
    VirtualNetworkGateway,
    void,
    ArmResponse<VirtualNetworkGatewayListConnectionsResult>,
    Error = CloudError
  >;

  /**
   * Resets the primary of the virtual network gateway in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  reset is ArmResourceActionAsync<
    VirtualNetworkGateway,
    void,
    VirtualNetworkGateway,
    Parameters = {
      /**
       * Virtual network gateway vip address supplied to the begin reset of the active-active feature enabled gateway.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing reset POST contract uses gatewayVip in the query; preserve wire compatibility."
      @query("gatewayVip")
      gatewayVip?: string;
    },
    Error = CloudError
  >;

  /**
   * Resets the VPN client shared key of the virtual network gateway in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  @action("resetvpnclientsharedkey")
  resetVpnClientSharedKey is ArmResourceActionAsync<
    VirtualNetworkGateway,
    void,
    Response = {
      @body body: void;
    },
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmLroLocationHeader<FinalResult = void>,
    Error = CloudError
  >;

  /**
   * Generates VPN client package for P2S client of the virtual network gateway in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  generatevpnclientpackage is ArmResourceActionAsync<
    VirtualNetworkGateway,
    VpnClientParameters,
    {
      @body body: stringApplicationJson;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = stringApplicationJson> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Generates VPN profile for P2S client of the virtual network gateway in the specified resource group. Used for IKEV2 and radius based authentication.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  @action("generatevpnprofile")
  generateVpnProfile is ArmResourceActionAsync<
    VirtualNetworkGateway,
    VpnClientParameters,
    {
      @body body: stringApplicationJson;
    },
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmLroLocationHeader<FinalResult = stringApplicationJson>,
    Error = CloudError
  >;

  /**
   * Gets pre-generated VPN profile for P2S client of the virtual network gateway in the specified resource group. The profile needs to be generated first using generateVpnProfile.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  @action("getvpnprofilepackageurl")
  getVpnProfilePackageUrl is ArmResourceActionAsync<
    VirtualNetworkGateway,
    void,
    {
      @body body: stringApplicationJson;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = stringApplicationJson> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * The GetBgpPeerStatus operation retrieves the status of all BGP peers.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  getBgpPeerStatus is ArmResourceActionAsync<
    VirtualNetworkGateway,
    void,
    BgpPeerStatusListResult,
    Parameters = {
      /**
       * The IP address of the peer to retrieve the status of.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getBgpPeerStatus POST contract uses peer in the query; preserve wire compatibility."
      @query("peer")
      peer?: string;
    },
    Error = CloudError
  >;

  /**
   * Gets a xml format representation for supported vpn devices.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  @action("supportedvpndevices")
  supportedVpnDevices is ArmResourceActionSync<
    VirtualNetworkGateway,
    void,
    {
      @body body: stringApplicationJson;
    },
    Error = CloudError
  >;

  /**
   * List all Radius servers with respective radius secrets from virtual network gateway VpnClientConfiguration.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  @post
  listRadiusSecrets is ArmResourceActionSync<
    VirtualNetworkGateway,
    void,
    ArmResponse<RadiusAuthServerListResult>,
    Error = CloudError
  >;

  /**
   * This operation retrieves a list of routes the virtual network gateway has learned, including routes learned from BGP peers.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  getLearnedRoutes is ArmResourceActionAsync<
    VirtualNetworkGateway,
    void,
    GatewayRouteListResult,
    Error = CloudError
  >;

  /**
   * This operation retrieves a list of routes the virtual network gateway is advertising to the specified peer.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  getAdvertisedRoutes is ArmResourceActionAsync<
    VirtualNetworkGateway,
    void,
    GatewayRouteListResult,
    Parameters = {
      /**
       * The IP address of the peer.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getAdvertisedRoutes POST contract uses peer in the query; preserve wire compatibility."
      @query("peer")
      peer: string;
    },
    Error = CloudError
  >;

  /**
   * This operation retrieves a list of effective routes for the virtual network gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @added(Versions.v2025_09_01)
  @tag("VirtualNetworkGateways")
  getEffectiveRoutes is ArmResourceActionAsync<
    VirtualNetworkGateway,
    void,
    GatewayEffectiveRouteListResult,
    Error = CloudError
  >;

  /**
   * This operation retrieves the resiliency information for an Express Route Gateway, including the gateway's current resiliency score and recommendations to further improve the score
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  getResiliencyInformation is ArmResourceActionAsync<
    VirtualNetworkGateway,
    void,
    GatewayResiliencyInformation,
    Parameters = {
      /**
       * Attempt to recalculate the Resiliency Information for the gateway
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getResiliencyInformation POST contract uses attemptRefresh in the query; preserve wire compatibility."
      @query("attemptRefresh")
      attemptRefresh?: boolean;
    },
    Error = CloudError
  >;

  /**
   * This operation retrieves the route set information for an Express Route Gateway based on their resiliency
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  getRoutesInformation is ArmResourceActionAsync<
    VirtualNetworkGateway,
    void,
    GatewayRouteSetsInformation,
    Parameters = {
      /**
       * Attempt to recalculate the Route Sets Information for the gateway
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getRoutesInformation POST contract uses attemptRefresh in the query; preserve wire compatibility."
      @query("attemptRefresh")
      attemptRefresh?: boolean;
    },
    Error = CloudError
  >;

  /**
   * The Set VpnclientIpsecParameters operation sets the vpnclient ipsec policy for P2S client of virtual network gateway in the specified resource group through Network resource provider.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  @action("setvpnclientipsecparameters")
  setVpnclientIpsecParameters is ArmResourceActionAsync<
    VirtualNetworkGateway,
    VpnClientIPsecParameters,
    VpnClientIPsecParameters,
    Error = CloudError
  >;

  /**
   * The Get VpnclientIpsecParameters operation retrieves information about the vpnclient ipsec policy for P2S client of virtual network gateway in the specified resource group through Network resource provider.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("VirtualNetworkGateways")
  @action("getvpnclientipsecparameters")
  getVpnclientIpsecParameters is ArmResourceActionAsyncBase<
    VirtualNetworkGateway,
    void,
    Response = VpnClientIPsecParameters &
      ArmLroLocationHeader<FinalResult = VpnClientIPsecParameters> &
      Azure.Core.Foundations.RetryAfterHeader,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<VirtualNetworkGateway>,
    Error = CloudError
  >;

  /**
   * Starts packet capture on virtual network gateway in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses Error for its error response."
  @tag("VirtualNetworkGateways")
  startPacketCapture is ArmResourceActionAsync<
    VirtualNetworkGateway,
    VpnPacketCaptureStartParameters,
    {
      @body body: stringApplicationJson;
    },
    OptionalRequestBody = true,
    LroHeaders = ArmLroLocationHeader<FinalResult = stringApplicationJson> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = Error
  >;

  /**
   * Stops packet capture on virtual network gateway in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses Error for its error response."
  @tag("VirtualNetworkGateways")
  stopPacketCapture is ArmResourceActionAsync<
    VirtualNetworkGateway,
    VpnPacketCaptureStopParameters,
    {
      @body body: stringApplicationJson;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = stringApplicationJson> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = Error
  >;

  /**
   * This operation retrieves the details of all the failover tests performed on the gateway for different peering locations
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  @action("getFailoverAllTestsDetails")
  getFailoverAllTestDetails is ArmResourceActionAsync<
    VirtualNetworkGateway,
    void,
    Response = {
      #suppress "@azure-tools/typespec-azure-resource-manager/missing-x-ms-identifiers" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @body body: ExpressRouteFailoverAllTestDetails;
    },
    Parameters = {
      /**
       * The type of failover test
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getFailoverAllTestDetails POST contract uses type in the query; preserve wire compatibility."
      @query("type")
      type: string;

      /**
       * Fetch only the latest tests for each peering location
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getFailoverAllTestDetails POST contract uses fetchLatest in the query; preserve wire compatibility."
      @query("fetchLatest")
      fetchLatest: boolean;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = ExpressRouteFailoverAllTestDetails> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * This operation retrieves the details of a particular failover test performed on the gateway based on the test Guid
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  getFailoverSingleTestDetails is ArmResourceActionAsync<
    VirtualNetworkGateway,
    void,
    Response = {
      #suppress "@azure-tools/typespec-azure-resource-manager/missing-x-ms-identifiers" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @body body: ExpressRouteFailoverSingleTestDetailsObject;
    },
    Parameters = {
      /**
       * Peering location of the test
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getFailoverSingleTestDetails POST contract uses peeringLocation in the query; preserve wire compatibility."
      @query("peeringLocation")
      peeringLocation: string;

      /**
       * The unique Guid value which identifies the test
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
   * This operation starts failover simulation on the gateway for the specified peering location
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  @action("startSiteFailoverTest")
  startExpressRouteSiteFailoverSimulation is ArmResourceActionAsync<
    VirtualNetworkGateway,
    void,
    {
      @body body: stringApplicationJson;
    },
    Parameters = {
      /**
       * Peering location of the test
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing startExpressRouteSiteFailoverSimulation POST contract uses peeringLocation in the query; preserve wire compatibility."
      @query("peeringLocation")
      peeringLocation: string;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = stringApplicationJson> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * This operation stops failover simulation on the gateway for the specified peering location
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  @action("stopSiteFailoverTest")
  stopExpressRouteSiteFailoverSimulation is ArmResourceActionAsync<
    VirtualNetworkGateway,
    ExpressRouteFailoverStopApiParameters,
    {
      @body body: stringApplicationJson;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = stringApplicationJson> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Get VPN client connection health detail per P2S client connection of the virtual network gateway in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  @action("getVpnClientConnectionHealth")
  getVpnclientConnectionHealth is ArmResourceActionAsync<
    VirtualNetworkGateway,
    void,
    VpnClientConnectionHealthDetailListResult,
    Error = CloudError
  >;

  /**
   * Disconnect vpn connections of virtual network gateway in the specified resource group.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method VirtualNetworkGateways.disconnectVirtualNetworkGatewayVpnConnections; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworkGateways")
  disconnectVirtualNetworkGatewayVpnConnections is ArmResourceActionAsync<
    VirtualNetworkGateway,
    P2SVpnConnectionRequest,
    Response = {
      @body body: void;
    },
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmLroLocationHeader<FinalResult = void>,
    Error = CloudError
  >;

  /**
   * Trigger prepare migration for the virtual network gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @action("prepareMigration")
  invokePrepareMigration is ArmResourceActionAsyncBase<
    VirtualNetworkGateway,
    Request = VirtualNetworkGatewayMigrationParameters,
    Response = ArmAcceptedLroResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<VirtualNetworkGateway>,
    Error = CloudError
  >;

  /**
   * Trigger execute migration for the virtual network gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @action("executeMigration")
  invokeExecuteMigration is ArmResourceActionAsyncBase<
    VirtualNetworkGateway,
    Request = void,
    Response = ArmAcceptedLroResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<VirtualNetworkGateway>,
    Error = CloudError
  >;

  /**
   * Trigger commit migration for the virtual network gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @action("commitMigration")
  invokeCommitMigration is ArmResourceActionAsyncBase<
    VirtualNetworkGateway,
    Request = void,
    Response = ArmAcceptedLroResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<VirtualNetworkGateway>,
    Error = CloudError
  >;

  /**
   * Trigger abort migration for the virtual network gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @action("abortMigration")
  invokeAbortMigration is ArmResourceActionAsyncBase<
    VirtualNetworkGateway,
    Request = void,
    Response = ArmAcceptedLroResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<VirtualNetworkGateway>,
    Error = CloudError
  >;
}

@@doc(VirtualNetworkGateway.name, "The name of the virtual network gateway.");
@@doc(
  VirtualNetworkGateway.properties,
  "Properties of the virtual network gateway."
);
@@doc(
  VirtualNetworkGateways.createOrUpdate::parameters.resource,
  "Parameters supplied to create or update virtual network gateway operation."
);
@@doc(
  VirtualNetworkGateways.updateTags::parameters.properties,
  "Parameters supplied to update virtual network gateway tags."
);
@@doc(
  VirtualNetworkGateways.generatevpnclientpackage::parameters.body,
  "Parameters supplied to the generate virtual network gateway VPN client package operation."
);
@@doc(
  VirtualNetworkGateways.generateVpnProfile::parameters.body,
  "Parameters supplied to the generate virtual network gateway VPN client package operation."
);
@@doc(
  VirtualNetworkGateways.setVpnclientIpsecParameters::parameters.body,
  "Parameters supplied to the Begin Set vpnclient ipsec parameters of Virtual Network Gateway P2S client operation through Network resource provider."
);
@@doc(
  VirtualNetworkGateways.startPacketCapture::parameters.body,
  "Virtual network gateway packet capture parameters supplied to start packet capture on gateway."
);
@@doc(
  VirtualNetworkGateways.stopPacketCapture::parameters.body,
  "Virtual network gateway packet capture parameters supplied to stop packet capture on gateway."
);
@@doc(
  VirtualNetworkGateways.stopExpressRouteSiteFailoverSimulation::parameters.body,
  "Virtual network gateway stop simulation parameters supplied to stop failover simulation on gateway."
);
@@doc(
  VirtualNetworkGateways.disconnectVirtualNetworkGatewayVpnConnections::parameters.body,
  "The parameters are supplied to disconnect vpn connections."
);
@@doc(
  VirtualNetworkGateways.invokePrepareMigration::parameters.body,
  "Parameters supplied to the Begin Prepare migration on basic vpn gateway through Network resource provider."
);
