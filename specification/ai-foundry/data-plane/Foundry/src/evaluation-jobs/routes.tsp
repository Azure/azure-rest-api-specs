import "../common/models.tsp";
import "../common/servicepatterns.tsp";
import "./models.tsp";

using Azure.Core;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Azure.AI.Projects;

/** Adds the resource ETag used by conditional updates and deletes. */
alias WithEvaluationETag<T extends TypeSpec.Reflection.Model> = T & {
  /** The current resource version, for use with `If-Match`. */
  @header("ETag") etag: string;
};

/** Location and polling delay returned with an asynchronous delete. */
alias EvaluationDeleteAcceptedHeaders = {
  /** URL that returns `404` once removal completes. */
  @header("Location") location: string;

  /** Recommended number of seconds to wait before polling. */
  @header("Retry-After") retry_after: int32;
};

/** Operations for EvaluationJobs and their immutable versions. */
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Foundry preview operations use the project-standard feature-header and error-envelope template."
@tag("EvaluationJobs")
@removed(Versions.v1)
interface EvaluationJobs {
  /**
   * Publishes a new immutable version with the next service-assigned number and creates the Job on
   * first publication. An equivalent `Operation-Id` retry returns the original version with `202`.
   * Publishing to a Job that is being deleted returns `409`; a referenced Dataset or saved grader
   * being deleted returns `409 publication_cancelled`; a body over 8 MiB returns
   * `413 content_too_large`.
   */
  @summary("Create an EvaluationJob version")
  @post
  @route("/evaluation_jobs/{name}/versions")
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  createVersion is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      ...WithOperationId;

      /** The Job name. */
      @maxLength(64)
      @path
      name: string;

      ...CreateEvaluationJobVersionRequest;
    },
    AcceptedResponse &
      WithEvaluationETag<EvaluationJobVersion> & {
        /** URL of the created version. */
        @header("Location") location: string;
      }
  >;

  /**
   * Lists Jobs, each as a compact item for its newest version, newest first by the Job's creation
   * time unless `order=asc`. Empty and deleting Jobs are listed with `version: null`. A
   * continuation whose Job was deleted between pages returns `400 invalid_cursor`.
   */
  @summary("List EvaluationJobs")
  @get
  @list
  @route("/evaluation_jobs")
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  list is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      ...EvaluationPageQueryParameters;
      ...PageOrderQueryParameter;
    },
    Page<EvaluationJobSummary>
  >;

  /**
   * Retrieves a Job as its newest version plus its schedule. A Job being deleted has
   * `status: deleting` and `Retry-After`.
   */
  @summary("Get an EvaluationJob")
  @get
  @route("/evaluation_jobs/{name}")
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  get is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      /** The Job name. */
      @path name: string;
    },
    WithEvaluationETag<JobStatusResponse<EvaluationJob>>
  >;

  /**
   * Replaces or removes the Job's interval schedule; versions are unchanged. A missing `If-Match`
   * returns `428` and a stale one `412`. A deleting Job, or enabling a Job without a version,
   * returns `409`; a host without recurrence returns `501`. A failed first schedule send returns
   * `503`; retry the identical request with the original `If-Match`.
   */
  @summary("Update an EvaluationJob schedule")
  @patch(#{ implicitOptionality: false })
  @route("/evaluation_jobs/{name}")
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  update is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      /** The Job name. */
      @path name: string;

      /** The Job's current ETag. */
      @header("If-Match") if_match: string;

      /** The schedule to set. */
      @body body: EvaluationJobScheduleUpdate;
    },
    WithEvaluationETag<EvaluationJob>
  >;

  /**
   * Deletes the Job and all its versions; its Runs are unaffected. Returns `202` with the Job in
   * `deleting` status; the Job then returns `404`. A repeated delete of a deleting Job returns
   * `202` whatever its `If-Match`. A missing `If-Match` returns `428`; a stale one `412`.
   */
  @summary("Delete an EvaluationJob")
  @delete
  @route("/evaluation_jobs/{name}")
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  delete is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      /** The Job name. */
      @path name: string;

      /** The Job's current ETag. */
      @header("If-Match") if_match: string;
    },
    AcceptedResponse & EvaluationJob & EvaluationDeleteAcceptedHeaders
  >;

  /** Lists a Job's versions as compact items, newest first. */
  @summary("List EvaluationJob versions")
  @get
  @list
  @route("/evaluation_jobs/{name}/versions")
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  listVersions is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      /** The Job name. */
      @path name: string;

      ...EvaluationPageQueryParameters;
    },
    Page<EvaluationJobSummary>
  >;

  /** Retrieves one version with the Job's schedule; `latest` resolves to the concrete version. */
  @summary("Get an EvaluationJob version")
  @get
  @route("/evaluation_jobs/{name}/versions/{version}")
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  getVersion is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      /** The Job name. */
      @path name: string;

      /** The version, or `latest`. */
      @path version: string;
    },
    WithEvaluationETag<EvaluationJobVersion>
  >;

  /**
   * Deletes one version; `latest` moves to the newest remaining version. Accepts the ETag from a
   * version read or from publication. A missing `If-Match` returns `428`; a stale one `412`.
   */
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "Version deletion completes within the request and returns 202 with Location and no body."
  @summary("Delete an EvaluationJob version")
  @delete
  @route("/evaluation_jobs/{name}/versions/{version}")
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  deleteVersion is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      /** The Job name. */
      @path name: string;

      /** The version to delete. */
      @path version: string;

      /** The version's current ETag. */
      @header("If-Match") if_match: string;
    },
    AcceptedResponse & EvaluationDeleteAcceptedHeaders
  >;
}
