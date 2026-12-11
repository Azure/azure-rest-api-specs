import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./StorageSyncService.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.StorageSync;
/**
 * Workflow resource.
 */
@parentResource(StorageSyncService)
model Workflow is Azure.ResourceManager.ProxyResource<WorkflowProperties> {
  ...ResourceNameParameter<
    Resource = Workflow,
    KeyName = "workflowId",
    SegmentName = "workflows",
    NamePattern = ""
  >;
}

@armResourceOperations
interface Workflows {
  /**
   * Get Workflows resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses StorageSyncError for its error response."
  get is ArmResourceRead<
    Workflow,
    Response = ArmResponse<Workflow> & {
      @header("x-ms-correlation-request-id")
      @doc("correlation request id.")
      xMsCorrelationRequestId?: string;

      @header("x-ms-request-id")
      @doc("request id.")
      xMsRequestId?: string;
    },
    Error = StorageSyncError
  >;

  /**
   * Get a Workflow List
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses StorageSyncError for its error response."
  listByStorageSyncService is ArmResourceListByParent<
    Workflow,
    Response = ArmResponse<WorkflowArray> & {
      @header("x-ms-correlation-request-id")
      @doc("correlation request id.")
      xMsCorrelationRequestId?: string;

      @header("x-ms-request-id")
      @doc("request id.")
      xMsRequestId?: string;
    },
    Error = StorageSyncError
  >;

  /**
   * Abort the given workflow.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses StorageSyncError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published Workflows_Abort POST response is HTTP 200 without a body."
  abort is ArmResourceActionSync<
    Workflow,
    void,
    OkResponse & {
      @header("x-ms-correlation-request-id")
      @doc("correlation request id.")
      xMsCorrelationRequestId?: string;

      @header("x-ms-request-id")
      @doc("request id.")
      xMsRequestId?: string;
    },
    Error = StorageSyncError
  >;
}

@@doc(Workflow.name, "workflow Id");
@@doc(Workflow.properties, "Workflow properties.");
