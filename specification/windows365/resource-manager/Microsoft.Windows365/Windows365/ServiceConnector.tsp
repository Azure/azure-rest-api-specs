import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

namespace Microsoft.Windows365;

/** A Windows 365 service connector resource. */
model ServiceConnector is TrackedResource<ServiceConnectorProperties> {
  ...ResourceNameParameter<
    ServiceConnector,
    KeyName = "serviceConnectorName",
    SegmentName = "serviceConnectors"
  >;

  /** The managed identities used by the service connector. */
  ...ManagedServiceIdentityProperty;
}

/** Properties of a Windows 365 service connector. */
model ServiceConnectorProperties {
  ...DefaultProvisioningStateProperty;

  /**
   * The mappings from target resources to managed identities assigned to this service connector.
   * Existing user-assigned identities can be assigned and mapped in the same PUT request using their known principal IDs.
   * Configure mappings for a system-assigned identity after its principal ID is available.
   * Each target resource can appear only once.
   * A PUT or PATCH request replaces the entire supplied list; an empty list clears all mappings.
   * Omitting this property in a PATCH request leaves existing mappings unchanged.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  targetResourceIdentityMappings?: TargetResourceIdentityMapping[];
}

/** Maps a target resource to a managed identity assigned to the service connector. */
model TargetResourceIdentityMapping {
  /** The fully qualified Azure resource ID of the target resource. */
  @key
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  targetResourceId: armResourceIdentifier;

  /**
   * The Microsoft Entra ID principal ID, as a GUID, of a managed identity assigned to the service connector.
   * An existing user-assigned identity can be assigned in the same PUT request as its mapping.
   * The service validates that this principal ID belongs to the connector's system-assigned identity or one of its user-assigned identities.
   */
  @pattern("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$")
  principalId: string;
}

/** The ServiceConnector resource properties that can be updated. */
model ServiceConnectorUpdate {
  ...Azure.ResourceManager.Foundations.ArmTagsProperty;
  ...Azure.ResourceManager.ManagedServiceIdentityProperty;

  /** The service connector configuration to update. */
  properties?: ServiceConnectorUpdateProperties;
}

/** The service connector configuration that can be updated. */
model ServiceConnectorUpdateProperties is PickProperties<
  ServiceConnectorProperties,
  "targetResourceIdentityMappings"
>;

/** Operations for Windows 365 service connector resources. */
@armResourceOperations
interface ServiceConnectors {
  /** Get a service connector resource. */
  get is ArmResourceRead<ServiceConnector>;

  /** Create or replace a service connector resource. */
  createOrUpdate is ArmResourceCreateOrReplaceSync<ServiceConnector>;

  /** Update a service connector resource. */
  update is ArmCustomPatchSync<ServiceConnector, ServiceConnectorUpdate>;

  /** Delete a service connector resource. */
  delete is ArmResourceDeleteSync<ServiceConnector>;

  /** List service connector resources by resource group. */
  listByResourceGroup is ArmResourceListByParent<ServiceConnector>;

  /** List service connector resources by subscription. */
  listBySubscription is ArmListBySubscription<ServiceConnector>;
}
