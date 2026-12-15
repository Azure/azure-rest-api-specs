using TypeSpec.Http;
using Azure.Core;

namespace Microsoft.Foundry.Core;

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
 * @template TError Service-owned error details.
 * @template TResult Data produced on success (use `never` if none).
 * @template TInputs Caller-supplied configuration (use `never` if none).
 * @template TStatus Status union (defaults to `JobStatus`).
 */
model JobLike<
  TError,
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
  error?: TError;
}

/** Response envelope for job creation: 201 + Operation-Location + Location headers. */
alias JobCreatedResponse<TJob extends Reflection.Model> = Response<201> &
  TJob & {
    /** URL to poll for the job status. */
    @header("Operation-Location")
    operationLocation: string;

    /** URL of the created job resource. */
    @header("Location")
    location: string;
  };

/** Response envelope for job status polling: body + optional Retry-After header. */
alias JobStatusResponse<TJob extends Reflection.Model> = TJob & {
  /** Recommended number of seconds to wait before polling again. */
  @header("Retry-After")
  retryAfter?: int32;
};

/** Optional Operation-Id header for idempotent job creation retries. */
alias WithOperationId = {
  /** Client-generated unique ID for idempotent retries. When absent, the server creates the job unconditionally. */
  @header("Operation-Id")
  operationId?: string;
};

/** Default inputs for job creation; replace the parameter model for nested or domain-specific jobs. */
alias JobCreateParameters<TJob extends Reflection.Model> = {
  ...WithOperationId;

  /** The job to create. */
  @body job: TJob;
};

/** Approved Foundry job lifecycle signatures. */
namespace StandardOperations {
  /**
   * Create a new job. Returns 201 Created. Accepts an optional Operation-Id header for idempotent retries.
   * @template TJob The job resource shape.
   * @template TErrorResponse The error response shape.
   * @template TParams The job creation request parameters.
   * @template TResponse The job creation success response.
   */
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "LRO polling is handled by the client via Operation-Location"
  @post
  op PostJob<
    TJob extends Reflection.Model,
    TErrorResponse,
    TParams extends Reflection.Model = {
      ...WithOperationId;

      /** The job to create. */
      @body body: TJob;
    },
    TResponse = JobCreatedResponse<TJob>
  > is Foundations.Operation<TParams, TResponse, TErrorResponse>;

  /**
   * Create or replace a named job resource, with an explicit request and response contract.
   * @template TJob The job resource shape.
   * @template TErrorResponse The error response shape.
   * @template TParams The named job creation request parameters.
   * @template TResponse The named job creation success response.
   */
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Concrete operations supply their operation-specific @pollingOperation links."
  @put
  op PutJob<
    TJob extends Reflection.Model,
    TErrorResponse,
    TParams extends Reflection.Model,
    TResponse
  > is Foundations.Operation<TParams, TResponse, TErrorResponse>;

  /**
   * Get a job by ID with an optional Retry-After header for polling guidance.
   * @template TJob The job resource shape.
   * @template TErrorResponse The error response shape.
   * @template TParams The job lookup request parameters.
   * @template TResponse The job status response.
   */
  @get
  op QueryJobStatus<
    TJob extends Reflection.Model,
    TErrorResponse,
    TParams extends Reflection.Model = {
      /** The ID of the job. */
      @path jobId: string;
    },
    TResponse = JobStatusResponse<TJob>
  > is Foundations.Operation<TParams, TResponse, TErrorResponse>;

  /**
   * List jobs with cursor-based pagination and optional filters.
   * @template TJob The job resource shape.
   * @template TErrorResponse The error response shape.
   * @template TFilterParams Additional list filter query parameters.
   * @template TPage The paged result shape.
   * @template TPageParams The pagination query parameters.
   */
  @get
  @list
  op ListJobs<
    TJob extends Reflection.Model,
    TErrorResponse,
    TFilterParams extends Reflection.Model = {},
    TPage extends Reflection.Model = AgentsPagedResult<TJob>,
    TPageParams extends Reflection.Model = CommonPageQueryParameters
  > is Foundations.Operation<
    {
      ...TPageParams;
      ...TFilterParams;
    },
    TPage,
    TErrorResponse
  >;

  /**
   * Cancel a running job. Returns 200 with the updated job.
   * @template TJob The job resource shape.
   * @template TErrorResponse The error response shape.
   * @template TParams The cancellation request parameters.
   * @template TResponse The cancellation success response.
   */
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Concrete operations supply their operation-specific @pollingOperation links."
  @post
  op CancelJob<
    TJob extends Reflection.Model,
    TErrorResponse,
    TParams extends Reflection.Model = {
      /** The ID of the job to cancel. */
      @path jobId: string;
    },
    TResponse = OkResponse & TJob
  > is Foundations.Operation<TParams, TResponse, TErrorResponse>;

  /**
   * Delete a job. Returns 204 No Content.
   * @template TErrorResponse The error response shape.
   * @template TParams The deletion request parameters.
   * @template TResponse The deletion success response.
   */
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Concrete operations supply their operation-specific @pollingOperation links."
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "An asynchronous DELETE may acknowledge acceptance with a bodyless 202; its polling operation returns the monitor."
  @delete
  op DeleteJob<
    TErrorResponse,
    TParams extends Reflection.Model = {
      /** The ID of the job to delete. */
      @path jobId: string;
    },
    TResponse = NoContentResponse
  > is Foundations.Operation<TParams, TResponse, TErrorResponse>;

  /**
   * Create a preview job with service-owned preview parameters and optional request/response overrides.
   * @template TPreviewParameters The preview feature opt-in parameters.
   * @template TJob The job resource shape.
   * @template TErrorResponse The error response shape.
   * @template TParams The job creation request parameters.
   * @template TResponse The job creation success response.
   */
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "LRO polling is handled by the client via Operation-Location"
  @post
  op PostJobPreview<
    TPreviewParameters extends Reflection.Model,
    TJob extends Reflection.Model,
    TErrorResponse,
    TParams extends Reflection.Model = JobCreateParameters<TJob>,
    TResponse = JobCreatedResponse<TJob>
  > is Foundations.PreviewOperation<
    TPreviewParameters,
    TParams,
    TResponse,
    TErrorResponse
  >;

  /**
   * Create or replace a named preview job resource with service-owned preview parameters.
   * @template TPreviewParameters The preview feature opt-in parameters.
   * @template TJob The job resource shape.
   * @template TErrorResponse The error response shape.
   * @template TParams The named job creation request parameters.
   * @template TResponse The named job creation success response.
   */
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Concrete operations supply their operation-specific @pollingOperation links."
  @put
  op PutJobPreview<
    TPreviewParameters extends Reflection.Model,
    TJob extends Reflection.Model,
    TErrorResponse,
    TParams extends Reflection.Model,
    TResponse
  > is PutJob<
    TJob,
    TErrorResponse,
    {
      ...TPreviewParameters;
      ...TParams;
    },
    TResponse
  >;

  /**
   * Get a preview job with service-owned preview parameters and optional request/response overrides.
   * @template TPreviewParameters The preview feature opt-in parameters.
   * @template TJob The job resource shape.
   * @template TErrorResponse The error response shape.
   * @template TParams The job lookup request parameters.
   * @template TResponse The job status response.
   */
  @get
  op QueryJobStatusPreview<
    TPreviewParameters extends Reflection.Model,
    TJob extends Reflection.Model,
    TErrorResponse,
    TParams extends Reflection.Model = {
      /** The ID of the job. */
      @path jobId: string;
    },
    TResponse = JobStatusResponse<TJob>
  > is Foundations.PreviewOperation<
    TPreviewParameters,
    TParams,
    TResponse,
    TErrorResponse
  >;

  /**
   * List jobs with cursor-based pagination and service-owned preview parameters.
   * @template TPreviewParameters The preview feature opt-in parameters.
   * @template TJob The job resource shape.
   * @template TErrorResponse The error response shape.
   * @template TFilterParams Additional list filter query parameters.
   * @template TPage The paged result shape.
   * @template TPageParams The pagination query parameters.
   */
  @get
  @list
  op ListJobsPreview<
    TPreviewParameters extends Reflection.Model,
    TJob extends Reflection.Model,
    TErrorResponse,
    TFilterParams extends Reflection.Model = {},
    TPage extends Reflection.Model = AgentsPagedResult<TJob>,
    TPageParams extends Reflection.Model = CommonPageQueryParameters
  > is Foundations.PreviewOperation<
    TPreviewParameters,
    {
      ...TPageParams;
      ...TFilterParams;
    },
    TPage,
    TErrorResponse
  >;

  /**
   * Cancel a preview job. Defaults to 200 with the updated job; supports asynchronous responses.
   * @template TPreviewParameters The preview feature opt-in parameters.
   * @template TJob The job resource shape.
   * @template TErrorResponse The error response shape.
   * @template TParams The cancellation request parameters.
   * @template TResponse The cancellation success response.
   */
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Concrete operations supply their operation-specific @pollingOperation links."
  @post
  op CancelJobPreview<
    TPreviewParameters extends Reflection.Model,
    TJob extends Reflection.Model,
    TErrorResponse,
    TParams extends Reflection.Model = {
      /** The ID of the job to cancel. */
      @path jobId: string;
    },
    TResponse = OkResponse & TJob
  > is Foundations.PreviewOperation<
    TPreviewParameters,
    TParams,
    TResponse,
    TErrorResponse
  >;

  /**
   * Delete a preview job. Defaults to 204 No Content; supports asynchronous responses.
   * @template TPreviewParameters The preview feature opt-in parameters.
   * @template TErrorResponse The error response shape.
   * @template TParams The deletion request parameters.
   * @template TResponse The deletion success response.
   */
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Concrete operations supply their operation-specific @pollingOperation links."
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "An asynchronous DELETE may acknowledge acceptance with a bodyless 202; its polling operation returns the monitor."
  @delete
  op DeleteJobPreview<
    TPreviewParameters extends Reflection.Model,
    TErrorResponse,
    TParams extends Reflection.Model = {
      /** The ID of the job to delete. */
      @path jobId: string;
    },
    TResponse = NoContentResponse
  > is Foundations.PreviewOperation<
    TPreviewParameters,
    TParams,
    TResponse,
    TErrorResponse
  >;
}
