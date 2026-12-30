import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./AutomationAccount.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Automation;
/**
 * Definition of the job.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published Job resource does not expose the standard ARM LIST operation."
@parentResource(AutomationAccount)
model Job is Azure.ResourceManager.ProxyResource<JobProperties> {
  ...ResourceNameParameter<
    Resource = Job,
    KeyName = "jobName",
    SegmentName = "jobs",
    NamePattern = ""
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations(#{ omitTags: true })
interface Jobs {
  /**
   * Retrieve the job identified by job name.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Job")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/joboperations")
  get is ArmResourceRead<
    Job,
    Parameters = {
      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;
    }
  >;

  /**
   * Create a job of the runbook.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing PUT request payload for backward compatibility."
  @tag("Job")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/joboperations")
  create is Azure.ResourceManager.Legacy.CreateOrUpdateSync<
    Job,
    Request = JobCreateParameters,
    Parameters = {
      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;
    },
    Response = ArmResourceCreatedSyncResponse<Job>
  >;

  /**
   * Retrieve the job output identified by job name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Job")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/joboperations")
  @get
  @action("output")
  getOutput is ArmResourceActionSync<
    Job,
    void,
    {
      @header("Content-Type")
      contentType: "text/plain";

      @doc("The job output.")
      @bodyRoot
      body: string;
    },
    Parameters = {
      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;
    }
  >;

  /**
   * Retrieve the runbook content of the job identified by job name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Job")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/joboperations")
  @get
  @action("runbookContent")
  getRunbookContent is ArmResourceActionSync<
    Job,
    void,
    {
      @header("Content-Type")
      contentType: "text/powershell";

      @doc("The runbook content.")
      @bodyRoot
      body: string;
    },
    Parameters = {
      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;
    }
  >;

  /**
   * Suspend the job identified by job name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: The published job suspend operation returns HTTP 200 without a response body."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Job")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/joboperations")
  suspend is ArmResourceActionSync<
    Job,
    void,
    OkResponse,
    Parameters = {
      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;
    }
  >;

  /**
   * Stop the job identified by jobName.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: The published job stop operation returns HTTP 200 without a response body."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Job")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/joboperations")
  stop is ArmResourceActionSync<
    Job,
    void,
    OkResponse,
    Parameters = {
      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;
    }
  >;

  /**
   * Resume the job identified by jobName.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: The published job resume operation returns HTTP 200 without a response body."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Job")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/joboperations")
  resume is ArmResourceActionSync<
    Job,
    void,
    OkResponse,
    Parameters = {
      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;
    }
  >;

  /**
   * Retrieve the job stream identified by job stream id.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing resource response contract for backward compatibility."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-resource-name-conflict" "Back compat: Preserve the existing logical resource name to avoid changing generated SDK resource and collection names."
  @tag("JobStream")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/jobstreamoperations")
  @get
  jobStreamGet is ArmResourceRead<
    Job,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<Job>,
    Response = ArmResponse<JobStream>,
    Parameters = {
      /**
       * The job stream id.
       */
      @path
      @segment("streams")
      jobStreamId: string;

      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;
    }
  >;

  /**
   * Retrieve a list of jobs streams identified by job name.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("JobStream")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/jobstreamoperations")
  @list
  @get
  @action("streams")
  listByJob is ArmResourceActionSync<
    Job,
    void,
    ArmResponse<JobStreamListResult>,
    Parameters = {
      /**
       * The filter to apply on the operation.
       */
      @query("$filter")
      $filter?: string;

      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;
    }
  >;
}

@@doc(Job.name, "The job name.");
@@doc(Job.properties, "The properties of the job.");
@@doc(
  Jobs.create::parameters.resource,
  "The parameters supplied to the create job operation."
);
