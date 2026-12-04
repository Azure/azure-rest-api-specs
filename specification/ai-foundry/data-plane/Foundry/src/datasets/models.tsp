import "../common/models.tsp";
import "../common/service.tsp";
import "../common/servicepatterns.tsp";
import "../task-sets/models.tsp";

using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Azure.AI.Projects;

@doc("Enum to determine the type of data.")
union DatasetType {
  string,

  @doc("URI file.")
  uri_file: "uri_file",

  @doc("URI folder.")
  uri_folder: "uri_folder",

  /** Evaluation Tasks validated and stored by the evaluation service. */
  @removed(Versions.v1)
  @extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
  taskset: "taskset",
}

#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance"
@doc("DatasetVersion Definition")
@Rest.resource("datasets")
@discriminator("type")
model DatasetVersion {
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
  @added(Versions.v1)
  @doc("URI of the data ([example](https://go.microsoft.com/fwlink/?linkid=2202330))")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  @minLength(1)
  @pattern("[a-zA-Z0-9_]")
  dataUri: string;

  @doc("Dataset type")
  type: DatasetType;

  @doc("Indicates if the dataset holds a reference to the storage, or the dataset manages storage itself. If true, the underlying data will not be deleted when the dataset version is deleted")
  @visibility(Lifecycle.Read)
  isReference?: boolean;

  @doc("The Azure Storage Account connection name. Required if startPendingUploadVersion was not called before creating the Dataset")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  connectionName?: string;

  ...AssetBase;
}

@doc("FileDatasetVersion Definition")
model FileDatasetVersion extends DatasetVersion {
  @doc("Dataset type")
  type: DatasetType.uri_file;

  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
  @removed(Versions.v1)
  @doc("URI of the data ([example](https://go.microsoft.com/fwlink/?linkid=2202330))")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  @minLength(1)
  @pattern("[a-zA-Z0-9_]")
  dataUri: string;
}

@doc("FileDatasetVersion Definition")
model FolderDatasetVersion extends DatasetVersion {
  @doc("Dataset type")
  type: DatasetType.uri_folder;

  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
  @removed(Versions.v1)
  @doc("URI of the data ([example](https://go.microsoft.com/fwlink/?linkid=2202330))")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  @minLength(1)
  @pattern("[a-zA-Z0-9_]")
  dataUri: string;
}

/** Status of a `taskset` Dataset version. Clients treat an unknown value as non-terminal. */
@removed(Versions.v1)
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
union TasksetVersionStatus {
  string,

  /** Allocated by `start_pending_upload`; waiting for the file and the create that claims it. */
  pending_upload: "pending_upload",

  /** Validation is waiting or running. */
  creating: "creating",

  /** Every Task is valid; the version is usable and immutable. */
  created: "created",

  /** Validation failed; the version is never usable. */
  failed: "failed",

  /** A delete is removing the version; it is never usable again. */
  deleting: "deleting",
}

/**
 * A version of evaluation Tasks. Versions are service-assigned and immutable: native `PATCH` and
 * `credentials` return `400 operation_not_supported_for_type`. Jobs, Runs and Task reads use it only
 * after `status` is `created`; otherwise they return `409 dataset_version_not_ready`. Create and
 * single-version reads echo the original create fields; lists omit `status_reason` and the echoed
 * fields.
 */
@removed(Versions.v1)
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model TasksetDatasetVersion extends DatasetVersion {
  /** Dataset type. */
  type: DatasetType.taskset;

  /** The version description, immutable with the version. */
  @maxLength(1024)
  @visibility(Lifecycle.Read)
  description?: string;

  /** The version status. */
  @visibility(Lifecycle.Read)
  status: TasksetVersionStatus;

  /**
   * Set when `status` is `failed`, with code `invalid_tasks` or `validation_timeout`. `details` holds
   * the first 100 problems in Task order, each with a `param` such as
   * `lines[11].graders[0].configuration.actual`; it is empty for `validation_timeout`. A rejected
   * inline create returns the same object as its `400` body, with a `param` such as `tasks[3].id`
   * or `delete_task_ids[0]`.
   */
  @visibility(Lifecycle.Read)
  status_reason?: ApiError;

  /** The version this one edits, or null. */
  @visibility(Lifecycle.Read)
  base_version?: string | null;

  /** The number of Tasks, or null until validation succeeds. */
  @visibility(Lifecycle.Read)
  task_count: int32 | null;

  /** The original inline Tasks as sent, not the merged Task list. */
  @visibility(Lifecycle.Read)
  tasks?: Task[];

  /** The original upload ID as sent; never the uploaded bytes or URL. */
  @visibility(Lifecycle.Read)
  pending_upload_id?: string;

  /** The original base Task IDs to remove, as sent. */
  @visibility(Lifecycle.Read)
  delete_task_ids?: string[];

  /** The time when the version was created. */
  @visibility(Lifecycle.Read)
  created_at: EvaluationTimestamp;

  /** The time when the version last changed, including every status change. */
  @visibility(Lifecycle.Read)
  updated_at: EvaluationTimestamp;
}

/** Request body that creates a Dataset version with a service-assigned version. */
@discriminator("type")
@removed(Versions.v1)
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model NewDatasetVersion {
  /** The Dataset type; the first version fixes the type for the name. */
  type: DatasetType;
}

/**
 * Creates a `taskset` version. Without `base_version`, supply exactly one of `tasks` or
 * `pending_upload_id`; uploads are always full replacements. With `base_version` of an
 * inline-created version, supply `tasks`, `delete_task_ids` or both: a Task whose `id` matches a base
 * Task replaces it in place, new Tasks follow in order, and deleted IDs are removed. With
 * `base_version` of an upload-created version, `tasks` replaces every base Task. `base_version`
 * with `pending_upload_id` returns `400 invalid_request`. Invalid inline Tasks or a broken edit rule
 * return `400 invalid_tasks` without creating a version; invalid uploaded Tasks fail the version
 * with `invalid_tasks`. Resource-label `tags` and `metadata` are rejected.
 */
@removed(Versions.v1)
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model NewTasksetDatasetVersion extends NewDatasetVersion {
  /** Dataset type. */
  type: DatasetType.taskset;

  /** A description of this version. */
  @maxLength(1024)
  description?: string;

  /** Inline Tasks. */
  @minItems(1)
  @maxItems(1000)
  tasks?: Task[];

  /**
   * A finished upload from `start_pending_upload` holding UTF-8 JSONL Tasks, one per line, at most
   * 1 GiB; claims that upload's allocated version.
   */
  pending_upload_id?: string;

  /** A concrete created version to edit; `latest` is rejected. */
  base_version?: string;

  /** Base Task IDs to remove; inline-created bases only. */
  @maxItems(1000)
  delete_task_ids?: string[];
}

/**
 * A write URL for a `taskset` JSONL upload and the `pending_upload` version it allocated. The
 * upload and URL expire 15 minutes after start.
 */
@removed(Versions.v1)
@extension("x-ms-foundry-meta", EvaluationServiceV2RequiredPreviews)
model TasksetPendingUpload {
  /** The upload ID to pass as `pending_upload_id`. */
  pending_upload_id: string;

  /** The allocated version, in `pending_upload` status. */
  version: string;

  /** A create-and-write-only HTTPS URL for one block blob; treat it as a bearer credential. */
  upload_url: url;

  /** The time when the upload expires. */
  expires_at: EvaluationTimestamp;
}

@doc("The type of pending upload.")
union PendingUploadType {
  string,

  @doc("No pending upload.")
  none: "None",

  @doc("Deprecated: the service never read this value and silently ignored it. Use TemporaryBlobReference instead.")
  BlobReference: "BlobReference",

  @doc("Temporary blob reference.")
  TemporaryBlobReference: "TemporaryBlobReference",
}

@doc("The type of credential used to access the storage account.")
union PendingUploadCredentialType {
  string,

  @doc("SAS credential type.")
  sas: "SAS",
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@doc("Represents a request for a pending upload.")
model PendingUploadRequest {
  @doc("If PendingUploadId is not provided, a random GUID will be used.")
  pendingUploadId?: string;

  @doc("Azure Storage Account connection name to use for generating temporary SAS token")
  connectionName?: string;

  @doc("The type of pending upload.")
  pendingUploadType: PendingUploadType.BlobReference;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@doc("Represents the response for a pending upload request")
model PendingUploadResponse {
  @doc("Container-level read, write, list SAS.")
  blobReference: BlobReference;

  @doc("ID for this upload request.")
  pendingUploadId: string;

  @doc("Version of asset to be created if user did not specify version when initially creating upload")
  version?: string;

  @doc("The type of pending upload.")
  pendingUploadType: PendingUploadType.BlobReference;
}

@doc("Blob reference details.")
model BlobReference {
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
  @doc("Blob URI path for client to upload data. Example: `https://blob.windows.core.net/Container/Path`")
  blobUri: url;

  @doc("ARM ID of the storage account to use.")
  storageAccountArmId: string;

  @doc("Credential info to access the storage account.")
  credential: SasCredential;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@doc("Represents a reference to a blob for consumption")
model AssetCredentialResponse {
  @doc("Credential info to access the storage account.")
  blobReference: BlobReference;
}
