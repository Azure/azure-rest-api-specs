import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Automation;
/**
 * Definition of the automation account type.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published AutomationAccount resource does not expose the standard ARM LIST operation."
model AutomationAccount
  is Azure.ResourceManager.TrackedResource<AutomationAccountProperties> {
  ...ResourceNameParameter<
    Resource = AutomationAccount,
    KeyName = "automationAccountName",
    SegmentName = "automationAccounts",
    NamePattern = ""
  >;

  /**
   * Gets or sets the etag of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "Keep the existing identity property to keep the swagger compatibility."
  etag?: string;

  /**
   * Identity for the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "Keep the existing identity property to keep the swagger compatibility."
  identity?: Identity;
}

alias SoftwareUpdateConfigurationMachineRunIdParameter = {
  /**
   * The Id of the software update configuration machine run.
   */
  #suppress "@azure-tools/typespec-azure-core/no-format" "Preserve the existing Swagger uuid format for this path parameter while C# maps it to Guid."
  @path
  @segment("softwareUpdateConfigurationMachineRuns")
  @format("uuid")
  softwareUpdateConfigurationMachineRunId: string;
};

alias SoftwareUpdateConfigurationRunIdParameter = {
  /**
   * The Id of the software update configuration run.
   */
  #suppress "@azure-tools/typespec-azure-core/no-format" "Preserve the existing Swagger uuid format for this path parameter while C# maps it to Guid."
  @path
  @segment("softwareUpdateConfigurationRuns")
  @format("uuid")
  softwareUpdateConfigurationRunId: string;
};

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published AutomationAccount tracked resource does not expose a PATCH/PUT operation."
@armResourceOperations(#{ omitTags: true })
interface AutomationAccounts {
  /**
   * Get information about an Automation Account.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("AutomationAccount")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/automationaccountoperations")
  get is ArmResourceRead<AutomationAccount>;

  /**
   * Create or update automation account.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing PUT request payload for backward compatibility."
  @tag("AutomationAccount")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/automationaccountoperations")
  createOrUpdate is Azure.ResourceManager.Legacy.CreateOrUpdateSync<
    AutomationAccount,
    Request = AutomationAccountCreateOrUpdateParameters
  >;

  /**
   * Update an automation account.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("AutomationAccount")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/automationaccountoperations")
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchSync<
    AutomationAccount,
    PatchModel = AutomationAccountUpdateParameters
  >;

  /**
   * Delete an automation account.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("AutomationAccount")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/automationaccountoperations")
  delete is ArmResourceDeleteSync<AutomationAccount>;

  /**
   * Retrieve a list of accounts within a given resource group.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("AutomationAccount")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/automationaccountoperations")
  listByResourceGroup is ArmResourceListByParent<AutomationAccount>;

  /**
   * Retrieve a list of accounts within a given subscription.
   */
  @summary("Lists the Automation Accounts within an Azure subscription.")
  @tag("AutomationAccount")
  list is ArmListBySubscription<AutomationAccount>;

  /**
   * Retrieve counts for Dsc Nodes.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing resource response contract for backward compatibility."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-resource-name-conflict" "Back compat: Preserve the existing logical resource name to avoid changing generated SDK resource and collection names."
  @tag("NodeCountInformation")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/nodecounts")
  @get
  nodeCountInformationGet is ArmResourceRead<
    AutomationAccount,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<AutomationAccount>,
    Response = ArmResponse<NodeCounts>,
    Parameters = {
      /**
       * The type of counts to retrieve
       */
      @path
      @segment("nodecounts")
      countType: CountType;
    }
  >;

  /**
   * Get all software update configurations for the account.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Software Update Configuration")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/softwareupdateconfigurationoperations")
  @get
  @action("softwareUpdateConfigurations")
  softwareUpdateConfigurationsList is ArmResourceActionSync<
    AutomationAccount,
    void,
    ArmResponse<softwareUpdateConfigurationListResult>,
    Parameters = {
      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;

      /**
       * The filter to apply on the operation.
       */
      @query("$filter")
      $filter?: string;
    }
  >;

  /**
   * Gets the private link resources that need to be created for Automation account.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/private-link-resource-schema" "Back compat: Published Automation privateLinkResources response schema omits standard private link properties."
  @tag("PrivateLinkResources")
  @list
  @get
  @action("privateLinkResources")
  automation is ArmResourceActionSync<
    AutomationAccount,
    void,
    ArmResponse<PrivateLinkResourceListResult>
  >;

  /**
   * Retrieve the automation agent registration information.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("AgentRegistrationInformation")
  @get
  @action("agentRegistrationInformation")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/agentregistrationoperations")
  agentRegistrationInformationGet is ArmResourceActionSync<
    AutomationAccount,
    void,
    ArmResponse<AgentRegistration>
  >;

  /**
   * Regenerate a primary or secondary agent registration key
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("AgentRegistrationInformation")
  @action("agentRegistrationInformation/regenerateKey")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/agentregistrationoperations")
  regenerateKey is ArmResourceActionSync<
    AutomationAccount,
    AgentRegistrationRegenerateKeyParameter,
    ArmResponse<AgentRegistration>
  >;

  /**
   * Retrieve the deleted runbooks for an automation account.
   */
  @tag("ListDeletedRunbooks")
  @list
  listDeletedRunbooks is ArmResourceActionSync<
    AutomationAccount,
    void,
    ArmResponse<DeletedRunbookListResult>
  >;

  /**
   * Retrieve the statistics for the account.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Statistics")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/statisticsoperations")
  @list
  @get
  @action("statistics")
  listByAutomationAccount is ArmResourceActionSync<
    AutomationAccount,
    void,
    ArmResponse<StatisticsListResult>,
    Parameters = {
      /**
       * The filter to apply on the operation.
       */
      @query("$filter")
      $filter?: string;
    }
  >;

  /**
   * Retrieve the usage for the account id.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Usages")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/usageoperations")
  @list
  @get
  @action("usages")
  usagesListByAutomationAccount is ArmResourceActionSync<
    AutomationAccount,
    void,
    ArmResponse<UsageListResult>
  >;

  /**
   * Retrieve the automation keys for an account.
   */
  @tag("ListKeys")
  @action("listKeys")
  keysListByAutomationAccount is ArmResourceActionSync<
    AutomationAccount,
    void,
    ArmResponse<KeyListResult>
  >;

  /**
   * Retrieve a list of jobs.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Job")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/joboperations")
  @list
  @get
  @action("jobs")
  jobListByAutomationAccount is ArmResourceActionSync<
    AutomationAccount,
    void,
    ArmResponse<JobListResultV2>,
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

  /**
   * Retrieve the linked workspace for the account id.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("LinkedWorkspace")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/linkedworkspaceoperations")
  @get
  @action("linkedWorkspace")
  linkedWorkspaceGet is ArmResourceActionSync<
    AutomationAccount,
    void,
    ArmResponse<LinkedWorkspace>
  >;

  /**
   * Retrieve a list of fields of a given type across all accessible modules.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ObjectDataTypes")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/objectdatatypeoperations")
  @list
  @get
  @action("fields")
  listFieldsByType is ArmResourceRead<
    AutomationAccount,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<AutomationAccount>,
    Response = ArmResponse<TypeFieldListResult>,
    Parameters = {
      /**
       * The name of type.
       */
      @path
      @segment("objectDataTypes")
      typeName: string;
    }
  >;

  /**
   * Post operation to serialize or deserialize GraphRunbookContent
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Operations")
  @operationId("convertGraphRunbookContent")
  convertGraphRunbookContent is ArmResourceActionSync<
    AutomationAccount,
    GraphicalRunbookContent,
    ArmResponse<GraphicalRunbookContent>
  >;

  /**
   * Get a single software update configuration machine run by Id.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing resource response contract for backward compatibility."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-resource-name-conflict" "Back compat: Preserve the existing logical resource name to avoid changing generated SDK resource and collection names."
  @tag("Software Update Configuration Machine Run")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/softwareupdateconfigurationoperations")
  @get
  getById is ArmResourceRead<
    AutomationAccount,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<AutomationAccount>,
    Response = ArmResponse<softwareUpdateConfigurationMachineRun>,
    Parameters = SoftwareUpdateConfigurationMachineRunIdParameter & {
      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;
    }
  >;

  /**
   * Return list of software update configuration machine runs
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Software Update Configuration Machine Run")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/softwareupdateconfigurationoperations")
  @get
  @action("softwareUpdateConfigurationMachineRuns")
  softwareUpdateConfigurationMachineRunsList is ArmResourceActionSync<
    AutomationAccount,
    void,
    ArmResponse<softwareUpdateConfigurationMachineRunListResult>,
    Parameters = {
      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;

      /**
       * The filter to apply on the operation. You can use the following filters: 'properties/osType', 'properties/status', 'properties/startTime', and 'properties/softwareUpdateConfiguration/name'
       */
      @query("$filter")
      $filter?: string;

      /**
       * number of entries you skip before returning results
       */
      @query("$skip")
      $skip?: string;

      /**
       * Maximum number of entries returned in the results collection
       */
      @query("$top")
      $top?: string;
    }
  >;

  /**
   * Get a single software update configuration Run by Id.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing resource response contract for backward compatibility."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-resource-name-conflict" "Back compat: Preserve the existing logical resource name to avoid changing generated SDK resource and collection names."
  @tag("Software Update Configuration Run")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/softwareupdateconfigurationrunoperations")
  @get
  softwareUpdateConfigurationRunsGetById is ArmResourceRead<
    AutomationAccount,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<AutomationAccount>,
    Response = ArmResponse<softwareUpdateConfigurationRun>,
    Parameters = SoftwareUpdateConfigurationRunIdParameter & {
      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;
    }
  >;

  /**
   * Return list of software update configuration runs
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Software Update Configuration Run")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/softwareupdateconfigurationoperations")
  @get
  @action("softwareUpdateConfigurationRuns")
  softwareUpdateConfigurationRunsList is ArmResourceActionSync<
    AutomationAccount,
    void,
    ArmResponse<softwareUpdateConfigurationRunListResult>,
    Parameters = {
      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;

      /**
       * The filter to apply on the operation. You can use the following filters: 'properties/osType', 'properties/status', 'properties/startTime', and 'properties/softwareUpdateConfiguration/name'
       */
      @query("$filter")
      $filter?: string;

      /**
       * Number of entries you skip before returning results
       */
      @query("$skip")
      $skip?: string;

      /**
       * Maximum number of entries returned in the results collection
       */
      @query("$top")
      $top?: string;
    }
  >;

  /**
   * Generates a Uri for use in creating a webhook.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Webhook")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/webhookoperations")
  @action("webhooks/generateUri")
  generateUri is ArmResourceActionSync<
    AutomationAccount,
    void,
    ArmResponse<string>
  >;
}

@@doc(AutomationAccount.name, "The name of the automation account.");
@@doc(
  AutomationAccount.properties,
  "Gets or sets the automation account properties."
);
@@doc(
  AutomationAccounts.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update automation account."
);
@@doc(
  AutomationAccounts.update::parameters.properties,
  "Parameters supplied to the update automation account."
);
@@doc(
  AutomationAccounts.regenerateKey::parameters.body,
  "The name of the agent registration key to be regenerated"
);
@@doc(
  AutomationAccounts.convertGraphRunbookContent::parameters.body,
  "Input data describing the graphical runbook."
);
