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
 * A managed compute capacity reservation for dedicated accelerator capacity.
 */
@added(Versions.v2026_11_15_preview)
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
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "Reservations require a custom SKU with a create-only name and a required positive capacity."
  sku: ManagedComputeCapacityReservationSku;
}

/** The SKU of a managed compute capacity reservation. */
@added(Versions.v2026_11_15_preview)
model ManagedComputeCapacityReservationSku {
  /** The managed compute offer. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  name: ManagedComputeCapacityReservationSkuName;

  /** The number of accelerators to reserve. */
  @minValue(1)
  capacity: int32;
}

/** The managed compute offer of a reservation. */
@added(Versions.v2026_11_15_preview)
union ManagedComputeCapacityReservationSkuName {
  string,

  /** Capacity may be placed in any eligible region. */
  GlobalManagedCompute: "GlobalManagedCompute",

  /** Capacity is placed within the data zone identified by `properties.scopeId`. */
  DataZoneManagedCompute: "DataZoneManagedCompute",
}

/** Properties of a managed compute capacity reservation. */
@added(Versions.v2026_11_15_preview)
model ManagedComputeCapacityReservationProperties {
  /** The reservation scope: an empty string for global capacity, or `US` or `EU` for a data zone. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  scopeId: string;

  /** The optional deadline for fulfilling the reservation request. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  requestExpiresAt?: utcDateTime;

  /** The number of accelerators available for deployments. */
  @visibility(Lifecycle.Read)
  availableCapacity?: int32;

  /** The number of accelerators currently used by deployments. */
  @visibility(Lifecycle.Read)
  usedCapacity?: int32;

  /** The provisioning state of the reservation. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /** The deployment-specific properties of the reservation. */
  deploymentTypeProperties: ManagedComputeCapacityReservationDeploymentTypeProperties;
}

/** Deployment-specific properties of a managed compute capacity reservation. */
@added(Versions.v2026_11_15_preview)
model ManagedComputeCapacityReservationDeploymentTypeProperties {
  /** The accelerator type to reserve, for example `H100_80GB`. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  acceleratorType: string;

  /** How the reserved accelerators are allocated. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  capacityAllocation: ManagedComputeCapacityReservationCapacityAllocation;

  /** The deployments attached to the reservation. */
  @visibility(Lifecycle.Read)
  attachedDeployments?: ManagedComputeCapacityReservationAttachedDeployments;
}

/** How reserved accelerators are allocated. */
@added(Versions.v2026_11_15_preview)
union ManagedComputeCapacityReservationCapacityAllocation {
  string,

  /** All reserved accelerators are allocated in one dedicated cluster. */
  Contiguous: "Contiguous",

  /** Reserved accelerators may be distributed across placement blocks. */
  Flexible: "Flexible",
}

/** Deployments attached to a managed compute capacity reservation. */
@added(Versions.v2026_11_15_preview)
model ManagedComputeCapacityReservationAttachedDeployments {
  /** The number of attached deployments. */
  count: int32;

  /** The attached deployments. */
  value?: unknown[];
}

/** The patch model for a managed compute capacity reservation. */
@added(Versions.v2026_11_15_preview)
model ManagedComputeCapacityReservationPatch {
  ...Azure.ResourceManager.Foundations.ArmTagsProperty;

  /** The reservation SKU update. Only capacity can be changed. */
  sku?: ManagedComputeCapacityReservationSkuPatch;
}

/** The SKU fields that can be updated. */
@added(Versions.v2026_11_15_preview)
model ManagedComputeCapacityReservationSkuPatch {
  /** The new number of accelerators to reserve. */
  @minValue(1)
  capacity?: int32;
}

/** Optional parameters for deleting a managed compute capacity reservation. */
@added(Versions.v2026_11_15_preview)
model ManagedComputeCapacityReservationDeleteParameters {
  /**
   * Whether to keep attached deployments. If capacity cannot safely be released, deletion fails with
   * `ReservationReleaseUnavailable` when true or `ReservationInUse` when false.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "The November RP delete handler explicitly accepts keepDeployments."
  @query("keepDeployments")
  keepDeployments?: boolean = false;
}

@added(Versions.v2026_11_15_preview)
@armResourceOperations
interface ManagedComputeCapacityReservations {
  /** Gets the specified managed compute capacity reservation. */
  get is ArmResourceRead<ManagedComputeCapacityReservation>;

  /** Creates or replaces a managed compute capacity reservation. */
  @Azure.Core.useFinalStateVia("original-uri")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    ManagedComputeCapacityReservation,
    LroHeaders = ArmAsyncOperationHeader<
      FinalResult = ManagedComputeCapacityReservation
    >
  >;

  /** Updates the tags or capacity of the specified managed compute capacity reservation. */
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
    PatchModel = ManagedComputeCapacityReservationPatch
  >;

  /** Deletes the specified managed compute capacity reservation. */
  delete is ArmResourceDeleteWithoutOkAsync<
    ManagedComputeCapacityReservation,
    Parameters = ManagedComputeCapacityReservationDeleteParameters,
    LroHeaders = ArmCombinedLroHeaders<ArmOperationStatus, void> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /** Lists managed compute capacity reservations in a resource group. */
  listByResourceGroup is ArmResourceListByParent<ManagedComputeCapacityReservation>;

  /** Lists managed compute capacity reservations in a subscription. */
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
