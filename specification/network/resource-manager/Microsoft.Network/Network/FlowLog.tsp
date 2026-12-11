import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./NetworkWatcher.tsp";
import "./FlowLog.models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;

@featureFile(Features.networkWatcher)
@armResourceOperations
interface FlowLogs {
  /**
   * Gets a flow log resource by name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  get is ArmResourceRead<FlowLog, Error = ErrorResponse>;

  /**
   * Create or update a flow log for the specified network security group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    FlowLog,
    Error = ErrorResponse
  >;

  /**
   * Update tags of the specified flow log.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchSync<
    FlowLog,
    PatchModel = TagsObject,
    Error = ErrorResponse
  >;

  /**
   * Deletes the specified flow log resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  delete is ArmResourceDeleteWithoutOkAsync<FlowLog, Error = ErrorResponse>;

  /**
   * Lists all flow log resources for the specified Network Watcher.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  list is ArmResourceListByParent<FlowLog, Error = ErrorResponse>;
}

@@doc(FlowLog.name, "The name of the flow log resource.");
@@doc(FlowLog.properties, "Properties of the flow log.");
@@doc(
  FlowLogs.createOrUpdate::parameters.resource,
  "Parameters that define the create or update flow log resource."
);
@@doc(
  FlowLogs.updateTags::parameters.properties,
  "Parameters supplied to update flow log tags."
);
