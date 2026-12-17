import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./NetworkManager.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * Instance of Verifier Workspace.
 */
@featureFile(Features.virtualNetwork)
@parentResource(NetworkManager)
model VerifierWorkspace
  is CommonTrackedResourceInstance<VerifierWorkspaceProperties> {
  /**
   * String representing unique etag for the resource document.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "The generic resource marker exposes this legacy resource envelope property."
  @visibility(Lifecycle.Read)
  etag?: string;

  /**
   * The system metadata related to this resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "The generic resource marker exposes this legacy resource envelope property."
  @visibility(Lifecycle.Read)
  systemData?: Azure.ResourceManager.Foundations.SystemData;

  /**
   * The name of the resource.
   */
  @visibility(Lifecycle.Read)
  @path
  @key("workspaceName")
  @segment("verifierWorkspaces")
  @pattern("^[0-9a-zA-Z]([0-9a-zA-Z_.-]{0,62}[0-9a-zA-Z_])?$")
  name: string;
}

@featureFile(Features.virtualNetwork)
@armResourceOperations
interface VerifierWorkspaces {
  /**
   * Gets Verifier Workspace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Gets Verifier Workspace.")
  get is ArmResourceRead<VerifierWorkspace, Error = CommonErrorResponse>;

  /**
   * Creates Verifier Workspace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Creates Verifier Workspace.")
  create is ArmResourceCreateOrReplaceSync<
    VerifierWorkspace,
    Parameters = {
      /**
       * The entity state (ETag) version of the pool to update. This value can be omitted or set to "*" to apply the operation unconditionally.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header("If-Match")
      `If-Match`?: string;
    },
    Error = CommonErrorResponse
  >;

  /**
   * Updates Verifier Workspace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Updates Verifier Workspace.")
  @patch(#{ implicitOptionality: false })
  update is Azure.ResourceManager.Legacy.CustomPatchSync<
    VerifierWorkspace,
    PatchModel = VerifierWorkspaceUpdate,
    Parameters = {
      /**
       * The entity state (ETag) version of the pool to update. This value can be omitted or set to "*" to apply the operation unconditionally.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header("If-Match")
      `If-Match`?: string;
    },
    Error = CommonErrorResponse,
    OptionalRequestBody = true
  >;

  /**
   * Deletes Verifier Workspace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Deletes Verifier Workspace.")
  delete is ArmResourceDeleteWithoutOkAsync<
    VerifierWorkspace,
    Parameters = {
      /**
       * The entity state (ETag) version of the pool to update. This value can be omitted or set to "*" to apply the operation unconditionally.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header("If-Match")
      `If-Match`?: string;
    },
    Error = CommonErrorResponse
  >;

  /**
   * Gets list of Verifier Workspaces.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Gets list of Verifier Workspaces.")
  list is ArmResourceListByParent<
    VerifierWorkspace,
    Parameters = VerifierWorkspacesListParameters,
    Error = CommonErrorResponse
  >;
}

alias VerifierWorkspacesListParameters = {
  /**
   * Optional skip token.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing skipToken query parameter in the operation contract."
  @query("skipToken")
  skipToken?: string;

  /**
   * Optional num entries to skip.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing skip query parameter in the operation contract."
  @query("skip")
  skip?: int32 = 0;

  /**
   * Optional num entries to show.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing top query parameter in the operation contract."
  @query("top")
  top?: int32 = 50;

  /**
   * Optional key by which to sort.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing sortKey query parameter in the operation contract."
  @query("sortKey")
  sortKey?: string;

  /**
   * Optional sort value for pagination.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing sortValue query parameter in the operation contract."
  @query("sortValue")
  sortValue?: string;
};

@@doc(VerifierWorkspace.name, "The name of the resource");
@@doc(
  VerifierWorkspace.properties,
  "Properties of Verifier Workspace resource."
);
@@doc(
  VerifierWorkspaces.create::parameters.resource,
  "Verifier Workspace object to create/update."
);
@@doc(
  VerifierWorkspaces.update::parameters.properties,
  "Verifier Workspace object to create/update."
);
