import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using Azure.ResourceManager.Foundations;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.App;
/**
 * Container App Job
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published Job resource does not expose the standard ARM LIST operation."
model Job is Azure.ResourceManager.TrackedResource<JobProperties> {
  ...ResourceNameParameter<
    Resource = Job,
    KeyName = "jobName",
    SegmentName = "jobs",
    NamePattern = "^[-\\w\\._\\(\\)]+$"
  >;

  /**
   * The complex type of the extended location.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @removed(Versions.v2026_01_01)
  @added(Versions.v2026_03_02_preview)
  @removed(Versions.v2026_07_01)
  extendedLocation?: ExtendedLocation;

  ...Azure.ResourceManager.ManagedServiceIdentityProperty;
}

alias JobDetectorPropertyOps = Azure.ResourceManager.Legacy.LegacyOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;
    ...Azure.ResourceManager.Legacy.Provider;

    /** Job Name */
    @path
    @segment("jobs")
    @key
    @pattern("^[-\\w\\._\\(\\)]+$")
    jobName: string;
  },
  {
    /** Proxy API Name for Container App Job. */
    @path
    @segment("detectorProperties")
    @key
    @pattern("^[-\\w\\._]+$")
    apiName: string;
  },
  ErrorType = DefaultErrorResponse,
  ResourceName = "ContainerAppJobDetectorProperty"
>;

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published Job tracked resource does not expose a PATCH/PUT operation."
@armResourceOperations(#{ omitTags: true })
interface Jobs {
  /**
   * Get the properties of a Container Apps Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @tag("Jobs")
  @summary("Get the properties of a Container Apps Job.")
  get is ArmResourceRead<Job, Error = DefaultErrorResponse>;

  /**
   * Create or Update a Container Apps Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @tag("Jobs")
  @summary("Create or Update a Container Apps Job.")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    Job,
    Error = DefaultErrorResponse
  >;

  /**
   * Patches a Container Apps Job using JSON Merge Patch
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @tag("Jobs")
  @patch(#{ implicitOptionality: false })
  @summary("Update properties of a Container Apps Job")
  update is ArmCustomPatchAsync<
    Job,
    PatchModel = JobPatchProperties,
    Error = DefaultErrorResponse
  >;

  /**
   * Delete a Container Apps Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Jobs")
  @summary("Delete a Container Apps Job.")
  delete is ArmResourceDeleteWithoutOkAsync<
    Job,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = DefaultErrorResponse
  >;

  /**
   * Get the Container Apps Jobs in a given resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @tag("Jobs")
  @summary("Get the Container Apps Jobs in a given resource group.")
  listByResourceGroup is ArmResourceListByParent<
    Job,
    Response = ArmResponse<JobsCollection>,
    Error = DefaultErrorResponse
  >;

  /**
   * Get the Container Apps Jobs in a given subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @tag("Jobs")
  @summary("Get the Container Apps Jobs in a given subscription.")
  listBySubscription is ArmListBySubscription<
    Job,
    Response = ArmResponse<JobsCollection>,
    Error = DefaultErrorResponse
  >;

  /**
   * Start a Container Apps Job
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @tag("Jobs")
  @summary("Start a Container Apps Job")
  start is ArmResourceActionAsyncBase<
    Job,
    JobExecutionTemplate,
    | ArmResponse<JobExecutionBase>
    | ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = JobExecutionBase> &
        Azure.Core.Foundations.RetryAfterHeader>,
    DefaultBaseParameters<Job>,
    OptionalRequestBody = true,
    Error = DefaultErrorResponse
  >;

  /**
   * Terminates execution of a running container apps job
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @tag("Jobs")
  @action("stop")
  @summary("Terminates execution of a running container apps job")
  stopMultipleExecutions is ArmResourceActionAsyncBase<
    Job,
    void,
    | ArmResponse<ContainerAppJobExecutions>
    | ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = ContainerAppJobExecutions> &
        Azure.Core.Foundations.RetryAfterHeader>,
    DefaultBaseParameters<Job>,
    Error = DefaultErrorResponse
  >;

  /**
   * List secrets for a container apps job
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @tag("Jobs")
  @summary("List secrets for a container apps job")
  listSecrets is ArmResourceActionSync<
    Job,
    void,
    ArmResponse<JobSecretsCollection>,
    Error = DefaultErrorResponse
  >;

  /**
   * Resumes execution for a suspended Container Apps job.
   */
  @tag("Jobs")
  @summary("Resumes a suspended job")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  @removed(Versions.v2026_01_01)
  @added(Versions.v2026_03_02_preview)
  resume is ArmResourceActionAsyncBase<
    Job,
    void,
    | ArmResponse<Job>
    | ArmAcceptedLroResponse<LroHeaders = ArmAsyncOperationHeader<FinalResult = Job> &
        ArmLroLocationHeader<FinalResult = Job> &
        Azure.Core.Foundations.RetryAfterHeader>,
    DefaultBaseParameters<Job>
  >;

  /**
   * Suspends execution for a running Container Apps job.
   */
  @tag("Jobs")
  @summary("Suspends a job")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  @removed(Versions.v2026_01_01)
  @added(Versions.v2026_03_02_preview)
  suspend is ArmResourceActionAsyncBase<
    Job,
    void,
    | ArmResponse<Job>
    | ArmAcceptedLroResponse<LroHeaders = ArmAsyncOperationHeader<FinalResult = Job> &
        ArmLroLocationHeader<FinalResult = Job> &
        Azure.Core.Foundations.RetryAfterHeader>,
    DefaultBaseParameters<Job>
  >;

  /**
   * Get details of a single job execution
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Jobs")
  @operationId("JobExecution")
  @summary("Get details of a single job execution")
  jobExecution is ArmResourceRead<JobExecution, Error = DefaultErrorResponse>;

  /**
   * Get a Container Apps Job's executions
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @tag("Jobs")
  @summary("Get a Container Apps Job's executions")
  list is ArmResourceListByParent<
    JobExecution,
    Parameters = {
      /**
       * The filter to apply on the operation.
       */
      @query("$filter")
      $filter?: string;
    },
    Response = ArmResponse<ContainerAppJobExecutions>,
    Error = DefaultErrorResponse
  >;

  /**
   * Terminates execution of a running container apps job
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @tag("Jobs")
  @action("stop")
  @summary("Terminates execution of a running container apps job")
  stopExecution is ArmResourceActionAsyncBase<
    JobExecution,
    void,
    | OkResponse
    | ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader &
        Azure.Core.Foundations.RetryAfterHeader>,
    DefaultBaseParameters<Job>,
    Error = DefaultErrorResponse
  >;

  /**
   * Get the properties for a given Container App Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @tag("Jobs")
  @tag("Diagnostics")
  @summary("Get the properties of a Container App Job.")
  proxyGet is JobDetectorPropertyOps.Read<Job, Response = ArmResponse<Job>>;

  /**
   * Get the list of diagnostics for a Container App Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @tag("Jobs")
  @tag("Diagnostics")
  @summary("Get the list of diagnostics for a given Container App Job.")
  listDetectors is JobsDiagnosticsDetectorOps.List<
    Diagnostics,
    Response = ArmResponse<DiagnosticsCollection>
  >;

  /**
   * Get the diagnostics data for a Container App Job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @tag("Jobs")
  @tag("Diagnostics")
  @summary("Get the diagnostics data for a given Container App Job.")
  getDetector is JobsDiagnosticsDetectorOps.Read<
    Diagnostics,
    Response = ArmResponse<Diagnostics>
  >;
}

@@doc(Job.name, "Job Name");
@@doc(Job.properties, "Container Apps Job resource specific properties.");
@@doc(
  Jobs.createOrUpdate::parameters.resource,
  "Properties used to create a container apps job"
);
@@doc(
  Jobs.update::parameters.properties,
  "Properties used to create a container apps job"
);
@@doc(Jobs.start::parameters.body, "Properties used to start a job execution.");
