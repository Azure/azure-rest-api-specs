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

namespace Microsoft.CognitiveServices;

/**
 * A managed compute reservation that holds dedicated accelerator capacity for managed compute
 * deployments in a subscription.
 */
@added(Versions.v2027_02_15_preview)
model FoundryReservation is TrackedResource<FoundryReservationProperties> {
  ...ResourceNameParameter<
    Resource = FoundryReservation,
    KeyName = "reservationName",
    SegmentName = "FoundryReservations",
    NamePattern = "^[a-zA-Z0-9][a-zA-Z0-9_.-]*$"
  >;

  /**
   * The reservation SKU. `name` is the deployment type (`GlobalManagedCompute` or
   * `DataZoneManagedCompute`) and is immutable. `capacity` is the number of accelerators (GPUs)
   * to hold, minimum 1.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "CogSvc defines its own Sku model — using ResourceSkuProperty causes duplicate-client-name errors in Java/Python SDK generation due to collision with ARM common-type Sku"
  sku: Sku;
}

/** Properties of a managed compute reservation. */
@added(Versions.v2027_02_15_preview)
model FoundryReservationProperties {
  /**
   * The reservation scope. Empty for `GlobalManagedCompute`; the data zone (for example `US` or
   * `EU`) for `DataZoneManagedCompute`. Immutable after creation.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  scopeId?: string;

  /**
   * The time after which a reservation request that has not been fulfilled expires. Only
   * applies while the reservation is `Requested`. Immutable after creation.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  requestExpiresAt?: utcDateTime;

  /** The number of accelerators currently used by attached deployments. */
  @visibility(Lifecycle.Read)
  usedCapacity?: int32;

  /** The number of held accelerators not used by attached deployments. */
  @visibility(Lifecycle.Read)
  availableCapacity?: int32;

  /** The requested accelerator count while a resize is in progress. */
  @visibility(Lifecycle.Read)
  targetCapacity?: int32;

  /** The provisioning state of the reservation. */
  @visibility(Lifecycle.Read)
  provisioningState?: FoundryReservationProvisioningState;

  /** Details about the latest provisioning operation on the reservation. */
  @visibility(Lifecycle.Read)
  provisioningDetails?: FoundryReservationProvisioningDetails;

  /** The ARM resource ID of the reservation group that this reservation belongs to. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  reservationGroupId?: Azure.Core.armResourceIdentifier;

  /** Deployment type specific properties of the reservation. */
  deploymentTypeProperties: FoundryReservationDeploymentTypeProperties;
}

/** Deployment type specific properties of a managed compute reservation. */
@added(Versions.v2027_02_15_preview)
model FoundryReservationDeploymentTypeProperties {
  /** The accelerator type to hold, for example `H100_80GB`. Immutable after creation. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  acceleratorType: string;

  /** How held accelerators are allocated. Immutable after creation. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  capacityAllocation: FoundryReservationCapacityAllocation;

  /** The managed compute deployments attached to the reservation. */
  @visibility(Lifecycle.Read)
  attachedDeployments?: FoundryReservationAttachedDeployments;
}

/** How held accelerators are allocated for a managed compute reservation. */
@added(Versions.v2027_02_15_preview)
union FoundryReservationCapacityAllocation {
  string,

  /** All held accelerators are allocated in a single dedicated cluster. */
  Contiguous: "Contiguous",

  /** Held accelerators may be spread across placement blocks within the reservation scope. */
  Flexible: "Flexible",
}

/** The provisioning state of a managed compute reservation. */
@added(Versions.v2027_02_15_preview)
union FoundryReservationProvisioningState {
  string,
  ResourceProvisioningState,

  /** The reservation request has been accepted. */
  Accepted: "Accepted",

  /** The reservation request is waiting for capacity to be fulfilled. */
  Requested: "Requested",

  /** The reservation is being created. */
  Creating: "Creating",

  /** The reservation is being updated. */
  Updating: "Updating",

  /** The reservation is being deleted. */
  Deleting: "Deleting",
}

/** Details about the latest provisioning operation on a managed compute reservation. */
@added(Versions.v2027_02_15_preview)
model FoundryReservationProvisioningDetails {
  /** A machine-readable code describing the provisioning status. */
  code?: string;

  /** A human-readable message describing the provisioning status. */
  message?: string;

  /** The time of the last provisioning operation. */
  lastOperationTimestamp?: utcDateTime;
}

/** The managed compute deployments attached to a reservation. */
@added(Versions.v2027_02_15_preview)
model FoundryReservationAttachedDeployments {
  /** The number of attached deployments. */
  count: int32;

  /** The attached deployments. Returned on single-resource reads. */
  @identifiers(#["deploymentId"])
  value?: FoundryReservationAttachedDeployment[];
}

/** A managed compute deployment attached to a reservation. */
@added(Versions.v2027_02_15_preview)
model FoundryReservationAttachedDeployment {
  /** The ARM resource ID of the deployment. */
  deploymentId: string;

  /** The ARM resource ID of the project or account that owns the deployment. */
  projectId?: string;

  /** The model ID of the deployment. */
  modelId?: string;

  /** The number of reservation accelerators used by the deployment. */
  acceleratorCount: int64;

  /** The number of model instances of the deployment. */
  instanceCount?: int32;
}

/** The patch model for a managed compute reservation. */
@added(Versions.v2027_02_15_preview)
model FoundryReservationUpdate {
  ...Azure.ResourceManager.Foundations.ArmTagsProperty;

  /** The reservation SKU update. Only `capacity` can be changed. */
  sku?: FoundryReservationSkuUpdate;
}

/** The SKU update for a managed compute reservation. */
@added(Versions.v2027_02_15_preview)
model FoundryReservationSkuUpdate {
  /** The new number of accelerators to hold. */
  @minValue(1)
  capacity?: int32;
}

/** Optional parameters for deleting a managed compute reservation. */
@added(Versions.v2027_02_15_preview)
model FoundryReservationDeleteParameters {
  /**
   * When `true`, attached deployments are detached and kept as standalone deployments; when
   * `false` (default), deletion fails with `ReservationInUse` while deployments are attached.
   */
  @query("keepDeployments")
  keepDeployments?: boolean = false;
}

@added(Versions.v2027_02_15_preview)
@armResourceOperations
interface FoundryReservations {
  /**
   * Gets the specified managed compute reservation.
   */
  get is ArmResourceRead<FoundryReservation>;

  /**
   * Creates or replaces a managed compute reservation.
   */
  createOrUpdate is ArmResourceCreateOrReplaceAsync<FoundryReservation>;

  /**
   * Updates the capacity of the specified managed compute reservation.
   */
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchAsync<
    FoundryReservation,
    LroHeaders = ArmLroLocationHeader<
      Azure.Core.StatusMonitorPollingOptions<ArmOperationStatus>,
      FoundryReservation,
      string
    > &
      Azure.Core.Foundations.RetryAfterHeader &
      ArmAsyncOperationHeader,
    PatchModel = FoundryReservationUpdate
  >;

  /**
   * Deletes the specified managed compute reservation and releases its held capacity.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "Reservation delete can complete synchronously with 200 OK, or asynchronously with 202 Accepted and LRO headers."
  delete is ArmResourceDeleteWithoutOkAsync<
    FoundryReservation,
    Parameters = FoundryReservationDeleteParameters,
    LroHeaders = ArmCombinedLroHeaders<ArmOperationStatus, void> &
      Azure.Core.Foundations.RetryAfterHeader,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse<ArmCombinedLroHeaders<
          ArmOperationStatus,
          void
        > &
          Azure.Core.Foundations.RetryAfterHeader>
      | ArmDeletedNoContentResponse
  >;

  /**
   * Lists the managed compute reservations in a resource group.
   */
  listByResourceGroup is ArmResourceListByParent<FoundryReservation>;

  /**
   * Lists the managed compute reservations in a subscription.
   */
  listBySubscription is ArmListBySubscription<FoundryReservation>;
}

@@doc(FoundryReservation.name, "The name of the managed compute reservation.");
@@doc(
  FoundryReservation.properties,
  "Properties of the managed compute reservation."
);
@@doc(
  FoundryReservations.createOrUpdate::parameters.resource,
  "The managed compute reservation to create or replace."
);
@@doc(
  FoundryReservations.update::parameters.properties,
  "The managed compute reservation patch properties."
);
