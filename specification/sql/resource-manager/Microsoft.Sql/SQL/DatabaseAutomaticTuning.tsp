import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Database.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Sql;
/**
 * Database-level Automatic Tuning.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published DatabaseAutomaticTuning resource does not expose the standard ARM LIST operation."
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@singleton("current")
@parentResource(Database)
@Azure.ResourceManager.Legacy.feature(Features.DatabaseAutomaticTuning)
model DatabaseAutomaticTuning
  is Azure.ResourceManager.ProxyResource<DatabaseAutomaticTuningProperties> {
  ...ResourceNameParameter<
    Resource = DatabaseAutomaticTuning,
    KeyName = "automaticTuning",
    SegmentName = "automaticTuning",
    NamePattern = ""
  >;
}

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations(#{ omitTags: true })
@Azure.ResourceManager.Legacy.feature(Features.DatabaseAutomaticTuning)
interface DatabaseAutomaticTunings {
  /**
   * Gets a database's automatic tuning.
   */
  @tag("DatabaseAutomaticTuning")
  get is ArmResourceRead<DatabaseAutomaticTuning>;

  /**
   * Update automatic tuning properties for target database.
   */
  @tag("DatabaseAutomaticTuning")
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchSync<
    DatabaseAutomaticTuning,
    PatchModel = DatabaseAutomaticTuning
  >;
}

@@doc(DatabaseAutomaticTuning.name, "");
@@doc(DatabaseAutomaticTuning.properties, "Resource properties.");
@@doc(
  DatabaseAutomaticTunings.update::parameters.properties,
  "The requested automatic tuning resource state."
);
