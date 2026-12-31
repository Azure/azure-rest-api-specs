import "../models/common.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.Versioning;

namespace Microsoft.ManagedNetworkFabric;

@doc("Represents a physical network deployment hosting infrastructure network configuration.")
@added(Versions.v2026_01_15_preview)
model Fabric is Azure.ResourceManager.TrackedResource<FabricProperties, false> {
  @doc("Name of the Fabric.")
  @pattern("^[a-zA-Z]{1}[a-zA-Z0-9-_]{2,127}$")
  @path
  @key("fabricName")
  @segment("fabrics")
  @visibility(Lifecycle.Read)
  name: string;

  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "Intentional July preview transition from properties.managementMode to required envelope kind, not preservation of the January preview contract. ResourceKindProperty makes kind optional and adds a pattern constraint. A rule exception for the required-kind contract remains to be confirmed; approval is not established by this suppression."
  @doc("Identifies which party manages the switches. Required in create-or-replace requests and immutable after creation. Replaces properties.managementMode from 2026-01-15-preview: managed maps to PlatformManaged and unmanaged maps to UserManaged. The service automatically projects existing Fabric state into kind. ControllerManaged is a new mode selected explicitly when creating a Fabric.")
  @added(Versions.v2026_07_15_preview)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  kind: FabricKind;

  ...ManagedServiceIdentityProperty;
}

@@added(Fabric.identity, Versions.v2026_07_15_preview);
@@doc(Fabric.properties, "Fabric properties.");

@armResourceOperations
@added(Versions.v2026_01_15_preview)
interface Fabrics {
  @doc("Gets the specified Fabric.")
  get is ArmResourceRead<Fabric>;

  @doc("Creates or updates a Fabric.")
  create is ArmResourceCreateOrReplaceAsync<Fabric>;

  @doc("Updates a Fabric.")
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchAsync<Fabric, FabricPatch>;

  @doc("Deletes the specified Fabric.")
  delete is ArmResourceDeleteWithoutOkAsync<Fabric>;

  @doc("Lists Fabrics by resource group.")
  listByResourceGroup is ArmResourceListByParent<Fabric>;

  @doc("Lists Fabrics by subscription.")
  listBySubscription is ArmListBySubscription<Fabric>;
}

@@doc(Fabrics.create::parameters.resource, "Request payload.");
@@doc(Fabrics.update::parameters.properties, "Fabric properties to update.");
