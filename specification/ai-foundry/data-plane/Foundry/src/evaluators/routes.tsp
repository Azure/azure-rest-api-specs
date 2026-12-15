import "../common/models.tsp";
import "../common/servicepatterns.tsp";
import "./models.tsp";
import "./diagnostics.tsp";

namespace Azure.AI.Projects;
using Http;
using OpenAPI;
using Azure.Core;

alias ListEvaluatorVersionsParameters = {
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Auto-suppressed warnings non-applicable rules during import."
  @doc("Filter evaluators by type. Possible values: 'all', 'custom', 'builtin'.")
  @Http.query
  type?: EvaluatorType | "all";

  #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
  @doc("A limit on the number of objects to be returned. Limit can range between 1 and 100, and the default is 20.")
  @Http.query
  limit?: int32 = 20;
};

alias ListEvaluatorDiagnosticsParameters = {
  ...OmitProperties<CommonPageQueryParameters, "order" | "limit">;

  #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
  @doc("The maximum number of lineage entries to return, between 1 and 100. The default is 20.")
  @minValue(1)
  @maxValue(100)
  @query
  limit?: int32 = 20;

  #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
  @doc("Sort completed diagnostics by `occurred_at`, then diagnostic identifier. The default is `desc`.")
  @query
  order?: PageOrder = "desc";

  @doc("Inclusive lower bound for the diagnostic occurrence time, expressed as Unix seconds.")
  @query
  start_time?: FoundryTimestamp;

  @doc("Inclusive upper bound for the diagnostic occurrence time, expressed as Unix seconds. Includes all entries occurring within that second.")
  @query
  end_time?: FoundryTimestamp;

  @doc("Filter lineage diagnostics by the exact published evaluator version.")
  @query
  evaluator_version?: EvaluatorVersionNumber;

  #suppress "@azure-tools/typespec-foundry-core/document-string-length" "Documentation predates this rule; state the length limits when this property is next revised."
  @doc("Filter completed diagnostics for one public rubric dimension identifier.")
  @minLength(1)
  @maxLength(128)
  @query
  dimension_id?: string;

  @doc("Filter by one or more completed diagnostic types by repeating the query parameter.")
  @minItems(1)
  @query(#{ explode: true })
  type?: EvaluatorDiagnosticType[];
};

@tag("Evaluators")
interface Evaluators {
  /**
   * Returns immutable publication lineage for the specified evaluator.
   *
   * Time, evaluator-version, dimension, and type filters are intersected.
   * Returns recorded changes from completed evaluator version writes.
   * Historical backfill and diagnostic calculation jobs are not included.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Evaluators.listEvaluatorDiagnostics; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Evaluator diagnostics are immutable completed resources with custom evaluator-scoped filtering."
  @summary("List evaluator diagnostics")
  @route("/evaluators/{name}/diagnostics")
  @get
  @list
  @extension("x-ms-foundry-meta", EvaluatorDiagnosticsRequiredPreviews)
  listDiagnostics is FoundryDataPlaneRequiredPreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      @doc("The evaluator name.")
      @path
      name: string;

      ...ListEvaluatorDiagnosticsParameters;
    },
    CompletedEvaluatorDiagnosticsPage
  >;

  // GET /evaluators/{name}/versions
  /** Returns the available versions for the specified evaluator. */
  #suppress "@azure-tools/typespec-foundry-core/standard-pagination" "Back compat: Existing list operation; changing its paging parameters or response would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Evaluators.listEvaluatorVersions; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/verb-conflict" "Resource action used as a building block."
  @summary("List evaluator versions")
  @Rest.action("versions")
  @Rest.actionSeparator("/")
  @Http.get
  @list
  listVersions is FoundryStandardResourceOperations.ResourceAction<
    EvaluatorVersion,
    ListEvaluatorVersionsParameters,
    Azure.Core.Page<EvaluatorVersion>
  >;

  // GET /evaluators
  /** Lists the latest version of each evaluator. */
  #suppress "@azure-tools/typespec-foundry-core/standard-pagination" "Back compat: Existing list operation; changing its paging parameters or response would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Evaluators.listLatestEvaluatorVersions; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations"
  @summary("List latest evaluator versions")
  @Rest.listsResource(EvaluatorVersion)
  listLatestVersions is FoundryResourceList<
    EvaluatorVersion,
    ListEvaluatorVersionsParameters,
    Azure.Core.Page<EvaluatorVersion>
  >;

  // GET /evaluators/{name}/versions/{version}
  /** Retrieves the specified evaluator version, returning 404 if it does not exist. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Evaluators.getEvaluatorVersion; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations"
  @summary("Get an evaluator version")
  getVersion is FoundryResourceOperation<
    EvaluatorVersion,
    {
      @doc(
        "The specific version id of the {name} to retrieve.",
        EvaluatorVersion
      )
      @Rest.segment("versions")
      @Http.path
      version: string;
    },
    Azure.Core.Foundations.ResourceOkResponse<EvaluatorVersion>
  >;

  // DELETE /evaluators/{name}/versions/{version}
  /** Removes the specified evaluator version. Returns 204 whether the version existed or not. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Evaluators.deleteEvaluatorVersion; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations"
  @summary("Delete an evaluator version")
  @Http.delete
  deleteVersion is FoundryResourceOperation<
    EvaluatorVersion,
    {
      @doc("The version of the {name} to delete.", EvaluatorVersion)
      @Rest.segment("versions")
      @Http.path
      version: string;
    },
    Http.NoContentResponse
  >;

  // POST /evaluators/{evaluatorName}/versions
  /** Creates a new evaluator version with an auto-incremented version identifier. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Evaluators.createEvaluatorVersion; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations"
  @summary("Create an evaluator version")
  @Rest.segment("versions")
  @Http.post
  createVersion is FoundryResourceOperation<
    EvaluatorVersion,
    {
      @Http.bodyRoot
      evaluator_version: EvaluatorVersion;
    },
    Azure.Core.Foundations.ResourceCreatedResponse<EvaluatorVersion>
  >;

  // PATCH /evaluators/{evaluatorName}/versions/{version}
  /** Updates the specified evaluator version in place. */
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Evaluators.updateEvaluatorVersion; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/no-response-body"
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations"
  @summary("Update an evaluator version")
  @Http.patch(#{ implicitOptionality: true })
  updateVersion is FoundryResourceOperation<
    EvaluatorVersion,
    {
      @doc("The version of the {name} to update.", EvaluatorVersion)
      @Rest.segment("versions")
      @Http.path
      version: string;

      @doc("Evaluator resource")
      @Http.bodyRoot
      evaluator_version: EvaluatorVersion;
    },
    Azure.Core.Foundations.ResourceOkResponse<EvaluatorVersion>
  >;

  /** Initiates a new pending upload or retrieves an existing one for the specified evaluator version. */
  #suppress "@azure-tools/typespec-foundry-core/action-separator" "Back compat: Existing route uses a path segment for this action; changing it would break clients."
  #suppress "@azure-tools/typespec-foundry-core/route-casing" "Back compat: Existing route; changing the path would break clients."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations"
  @summary("Start a pending upload")
  @post
  @route("/evaluators/{name}/versions/{version}/startPendingUpload")
  startPendingUpload is FoundryDataPlaneOperation<
    {
      /** The name path parameter. */
      @path
      name: string;

      @doc("The specific version id of the EvaluatorVersion to operate on.")
      @Rest.segment("versions")
      @Http.path
      version: string;

      @doc("The pending upload request parameters")
      @Http.bodyRoot
      pending_upload_request: PendingUploadRequest;
    },
    PendingUploadResponse
  >;

  /** Retrieves SAS credentials for accessing the storage account associated with the specified evaluator version. */
  #suppress "@azure-tools/typespec-azure-core/operation-missing-api-version"
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations"
  @summary("Get evaluator credentials")
  @post
  @route("/evaluators/{name}/versions/{version}/credentials")
  getCredentials is FoundryDataPlaneOperation<
    {
      /** The name path parameter. */
      @path
      name: string;

      @doc("The credential request parameters")
      @Http.bodyRoot
      credential_request: EvaluatorCredentialRequest;

      @doc("The specific version id of the EvaluatorVersion to operate on.")
      @Rest.segment("versions")
      @Http.path
      version: string;
    },
    AssetCredentialResponse
  >;
}

// ============================================================================
// Evaluator Generation Jobs (LRO — follows DataGenerationJobs pattern)
// ============================================================================

#suppress "@azure-tools/typespec-azure-core/operation-missing-api-version" "OpenAI-based operations are not conventionally versioned"
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "OpenAI-based operations are definitionally non-standard"
@tag("EvaluatorGenerationJobs")
interface EvaluatorGenerationJobs {
  /**
   * Creates an evaluator generation job. The service generates rubric-based evaluator
   * definitions from the provided source materials asynchronously.
   */
  #suppress "@azure-tools/typespec-foundry-core/use-job-templates" "Back compat: Existing job operation; adopting the job templates would change its contract."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Evaluators.createEvaluatorGenerationJob; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "LRO polling is handled by the client via Operation-Location"
  @summary("Create an evaluator generation job")
  @route("evaluator_generation_jobs")
  @pollingOperation(EvaluatorGenerationJobs.get)
  @post
  create is FoundryDataPlaneOperation<
    {
      ...WithOperationId;

      /** The evaluator generation job inputs to create. */
      @body job: EvaluatorGenerationInputs;
    },
    JobCreatedResponse<EvaluatorGenerationJob>
  >;

  /**
   * Gets the details of an evaluator generation job by its ID.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Evaluators.getEvaluatorGenerationJob; renaming it would change the client API."
  @summary("Get an evaluator generation job")
  @route("evaluator_generation_jobs/{jobId}")
  get is queryJobStatus<EvaluatorGenerationJob>;

  /**
   * Returns a list of evaluator generation jobs. The List API has up to a few
   * seconds of propagation delay, so a recently created job may not appear
   * immediately; use the Get evaluator generation job API with the job ID to
   * retrieve a specific job without delay.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Evaluators.listEvaluatorGenerationJobs; renaming it would change the client API."
  @summary("List evaluator generation jobs")
  @route("evaluator_generation_jobs")
  list is listJobs<EvaluatorGenerationJob>;

  /**
   * Cancels an evaluator generation job by its ID.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Evaluators.cancelEvaluatorGenerationJob; renaming it would change the client API."
  @summary("Cancel an evaluator generation job")
  @route("evaluator_generation_jobs/{jobId}:cancel")
  cancel is cancelJob<EvaluatorGenerationJob>;

  /**
   * Deletes an evaluator generation job by its ID. Deletes the job record only;
   * the generated evaluator (if any) is preserved.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Evaluators.deleteEvaluatorGenerationJob; renaming it would change the client API."
  @summary("Delete an evaluator generation job")
  @route("evaluator_generation_jobs/{jobId}")
  delete is deleteJob<EvaluatorGenerationJob>;
}
