import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./DatabaseAccountGetResults.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.DocumentDB;
/**
 * A Cosmos DB Data Transfer Job
 */
@added(Versions.v2026_09_01_preview)
@removed(Versions.v2026_07_15)
@parentResource(DatabaseAccountGetResults)
@added(Versions.v2026_04_01_preview)
model DataTransferJobGetResults
  is Azure.ResourceManager.ProxyResource<DataTransferJobProperties> {
  ...ResourceNameParameter<
    Resource = DataTransferJobGetResults,
    KeyName = "jobName",
    SegmentName = "dataTransferJobs",
    NamePattern = "^[a-zA-Z0-9]+(-[a-zA-Z0-9]+)*$"
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@added(Versions.v2026_09_01_preview)
@removed(Versions.v2026_07_15)
@added(Versions.v2026_04_01_preview)
@armResourceOperations
interface DataTransferJobs {
  /**
   * Get a Data Transfer Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<DataTransferJobGetResults, Error = CloudError>;

  /**
   * Creates a Data Transfer Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing PUT request payload for backward compatibility."
  create is Azure.ResourceManager.Legacy.CreateOrUpdateSync<
    DataTransferJobGetResults,
    Request = CreateJobRequest,
    Response = ArmResourceUpdatedResponse<DataTransferJobGetResults>,
    Error = CloudError
  >;

  /**
   * Get a list of Data Transfer jobs.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByDatabaseAccount is ArmResourceListByParent<
    DataTransferJobGetResults,
    Response = ArmResponse<DataTransferJobFeedResults>,
    Error = CloudError
  >;

  /**
   * Pause a Data Transfer Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  pause is ArmResourceActionSync<
    DataTransferJobGetResults,
    void,
    ArmResponse<DataTransferJobGetResults>,
    Error = CloudError
  >;

  /**
   * Resumes a Data Transfer Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  resume is ArmResourceActionSync<
    DataTransferJobGetResults,
    void,
    ArmResponse<DataTransferJobGetResults>,
    Error = CloudError
  >;

  /**
   * Cancels a Data Transfer Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  cancel is ArmResourceActionSync<
    DataTransferJobGetResults,
    void,
    ArmResponse<DataTransferJobGetResults>,
    Error = CloudError
  >;

  /**
   * Completes a Data Transfer Online Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  complete is ArmResourceActionSync<
    DataTransferJobGetResults,
    void,
    ArmResponse<DataTransferJobGetResults>,
    Error = CloudError
  >;
}

@@doc(DataTransferJobGetResults.name, "Name of the Data Transfer Job");
@@doc(
  DataTransferJobGetResults.properties,
  "The properties of a DataTransfer Job"
);
@@doc(DataTransferJobs.create::parameters.resource, "");
