import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Databricks;
/**
 * Information about workspace.
 */
model Workspace is Azure.ResourceManager.TrackedResource<
  WorkspaceProperties,
  false
> {
  ...ResourceNameParameter<
    Resource = Workspace,
    KeyName = "workspaceName",
    SegmentName = "workspaces",
    NamePattern = ""
  >;

  /**
   * The SKU of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "For backward compatibility"
  sku?: Sku;
}

@armResourceOperations(#{ omitTags: true })
interface Workspaces {
  /**
   * Gets the workspace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("Workspaces")
  get is ArmResourceRead<Workspace, Error = ErrorResponse>;

  /**
   * Creates a new workspace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("Workspaces")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    Workspace,
    LroHeaders = ArmLroLocationHeader<FinalResult = Workspace> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = ErrorResponse
  >;

  /**
   * Updates a workspace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("Workspaces")
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchAsync<
    Workspace,
    PatchModel = WorkspaceUpdate,
    Error = ErrorResponse
  >;

  /**
   * Deletes the workspace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "For backward compatibility"
  @tag("Workspaces")
  delete is ArmResourceDeleteWithoutOkAsync<
    Workspace,
    Parameters = WorkspaceDeleteParameters,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = ErrorResponse
  >;

  /**
   * Gets all the workspaces within a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("Workspaces")
  listByResourceGroup is ArmResourceListByParent<
    Workspace,
    Error = ErrorResponse
  >;

  /**
   * Gets all the workspaces within a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("Workspaces")
  listBySubscription is ArmListBySubscription<Workspace, Error = ErrorResponse>;
}

alias WorkspaceDeleteParameters = {
  /**
   * Optional parameter to retain default unity catalog data. By default the data will retained if Uc is enabled on the workspace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing WorkspaceDeleteParameters.forceDeletion retains the forceDeletion query parameter for DELETE operations; preserve wire compatibility."
  @query("forceDeletion")
  forceDeletion?: boolean = false;
};

@@maxLength(Workspace.name, 64);
@@minLength(Workspace.name, 3);
@@doc(Workspace.name, "The name of the workspace.");
@@doc(Workspace.properties, "The workspace properties.");
@@doc(
  Workspaces.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update a workspace."
);
@@doc(Workspaces.update::parameters.properties, "The update to the workspace.");
