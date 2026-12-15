import "../common/models.tsp";
import "./models.tsp";

using TypeSpec.Http;

namespace Azure.AI.Projects;

alias EvaluationTaxonomiesPreviewHeader = WithRequiredFoundryPreviewHeader<FoundryFeaturesOptInKeys.evaluations_v1_preview>;

alias EvaluationTaxonomiesFilterQueryParamsTraits = {
  /** The input name query parameter. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @query("inputName")
  @doc("Filter by the evaluation input name.")
  inputName?: string;

  /** The input type query parameter. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @query("inputType")
  @doc("Filter by taxonomy input type.")
  inputType?: string;
};

#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "We are using service specific operation templates"
@tag("Evaluation Taxonomies")
interface EvaluationTaxonomies {
  /** Retrieves the specified evaluation taxonomy. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  @summary("Get an evaluation taxonomy")
  get is FoundryResourceOperation<
    EvaluationTaxonomy,
    {
      ...EvaluationTaxonomiesPreviewHeader;
    },
    Azure.Core.Foundations.ResourceOkResponse<EvaluationTaxonomy>
  >;

  /** Returns the evaluation taxonomies available in the project, optionally filtered by input name or input type. */
  #suppress "@azure-tools/typespec-foundry-core/standard-pagination" "Back compat: Existing list operation; changing its paging parameters or response would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method EvaluationTaxonomies.listEvaluationTaxonomies; renaming it would change the client API."
  @summary("List evaluation taxonomies")
  @Rest.listsResource(EvaluationTaxonomy)
  list is FoundryResourceList<
    EvaluationTaxonomy,
    EvaluationTaxonomiesFilterQueryParamsTraits &
      EvaluationTaxonomiesPreviewHeader,
    Azure.Core.Page<EvaluationTaxonomy>
  >;

  /** Removes the specified evaluation taxonomy from the project. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  @summary("Delete an evaluation taxonomy")
  @Http.delete
  delete is FoundryResourceOperation<
    EvaluationTaxonomy,
    {
      ...EvaluationTaxonomiesPreviewHeader;
    },
    Http.NoContentResponse
  >;

  /** Creates or replaces the specified evaluation taxonomy with the provided definition. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  @summary("Create an evaluation taxonomy")
  @put
  @route("/evaluationtaxonomies/{name}")
  create is FoundryOperation<
    {
      ...EvaluationTaxonomiesPreviewHeader;

      @doc("The name of the evaluation taxonomy.")
      @path
      name: string;

      @doc("The evaluation taxonomy.")
      @body
      taxonomy: EvaluationTaxonomy;
    },
    Azure.Core.Foundations.ResourceCreatedOrOkResponse<EvaluationTaxonomy>
  >;

  /** Modifies the specified evaluation taxonomy with the provided changes. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@typespec/http/deprecated-implicit-optionality" "Legacy implicit optionality - DO NOT COPY"
  @summary("Update an evaluation taxonomy")
  @patch(#{ implicitOptionality: true })
  @route("/evaluationtaxonomies/{name}")
  update is FoundryOperation<
    {
      ...EvaluationTaxonomiesPreviewHeader;

      @doc("The name of the evaluation taxonomy.")
      @path
      name: string;

      @doc("The evaluation taxonomy.")
      @body
      taxonomy: EvaluationTaxonomy;
    },
    OkResponse & EvaluationTaxonomy
  >;
}
