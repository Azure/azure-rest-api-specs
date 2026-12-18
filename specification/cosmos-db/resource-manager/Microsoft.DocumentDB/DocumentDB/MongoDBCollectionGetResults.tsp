import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./MongoDBDatabaseGetResults.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.DocumentDB;
/**
 * An Azure Cosmos DB MongoDB collection.
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@parentResource(MongoDBDatabaseGetResults)
model MongoDBCollectionGetResults
  is Azure.ResourceManager.ProxyResource<MongoDBCollectionGetProperties> {
  ...ResourceNameParameter<
    Resource = MongoDBCollectionGetResults,
    KeyName = "collectionName",
    SegmentName = "collections",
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

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published MongoDBCollectionGetResults tracked resource does not expose a PATCH operation."
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations
interface MongoDBCollectionGetResultsOperationGroup {
  /**
   * Gets the MongoDB collection under an existing Azure Cosmos DB database account.
   */
  getMongoDBCollection is ArmResourceRead<MongoDBCollectionGetResults>;

  /**
   * Create or update an Azure Cosmos DB MongoDB Collection
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing PUT request payload for backward compatibility."
  createUpdateMongoDBCollection is Azure.ResourceManager.Legacy.CreateOrUpdateAsync<
    MongoDBCollectionGetResults,
    Request = MongoDBCollectionCreateUpdateParameters,
    Response =
      | ArmResourceUpdatedResponse<MongoDBCollectionGetResults>
      | ArmAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders<FinalResult = MongoDBCollectionGetResults> &
          Azure.Core.Foundations.RetryAfterHeader>
  >;

  /**
   * Deletes an existing Azure Cosmos DB MongoDB Collection.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  deleteMongoDBCollection is ArmResourceDeleteWithoutOkAsync<
    MongoDBCollectionGetResults,
    Response =
      | ArmAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders>
      | NoContentResponse
  >;

  /**
   * Lists the MongoDB collection under an existing Azure Cosmos DB database account.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  listMongoDBCollections is ArmResourceListByParent<
    MongoDBCollectionGetResults,
    Response = ArmResponse<MongoDBCollectionListResult>
  >;

  /**
   * Merges the partitions of a MongoDB Collection
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @added(Versions.v2026_09_01_preview)
  @removed(Versions.v2026_07_15)
  @added(Versions.v2026_04_01_preview)
  @action("partitionMerge")
  listMongoDBCollectionPartitionMerge is ArmResourceActionAsyncBase<
    MongoDBCollectionGetResults,
    MergeParameters,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<MongoDBCollectionGetResults>,
    Response =
      | ArmResponse<PhysicalPartitionStorageInfoCollection>
      | ArmAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders<FinalResult = PhysicalPartitionStorageInfoCollection> &
          Azure.Core.Foundations.RetryAfterHeader>,
    Error = CloudError
  >;

  /**
   * Retrieves continuous backup information for a Mongodb collection.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  retrieveContinuousBackupInformation is ArmResourceActionAsync<
    MongoDBCollectionGetResults,
    ContinuousBackupRestoreLocation,
    BackupInformation,
    Error = CloudError
  >;
}

@@doc(MongoDBCollectionGetResults.name, "Cosmos DB collection name.");
@@doc(
  MongoDBCollectionGetResults.properties,
  "The properties of an Azure Cosmos DB MongoDB collection"
);
@@doc(
  MongoDBCollectionGetResultsOperationGroup.createUpdateMongoDBCollection::parameters.resource,
  "The parameters to provide for the current MongoDB Collection."
);
@@doc(
  MongoDBCollectionGetResultsOperationGroup.listMongoDBCollectionPartitionMerge::parameters.body,
  "The parameters for the merge operation."
);
@@doc(
  MongoDBCollectionGetResultsOperationGroup.retrieveContinuousBackupInformation::parameters.body,
  "The name of the continuous backup restore location."
);
@@visibility(
  MongoDBCollectionGetResults.location,
  Lifecycle.Read,
  Lifecycle.Create,
  Lifecycle.Update
);
