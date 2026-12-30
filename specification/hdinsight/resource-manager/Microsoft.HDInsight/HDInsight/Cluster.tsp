import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.HDInsight;
/**
 * The HDInsight cluster.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published Cluster resource does not expose the standard ARM LIST operation."
model Cluster is Azure.ResourceManager.TrackedResource<ClusterGetProperties> {
  ...ResourceNameParameter<
    Resource = Cluster,
    KeyName = "clusterName",
    SegmentName = "clusters",
    NamePattern = ""
  >;

  /**
   * The ETag for the resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  etag?: string;

  ...Azure.ResourceManager.AvailabilityZonesProperty;

  /**
   * The identity of the cluster, if configured.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  identity?: ClusterIdentity;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published Cluster tracked resource does not expose a PATCH/PUT operation."
@armResourceOperations
interface Clusters {
  /**
   * Gets the specified cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  get is ArmResourceRead<Cluster, Error = ErrorResponse>;

  /**
   * Creates a new HDInsight cluster with the specified parameters.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing PUT request payload for backward compatibility."
  create is Azure.ResourceManager.Legacy.CreateOrUpdateAsync<
    Cluster,
    Request = ClusterCreateParametersExtended,
    Response = ArmResourceUpdatedResponse<Cluster> & {
      ...ArmLroLocationHeader<FinalResult = Cluster>;
      ...Azure.Core.Foundations.RetryAfterHeader;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = Cluster> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = ErrorResponse
  >;

  /**
   * Patch HDInsight cluster with the specified parameters.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchSync<
    Cluster,
    PatchModel = ClusterPatchParameters,
    Error = ErrorResponse
  >;

  /**
   * Deletes the specified HDInsight cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteWithoutOkAsync<
    Cluster,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = ErrorResponse
  >;

  /**
   * Lists the HDInsight clusters in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  listByResourceGroup is ArmResourceListByParent<
    Cluster,
    Error = ErrorResponse
  >;

  /**
   * Lists all the HDInsight clusters under the subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  list is ArmListBySubscription<Cluster, Error = ErrorResponse>;

  /**
   * Resizes the specified HDInsight cluster to the specified size.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  resize is ArmResourceActionAsyncBase<
    Cluster,
    ClusterResizeParameters,
    OkResponse | ArmAcceptedLroResponse,
    Azure.ResourceManager.Foundations.DefaultBaseParameters<Cluster>,
    Parameters = {
      /**
       * The constant value for the roleName
       */
      @path
      @segment("roles")
      @key
      roleName: RoleName;
    },
    Error = ErrorResponse
  >;

  /**
   * Updates the Autoscale Configuration for HDInsight cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @action("autoscale")
  updateAutoScaleConfiguration is ArmResourceActionAsyncBase<
    Cluster,
    AutoscaleConfigurationUpdateParameter,
    OkResponse | ArmAcceptedLroResponse,
    Azure.ResourceManager.Foundations.DefaultBaseParameters<Cluster>,
    Parameters = {
      /**
       * The constant value for the roleName
       */
      @path
      @segment("roles")
      @key
      roleName: RoleName;
    },
    Error = ErrorResponse
  >;

  /**
   * Rotate disk encryption key of the specified HDInsight cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @action("rotatediskencryptionkey")
  rotateDiskEncryptionKey is ArmResourceActionAsyncBase<
    Cluster,
    ClusterDiskEncryptionParameters,
    OkResponse | ArmAcceptedLroResponse,
    Azure.ResourceManager.Foundations.DefaultBaseParameters<Cluster>,
    Error = ErrorResponse
  >;

  /**
   * Gets the gateway settings for the specified cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  getGatewaySettings is ArmResourceActionSync<
    Cluster,
    void,
    ArmResponse<GatewaySettings>,
    Error = ErrorResponse
  >;

  /**
   * Configures the gateway settings on the specified cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  updateGatewaySettings is ArmResourceActionAsyncBase<
    Cluster,
    UpdateGatewaySettingsParameters,
    OkResponse | ArmAcceptedLroResponse,
    Azure.ResourceManager.Foundations.DefaultBaseParameters<Cluster>,
    Error = ErrorResponse
  >;

  /**
   * The the async operation status.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing resource response contract for backward compatibility."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-resource-name-conflict" "Back compat: Preserve the existing logical resource name to avoid changing generated SDK resource and collection names."
  getAzureAsyncOperationStatus is ArmResourceRead<
    Cluster,
    Response = ArmResponse<AsyncOperationResult>,
    Parameters = {
      /**
       * The long running operation id.
       */
      @path
      @segment("azureasyncoperations")
      @key
      operationId: string;
    },
    Error = ErrorResponse
  >;

  /**
   * Updates the cluster identity certificate.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @action("updateClusterIdentityCertificate")
  updateIdentityCertificate is ArmResourceActionAsyncBase<
    Cluster,
    UpdateClusterIdentityCertificateParameters,
    OkResponse | ArmAcceptedLroResponse,
    Azure.ResourceManager.Foundations.DefaultBaseParameters<Cluster>,
    Error = ErrorResponse
  >;

  /**
   * Executes script actions on the specified HDInsight cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse and returns HTTP 404 without an error response body."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  executeScriptActions is ArmResourceActionAsyncBase<
    Cluster,
    ExecuteScriptActionParameters,
    | OkResponse
    | ClustersExecuteScriptActionsBadRequestError
    | ArmAcceptedLroResponse,
    Azure.ResourceManager.Foundations.DefaultBaseParameters<Cluster>,
    Error = ErrorResponse
  >;
}

@@doc(Cluster.name, "The name of the cluster.");
@@doc(Cluster.properties, "The properties of the cluster.");
@@doc(Clusters.create::parameters.resource, "The cluster create request.");
@@doc(Clusters.update::parameters.properties, "The cluster patch request.");
@@doc(
  Clusters.resize::parameters.body,
  "The parameters for the resize operation."
);
@@doc(
  Clusters.updateAutoScaleConfiguration::parameters.body,
  "The parameters for the update autoscale configuration operation."
);
@@doc(
  Clusters.rotateDiskEncryptionKey::parameters.body,
  "The parameters for the disk encryption operation."
);
@@doc(
  Clusters.updateGatewaySettings::parameters.body,
  "The cluster configurations."
);
@@doc(
  Clusters.updateIdentityCertificate::parameters.body,
  "The cluster configurations."
);
@@doc(
  Clusters.executeScriptActions::parameters.body,
  "The parameters for executing script actions."
);
