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

/** The accepted and completed responses of a P2S VPN gateway migration action. */
alias P2sVpnGatewayMigrationResponse =
  | NoContentResponse
  | ArmAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders<FinalResult = void> &
      Azure.Core.Foundations.RetryAfterHeader>;

/**
 * P2SVpnGateway Resource.
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@featureFile(Features.virtualWAN)
model P2SVpnGateway
  is TrackedResourceWithSettableIdOptionalLocationInstance<P2SVpnGatewayProperties> {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("gatewayName")
  @segment("p2svpnGateways")
  name: string;

  /**
   * A unique read-only string that changes whenever the resource is updated.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;
}

alias P2SVpnGatewayOps = Azure.ResourceManager.Legacy.LegacyOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;
    ...Azure.ResourceManager.Legacy.Provider;
  },
  {
    /** The name of the P2S Vpn Gateway. */
    @path
    @segment("p2svpnGateways")
    @key
    p2sVpnGatewayName: string;
  }
>;

#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@featureFile(Features.virtualWAN)
@armResourceOperations(#{ omitTags: true })
interface P2SVpnGateways {
  /**
   * Retrieves the details of a virtual wan p2s vpn gateway.
   */
  get is ArmResourceRead<P2SVpnGateway, Error = CloudError>;

  /**
   * Creates a virtual wan p2s vpn gateway if it doesn't exist else updates the existing gateway.
   */
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    P2SVpnGateway,
    Error = CloudError
  >;

  /**
   * Updates virtual wan p2s vpn gateway tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("P2SVpnGateways")
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchAsync<
    P2SVpnGateway,
    PatchModel = TagsObject,
    LroHeaders = ArmAsyncOperationHeader<FinalResult = P2SVpnGateway> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Deletes a virtual wan p2s vpn gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteWithoutOkAsync<
    P2SVpnGateway,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Lists all the P2SVpnGateways in a resource group.
   */
  listByResourceGroup is ArmResourceListByParent<
    P2SVpnGateway,
    Response = ArmResponse<ListP2SVpnGatewaysResult>,
    Error = CloudError
  >;

  /**
   * Lists all the P2SVpnGateways in a subscription.
   */
  list is ArmListBySubscriptionWithResourceName<
    P2SVpnGateway,
    OverrideResourceName = "P2SVpnGateway",
    Response = ArmResponse<ListP2SVpnGatewaysResult>,
    Error = CloudError
  >;

  /**
   * Resets the primary of the p2s vpn gateway in the specified resource group.
   */
  @tag("P2SVpnGateways")
  reset is ArmResourceActionAsync<
    P2SVpnGateway,
    void,
    P2SVpnGateway,
    Error = CloudError
  >;

  /**
   * Generates VPN profile for P2S client of the P2SVpnGateway in the specified resource group.
   */
  @tag("P2SVpnGateways")
  @action("generatevpnprofile")
  generateVpnProfile is ArmResourceActionAsync<
    P2SVpnGateway,
    P2SVpnProfileParameters,
    VpnProfileResponse,
    Error = CloudError
  >;

  /**
   * Gets the connection health of P2S clients of the virtual wan P2SVpnGateway in the specified resource group.
   */
  @tag("P2SVpnGateways")
  getP2sVpnConnectionHealth is ArmResourceActionAsync<
    P2SVpnGateway,
    void,
    P2SVpnGateway,
    Error = CloudError
  >;

  /**
   * Gets the sas url to get the connection health detail of P2S clients of the virtual wan P2SVpnGateway in the specified resource group.
   */
  @tag("P2SVpnGateways")
  getP2sVpnConnectionHealthDetailed is ArmResourceActionAsync<
    P2SVpnGateway,
    P2SVpnConnectionHealthRequest,
    P2SVpnConnectionHealth,
    Error = CloudError
  >;

  /**
   * Disconnect P2S vpn connections of the virtual wan P2SVpnGateway in the specified resource group.
   */
  @tag("P2SVpnGateways")
  disconnectP2sVpnConnections is P2SVpnGatewayOps.ActionAsync<
    P2SVpnGateway,
    P2SVpnConnectionRequest,
    Result = void,
    Response =
      | {
          @body body: void;
        }
      | ArmAcceptedLroResponse<LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
          ArmLroLocationHeader<FinalResult = void>>,
    OverrideErrorType = CloudError
  >;

  /**
   * Prepares the P2S VPN gateway for the requested migration.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "The service completes migration actions with bodyless 204, as required by OpenAPI PostResponseCodes for no-content LROs; this TypeSpec rule only allows 202/200/default."
  @added(Versions.v2026_07_01)
  @action("prepareMigration")
  invokePrepareMigration is ArmResourceActionAsyncBase<
    P2SVpnGateway,
    Request = P2sVpnGatewayMigrationParameters,
    Response = P2sVpnGatewayMigrationResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<P2SVpnGateway>,
    Error = CloudError
  >;

  /**
   * Executes a previously prepared migration of the P2S VPN gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "The service completes migration actions with bodyless 204, as required by OpenAPI PostResponseCodes for no-content LROs; this TypeSpec rule only allows 202/200/default."
  @added(Versions.v2026_07_01)
  @action("executeMigration")
  invokeExecuteMigration is ArmResourceActionAsyncBase<
    P2SVpnGateway,
    Request = void,
    Response = P2sVpnGatewayMigrationResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<P2SVpnGateway>,
    Error = CloudError
  >;

  /**
   * Commits an executed migration of the P2S VPN gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "The service completes migration actions with bodyless 204, as required by OpenAPI PostResponseCodes for no-content LROs; this TypeSpec rule only allows 202/200/default."
  @added(Versions.v2026_07_01)
  @action("commitMigration")
  invokeCommitMigration is ArmResourceActionAsyncBase<
    P2SVpnGateway,
    Request = void,
    Response = P2sVpnGatewayMigrationResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<P2SVpnGateway>,
    Error = CloudError
  >;

  /**
   * Aborts an uncommitted migration of the P2S VPN gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "The service completes migration actions with bodyless 204, as required by OpenAPI PostResponseCodes for no-content LROs; this TypeSpec rule only allows 202/200/default."
  @added(Versions.v2026_07_01)
  @action("abortMigration")
  invokeAbortMigration is ArmResourceActionAsyncBase<
    P2SVpnGateway,
    Request = void,
    Response = P2sVpnGatewayMigrationResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<P2SVpnGateway>,
    Error = CloudError
  >;
}

@@doc(P2SVpnGateway.name, "The name of the gateway.");
@@doc(P2SVpnGateway.properties, "Properties of the P2SVpnGateway.");
@@doc(
  P2SVpnGateways.createOrUpdate::parameters.resource,
  "Parameters supplied to create or Update a virtual wan p2s vpn gateway."
);
@@doc(
  P2SVpnGateways.updateTags::parameters.properties,
  "Parameters supplied to update a virtual wan p2s vpn gateway tags."
);
@@doc(
  P2SVpnGateways.generateVpnProfile::parameters.body,
  "Parameters supplied to the generate P2SVpnGateway VPN client package operation."
);
@@doc(
  P2SVpnGateways.getP2sVpnConnectionHealthDetailed::parameters.body,
  "Request parameters supplied to get p2s vpn connections detailed health."
);
@@doc(
  P2SVpnGateways.disconnectP2sVpnConnections::parameters.body,
  "The parameters are supplied to disconnect p2s vpn connections."
);
