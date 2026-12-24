import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./MigrationItem.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.RecoveryServices;
/**
 * Recovery point for a migration item.
 */
@parentResource(MigrationItem)
model MigrationRecoveryPoint
  is Azure.ResourceManager.ProxyResource<MigrationRecoveryPointProperties> {
  ...ResourceNameParameter<
    Resource = MigrationRecoveryPoint,
    KeyName = "migrationRecoveryPointName",
    SegmentName = "migrationRecoveryPoints",
    NamePattern = ""
  >;

  /**
   * Resource Location
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  location?: string;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published MigrationRecoveryPoint tracked resource does not expose a PATCH/PUT operation."
@armResourceOperations
interface MigrationRecoveryPoints {
  /**
   * Gets a recovery point for a migration item.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation does not define an error response."
  @summary("Gets a recovery point for a migration item.")
  get is ArmResourceRead<MigrationRecoveryPoint, Error = never>;

  /**
   * Gets the recovery points for a migration item.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation does not define an error response."
  @summary("Gets the recovery points for a migration item.")
  listByReplicationMigrationItems is ArmResourceListByParent<
    MigrationRecoveryPoint,
    Response = ArmResponse<MigrationRecoveryPointCollection>,
    Error = never
  >;
}

@@doc(MigrationRecoveryPoint.name, "The migration recovery point name.");
@@doc(MigrationRecoveryPoint.properties, "Recovery point properties.");
