import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./NetworkWatcher.models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.Network;

alias PacketCaptureOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    /** The name of the network watcher. */
    @path
    @segment("networkWatchers")
    @key
    networkWatcherName: string;
  },
  {
    /** The name of the packet capture session. */
    @path
    @segment("packetCaptures")
    @key
    packetCaptureName: string;
  },
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/packetCaptures/{packetCaptureName}",
  }
>;

alias ConnectionAnalyzerOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    /** The name of the network watcher. */
    @path
    @segment("networkWatchers")
    @key
    @pattern("^[0-9a-zA-Z]([0-9a-zA-Z_.-]{0,62}[0-9a-zA-Z_])?$")
    networkWatcherName: string;
  },
  {
    /** The name of the connection analyzer. */
    @path
    @segment("connectionAnalyzers")
    @key
    @pattern("^[0-9a-zA-Z]([0-9a-zA-Z_.-]{0,62}[0-9a-zA-Z_])?$")
    connectionAnalyzerName: string;
  },
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}",
  }
>;

@featureFile(Features.networkWatcher)
@armResourceOperations(#{ allowStaticRoutes: true, omitTags: true })
interface NetworkWatchers {
  /**
   * Gets the specified network watcher by resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("NetworkWatchers")
  @autoRoute
  get is ArmResourceRead<NetworkWatcher, Error = ErrorResponse>;

  /**
   * Creates or updates a network watcher in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("NetworkWatchers")
  @autoRoute
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    NetworkWatcher,
    Error = ErrorResponse
  >;

  /**
   * Updates a network watcher tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("NetworkWatchers")
  @autoRoute
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchSync<
    NetworkWatcher,
    PatchModel = TagsObject,
    Error = ErrorResponse
  >;

  /**
   * Deletes the specified network watcher resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("NetworkWatchers")
  @autoRoute
  delete is ArmResourceDeleteWithoutOkAsync<
    NetworkWatcher,
    Error = ErrorResponse
  >;

  /**
   * Gets all network watchers by resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("NetworkWatchers")
  @autoRoute
  list is ArmResourceListByParent<
    NetworkWatcher,
    Response = ArmResponse<NetworkWatcherListResult>,
    Error = ErrorResponse
  >;

  /**
   * Gets all network watchers by subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("NetworkWatchers")
  @autoRoute
  listAll is ArmListBySubscriptionWithResourceName<
    NetworkWatcher,
    OverrideResourceName = "NetworkWatcher",
    Response = ArmResponse<NetworkWatcherListResult>,
    Error = ErrorResponse
  >;

  /**
   * Gets the current network topology by resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("NetworkWatchers")
  @autoRoute
  @action("topology")
  getTopology is ArmResourceActionSync<
    NetworkWatcher,
    TopologyParameters,
    ArmResponse<Topology>,
    Error = ErrorResponse
  >;

  /**
   * Verify IP flow from the specified VM to a location given the currently configured NSG rules.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NetworkWatchers")
  @autoRoute
  @action("ipFlowVerify")
  verifyIPFlow is ArmResourceActionAsyncBase<
    NetworkWatcher,
    VerificationIPFlowParameters,
    | ArmResponse<VerificationIPFlowResult>
    | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = VerificationIPFlowResult> &
        Azure.Core.Foundations.RetryAfterHeader> & {
        @body
        _: VerificationIPFlowResult;
      }),
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkWatcher>,
    Error = ErrorResponse
  >;

  /**
   * Gets the next hop from the specified VM.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NetworkWatchers")
  @autoRoute
  @action("nextHop")
  getNextHop is ArmResourceActionAsyncBase<
    NetworkWatcher,
    NextHopParameters,
    | ArmResponse<NextHopResult>
    | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = NextHopResult> &
        Azure.Core.Foundations.RetryAfterHeader> & {
        @body
        _: NextHopResult;
      }),
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkWatcher>,
    Error = ErrorResponse
  >;

  /**
   * Gets the configured and effective security group rules on the specified VM.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NetworkWatchers")
  @autoRoute
  @action("securityGroupView")
  getVMSecurityRules is ArmResourceActionAsyncBase<
    NetworkWatcher,
    SecurityGroupViewParameters,
    | ArmResponse<SecurityGroupViewResult>
    | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = SecurityGroupViewResult> &
        Azure.Core.Foundations.RetryAfterHeader> & {
        @body
        _: SecurityGroupViewResult;
      }),
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkWatcher>,
    Error = ErrorResponse
  >;

  /**
   * Initiate troubleshooting on a specified resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NetworkWatchers")
  @autoRoute
  @action("troubleshoot")
  getTroubleshooting is ArmResourceActionAsyncBase<
    NetworkWatcher,
    TroubleshootingParameters,
    | ArmResponse<TroubleshootingResult>
    | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = TroubleshootingResult> &
        Azure.Core.Foundations.RetryAfterHeader> & {
        @body
        _: TroubleshootingResult;
      }),
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkWatcher>,
    Error = ErrorResponse
  >;

  /**
   * Get the last completed troubleshooting result on a specified resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NetworkWatchers")
  @autoRoute
  @action("queryTroubleshootResult")
  getTroubleshootingResult is ArmResourceActionAsyncBase<
    NetworkWatcher,
    QueryTroubleshootingParameters,
    | ArmResponse<TroubleshootingResult>
    | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = TroubleshootingResult> &
        Azure.Core.Foundations.RetryAfterHeader> & {
        @body
        _: TroubleshootingResult;
      }),
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkWatcher>,
    Error = ErrorResponse
  >;

  /**
   * Configures flow log and traffic analytics (optional) on a specified resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NetworkWatchers")
  @tag("TrafficAnalytics")
  @autoRoute
  @action("configureFlowLog")
  setFlowLogConfiguration is ArmResourceActionAsyncBase<
    NetworkWatcher,
    FlowLogInformation,
    | ArmResponse<FlowLogInformation>
    | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = FlowLogInformation> &
        Azure.Core.Foundations.RetryAfterHeader> & {
        @body
        _: FlowLogInformation;
      }),
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkWatcher>,
    Error = ErrorResponse
  >;

  /**
   * Queries status of flow log and traffic analytics (optional) on a specified resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NetworkWatchers")
  @tag("TrafficAnalytics")
  @autoRoute
  @action("queryFlowLogStatus")
  getFlowLogStatus is ArmResourceActionAsyncBase<
    NetworkWatcher,
    FlowLogStatusParameters,
    | ArmResponse<FlowLogInformation>
    | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = FlowLogInformation> &
        Azure.Core.Foundations.RetryAfterHeader> & {
        @body
        _: FlowLogInformation;
      }),
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkWatcher>,
    Error = ErrorResponse
  >;

  /**
   * Verifies the possibility of establishing a direct TCP connection from a virtual machine to a given endpoint including another VM or an arbitrary remote server.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NetworkWatchers")
  @autoRoute
  @action("connectivityCheck")
  checkConnectivity is ArmResourceActionAsyncBase<
    NetworkWatcher,
    ConnectivityParameters,
    | ArmResponse<ConnectivityInformation>
    | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = ConnectivityInformation> &
        Azure.Core.Foundations.RetryAfterHeader> & {
        @body
        _: ConnectivityInformation;
      }),
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkWatcher>,
    Error = ErrorResponse
  >;

  /**
   * NOTE: This feature is currently in preview and still being tested for stability. Gets the relative latency score for internet service providers from a specified location to Azure regions.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NetworkWatchers")
  @autoRoute
  @action("azureReachabilityReport")
  getAzureReachabilityReport is ArmResourceActionAsyncBase<
    NetworkWatcher,
    AzureReachabilityReportParameters,
    | ArmResponse<AzureReachabilityReport>
    | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = AzureReachabilityReport> &
        Azure.Core.Foundations.RetryAfterHeader> & {
        @body
        _: AzureReachabilityReport;
      }),
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkWatcher>,
    Error = ErrorResponse
  >;

  /**
   * NOTE: This feature is currently in preview and still being tested for stability. Lists all available internet service providers for a specified Azure region.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NetworkWatchers")
  @autoRoute
  @action("availableProvidersList")
  listAvailableProviders is ArmResourceActionAsyncBase<
    NetworkWatcher,
    AvailableProvidersListParameters,
    | ArmResponse<AvailableProvidersList>
    | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = AvailableProvidersList> &
        Azure.Core.Foundations.RetryAfterHeader> & {
        @body
        _: AvailableProvidersList;
      }),
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkWatcher>,
    Error = ErrorResponse
  >;

  /**
   * Gets Network Configuration Diagnostic data to help customers understand and debug network behavior. It provides detailed information on what security rules were applied to a specified traffic flow and the result of evaluating these rules. Customers must provide details of a flow like source, destination, protocol, etc. The API returns whether traffic was allowed or denied, the rules evaluated for the specified flow and the evaluation results.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NetworkWatchers")
  @autoRoute
  @action("networkConfigurationDiagnostic")
  getNetworkConfigurationDiagnostic is ArmResourceActionAsyncBase<
    NetworkWatcher,
    NetworkConfigurationDiagnosticParameters,
    | ArmResponse<NetworkConfigurationDiagnosticResponse>
    | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = NetworkConfigurationDiagnosticResponse> &
        Azure.Core.Foundations.RetryAfterHeader> & {
        @body
        _: NetworkConfigurationDiagnosticResponse;
      }),
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<NetworkWatcher>,
    Error = ErrorResponse
  >;

  /**
   * Create and start a packet capture on the specified VM.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped PUT operation Microsoft.Network.NetworkWatchers.create and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/invalid-final-state" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("PacketCaptures")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  @put
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/packetCaptures/{packetCaptureName}")
  create is PacketCaptureOps.ActionAsync<
    NetworkWatcher,
    PacketCapture,
    void,
    Response = ArmResourceCreatedResponse<
      PacketCaptureResult,
      LroHeaders = ArmAsyncOperationHeader<FinalResult = PacketCaptureResult> &
        Azure.Core.Foundations.RetryAfterHeader
    >,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Gets a packet capture session by name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.NetworkWatchers.packetCapturesGet and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("PacketCaptures")
  @get
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/packetCaptures/{packetCaptureName}")
  packetCapturesGet is PacketCaptureOps.ActionSync<
    NetworkWatcher,
    void,
    Response = ArmResponse<PacketCaptureResult>,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Deletes the specified packet capture session.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped DELETE operation Microsoft.Network.NetworkWatchers.packetCapturesDelete and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("PacketCaptures")
  @delete
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/packetCaptures/{packetCaptureName}")
  packetCapturesDelete is PacketCaptureOps.ActionAsync<
    NetworkWatcher,
    void,
    void,
    Response = ArmAcceptedLroResponse | NoContentResponse,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Stops a specified packet capture session.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("PacketCaptures")
  @action("stop")
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/packetCaptures/{packetCaptureName}/stop")
  stop is PacketCaptureOps.ActionAsync<
    NetworkWatcher,
    void,
    Result = void,
    Response =
      | {
          @body body: void;
        }
      | ArmAcceptedLroResponse<LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
          ArmLroLocationHeader<FinalResult = void>>,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Query the status of a running packet capture session.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("PacketCaptures")
  @action("queryStatus")
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/packetCaptures/{packetCaptureName}/queryStatus")
  getStatus is PacketCaptureOps.ActionAsync<
    NetworkWatcher,
    void,
    Result = void,
    Response =
      | ArmResponse<PacketCaptureQueryStatusResult>
      | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = PacketCaptureQueryStatusResult> &
          Azure.Core.Foundations.RetryAfterHeader> & {
          @body
          _: PacketCaptureQueryStatusResult;
        }),
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Lists all packet capture sessions within the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.NetworkWatchers.packetCapturesList and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("PacketCaptures")
  @list
  @get
  @action("packetCaptures")
  packetCapturesList is ArmResourceActionSync<
    NetworkWatcher,
    void,
    ArmResponse<PacketCaptureListResult>,
    Error = ErrorResponse
  >;

  /**
   * Creates or updates a connection analyzer in the specified network watcher.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped PUT operation Microsoft.Network.NetworkWatchers.connectionAnalyzersCreate and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @added(Versions.v2025_09_01)
  @tag("ConnectionAnalyzers")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  @put
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}")
  connectionAnalyzersCreate is ConnectionAnalyzerOps.ActionAsync<
    NetworkWatcher,
    ConnectionAnalyzer,
    ConnectionAnalyzer,
    Response =
      | ArmResourceUpdatedResponse<ConnectionAnalyzer>
      | ArmResourceCreatedResponse<
          ConnectionAnalyzer,
          LroHeaders = ArmAsyncOperationHeader<FinalResult = ConnectionAnalyzer> &
            Azure.Core.Foundations.RetryAfterHeader
        >,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Gets the specified connection analyzer by name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.NetworkWatchers.connectionAnalyzersGet and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @added(Versions.v2025_09_01)
  @tag("ConnectionAnalyzers")
  @get
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}")
  connectionAnalyzersGet is ConnectionAnalyzerOps.ActionSync<
    NetworkWatcher,
    void,
    Response = ArmResponse<ConnectionAnalyzer>,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Deletes the specified connection analyzer.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped DELETE operation Microsoft.Network.NetworkWatchers.connectionAnalyzersDelete and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @added(Versions.v2025_09_01)
  @tag("ConnectionAnalyzers")
  @delete
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}")
  connectionAnalyzersDelete is ConnectionAnalyzerOps.ActionAsync<
    NetworkWatcher,
    void,
    void,
    Response = ArmDeleteAcceptedLroResponse | ArmDeletedNoContentResponse,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Updates the tags of the specified connection analyzer.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped PATCH operation Microsoft.Network.NetworkWatchers.connectionAnalyzersUpdateTags and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @added(Versions.v2025_09_01)
  @tag("ConnectionAnalyzers")
  @patch(#{ implicitOptionality: false })
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}")
  connectionAnalyzersUpdateTags is ConnectionAnalyzerOps.ActionSync<
    NetworkWatcher,
    TagsObject,
    Response = ArmResponse<ConnectionAnalyzer>,
    OverrideErrorType = ErrorResponse
  >;

  /**
   * Lists all connection analyzers in the specified network watcher.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.NetworkWatchers.connectionAnalyzersList and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @added(Versions.v2025_09_01)
  @tag("ConnectionAnalyzers")
  @list
  @get
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers")
  connectionAnalyzersList(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ResourceGroupParameter,

    /** The name of the network watcher. */
    @path
    @pattern("^[0-9a-zA-Z]([0-9a-zA-Z_.-]{0,62}[0-9a-zA-Z_])?$")
    networkWatcherName: string,
  ): ArmResponse<ConnectionAnalyzerListResult> | ErrorResponse;

  /**
   * Queries the specified connection analyzer for diagnostic results.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @added(Versions.v2025_09_01)
  @tag("ConnectionAnalyzers")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  @post
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/networkWatchers/{networkWatcherName}/connectionAnalyzers/{connectionAnalyzerName}/query")
  connectionAnalyzersQuery is ConnectionAnalyzerOps.ActionAsync<
    NetworkWatcher,
    void,
    ConnectionAnalyzerQueryStatusResult,
    Response =
      | ArmResponse<ConnectionAnalyzerQueryStatusResult>
      | ArmAcceptedLroResponse<
          "Operation succeeded.",
          LroHeaders = ArmLroLocationHeader<FinalResult = ConnectionAnalyzerQueryStatusResult> &
            ArmAsyncOperationHeader<FinalResult = ConnectionAnalyzerQueryStatusResult> &
            Azure.Core.Foundations.RetryAfterHeader
        >,
    OverrideErrorType = ErrorResponse
  >;
}

@@doc(NetworkWatcher.name, "The name of the network watcher.");
@@doc(NetworkWatcher.properties, "Properties of the network watcher.");
@@doc(
  NetworkWatchers.createOrUpdate::parameters.resource,
  "Parameters that define the network watcher resource."
);
@@doc(
  NetworkWatchers.updateTags::parameters.properties,
  "Parameters supplied to update network watcher tags."
);
@@doc(
  NetworkWatchers.getTopology::parameters.body,
  "Parameters that define the representation of topology."
);
@@doc(
  NetworkWatchers.verifyIPFlow::parameters.body,
  "Parameters that define the IP flow to be verified."
);
@@doc(
  NetworkWatchers.getNextHop::parameters.body,
  "Parameters that define the source and destination endpoint."
);
@@doc(
  NetworkWatchers.getVMSecurityRules::parameters.body,
  "Parameters that define the VM to check security groups for."
);
@@doc(
  NetworkWatchers.getTroubleshooting::parameters.body,
  "Parameters that define the resource to troubleshoot."
);
@@doc(
  NetworkWatchers.getTroubleshootingResult::parameters.body,
  "Parameters that define the resource to query the troubleshooting result."
);
@@doc(
  NetworkWatchers.setFlowLogConfiguration::parameters.body,
  "Parameters that define the configuration of flow log."
);
@@doc(
  NetworkWatchers.getFlowLogStatus::parameters.body,
  "Parameters that define a resource to query flow log and traffic analytics (optional) status."
);
@@doc(
  NetworkWatchers.checkConnectivity::parameters.body,
  "Parameters that determine how the connectivity check will be performed."
);
@@doc(
  NetworkWatchers.getAzureReachabilityReport::parameters.body,
  "Parameters that determine Azure reachability report configuration."
);
@@doc(
  NetworkWatchers.listAvailableProviders::parameters.body,
  "Parameters that scope the list of available providers."
);
@@doc(
  NetworkWatchers.getNetworkConfigurationDiagnostic::parameters.body,
  "Parameters to get network configuration diagnostic."
);
@@doc(
  NetworkWatchers.create::parameters.body,
  "Parameters that define the create packet capture operation."
);
@@doc(
  NetworkWatchers.connectionAnalyzersCreate::parameters.body,
  "Parameters that define the operation to create a connection analyzer."
);
@@doc(
  NetworkWatchers.connectionAnalyzersUpdateTags::parameters.body,
  "Parameters supplied to update connection analyzer tags."
);
