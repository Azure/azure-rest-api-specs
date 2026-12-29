import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./ProtectionContainerResource.tsp";

using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.ResourceManager;
using Azure.ResourceManager.Legacy;
using TypeSpec.Http;

namespace Microsoft.RecoveryServices;
/**
 * Base class for backup items.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published ProtectedItemResource resource does not expose the standard ARM LIST operation."
#suppress "@azure-tools/typespec-azure-resource-manager/beyond-nesting-levels" "Backward compatibility with existing API structure."
@parentResource(ProtectionContainerResource)
model ProtectedItemResource is ProxyResource<ProtectedItem> {
  ...ResourceNameParameter<
    Resource = ProtectedItemResource,
    KeyName = "protectedItemName",
    SegmentName = "protectedItems",
    NamePattern = ""
  >;
  ...Azure.ResourceManager.Foundations.ArmTagsProperty;

  /** The geo-location where the resource lives */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "Optional location"
  @visibility(Lifecycle.Read, Lifecycle.Create)
  location?: Azure.Core.azureLocation;

  /**
   * Optional ETag.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "Backward compatibility for optional ETag"
  eTag?: string;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published ProtectedItemResource tracked resource does not expose a PATCH operation."
@armResourceOperations
interface ProtectedItems {
  /**
   * Provides the details of the backed up item. This is an asynchronous operation. To know the status of the operation,
   * call the GetItemOperationResult API.
   */
  get is ArmResourceRead<
    ProtectedItemResource,
    Parameters = {
      /**
       * OData filter options.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProtectedItems.get.$filter retains the $filter query parameter for GET operations; preserve wire compatibility."
      @query("$filter")
      $filter?: string;
    }
  >;

  /**
   * Enables backup of an item or to modifies the backup policy information of an already backed up item. This is an
   * asynchronous operation. To know the status of the operation, call the GetItemOperationResult API.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  createOrUpdate is ArmResourceCreateOrUpdateAsync<
    ProtectedItemResource,
    Parameters = {
      #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header
      `x-ms-authorization-auxiliary`?: string;
    },
    Response =
      | ArmResourceUpdatedResponse<ProtectedItemResource>
      | ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = ProtectedItemResource> &
          Azure.Core.Foundations.RetryAfterHeader>
  >;

  /**
   * Used to disable backup of an item within a container. This is an asynchronous operation. To know the status of the
   * request, call the GetItemOperationResult API.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteSync<
    ProtectedItemResource,
    Response =
      | ArmDeletedResponse
      | AcceptedResponse
      | ArmDeletedNoContentResponse
  >;
}

@armResourceOperations
interface Backups {
  /**
   * Triggers backup for specified backed up item. This is an asynchronous operation. To know the status of the
   * operation, call GetProtectedItemOperationResult API.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("backup")
  trigger is ArmResourceActionSync<
    ProtectedItemResource,
    BackupRequestResource,
    AcceptedResponse
  >;
}

@added(Versions.v2026_07_01)
@armResourceOperations
interface ConfigureSourceScan {
  /**
   * Configures source scan for a protected item. This is an asynchronous operation. To know the status of the
   * operation, call GetProtectedItemOperationResult API.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-response-mismatch" "Back compat: Preserve the existing shipped LRO response and final-result contract; aligning them would change generated OpenAPI and SDKs."
  @action("configureSourceScan")
  execute is ArmResourceActionAsync<
    ProtectedItemResource,
    ProtectedItemConfigureSourceScanRequest,
    OperationStatus,
    LroHeaders = ArmAsyncOperationHeader &
      ArmLroLocationHeader &
      Azure.Core.Foundations.RetryAfterHeader
  >;
}

@armResourceOperations
interface RecoveryPointsRecommendedForMove {
  /**
   * Lists the recovery points recommended for move to another tier
   */
  @action("recoveryPointsRecommendedForMove")
  @list
  list is ArmResourceActionSync<
    ProtectedItemResource,
    ListRecoveryPointsRecommendedForMoveRequest,
    ArmResponse<RecoveryPointResourceList>
  >;
}

@armResourceOperations
interface ProtectedItemOperationStatusOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,

        /** vaults */
        @path @segment("vaults") vaultName: string,

        /** backupFabrics */
        @path @segment("backupFabrics") fabricName: string,

        ...KeysOf<ResourceNameParameter<
          Resource = ProtectionContainerResource,
          KeyName = "containerName",
          SegmentName = "protectionContainers",
          NamePattern = ""
        >>,
        ...KeysOf<ResourceNameParameter<
          Resource = ProtectedItemResource,
          KeyName = "protectedItemName",
          SegmentName = "protectedItems",
          NamePattern = ""
        >>,
      },
      KeysOf<ResourceNameParameter<
        Resource = ProtectedItemResource,
        KeyName = "operationId",
        SegmentName = "operationsStatus",
        NamePattern = ""
      >>
    > {}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published ProtectedItemResource tracked resource does not expose a PATCH/PUT operation."
@armResourceOperations
interface ProtectedItemOperationStatuses {
  /**
   * Fetches the status of an operation such as triggering a backup, restore. The status can be in progress, completed
   * or failed. You can refer to the OperationStatus enum for all the possible states of the operation. Some operations
   * create jobs. This method returns the list of jobs associated with the operation.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing resource response contract for backward compatibility."
  get is ProtectedItemOperationStatusOps.Read<
    ProtectedItemResource,
    Response = ArmResponse<OperationStatus>
  >;
}

@armResourceOperations
interface ProtectedItemOperationResultOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,

        /** vaults */
        @path @segment("vaults") vaultName: string,

        /** backupFabrics */
        @path @segment("backupFabrics") fabricName: string,

        ...KeysOf<ResourceNameParameter<
          Resource = ProtectionContainerResource,
          KeyName = "containerName",
          SegmentName = "protectionContainers",
          NamePattern = ""
        >>,
        ...KeysOf<ResourceNameParameter<
          Resource = ProtectedItemResource,
          KeyName = "protectedItemName",
          SegmentName = "protectedItems",
          NamePattern = ""
        >>,
      },
      KeysOf<ResourceNameParameter<
        Resource = ProtectedItemResource,
        KeyName = "operationId",
        SegmentName = "operationResults",
        NamePattern = ""
      >>
    > {}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published ProtectedItemResource tracked resource does not expose a PATCH/PUT operation."
@armResourceOperations
interface ProtectedItemOperationResults {
  /**
   * Fetches the result of any operation on the backup item.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: This GET operation retains its existing 204 response."
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  get is ProtectedItemOperationResultOps.Read<
    ProtectedItemResource,
    Response =
      | ArmResponse<ProtectedItemResource>
      | AcceptedResponse
      | ArmNoContentResponse
  >;
}

@@doc(
  ProtectedItemResource.name,
  "Backed up item name whose details are to be fetched."
);
@@doc(ProtectedItemResource.properties, "ProtectedItemResource properties");
@@doc(
  ProtectedItems.createOrUpdate::parameters.resource,
  "resource backed up item"
);
@@doc(Backups.trigger::parameters.body, "resource backup request");
@@doc(
  RecoveryPointsRecommendedForMove.list::parameters.body,
  "List Recovery points Recommended for Move Request"
);
