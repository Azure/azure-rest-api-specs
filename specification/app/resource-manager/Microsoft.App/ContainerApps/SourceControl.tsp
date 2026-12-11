import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./ContainerApp.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.App;
/**
 * Container App SourceControl.
 */
@parentResource(ContainerApp)
model SourceControl
  is Azure.ResourceManager.ProxyResource<SourceControlProperties> {
  ...ResourceNameParameter<
    Resource = SourceControl,
    KeyName = "sourceControlName",
    SegmentName = "sourcecontrols",
    NamePattern = ""
  >;
}

@armResourceOperations
interface ContainerAppsSourceControls {
  /**
   * Get a SourceControl of a Container App.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Get a SourceControl of a Container App.")
  get is ArmResourceRead<SourceControl, Error = DefaultErrorResponse>;

  /**
   * Create or update the SourceControl for a Container App.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Create or update the SourceControl for a Container App.")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    SourceControl,
    Parameters = {
      /**
       * Github personal access token used for SourceControl.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @removed(Versions.v2026_01_01)
      @removed(Versions.v2026_07_01)
      @header
      `x-ms-github-auxiliary`?: string;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = SourceControl> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = DefaultErrorResponse
  >;

  /**
   * Delete a Container App SourceControl.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @summary("Delete a Container App SourceControl.")
  delete is ArmResourceDeleteWithoutOkAsync<
    SourceControl,
    Parameters = {
      /**
       * Github personal access token used for SourceControl.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @removed(Versions.v2026_01_01)
      @removed(Versions.v2026_07_01)
      @header
      `x-ms-github-auxiliary`?: string;

      /**
       * Ignore Workflow Deletion Failure.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ContainerAppsSourceControls.delete.ignoreWorkflowDeletionFailure retains the ignoreWorkflowDeletionFailure query parameter for DELETE operations; preserve wire compatibility."
      @removed(Versions.v2026_01_01)
      @removed(Versions.v2026_07_01)
      @query("ignoreWorkflowDeletionFailure")
      ignoreWorkflowDeletionFailure?: boolean;

      /**
       * Delete workflow.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ContainerAppsSourceControls.delete.deleteWorkflow retains the deleteWorkflow query parameter for DELETE operations; preserve wire compatibility."
      @removed(Versions.v2026_01_01)
      @removed(Versions.v2026_07_01)
      @query("deleteWorkflow")
      deleteWorkflow?: boolean;
    },
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = DefaultErrorResponse
  >;

  /**
   * Get the Container App SourceControls in a given resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Get the Container App SourceControls in a given resource group.")
  listByContainerApp is ArmResourceListByParent<
    SourceControl,
    Response = ArmResponse<SourceControlCollection>,
    Error = DefaultErrorResponse
  >;
}

@@doc(SourceControl.name, "Name of the Container App SourceControl.");
@@doc(SourceControl.properties, "SourceControl resource specific properties");
@@doc(
  ContainerAppsSourceControls.createOrUpdate::parameters.resource,
  "Properties used to create a Container App SourceControl"
);
