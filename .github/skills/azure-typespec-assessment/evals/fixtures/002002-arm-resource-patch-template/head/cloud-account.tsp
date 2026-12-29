import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using Azure.ResourceManager;

namespace Microsoft.Widget;

/** Cloud account resource. */
model CloudAccount is ProxyResource<CloudAccountProperties> {
  ...ResourceNameParameter<CloudAccount>;
}

/** Properties of a cloud account. */
model CloudAccountProperties {
  /** Display name of the cloud account. */
  displayName?: string;
}

/** Properties accepted when updating a cloud account. */
model CloudAccountPatchRequest {
  /** Display name of the cloud account. */
  displayName?: string;
}

@armResourceOperations
interface CloudAccounts {
  get is ArmResourceRead<CloudAccount>;
  create is ArmResourceCreateOrReplaceSync<CloudAccount>;
  update is ArmResourcePatchAsync<CloudAccount, CloudAccountProperties>;
  delete is ArmResourceDeleteSync<CloudAccount>;
  listByResourceGroup is ArmResourceListByParent<CloudAccount>;
}
