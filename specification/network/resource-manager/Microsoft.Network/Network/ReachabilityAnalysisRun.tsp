import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./VerifierWorkspace.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * Configuration information for analysis run.
 */
@featureFile(Features.virtualNetwork)
@parentResource(VerifierWorkspace)
model ReachabilityAnalysisRun is CommonProxyResourceInstance<
  ReachabilityAnalysisRunProperties,
  false
> {
  /**
   * The name of the resource.
   */
  @visibility(Lifecycle.Read)
  @path
  @key("reachabilityAnalysisRunName")
  @segment("reachabilityAnalysisRuns")
  @pattern("^[0-9a-zA-Z]([0-9a-zA-Z_.-]{0,62}[0-9a-zA-Z_])?$")
  name: string;

  /**
   * The system metadata related to this resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "The generic resource marker exposes this legacy resource envelope property."
  @visibility(Lifecycle.Read)
  systemData?: Azure.ResourceManager.Foundations.SystemData;
}

@featureFile(Features.virtualNetwork)
@armResourceOperations
interface ReachabilityAnalysisRuns {
  /**
   * Gets Reachability Analysis Run.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Gets Reachability Analysis Run.")
  get is ArmResourceRead<ReachabilityAnalysisRun, Error = CommonErrorResponse>;

  /**
   * Creates Reachability Analysis Runs.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Creates Reachability Analysis Runs.")
  create is ArmResourceCreateOrReplaceSync<
    ReachabilityAnalysisRun,
    Error = CommonErrorResponse
  >;

  /**
   * Deletes Reachability Analysis Run.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Deletes Reachability Analysis Run.")
  delete is ArmResourceDeleteWithoutOkAsync<
    ReachabilityAnalysisRun,
    Error = CommonErrorResponse
  >;

  /**
   * Gets list of Reachability Analysis Runs.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Gets list of Reachability Analysis Runs.")
  list is ArmResourceListByParent<
    ReachabilityAnalysisRun,
    Parameters = ReachabilityAnalysisRunsListParameters,
    Error = CommonErrorResponse
  >;
}

alias ReachabilityAnalysisRunsListParameters = {
  /**
   * Optional skip token.
   */
  @query("skipToken")
  skipToken?: string;

  /**
   * Optional num entries to skip.
   */
  @query("skip")
  skip?: int32 = 0;

  /**
   * Optional num entries to show.
   */
  @query("top")
  top?: int32 = 50;

  /**
   * Optional key by which to sort.
   */
  @query("sortKey")
  sortKey?: string;

  /**
   * Optional sort value for pagination.
   */
  @query("sortValue")
  sortValue?: string;
};

@@doc(ReachabilityAnalysisRun.name, "Reachability Analysis Run name.");
@@doc(
  ReachabilityAnalysisRun.properties,
  "Represents the Reachability Analysis Run properties."
);
@@doc(
  ReachabilityAnalysisRuns.create::parameters.resource,
  "Analysis Run resource object to create/update."
);
