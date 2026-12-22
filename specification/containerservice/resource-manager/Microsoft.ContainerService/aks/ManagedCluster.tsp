import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/rest";
import "./CommonModels.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using Versioning;

namespace Microsoft.ContainerService;

/**
 * The list of available versions for an agent pool.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
model AgentPoolAvailableVersions {
  /**
   * The ID of the agent pool version list.
   */
  @visibility(Lifecycle.Read)
  id?: string;

  /**
   * The name of the agent pool version list.
   */
  @visibility(Lifecycle.Read)
  name?: string;

  /**
   * Type of the agent pool version list.
   */
  @visibility(Lifecycle.Read)
  type?: string;

  /**
   * Properties of agent pool available versions.
   */
  properties: AgentPoolAvailableVersionsProperties;
}

/**
 * The list of available agent pool versions.
 */
model AgentPoolAvailableVersionsProperties {
  /**
   * List of versions available for agent pool.
   */
  @identifiers(#[])
  agentPoolVersions?: AgentPoolAvailableVersionsPropertiesAgentPoolVersionsItem[];
}

/** Available version information for an agent pool. */
model AgentPoolAvailableVersionsPropertiesAgentPoolVersionsItem {
  /**
   * Whether this version is the default agent pool version.
   */
  default?: boolean;

  /**
   * The Kubernetes version (major.minor.patch).
   */
  kubernetesVersion?: string;

  /**
   * Whether Kubernetes version is currently in preview.
   */
  isPreview?: boolean;
}

/**
 * The request body of rotateClusterCertificates.
 */
@added(Versions.v2027_01_02_preview)
model RotateClusterCertificatesRequest {
  /**
   * How the cluster CA is rotated. The default is Recreate.
   */
  rotateStrategy?: RotateStrategy;
}

/**
 * How rotateClusterCertificates rotates the cluster CA.
 */
@added(Versions.v2027_01_02_preview)
union RotateStrategy {
  string,

  /**
   * Keep the old cluster CA trusted until every node trusts the new one, then remove it. Requires the RollingCaRotationPreview preview feature.
   */
  Rolling: "Rolling",

  /**
   * Replace the cluster CA at once and restart the control plane and nodes with only the new CA trusted. This is the default.
   */
  Recreate: "Recreate",
}

/**
 * A run command request
 */
model RunCommandRequest {
  /**
   * The command to run.
   */
  command: string;

  /**
   * A base64 encoded zip file containing the files required by the command.
   */
  context?: string;

  /**
   * AuthToken issued for AKS AAD Server App.
   */
  @renamedFrom(Versions.v2026_09_01, "clusterToken")
  @removed(Versions.v2026_09_01)
  legacyClusterToken?: string;

  /**
   * AuthToken issued for AKS AAD Server App.
   */
  @secret
  @added(Versions.v2026_09_01)
  clusterToken?: string;
}

/**
 * run command result.
 */
model RunCommandResult {
  /**
   * The command id.
   */
  @visibility(Lifecycle.Read)
  id?: string;

  /**
   * Properties of command result.
   */
  properties?: CommandResultProperties;
}

/**
 * The results of a run command
 */
model CommandResultProperties {
  /**
   * provisioning State
   */
  @visibility(Lifecycle.Read)
  provisioningState?: string;

  /**
   * The exit code of the command
   */
  @visibility(Lifecycle.Read)
  exitCode?: int32;

  /**
   * The time when the command started.
   */
  @visibility(Lifecycle.Read)
  startedAt?: utcDateTime;

  /**
   * The time when the command finished.
   */
  @visibility(Lifecycle.Read)
  finishedAt?: utcDateTime;

  /**
   * The command output.
   */
  @visibility(Lifecycle.Read)
  logs?: string;

  /**
   * An explanation of why provisioningState is set to failed (if so).
   */
  @visibility(Lifecycle.Read)
  reason?: string;
}

/**
 * Collection of OutboundEnvironmentEndpoint
 */
model OutboundEnvironmentEndpointCollection
  is Azure.Core.Page<OutboundEnvironmentEndpoint>;

/**
 * Egress endpoints which AKS agent nodes connect to for common purpose.
 */
model OutboundEnvironmentEndpoint {
  /**
   * The category of endpoints accessed by the AKS agent node, e.g. azure-resource-management, apiserver, etc.
   */
  category?: string;

  /**
   * The endpoints that AKS agent nodes connect to
   */
  @identifiers(#[])
  endpoints?: EndpointDependency[];
}

/**
 * A domain name that AKS agent nodes are reaching at.
 */
model EndpointDependency {
  /**
   * The domain name of the dependency.
   */
  domainName?: string;

  /**
   * The Ports and Protocols used when connecting to domainName.
   */
  @identifiers(#[])
  endpointDetails?: EndpointDetail[];
}

/**
 * connect information from the AKS agent nodes to a single endpoint.
 */
model EndpointDetail {
  /**
   * An IP Address that Domain Name currently resolves to.
   */
  ipAddress?: string;

  /**
   * The port an endpoint is connected to.
   */
  port?: int32;

  /**
   * The protocol used for connection
   */
  protocol?: string;

  /**
   * Description of the detail
   */
  description?: string;
}

/**
 * A list of private link resources
 */
model PrivateLinkResourcesListResult {
  /**
   * The collection value.
   */
  @pageItems
  value?: PrivateLinkResource[];

  /**
   * The link to the next page, if any. Omitted when all results are returned in a single response.
   */
  @added(Versions.v2026_09_01)
  @nextLink
  nextLink?: url;
}

/**
 * Managed cluster.
 */
model ManagedCluster
  is Azure.ResourceManager.TrackedResource<ManagedClusterProperties> {
  ...ResourceNameParameter<
    Resource = ManagedCluster,
    KeyName = "resourceName",
    SegmentName = "managedClusters",
    NamePattern = "^[a-zA-Z0-9]$|^[a-zA-Z0-9][-_a-zA-Z0-9]{0,61}[a-zA-Z0-9]$"
  >;
  ...Azure.ResourceManager.EntityTagProperty;

  /**
   * The managed cluster SKU.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "This field is allowed at the top-level as per the ARM resource specification."
  sku?: ManagedClusterSKU;

  /**
   * The extended location of the Virtual Machine.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "Property intentionally at envelope level for this resource. This is a published API pattern that cannot be changed without breaking existing clients."
  extendedLocation?: ExtendedLocation;

  /**
   * The identity of the managed cluster, if configured.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "This field is allowed at the top-level as per the ARM resource specification."
  identity?: ManagedClusterIdentity;

  /**
   * This is primarily used to expose different UI experiences in the portal for different kinds
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "This field is allowed at the top-level as per the ARM resource specification."
  kind?: string;
}

@armResourceOperations(#{ allowStaticRoutes: true, omitTags: true })
interface ManagedClusters {
  /**
   * Gets a managed cluster.
   */
  @tag("ManagedClusters")
  get is ArmResourceRead<ManagedCluster>;

  /**
   * Creates or updates a managed cluster.
   */
  @tag("ManagedClusters")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    ManagedCluster,
    Parameters = {
      /**
       * The request should only proceed if an entity matches this string.
       */
      @header
      ifMatch?: string;

      /**
       * The request should only proceed if no entity matches this string.
       */
      @header
      ifNoneMatch?: string;
    }
  >;

  /**
   * Updates tags on a managed cluster.
   */
  @tag("ManagedClusters")
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchAsync<
    ManagedCluster,
    PatchModel = TagsObject,
    LroHeaders = ArmAsyncOperationHeaderWithLocation<FinalResult = ManagedCluster> &
      Azure.Core.Foundations.RetryAfterHeader,
    Parameters = {
      /**
       * The request should only proceed if an entity matches this string.
       */
      @header
      ifMatch?: string;
    }
  >;

  /**
   * Deletes a managed cluster.
   */
  @tag("ManagedClusters")
  delete is ArmResourceDeleteWithoutOkAsync<
    ManagedCluster,
    LroHeaders = ArmAsyncOperationHeaderWithLocation &
      Azure.Core.Foundations.RetryAfterHeader,
    Parameters = {
      /**
       * The request should only proceed if an entity matches this string.
       */
      @header
      ifMatch?: string;

      /**
       * ignore-pod-disruption-budget=true to delete those pods on a node without considering Pod Disruption Budget
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Property name maintained for backward compatibility with existing API versions"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ManagedClusters.delete.ignore-pod-disruption-budget retains the ignore-pod-disruption-budget query parameter for DELETE operations; preserve wire compatibility."
      @added(Versions.v2027_01_02_preview)
      @query("ignore-pod-disruption-budget")
      `ignore-pod-disruption-budget`?: boolean;
    }
  >;

  /**
   * Lists managed clusters in the specified subscription and resource group.
   */
  @tag("ManagedClusters")
  listByResourceGroup is ArmResourceListByParent<ManagedCluster>;

  /**
   * Gets a list of managed clusters in the specified subscription.
   */
  @tag("ManagedClusters")
  list is ArmListBySubscription<ManagedCluster>;

  /**
   * **WARNING**: This API will be deprecated. Instead use [ListClusterUserCredentials](https://docs.microsoft.com/rest/api/aks/managedclusters/listclusterusercredentials) or [ListClusterAdminCredentials](https://docs.microsoft.com/rest/api/aks/managedclusters/listclusteradmincredentials) .
   */
  #deprecated "This API will be deprecated. Instead use [ListClusterUserCredentials](https://docs.microsoft.com/rest/api/aks/managedclusters/listclusterusercredentials) or [ListClusterAdminCredentials](https://docs.microsoft.com/rest/api/aks/managedclusters/listclusteradmincredentials) ."
  @tag("ManagedClusters")
  @action("listCredential")
  @summary("Gets an access profile of a managed cluster.")
  getAccessProfile is ArmResourceActionSync<
    ManagedCluster,
    void,
    ArmResponse<ManagedClusterAccessProfile>,
    Parameters = {
      /**
       * The name of the role for managed cluster accessProfile resource.
       */
      @path
      @segment("accessProfiles")
      roleName: string;
    }
  >;

  /**
   * Lists the admin credentials of a managed cluster.
   */
  @tag("ManagedClusters")
  @action("listClusterAdminCredential")
  listClusterAdminCredentials is ArmResourceActionSync<
    ManagedCluster,
    void,
    ArmResponse<CredentialResults>,
    Parameters = {
      /**
       * server fqdn type for credentials to be returned
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Property name maintained for backward compatibility with existing API versions"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listClusterAdminCredentials POST contract uses server-fqdn in the query; preserve wire compatibility."
      @query("server-fqdn")
      `server-fqdn`?: string;
    }
  >;

  /**
   * Lists the user credentials of a managed cluster.
   */
  @tag("ManagedClusters")
  @action("listClusterUserCredential")
  listClusterUserCredentials is ArmResourceActionSync<
    ManagedCluster,
    void,
    ArmResponse<CredentialResults>,
    Parameters = {
      /**
       * server fqdn type for credentials to be returned
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Property name maintained for backward compatibility with existing API versions"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listClusterUserCredentials POST contract uses server-fqdn in the query; preserve wire compatibility."
      @query("server-fqdn")
      `server-fqdn`?: string;

      /**
       * Only apply to AAD clusters, specifies the format of returned kubeconfig. Format 'azure' will return azure auth-provider kubeconfig; format 'exec' will return exec format kubeconfig, which requires kubelogin binary in the path.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listClusterUserCredentials POST contract uses format in the query; preserve wire compatibility."
      @query("format")
      format?: Format;
    }
  >;

  /**
   * Lists the cluster monitoring user credentials of a managed cluster.
   */
  @tag("ManagedClusters")
  @action("listClusterMonitoringUserCredential")
  listClusterMonitoringUserCredentials is ArmResourceActionSync<
    ManagedCluster,
    void,
    ArmResponse<CredentialResults>,
    Parameters = {
      /**
       * server fqdn type for credentials to be returned
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Property name maintained for backward compatibility with existing API versions"
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing listClusterMonitoringUserCredentials POST contract uses server-fqdn in the query; preserve wire compatibility."
      @query("server-fqdn")
      `server-fqdn`?: string;
    }
  >;

  /**
   * This action cannot be performed on a cluster that is not using a service principal
   */
  @tag("ManagedClusters")
  @summary("Reset the Service Principal Profile of a managed cluster.")
  resetServicePrincipalProfile is ArmResourceActionAsync<
    ManagedCluster,
    ManagedClusterServicePrincipalProfile,
    OkResponse,
    LroHeaders = ArmLroLocationHeader<FinalResult = void> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * **WARNING**: This API will be deprecated. Please see [AKS-managed Azure Active Directory integration](https://aka.ms/aks-managed-aad) to update your cluster with AKS-managed Azure AD.
   */
  #deprecated "This API will be deprecated. Please see [AKS-managed Azure Active Directory integration](https://aka.ms/aks-managed-aad) to update your cluster with AKS-managed Azure AD."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Property name maintained for backward compatibility with existing API versions"
  @tag("ManagedClusters")
  @summary("Reset the AAD Profile of a managed cluster.")
  resetAADProfile is ArmResourceActionAsync<
    ManagedCluster,
    ManagedClusterAADProfile,
    OkResponse,
    LroHeaders = ArmLroLocationHeader<FinalResult = void> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * See [Certificate rotation](https://docs.microsoft.com/azure/aks/certificate-rotation) for more details about rotating managed cluster certificates.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "Keeping both 202 and 204 responses for passing the lintdiff validator. See https://github.com/Azure/azure-openapi-validator/issues/809"
  @tag("ManagedClusters")
  @summary("Rotates the certificates of a managed cluster.")
  @returnsDoc("Azure operation completed successfully.")
  @autoRoute
  @armResourceAction(ManagedCluster)
  @post
  rotateClusterCertificates(
    ...ResourceInstanceParameters<ManagedCluster>,

    /**
     * How to rotate the certificates. Without a body, the defaults apply.
     */
    @renamedFrom(Versions.v2027_01_02_preview, "body")
    @typeChangedFrom(Versions.v2027_01_02_preview, void)
    @madeOptional(Versions.v2027_01_02_preview)
    @bodyRoot
    parameters?: RotateClusterCertificatesRequest,
  ):
    | ArmAcceptedLroResponse<
        "Resource operation accepted.",
        ArmLroLocationHeader<FinalResult = void> &
          Azure.Core.Foundations.RetryAfterHeader
      >
    | NoContentResponse
    | ErrorResponse;

  /**
   * Aborts the currently running operation on the managed cluster. The Managed Cluster will be moved to a Canceling state and eventually to a Canceled state when cancellation finishes. If the operation completes before cancellation can take place, a 409 error code is returned.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "Keeping both 202 and 204 responses for passing the lintdiff validator. See https://github.com/Azure/azure-openapi-validator/issues/809"
  @tag("ManagedClusters")
  @action("abort")
  @summary("Aborts last operation running on managed cluster.")
  abortLatestOperation is ArmResourceActionAsync<
    ManagedCluster,
    void,
    NoContentResponse,
    LroHeaders = ArmCombinedLroHeaders<FinalResult = void> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * Rotates the service account signing keys of a managed cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "Keeping both 202 and 204 responses for passing the lintdiff validator. See https://github.com/Azure/azure-openapi-validator/issues/809"
  @tag("ManagedClusters")
  rotateServiceAccountSigningKeys is ArmResourceActionAsync<
    ManagedCluster,
    void,
    NoContentResponse,
    LroHeaders = ArmLroLocationHeader<FinalResult = void> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * This can only be performed on Azure Virtual Machine Scale set backed clusters. Stopping a cluster stops the control plane and agent nodes entirely, while maintaining all object and cluster state. A cluster does not accrue charges while it is stopped. See [stopping a cluster](https://docs.microsoft.com/azure/aks/start-stop-cluster) for more details about stopping a cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "Keeping both 202 and 204 responses for passing the lintdiff validator. See https://github.com/Azure/azure-openapi-validator/issues/809"
  @tag("ManagedClusters")
  @summary("Stops a Managed Cluster")
  stop is ArmResourceActionAsync<
    ManagedCluster,
    void,
    NoContentResponse,
    LroHeaders = ArmLroLocationHeader<FinalResult = void> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * See [starting a cluster](https://docs.microsoft.com/azure/aks/start-stop-cluster) for more details about starting a cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "Keeping both 202 and 204 responses for passing the lintdiff validator. See https://github.com/Azure/azure-openapi-validator/issues/809"
  @tag("ManagedClusters")
  @summary("Starts a previously stopped Managed Cluster")
  start is ArmResourceActionAsync<
    ManagedCluster,
    void,
    NoContentResponse,
    LroHeaders = ArmLroLocationHeader<FinalResult = void> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * AKS will create a pod to run the command. This is primarily useful for private clusters. For more information see [AKS Run Command](https://docs.microsoft.com/azure/aks/private-clusters#aks-run-command-preview).
   */
  @tag("ManagedClusters")
  @summary("Submits a command to run against the Managed Cluster.")
  runCommand is ArmResourceActionAsync<
    ManagedCluster,
    RunCommandRequest,
    RunCommandResult
  >;

  /**
   * Gets the results of a command which has been run on the Managed Cluster.
   */
  @tag("ManagedClusters")
  @get
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.ContainerService/managedClusters/{resourceName}/commandResults/{commandId}")
  getCommandResult is ManagedClusterOps.ActionSync<
    ManagedCluster,
    void,
    ArmResponse<RunCommandResult> | (AcceptedResponse & LocationHeader),
    Parameters = {
      /**
       * Id of the command.
       */
      @path
      commandId: string;
    }
  >;

  /**
   * Gets a list of egress endpoints (network endpoints of all outbound dependencies) in the specified managed cluster. The operation returns properties of each egress endpoint.
   */
  @tag("ManagedClusters")
  @list
  @get
  @action("outboundNetworkDependenciesEndpoints")
  @summary("Gets a list of egress endpoints (network endpoints of all outbound dependencies) in the specified managed cluster.")
  listOutboundNetworkDependenciesEndpoints is ArmResourceActionSync<
    ManagedCluster,
    void,
    ArmResponse<OutboundEnvironmentEndpointCollection>
  >;

  /**
   * Rebalance nodes across specific load balancers.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "Keeping both 202 and 204 responses for passing the lintdiff validator. See https://github.com/Azure/azure-openapi-validator/issues/809"
  @tag("ManagedClusters")
  @added(Versions.v2027_01_02_preview)
  rebalanceLoadBalancers is ArmResourceActionAsync<
    ManagedCluster,
    RebalanceLoadBalancersRequestBody,
    NoContentResponse,
    LroHeaders = ArmAsyncOperationHeaderWithLocation &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * See [supported Kubernetes versions](https://docs.microsoft.com/azure/aks/supported-kubernetes-versions) for more details about the version lifecycle.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method AgentPools.getAvailableAgentPoolVersions; renaming it would change the client API."
  @tag("AgentPools")
  @get
  @action("availableAgentPoolVersions")
  @summary("Gets a list of supported Kubernetes versions for the specified agent pool.")
  getAvailableAgentPoolVersions is ArmResourceActionSync<
    ManagedCluster,
    void,
    ArmResponse<AgentPoolAvailableVersions>
  >;

  /**
   * To learn more about private clusters, see: https://docs.microsoft.com/azure/aks/private-clusters
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/private-link-resource-schema" "Back compat: Published AKS privateLinkResources response schema uses top-level properties instead of a properties envelope."
  @tag("privateLinkResources")
  @get
  @action("privateLinkResources")
  @summary("Gets a list of private link resources in the specified managed cluster.")
  @list
  privateLinkResourcesList is ArmResourceActionSync<
    ManagedCluster,
    void,
    ArmResponse<PrivateLinkResourcesListResult>
  >;

  /**
   * Gets the private link service ID for the specified managed cluster.
   */
  @tag("resolvePrivateLinkServiceId")
  @action("resolvePrivateLinkServiceId")
  post is ArmResourceActionSync<
    ManagedCluster,
    PrivateLinkResource,
    ArmResponse<PrivateLinkResource>
  >;

  /**
   * Gets a list of operations in the specified managedCluster
   */
  @tag("ManagedClusters")
  @list
  @get
  @action("operations")
  @added(Versions.v2027_01_02_preview)
  operationStatusResultList is ArmResourceActionSync<
    ManagedCluster,
    void,
    ArmResponse<OperationStatusResultList>
  >;

  /**
   * Get the status of a specific operation in the specified managed cluster.
   */
  @tag("ManagedClusters")
  @get
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.ContainerService/managedClusters/{resourceName}/operations/{operationId}")
  @added(Versions.v2027_01_02_preview)
  operationStatusResultGet is ManagedClusterOps.ActionSync<
    ManagedCluster,
    void,
    ArmResponse<OperationStatusResult>,
    Parameters = {
      /**
       * The ID of an ongoing async operation.
       */
      @minLength(1)
      @path
      operationId: string;
    }
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "Legacy routing helper consumed by the decorated ManagedClusters resource interface; it does not expose independent resource operations."
interface ManagedClusterOps
  extends Azure.ResourceManager.Legacy.RoutedOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
      },
      {
        ...KeysOf<ManagedCluster>,
      },
      ErrorResponse,
      #{ useStaticRoute: true }
    > {}

@@maxLength(ManagedCluster.name, 63);
@@minLength(ManagedCluster.name, 1);
@@doc(ManagedCluster.name, "The name of the managed cluster resource.");
@@doc(ManagedCluster.properties, "Properties of a managed cluster.");
@@doc(
  ManagedClusters.createOrUpdate::parameters.resource,
  "The managed cluster to create or update."
);
@@doc(
  ManagedClusters.updateTags::parameters.properties,
  "Parameters supplied to the Update Managed Cluster Tags operation."
);
@@doc(
  ManagedClusters.resetServicePrincipalProfile::parameters.body,
  "The service principal profile to set on the managed cluster."
);
@@doc(
  ManagedClusters.resetAADProfile::parameters.body,
  "The AAD profile to set on the Managed Cluster"
);
@@doc(ManagedClusters.runCommand::parameters.body, "The run command request");
@@doc(
  ManagedClusters.rebalanceLoadBalancers::parameters.body,
  "The names of the load balancers to be rebalanced. If set to empty, all load balancers will be rebalanced."
);
@@doc(
  ManagedClusters.post::parameters.body,
  "Parameters required in order to resolve a private link service ID."
);
