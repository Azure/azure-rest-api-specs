// FIXME: Operations in this file are not detected as a resource operation, please confirm the conversion result manually

import "@azure-tools/typespec-azure-core";
import "@typespec/rest";
import "./models.tsp";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using TypeSpec.OpenAPI;

namespace Microsoft.HDInsight;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@tag("Regions")
interface LocationsOperationGroup {
  /**
   * Gets the capabilities for the specified location.
   */
  @autoRoute
  @get
  @action("capabilities")
  getCapabilities is ArmProviderActionSync<
    Response = ArmResponse<CapabilitiesResult>,
    Scope = SubscriptionActionScope,
    Parameters = LocationResourceParameter,
    Error = ErrorResponse
  >;
  /**
   * Lists the usages for the specified location.
   */
  @autoRoute
  @get
  @action("usages")
  listUsages is ArmProviderActionSync<
    Response = ArmResponse<UsagesListResult>,
    Scope = SubscriptionActionScope,
    Parameters = LocationResourceParameter,
    Error = ErrorResponse
  >;
  /**
   * Lists the billingSpecs for the specified subscription and location.
   */
  @autoRoute
  @get
  @action("billingSpecs")
  listBillingSpecs is ArmProviderActionSync<
    Response = BillingResponseListResult,
    Scope = SubscriptionActionScope,
    Parameters = LocationResourceParameter,
    Error = ErrorResponse
  >;
  /**
   * Get the async operation status.
   */
  @route("/subscriptions/{subscriptionId}/providers/Microsoft.HDInsight/locations/{location}/azureasyncoperations/{operationId}")
  @get
  getAzureAsyncOperationStatus(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...LocationResourceParameter,

    /**
     * The long running operation id.
     */
    @path
    operationId: string,
  ): ArmResponse<AsyncOperationResult> | ErrorResponse;

  /**
   * Check the cluster name is available or not.
   */
  @autoRoute
  checkNameAvailability is ArmProviderActionSync<
    Request = NameAvailabilityCheckRequestParameters,
    Response = NameAvailabilityCheckResult,
    Scope = SubscriptionActionScope,
    Parameters = LocationResourceParameter,
    Error = ErrorResponse
  >;
  /**
   * Validate the cluster create request spec is valid or not.
   */
  @autoRoute
  @action("validateCreateRequest")
  validateClusterCreateRequest is ArmProviderActionSync<
    Request = ClusterCreateRequestValidationParameters,
    Response = ClusterCreateValidationResult,
    Scope = SubscriptionActionScope,
    Parameters = LocationResourceParameter,
    Error = ErrorResponse
  >;
}

@armResourceOperations
interface Configurations {
  /**
   * Gets all configuration information for an HDI cluster.
   */
  @armResourceList(Cluster, "ClusterConfiguration")
  @action("configurations")
  list is ArmResourceActionSync<
    Cluster,
    void,
    ArmResponse<ClusterConfigurations>,
    Error = ErrorResponse
  >;

  /**
   * Configures the HTTP settings on the specified cluster. This API is deprecated, please use UpdateGatewaySettings in cluster endpoint instead.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #deprecated "This API is deprecated, please use UpdateGatewaySettings in cluster endpoint instead."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-model-request-body" "Back compat: Existing update retains its request-body shape; preserve wire compatibility."
  @armResourceCreateOrUpdate(Cluster, "ClusterConfiguration")
  @post
  update is Azure.ResourceManager.Legacy.CreateOrReplaceAsync<
    Cluster,
    ClusterConfiguration,
    Parameters = {
      /**
       * The name of the cluster configuration.
       */
      @path
      @segment("configurations")
      @key
      configurationName: string;
    },
    Response = OkResponse | NoContentResponse | ArmAcceptedLroResponse,
    Error = ErrorResponse
  >;

  /**
   * The configuration object for the specified cluster. This API is not recommended and might be removed in the future. Please consider using List configurations API instead.
   */
  @armResourceRead(Cluster, "ClusterConfiguration")
  get is ArmResourceRead<
    Cluster,
    Response = ArmResponse<ClusterConfiguration>,
    Parameters = {
      /**
       * The name of the cluster configuration.
       */
      @path
      @segment("configurations")
      @key
      configurationName: string;
    },
    Error = ErrorResponse
  >;
}

@armResourceOperations
interface Extensions {
  /**
   * Enables the Operations Management Suite (OMS) on the HDInsight cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @autoRoute
  @armResourceCreateOrUpdate(Cluster, "ClusterMonitoring")
  @put
  enableMonitoring(
    ...ResourceInstanceParameters<Cluster>,

    /**
     * The constant value for the cluster monitoring extension name.
     */
    @path
    @segment("extensions")
    @key
    extensionName: "clustermonitoring",

    /**
     * The Operations Management Suite (OMS) workspace parameters.
     */
    @body
    body: ClusterMonitoringRequest,
  ): OkResponse | ArmAcceptedLroResponse | ErrorResponse;

  /**
   * Gets the status of Operations Management Suite (OMS) on the HDInsight cluster.
   */
  @armResourceRead(Cluster, "ClusterMonitoring")
  getMonitoringStatus is ArmResourceRead<
    Cluster,
    Response = ArmResponse<ClusterMonitoringResponse>,
    Parameters = {
      /**
       * The constant value for the cluster monitoring extension name.
       */
      @path
      @segment("extensions")
      @key
      extensionName: "clustermonitoring";
    },
    Error = ErrorResponse
  >;

  /**
   * Disables the Operations Management Suite (OMS) on the HDInsight cluster.
   */
  @armResourceDelete(Cluster, "ClusterMonitoring")
  disableMonitoring is ArmResourceDeleteWithoutOkAsync<
    Cluster,
    Response = OkResponse | NoContentResponse | ArmAcceptedLroResponse,
    Parameters = {
      /**
       * The constant value for the cluster monitoring extension name.
       */
      @path
      @segment("extensions")
      @key
      extensionName: "clustermonitoring";
    },
    Error = ErrorResponse
  >;

  /**
   * Enables the Azure Monitor on the HDInsight cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @autoRoute
  @armResourceCreateOrUpdate(Cluster, "ClusterAzureMonitor")
  @put
  enableAzureMonitor(
    ...ResourceInstanceParameters<Cluster>,

    /**
     * The constant value for the Azure Monitor extension name.
     */
    @path
    @segment("extensions")
    @key
    extensionName: "azureMonitor",

    /**
     * The Log Analytics workspace parameters.
     */
    @body
    body: AzureMonitorRequest,
  ): OkResponse | ArmAcceptedLroResponse | ErrorResponse;

  /**
   * Gets the status of Azure Monitor on the HDInsight cluster.
   */
  @armResourceRead(Cluster, "ClusterAzureMonitor")
  getAzureMonitorStatus is ArmResourceRead<
    Cluster,
    Response = ArmResponse<AzureMonitorResponse>,
    Parameters = {
      /**
       * The constant value for the Azure Monitor extension name.
       */
      @path
      @segment("extensions")
      @key
      extensionName: "azureMonitor";
    },
    Error = ErrorResponse
  >;

  /**
   * Disables the Azure Monitor on the HDInsight cluster.
   */
  @armResourceDelete(Cluster, "ClusterAzureMonitor")
  disableAzureMonitor is ArmResourceDeleteWithoutOkAsync<
    Cluster,
    Response = OkResponse | NoContentResponse | ArmAcceptedLroResponse,
    Parameters = {
      /**
       * The constant value for the Azure Monitor extension name.
       */
      @path
      @segment("extensions")
      @key
      extensionName: "azureMonitor";
    },
    Error = ErrorResponse
  >;

  /**
   * Enables the Azure Monitor Agent on the HDInsight cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @autoRoute
  @armResourceCreateOrUpdate(Cluster, "ClusterAzureMonitorAgent")
  @put
  enableAzureMonitorAgent(
    ...ResourceInstanceParameters<Cluster>,

    /**
     * The constant value for the Azure Monitor Agent extension name.
     */
    @path
    @segment("extensions")
    @key
    extensionName: "azureMonitorAgent",

    /**
     * The Log Analytics workspace parameters.
     */
    @body
    body: AzureMonitorRequest,
  ): OkResponse | ArmAcceptedLroResponse | ErrorResponse;

  /**
   * Gets the status of Azure Monitor Agent on the HDInsight cluster.
   */
  @armResourceRead(Cluster, "ClusterAzureMonitorAgent")
  getAzureMonitorAgentStatus is ArmResourceRead<
    Cluster,
    Response = ArmResponse<AzureMonitorResponse>,
    Parameters = {
      /**
       * The constant value for the Azure Monitor Agent extension name.
       */
      @path
      @segment("extensions")
      @key
      extensionName: "azureMonitorAgent";
    },
    Error = ErrorResponse
  >;

  /**
   * Disables the Azure Monitor Agent on the HDInsight cluster.
   */
  @armResourceDelete(Cluster, "ClusterAzureMonitorAgent")
  disableAzureMonitorAgent is ArmResourceDeleteWithoutOkAsync<
    Cluster,
    Response = OkResponse | NoContentResponse | ArmAcceptedLroResponse,
    Parameters = {
      /**
       * The constant value for the Azure Monitor Agent extension name.
       */
      @path
      @segment("extensions")
      @key
      extensionName: "azureMonitorAgent";
    },
    Error = ErrorResponse
  >;

  /**
   * Creates an HDInsight cluster extension.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @armResourceCreateOrUpdate(Cluster, "ClusterExtension")
  create is Azure.ResourceManager.Legacy.CreateOrReplaceAsync<
    Cluster,
    Request = Extension,
    Parameters = {
      /**
       * The name of the cluster extension.
       */
      @path
      @segment("extensions")
      @key
      extensionName: string;
    },
    Response = ArmAcceptedLroResponse | OkResponse,
    Error = ErrorResponse
  >;

  /**
   * Gets the extension properties for the specified HDInsight cluster extension.
   */
  @armResourceRead(Cluster, "ClusterExtension")
  get is ArmResourceRead<
    Cluster,
    Response = ArmResponse<ClusterMonitoringResponse>,
    Parameters = {
      /**
       * The name of the cluster extension.
       */
      @path
      @segment("extensions")
      @key
      extensionName: string;
    },
    Error = ErrorResponse
  >;

  /**
   * Deletes the specified extension for HDInsight cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @armResourceDelete(Cluster, "ClusterExtension")
  delete is ArmResourceDeleteWithoutOkAsync<
    Cluster,
    Response =
      | OkResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Parameters = {
      /**
       * The name of the cluster extension.
       */
      @path
      @segment("extensions")
      @key
      extensionName: string;
    },
    Error = ErrorResponse
  >;

  /**
   * Gets the async operation status.
   */
  @armResourceRead(Cluster, "ClusterExtensionAzureAsyncOperation")
  getAzureAsyncOperationStatus is ArmResourceRead<
    Cluster,
    Response = ArmResponse<AsyncOperationResult>,
    Parameters = {
      /**
       * The name of the cluster extension.
       */
      @path
      @segment("extensions")
      @key
      extensionName: string;

      /**
       * The long running operation id.
       */
      @path
      @segment("azureAsyncOperations")
      @key
      operationId: string;
    },
    Error = ErrorResponse
  >;
}

@armResourceOperations(#{ omitTags: true })
interface ScriptActions {
  /**
   * Deletes a specified persisted script action of the cluster.
   */
  @tag("ScriptActions")
  delete is ArmResourceDeleteSync<
    Cluster,
    Parameters = {
      /**
       * The name of the script.
       */
      @path
      @segment("scriptActions")
      scriptName: string;
    },
    Response = OkResponse | NoContentResponse,
    Error = ErrorResponse
  >;

  /**
   * Lists all the persisted script actions for the specified cluster.
   */
  @list
  @get
  @action("scriptActions")
  @tag("ScriptActions")
  listByCluster is ArmResourceActionSync<
    Cluster,
    void,
    ArmResponse<ScriptActionsList>,
    Error = ErrorResponse
  >;

  /**
   * Gets the async operation status of execution operation.
   */
  @tag("ScriptActions")
  getExecutionAsyncOperationStatus is ArmResourceRead<
    Cluster,
    Response = ArmResponse<AsyncOperationResult>,
    Parameters = {
      /**
       * The long running operation id.
       */
      @path
      @segment("executeScriptActions/azureasyncoperations")
      @key
      operationId: string;
    },
    Error = ErrorResponse
  >;

  /**
   * Gets the script execution detail for the given script execution ID.
   */
  @tag("ScriptExecutionHistory")
  @armResourceRead(Cluster, "ClusterScriptExecutionHistory")
  getExecutionDetail is ArmResourceRead<
    Cluster,
    Response = ArmResponse<RuntimeScriptActionDetail>,
    Parameters = {
      /**
       * The script execution Id
       */
      @path
      @segment("scriptExecutionHistory")
      @key
      scriptExecutionId: string;
    },
    Error = ErrorResponse
  >;
}

@armResourceOperations(#{ omitTags: true })
interface ScriptExecutionHistory {
  /**
   * Lists all scripts' execution history for the specified cluster.
   */
  @list
  @get
  @armResourceList(Cluster, "ClusterScriptExecutionHistory")
  @action("scriptExecutionHistory")
  @tag("ScriptExecutionHistory")
  listByCluster is ArmResourceActionSync<
    Cluster,
    void,
    ArmResponse<ScriptActionExecutionHistoryList>,
    Error = ErrorResponse
  >;

  /**
   * Promotes the specified ad-hoc script execution to a persisted script.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published ScriptExecutionHistory_Promote POST response is HTTP 200 without a body."
  @tag("Promote")
  @armResourceAction(Cluster, "ClusterScriptExecutionHistory")
  promote is ArmResourceActionSync<
    Cluster,
    void,
    OkResponse,
    Parameters = {
      /**
       * The script execution Id
       */
      @path
      @segment("scriptExecutionHistory")
      @key
      scriptExecutionId: string;
    },
    Error = ErrorResponse
  >;
}

@armResourceOperations
interface VirtualMachines {
  /**
   * Lists the HDInsight clusters hosts
   */
  listHosts is ArmResourceActionSync<
    Cluster,
    void,
    ArmResponse<HostInfo[]>,
    Error = ErrorResponse
  >;

  /**
   * Restarts the specified HDInsight cluster hosts.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-model-request-body" "Back compat: Existing restartHosts retains its request-body shape; preserve wire compatibility."
  restartHosts is ArmResourceActionAsyncBase<
    Cluster,
    string[],
    OkResponse | ArmAcceptedLroResponse,
    Azure.ResourceManager.Foundations.DefaultBaseParameters<Cluster>,
    Error = ErrorResponse
  >;

  /**
   * Gets the async operation status.
   */
  @get
  getAsyncOperationStatus is ArmResourceRead<
    Cluster,
    Response = ArmResponse<AsyncOperationResult>,
    Parameters = {
      /**
       * The long running operation id.
       */
      @path
      @segment("restartHosts/azureasyncoperations")
      @key
      operationId: string;
    },
    Error = ErrorResponse
  >;
}
