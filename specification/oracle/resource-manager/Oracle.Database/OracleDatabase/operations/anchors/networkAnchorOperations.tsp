import "@azure-tools/typespec-azure-resource-manager";
import "../../models/anchors/networkAnchor.tsp";

using Azure.ResourceManager;
using Autorest;
using TypeSpec.Versioning;

namespace Oracle.Database;

@added(Versions.v20250401_preview)
@armResourceOperations(NetworkAnchor)
interface NetworkAnchors
  extends ResourceListBySubscription<NetworkAnchor>,
    ResourceCreateAsync<NetworkAnchor>,
    ResourceRead<NetworkAnchor>,
    ResourceDeleteWithoutOkAsync<NetworkAnchor> {
  listByResourceGroup is ArmResourceListByParent<NetworkAnchor>;
  update is ArmCustomPatchAsync<NetworkAnchor, NetworkAnchorUpdate>;
}

/**
 * The updatable properties of the NetworkAnchor.
 */
@added(Versions.v20250401_preview)
model NetworkAnchorUpdateProperties is Azure.ResourceManager.Foundations.ResourceUpdateModelProperties<
  NetworkAnchor,
  NetworkAnchorProperties
>;

/**
 * The type used for update operations of the NetworkAnchor.
 */
@added(Versions.v20250401_preview)
model NetworkAnchorUpdate
  is OptionalProperties<UpdateableProperties<OmitProperties<
    NetworkAnchor,
    "Name" | "name" | "properties"
  >>> {
  /**
   * The resource-specific properties for this resource.
   */
  properties?: NetworkAnchorUpdateProperties;
}
