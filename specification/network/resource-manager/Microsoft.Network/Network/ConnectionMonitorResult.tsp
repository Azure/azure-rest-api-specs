import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./NetworkWatcher.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * Information about the connection monitor.
 */
@featureFile(Features.networkWatcher)
@parentResource(NetworkWatcher)
model ConnectionMonitorResult
  is TrackedResourceWithEtagInstance<ConnectionMonitorResultProperties> {
  /**
   * The name of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("connectionMonitorName")
  @segment("connectionMonitors")
  name: string;
}

@featureFile(Features.networkWatcher)
@armResourceOperations(#{ omitTags: true })
interface ConnectionMonitorResults {
  /**
   * Gets a connection monitor by name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("ConnectionMonitors")
  get is ArmResourceRead<ConnectionMonitorResult, Error = ErrorResponse>;

  /**
   * Create or update a connection monitor.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing PUT request payload for backward compatibility."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("ConnectionMonitors")
  createOrUpdate is Azure.ResourceManager.Legacy.CreateOrUpdateAsync<
    ConnectionMonitorResult,
    Request = ConnectionMonitor,
    Parameters = {
      /**
       * Value indicating whether connection monitor V1 should be migrated to V2 format.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ConnectionMonitorResults.createOrUpdate.migrate retains the migrate query parameter for PUT operations; preserve wire compatibility."
      @query("migrate")
      migrate?: string;
    },
    Error = ErrorResponse
  >;

  /**
   * Update tags of the specified connection monitor.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("ConnectionMonitors")
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchSync<
    ConnectionMonitorResult,
    PatchModel = TagsObject,
    Error = ErrorResponse
  >;

  /**
   * Deletes the specified connection monitor.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("ConnectionMonitors")
  delete is ArmResourceDeleteWithoutOkAsync<
    ConnectionMonitorResult,
    Error = ErrorResponse
  >;

  /**
   * Lists all connection monitors for the specified Network Watcher.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("ConnectionMonitors")
  list is ArmResourceListByParent<
    ConnectionMonitorResult,
    Response = ArmResponse<ConnectionMonitorListResult>,
    Error = ErrorResponse
  >;

  /**
   * Stops the specified connection monitor.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("ConnectionMonitors")
  stop is ArmResourceActionAsync<
    ConnectionMonitorResult,
    void,
    Response = {
      @body body: void;
    },
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmLroLocationHeader<FinalResult = void>,
    Error = ErrorResponse
  >;
}

@@doc(ConnectionMonitorResult.name, "The name of the connection monitor.");
@@doc(
  ConnectionMonitorResult.properties,
  "Properties of the connection monitor result."
);
@@doc(
  ConnectionMonitorResults.createOrUpdate::parameters.resource,
  "Parameters that define the operation to create a connection monitor."
);
@@doc(
  ConnectionMonitorResults.updateTags::parameters.properties,
  "Parameters supplied to update connection monitor tags."
);
