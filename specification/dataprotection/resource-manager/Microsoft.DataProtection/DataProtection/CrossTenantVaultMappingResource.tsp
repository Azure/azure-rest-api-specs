import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";

import "./BackupVaultResource.tsp";
import "./BackupInstanceResource.tsp";
import "./AzureBackupRecoveryPointResource.tsp";
import "./AzureBackupJobResource.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.Versioning;
using TypeSpec.OpenAPI;

namespace Microsoft.DataProtection;

/**
 * State of a cross-tenant vault mapping.
 */
@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
union VaultMappingState {
  string,

  /**
   * The cross-tenant vault mapping is active.
   */
  Active: "Active",

  /**
   * The cross-tenant vault mapping is inactive.
   */
  Inactive: "Inactive",
}

/**
 * Cross-tenant vault mapping properties for cross-tenant restore.
 */
@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
model CrossTenantVaultMappingProperties {
  /**
   * ARM resource ID of the source backup vault whose data can be restored across tenants.
   */
  sourceVaultId: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.DataProtection/backupVaults";
    }
  ]>;

  /**
   * ResourceGuardOperationRequests on which the MUA (LAC) check will be performed.
   */
  resourceGuardOperationRequests?: string[];

  /**
   * Tenant ID of the source vault in the cross-tenant vault mapping.
   */
  @visibility(Lifecycle.Read)
  sourceTenantId?: string;

  /**
   * Provisioning state of the cross-tenant vault mapping.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/**
 * Response for the cross-tenant vault mapping status check, from the source vault side.
 */
@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
model CrossTenantVaultMappingStatusResponse {
  /**
   * Name of the cross-tenant vault mapping, if the source vault is mapped.
   */
  mappingName?: string;

  /**
   * Current state of the cross-tenant vault mapping.
   */
  mappingState?: VaultMappingState;
}

/**
 * List of cross-tenant vault mapping resources.
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "Composition is used here to reuse the common DppResourceList paging model."
@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
model CrossTenantVaultMappingList extends DppResourceList {
  /**
   * List of resources.
   */
  @pageItems
  value?: CrossTenantVaultMapping[];
}

/**
 * Cross-tenant vault mapping resource for cross-tenant restore.
 */
@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@parentResource(BackupVaultResource)
model CrossTenantVaultMapping
  is Azure.ResourceManager.ProxyResource<CrossTenantVaultMappingProperties> {
  ...ResourceNameParameter<
    Resource = CrossTenantVaultMapping,
    KeyName = "mappingName",
    SegmentName = "crossTenantVaultMappings",
    NamePattern = "^[A-Za-z][A-Za-z0-9]{1,99}$"
  >;
}

/**
 * Request body for the remove cross-tenant vault mapping action. Carries the Resource Guard
 * operation requests used for the MUA (multi-user authorization) check on the remove.
 */
@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
model CrossTenantVaultMappingRemoveRequest {
  /**
   * Properties of the remove cross-tenant vault mapping request.
   */
  properties?: CrossTenantVaultMappingRemoveRequestProperties;
}

/**
 * Properties of the remove cross-tenant vault mapping request.
 */
@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
model CrossTenantVaultMappingRemoveRequestProperties {
  /**
   * ResourceGuardOperationRequests on which the MUA (LAC) check will be performed for the remove.
   */
  resourceGuardOperationRequests?: string[];
}

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "Removal is a Resource Guard / MUA-gated critical operation modeled as a POST 'remove' action (not DELETE): its optional request body carries resourceGuardOperationRequests for multi-user authorization, mirroring other DPP MUA-gated actions and the shipped RSV cross-tenant vault mapping."
@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@armResourceOperations
interface DppCrossTenantVaultMappings {
  /**
   * Gets a cross-tenant vault mapping by name from the target vault.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<CrossTenantVaultMapping, Error = CloudError>;

  /**
   * Creates or updates a cross-tenant vault mapping under the target vault.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    CrossTenantVaultMapping,
    Error = CloudError
  >;

  /**
   * Lists the cross-tenant vault mappings under the target vault.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @list
  list is ArmResourceListByParent<
    CrossTenantVaultMapping,
    Response = ArmResponse<CrossTenantVaultMappingList>,
    Error = CloudError
  >;

  /**
   * Removes a cross-tenant vault mapping from the target vault.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @action("remove")
  remove is ArmResourceActionSync<
    CrossTenantVaultMapping,
    CrossTenantVaultMappingRemoveRequest,
    ArmNoContentResponse,
    Error = CloudError,
    OptionalRequestBody = true
  >;
}

@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@armResourceOperations
interface DppCrossTenantVaultMappingStatus {
  /**
   * Gets the status (Active/Inactive) of a cross-tenant vault mapping from the source vault side.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @action("crossTenantVaultMappingStatus")
  check is ArmResourceActionSync<
    BackupVaultResource,
    void,
    CrossTenantVaultMappingStatusResponse,
    Error = CloudError
  >;
}

@@doc(
  CrossTenantVaultMapping.name,
  "The name of the cross-tenant vault mapping."
);
@@doc(
  CrossTenantVaultMapping.properties,
  "CrossTenantVaultMapping properties."
);

// ---------------------------------------------------------------------------
// Cross-tenant pass-through legs. These reuse existing DPP body models
// (BackupInstanceResource, AzureBackupRecoveryPointResource, AzureBackupJobResource,
// OperationResource, OperationJobExtendedInfo) on deep routes under an active
// cross-tenant vault mapping. A TypeSpec resource can have only one @parentResource,
// so the existing body models cannot be re-parented under the mapping; LegacyOperations
// reuses them on the custom cross-tenant route without duplicating the resource type.
// ---------------------------------------------------------------------------

// Backup-instance level ops (list/get + restore/validateRestore/findRestorableTimeRanges),
// parented at /backupVaults/{vaultName}/crossTenantVaultMappings/{mappingName}.
@armResourceOperations
interface BackupInstanceFromCrossTenantVaultOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,
        ...KeysOf<ResourceNameParameter<
          Resource = BackupVaultResource,
          KeyName = "vaultName",
          SegmentName = "backupVaults",
          NamePattern = ""
        >>,
        ...KeysOf<ResourceNameParameter<
          Resource = CrossTenantVaultMapping,
          KeyName = "mappingName",
          SegmentName = "crossTenantVaultMappings",
          NamePattern = ""
        >>,
      },
      KeysOf<ResourceNameParameter<
        Resource = BackupInstanceResource,
        KeyName = "backupInstanceName",
        SegmentName = "backupInstances",
        NamePattern = ""
      >>
    > {}

// ---------------------------------------------------------------------------
// Cross-tenant READ projection (GET/LIST of backup instances under a mapping).
// SecretStoreResource.value is a write-time credential the service never
// populates or consumes (auth resolves from the Key Vault uri); it is excluded
// from the cross-tenant read surface per ARM API review (SEC-SECRET-DETECT).
// These variants SPREAD the shared models via OmitProperties, so future field
// additions to BackupInstance/SecretStoreResource flow through automatically;
// only the re-typed datasourceAuthCredentials leg is maintained by hand.
// This is purely additive — the shared in-tenant models are unchanged.
// ---------------------------------------------------------------------------

/**
 * Cross-tenant projection of SecretStoreResource used only by the cross-tenant
 * backup-instance read surface: the shared model minus `value` (a write-time
 * credential the service never returns). Spread keeps uri/secretStoreType in sync.
 */
@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
model CrossTenantSecretStoreResource {
  ...OmitProperties<SecretStoreResource, "value">;
}

/**
 * Cross-tenant projection of the authentication-credentials discriminated base,
 * forked so its secret-store subtype references the value-less
 * CrossTenantSecretStoreResource. Mirror any new AuthCredentials subtype here.
 */
@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@discriminator("objectType")
model CrossTenantAuthCredentials {
  /**
   * Type of the specific object - used for deserializing.
   */
  #suppress "@azure-tools/typespec-azure-core/no-string-discriminator" "Mirrors the shared AuthCredentials discriminator, which uses a string objectType."
  objectType: string;
}

/**
 * Cross-tenant projection of SecretStoreBasedAuthCredentials whose secret store
 * omits `value`.
 */
@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
model CrossTenantSecretStoreBasedAuthCredentials
  extends CrossTenantAuthCredentials {
  /**
   * Secret store resource (cross-tenant read projection, without `value`).
   */
  secretStoreResource?: CrossTenantSecretStoreResource;

  /**
   * Type of the specific object - used for deserializing.
   */
  objectType: "SecretStoreBasedAuthCredentials";
}

/**
 * Cross-tenant read projection of BackupInstance. Spreads the shared model so new
 * fields flow through automatically; only datasourceAuthCredentials is re-typed to
 * the value-less CrossTenantAuthCredentials chain.
 */
@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
model CrossTenantBackupInstance {
  ...OmitProperties<BackupInstance, "datasourceAuthCredentials">;

  /**
   * Credentials to use to authenticate with data source provider.
   */
  datasourceAuthCredentials?: CrossTenantAuthCredentials;
}

/**
 * BackupInstance resource as returned by the cross-tenant read surface; its
 * properties exclude SecretStoreResource.value.
 */
@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@parentResource(BackupVaultResource)
model CrossTenantBackupInstanceResource
  is Azure.ResourceManager.ProxyResource<CrossTenantBackupInstance> {
  ...ResourceNameParameter<
    Resource = CrossTenantBackupInstanceResource,
    KeyName = "backupInstanceName",
    SegmentName = "backupInstances",
    NamePattern = ""
  >;

  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "The cross-tenant read projection re-declares the ARM `tags` envelope property so its shape stays identical to the BackupInstanceResource it projects; it introduces no new envelope semantics and the property is unchanged from the shipped backup-instance resource."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "`tags` is modeled as Record<string> to match the shipped BackupInstanceResource tag contract exactly; the read-only cross-tenant projection must emit the identical open-string tag map and cannot substitute a closed model without breaking parity with the resource it mirrors."
  @doc("Proxy Resource tags.")
  tags?: Record<string>;
}

/**
 * Cross-tenant BackupInstance resource list response.
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "Composition is used here to reuse the common DppResourceList paging model."
@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
model CrossTenantBackupInstanceResourceList extends DppResourceList {
  /**
   * List of resources.
   */
  @pageItems
  value?: CrossTenantBackupInstanceResource[];
}

@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@armResourceOperations
interface BackupInstancesFromDppCrossTenantVault {
  /**
   * Lists the backup instances of the mapped source vault in a different tenant.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is BackupInstanceFromCrossTenantVaultOps.List<
    CrossTenantBackupInstanceResource,
    Response = ArmResponse<CrossTenantBackupInstanceResourceList>,
    OverrideErrorType = CloudError
  >;
}

@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@armResourceOperations
interface BackupInstanceFromDppCrossTenantVault {
  /**
   * Gets a backup instance of the mapped source vault in a different tenant.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is BackupInstanceFromCrossTenantVaultOps.Read<
    CrossTenantBackupInstanceResource,
    OverrideErrorType = CloudError
  >;
}

@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@armResourceOperations
interface RestoresFromDppCrossTenantVault {
  /**
   * Triggers restore for a backup instance of the mapped source vault in a different tenant.
   */
  @action("restore")
  trigger is BackupInstanceFromCrossTenantVaultOps.ActionAsync<
    BackupInstanceResource,
    AzureBackupRestoreRequest,
    OperationJobExtendedInfo,
    Response =
      | OperationJobExtendedInfo
      | ArmAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders<FinalResult = OperationJobExtendedInfo>>
  >;
}

@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@armResourceOperations
interface ValidateRestoreFromDppCrossTenantVault {
  /**
   * Validates whether restore can be triggered for a backup instance of the mapped source vault in a different tenant.
   */
  @action("validateRestore")
  trigger is BackupInstanceFromCrossTenantVaultOps.ActionAsync<
    BackupInstanceResource,
    ValidateRestoreRequestObject,
    OperationJobExtendedInfo,
    Response =
      | OperationJobExtendedInfo
      | ArmAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders<FinalResult = OperationJobExtendedInfo>>
  >;
}

@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@armResourceOperations
interface RestorableTimeRangesFromDppCrossTenantVault {
  /**
   * Finds the restorable time ranges for a backup instance of the mapped source vault in a different tenant.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @action("findRestorableTimeRanges")
  find is BackupInstanceFromCrossTenantVaultOps.ActionSync<
    BackupInstanceResource,
    AzureBackupFindRestorableTimeRangesRequest,
    ArmResponse<AzureBackupFindRestorableTimeRangesResponseResource>,
    OverrideErrorType = CloudError
  >;
}

// Recovery-point level ops (list/get), parented at the backup instance under the mapping.
@armResourceOperations
interface RecoveryPointFromCrossTenantVaultOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,
        ...KeysOf<ResourceNameParameter<
          Resource = BackupVaultResource,
          KeyName = "vaultName",
          SegmentName = "backupVaults",
          NamePattern = ""
        >>,
        ...KeysOf<ResourceNameParameter<
          Resource = CrossTenantVaultMapping,
          KeyName = "mappingName",
          SegmentName = "crossTenantVaultMappings",
          NamePattern = ""
        >>,
        ...KeysOf<ResourceNameParameter<
          Resource = BackupInstanceResource,
          KeyName = "backupInstanceName",
          SegmentName = "backupInstances",
          NamePattern = ""
        >>,
      },
      KeysOf<ResourceNameParameter<
        Resource = AzureBackupRecoveryPointResource,
        KeyName = "recoveryPointId",
        SegmentName = "recoveryPoints",
        NamePattern = ""
      >>
    > {}

@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@armResourceOperations
interface RecoveryPointsFromDppCrossTenantVault {
  /**
   * Lists the vault-tier recovery points for a backup instance of the mapped source vault in a different tenant.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is RecoveryPointFromCrossTenantVaultOps.List<
    AzureBackupRecoveryPointResource,
    Parameters = {
      /**
       * OData filter options.
       */
      @query("$filter")
      $filter?: string;
    },
    Response = ArmResponse<AzureBackupRecoveryPointResourceList>,
    OverrideErrorType = CloudError
  >;
}

@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@armResourceOperations
interface RecoveryPointFromDppCrossTenantVault {
  /**
   * Gets a vault-tier recovery point for a backup instance of the mapped source vault in a different tenant.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is RecoveryPointFromCrossTenantVaultOps.Read<
    AzureBackupRecoveryPointResource,
    OverrideErrorType = CloudError
  >;
}

// Job level ops (list/get), parented at the cross-tenant vault mapping.
@armResourceOperations
interface JobFromCrossTenantVaultOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,
        ...KeysOf<ResourceNameParameter<
          Resource = BackupVaultResource,
          KeyName = "vaultName",
          SegmentName = "backupVaults",
          NamePattern = ""
        >>,
        ...KeysOf<ResourceNameParameter<
          Resource = CrossTenantVaultMapping,
          KeyName = "mappingName",
          SegmentName = "crossTenantVaultMappings",
          NamePattern = ""
        >>,
      },
      KeysOf<ResourceNameParameter<
        Resource = AzureBackupJobResource,
        KeyName = "jobId",
        SegmentName = "backupJobs",
        NamePattern = ""
      >>
    > {}

@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@armResourceOperations
interface BackupJobsFromDppCrossTenantVault {
  /**
   * Lists the jobs of the mapped source vault in a different tenant.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is JobFromCrossTenantVaultOps.List<
    AzureBackupJobResource,
    Response = ArmResponse<AzureBackupJobResourceList>,
    OverrideErrorType = CloudError
  >;
}

@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@armResourceOperations
interface JobFromDppCrossTenantVault {
  /**
   * Gets a job of the mapped source vault in a different tenant.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is JobFromCrossTenantVaultOps.Read<
    AzureBackupJobResource,
    OverrideErrorType = CloudError
  >;
}

// Operation-status poller, parented at the backup instance under the mapping.
@armResourceOperations
interface BackupInstanceOperationStatusFromCrossTenantVaultOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,
        ...KeysOf<ResourceNameParameter<
          Resource = BackupVaultResource,
          KeyName = "vaultName",
          SegmentName = "backupVaults",
          NamePattern = ""
        >>,
        ...KeysOf<ResourceNameParameter<
          Resource = CrossTenantVaultMapping,
          KeyName = "mappingName",
          SegmentName = "crossTenantVaultMappings",
          NamePattern = ""
        >>,
        ...KeysOf<ResourceNameParameter<
          Resource = BackupInstanceResource,
          KeyName = "backupInstanceName",
          SegmentName = "backupInstances",
          NamePattern = ""
        >>,
      },
      KeysOf<ResourceNameParameter<
        Resource = BackupInstanceResource,
        KeyName = "operationId",
        SegmentName = "operationStatus",
        NamePattern = ""
      >>
    > {}

@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@armResourceOperations
interface BackupInstanceOperationStatusFromDppCrossTenantVault {
  /**
   * Gets the status of a cross-tenant operation (e.g. a cross-tenant restore) for a backup instance of the mapped source vault.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is BackupInstanceOperationStatusFromCrossTenantVaultOps.Read<
    OperationResource,
    OverrideErrorType = CloudError
  >;
}

/**
 * Accepted (202) response for the cross-tenant operation-result poller: carries the Location header
 * the caller polls (plus Retry-After) while the long-running operation is still in progress.
 */
@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
model CrossTenantOperationResultAcceptedResponse {
  /**
   * The HTTP 202 status code indicating the cross-tenant operation is still in progress.
   */
  @statusCode statusCode: 202;

  /**
   * The URL to poll for the operation result while it is still in progress.
   */
  @header("Location") location: string;

  /**
   * The recommended number of seconds to wait before polling again.
   */
  @header("Retry-After") retryAfter?: int32;
}

// Operation-result poller (Location-header LRO), parented at the backup instance under the mapping.
@armResourceOperations
interface BackupInstanceOperationResultFromCrossTenantVaultOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,
        ...KeysOf<ResourceNameParameter<
          Resource = BackupVaultResource,
          KeyName = "vaultName",
          SegmentName = "backupVaults",
          NamePattern = ""
        >>,
        ...KeysOf<ResourceNameParameter<
          Resource = CrossTenantVaultMapping,
          KeyName = "mappingName",
          SegmentName = "crossTenantVaultMappings",
          NamePattern = ""
        >>,
        ...KeysOf<ResourceNameParameter<
          Resource = BackupInstanceResource,
          KeyName = "backupInstanceName",
          SegmentName = "backupInstances",
          NamePattern = ""
        >>,
      },
      KeysOf<ResourceNameParameter<
        Resource = BackupInstanceResource,
        KeyName = "operationId",
        SegmentName = "operationResults",
        NamePattern = ""
      >>
    > {}

@added(Versions.v2026_08_31_preview)
@removed(Versions.v2027_01_01)
@armResourceOperations
interface BackupInstanceOperationResultFromDppCrossTenantVault {
  /**
   * Fetches the result of a cross-tenant operation (e.g. a cross-tenant restore) for a backup instance of the
   * mapped source vault - the leg the restore's Location header points at. Returns 202 with Location/Retry-After
   * while pending, and 200 with the operation result body when complete.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is BackupInstanceOperationResultFromCrossTenantVaultOps.Read<
    OperationJobExtendedInfo,
    Response =
      | ArmResponse<OperationJobExtendedInfo>
      | CrossTenantOperationResultAcceptedResponse,
    OverrideErrorType = CloudError
  >;
}

@@doc(
  RestoresFromDppCrossTenantVault.trigger::parameters.body,
  "Request body for operation"
);
@@doc(
  ValidateRestoreFromDppCrossTenantVault.trigger::parameters.body,
  "Request body for operation"
);
@@doc(
  RestorableTimeRangesFromDppCrossTenantVault.find::parameters.body,
  "Request body for operation"
);
