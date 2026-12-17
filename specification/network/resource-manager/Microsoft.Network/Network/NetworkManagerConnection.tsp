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
 * The Network Manager Connection resource
 */
@subscriptionResource
@featureFile(Features.networkManager)
model NetworkManagerConnection
  is ChildResourceInstance<NetworkManagerConnectionProperties> {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("networkManagerConnectionName")
  @segment("networkManagerConnections")
  name: string;

  /**
   * The system metadata related to this resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "The generic resource marker exposes this legacy resource envelope property."
  @visibility(Lifecycle.Read)
  systemData?: Azure.ResourceManager.Foundations.SystemData;
}

alias NetworkManagerConnectionOps = Azure.ResourceManager.Legacy.ExtensionOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;

    /** the provider namespace */
    @path
    @segment("providers")
    @key
    providerNamespace: "Microsoft.Network";
  },
  {},
  {
    /** Name for the network manager connection. */
    @path
    @segment("networkManagerConnections")
    @key
    networkManagerConnectionName: string;
  }
>;

@featureFile(Features.networkManager)
@armResourceOperations
interface NetworkManagerConnections {
  /**
   * Get a specified connection created by this subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is NetworkManagerConnectionOps.Read<
    NetworkManagerConnection,
    ErrorType = CloudError
  >;

  /**
   * Create a network manager connection on this subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createOrUpdate is NetworkManagerConnectionOps.CreateOrUpdateSync<
    NetworkManagerConnection,
    ErrorType = CloudError
  >;

  /**
   * Delete specified connection created by this subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  delete is NetworkManagerConnectionOps.DeleteSync<
    NetworkManagerConnection,
    ErrorType = CloudError
  >;

  /**
   * List all network manager connections created by this subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is NetworkManagerConnectionOps.List<
    NetworkManagerConnection,
    Parameters = {
      /**
       * An optional query parameter which specifies the maximum number of records to be returned by the server.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @maxValue(20)
      @minValue(1)
      @query("$top")
      $top?: int32;

      /**
       * SkipToken is only used if a previous operation returned a partial result. If a previous response contains a nextLink element, the value of the nextLink element will include a skipToken parameter that specifies a starting point to use for subsequent calls.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skipToken query parameter in the operation contract."
      @query("$skipToken")
      $skipToken?: string;
    },
    ErrorType = CloudError
  >;
}

@featureFile(Features.networkManager)
@armResourceOperations(#{ omitTags: true })
interface ManagementGroupNetworkManagerConnections {
  /**
   * Get a specified connection created by this management group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkManagerConnections")
  get is Extension.Read<
    Extension.ManagementGroup<"managementGroupId">,
    NetworkManagerConnection,
    Error = CloudError
  >;

  /**
   * Create a network manager connection on this management group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkManagerConnections")
  createOrUpdate is Extension.CreateOrReplaceSync<
    Extension.ManagementGroup<"managementGroupId">,
    NetworkManagerConnection,
    Error = CloudError
  >;

  /**
   * Delete specified pending connection created by this management group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkManagerConnections")
  delete is Extension.DeleteSync<
    Extension.ManagementGroup<"managementGroupId">,
    NetworkManagerConnection,
    Error = CloudError
  >;

  /**
   * List all network manager connections created by this management group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkManagerConnections")
  list is Extension.ListByTarget<
    Extension.ManagementGroup<"managementGroupId">,
    NetworkManagerConnection,
    Parameters = {
      /**
       * An optional query parameter which specifies the maximum number of records to be returned by the server.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @maxValue(20)
      @minValue(1)
      @query("$top")
      $top?: int32;

      /**
       * SkipToken is only used if a previous operation returned a partial result. If a previous response contains a nextLink element, the value of the nextLink element will include a skipToken parameter that specifies a starting point to use for subsequent calls.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skipToken query parameter in the operation contract."
      @query("$skipToken")
      $skipToken?: string;
    },
    Error = CloudError
  >;
}

@@doc(
  NetworkManagerConnection.name,
  "Name for the network manager connection."
);
@@doc(NetworkManagerConnection.properties, "The scope connection properties");
@@doc(
  NetworkManagerConnections.createOrUpdate::parameters.resource,
  "Network manager connection to be created/updated."
);
@@doc(
  ManagementGroupNetworkManagerConnections.createOrUpdate::parameters.resource,
  "Network manager connection to be created/updated."
);
