import "../common/models.tsp";
import "../common/servicepatterns.tsp";
import "../evaluation-jobs/routes.tsp";
import "./models.tsp";

using Azure.Core;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Azure.AI.Projects;

/** Filter and order parameters for listing EvaluationRuns. */
alias EvaluationRunListFilters = {
  /**
   * Clauses joined with `and`: `status eq '<status>'`, `evaluation_job eq '<name>'` and
   * `execution_details.mode eq 'cloud'` or `'local'`. The Job filter excludes direct Runs and Runs
   * of a deleted same-name Job.
   */
  @query filter?: string;

  /** `created_at desc,id desc`, the default and only supported ordering. */
  @query order_by?: string;
};

/** Operations for EvaluationRuns and their TaskRuns. */
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Foundry preview operations use the project-standard feature-header and error-envelope template."
@tag("EvaluationRuns")
@removed(Versions.v1)
interface EvaluationRuns {
  /**
   * Accepts a Run once scheduling is confirmed and returns it `queued` with `Retry-After`; an
   * external upload returns its terminal Run. An equivalent `Operation-Id` retry returns the
   * original Run with `202`; the same key with different content returns
   * `409 idempotency_conflict`. Oversized content returns `413 content_too_large`. A failed
   * Foundry agent or model lookup returns `503` with `Retry-After`.
   */
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Clients poll the Location URL."
  @summary("Create an EvaluationRun")
  @post
  @route("/evaluation_runs")
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  create is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      ...WithOperationId;

      /** A direct definition, a saved Job reference or an external upload. */
      @body request: EvaluationRunCreateRequest;
    },
    AcceptedResponse &
      WithEvaluationETag<EvaluationRun> & {
        /** URL of the created Run. */
        @header("Location") location: string;

        /** Recommended delay before polling, in seconds; set while the Run is not terminal. */
        @header("Retry-After") retry_after?: int32;
      }
  >;

  /** Retrieves a Run with its resolved configuration and current status. */
  @summary("Get an EvaluationRun")
  @get
  @route("/evaluation_runs/{run_id}")
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  get is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      /** The Run ID. */
      @path run_id: string;
    },
    WithEvaluationETag<JobStatusResponse<EvaluationRun>>
  >;

  /**
   * Lists Runs in the project, newest first, including Runs of deleted Jobs. Items omit
   * `status_reason` and `task_run_configuration`.
   */
  @summary("List EvaluationRuns")
  @get
  @list
  @route("/evaluation_runs")
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  list is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      ...EvaluationPageQueryParameters;
      ...EvaluationRunListFilters;
    },
    Page<EvaluationRun>
  >;

  /**
   * Requests cancellation of a queued or in-progress Run and returns its current `cancelling` or
   * `cancelled` view; repeating it is `200`. Another terminal Run, including an external Run,
   * returns `409 run_already_terminal`.
   */
  @summary("Cancel an EvaluationRun")
  @post
  @route("/evaluation_runs/{run_id}:cancel")
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  cancel is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      /** The Run ID. */
      @path run_id: string;
    },
    OkResponse & WithEvaluationETag<EvaluationRun>
  >;

  /**
   * Deletes a terminal Run; a nonterminal Run returns `409 run_not_terminal`. A missing, blank or
   * repeated `If-Match` returns `428`, and a stale one `412`.
   */
  @summary("Delete an EvaluationRun")
  @delete
  @route("/evaluation_runs/{run_id}")
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  delete is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      /** The Run ID. */
      @path run_id: string;

      /** The Run's current ETag. */
      @header("If-Match") if_match: string;
    },
    NoContentResponse
  >;

  /**
   * Lists a Run's TaskRuns in selection order; empty before selection completes. Items omit
   * `status_reason` and each grader result's `status_reason`.
   */
  @summary("List TaskRuns")
  @get
  @list
  @route("/evaluation_runs/{run_id}/task_runs")
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  listTaskRuns is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      /** The parent Run ID. */
      @path run_id: string;

      ...EvaluationPageQueryParameters;
    },
    Page<TaskRun>
  >;

  /**
   * Retrieves one TaskRun. A TaskRun whose source Task no longer exists returns
   * `404 task_not_found` until it is sealed.
   */
  @summary("Get a TaskRun")
  @get
  @route("/evaluation_runs/{run_id}/task_runs/{task_run_id}")
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  getTaskRun is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      /** The parent Run ID. */
      @path run_id: string;

      /** The TaskRun ID. */
      @path task_run_id: string;
    },
    TaskRun
  >;
}
