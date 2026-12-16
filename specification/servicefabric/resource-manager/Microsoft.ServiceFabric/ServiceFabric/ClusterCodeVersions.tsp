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

namespace Microsoft.ServiceFabric;

@armResourceOperations(#{ omitTags: true })
interface ClusterVersionsOperationGroup {
  /**
   * Gets information about an available Service Fabric cluster code version.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorModel for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Plain operation to avoid LegacyOperations.Read creating duplicate ARM resource types"
  @tag("ClusterVersion")
  @summary("Gets information about a Service Fabric cluster code version available in the specified location.")
  @get
  get(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...Legacy.Provider,
    ...LocationResourceParameter,

    /**
     * The cluster code version.
     */
    @path
    @segment("clusterVersions")
    clusterVersion: string,
  ): ArmResponse<ClusterCodeVersionsListResult> | ErrorModel;

  /**
   * Gets information about an available Service Fabric cluster code version by environment.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorModel for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "Plain operation to avoid LegacyOperations.Read creating duplicate ARM resource types"
  @tag("ClusterVersion")
  @summary("Gets information about a Service Fabric cluster code version available for the specified environment.")
  @get
  getByEnvironment(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...Legacy.Provider,
    ...LocationResourceParameter,

    /**
     * The operating system of the cluster. The default means all.
     */
    @path
    @segment("environments")
    environment: ClusterVersionsEnvironment,

    /**
     * The cluster code version.
     */
    @path
    @segment("clusterVersions")
    clusterVersion: string,
  ): ArmResponse<ClusterCodeVersionsListResult> | ErrorModel;

  /**
   * Gets all available code versions for Service Fabric cluster resources by location.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.ServiceFabric.ClusterVersionsOperationGroup.list and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorModel for its error response."
  @tag("ClusterVersion")
  @summary("Gets the list of Service Fabric cluster code versions available for the specified location.")
  @get
  @action("clusterVersions")
  list is ArmProviderActionSync<
    Response = ClusterCodeVersionsListResult,
    Scope = SubscriptionActionScope,
    Parameters = LocationParameter,
    Error = ErrorModel
  >;
  /**
   * Gets all available code versions for Service Fabric cluster resources by environment.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.ServiceFabric.ClusterVersionsOperationGroup.listByEnvironment and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorModel for its error response."
  @tag("ClusterVersion")
  @summary("Gets the list of Service Fabric cluster code versions available for the specified environment.")
  @get
  @action("clusterVersions")
  listByEnvironment is ArmProviderActionSync<
    Response = ClusterCodeVersionsListResult,
    Scope = SubscriptionActionScope,
    Parameters = {
      ...LocationParameter;

      /**
       * The operating system of the cluster. The default means all.
       */
      @path
      @segment("environments")
      environment: ClusterVersionsEnvironment;
    },
    Error = ErrorModel
  >;
}

/**
 * The response of a ClusterCodeVersions list operation.
 */
model ClusterCodeVersionsListResult is ResourceListResult<ClusterCodeVersions>;

/**
 * The result of the Service Fabric runtime versions
 */
model ClusterCodeVersions {
  /**
   * The identification of the result
   */
  id?: string;

  /**
   * The name of the result
   */
  name?: string;

  /**
   * The result resource type
   */
  type?: string;

  /**
   * The detail of the Service Fabric runtime version result
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "x-ms-client-flatten requires exact property name"
  properties?: ClusterVersionDetails;
}

/**
 * The operating system or environment of the cluster version.
 */
union ClusterVersionsEnvironment {
  string,

  /**
   * Windows operating system
   */
  Windows: "Windows",

  /**
   * Linux operating system
   */
  Linux: "Linux",
}

/**
 * The detail of the Service Fabric runtime version result
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Brownfield resource that cannot be created/updated, no provisioning state"
model ClusterVersionDetails {
  /**
   * The Service Fabric runtime version of the cluster.
   */
  codeVersion?: string;

  /**
   * The date of expiry of support of the version.
   */
  supportExpiryUtc?: string;

  /**
   * Indicates if this version is for Windows or Linux operating system.
   */
  environment?: ClusterEnvironment;
}
