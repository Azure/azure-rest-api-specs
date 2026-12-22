import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./AutomationAccount.tsp";
import "./legacy.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Automation;

/**
 * Definition of the runbook type.
 */
@parentResource(AutomationAccount)
model Runbook is Azure.ResourceManager.TrackedResource<RunbookProperties> {
  ...ResourceNameParameter<
    Resource = Runbook,
    KeyName = "runbookName",
    SegmentName = "runbooks",
    NamePattern = "^[a-zA-Z][a-zA-Z-_0-9]*$"
  >;

  /**
   * Gets or sets the etag of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  etag?: string;
}

alias RunbookOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;
  },
  {
    ...KeysOf<Runbook>;
  },
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Automation/automationAccounts/{automationAccountName}/runbooks/{runbookName}",
  }
>;

@armResourceOperations(#{ allowStaticRoutes: true, omitTags: true })
interface Runbooks {
  /**
   * Retrieve the runbook identified by runbook name.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Runbook")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/runbookoperations")
  get is ArmResourceRead<Runbook>;

  /**
   * Create the runbook identified by runbook name.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing PUT request payload for backward compatibility."
  @tag("Runbook")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/runbookoperations")
  createOrUpdate is Azure.ResourceManager.Legacy.CreateOrUpdateSync<
    Runbook,
    Request = RunbookCreateOrUpdateParameters
  >;

  /**
   * Update the runbook identified by runbook name.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Runbook")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/runbookoperations")
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchSync<Runbook, PatchModel = RunbookUpdateParameters>;

  /**
   * Delete the runbook by name.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Runbook")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/runbookoperations")
  delete is ArmResourceDeleteSync<Runbook>;

  /**
   * Retrieve a list of runbooks.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Runbook")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/runbookoperations")
  listByAutomationAccount is ArmResourceListByParent<Runbook>;

  /**
   * Retrieve the content of runbook draft identified by runbook name.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("RunbookDraft")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/runbookdraftoperations")
  @get
  @action("draft/content")
  getContent is ArmResourceActionSync<
    Runbook,
    void,
    {
      @header("Content-Type")
      contentType: "text/plain";

      #suppress "@azure-tools/typespec-azure-core/known-encoding" "Temporary fix."
      @bodyRoot
      body: string;
    }
  >;

  /**
   * Replaces the runbook draft content.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-action-verb"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-interface"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: replacing runbook draft content uses the existing draft/content PUT path."
  @tag("RunbookDraft")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/runbookdraftoperations")
  @put
  @action("draft/content")
  replaceContent is ArmResourceActionAsyncCustom<
    Runbook,
    {
      /**
       * The content type of the runbook draft content.
       */
      @header("Content-Type")
      contentType: "text/plain";

      #suppress "@azure-tools/typespec-azure-resource-manager/use-model-request-body" "Back compat: Existing replaceContent.runbookContent retains its request-body shape; preserve wire compatibility."
      @doc("The runbook draft content.")
      @bodyRoot
      runbookContent: string;
    },
    ArmAcceptedLroResponse<LroHeaders = ArmAsyncOperationHeader<FinalResult = void> &
      Azure.Core.Foundations.RetryAfterHeader & {
        @header("Location")
        location: string;
      }>,
    BaseParameters = Foundations.DefaultBaseParameters<Runbook>
  >;

  /**
   * Retrieve the runbook draft identified by runbook name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("RunbookDraft")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/runbookdraftoperations")
  @get
  @action("draft")
  runbookDraftGet is ArmResourceActionSync<
    Runbook,
    void,
    ArmResponse<RunbookDraft>
  >;

  /**
   * Undo draft edit to last known published state identified by runbook name.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("RunbookDraft")
  @action("draft/undoEdit")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/runbookdraftoperations")
  undoEdit is ArmResourceActionSync<
    Runbook,
    void,
    ArmResponse<RunbookDraftUndoEditResult>
  >;

  /**
   * Publish runbook draft.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Runbook")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/runbookdraftoperations")
  publish is ArmResourceActionAsyncBase<
    Runbook,
    void,
    ArmAcceptedLroResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<Runbook>
  >;

  /**
   * Retrieve the content of runbook identified by runbook name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Runbook")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/runbookoperations")
  @get
  @action("content")
  runbookGetContent is ArmResourceActionSync<
    Runbook,
    void,
    {
      @header("Content-Type")
      contentType: "text/plain";

      @bodyRoot
      body: string;
    }
  >;

  /**
   * Retrieve a test job stream of the test job identified by runbook name and stream id.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("TestJobStream")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/jobstreamoperations")
  @get
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Automation/automationAccounts/{automationAccountName}/runbooks/{runbookName}/draft/testJob/streams/{jobStreamId}")
  testJobStreamsGet is RunbookOps.ActionSync<
    Runbook,
    Request = void,
    Response = ArmResponse<JobStream>,
    Parameters = {
      /**
       * The job stream id.
       */
      @path
      jobStreamId: string;
    }
  >;

  /**
   * Retrieve a list of test job streams identified by runbook name.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("TestJobStream")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/jobstreamoperations")
  @list
  @get
  @action("draft/testJob/streams")
  listByTestJob is ArmResourceActionSync<
    Runbook,
    void,
    ArmResponse<JobStreamListResult>,
    Parameters = {
      /**
       * The filter to apply on the operation.
       */
      @query("$filter")
      $filter?: string;
    }
  >;

  /**
   * Create a test job of the runbook.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing resource response contract for backward compatibility."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: creating a runbook test job uses the existing draft/testJob PUT path."
  @tag("TestJob")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/testjoboperations")
  @put
  @action("draft/testJob")
  create is ArmResourceActionSync<
    Runbook,
    TestJobCreateParameters,
    ArmResourceCreatedSyncResponse<TestJob>
  >;

  /**
   * Retrieve the test job for the specified runbook.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("TestJob")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/testjoboperations")
  @get
  @action("draft/testJob")
  testJobGet is ArmResourceActionSync<Runbook, void, ArmResponse<TestJob>>;

  /**
   * Resume the test job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: The published test job resume operation returns HTTP 200 without a response body."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("TestJob")
  @action("draft/testJob/resume")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/testjoboperations")
  resume is ArmResourceActionSync<Runbook, void, OkResponse>;

  /**
   * Stop the test job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: The published test job stop operation returns HTTP 200 without a response body."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("TestJob")
  @action("draft/testJob/stop")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/testjoboperations")
  stop is ArmResourceActionSync<Runbook, void, OkResponse>;

  /**
   * Suspend the test job.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: The published test job suspend operation returns HTTP 200 without a response body."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("TestJob")
  @action("draft/testJob/suspend")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/testjoboperations")
  suspend is ArmResourceActionSync<Runbook, void, OkResponse>;
}

@@doc(Runbook.name, "The runbook name.");
@@doc(Runbook.properties, "Gets or sets the runbook properties.");
@@doc(
  Runbooks.createOrUpdate::parameters.resource,
  "The create or update parameters for runbook. Provide either content link for a published runbook or draft, not both."
);
@@doc(
  Runbooks.update::parameters.properties,
  "The update parameters for runbook."
);
@@doc(
  Runbooks.create::parameters.body,
  "The parameters supplied to the create test job operation."
);
