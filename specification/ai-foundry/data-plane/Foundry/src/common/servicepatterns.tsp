import "@typespec/http";

import "@azure-tools/typespec-azure-core";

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

  alias FoundryDataPlaneApiVersionParameter = {
    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    @doc("The API version to use for this operation.")
    @query("api-version")
    apiVersion: string;
  };

  alias FoundryDataPlaneAzureTraits = Azure.Core.Traits.SupportsClientRequestId &
    Azure.Core.Traits.NoRepeatableRequests &
    Azure.Core.Traits.NoConditionalRequests &
    FoundryDataPlaneApiVersionParameter;

  alias FoundryAzureOperations<ExtraTraits> = Azure.Core.ResourceOperations<
    ExtraTraits & FoundryDataPlaneAzureTraits,
    AzureRangeErrorResponse
  >;

  alias FoundryStandardResourceOperations = Azure.Core.ResourceOperations<
    Azure.Core.Traits.NoConditionalRequests &
      Azure.Core.Traits.NoRepeatableRequests &
      Azure.Core.Traits.NoClientRequestId,
    AzureRangeErrorResponse
  >;

  op FoundryOperation<
    Params extends Reflection.Model,
    Response,
    Traits extends Reflection.Model = {}
  > is Azure.Core.Foundations.Operation<
    Params,
    Response,
    Traits,
    AzureRangeErrorResponse
  >;

  #suppress "@azure-tools/typespec-azure-core/no-response-body" ""
  op FoundryResourceOperation<
    Resource extends Reflection.Model,
    Params extends Reflection.Model,
    Response,
    Traits extends Reflection.Model = {}
  > is Azure.Core.Foundations.ResourceOperation<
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
  > is Azure.Core.Foundations.ResourceList<
    Resource,
    Params,
    Response,
    Traits,
    AzureRangeErrorResponse
  >;

  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" ""
  #suppress "@azure-tools/typespec-azure-core/no-response-body" ""
  op FoundryDataPlaneOperation<
    Params extends Reflection.Model,
    Response,
    ErrorResponse = ApiErrorResponse
  >(...Params, ...FoundryDataPlaneApiVersionParameter):
    | Response
    | AzureRangeErrorResponse<ErrorResponse>;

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
  > = {
    /**
     * A feature flag opt-in required when using preview operations or modifying persisted preview resources.
     */
    @header("Foundry-Features")
    foundry_features: RequiredPreviewOptInHeader;
  };

  alias WithConditionalFoundryPreviewHeader<
    OptionalPreviewOptInHeader extends
      | FoundryFeaturesOptInKeys
      | AgentDefinitionOptInKeys
  > = {
    /**
     * A feature flag opt-in required when using preview operations or modifying persisted preview resources.
     */
    @header("Foundry-Features")
    foundry_features?: OptionalPreviewOptInHeader;
  };

  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" ""
  #suppress "@azure-tools/typespec-azure-core/no-response-body" ""
  op FoundryDataPlanePreviewOperation<
    AreaPreviewLabel extends
      | FoundryFeaturesOptInKeys
      | AgentDefinitionOptInKeys,
    Params extends Reflection.Model,
    Response,
    ErrorResponse = ApiErrorResponse
  > is FoundryDataPlaneOperation<
    {
      ...WithConditionalFoundryPreviewHeader<AreaPreviewLabel>;
      ...Params;
    },
    Response,
    ErrorResponse
  >;

  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" ""
  #suppress "@azure-tools/typespec-azure-core/no-response-body" ""
  op FoundryDataPlaneRequiredPreviewOperation<
    AreaPreviewLabel extends
      | FoundryFeaturesOptInKeys
      | AgentDefinitionOptInKeys,
    Params extends Reflection.Model,
    Response,
    ErrorResponse = ApiErrorResponse
  > is FoundryDataPlaneOperation<
    {
      ...WithRequiredFoundryPreviewHeader<AreaPreviewLabel>;
      ...Params;
    },
    Response,
    ErrorResponse
  >;

  // ============================================================================
  // Pagination
  // ============================================================================

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  @doc("The response data for a requested list of items.")
  model AgentsPagedResult<T> {
    /** The requested list of items. */
    @pageItems
    data: T[];

    /** The first ID represented in this list. */
    first_id?: string;

    /** The last ID represented in this list. */
    @continuationToken
    last_id?: string;

    /** A value indicating whether there are additional values available not captured in this list. */
    has_more: boolean;
  }

  @doc("A page of items with a URL cursor to the next page.")
  model PagedResultWithNextLink<T> {
    /** The requested list of items. */
    @pageItems
    data: T[];

    /** The URL to fetch the next page of results, or absent if there are no additional pages. */
    @nextLink
    next_link?: url;
  }

  alias PageLimitQueryParameter = {
    /**
     * A limit on the number of objects to be returned. Limit can range between 1 and 100, and the
     * default is 20.
     */
    #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
    @query limit?: int32 = 20;
  };

  #suppress "@azure-tools/typespec-azure-core/no-closed-literal-union" "PageOrder is the two directions of ordering by created_at (ascending or descending); this value set is inherently immutable."
  union PageOrder {
    /** Return items in ascending creation-time order. */
    "asc",

    /** Return items in descending creation-time order. */
    "desc",
  }

  alias PageOrderQueryParameter = {
    /**
     * Sort order by the `created_at` timestamp of the objects. `asc` for ascending order and`desc`
     * for descending order.
     */
    @query order?: PageOrder;
  };

  alias PageAfterQueryParameter = {
    /**
     * A cursor for use in pagination. `after` is an object ID that defines your place in the list.
     * For instance, if you make a list request and receive 100 objects, ending with obj_foo, your
     * subsequent call can include after=obj_foo in order to fetch the next page of the list.
     */
    @query @continuationToken after?: string;
  };

  alias PageBeforeQueryParameter = {
    /**
     * A cursor for use in pagination. `before` is an object ID that defines your place in the list.
     * For instance, if you make a list request and receive 100 objects, ending with obj_foo, your
     * subsequent call can include before=obj_foo in order to fetch the previous page of the list.
     */
    @query before?: string;
  };

  alias CommonPageQueryParameters = {
    ...PageLimitQueryParameter;
    ...PageOrderQueryParameter;
    ...PageAfterQueryParameter;
    ...PageBeforeQueryParameter;
  };

  // ============================================================================
  // Versioned Resource Operations
  // ============================================================================

  @doc("Defines the request parameters for the createOrUpdateVersion operations.")
  model InputParameters<
    TEntityType extends Reflection.Model,
    TBodyName extends valueof string = "body"
  > {
    @doc("The {name} to create or update.", TEntityType)
    @bodyRoot
    @clientName(TBodyName)
    body: TEntityType;

    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    @doc("Content type for patch")
    @header("Content-Type")
    contentType: "application/merge-patch+json";

    @doc(
      "The specific version id of the {name} to create or update.",
      TEntityType
    )
    @Rest.segment("versions")
    @path
    version: string;
  }

  @Rest.autoRoute
  interface VersionedOperations<
    TEntityType extends Reflection.Model,
    TInputParameters extends Reflection.Model,
    TListLatestParameters extends Reflection.Model = {},
    TListVersionsParameters extends Reflection.Model = {}
  > {
    #suppress "@azure-tools/typespec-foundry-core/standard-pagination" "Back compat: Existing list operation; changing its paging parameters or response would break clients."
    #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
    #suppress "@azure-tools/typespec-azure-core/verb-conflict" "We are using the resource action as a building block."
    #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing listDatasetVersions and listModelVersions SDK method names."
    @summary("List versions")
    @doc("List all versions of the given {name}", TEntityType)
    @Rest.action("versions")
    @Rest.actionSeparator("/")
    @get
    @list
    listVersions is FoundryStandardResourceOperations.ResourceAction<
      TEntityType,
      TListVersionsParameters,
      Azure.Core.Page<TEntityType>
    >;

    #suppress "@azure-tools/typespec-foundry-core/standard-pagination" "Back compat: Existing list operation; changing its paging parameters or response would break clients."
    #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
    #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Suppress `Operation should be defined using a signature from the Azure.Core namespace.`"
    #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing listLatestDatasetVersions and listLatestModelVersions SDK method names."
    @summary("List latest versions")
    @doc("List the latest version of each {name}", TEntityType)
    @Rest.listsResource(TEntityType)
    listLatest is FoundryResourceList<
      TEntityType,
      TListLatestParameters,
      Azure.Core.Page<TEntityType>
    >;

    #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
    #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Suppress `Operation should be defined using a signature from the Azure.Core namespace.`"
    #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing getDatasetVersion SDK method name."
    @summary("Get a version")
    @doc(
      "Get the specific version of the {name}. The service returns 404 Not Found error if the {name} does not exist.",
      TEntityType
    )
    getVersion is FoundryResourceOperation<
      TEntityType,
      {
        @doc("The specific version id of the {name} to retrieve.", TEntityType)
        @Rest.segment("versions")
        @path
        version: string;
      },
      Azure.Core.Foundations.ResourceOkResponse<TEntityType>
    >;

    #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
    #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Suppress `Operation should be defined using a signature from the Azure.Core namespace.`"
    #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing deleteDatasetVersion SDK method name."
    @summary("Delete a version")
    @doc(
      "Delete the specific version of the {name}. The service returns 204 No Content if the {name} was deleted successfully or if the {name} does not exist.",
      TEntityType
    )
    @delete
    deleteVersion is FoundryResourceOperation<
      TEntityType,
      {
        @doc("The version of the {name} to delete.", TEntityType)
        @Rest.segment("versions")
        @path
        version: string;
      },
      NoContentResponse
    >;

    #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
    #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Suppress `Operation should be defined using a signature from the Azure.Core namespace.`"
    #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing createOrUpdateDatasetVersion SDK method name."
    @summary("Create or update a version")
    @doc(
      "Create a new or update an existing {name} with the given version id",
      TEntityType
    )
    @patch
    createOrUpdateVersion is FoundryResourceOperation<
      TEntityType,
      TInputParameters,
      Azure.Core.Foundations.ResourceCreatedOrOkResponse<TEntityType>
    >;
  }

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
  > {
    /** Server-assigned unique identifier. */
    @visibility(Lifecycle.Read)
    id: string;

    /** Caller-supplied inputs. */
    inputs?: TInputs;

    /** Result produced on success. */
    @visibility(Lifecycle.Read)
    result?: TResult;

    /** Current lifecycle status. */
    @visibility(Lifecycle.Read)
    @lroStatus
    status: TStatus;

    /** Error details — populated only on failure. */
    @visibility(Lifecycle.Read)
    error?: ApiError;
  }

  /** Response envelope for job creation: 201 + Operation-Location + Location headers. */
  alias JobCreatedResponse<TJob extends TypeSpec.Reflection.Model> = Response<201> &
    TJob & {
      /** URL to poll for the job status. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @header("Operation-Location")
      operationLocation: string;

      /** URL of the created job resource. */
      @header("Location")
      location: string;
    };

  /** Response envelope for job status polling: body + optional Retry-After header. */
  alias JobStatusResponse<TJob extends TypeSpec.Reflection.Model> = TJob & {
    /** Recommended number of seconds to wait before polling again. */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    @header("Retry-After")
    retryAfter?: int32;
  };

  /** Optional Operation-Id header for idempotent job creation retries. */
  alias WithOperationId = {
    /** Client-generated unique ID for idempotent retries. When absent, the server creates the job unconditionally. */
    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    @header("Operation-Id")
    operationId?: string;
  };

  /** Default inputs for job creation; replace the parameter model for nested or domain-specific jobs. */
  alias JobCreateParameters<TJob extends TypeSpec.Reflection.Model> = {
    ...WithOperationId;

    /** The job to create. */
    @body job: TJob;
  };

  // ---- Operation templates ----

  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "LRO polling is handled by the client via Operation-Location"
  @doc("Create a job. Defaults to 201 and Operation-Id; explicit parameter/response models preserve specialized contracts.")
  @post
  op postJob<
    TJob extends TypeSpec.Reflection.Model,
    TParams extends TypeSpec.Reflection.Model = JobCreateParameters<TJob>,
    TResponse = JobCreatedResponse<TJob>
  > is FoundryDataPlaneOperation<TParams, TResponse>;

  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Concrete operations supply their operation-specific @pollingOperation links."
  @doc("Create or replace a named job resource, with an explicit request and response contract.")
  @put
  op putJob<
    TJob extends TypeSpec.Reflection.Model,
    TParams extends TypeSpec.Reflection.Model,
    TResponse
  > is FoundryDataPlaneOperation<TParams, TResponse>;

  /** Get a job by ID with an optional Retry-After header for polling guidance. */
  @get
  op queryJobStatus<
    TJob extends TypeSpec.Reflection.Model,
    TParams extends TypeSpec.Reflection.Model = {
      /** The ID of the job. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @path jobId: string;
    },
    TResponse = JobStatusResponse<TJob>
  > is FoundryDataPlaneOperation<TParams, TResponse>;

  /** List jobs with cursor-based pagination and optional filters. */
  @get @list op listJobs<
    TJob extends TypeSpec.Reflection.Model,
    TFilterParams extends TypeSpec.Reflection.Model = {}
  > is FoundryDataPlaneOperation<
    {
      ...CommonPageQueryParameters;
      ...TFilterParams;
    },
    AgentsPagedResult<TJob>
  >;

  /** Cancel a running job. Returns 200 with the updated job. */
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Concrete operations supply their operation-specific @pollingOperation links."
  @post
  op cancelJob<
    TJob extends TypeSpec.Reflection.Model,
    TParams extends TypeSpec.Reflection.Model = {
      /** The ID of the job to cancel. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @path jobId: string;
    },
    TResponse = OkResponse & TJob
  > is FoundryDataPlaneOperation<TParams, TResponse>;

  /** Delete a job. Returns 204 No Content. */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Job templates are project-standard operations"
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Concrete operations supply their operation-specific @pollingOperation links."
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "An asynchronous DELETE may acknowledge acceptance with a bodyless 202; its polling operation returns the monitor."
  @delete
  op deleteJob<
    TJob extends TypeSpec.Reflection.Model,
    TParams extends TypeSpec.Reflection.Model = {
      /** The ID of the job to delete. */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @path jobId: string;
    },
    TResponse = NoContentResponse
  > is FoundryDataPlaneOperation<TParams, TResponse>;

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
  > is postJob<
    TJob,
    {
      ...TPreviewHeader;
      ...TParams;
    },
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
  > is putJob<
    TJob,
    {
      ...TPreviewHeader;
      ...TParams;
    },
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
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @path jobId: string;
    },
    TResponse = JobStatusResponse<TJob>,
    TPreviewHeader extends TypeSpec.Reflection.Model = WithConditionalFoundryPreviewHeader<AreaPreviewLabel>
  > is queryJobStatus<
    TJob,
    {
      ...TPreviewHeader;
      ...TParams;
    },
    TResponse
  >;

  /** List jobs with cursor-based pagination (preview). Includes optional Foundry-Features header. */
  @get @list op listJobsPreview<
    AreaPreviewLabel extends
      | FoundryFeaturesOptInKeys
      | AgentDefinitionOptInKeys,
    TJob extends TypeSpec.Reflection.Model,
    TFilterParams extends TypeSpec.Reflection.Model = {}
  > is FoundryDataPlanePreviewOperation<
    AreaPreviewLabel,
    {
      ...CommonPageQueryParameters;
      ...TFilterParams;
    },
    AgentsPagedResult<TJob>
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
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @path jobId: string;
    },
    TResponse = OkResponse & TJob,
    TPreviewHeader extends TypeSpec.Reflection.Model = WithConditionalFoundryPreviewHeader<AreaPreviewLabel>
  > is cancelJob<
    TJob,
    {
      ...TPreviewHeader;
      ...TParams;
    },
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
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @path jobId: string;
    },
    TResponse = NoContentResponse,
    TPreviewHeader extends TypeSpec.Reflection.Model = WithConditionalFoundryPreviewHeader<AreaPreviewLabel>
  > is deleteJob<
    {},
    {
      ...TPreviewHeader;
      ...TParams;
    },
    TResponse
  >;

  // ============================================================================
  // Types and traits shared by multiple service patterns
  // ============================================================================

  @encode(DateTimeKnownEncoding.unixTimestamp, int32)
  scalar FoundryTimestamp extends utcDateTime;

  @doc("A duration encoded as an integer number of seconds.")
  @encode(DurationKnownEncoding.seconds, int32)
  scalar FoundryDurationSeconds extends duration;

  @doc("A duration encoded as a floating-point number of seconds.")
  @encode(DurationKnownEncoding.seconds, float64)
  scalar FoundryDurationSecondsFloat extends FoundryDurationSeconds;

  #suppress "@azure-tools/typespec-azure-core/known-encoding" "Foundry wire contracts encode duration values as integer milliseconds."
  @doc("A duration encoded as an integer number of milliseconds.")
  @encode(DurationKnownEncoding.milliseconds, int32)
  scalar FoundryDurationMilliseconds extends duration;
}
