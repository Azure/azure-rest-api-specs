import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.DocumentDB;
/**
 * Representation of a managed Cassandra cluster.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published ClusterResource resource does not expose the standard ARM LIST operation."
model ClusterResource
  is Azure.ResourceManager.ProxyResource<ClusterResourceProperties> {
  ...ResourceNameParameter<
    Resource = ClusterResource,
    KeyName = "clusterName",
    SegmentName = "cassandraClusters",
    NamePattern = "^[a-zA-Z0-9]+(-[a-zA-Z0-9]+)*$"
  >;

  /** The location of the resource group to which the resource belongs. */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  location?: string;

  /** Tags are a list of key-value pairs that describe the resource. These tags can be used in viewing and grouping this resource (across resource groups). A maximum of 15 tags can be provided for a resource. Each tag must have a key no greater than 128 characters and value no greater than 256 characters. For example, the default experience for a template type is set with \"defaultExperience\": \"Cassandra\". Current \"defaultExperience\" values also include \"Table\", \"Graph\", \"DocumentDB\", and \"MongoDB\". */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  tags?: Record<string>;

  /**
   * Identity for the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  identity?: ManagedCassandraManagedServiceIdentity;
}

alias DeallocateParameters = {
  /**
   * Force to deallocate a cluster of Cluster Type Production. Force to deallocate a cluster of Cluster Type Production might cause data loss
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @header
  `x-ms-force-deallocate`?: string;
};

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published ClusterResource tracked resource does not expose a PATCH/PUT operation."
@armResourceOperations
interface ClusterResources {
  /**
   * Get the properties of a managed Cassandra cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<ClusterResource, Error = CloudError>;

  /**
   * Create or update a managed Cassandra cluster. When updating, you must specify all writable properties. To update only some properties, use PATCH.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createUpdate is ArmResourceCreateOrReplaceAsync<
    ClusterResource,
    LroHeaders = ArmLroLocationHeader<FinalResult = ClusterResource> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Updates some of the properties of a managed Cassandra cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchAsync<
    ClusterResource,
    PatchModel = ClusterResource,
    Response =
      | ArmResponse<ClusterResource>
      | (ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = ClusterResource> &
          Azure.Core.Foundations.RetryAfterHeader> & {
          @bodyRoot
          _: ClusterResource;
        }),
    Error = CloudError
  >;

  /**
   * Deletes a managed Cassandra cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  delete is ArmResourceDeleteWithoutOkAsync<
    ClusterResource,
    Error = CloudError
  >;

  /**
   * List all managed Cassandra clusters in this resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByResourceGroup is ArmResourceListByParent<
    ClusterResource,
    Response = ArmResponse<ListClusters>,
    Error = CloudError
  >;

  /**
   * List all managed Cassandra clusters in this subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listBySubscription is ArmListBySubscription<
    ClusterResource,
    Response = ArmResponse<ListClusters>,
    Error = CloudError
  >;

  /**
   * Invoke a command like nodetool for cassandra maintenance
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  invokeCommand is ArmResourceActionAsyncBase<
    ClusterResource,
    CommandPostBody,
    ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = CommandOutput> &
      Azure.Core.Foundations.RetryAfterHeader> & {
      @bodyRoot
      _: CommandOutput;
    },
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<ClusterResource>,
    Error = CloudError
  >;

  /**
   * Invoke a command like nodetool for cassandra maintenance asynchronously
   */
  @added(Versions.v2026_09_01_preview)
  @removed(Versions.v2026_07_15)
  @added(Versions.v2026_04_01_preview)
  invokeCommandAsync is ArmResourceActionAsyncBase<
    ClusterResource,
    CommandAsyncPostBody,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<CommandPublicResource>,
    Response =
      | ArmResponse<CommandPublicResource>
      | ArmAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders<FinalResult = CommandPublicResource> &
          Azure.Core.Foundations.RetryAfterHeader>,
    Error = Azure.ResourceManager.CommonTypes.ErrorResponse
  >;

  /**
   * List all commands currently running on ring info
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @added(Versions.v2026_09_01_preview)
  @removed(Versions.v2026_07_15)
  @added(Versions.v2026_04_01_preview)
  @list
  @get
  @action("commands")
  listCommand is ArmResourceActionSync<
    ClusterResource,
    void,
    ArmResponse<ListCommands>,
    Error = CloudError
  >;

  /**
   * Get details about a specified command that was run asynchronously.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing resource response contract for backward compatibility."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-resource-name-conflict" "Back compat: Preserve the existing logical resource name to avoid changing generated SDK resource and collection names."
  @added(Versions.v2026_09_01_preview)
  @removed(Versions.v2026_07_15)
  @added(Versions.v2026_04_01_preview)
  @get
  getCommandAsync is ArmResourceRead<
    ClusterResource,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<ClusterResource>,
    Response = ArmResponse<CommandPublicResource>,
    Parameters = {
      /**
       * Managed Cassandra cluster command id.
       */
      @maxLength(100)
      @minLength(1)
      @pattern("^[a-zA-Z0-9]+(-[a-zA-Z0-9]+)*$")
      @path
      @segment("commands")
      commandId: string;
    },
    Error = CloudError
  >;

  /**
   * List the backups of this cluster that are available to restore.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @added(Versions.v2026_09_01_preview)
  @removed(Versions.v2026_07_15)
  @added(Versions.v2026_04_01_preview)
  @list
  @get
  @action("backups")
  listBackups is ArmResourceActionSync<
    ClusterResource,
    void,
    ArmResponse<ListBackups>,
    Error = CloudError
  >;

  /**
   * Get the properties of an individual backup of this cluster that is available to restore.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing resource response contract for backward compatibility."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-resource-name-conflict" "Back compat: Preserve the existing logical resource name to avoid changing generated SDK resource and collection names."
  @added(Versions.v2026_09_01_preview)
  @removed(Versions.v2026_07_15)
  @added(Versions.v2026_04_01_preview)
  @get
  getBackup is ArmResourceRead<
    ClusterResource,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<ClusterResource>,
    Response = ArmResponse<BackupResource>,
    Parameters = {
      /**
       * Id of a restorable backup of a Cassandra cluster.
       */
      @maxLength(15)
      @minLength(1)
      @pattern("^[0-9]+$")
      @path
      @segment("backups")
      backupId: string;
    },
    Error = CloudError
  >;

  /**
   * Deallocate the Managed Cassandra Cluster and Associated Data Centers. Deallocation will deallocate the host virtual machine of this cluster, and reserved the data disk. This won't do anything on an already deallocated cluster. Use Start to restart the cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  deallocate is ArmResourceActionAsyncBase<
    ClusterResource,
    void,
    ArmAcceptedLroResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<ClusterResource>,
    Parameters = DeallocateParameters,
    Error = CloudError
  >;

  /**
   * Start the Managed Cassandra Cluster and Associated Data Centers. Start will start the host virtual machine of this cluster with reserved data disk. This won't do anything on an already running cluster. Use Deallocate to deallocate the cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  start is ArmResourceActionAsyncBase<
    ClusterResource,
    void,
    ArmAcceptedLroResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<ClusterResource>,
    Error = CloudError
  >;

  /**
   * Gets the CPU, memory, and disk usage statistics for each Cassandra node in a cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @get
  status is ArmResourceActionSync<
    ClusterResource,
    void,
    ArmResponse<CassandraClusterPublicStatus>,
    Error = CloudError
  >;
}

@@maxLength(ClusterResource.name, 100);
@@minLength(ClusterResource.name, 1);
@@doc(ClusterResource.name, "Managed Cassandra cluster name.");
@@doc(ClusterResource.properties, "Properties of a managed Cassandra cluster.");
@@doc(
  ClusterResources.createUpdate::parameters.resource,
  "The properties specifying the desired state of the managed Cassandra cluster."
);
@@doc(
  ClusterResources.update::parameters.properties,
  "Parameters to provide for specifying the managed Cassandra cluster."
);
@@doc(
  ClusterResources.invokeCommand::parameters.body,
  "Specification which command to run where"
);
@@doc(
  ClusterResources.invokeCommandAsync::parameters.body,
  "Specification which command to run where"
);
@@visibility(
  ClusterResource.location,
  Lifecycle.Read,
  Lifecycle.Create,
  Lifecycle.Update
);
