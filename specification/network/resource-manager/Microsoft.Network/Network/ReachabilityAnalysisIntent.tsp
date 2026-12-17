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
 * Configuration information or intent on which to do the analysis on.
 */
@featureFile(Features.virtualNetwork)
@parentResource(VerifierWorkspace)
model ReachabilityAnalysisIntent is CommonProxyResourceInstance<
  ReachabilityAnalysisIntentProperties,
  false
> {
  /**
   * The name of the resource.
   */
  @visibility(Lifecycle.Read)
  @path
  @key("reachabilityAnalysisIntentName")
  @segment("reachabilityAnalysisIntents")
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
@armResourceOperations(#{ omitTags: true })
interface ReachabilityAnalysisIntents {
  /**
   * Get the Reachability Analysis Intent.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Get the Reachability Analysis Intent.")
  @tag("ReachabilityAnalysisIntents")
  get is ArmResourceRead<
    ReachabilityAnalysisIntent,
    Error = CommonErrorResponse
  >;

  /**
   * Creates Reachability Analysis Intent.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Creates Reachability Analysis Intent.")
  @tag("ReachabilityAnalysisIntents")
  create is ArmResourceCreateOrReplaceSync<
    ReachabilityAnalysisIntent,
    Error = CommonErrorResponse
  >;

  /**
   * Deletes Reachability Analysis Intent.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Deletes Reachability Analysis Intent.")
  @tag("ReachabilityAnalysisIntent")
  delete is ArmResourceDeleteSync<
    ReachabilityAnalysisIntent,
    Error = CommonErrorResponse
  >;

  /**
   * Gets list of Reachability Analysis Intents .
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Gets list of Reachability Analysis Intents .")
  @tag("ReachabilityAnalysisIntents")
  list is ArmResourceListByParent<
    ReachabilityAnalysisIntent,
    Parameters = ReachabilityAnalysisIntentsListParameters,
    Error = CommonErrorResponse
  >;
}

alias ReachabilityAnalysisIntentsListParameters = {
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

@@doc(ReachabilityAnalysisIntent.name, "Reachability Analysis Intent name.");
@@doc(
  ReachabilityAnalysisIntent.properties,
  "Represents the Reachability Analysis Intent properties."
);
@@doc(
  ReachabilityAnalysisIntents.create::parameters.resource,
  "Reachability Analysis Intent object to create/update."
);
