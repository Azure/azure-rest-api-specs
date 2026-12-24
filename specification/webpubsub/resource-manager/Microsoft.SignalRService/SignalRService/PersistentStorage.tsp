import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./models.tsp";
import "./WebPubSubResource.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.Versioning;

namespace Microsoft.SignalRService;
/**
 * A persistent storage
 */
@parentResource(WebPubSubResource)
model PersistentStorage is Azure.ResourceManager.ProxyResource<
  PersistentStorageProperties,
  false
> {
  ...ResourceNameParameter<
    Resource = PersistentStorage,
    KeyName = "name",
    SegmentName = "persistentStorages",
    NamePattern = ""
  >;
}

/**
 * Persistent storages list
 */
model PersistentStorageList is Azure.Core.Page<PersistentStorage>;

/**
 * Properties of a persistent storage.
 */
model PersistentStorageProperties {
  /**
   * Provisioning state of the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Reference to the Azure Storage account used for persistent storage. Its 'id' must be a valid 'Microsoft.Storage/storageAccounts' ARM resource ID. A Web PubSub resource supports at most one managed identity at a time (either the system-assigned managed identity or a single user-assigned managed identity, never multiple identities), and that configured managed identity on the parent Web PubSub resource is used to access Azure Table Storage and must be granted Storage Table RBAC permissions (such as Storage Table Data Contributor) on the referenced storage account.
   */
  storageAccount: ResourceReference;
}

@armResourceOperations
@added(Versions.v2025_12_01_preview)
interface PersistentStorages {
  /**
   * Get a persistent storage.
   */
  get is ArmResourceRead<PersistentStorage>;

  /**
   * Create or update a persistent storage.
   */
  createOrUpdate is ArmResourceCreateOrReplaceAsync<PersistentStorage>;

  /**
   * Delete a persistent storage.
   */
  delete is ArmResourceDeleteWithoutOkAsync<PersistentStorage>;

  /**
   * List all persistent storages.
   */
  list is ArmResourceListByParent<
    PersistentStorage,
    Response = ArmResponse<PersistentStorageList>
  >;
}

@@doc(
  PersistentStorage.name,
  "User-defined persistent storage resource name. Must be 3 to 63 characters long, contain only case-insensitive ASCII letters, digits, and hyphens, cannot start or end with a hyphen, and cannot contain consecutive hyphens ('--')."
);
@@doc(PersistentStorage.properties, "Properties of a persistent storage.");
@@doc(
  PersistentStorages.createOrUpdate::parameters.resource,
  "The resource of persistent storage and its properties"
);
