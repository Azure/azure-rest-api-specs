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
 * The Managed Network resource
 */
@featureFile(Features.networkManager)
model NetworkManager is ResourceInstance<NetworkManagerProperties> {
  @visibility(Lifecycle.Read)
  @path
  @key("networkManagerName")
  @segment("networkManagers")
  @pattern("^[0-9a-zA-Z]([0-9a-zA-Z_.-]{0,62}[0-9a-zA-Z_])?$")
  name: string;

  /** A unique read-only string that changes whenever the resource is updated. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;

  /**
   * The system metadata related to this resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "The generic resource marker exposes this legacy resource envelope property."
  @visibility(Lifecycle.Read)
  systemData?: Azure.ResourceManager.Foundations.SystemData;
}

@featureFile(Features.networkManager)
@armResourceOperations(#{ omitTags: true })
interface NetworkManagers {
  /**
   * Gets the specified Network Manager.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkManagers")
  get is ArmResourceRead<NetworkManager, Error = CloudError>;

  /**
   * Creates or updates a Network Manager.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkManagers")
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    NetworkManager,
    Error = CloudError
  >;

  /**
   * Patch NetworkManager.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkManagers")
  @patch(#{ implicitOptionality: false })
  patch is ArmCustomPatchSync<
    NetworkManager,
    PatchModel = PatchObject,
    Error = CloudError
  >;

  /**
   * Deletes a network manager.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NetworkManagers")
  delete is ArmResourceDeleteWithoutOkAsync<
    NetworkManager,
    Parameters = {
      /**
       * Deletes the resource even if it is part of a deployed configuration. If the configuration has been deployed, the service will do a cleanup deployment in the background, prior to the delete.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing NetworkManagers.delete.force retains the force query parameter for DELETE operations; preserve wire compatibility."
      @query("force")
      force?: boolean;
    },
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * List network managers in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkManagers")
  list is ArmResourceListByParent<
    NetworkManager,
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

  /**
   * List all network managers in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkManagers")
  listBySubscription is ArmListBySubscriptionWithResourceName<
    NetworkManager,
    OverrideResourceName = "NetworkManager",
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

  /**
   * Lists active connectivity configurations in a network manager.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @operationId("ListActiveConnectivityConfigurations")
  @tag("NetworkManagerActiveConnectivityConfigurations")
  listActiveConnectivityConfigurations is ArmResourceActionSync<
    NetworkManager,
    ActiveConfigurationParameter,
    ArmResponse<ActiveConnectivityConfigurationsListResult>,
    Parameters = {
      /**
       * An optional query parameter which specifies the maximum number of records to be returned by the server.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listActiveConnectivityConfigurations POST contract uses $top in the query; preserve wire compatibility."
      @maxValue(20)
      @minValue(1)
      @query("$top")
      $top?: int32;
    },
    Error = CloudError
  >;

  /**
   * Lists active security admin rules in a network manager.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @operationId("ListActiveSecurityAdminRules")
  @tag("NetworkManagerActiveConfigurations")
  listActiveSecurityAdminRules is ArmResourceActionSync<
    NetworkManager,
    ActiveConfigurationParameter,
    ArmResponse<ActiveSecurityAdminRulesListResult>,
    Parameters = {
      /**
       * An optional query parameter which specifies the maximum number of records to be returned by the server.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listActiveSecurityAdminRules POST contract uses $top in the query; preserve wire compatibility."
      @maxValue(20)
      @minValue(1)
      @query("$top")
      $top?: int32;
    },
    Error = CloudError
  >;

  /**
   * Post a Network Manager Commit.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NetworkManagers")
  @action("commit")
  post is ArmResourceActionAsyncBase<
    NetworkManager,
    Request = NetworkManagerCommit,
    Response =
      | ArmResponse<NetworkManagerCommit>
      | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = NetworkManagerCommit> &
          Azure.Core.Foundations.RetryAfterHeader> & {
          @bodyRoot
          _: NetworkManagerCommit;
        }),
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkManager>,
    Error = CloudError
  >;

  /**
   * Post to List of Network Manager Deployment Status.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("NetworkManagers")
  @action("listDeploymentStatus")
  networkManagerDeploymentStatusList is ArmResourceActionSync<
    NetworkManager,
    NetworkManagerDeploymentStatusParameter,
    ArmResponse<NetworkManagerDeploymentStatusListResult>,
    Parameters = {
      /**
       * An optional query parameter which specifies the maximum number of records to be returned by the server.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing networkManagerDeploymentStatusList POST contract uses $top in the query; preserve wire compatibility."
      @maxValue(20)
      @minValue(1)
      @query("$top")
      $top?: int32;
    },
    Error = CloudError
  >;
}

@@doc(NetworkManager.name, "The name of the network manager.");
@@doc(NetworkManager.properties, "The network manager properties");
@@doc(
  NetworkManagers.createOrUpdate::parameters.resource,
  "Parameters supplied to specify which network manager is."
);
@@doc(
  NetworkManagers.patch::parameters.properties,
  "Parameters supplied to specify which network manager is."
);
@@doc(
  NetworkManagers.listActiveConnectivityConfigurations::parameters.body,
  "Active Configuration Parameter."
);
@@doc(
  NetworkManagers.listActiveSecurityAdminRules::parameters.body,
  "Active Configuration Parameter."
);
@@doc(
  NetworkManagers.post::parameters.body,
  "Parameters supplied to specify which Managed Network commit is."
);
@@doc(
  NetworkManagers.networkManagerDeploymentStatusList::parameters.body,
  "Parameters supplied to specify which Managed Network deployment status is."
);
