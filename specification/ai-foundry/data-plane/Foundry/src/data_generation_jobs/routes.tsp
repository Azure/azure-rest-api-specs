import "./models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Azure.Core;

namespace Azure.AI.Projects;

alias DataGenerationJobsOptionalPreviewHeader = WithConditionalFoundryPreviewHeader<FoundryFeaturesOptInKeys.data_generation_jobs_v1_preview>;

#suppress "@azure-tools/typespec-azure-core/operation-missing-api-version" "OpenAI-based operations are not conventionally versioned"
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "OpenAI-based operations are definitionally non-standard"
@tag("DataGenerationJobs")
interface DataGenerationJobs {
  /**
   * Retrieves the specified data generation job and its current status.
   * Returns effective generation settings and preserves `type: conversations` for
   * conversation jobs. Reading an existing job does not require preview opt-in.
   */
  #suppress "@azure-tools/typespec-foundry-core/use-job-templates" "Back compat: Existing job operation; adopting the job templates would change its contract."
  @summary("Get a data generation job")
  @route("data_generation_jobs/{jobId}")
  @get
  get is FoundryDataPlaneOperation<
    {
      ...DataGenerationJobsOptionalPreviewHeader;

      /** The ID of the job. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @path jobId: string;
    },
    JobStatusResponse<DataGenerationJob>
  >;

  /**
   * Returns a list of data generation jobs.
   * Each trace job includes its effective settings. Conversation jobs preserve
   * `type: conversations`. Listing existing jobs does not require preview opt-in.
   */
  #suppress "@azure-tools/typespec-foundry-core/use-job-templates" "Back compat: Existing job operation; adopting the job templates would change its contract."
  @summary("List data generation jobs")
  @route("data_generation_jobs")
  @get
  @list
  list is FoundryDataPlaneOperation<
    {
      ...DataGenerationJobsOptionalPreviewHeader;
      ...CommonPageQueryParameters;
    },
    AgentsPagedResult<DataGenerationJob>
  >;

  /**
   * Submits a new data generation job for asynchronous execution.
   * Requests with `type` set to `conversations`, or `traces` with
   * `generate_test_case_rubric` set to true, require
   * `Foundry-Features: DataGenerationJobs=V1Preview`; the service rejects
   * these requests without this opt-in. Ordinary turn-level trace requests
   * without rubric generation do not require the header.
   * Conversation samples require `scenario` to be `evaluation`.
   * Jobs with `type: conversations` reconstruct existing traced conversations,
   * use sources of type `traces`, and do not support `sample_level`.
   * The `generate_test_case_rubric` flag is supported for both trace and
   * conversation jobs and requires a nonempty `model_options.model` when true.
   * The conversation-only `generate_test_case_description` flag also requires
   * a nonempty `model_options.model` when true. For conversation jobs, model
   * options must be omitted when neither flag is enabled.
   * Create, get, and list responses preserve `type: conversations`.
   * The response includes the effective generation settings.
   */
  #suppress "@azure-tools/typespec-foundry-core/use-job-templates" "Back compat: Existing job operation; adopting the job templates would change its contract."
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "LRO polling is handled by the client via Operation-Location"
  @summary("Create a data generation job")
  @route("data_generation_jobs")
  @pollingOperation(DataGenerationJobs.get)
  @post
  create is FoundryDataPlaneOperation<
    {
      ...DataGenerationJobsOptionalPreviewHeader;
      ...WithOperationId;

      /** The data generation job inputs to create. */
      @body job: DataGenerationJobInputs;
    },
    JobCreatedResponse<DataGenerationJob>
  >;

  /**
   * Cancels the specified data generation job if it is still in progress.
   */
  #suppress "@azure-tools/typespec-foundry-core/use-job-templates" "Back compat: Existing job operation; adopting the job templates would change its contract."
  @summary("Cancel a data generation job")
  @route("data_generation_jobs/{jobId}:cancel")
  @post
  cancel is FoundryDataPlaneOperation<
    {
      ...DataGenerationJobsOptionalPreviewHeader;

      /** The ID of the job to cancel. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @path jobId: string;
    },
    OkResponse & DataGenerationJob
  >;

  /**
   * Removes the specified data generation job and its associated output.
   */
  #suppress "@azure-tools/typespec-foundry-core/use-job-templates" "Back compat: Existing job operation; adopting the job templates would change its contract."
  @summary("Delete a data generation job")
  @route("data_generation_jobs/{jobId}")
  @delete
  delete is FoundryDataPlaneOperation<
    {
      ...DataGenerationJobsOptionalPreviewHeader;

      /** The ID of the job to delete. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @path jobId: string;
    },
    NoContentResponse
  >;
}
