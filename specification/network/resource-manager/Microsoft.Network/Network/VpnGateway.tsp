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

namespace Microsoft.Network;
/**
 * VpnGateway Resource.
 */
@featureFile(Features.virtualWAN)
model VpnGateway
  is TrackedResourceWithSettableIdOptionalLocationInstance<VpnGatewayProperties> {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("gatewayName")
  @segment("vpnGateways")
  name: string;

  /**
   * A unique read-only string that changes whenever the resource is updated.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;
}

alias VpnConnectionOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    /** The name of the vpn gateway. */
    @path
    @segment("vpnGateways")
    @key
    gatewayName: string;
  },
  {
    /** The name of the vpn connection. */
    @path
    @segment("vpnConnections")
    @key
    connectionName: string;
  },
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/vpnGateways/{gatewayName}/vpnConnections/{connectionName}",
  }
>;

alias VpnConnection2Ops = Azure.ResourceManager.Legacy.LegacyOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;
    ...Azure.ResourceManager.Legacy.Provider;

    /** The name of the vpn gateway. */
    @path
    @segment("vpnGateways")
    @key
    gatewayName: string;
  },
  {
    /** The name of the vpn connection. */
    @path
    @segment("vpnConnections")
    @key
    vpnConnectionName: string;
  }
>;

@featureFile(Features.virtualWAN)
@armResourceOperations(#{ allowStaticRoutes: true, omitTags: true })
interface VpnGateways {
  /**
   * Retrieves the details of a virtual wan vpn gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @autoRoute
  get is ArmResourceRead<VpnGateway, Error = CloudError>;

  /**
   * Creates a virtual wan vpn gateway if it doesn't exist else updates the existing gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @autoRoute
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    VpnGateway,
    Error = CloudError
  >;

  /**
   * Updates virtual wan vpn gateway tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("VpnGateways")
  @autoRoute
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchAsync<
    VpnGateway,
    PatchModel = TagsObject,
    LroHeaders = ArmAsyncOperationHeader<FinalResult = VpnGateway> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Deletes a virtual wan vpn gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @autoRoute
  delete is ArmResourceDeleteWithoutOkAsync<
    VpnGateway,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Lists all the VpnGateways in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @autoRoute
  listByResourceGroup is ArmResourceListByParent<
    VpnGateway,
    Response = ArmResponse<ListVpnGatewaysResult>,
    Error = CloudError
  >;

  /**
   * Lists all the VpnGateways in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @autoRoute
  list is ArmListBySubscriptionWithResourceName<
    VpnGateway,
    OverrideResourceName = "VpnGateway",
    Response = ArmResponse<ListVpnGatewaysResult>,
    Error = CloudError
  >;

  /**
   * Resets the primary of the vpn gateway in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VpnGateways")
  @autoRoute
  reset is ArmResourceActionAsync<
    VpnGateway,
    void,
    VpnGateway,
    Parameters = {
      /**
       * VpnGateway ipConfigurationId to specify the gateway instance.
       */
      #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing reset POST contract uses ipConfigurationId in the query; preserve wire compatibility."
      @query("ipConfigurationId")
      ipConfigurationId?: string;
    },
    Error = CloudError
  >;

  /**
   * Starts packet capture on vpn gateway in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VpnGateways")
  @action("startpacketcapture")
  @autoRoute
  startPacketCapture is ArmResourceActionAsync<
    VpnGateway,
    VpnGatewayPacketCaptureStartParameters,
    {
      @body body: stringApplicationJson;
    },
    OptionalRequestBody = true,
    LroHeaders = ArmLroLocationHeader<FinalResult = stringApplicationJson> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Stops packet capture on vpn gateway in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VpnGateways")
  @action("stoppacketcapture")
  @autoRoute
  stopPacketCapture is ArmResourceActionAsync<
    VpnGateway,
    VpnGatewayPacketCaptureStopParameters,
    {
      @body body: stringApplicationJson;
    },
    OptionalRequestBody = true,
    LroHeaders = ArmLroLocationHeader<FinalResult = stringApplicationJson> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Retrieves the details of a vpn connection.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.VpnGateways.vpnConnectionsGet and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @get
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/vpnGateways/{gatewayName}/vpnConnections/{connectionName}")
  vpnConnectionsGet is VpnConnectionOps.ActionSync<
    VpnGateway,
    void,
    Response = ArmResponse<VpnConnection>,
    OverrideErrorType = CloudError
  >;

  /**
   * Creates a vpn connection to a scalable vpn gateway if it doesn't exist else updates the existing connection.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped PUT operation Microsoft.Network.VpnGateways.vpnConnectionsCreateOrUpdate and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/invalid-final-state" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @put
  @Azure.Core.useFinalStateVia("azure-async-operation")
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/vpnGateways/{gatewayName}/vpnConnections/{connectionName}")
  vpnConnectionsCreateOrUpdate is VpnConnectionOps.ActionAsync<
    VpnGateway,
    VpnConnection,
    void,
    Response =
      | ArmResponse<VpnConnection>
      | ArmResourceCreatedResponse<
          VpnConnection,
          LroHeaders = ArmAsyncOperationHeader<FinalResult = VpnConnection> &
            Azure.Core.Foundations.RetryAfterHeader
        >,
    OverrideErrorType = CloudError
  >;

  /**
   * Deletes a vpn connection.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped DELETE operation Microsoft.Network.VpnGateways.vpnConnectionsDelete and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @delete
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/vpnGateways/{gatewayName}/vpnConnections/{connectionName}")
  vpnConnectionsDelete is VpnConnectionOps.ActionAsync<
    VpnGateway,
    void,
    void,
    Response =
      | {
          @body body: void;
        }
      | ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = void> &
          Azure.Core.Foundations.RetryAfterHeader>
      | NoContentResponse,
    OverrideErrorType = CloudError
  >;

  /**
   * Starts packet capture on Vpn connection in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @action("startpacketcapture")
  @autoRoute
  vpnConnectionsStartPacketCapture is VpnConnection2Ops.ActionAsync<
    VpnGateway,
    VpnConnectionPacketCaptureStartParameters,
    {
      @body body: stringApplicationJson;
    },
    OptionalRequestBody = true,
    LroHeaders = ArmLroLocationHeader<FinalResult = stringApplicationJson> &
      Azure.Core.Foundations.RetryAfterHeader,
    OverrideErrorType = CloudError
  >;

  /**
   * Stops packet capture on Vpn connection in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @action("stoppacketcapture")
  @autoRoute
  vpnConnectionsStopPacketCapture is VpnConnection2Ops.ActionAsync<
    VpnGateway,
    VpnConnectionPacketCaptureStopParameters,
    {
      @body body: stringApplicationJson;
    },
    OptionalRequestBody = true,
    LroHeaders = ArmLroLocationHeader<FinalResult = stringApplicationJson> &
      Azure.Core.Foundations.RetryAfterHeader,
    OverrideErrorType = CloudError
  >;

  /**
   * Retrieves all vpn connections for a particular virtual wan vpn gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.VpnGateways.listByVpnGateway and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @list
  @get
  @action("vpnConnections")
  @autoRoute
  listByVpnGateway is ArmResourceActionSync<
    VpnGateway,
    void,
    ArmResponse<ListVpnConnectionsResult>,
    Error = CloudError
  >;
}

@@doc(VpnGateway.name, "The name of the gateway.");
@@doc(VpnGateway.properties, "Properties of the VPN gateway.");
@@doc(
  VpnGateways.createOrUpdate::parameters.resource,
  "Parameters supplied to create or Update a virtual wan vpn gateway."
);
@@doc(
  VpnGateways.updateTags::parameters.properties,
  "Parameters supplied to update a virtual wan vpn gateway tags."
);
@@doc(
  VpnGateways.startPacketCapture::parameters.body,
  "Vpn gateway packet capture parameters supplied to start packet capture on vpn gateway."
);
@@doc(
  VpnGateways.stopPacketCapture::parameters.body,
  "Vpn gateway packet capture parameters supplied to stop packet capture on vpn gateway."
);
@@doc(
  VpnGateways.vpnConnectionsCreateOrUpdate::parameters.body,
  "Parameters supplied to create or Update a VPN Connection."
);
@@doc(
  VpnGateways.vpnConnectionsStartPacketCapture::parameters.body,
  "Vpn Connection packet capture parameters supplied to start packet capture on gateway connection."
);
@@doc(
  VpnGateways.vpnConnectionsStopPacketCapture::parameters.body,
  "Vpn Connection packet capture parameters supplied to stop packet capture on gateway connection."
);
