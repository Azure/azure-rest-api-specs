import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Sql;
/**
 * An Azure SQL managed instance.
 */
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@Azure.ResourceManager.Legacy.feature(Features.ManagedInstances)
model ManagedInstance
  is Azure.ResourceManager.TrackedResource<ManagedInstanceProperties> {
  ...ResourceNameParameter<
    Resource = ManagedInstance,
    KeyName = "managedInstanceName",
    SegmentName = "managedInstances",
    NamePattern = ""
  >;

  /**
   * The Azure Active Directory identity of the managed instance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read, Lifecycle.Create)
  identity?: ResourceIdentity;

  /**
   * Managed instance SKU. Allowed values for sku.name: GP_Gen5 (General Purpose, Standard-series); GP_G8IM (General Purpose, Premium-series); GP_G8IH (General Purpose, Premium-series memory optimized); BC_Gen5 (Business Critical, Standard-Series); BC_G8IM (Business Critical, Premium-series); BC_G8IH (Business Critical, Premium-series memory optimized).
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  sku?: Sku;
}

@armResourceOperations(#{ omitTags: true })
interface ManagedInstances {
  /**
   * Gets a managed instance.
   */
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ManagedInstances")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedInstances)
  get is ArmResourceRead<
    ManagedInstance,
    Parameters = {
      /**
       * The child resources to include in the response.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ManagedInstances.get.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    }
  >;

  /**
   * Creates or updates a managed instance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ManagedInstances")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedInstances)
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    ManagedInstance,
    Response =
      | ArmResourceUpdatedResponse<ManagedInstance>
      | ArmResourceCreatedResponse<
          ManagedInstance,
          ArmLroLocationHeader<FinalResult = ManagedInstance> &
            Azure.Core.Foundations.RetryAfterHeader
        >
      | ArmAcceptedLroResponse
  >;

  /**
   * Updates a managed instance.
   */
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @patch(#{ implicitOptionality: false })
  @tag("ManagedInstances")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedInstances)
  update is ArmCustomPatchAsync<
    ManagedInstance,
    PatchModel = ManagedInstanceUpdate
  >;

  /**
   * Deletes a managed instance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ManagedInstances")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedInstances)
  delete is ArmResourceDeleteWithoutOkAsync<
    ManagedInstance,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse
  >;

  /**
   * Gets a list of managed instances in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ManagedInstances")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedInstances)
  listByResourceGroup is ArmResourceListByParent<
    ManagedInstance,
    Parameters = {
      /**
       * The child resources to include in the response.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $expand query parameter in the operation contract."
      @query("$expand")
      $expand?: string;
    }
  >;

  /**
   * Gets a list of all managed instances in the subscription.
   */
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ManagedInstances")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedInstances)
  list is ArmListBySubscription<
    ManagedInstance,
    Parameters = {
      /**
       * The child resources to include in the response.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $expand query parameter in the operation contract."
      @query("$expand")
      $expand?: string;
    }
  >;

  /**
   * Gets a list of inaccessible managed databases in a managed instance
   */
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ManagedDatabases")
  @list
  @get
  @action("inaccessibleManagedDatabases")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedDatabases)
  listInaccessibleByInstance is ArmResourceActionSync<
    ManagedInstance,
    void,
    ArmResponse<ResourceListResult<ManagedDatabase>>
  >;

  /**
   * Failovers a managed instance.
   */
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ManagedInstances")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedInstances)
  failover is ArmResourceActionAsyncBase<
    ManagedInstance,
    void,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<ManagedInstance>,
    Response = OkResponse | ArmAcceptedLroResponse,
    Parameters = {
      /**
       * The type of replica to be failed over.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing failover POST contract uses replicaType in the query; preserve wire compatibility."
      @query("replicaType")
      replicaType?: ReplicaType;
    }
  >;

  /**
   * Gets the collection of outbound network dependencies for the given managed instance.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method ManagedInstances.listOutboundNetworkDependenciesByManagedInstance; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @list
  @get
  @action("outboundNetworkDependenciesEndpoints")
  @tag("ManagedInstances")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedInstances)
  listOutboundNetworkDependenciesByManagedInstance is ArmResourceActionSync<
    ManagedInstance,
    void,
    ArmResponse<OutboundEnvironmentEndpointCollection>
  >;

  /**
   * Reevaluates the inaccessibility state of all managed databases.
   */
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ManagedInstances")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedInstances)
  reevaluateInaccessibleDatabaseState is ArmResourceActionAsyncBase<
    ManagedInstance,
    void,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<ManagedInstance>,
    Response = OkResponse | ArmAcceptedLroResponse
  >;

  /**
   * Refresh external governance enablement status.
   */
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ManagedInstances")
  @action("refreshExternalGovernanceStatus")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedInstances)
  refreshStatus is ArmResourceActionAsync<
    ManagedInstance,
    void,
    Response = RefreshExternalGovernanceStatusOperationResultMI
  >;

  /**
   * Starts the managed instance.
   */
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ManagedInstances")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedInstances)
  start is ArmResourceActionAsync<
    ManagedInstance,
    void,
    Response = ManagedInstance
  >;

  /**
   * Stops the managed instance.
   */
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ManagedInstances")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedInstances)
  stop is ArmResourceActionAsync<
    ManagedInstance,
    void,
    Response = ManagedInstance
  >;

  /**
   * Get top resource consuming queries of a managed instance.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method ManagedInstances.listByManagedInstance; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @list
  @get
  @action("topqueries")
  @tag("ManagedInstances")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedInstances)
  listByManagedInstance is ArmResourceActionSync<
    ManagedInstance,
    void,
    ArmResponse<TopQueriesListResult>,
    Parameters = {
      /**
       * How many 'top queries' to return. Default is 5.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing numberOfQueries query parameter in the operation contract."
      @query("numberOfQueries")
      numberOfQueries?: int32;

      /**
       * Comma separated list of databases to be included into search. All DB's are included if this parameter is not specified.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing databases query parameter in the operation contract."
      @query("databases")
      databases?: string;

      /**
       * Start time for observed period.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing startTime query parameter in the operation contract."
      @query("startTime")
      startTime?: string;

      /**
       * End time for observed period.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing endTime query parameter in the operation contract."
      @query("endTime")
      endTime?: string;

      /**
       * The time step to be used to summarize the metric values. Default value is PT1H
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing interval query parameter in the operation contract."
      @query("interval")
      interval?: QueryTimeGrainType;

      /**
       * Aggregation function to be used, default value is 'sum'
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing aggregationFunction query parameter in the operation contract."
      @query("aggregationFunction")
      aggregationFunction?: AggregationFunctionType;

      /**
       * Metric to be used for ranking top queries. Default is 'cpu'
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing observationMetric query parameter in the operation contract."
      @query("observationMetric")
      observationMetric?: MetricType;
    }
  >;

  /**
   * Validates customer managed key.
   */
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ManagedInstances")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedInstances)
  validateAzureKeyVaultEncryptionKey is ArmResourceActionAsyncBase<
    ManagedInstance,
    ManagedInstanceValidateAzureKeyVaultEncryptionKeyRequest,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<ManagedInstance>,
    Response = OkResponse | ArmAcceptedLroResponse
  >;

  /**
   * Creates a TDE certificate for a given server.
   */
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ManagedInstanceTdeCertificates")
  @action("tdeCertificates")
  @Azure.ResourceManager.Legacy.feature(Features.ManagedInstanceTdeCertificates)
  create is ArmResourceActionAsyncBase<
    ManagedInstance,
    TdeCertificate,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<ManagedInstance>,
    Response = OkResponse | ArmAcceptedLroResponse
  >;

  /**
   * Gets a server trust groups by instance name.
   */
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ServerTrustGroups")
  @list
  @get
  @action("serverTrustGroups")
  @Azure.ResourceManager.Legacy.feature(Features.ServerTrustGroups)
  listByInstance is ArmResourceActionSync<
    ManagedInstance,
    void,
    ArmResponse<ResourceListResult<ServerTrustGroup>>
  >;
}

@@doc(ManagedInstance.name, "The name of the managed instance.");
@@doc(ManagedInstance.properties, "Resource properties.");
@@doc(
  ManagedInstances.createOrUpdate::parameters.resource,
  "The requested managed instance resource state."
);
@@doc(
  ManagedInstances.update::parameters.properties,
  "The requested managed instance resource state."
);
@@doc(
  ManagedInstances.validateAzureKeyVaultEncryptionKey::parameters.body,
  "The validate azure key vault encryption key parameters."
);
@@doc(
  ManagedInstances.create::parameters.body,
  "The requested TDE certificate to be created or updated."
);
