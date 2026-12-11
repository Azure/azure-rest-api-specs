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
 * Managed compute capacity information for Cognitive Services managed compute deployments.
 * Provides available accelerator capacity per type and region at the subscription level.
 */
@added(Versions.v2026_03_15_preview)
@removed(Versions.v2026_05_01)
@added(Versions.v2026_05_15_preview)
@removed(Versions.v2026_07_01)
@added(Versions.v2026_07_15_preview)
@removed(Versions.v2026_09_01)
@added(Versions.v2026_09_15_preview)
@subscriptionResource
model ManagedComputeCapacity
  is Azure.ResourceManager.ProxyResource<ManagedComputeCapacityProperties> {
  ...ResourceNameParameter<
    Resource = ManagedComputeCapacity,
    KeyName = "managedComputeCapacityName",
    SegmentName = "managedComputeCapacities",
    NamePattern = ""
  >;
}

/** Filters used when listing managed compute capacity for a subscription. */
@added(Versions.v2026_03_15_preview)
@removed(Versions.v2026_05_01)
@added(Versions.v2026_05_15_preview)
@removed(Versions.v2026_07_01)
@added(Versions.v2026_07_15_preview)
@removed(Versions.v2026_09_01)
@added(Versions.v2026_09_15_preview)
model ManagedComputeCapacityListParameters {
  /**
   * The offer name to query capacity for (required).
   */
  @query("offer")
  offer: string;

  /**
   * Optional accelerator type filter to narrow results to a specific accelerator type.
   */
  @query("acceleratorType")
  acceleratorType?: string;

  /**
   * Optional deployment resource ID. When provided, returns capacity for the specific region
   * where the deployment is hosted rather than the best available region.
   */
  @query("deploymentId")
  deploymentId?: string;

  /**
   * Optional Azure location used to select a DataZone scope. Without a deployment ID,
   * omitted or blank location returns Global and both US and EU DataZone capacities.
   * A supported location returns Global and the matching DataZone capacities; an
   * unsupported location returns Global capacity only. With a deployment ID, a
   * nonblank location must match the parent account location, ignoring case and
   * surrounding whitespace, or the request returns HTTP 400. Capacity is still
   * returned for the deployment's backend region.
   */
  @added(Versions.v2026_11_01)
  @query("location")
  location?: string;

  /**
   * Optional managed compute capacity reservation ARM resource ID. When provided, returns only the free
   * capacity held by that reservation, for its accelerator type and scope. Cannot be combined
   * with `deploymentId` or `location`; `acceleratorType`, if set, must match the reservation, and
   * `offer` must be empty or match its SKU. Conflicting filters return `400 InvalidCapacityFilter`;
   * a missing reservation returns `404 ReservationNotFound`. A `Requested` reservation holds no
   * accelerators and returns zero availability. In reservation-filtered results,
   * `availableAccelerators` and `totalAvailableAccelerators` count accelerators (GPUs), while each
   * `deploymentSizeCapacities[].totalAvailableCapacity` and `largestDeploymentCapacity` count model
   * instances of that size; for example, 16 free GPUs yield 16 one-GPU, 4 four-GPU, or 2 eight-GPU
   * instances.
   */
  @added(Versions.v2027_02_15_preview)
  @query("reservationId")
  reservationId?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.CognitiveServices/managedComputeCapacityReservations";
    }
  ]>;
}

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "'ManagedComputeCapacities' is a read-only resource type that does not support delete operations"
@added(Versions.v2026_03_15_preview)
@removed(Versions.v2026_05_01)
@added(Versions.v2026_05_15_preview)
@removed(Versions.v2026_07_01)
@added(Versions.v2026_07_15_preview)
@removed(Versions.v2026_09_01)
@added(Versions.v2026_09_15_preview)
@armResourceOperations(#{ omitTags: true })
interface ManagedComputeCapacities {
  /**
   * Gets the managed compute capacities for a subscription. Returns available capacity
   * per accelerator type, including deployment size information.
   */
  @tag("ManagedComputeCapacities")
  list is ArmResourceListByParent<
    ManagedComputeCapacity,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Parameters = ManagedComputeCapacityListParameters,
    Response = ManagedComputeCapacityListResult
  >;
}

@@doc(
  ManagedComputeCapacity.name,
  "The name of the managed compute capacity resource."
);
@@doc(
  ManagedComputeCapacity.properties,
  "Properties of the managed compute capacity resource."
);
