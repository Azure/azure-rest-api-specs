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
 * A Cosmos DB Copy Job
 */
@added(Versions.v2026_09_01_preview)
@removed(Versions.v2026_07_15)
@parentResource(DatabaseAccountGetResults)
@added(Versions.v2026_04_01_preview)
model CopyJobGetResults is Azure.ResourceManager.ProxyResource<
  CopyJobProperties,
  false
> {
  ...ResourceNameParameter<
    Resource = CopyJobGetResults,
    KeyName = "jobName",
    SegmentName = "copyJobs",
    NamePattern = "^[a-zA-Z0-9]+(-[a-zA-Z0-9]+)*$"
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@added(Versions.v2026_09_01_preview)
@removed(Versions.v2026_07_15)
@added(Versions.v2026_04_01_preview)
@armResourceOperations(#{ omitTags: true })
interface CopyJobs {
  /**
   * Get a Copy Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<CopyJobGetResults, Error = CloudError>;

  /**
   * Creates a Copy Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  create is ArmResourceCreateOrReplaceSync<
    CopyJobGetResults,
    Error = CloudError
  >;

  /**
   * Get a list of Copy jobs.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByDatabaseAccount is ArmResourceListByParent<
    CopyJobGetResults,
    Response = ArmResponse<CopyJobFeedResults>,
    Error = CloudError
  >;

  /**
   * Pause a Copy Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  pause is ArmResourceActionSync<
    CopyJobGetResults,
    void,
    ArmResponse<CopyJobGetResults>,
    Error = CloudError
  >;

  /**
   * Resumes a Copy Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  resume is ArmResourceActionSync<
    CopyJobGetResults,
    void,
    ArmResponse<CopyJobGetResults>,
    Error = CloudError
  >;

  /**
   * Cancels a Copy Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  cancel is ArmResourceActionSync<
    CopyJobGetResults,
    void,
    ArmResponse<CopyJobGetResults>,
    Error = CloudError
  >;

  /**
   * Completes an Online Copy Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  complete is ArmResourceActionSync<
    CopyJobGetResults,
    void,
    ArmResponse<CopyJobGetResults>,
    Error = CloudError
  >;
}

@@doc(CopyJobGetResults.name, "Name of the Copy Job");
@@doc(CopyJobGetResults.properties, "The properties of a Copy Job");
@@doc(CopyJobs.create::parameters.resource, "");
