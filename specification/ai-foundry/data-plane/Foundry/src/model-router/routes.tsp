import "@typespec/versioning";
import "../common/models.tsp";
import "../common/servicepatterns.tsp";
import "./models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Azure.AI.Projects;

@tag("Model Router")
@removed(Versions.v1)
interface ModelRouter {
  /**
   * Ranks the offered models for one provider-native inference request and returns an ordered
   * list of eligible candidates. Rank does not run inference.
   */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  @summary("Rank models")
  @operationId("rankModelRouterModels")
  @post
  @route("/model_router:rank")
  @extension("x-ms-foundry-meta", ModelRouterRankRequiredPreviews)
  rank is FoundryDataPlaneRequiredPreviewOperation<
    FoundryFeaturesOptInKeys.rank_v1_preview,
    ModelRouterRankRequest,
    ModelRouterRankResult
  >;

  /** Lists the canonical model IDs that Rank supports for the project, with the model version Rank uses. */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "not yet an Azure operation"
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Preserve the existing inline paged response schema and SDK surface for this preview operation."
  @summary("List Model Router models")
  @operationId("listModelRouterModels")
  @get
  @list
  @route("/model_router:list_models")
  @extension("x-ms-foundry-meta", ModelRouterRankRequiredPreviews)
  listModels is FoundryDataPlaneRequiredPreviewOperation<
    FoundryFeaturesOptInKeys.rank_v1_preview,
    ListModelRouterModelsParameters,
    AgentsPagedResult<ModelRouterSupportedModel>
  >;
}
