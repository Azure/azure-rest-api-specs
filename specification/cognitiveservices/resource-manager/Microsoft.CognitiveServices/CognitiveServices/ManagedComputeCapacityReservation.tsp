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
 * A managed compute capacity reservation that holds dedicated accelerator capacity for managed compute
 * deployments in a subscription.
 */
@added(Versions.v2027_02_15_preview)
model ManagedComputeCapacityReservation is TrackedResource<
  ManagedComputeCapacityReservationProperties,
  PropertiesOptional = false
> {
  ...ResourceNameParameter<
    Resource = ManagedComputeCapacityReservation,
    KeyName = "reservationName",
    SegmentName = "managedComputeCapacityReservations",
    NamePattern = "^[a-zA-Z0-9][a-zA-Z0-9._-]{0,63}$"
  >;

  /** The reservation SKU. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "Reservations need a dedicated SKU with a create-only name and a required positive capacity; the shared Sku model allows neither."
  sku: ManagedComputeCapacityReservationSku;
}

/** The SKU of a managed compute capacity reservation. */
@added(Versions.v2027_02_15_preview)
model ManagedComputeCapacityReservationSku {
  /** The managed compute offer of the reservation. Immutable after creation. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  name: ManagedComputeCapacityReservationSkuName;

  /**
   * The number of accelerators (GPUs) to hold. While `properties.fulfillmentState` is
   * `Requested` or `Fulfilling`, this is the requested count; once `Fulfilled`, it is the held and
   * billed count. Delete the reservation
   * instead of resizing it to zero.
   */
  @minValue(1)
  capacity: int32;
}

/** The managed compute offer of a reservation. */
@added(Versions.v2027_02_15_preview)
union ManagedComputeCapacityReservationSkuName {
  string,

  /** Capacity may be placed in any eligible region. */
  GlobalManagedCompute: "GlobalManagedCompute",

  /** Capacity is placed within the data zone identified by `properties.scopeId`. */
  DataZoneManagedCompute: "DataZoneManagedCompute",
}

/** Properties of a managed compute capacity reservation. */
@added(Versions.v2027_02_15_preview)
model ManagedComputeCapacityReservationProperties {
  /**
   * The reservation scope: `""` (empty) for `GlobalManagedCompute`, or the data zone (`US` or
   * `EU`) for `DataZoneManagedCompute`. Required on create, including `""` for
   * `GlobalManagedCompute`, to stay consistent with the existing managed compute quota and
   * capacities `ScopeId` contract (`""` for Global, `US` or `EU` for data zones). Immutable after
   * creation.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  scopeId: string;

  /**
   * The deadline for fulfilling a reservation request that cannot be backed immediately. Must be
   * in the future and no later than one year after creation; otherwise the request is rejected
   * with `400 InvalidRequestExpiration`. If omitted, the service applies the one-year maximum.
   * If the deadline is reached while `properties.fulfillmentState` is `Requested`, the
   * fulfillment state moves to `Failed` with `fulfillmentDetails.code` set to
   * `ReservationRequestExpired`. It does not expire a `Fulfilled` reservation. Immutable after
   * creation.
   */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  requestExpiresAt?: utcDateTime;

  /** The number of accelerators currently used by attached deployments. */
  @visibility(Lifecycle.Read)
  usedCapacity?: int32;

  /** The number of held accelerators not used by attached deployments. */
  @visibility(Lifecycle.Read)
  availableCapacity?: int32;

  /**
   * The requested final accelerator count while the reservation is `Updating`. During the resize,
   * `sku.capacity` remains the currently held and billed count; on success `targetCapacity` is
   * committed to `sku.capacity` and cleared. Omitted otherwise.
   */
  @visibility(Lifecycle.Read)
  targetCapacity?: int32;

  /**
   * The provisioning state of the latest ARM operation on the reservation. It reaches the terminal
   * `Succeeded` state once the create (PUT) long-running operation completes, including when
   * capacity is unavailable and the request is durably recorded with `fulfillmentState` set to
   * `Requested`. Asynchronous capacity fulfillment is tracked by `fulfillmentState`.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ManagedComputeCapacityReservationProvisioningState;

  /**
   * The capacity fulfillment state of the reservation, independent of the ARM operation tracked
   * by `provisioningState`. Callers poll this property for asynchronous fulfillment:
   * `Requested` -> `Fulfilling` -> `Fulfilled`, or `Failed`.
   */
  @visibility(Lifecycle.Read)
  fulfillmentState?: ManagedComputeCapacityReservationFulfillmentState;

  /** Details about the latest capacity fulfillment status change on the reservation. */
  @visibility(Lifecycle.Read)
  fulfillmentDetails?: ManagedComputeCapacityReservationFulfillmentDetails;

  /**
   * Details about the latest ARM provisioning operation (create, update, or delete) on the
   * reservation. Capacity fulfillment status is reported in `fulfillmentDetails`.
   */
  @visibility(Lifecycle.Read)
  provisioningDetails?: ManagedComputeCapacityReservationProvisioningDetails;

  /** Deployment type specific properties of the reservation. */
  deploymentTypeProperties: ManagedComputeCapacityReservationDeploymentTypeProperties;
}

/** Deployment type specific properties of a managed compute capacity reservation. */
@added(Versions.v2027_02_15_preview)
model ManagedComputeCapacityReservationDeploymentTypeProperties {
  /** The accelerator type to hold, for example `H100_80GB`. Immutable after creation. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  acceleratorType: string;

  /** How held accelerators are allocated. Immutable after creation. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  capacityAllocation: ManagedComputeCapacityReservationCapacityAllocation;

  /**
   * The managed compute deployments attached to the reservation. Returned on both get and list
   * operations.
   */
  @visibility(Lifecycle.Read)
  @identifiers(#["deploymentId"])
  attachedDeployments?: ManagedComputeCapacityReservationAttachedDeployment[];
}

/** How held accelerators are allocated for a managed compute capacity reservation. */
@added(Versions.v2027_02_15_preview)
union ManagedComputeCapacityReservationCapacityAllocation {
  string,

  /** All held accelerators are allocated in a single dedicated cluster. */
  Contiguous: "Contiguous",

  /** Held accelerators may be spread across placement blocks within the reservation scope. */
  Flexible: "Flexible",
}

/** The provisioning state of a managed compute capacity reservation. */
@added(Versions.v2027_02_15_preview)
union ManagedComputeCapacityReservationProvisioningState {
  string,
  ResourceProvisioningState,

  /** The reservation request has been accepted. */
  Accepted: "Accepted",

  /** The reservation is being created. */
  Creating: "Creating",

  /** The reservation is being updated. */
  Updating: "Updating",

  /** The reservation is being deleted. */
  Deleting: "Deleting",
}

/** The capacity fulfillment state of a managed compute capacity reservation. */
@added(Versions.v2027_02_15_preview)
union ManagedComputeCapacityReservationFulfillmentState {
  string,

  /** The request is durably recorded and waiting for matching accelerator capacity. */
  Requested: "Requested",

  /** Matching capacity has been assigned and is being committed. */
  Fulfilling: "Fulfilling",

  /** Accelerator capacity is held and ready for deployment attachment. */
  Fulfilled: "Fulfilled",

  /**
   * Fulfillment failed, or `requestExpiresAt` was reached before capacity could be assigned. See
   * `fulfillmentDetails.code`, for example `ReservationRequestExpired`.
   */
  Failed: "Failed",
}

/** Details about the latest provisioning operation on a managed compute capacity reservation. */
@added(Versions.v2027_02_15_preview)
model ManagedComputeCapacityReservationProvisioningDetails {
  /** A machine-readable code describing the provisioning status. */
  code?: string;

  /** A human-readable message describing the provisioning status. */
  message?: string;

  /** The time of the last provisioning operation. */
  lastOperationTimestamp?: utcDateTime;
}

/** Details about the latest capacity fulfillment status change on a managed compute capacity reservation. */
@added(Versions.v2027_02_15_preview)
model ManagedComputeCapacityReservationFulfillmentDetails {
  /** A machine-readable code describing the fulfillment status. */
  code?: string;

  /** A human-readable message describing the fulfillment status. */
  message?: string;

  /** The time of the last fulfillment status update. */
  lastUpdatedTimestamp?: utcDateTime;
}

/** A managed compute deployment attached to a reservation. */
@added(Versions.v2027_02_15_preview)
model ManagedComputeCapacityReservationAttachedDeployment {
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

/** The patch model for a managed compute capacity reservation. */
@added(Versions.v2027_02_15_preview)
model ManagedComputeCapacityReservationUpdate {
  ...Azure.ResourceManager.Foundations.ArmTagsProperty;

  /**
   * The reservation SKU update. Only `capacity` can be changed; omitting `sku` or `sku.capacity`
   * leaves the capacity unchanged (for example, a tags-only update).
   */
  sku?: ManagedComputeCapacityReservationSkuUpdate;
}

/** The SKU update for a managed compute capacity reservation. */
@added(Versions.v2027_02_15_preview)
model ManagedComputeCapacityReservationSkuUpdate {
  /** The new number of accelerators to hold. */
  @minValue(1)
  capacity?: int32;
}

@added(Versions.v2027_02_15_preview)
@armResourceOperations
interface ManagedComputeCapacityReservations {
  /**
   * Gets the specified managed compute capacity reservation.
   */
  get is ArmResourceRead<ManagedComputeCapacityReservation>;

  /**
   * Creates or replaces a managed compute capacity reservation. Creation is a long-running operation that
   * returns `201 Created` with an `Azure-AsyncOperation` header. If matching capacity is
   * unavailable, the asynchronous operation reaches `Succeeded` once the request is durably
   * recorded, and the final resource has `provisioningState` set to `Succeeded` and
   * `fulfillmentState` set to `Requested`. Capacity fulfillment is then tracked through the
   * resource's `fulfillmentState` (`Requested` -> `Fulfilling` -> `Fulfilled`, or `Failed`), not
   * the operation.
   */
  createOrUpdate is ArmResourceCreateOrReplaceAsync<ManagedComputeCapacityReservation>;

  /**
   * Updates the tags or capacity of the specified managed compute capacity reservation. If the additional
   * capacity for a grow is unavailable, the operation fails with
   * `409 ReservationResizeCapacityUnavailable` and the reservation remains unchanged. Shrinking
   * below `usedCapacity` fails with `409 ReservationInUse`.
   */
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchAsync<
    ManagedComputeCapacityReservation,
    LroHeaders = ArmLroLocationHeader<
      Azure.Core.StatusMonitorPollingOptions<ArmOperationStatus>,
      ManagedComputeCapacityReservation,
      string
    > &
      Azure.Core.Foundations.RetryAfterHeader &
      ArmAsyncOperationHeader,
    PatchModel = ManagedComputeCapacityReservationUpdate
  >;

  /**
   * Deletes the specified managed compute capacity reservation and releases its held capacity.
   * Deleting a reservation whose `fulfillmentState` is `Requested` removes its pending request.
   * When `keepDeployments` is `false` or omitted, deletion fails with `409 ReservationInUse` while
   * deployments are attached.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Matches the live resource provider: DELETE with keepDeployments=true atomically detaches attached deployments as standalone pay-as-you-go deployments and deletes the reservation."
  delete is ArmResourceDeleteWithoutOkAsync<
    ManagedComputeCapacityReservation,
    Parameters = {
      /**
       * When `true`, atomically detaches the attached deployments as standalone pay-as-you-go
       * deployments (clearing `properties.reservationId` and resetting
       * `properties.growReservation` to `false` on each), releases the reservation's unused
       * capacity and quota, and deletes the reservation. If the service cannot safely hand over the
       * backing capacity of running deployments, the operation fails with
       * `409 ReservationReleaseUnavailable` and the reservation remains intact. When `false` or
       * omitted, deletion fails with `409 ReservationInUse` while deployments are attached.
       */
      @query
      keepDeployments?: boolean;
    },
    LroHeaders = ArmCombinedLroHeaders<ArmOperationStatus, void> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * Lists the managed compute capacity reservations in a resource group.
   */
  listByResourceGroup is ArmResourceListByParent<ManagedComputeCapacityReservation>;

  /**
   * Lists the managed compute capacity reservations in a subscription.
   */
  listBySubscription is ArmListBySubscription<ManagedComputeCapacityReservation>;
}

@@doc(
  ManagedComputeCapacityReservation.name,
  "The name of the managed compute capacity reservation."
);
@@doc(
  ManagedComputeCapacityReservation.properties,
  "Properties of the managed compute capacity reservation."
);
@@doc(
  ManagedComputeCapacityReservations.createOrUpdate::parameters.resource,
  "The managed compute capacity reservation to create or replace."
);
@@doc(
  ManagedComputeCapacityReservations.update::parameters.properties,
  "The managed compute capacity reservation patch properties."
);
