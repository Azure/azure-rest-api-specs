import "@azure-tools/typespec-azure-resource-manager";
import "../../models/basedb/dbSystem.tsp";

using Azure.ResourceManager;
using Autorest;
using TypeSpec.Versioning;
namespace Oracle.Database;

@added(Versions.v20250701_preview)
@armResourceOperations(DbSystem)
interface DbSystems
  extends ResourceListBySubscription<DbSystem>,
    ResourceCreateAsync<DbSystem>,
    ResourceRead<DbSystem>,
    ResourceDeleteWithoutOkAsync<DbSystem> {
  listByResourceGroup is ArmResourceListByParent<DbSystem>;
  update is ArmCustomPatchAsync<DbSystem, DbSystemUpdate>;
}

/**
 * The updatable properties of the DbSystem.
 */
@added(Versions.v20250701_preview)
model DbSystemUpdateProperties is Azure.ResourceManager.Foundations.ResourceUpdateModelProperties<
  DbSystem,
  DbSystemProperties
>;

/**
 * The type used for update operations of the DbSystem.
 */
@added(Versions.v20250701_preview)
model DbSystemUpdate
  is OptionalProperties<UpdateableProperties<OmitProperties<
    DbSystem,
    "Name" | "name" | "properties"
  >>> {
  /**
   * The resource-specific properties for this resource.
   */
  properties?: DbSystemUpdateProperties;
}
