import "../common/models.tsp";
import "../common/service.tsp";

namespace Azure.AI.ProjectsInternal {
  using Azure.AI.Projects;

  @doc("The type of pending upload.")
  union PendingUploadType {
    string,

    @doc("No pending upload.")
    none: "None",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("Deprecated: the service never read this value and silently ignored it. Use TemporaryBlobReference instead.")
    BlobReference: "BlobReference",

    #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
    @doc("Temporary blob reference.")
    TemporaryBlobReference: "TemporaryBlobReference",
  }

  @doc("The type of credential used to access the storage account.")
  union PendingUploadCredentialType {
    string,

    @doc("SAS credential type.")
    sas: "SAS",
  }
}

namespace Azure.AI.Projects {
  @doc("Enum to determine the type of data.")
  union DatasetType {
    string,

    @doc("URI file.")
    uri_file: "uri_file",

    @doc("URI folder.")
    uri_folder: "uri_folder",
  }

  #suppress "@azure-tools/typespec-azure-core/composition-over-inheritance"
  @doc("DatasetVersion Definition")
  @Rest.resource("datasets")
  @discriminator("type")
  model DatasetVersion {
    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
    @doc("URI of the data ([example](https://go.microsoft.com/fwlink/?linkid=2202330))")
    @visibility(Lifecycle.Read, Lifecycle.Create)
    @minLength(1)
    @pattern("[a-zA-Z0-9_]")
    dataUri: string;

    @doc("Dataset type")
    type: DatasetType;

    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    @doc("Indicates if the dataset holds a reference to the storage, or the dataset manages storage itself. If true, the underlying data will not be deleted when the dataset version is deleted")
    @visibility(Lifecycle.Read)
    isReference?: boolean;

    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    @doc("The Azure Storage Account connection name. Required if startPendingUploadVersion was not called before creating the Dataset")
    @visibility(Lifecycle.Read, Lifecycle.Create)
    connectionName?: string;

    ...AssetBase;
  }

  @doc("FileDatasetVersion Definition")
  model FileDatasetVersion extends DatasetVersion {
    @doc("Dataset type")
    type: DatasetType.uri_file;
  }

  @doc("FileDatasetVersion Definition")
  model FolderDatasetVersion extends DatasetVersion {
    @doc("Dataset type")
    type: DatasetType.uri_folder;
  }

  alias PendingUploadType = Azure.AI.ProjectsInternal.PendingUploadType;

  alias PendingUploadCredentialType = Azure.AI.ProjectsInternal.PendingUploadCredentialType;

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  @doc("Represents a request for a pending upload.")
  model PendingUploadRequest {
    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    @doc("If PendingUploadId is not provided, a random GUID will be used.")
    pendingUploadId?: string;

    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    @doc("Azure Storage Account connection name to use for generating temporary SAS token")
    connectionName?: string;

    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    @doc("The type of pending upload.")
    pendingUploadType: PendingUploadType.BlobReference;
  }

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  @doc("Represents the response for a pending upload request")
  model PendingUploadResponse {
    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    @doc("Container-level read, write, list SAS.")
    blobReference: BlobReference;

    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    @doc("ID for this upload request.")
    pendingUploadId: string;

    @doc("Version of asset to be created if user did not specify version when initially creating upload")
    version?: string;

    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    @doc("The type of pending upload.")
    pendingUploadType: PendingUploadType.BlobReference;
  }

  @doc("Blob reference details.")
  model BlobReference {
    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
    @doc("Blob URI path for client to upload data. Example: `https://blob.windows.core.net/Container/Path`")
    blobUri: url;

    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    @doc("ARM ID of the storage account to use.")
    storageAccountArmId: string;

    @doc("Credential info to access the storage account.")
    credential: SasCredential;
  }

  #suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
  @doc("Represents a reference to a blob for consumption")
  model AssetCredentialResponse {
    #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
    @doc("Credential info to access the storage account.")
    blobReference: BlobReference;
  }
}
