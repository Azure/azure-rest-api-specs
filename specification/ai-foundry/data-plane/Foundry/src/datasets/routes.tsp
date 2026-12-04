import "../common/models.tsp";
import "../common/servicepatterns.tsp";
import "./models.tsp";
import "../task-sets/models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Azure.ClientGenerator.Core;
using TypeSpec.Versioning;

namespace Azure.AI.Projects;

alias ListDatasetVersionsParameters = {
  /** The maximum page size, 1-100; defaults to 20. */
  @removed(Versions.v1)
  @minValue(1)
  @maxValue(100)
  @query
  max_page_size?: int32 = 20;

  /** The opaque token carried in the previous page's `nextLink`; follow `nextLink` as is. */
  @removed(Versions.v1)
  @query
  continuation_token?: string;
};

#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "We are using service specific operation templates"
@doc("""
  Dataset operations. For a `taskset`, native `PATCH` and `credentials` return
  `400 operation_not_supported_for_type`; deletes take no `If-Match` and succeed even while Jobs
  reference the Dataset or version; and a version read accepts `latest` for the newest eligible
  `created` version.
  """)
@tag("Datasets")
interface Datasets
  extends VersionedOperations<
      DatasetVersion,
      InputParameters<DatasetVersion, "datasetVersion">,
      ListDatasetVersionsParameters,
      ListDatasetVersionsParameters
    > {
  /**
   * Creates a `taskset` version with the next service-assigned version; the first version creates
   * the Dataset. Invalid inline Tasks or a broken edit rule return `400 invalid_tasks` and create no
   * version. Otherwise the version is returned `creating` with `Retry-After` once its validation is
   * scheduled; poll the returned URL until `status` is `created` or `failed`. An equivalent
   * `Operation-Id` retry returns the original version. A name that holds another Dataset type
   * returns `409 dataset_type_conflict`; a Dataset being deleted returns `409 conflict`; a
   * `base_version` that is not `created` returns `409 dataset_version_not_ready`; an inline body over
   * 8 MiB or an upload over 1 GiB returns `413 content_too_large`.
   */
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Clients poll the version URL in Operation-Location."
  @summary("Create a Dataset version")
  @post
  @route("/datasets/{name}/versions")
  @removed(Versions.v1)
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  createVersion is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      ...WithOperationId;

      /** Dataset name. */
      @path name: string;

      /** The version to create. */
      @body body: NewDatasetVersion;
    },
    AcceptedResponse &
      DatasetVersion & {
        /** URL of the version to poll for its status. */
        @header("Operation-Location") operationLocation: string;

        /** URL of the created version. */
        @header("Location") location: string;

        /** Recommended delay before polling, in seconds; set only while the version is `creating`. */
        @header("Retry-After") retry_after?: int32;
      }
  >;

  /**
   * Allocates the next version in `pending_upload` status and returns a write URL for a `taskset`
   * JSONL file; the first call creates the Dataset. Each call creates a fresh upload and version. A
   * different Dataset type returns `409 dataset_type_conflict`; a Dataset being deleted returns
   * `409 conflict`.
   */
  @summary("Start a taskset upload")
  @post
  @route("/datasets/{name}/versions:start_pending_upload")
  @removed(Versions.v1)
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  startTasksetPendingUpload is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      /** Dataset name. */
      @path name: string;
    },
    TasksetPendingUpload
  >;

  /**
   * Lists a `created` `taskset` version's Tasks in version order, in canonical JSON. A
   * continuation that does not resolve within this version returns `400 invalid_cursor`. Another
   * status returns `409 dataset_version_not_ready`; a missing Dataset or version, or `latest` with no
   * eligible version, returns `404 resource_not_found`; an unavailable Dataset service returns `503`.
   */
  @summary("List Tasks")
  @get
  @list
  @route("/datasets/{name}/versions/{version}/tasks")
  @removed(Versions.v1)
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  listTasks is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      /** Dataset name. */
      @path name: string;

      /** Dataset version, or `latest` for the newest eligible `created` version. */
      @path version: string;

      ...EvaluationPageQueryParameters;
    },
    Azure.Core.Page<Task>
  >;

  /** Retrieves one Task of a `created` `taskset` version. */
  @summary("Get a Task")
  @get
  @route("/datasets/{name}/versions/{version}/tasks/{task_id}")
  @removed(Versions.v1)
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  getTask is FoundryDataPlanePreviewOperation<
    FoundryFeaturesOptInKeys.evaluations_v1_preview,
    {
      /** Dataset name. */
      @path name: string;

      /** Dataset version, or `latest` for the newest eligible `created` version. */
      @path version: string;

      /** Task ID. */
      @path task_id: string;
    },
    Task
  >;

  /** Initiates a new pending upload or retrieves an existing one for the specified dataset version. */
  @summary("Start a pending upload")
  @Rest.action("startPendingUpload")
  startPendingUploadVersion is FoundryResourceOperation<
    DatasetVersion,
    {
      @doc("The pending upload request parameters")
      @Http.bodyRoot
      @clientName("configuration", "csharp")
      pendingUploadRequest: PendingUploadRequest;

      @doc("The specific version id of the DatasetVersion to operate on.")
      @Rest.segment("versions")
      @Http.path
      version: string;
    },
    PendingUploadResponse
  >;

  /** Retrieves the SAS credential to access the storage account associated with a dataset version. */
  #suppress "@azure-tools/typespec-azure-core/operation-missing-api-version"
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations"
  @summary("Get dataset credentials")
  @post
  @Rest.action("credentials")
  @Rest.actionSeparator("/")
  getCredentials is FoundryResourceOperation<
    DatasetVersion,
    {
      @doc("The specific version id of the DatasetVersion to operate on.")
      @Rest.segment("versions")
      @Http.path
      version: string;
    },
    AssetCredentialResponse
  >;
}
