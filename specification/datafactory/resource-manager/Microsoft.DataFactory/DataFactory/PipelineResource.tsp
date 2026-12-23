import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Factory.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.DataFactory;
/**
 * Pipeline resource type.
 */
@parentResource(Factory)
model PipelineResource is Azure.ResourceManager.ProxyResource<Pipeline, false> {
  ...ResourceNameParameter<
    Resource = PipelineResource,
    KeyName = "pipelineName",
    SegmentName = "pipelines",
    NamePattern = "^[A-Za-z0-9_][^<>*#.%&:\\\\+?/]*$"
  >;
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  ...Azure.ResourceManager.Legacy.EntityTagProperty;
  ...Record<unknown>;
}

@armResourceOperations(#{ omitTags: true })
interface PipelineResources {
  /**
   * Gets a pipeline.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("pipelines")
  get is ArmResourceRead<
    PipelineResource,
    Parameters = {
      /**
       * ETag of the pipeline entity. Should only be specified for get. If the ETag matches the existing entity tag, or if * was provided, then no content will be returned.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header
      `If-None-Match`?: string;
    },
    Response = ArmResponse<PipelineResource> | NotModifiedResponse,
    Error = CloudError
  >;

  /**
   * Creates or updates a pipeline.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-model-request-body" "Back compat: Existing createOrUpdate retains its request-body shape; preserve wire compatibility."
  @tag("pipelines")
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    PipelineResource,
    Parameters = {
      /**
       * ETag of the pipeline entity.  Should only be specified for update, for which it should match existing entity or can be * for unconditional update.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header
      `If-Match`?: string;
    },
    Response = ArmResourceUpdatedResponse<PipelineResource>,
    Error = CloudError
  >;

  /**
   * Deletes a pipeline.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("pipelines")
  delete is ArmResourceDeleteSync<PipelineResource, Error = CloudError>;

  /**
   * Lists pipelines.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("pipelines")
  listByFactory is ArmResourceListByParent<
    PipelineResource,
    Response = ArmResponse<PipelineListResponse>,
    Error = CloudError
  >;

  /**
   * Creates a run of a pipeline.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-model-request-body" "Back compat: Existing createRun retains its request-body shape; preserve wire compatibility."
  @tag("pipelines")
  createRun is ArmResourceActionSync<
    PipelineResource,
    Record<unknown>,
    ArmResponse<CreateRunResponse>,
    Parameters = {
      /**
       * The pipeline run identifier. If run ID is specified the parameters of the specified run will be used to create a new run.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing createRun POST contract uses referencePipelineRunId in the query; preserve wire compatibility."
      @query("referencePipelineRunId")
      referencePipelineRunId?: string;

      /**
       * Recovery mode flag. If recovery mode is set to true, the specified referenced pipeline run and the new run will be grouped under the same groupId.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing createRun POST contract uses isRecovery in the query; preserve wire compatibility."
      @query("isRecovery")
      isRecovery?: boolean;

      /**
       * In recovery mode, the rerun will start from this activity. If not specified, all activities will run.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing createRun POST contract uses startActivityName in the query; preserve wire compatibility."
      @query("startActivityName")
      startActivityName?: string;

      /**
       * In recovery mode, if set to true, the rerun will start from failed activities. The property will be used only if startActivityName is not specified.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing createRun POST contract uses startFromFailure in the query; preserve wire compatibility."
      @query("startFromFailure")
      startFromFailure?: boolean;
    },
    Error = CloudError,
    OptionalRequestBody = true
  >;
}

@@maxLength(PipelineResource.name, 260);
@@minLength(PipelineResource.name, 1);
@@doc(PipelineResource.name, "The pipeline name.");
@@doc(PipelineResource.properties, "Properties of the pipeline.");
@@doc(
  PipelineResources.createOrUpdate::parameters.resource,
  "Pipeline resource definition."
);
@@doc(
  PipelineResources.createRun::parameters.body,
  "Parameters of the pipeline run. These parameters will be used only if the runId is not specified."
);
