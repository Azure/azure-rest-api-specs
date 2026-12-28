import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./NetworkInterface.models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;

alias NetworkInterfaceOps = Azure.ResourceManager.Legacy.LegacyOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    @path
    @segment("providers")
    providerName: "microsoft.Compute";

    /** The name of the cloud service. */
    @path
    @segment("cloudServices")
    @key
    cloudServiceName: string;

    /** The name of role instance. */
    @path
    @segment("roleInstances")
    @key
    roleInstanceName: string;
  },
  {
    /** The name of the network interface. */
    @path
    @segment("networkInterfaces")
    @key
    networkInterfaceName: string;
  }
>;

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published NetworkInterface tracked resource does not expose a PATCH/PUT operation."
@featureFile(Features.virtualNetwork)
@armResourceOperations
interface NetworkInterfaces {
  /**
   * Get the specified network interface in a cloud service.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method NetworkInterfaces.getCloudServiceNetworkInterface; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  getCloudServiceNetworkInterface is NetworkInterfaceOps.Read<
    NetworkInterface,
    Parameters = {
      /**
       * Expands referenced resources.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing NetworkInterfaces.getCloudServiceNetworkInterface.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    },
    OverrideErrorType = CloudError
  >;

  /**
   * Gets information about all network interfaces in a role instance in a cloud service.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method NetworkInterfaces.listCloudServiceRoleInstanceNetworkInterfaces; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listCloudServiceRoleInstanceNetworkInterfaces is NetworkInterfaceOps.List<
    NetworkInterface,
    OverrideErrorType = CloudError
  >;
}
alias NetworkInterfaceOperationGroupOps = Azure.ResourceManager.Legacy.LegacyOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;
    ...Azure.ResourceManager.Legacy.Provider;
  },
  {
    /** The name of the network interface. */
    @path
    @segment("networkInterfaces")
    @key
    networkInterfaceName: string;
  }
>;

@featureFile(Features.virtualNetwork)
@armResourceOperations(#{ omitTags: true })
interface NetworkInterfaceOperationGroup {
  /**
   * Gets information about the specified network interface.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkInterfaces")
  get is NetworkInterfaceOperationGroupOps.Read<
    NetworkInterface,
    Parameters = {
      /**
       * Expands referenced resources.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing NetworkInterfaceOperationGroup.get.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    },
    OverrideErrorType = CloudError
  >;

  /**
   * Creates or updates a network interface.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkInterfaces")
  createOrUpdate is NetworkInterfaceOperationGroupOps.CreateOrUpdateAsync<
    NetworkInterface,
    OverrideErrorType = CloudError
  >;

  /**
   * Updates a network interface tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkInterfaces")
  @patch(#{ implicitOptionality: false })
  updateTags is NetworkInterfaceOperationGroupOps.CustomPatchSync<
    NetworkInterface,
    PatchModel = TagsObject,
    OverrideErrorType = CloudError
  >;

  /**
   * Deletes the specified network interface.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NetworkInterfaces")
  delete is NetworkInterfaceOperationGroupOps.DeleteWithoutOkAsync<
    NetworkInterface,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    OverrideErrorType = CloudError
  >;

  /**
   * Gets all network interfaces in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkInterfaces")
  list is NetworkInterfaceOperationGroupOps.List<
    NetworkInterface,
    OverrideErrorType = CloudError
  >;

  /**
   * Gets all network interfaces in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkInterfaces")
  listAll is ArmListBySubscriptionWithResourceName<
    NetworkInterface,
    OverrideResourceName = "NetworkInterfaces",
    Error = CloudError
  >;

  /**
   * Gets all route tables applied to a network interface.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkInterfaces")
  @post
  @action("effectiveRouteTable")
  getEffectiveRouteTable is NetworkInterfaceOperationGroupOps.ActionAsync<
    NetworkInterface,
    void,
    EffectiveRouteListResult,
    OverrideErrorType = CloudError
  >;

  /**
   * Gets all network security groups applied to a network interface.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkInterfaces")
  @post
  @action("effectiveNetworkSecurityGroups")
  listEffectiveNetworkSecurityGroups is NetworkInterfaceOperationGroupOps.ActionAsync<
    NetworkInterface,
    void,
    EffectiveNetworkSecurityGroupListResult,
    OverrideErrorType = CloudError
  >;

  /**
   * List all load balancers in a network interface.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkInterfaces")
  @list
  @get
  @action("loadBalancers")
  networkInterfaceLoadBalancersList is NetworkInterfaceOperationGroupOps.ActionSync<
    NetworkInterface,
    void,
    ArmResponse<NetworkInterfaceLoadBalancerListResult>,
    OverrideErrorType = CloudError
  >;
}

@@doc(NetworkInterface.name, "The name of the network interface.");
@@doc(NetworkInterface.properties, "Properties of the network interface.");
@@doc(
  NetworkInterfaceOperationGroup.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update network interface operation."
);
@@doc(
  NetworkInterfaceOperationGroup.updateTags::parameters.properties,
  "Parameters supplied to update network interface tags."
);
