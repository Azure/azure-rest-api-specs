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
 * NetworkVirtualAppliance Resource.
 */
@featureFile(Features.virtualNetwork)
model NetworkVirtualAppliance
  is ResourceInstance<NetworkVirtualAppliancePropertiesFormat> {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("networkVirtualApplianceName")
  @segment("networkVirtualAppliances")
  name: string;

  /**
   * The service principal that has read access to cloud-init and config blob.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  identity?: ManagedServiceIdentity;

  /** A unique read-only string that changes whenever the resource is updated. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;
}

alias NetworkVirtualApplianceNetworkVirtualApplianceOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    /** The name of the Network Virtual Appliance. */
    @path
    @segment("networkVirtualAppliances")
    @key
    networkVirtualApplianceName: string;
  },
  {
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    @path
    @segment("networkVirtualApplianceConnections")
    @key
    connectionName: string;
  },
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/networkVirtualApplianceConnections/{connectionName}",
  }
>;

@featureFile(Features.virtualWAN)
@armResourceOperations(#{ allowStaticRoutes: true, omitTags: true })
interface NetworkVirtualApplianceConnections {
  /**
   * Creates a connection to Network Virtual Appliance, if it doesn't exist else updates the existing NVA connection'
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped PUT operation Microsoft.Network.NetworkVirtualApplianceConnections.networkVirtualApplianceConnectionsCreateOrUpdate and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @put
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/networkVirtualApplianceConnections/{connectionName}")
  networkVirtualApplianceConnectionsCreateOrUpdate is NetworkVirtualApplianceNetworkVirtualApplianceOps.ActionAsync<
    NetworkVirtualAppliance,
    NetworkVirtualApplianceConnection,
    void,
    Response =
      | ArmResponse<NetworkVirtualApplianceConnection>
      | (ArmResourceCreatedResponse<
          NetworkVirtualApplianceConnection,
          LroHeaders = ArmAsyncOperationHeader<FinalResult = NetworkVirtualApplianceConnection>
        > &
          Azure.Core.Foundations.RetryAfterHeader),
    OverrideErrorType = CloudError
  >;

  /**
   * Retrieves the details of specified NVA connection.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.NetworkVirtualApplianceConnections.networkVirtualApplianceConnectionsGet and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @get
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/networkVirtualApplianceConnections/{connectionName}")
  networkVirtualApplianceConnectionsGet is NetworkVirtualApplianceNetworkVirtualApplianceOps.ActionSync<
    NetworkVirtualAppliance,
    void,
    Response = ArmResponse<NetworkVirtualApplianceConnection>,
    OverrideErrorType = CloudError
  >;

  /**
   * Deletes a NVA connection.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped DELETE operation Microsoft.Network.NetworkVirtualApplianceConnections.networkVirtualApplianceConnectionsDelete and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @delete
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkVirtualAppliances/{networkVirtualApplianceName}/networkVirtualApplianceConnections/{connectionName}")
  networkVirtualApplianceConnectionsDelete is NetworkVirtualApplianceNetworkVirtualApplianceOps.ActionAsync<
    NetworkVirtualAppliance,
    void,
    void,
    Response =
      | {
          @body body: void;
        }
      | ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = void>>
      | NoContentResponse,
    OverrideErrorType = CloudError
  >;

  /**
   * Lists NetworkVirtualApplianceConnections under the NVA.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.NetworkVirtualApplianceConnections.networkVirtualApplianceConnectionsList and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @list
  @get
  @autoRoute
  @action("networkVirtualApplianceConnections")
  networkVirtualApplianceConnectionsList is ArmResourceActionSync<
    NetworkVirtualAppliance,
    void,
    ArmResponse<NetworkVirtualApplianceConnectionList>,
    Error = CloudError
  >;
}

@featureFile(Features.virtualNetwork)
@armResourceOperations
interface NetworkVirtualAppliances {
  /**
   * Gets the specified Network Virtual Appliance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<
    NetworkVirtualAppliance,
    Parameters = {
      /**
       * Expands referenced resources.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing NetworkVirtualAppliances.get.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    },
    Error = CloudError
  >;

  /**
   * Creates or updates the specified Network Virtual Appliance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @Azure.Core.useFinalStateVia("azure-async-operation")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    NetworkVirtualAppliance,
    LroHeaders = ArmCombinedLroHeaders<FinalResult = NetworkVirtualAppliance> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Updates a Network Virtual Appliance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchSync<
    NetworkVirtualAppliance,
    PatchModel = TagsObject,
    Error = CloudError
  >;

  /**
   * Deletes the specified Network Virtual Appliance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteWithoutOkAsync<
    NetworkVirtualAppliance,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Lists all Network Virtual Appliances in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByResourceGroup is ArmResourceListByParent<
    NetworkVirtualAppliance,
    Error = CloudError
  >;

  /**
   * Gets all Network Virtual Appliances in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is ArmListBySubscriptionWithResourceName<
    NetworkVirtualAppliance,
    OverrideResourceName = "NetworkVirtualAppliance",
    Error = CloudError
  >;

  /**
   * Restarts one or more VMs belonging to the specified Network Virtual Appliance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  restart is ArmResourceActionAsync<
    NetworkVirtualAppliance,
    NetworkVirtualApplianceInstanceIds,
    NetworkVirtualApplianceInstanceIds,
    OptionalRequestBody = true,
    Error = CloudError
  >;

  /**
   * Reimages one VM belonging to the specified Network Virtual Appliance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  reimage is ArmResourceActionAsync<
    NetworkVirtualAppliance,
    NetworkVirtualApplianceInstanceIds,
    NetworkVirtualApplianceInstanceIds,
    OptionalRequestBody = true,
    Error = CloudError
  >;

  /**
   * Retrieves the boot diagnostic logs for a VM instance belonging to the specified Network Virtual Appliance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  getBootDiagnosticLogs is ArmResourceActionAsync<
    NetworkVirtualAppliance,
    NetworkVirtualApplianceBootDiagnosticParameters,
    NetworkVirtualApplianceInstanceId,
    Error = CloudError
  >;

  /**
   * Prepares the migration of the specified Network Virtual Appliance. This is the first step of a migration workflow, such as migrating to a new OS version or to the new internal load balancer architecture.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "The generic resource marker exposes this legacy action response shape."
  @added(Versions.v2025_09_01)
  prepareMigration is ArmResourceActionAsyncBase<
    NetworkVirtualAppliance,
    Request = NetworkVirtualAppliancePrepareMigrationRequest,
    Response =
      | ArmAcceptedLroResponse
      | ArmNoContentResponse<"Action completed successfully.">,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkVirtualAppliance>,
    Error = CloudError
  >;

  /**
   * Executes the migration of the specified Network Virtual Appliance. This step performs the migration workflow that was previously prepared.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "The generic resource marker exposes this legacy action response shape."
  @added(Versions.v2025_09_01)
  executeMigration is ArmResourceActionAsyncBase<
    NetworkVirtualAppliance,
    Request = NetworkVirtualApplianceExecuteMigrationRequest,
    Response =
      | ArmAcceptedLroResponse
      | ArmNoContentResponse<"Action completed successfully.">,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkVirtualAppliance>,
    Error = CloudError
  >;

  /**
   * Commits the migration of the specified Network Virtual Appliance. This finalizes a previously executed migration workflow.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "The generic resource marker exposes this legacy action response shape."
  @added(Versions.v2025_09_01)
  commitMigration is ArmResourceActionAsyncBase<
    NetworkVirtualAppliance,
    Request = NetworkVirtualApplianceCommitMigrationRequest,
    Response =
      | ArmAcceptedLroResponse
      | ArmNoContentResponse<"Action completed successfully.">,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkVirtualAppliance>,
    Error = CloudError
  >;

  /**
   * Aborts an in-progress migration of the specified Network Virtual Appliance and rolls back to the previous state.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "The generic resource marker exposes this legacy action response shape."
  @added(Versions.v2025_09_01)
  abortMigration is ArmResourceActionAsyncBase<
    NetworkVirtualAppliance,
    Request = void,
    Response =
      | ArmAcceptedLroResponse
      | ArmNoContentResponse<"Action completed successfully.">,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkVirtualAppliance>,
    Error = CloudError
  >;
}

@@doc(NetworkVirtualAppliance.name, "The name of Network Virtual Appliance.");
@@doc(
  NetworkVirtualAppliance.properties,
  "Properties of the Network Virtual Appliance."
);
@@doc(
  NetworkVirtualAppliances.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update Network Virtual Appliance."
);
@@doc(
  NetworkVirtualAppliances.updateTags::parameters.properties,
  "Parameters supplied to Update Network Virtual Appliance Tags."
);
@@doc(
  NetworkVirtualAppliances.restart::parameters.body,
  "Specifies a list of virtual machine instance IDs from the Network Virtual Appliance VM instances."
);
@@doc(
  NetworkVirtualAppliances.reimage::parameters.body,
  "Specifies a list of virtual machine instance IDs from the Network Virtual Appliance VM instances."
);
@@doc(
  NetworkVirtualAppliances.getBootDiagnosticLogs::parameters.body,
  "Parameters supplied to retrieve boot diagnostic logs for a NVA VM instance"
);
@@doc(
  NetworkVirtualAppliances.prepareMigration::parameters.body,
  "Parameters supplied to prepare the migration of the Network Virtual Appliance."
);
@@doc(
  NetworkVirtualAppliances.executeMigration::parameters.body,
  "Parameters supplied to execute the migration of the Network Virtual Appliance."
);
@@doc(
  NetworkVirtualAppliances.commitMigration::parameters.body,
  "Parameters supplied to commit the migration of the Network Virtual Appliance."
);
@@doc(
  NetworkVirtualApplianceConnections.networkVirtualApplianceConnectionsCreateOrUpdate::parameters.body,
  "Parameters supplied in an NetworkVirtualApplianceConnection PUT operation."
);
