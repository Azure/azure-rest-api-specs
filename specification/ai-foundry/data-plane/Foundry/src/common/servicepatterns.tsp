import "@typespec/http";

import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-foundry-core";

using Azure.ClientGenerator.Core;
using TypeSpec.Http;
using TypeSpec.Versioning;
using Azure.Core;

namespace Azure.AI.ProjectsInternal {
  using Azure.AI.Projects;

  #suppress "@azure-tools/typespec-azure-core/no-closed-literal-union" "API review requires this input-only opt-in contract to accept only the declared feature keys; arbitrary string opt-ins are not supported."
  union FoundryFeaturesOptInKeys {
    evaluations_v1_preview: "Evaluations=V1Preview",
    schedules_v1_preview: "Schedules=V1Preview",
    red_teams_v1_preview: "RedTeams=V1Preview",
    insights_v1_preview: "Insights=V1Preview",
    memory_stores_v1_preview: "MemoryStores=V1Preview",
    routines_v2_preview: "Routines=V2Preview",
    data_generation_jobs_v1_preview: "DataGenerationJobs=V1Preview",
    models_v1_preview: "Models=V1Preview",
    model_router_controls_v1_preview: "ModelRouterControls=V1Preview",

    @removed(Versions.v1)
    rank_v1_preview: "Rank=V1Preview",

    finetuning_sessions_v1_preview: "FineTuningSessions=V1Preview",

    /** Session compute primitives preview (compute, exec, logs, ports and egress policy on hosted agent sessions). */
    @removed(Versions.v1)
    session_compute_v1_preview: "SessionCompute=V1Preview",

    /** Connection authorizations preview: get, grant, and revoke a user's authorization of a connection for an agent. */
    connection_authorizations_v1_preview: "ConnectionAuthorizations=V1Preview",
  }
}

namespace Azure.AI.Projects {
  // ============================================================================
  // Foundry Data Plane Operation Infrastructure
  // ============================================================================

  alias FoundryDataPlaneApiVersionParameter = Microsoft.Foundry.Core.FoundryDataPlaneApiVersionParameter;

  alias FoundryDataPlaneAzureTraits = Microsoft.Foundry.Core.FoundryDataPlaneAzureTraits;

  alias FoundryAzureOperations<ExtraTraits> = Microsoft.Foundry.Core.FoundryAzureOperations<
    ExtraTraits,
    AzureRangeErrorResponse
  >;

  alias FoundryStandardResourceOperations = Microsoft.Foundry.Core.FoundryStandardResourceOperations<AzureRangeErrorResponse>;

  op FoundryOperation<
    Params extends Reflection.Model,
    Response,
    Traits extends Reflection.Model = {}
  > is Microsoft.Foundry.Core.Foundations.AzureOperation<
    Params,
    Response,
    Traits,
    AzureRangeErrorResponse
  >;

  #suppress "@azure-tools/typespec-azure-core/no-response-body" "The concrete resource operation supplies its response shape, which may be bodyless."
  op FoundryResourceOperation<
    Resource extends Reflection.Model,
    Params extends Reflection.Model,
    Response,
    Traits extends Reflection.Model = {}
  > is Microsoft.Foundry.Core.Foundations.ResourceOperation<
    Resource,
    Params,
    Response,
    Traits,
    AzureRangeErrorResponse
  >;

  op FoundryResourceList<
    Resource extends Reflection.Model,
    Params extends Reflection.Model,
    Response extends Reflection.Model,
    Traits extends Reflection.Model = {}
  > is Microsoft.Foundry.Core.Foundations.ResourceList<
    Resource,
    Params,
    Response,
    Traits,
    AzureRangeErrorResponse
  >;

  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Polling metadata is supplied by the concrete service operation."
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "The response is supplied by the concrete service operation."
  op FoundryDataPlaneOperation<
    Params extends Reflection.Model,
    Response,
    ErrorResponse = ApiErrorResponse
  > is Microsoft.Foundry.Core.Foundations.Operation<
    Params,
    Response,
    AzureRangeErrorResponse<ErrorResponse>
  >;

  // ---- Feature opt-in keys & preview headers ----

  /** Feature opt-in keys for agent definition operations supporting conditional preview features. */
  #suppress "@azure-tools/typespec-azure-core/no-closed-literal-union" "API review requires this input-only opt-in contract to accept only the declared feature keys; arbitrary string opt-ins are not supported."
  union AgentDefinitionOptInKeys {
    a2a_agents_v1_preview: "A2AAgents=V1Preview",
    workflow_agents_v1_preview: "WorkflowAgents=V1Preview",
    external_agents_v1_preview: "ExternalAgents=V1Preview",
    draft_agents_v1_preview: "DraftAgents=V1Preview",
    voice_agents_v1_preview: "VoiceAgents=V1Preview",
    digital_worker_v1_preview: "DigitalWorker=V1Preview",
    github_copilot_v1_preview: "GitHubCopilot=V1Preview",
    skills_v1_preview: "Skills=V1Preview",

    @removed(Versions.v1)
    hosted_agents_v1_preview: "HostedAgents=V1Preview",

    @removed(Versions.v1)
    container_agents_v1_preview: "ContainerAgents=V1Preview",

    /** Egress credential rules for hosted agents. */
    egress_credential_rules_v1_preview: "EgressCredentialRules=V1Preview",

    /** The Microsoft Copilot V1 preview feature opt-in. */
    microsoft_copilot_v1_preview: "MicrosoftCopilot=V1Preview",
  }

  alias FoundryFeaturesOptInKeys = Azure.AI.ProjectsInternal.FoundryFeaturesOptInKeys;

  alias WithRequiredFoundryPreviewHeader<
    RequiredPreviewOptInHeader extends
      | FoundryFeaturesOptInKeys
      | AgentDefinitionOptInKeys
  > = Microsoft.Foundry.Core.WithRequiredFoundryPreviewHeader<RequiredPreviewOptInHeader>;

  alias WithConditionalFoundryPreviewHeader<
    OptionalPreviewOptInHeader extends
      | FoundryFeaturesOptInKeys
      | AgentDefinitionOptInKeys
  > = Microsoft.Foundry.Core.WithConditionalFoundryPreviewHeader<OptionalPreviewOptInHeader>;

  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Polling metadata is supplied by the concrete service operation."
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "The response is supplied by the concrete service operation."
  op FoundryDataPlanePreviewOperation<
    AreaPreviewLabel extends
      | FoundryFeaturesOptInKeys
      | AgentDefinitionOptInKeys,
    Params extends Reflection.Model,
    Response,
    ErrorResponse = ApiErrorResponse
  > is Microsoft.Foundry.Core.Foundations.PreviewOperation<
    WithConditionalFoundryPreviewHeader<AreaPreviewLabel>,
    Params,
    Response,
    AzureRangeErrorResponse<ErrorResponse>
  >;

  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Polling metadata is supplied by the concrete service operation."
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "The response is supplied by the concrete service operation."
  op FoundryDataPlaneRequiredPreviewOperation<
    AreaPreviewLabel extends
      | FoundryFeaturesOptInKeys
      | AgentDefinitionOptInKeys,
    Params extends Reflection.Model,
    Response,
    ErrorResponse = ApiErrorResponse
  > is Microsoft.Foundry.Core.Foundations.PreviewOperation<
    WithRequiredFoundryPreviewHeader<AreaPreviewLabel>,
    Params,
    Response,
    AzureRangeErrorResponse<ErrorResponse>
  >;

  // ============================================================================
  // Pagination
  // ============================================================================

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  @doc("The response data for a requested list of items.")
  model AgentsPagedResult<T> is Microsoft.Foundry.Core.AgentsPagedResult<T>;

  @doc("A page of items with a URL cursor to the next page.")
  model PagedResultWithNextLink<T>
    is Microsoft.Foundry.Core.PagedResultWithNextLink<T>;

  alias PageLimitQueryParameter = Microsoft.Foundry.Core.PageLimitQueryParameter;

  // Keep service-owned union identities for existing schema names and SDK customizations.
  #suppress "@azure-tools/typespec-azure-core/no-closed-literal-union" "PageOrder represents the two sort directions (ascending or descending); this value set is inherently immutable."
  union PageOrder {
    /** Return items in ascending order according to the operation's ordering criteria. */
    "asc",

    /** Return items in descending order according to the operation's ordering criteria. */
    "desc",
  }

  alias PageOrderQueryParameter = Microsoft.Foundry.Core.PageOrderQueryParameter<PageOrder>;

  alias PageAfterQueryParameter = Microsoft.Foundry.Core.PageAfterQueryParameter;

  alias PageBeforeQueryParameter = Microsoft.Foundry.Core.PageBeforeQueryParameter;

  alias CommonPageQueryParameters = Microsoft.Foundry.Core.CommonPageQueryParameters<PageOrder>;

  // ============================================================================
  // Versioned Resource Operations
  // ============================================================================

  @doc("Defines the request parameters for the createOrUpdateVersion operations.")
  model InputParameters<
    TEntityType extends Reflection.Model,
    TBodyName extends valueof string = "body"
  > is Microsoft.Foundry.Core.InputParameters<
    TEntityType,
    {
      @doc("The {name} to create or update.", TEntityType)
      @bodyRoot
      @clientName(TBodyName)
      body: TEntityType;
    }
  >;

  alias VersionedOperations<
    TEntityType extends Reflection.Model,
    TInputParameters extends Reflection.Model,
    TListLatestParameters extends Reflection.Model = {},
    TListVersionsParameters extends Reflection.Model = {}
  > = Microsoft.Foundry.Core.StandardOperations.VersionedOperations<
    TEntityType,
    TInputParameters,
    TListLatestParameters,
    TListVersionsParameters,
    AzureRangeErrorResponse
  >;

  // ============================================================================
  // Long-Running Job Infrastructure
  // ============================================================================

  /** Extensible status values shared by Foundry jobs. */
  union JobStatus {
    string,

    /** Job is waiting to start. */
    queued: "queued",

    /** Job is actively processing. */
    in_progress: "in_progress",

    /** Job completed successfully. */
    @lroSucceeded
    succeeded: "succeeded",

    /** Job failed. */
    @lroFailed
    failed: "failed",

    /** Job was cancelled by the caller. */
    @lroCanceled
    cancelled: "cancelled",

    /** Job was skipped. This is terminal, but does not indicate that the requested work was performed. */
    @lroSucceeded
    skipped: "skipped",
  }

  /**
   * Base shape for every Foundry async job.
   *
   * @template TResult  Data produced on success (use `never` if none).
   * @template TInputs  Caller-supplied configuration (use `never` if none).
   * @template TStatus  Status union (defaults to `JobStatus`).
   */
  model JobLike<
    TResult = never,
    TInputs = never,
    TStatus extends string = JobStatus
  > is Microsoft.Foundry.Core.JobLike<ApiError, TResult, TInputs, TStatus>;

  /** Response envelope for job creation: 201 + Operation-Location + Location headers. */
  alias JobCreatedResponse<TJob extends TypeSpec.Reflection.Model> = Microsoft.Foundry.Core.JobCreatedResponse<TJob>;

  /** Response envelope for job status polling: body + optional Retry-After header. */
  alias JobStatusResponse<TJob extends TypeSpec.Reflection.Model> = Microsoft.Foundry.Core.JobStatusResponse<TJob>;

  /** Optional Operation-Id header for idempotent job creation retries. */
  alias WithOperationId = Microsoft.Foundry.Core.WithOperationId;

  /** Default inputs for job creation; replace the parameter model for nested or domain-specific jobs. */
  alias JobCreateParameters<TJob extends TypeSpec.Reflection.Model> = Microsoft.Foundry.Core.JobCreateParameters<TJob>;

  // ---- Operation templates ----

  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "LRO polling is handled by the client via Operation-Location"
  @doc("Create a job. Defaults to 201 and Operation-Id; explicit parameter/response models preserve specialized contracts.")
  @post
  op postJob<
    TJob extends TypeSpec.Reflection.Model,
    TParams extends TypeSpec.Reflection.Model = JobCreateParameters<TJob>,
    TResponse = JobCreatedResponse<TJob>
  > is Microsoft.Foundry.Core.StandardOperations.PostJob<
    TJob,
    AzureRangeErrorResponse<ApiErrorResponse>,
    TParams,
    TResponse
  >;

  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Concrete operations supply their operation-specific @pollingOperation links."
  @doc("Create or replace a named job resource, with an explicit request and response contract.")
  @put
  op putJob<
    TJob extends TypeSpec.Reflection.Model,
    TParams extends TypeSpec.Reflection.Model,
    TResponse
  > is Microsoft.Foundry.Core.StandardOperations.PutJob<
    TJob,
    AzureRangeErrorResponse<ApiErrorResponse>,
    TParams,
    TResponse
  >;

  /** Get a job by ID with an optional Retry-After header for polling guidance. */
  @get
  op queryJobStatus<
    TJob extends TypeSpec.Reflection.Model,
    TParams extends TypeSpec.Reflection.Model = {
      /** The ID of the job. */
      @path jobId: string;
    },
    TResponse = JobStatusResponse<TJob>
  > is Microsoft.Foundry.Core.StandardOperations.QueryJobStatus<
    TJob,
    AzureRangeErrorResponse<ApiErrorResponse>,
    TParams,
    TResponse
  >;

  /** List jobs with cursor-based pagination and optional filters. */
  @get @list op listJobs<
    TJob extends TypeSpec.Reflection.Model,
    TFilterParams extends TypeSpec.Reflection.Model = {}
  > is Microsoft.Foundry.Core.StandardOperations.ListJobs<
    TJob,
    AzureRangeErrorResponse<ApiErrorResponse>,
    TFilterParams,
    AgentsPagedResult<TJob>,
    CommonPageQueryParameters
  >;

  /** Cancel a running job. Returns 200 with the updated job. */
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Concrete operations supply their operation-specific @pollingOperation links."
  @post
  op cancelJob<
    TJob extends TypeSpec.Reflection.Model,
    TParams extends TypeSpec.Reflection.Model = {
      /** The ID of the job to cancel. */
      @path jobId: string;
    },
    TResponse = OkResponse & TJob
  > is Microsoft.Foundry.Core.StandardOperations.CancelJob<
    TJob,
    AzureRangeErrorResponse<ApiErrorResponse>,
    TParams,
    TResponse
  >;

  /** Delete a job. Returns 204 No Content. */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Job templates are project-standard operations"
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Concrete operations supply their operation-specific @pollingOperation links."
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "An asynchronous DELETE may acknowledge acceptance with a bodyless 202; its polling operation returns the monitor."
  @delete
  op deleteJob<
    TJob extends TypeSpec.Reflection.Model,
    TParams extends TypeSpec.Reflection.Model = {
      /** The ID of the job to delete. */
      @path jobId: string;
    },
    TResponse = NoContentResponse
  > is Microsoft.Foundry.Core.StandardOperations.DeleteJob<
    AzureRangeErrorResponse<ApiErrorResponse>,
    TParams,
    TResponse
  >;

  // ---- Preview operation templates ----

  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "LRO polling is handled by the client via Operation-Location"
  @doc("Create a preview job. Override parameters, response and preview header only for an explicitly reviewed specialized contract.")
  @post
  op postJobPreview<
    AreaPreviewLabel extends
      | FoundryFeaturesOptInKeys
      | AgentDefinitionOptInKeys,
    TJob extends TypeSpec.Reflection.Model,
    TParams extends TypeSpec.Reflection.Model = JobCreateParameters<TJob>,
    TResponse = JobCreatedResponse<TJob>,
    TPreviewHeader extends TypeSpec.Reflection.Model = WithConditionalFoundryPreviewHeader<AreaPreviewLabel>
  > is Microsoft.Foundry.Core.StandardOperations.PostJobPreview<
    TPreviewHeader,
    TJob,
    AzureRangeErrorResponse<ApiErrorResponse>,
    TParams,
    TResponse
  >;

  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Concrete operations supply their operation-specific @pollingOperation links."
  @doc("Create or replace a named preview job resource; supports a required preview header without weakening it.")
  @put
  op putJobPreview<
    AreaPreviewLabel extends
      | FoundryFeaturesOptInKeys
      | AgentDefinitionOptInKeys,
    TJob extends TypeSpec.Reflection.Model,
    TParams extends TypeSpec.Reflection.Model,
    TResponse,
    TPreviewHeader extends TypeSpec.Reflection.Model = WithConditionalFoundryPreviewHeader<AreaPreviewLabel>
  > is Microsoft.Foundry.Core.StandardOperations.PutJobPreview<
    TPreviewHeader,
    TJob,
    AzureRangeErrorResponse<ApiErrorResponse>,
    TParams,
    TResponse
  >;

  /** Get a job by ID (preview). Includes optional Foundry-Features header. */
  @get op queryJobStatusPreview<
    AreaPreviewLabel extends
      | FoundryFeaturesOptInKeys
      | AgentDefinitionOptInKeys,
    TJob extends TypeSpec.Reflection.Model,
    TParams extends TypeSpec.Reflection.Model = {
      /** The ID of the job. */
      @path jobId: string;
    },
    TResponse = JobStatusResponse<TJob>,
    TPreviewHeader extends TypeSpec.Reflection.Model = WithConditionalFoundryPreviewHeader<AreaPreviewLabel>
  > is Microsoft.Foundry.Core.StandardOperations.QueryJobStatusPreview<
    TPreviewHeader,
    TJob,
    AzureRangeErrorResponse<ApiErrorResponse>,
    TParams,
    TResponse
  >;

  /** List jobs with cursor-based pagination (preview). Includes optional Foundry-Features header. */
  @get @list op listJobsPreview<
    AreaPreviewLabel extends
      | FoundryFeaturesOptInKeys
      | AgentDefinitionOptInKeys,
    TJob extends TypeSpec.Reflection.Model,
    TFilterParams extends TypeSpec.Reflection.Model = {}
  > is Microsoft.Foundry.Core.StandardOperations.ListJobsPreview<
    WithConditionalFoundryPreviewHeader<AreaPreviewLabel>,
    TJob,
    AzureRangeErrorResponse<ApiErrorResponse>,
    TFilterParams,
    AgentsPagedResult<TJob>,
    CommonPageQueryParameters
  >;

  /** Cancel a running job (preview). Returns 200 with the updated job. */
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Concrete operations supply their operation-specific @pollingOperation links."
  @post op cancelJobPreview<
    AreaPreviewLabel extends
      | FoundryFeaturesOptInKeys
      | AgentDefinitionOptInKeys,
    TJob extends TypeSpec.Reflection.Model,
    TParams extends TypeSpec.Reflection.Model = {
      /** The ID of the job to cancel. */
      @path jobId: string;
    },
    TResponse = OkResponse & TJob,
    TPreviewHeader extends TypeSpec.Reflection.Model = WithConditionalFoundryPreviewHeader<AreaPreviewLabel>
  > is Microsoft.Foundry.Core.StandardOperations.CancelJobPreview<
    TPreviewHeader,
    TJob,
    AzureRangeErrorResponse<ApiErrorResponse>,
    TParams,
    TResponse
  >;

  /** Delete a job (preview). Returns 204 No Content. */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Job templates are project-standard operations"
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Concrete operations supply their operation-specific @pollingOperation links."
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "An asynchronous DELETE may acknowledge acceptance with a bodyless 202; its polling operation returns the monitor."
  @delete
  op deleteJobPreview<
    AreaPreviewLabel extends
      | FoundryFeaturesOptInKeys
      | AgentDefinitionOptInKeys,
    TParams extends TypeSpec.Reflection.Model = {
      /** The ID of the job to delete. */
      @path jobId: string;
    },
    TResponse = NoContentResponse,
    TPreviewHeader extends TypeSpec.Reflection.Model = WithConditionalFoundryPreviewHeader<AreaPreviewLabel>
  > is Microsoft.Foundry.Core.StandardOperations.DeleteJobPreview<
    TPreviewHeader,
    AzureRangeErrorResponse<ApiErrorResponse>,
    TParams,
    TResponse
  >;

  // ============================================================================
  // Types and traits shared by multiple service patterns
  // ============================================================================

  alias FoundryTimestamp = Microsoft.Foundry.Core.FoundryTimestamp;

  alias FoundryDurationSeconds = Microsoft.Foundry.Core.FoundryDurationSeconds;

  // Retain this schema even though only SDK projections currently reference it.
  @doc("A duration encoded as a floating-point number of seconds.")
  @encode(DurationKnownEncoding.seconds, float64)
  scalar FoundryDurationSecondsFloat
    extends Microsoft.Foundry.Core.FoundryDurationSecondsFloat;

  alias FoundryDurationMilliseconds = Microsoft.Foundry.Core.FoundryDurationMilliseconds;
}
