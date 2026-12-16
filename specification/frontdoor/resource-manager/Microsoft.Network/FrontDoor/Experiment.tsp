import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Profile.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * Defines the properties of an Experiment
 */
#suppress "@azure-tools/typespec-azure-core/no-private-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-resource-manager/arm-custom-resource-usage-discourage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@parentResource(Profile)
@Http.Private.includeInapplicableMetadataInPayload(false)
model Experiment extends Resource {
  properties?: ExperimentProperties;

  @visibility(Lifecycle.Read)
  @path
  @key("experimentName")
  @segment("Experiments")
  @pattern("^[a-zA-Z0-9_\\-\\(\\)\\.]*[^\\.]$")
  name: string;
}

@armResourceOperations(#{ omitTags: true })
interface Experiments {
  /**
   * Gets an Experiment by ExperimentName
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @summary("Gets an Experiment by ExperimentName")
  @tag("Experiments")
  get is ArmResourceRead<Experiment, Error = ErrorResponse>;

  /**
   * Creates or updates an Experiment
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @summary("Creates or updates an Experiment")
  @tag("Experiments")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    Experiment,
    Response =
      | ArmResourceUpdatedResponse<Experiment>
      | ArmResourceCreatedResponse<
          Experiment,
          ArmLroLocationHeader<FinalResult = Experiment> &
            Azure.Core.Foundations.RetryAfterHeader
        >
      | (ArmAcceptedLroResponse & {
          @bodyRoot
          _: Experiment;
        }),
    Error = ErrorResponse
  >;

  /**
   * Updates an Experiment
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @summary("Updates an Experiment by Experiment id")
  @patch(#{ implicitOptionality: false })
  @tag("Experiments")
  update is ArmCustomPatchAsync<
    Experiment,
    PatchModel = ExperimentUpdateModel,
    Response =
      | ArmResponse<Experiment>
      | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = Experiment> &
          Azure.Core.Foundations.RetryAfterHeader> & {
          @bodyRoot
          _: Experiment;
        }),
    Error = ErrorResponse
  >;

  /**
   * Deletes an Experiment
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @summary("Deletes an Experiment")
  @tag("Experiments")
  delete is ArmResourceDeleteWithoutOkAsync<
    Experiment,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = ErrorResponse
  >;

  /**
   * Gets a list of Experiments
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @summary("Gets a list of Experiments")
  @tag("Experiments")
  listByProfile is ArmResourceListByParent<
    Experiment,
    Response = ArmResponse<ExperimentList>,
    Error = ErrorResponse
  >;

  /**
   * Gets a Latency Scorecard for a given Experiment
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @get
  @action("LatencyScorecard")
  @summary("Gets a Latency Scorecard for a given Experiment")
  @tag("Reports")
  getLatencyScorecards is ArmResourceActionSync<
    Experiment,
    void,
    ArmResponse<LatencyScorecard>,
    Parameters = GetLatencyScorecardsParameters,
    Error = ErrorResponse
  >;

  /**
   * Gets a Timeseries for a given Experiment
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @summary("Gets a Timeseries for a given Experiment")
  @get
  @action("Timeseries")
  @tag("Reports")
  getTimeseries is ArmResourceActionSync<
    Experiment,
    void,
    ArmResponse<Timeseries>,
    Parameters = GetTimeseriesParameters,
    Error = ErrorResponse
  >;
}

@@doc(
  Experiment.name,
  "The Experiment identifier associated with the Experiment"
);
@@doc(Experiment.properties, "The properties of an Experiment");
@@doc(
  Experiments.createOrUpdate::parameters.resource,
  "The Experiment resource"
);
@@doc(Experiments.update::parameters.properties, "The Experiment Update Model");
