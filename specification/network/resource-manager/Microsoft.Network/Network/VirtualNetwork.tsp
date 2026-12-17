import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./VirtualNetwork.models.tsp";

using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;

@featureFile(Features.virtualNetwork)
@armResourceOperations(#{ omitTags: true })
interface VirtualNetworks {
  /**
   * Gets the specified virtual network by resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworks")
  get is ArmResourceRead<
    VirtualNetwork,
    Parameters = {
      /**
       * Expands referenced resources.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing VirtualNetworks.get.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    },
    Error = CloudError
  >;

  /**
   * Creates or updates a virtual network in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworks")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    VirtualNetwork,
    Error = CloudError
  >;

  /**
   * Updates a virtual network tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworks")
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchSync<
    VirtualNetwork,
    PatchModel = TagsObject,
    Error = CloudError
  >;

  /**
   * Deletes the specified virtual network.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("VirtualNetworks")
  delete is ArmResourceDeleteWithoutOkAsync<
    VirtualNetwork,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Gets all virtual networks in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworks")
  list is ArmResourceListByParent<VirtualNetwork, Error = CloudError>;

  /**
   * Gets all virtual networks in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("VirtualNetworks")
  listAll is ArmListBySubscriptionWithResourceName<
    VirtualNetwork,
    OverrideResourceName = "VirtualNetwork",
    Error = CloudError
  >;

  /**
   * Checks whether a private IP address is available for use.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @get
  @action("CheckIPAddressAvailability")
  checkIPAddressAvailability is ArmResourceActionSync<
    VirtualNetwork,
    void,
    ArmResponse<IPAddressAvailabilityResult>,
    Parameters = {
      /**
       * The private IP address to be verified.
       */
      #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing ipAddress query parameter in the operation contract."
      @query("ipAddress")
      ipAddress: string;
    },
    Error = CloudError
  >;

  /**
   * Lists usage stats.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @list
  @get
  @action("usages")
  listUsage is ArmResourceActionSync<
    VirtualNetwork,
    void,
    ArmResponse<VirtualNetworkListUsageResult>,
    Error = CloudError
  >;

  /**
   * Gets the Ddos Protection Status of all IP Addresses under the Virtual Network
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @list
  @action("ddosProtectionStatus")
  listDdosProtectionStatus is ArmResourceActionAsync<
    VirtualNetwork,
    void,
    VirtualNetworkDdosProtectionStatusResult,
    Parameters = {
      /**
       * The max number of ip addresses to return.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listDdosProtectionStatus POST contract uses top in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing top query parameter in the operation contract."
      @query("top")
      top?: int32;

      /**
       * The skipToken that is given with nextLink.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listDdosProtectionStatus POST contract uses skipToken in the query; preserve wire compatibility."
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing skipToken query parameter in the operation contract."
      @query("skipToken")
      skipToken?: string;
    },
    Error = CloudError
  >;

  /**
   * Move IP configurations from one virtual network to another.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/invalid-final-state" "azure-async-operation used for LRO polling"
  @added(Versions.v2025_09_01)
  @tag("VirtualNetworks")
  @action("moveIpConfigurations")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  moveIpConfigurations is ArmResourceActionAsync<
    VirtualNetwork,
    MoveIpConfigurationsRequest,
    Response = {
      @body body: void;
    },
    LroHeaders = ArmAsyncOperationHeader<FinalResult = void> &
      ArmLroLocationHeader<FinalResult = void> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;
}

@featureFile(Features.networkManager)
@armResourceOperations(#{ omitTags: true })
interface EffectiveConfigurations {
  /**
   * List all effective connectivity configurations applied on a virtual network.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @operationId("ListNetworkManagerEffectiveConnectivityConfigurations")
  @tag("NetworkManagerEffectiveConnectivityConfiguration")
  listNetworkManagerEffectiveConnectivityConfigurations is ArmResourceActionSync<
    VirtualNetwork,
    QueryRequestOptions,
    ArmResponse<NetworkManagerEffectiveConnectivityConfigurationListResult>,
    Parameters = {
      /**
       * An optional query parameter which specifies the maximum number of records to be returned by the server.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listNetworkManagerEffectiveConnectivityConfigurations POST contract uses $top in the query; preserve wire compatibility."
      @maxValue(20)
      @minValue(1)
      @query("$top")
      $top?: int32;
    },
    Error = CloudError
  >;

  /**
   * List all effective security admin rules applied on a virtual network.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @operationId("ListNetworkManagerEffectiveSecurityAdminRules")
  @tag("NetworkManagerEffectiveSecurityAdminRules")
  listNetworkManagerEffectiveSecurityAdminRules is ArmResourceActionSync<
    VirtualNetwork,
    QueryRequestOptions,
    ArmResponse<NetworkManagerEffectiveSecurityAdminRulesListResult>,
    Parameters = {
      /**
       * An optional query parameter which specifies the maximum number of records to be returned by the server.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listNetworkManagerEffectiveSecurityAdminRules POST contract uses $top in the query; preserve wire compatibility."
      @maxValue(20)
      @minValue(1)
      @query("$top")
      $top?: int32;
    },
    Error = CloudError
  >;
}

@@doc(VirtualNetwork.name, "The name of the virtual network.");
@@doc(VirtualNetwork.properties, "Properties of the virtual network.");
@@doc(
  VirtualNetworks.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update virtual network operation."
);
@@doc(
  VirtualNetworks.updateTags::parameters.properties,
  "Parameters supplied to update virtual network tags."
);
@@doc(
  VirtualNetworks.moveIpConfigurations::parameters.body,
  "Parameters supplied to move IP configurations from one virtual network to another."
);
@@doc(
  EffectiveConfigurations.listNetworkManagerEffectiveConnectivityConfigurations::parameters.body,
  "Parameters supplied to list correct page."
);
@@doc(
  EffectiveConfigurations.listNetworkManagerEffectiveSecurityAdminRules::parameters.body,
  "Parameters supplied to list correct page."
);
