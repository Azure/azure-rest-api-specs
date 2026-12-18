import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./SqlDatabaseGetResults.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.DocumentDB;
/**
 * An Azure Cosmos DB container.
 */
@parentResource(SqlDatabaseGetResults)
model SqlContainerGetResults
  is Azure.ResourceManager.ProxyResource<SqlContainerGetProperties> {
  ...ResourceNameParameter<
    Resource = SqlContainerGetResults,
    KeyName = "containerName",
    SegmentName = "containers",
    NamePattern = ""
  >;

  /** The location of the resource group to which the resource belongs. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  location?: string;

  /** Tags are a list of key-value pairs that describe the resource. These tags can be used in viewing and grouping this resource (across resource groups). A maximum of 15 tags can be provided for a resource. Each tag must have a key no greater than 128 characters and value no greater than 256 characters. For example, the default experience for a template type is set with \"defaultExperience\": \"Cassandra\". Current \"defaultExperience\" values also include \"Table\", \"Graph\", \"DocumentDB\", and \"MongoDB\". */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  tags?: Record<string>;

  /**
   * Identity for the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  identity?: ManagedServiceIdentity;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published SqlContainerGetResults tracked resource does not expose a PATCH operation."
@armResourceOperations
interface SqlContainerGetResultsOperationGroup {
  /**
   * Gets the SQL container under an existing Azure Cosmos DB database account.
   */
  getSqlContainer is ArmResourceRead<SqlContainerGetResults>;

  /**
   * Create or update an Azure Cosmos DB SQL container
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing PUT request payload for backward compatibility."
  createUpdateSqlContainer is Azure.ResourceManager.Legacy.CreateOrUpdateAsync<
    SqlContainerGetResults,
    Request = SqlContainerCreateUpdateParameters,
    Response =
      | ArmResourceUpdatedResponse<SqlContainerGetResults>
      | ArmAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders<FinalResult = SqlContainerGetResults> &
          Azure.Core.Foundations.RetryAfterHeader>
  >;

  /**
   * Deletes an existing Azure Cosmos DB SQL container.
   */
  deleteSqlContainer is ArmResourceDeleteWithoutOkAsync<
    SqlContainerGetResults,
    Response =
      | NoContentResponse
      | ArmAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders>
  >;

  /**
   * Lists the SQL container under an existing Azure Cosmos DB database account.
   */
  listSqlContainers is ArmResourceListByParent<
    SqlContainerGetResults,
    Response = ArmResponse<SqlContainerListResult>
  >;

  /**
   * Merges the partitions of a SQL Container
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @added(Versions.v2026_09_01_preview)
  @removed(Versions.v2026_07_15)
  @added(Versions.v2026_04_01_preview)
  @action("partitionMerge")
  listSqlContainerPartitionMerge is ArmResourceActionAsyncBase<
    SqlContainerGetResults,
    MergeParameters,
    Response =
      | ArmResponse<PhysicalPartitionStorageInfoCollection>
      | ArmAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders<FinalResult = PhysicalPartitionStorageInfoCollection>>,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<SqlContainerGetResults>,
    Error = CloudError
  >;

  /**
   * Retrieves continuous backup information for a container resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  retrieveContinuousBackupInformation is ArmResourceActionAsync<
    SqlContainerGetResults,
    ContinuousBackupRestoreLocation,
    BackupInformation,
    Error = CloudError
  >;
}

@@doc(SqlContainerGetResults.name, "Cosmos DB container name.");
@@doc(
  SqlContainerGetResults.properties,
  "The properties of an Azure Cosmos DB container"
);
@@doc(
  SqlContainerGetResultsOperationGroup.createUpdateSqlContainer::parameters.resource,
  "The parameters to provide for the current SQL container."
);
@@doc(
  SqlContainerGetResultsOperationGroup.listSqlContainerPartitionMerge::parameters.body,
  "The parameters for the merge operation."
);
@@doc(
  SqlContainerGetResultsOperationGroup.retrieveContinuousBackupInformation::parameters.body,
  "The name of the continuous backup restore location."
);
@@visibility(
  SqlContainerGetResults.location,
  Lifecycle.Read,
  Lifecycle.Create,
  Lifecycle.Update
);
