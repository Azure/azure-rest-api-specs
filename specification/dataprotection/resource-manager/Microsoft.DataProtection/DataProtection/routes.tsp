// FIXME: Operations in this file are not detected as a resource operation, please confirm the conversion result manually

import "@azure-tools/typespec-azure-core";
import "@typespec/rest";

import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using TypeSpec.OpenAPI;

namespace Microsoft.DataProtection;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface BackupVaultsOperationGroup {
  /**
   * API to check for resource name availability
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published POST operation Microsoft.DataProtection.BackupVaultsOperationGroup.checkNameAvailability and its existing wire contract while ARM operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @summary("API to check for resource name availability")
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.DataProtection/locations/{location}/checkNameAvailability")
  @post
  checkNameAvailability(
    ...ApiVersionParameter,
    ...ResourceGroupParameter,
    ...SubscriptionIdParameter,
    ...LocationResourceParameter,

    /**
     * Check name availability request
     */
    @bodyRoot
    parameters: CheckNameAvailabilityRequest,
  ): ArmResponse<CheckNameAvailabilityResult> | CloudError;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface OperationResultOperationGroup {
  /**
   * Gets the operation result for a resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @summary("Gets the operation status for a resource.")
  @route("/subscriptions/{subscriptionId}/providers/Microsoft.DataProtection/locations/{location}/operationResults/{operationId}")
  @get
  get(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,

    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    @path
    operationId: string,

    ...LocationResourceParameter,
  ):
    | OperationJobExtendedInfo
    | {
        @statusCode _: 202;

        @header("Azure-AsyncOperation")
        azureAsyncOperation?: string;

        @header("Location")
        location?: string;

        @header("Retry-After")
        retryAfter?: int32;
      }
    | CloudError;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface OperationStatusOperationGroup {
  /**
   * Gets the operation status for a resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published GET operation Microsoft.DataProtection.OperationStatusOperationGroup.get and its existing wire contract while ARM operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @summary("Gets the operation status for a resource.")
  @route("/subscriptions/{subscriptionId}/providers/Microsoft.DataProtection/locations/{location}/operationStatus/{operationId}")
  @get
  get(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...LocationResourceParameter,

    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    @path
    operationId: string,
  ): ArmResponse<OperationResource> | CloudError;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface OperationStatusResourceGroupContextOperationGroup {
  /**
   * Gets the operation status for an operation over a ResourceGroup's context.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published GET operation Microsoft.DataProtection.OperationStatusResourceGroupContextOperationGroup.get and its existing wire contract while ARM operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @summary("Gets the operation status for an operation over a ResourceGroup's context.")
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.DataProtection/operationStatus/{operationId}")
  @get
  get(
    ...ApiVersionParameter,
    ...ResourceGroupParameter,
    ...SubscriptionIdParameter,

    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    @path
    operationId: string,
  ): ArmResponse<OperationResource> | CloudError;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface DataProtectionOperationGroup {
  /**
   * Validates if a feature is supported
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @summary("Validates if a feature is supported")
  @autoRoute
  checkFeatureSupport is ArmProviderActionSync<
    Request = FeatureValidationRequestBase,
    Response = FeatureValidationResponseBase,
    Scope = SubscriptionActionScope,
    Parameters = LocationResourceParameter,
    Error = CloudError
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface BackupInstancesOperationGroup {
  /**
   * Triggers Cross Region Restore for BackupInstance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published POST operation Microsoft.DataProtection.BackupInstancesOperationGroup.triggerCrossRegionRestore and its existing wire contract while ARM operation registration is migrated."
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.DataProtection/locations/{location}/crossRegionRestore")
  @post
  triggerCrossRegionRestore(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ResourceGroupParameter,
    ...LocationResourceParameter,

    /**
     * Request body for trigger CRR operation
     */
    @bodyRoot
    parameters: CrossRegionRestoreRequestObject,
  ):
    | OperationJobExtendedInfo
    | ArmAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders<FinalResult = OperationJobExtendedInfo>>
    | ErrorResponse;

  /**
   * Validates whether Cross Region Restore can be triggered for DataSource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published POST operation Microsoft.DataProtection.BackupInstancesOperationGroup.validateCrossRegionRestore and its existing wire contract while ARM operation registration is migrated."
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.DataProtection/locations/{location}/validateCrossRegionRestore")
  @post
  validateCrossRegionRestore(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ResourceGroupParameter,
    ...LocationResourceParameter,

    /**
     * Request body for operation
     */
    @bodyRoot
    parameters: ValidateCrossRegionRestoreRequestObject,
  ):
    | OperationJobExtendedInfo
    | ArmAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders<FinalResult = OperationJobExtendedInfo>>
    | ErrorResponse;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface FetchSecondaryRecoveryPointsOperationGroup {
  /**
   * Returns a list of Secondary Recovery Points for a DataSource in a vault, that can be used for Cross Region Restore.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published POST operation Microsoft.DataProtection.FetchSecondaryRecoveryPointsOperationGroup.list and its existing wire contract while ARM operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.DataProtection/locations/{location}/fetchSecondaryRecoveryPoints")
  @post
  @list
  list(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ResourceGroupParameter,
    ...LocationResourceParameter,

    /**
     * OData filter options.
     */
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing list POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    $filter?: string,

    /**
     * skipToken Filter.
     */
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing list POST contract uses $skipToken in the query; preserve wire compatibility."
    @query("$skipToken")
    $skipToken?: string,

    /**
     * Request body for operation
     */
    @bodyRoot
    parameters: FetchSecondaryRPsRequestParameters,
  ): ArmResponse<AzureBackupRecoveryPointResourceList> | CloudError;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface FetchCrossRegionRestoreJobOperationGroup {
  /**
   * Fetches the Cross Region Restore Job
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published POST operation Microsoft.DataProtection.FetchCrossRegionRestoreJobOperationGroup.get and its existing wire contract while ARM operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.DataProtection/locations/{location}/fetchCrossRegionRestoreJob")
  @post
  get(
    ...ApiVersionParameter,
    ...ResourceGroupParameter,
    ...SubscriptionIdParameter,
    ...LocationResourceParameter,

    /**
     * Request body for operation
     */
    @bodyRoot
    parameters: CrossRegionRestoreJobRequest,
  ): ArmResponse<AzureBackupJobResource> | CloudError;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface FetchCrossRegionRestoreJobsOperationGroup {
  /**
   * Fetches list of Cross Region Restore job belonging to the vault
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published POST operation Microsoft.DataProtection.FetchCrossRegionRestoreJobsOperationGroup.list and its existing wire contract while ARM operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.DataProtection/locations/{location}/fetchCrossRegionRestoreJobs")
  @post
  @list
  list(
    ...ApiVersionParameter,
    ...ResourceGroupParameter,
    ...SubscriptionIdParameter,
    ...LocationResourceParameter,

    /**
     * OData filter options.
     */
    #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing list POST contract uses $filter in the query; preserve wire compatibility."
    @query("$filter")
    $filter?: string,

    /**
     * Request body for operation
     */
    @bodyRoot
    parameters: CrossRegionRestoreJobsRequest,
  ): ArmResponse<AzureBackupJobResourceList> | CloudError;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface BackupInstancesExtensionRoutingOperationGroup {
  /**
   * Gets a list of backup instances associated with a tracked resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published GET operation Microsoft.DataProtection.BackupInstancesExtensionRoutingOperationGroup.list and its existing wire contract while ARM operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @route("/{+resourceId}/providers/Microsoft.DataProtection/backupInstances")
  @get
  @list
  list(
    ...ApiVersionParameter,

    /**
     * ARM path of the resource to be protected using Microsoft.DataProtection
     */
    @path
    resourceId: string,
  ): ArmResponse<BackupInstanceResourceList> | CloudError;
}
