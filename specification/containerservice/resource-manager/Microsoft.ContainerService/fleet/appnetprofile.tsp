import "@azure-tools/typespec-azure-core";
import "./selector.tsp";

using Azure.ResourceManager;
using Azure.ResourceManager.Foundations;
using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;

namespace Microsoft.ContainerService;

/** Fleet-managed ambient application networking backed by an AppNet resource. */
@added(Versions.v2027_02_02_preview)
@parentResource(Fleet)
model AppNetProfile
  is Azure.ResourceManager.ProxyResource<AppNetProfileProperties> {
  ...ResourceNameParameter<
    AppNetProfile,
    KeyName = "appnetProfileName",
    SegmentName = "appnetProfiles",
    NamePattern = "^[a-z0-9]([-a-z0-9]{0,61}[a-z0-9])?$"
  >;
  ...EntityTagProperty;
}

/** Desired membership and service-owned state for an AppNet profile. */
@added(Versions.v2027_02_02_preview)
model AppNetProfileProperties {
  /** The status of the last operation on the AppNet profile. */
  @visibility(Lifecycle.Read)
  provisioningState?: AppNetProfileProvisioningState;

  /**
   * Select Fleet members using key/value label expressions with the `=` operator.
   * An omitted selector or an empty byLabel selects no members. PUT replaces the desired
   * selector; membership changes only when apply is called.
   */
  @visibility(Lifecycle.Create, Lifecycle.Read)
  memberSelector?: MemberSelector;

  /** Service-owned backing resource and last operation details, not connectivity or health. */
  @visibility(Lifecycle.Read)
  status?: AppNetProfileStatus;
}

/** The provisioning state of the AppNet profile resource. */
@added(Versions.v2027_02_02_preview)
@Azure.Core.lroStatus
union AppNetProfileProvisioningState {
  string,
  ResourceProvisioningState,

  /** The AppNet profile is being applied to the selected Fleet members. */
  Applying: "Applying",
}

/** Service-owned backing resource and last operation details for the AppNet profile. */
@added(Versions.v2027_02_02_preview)
model AppNetProfileStatus {
  /**
   * The service-owned backing AppNet resource ID. Its presence does not indicate successful
   * provisioning or membership apply. Customers cannot supply or replace the backing resource.
   */
  @visibility(Lifecycle.Read)
  appNetResourceId?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.AppLink/appLinks";
    }
  ]>;

  /** The last operation ID for the AppNet profile. */
  @visibility(Lifecycle.Read)
  lastOperationId?: string;

  /** The customer-safe error from the last operation on the AppNet profile. */
  @visibility(Lifecycle.Read)
  lastOperationError?: ErrorDetail;
}

/** Manage AppNet profiles within a Fleet. */
@added(Versions.v2027_02_02_preview)
@armResourceOperations
interface AppNetProfiles {
  get is ArmResourceRead<AppNetProfile>;

  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    AppNetProfile,
    BaseParameters<AppNetProfile> &
      IfMatchParameters<AppNetProfile> &
      IfNoneMatchParameters<AppNetProfile>
  >;

  /**
   * Delete the profile, backing membership, and backing AppNet resource without deleting AKS clusters.
   * After backing cleanup completes, delete the empty shared managed resource group only when no
   * remaining Fleet resource or pending operation requires it. Coordinate group deletion with
   * concurrent creation; an empty resource listing alone does not prove cleanup is complete.
   */
  delete is ArmResourceDeleteWithoutOkAsync<
    AppNetProfile,
    BaseParameters<AppNetProfile> & IfMatchParameters<AppNetProfile>
  >;

  listByFleet is ArmResourceListByParent<AppNetProfile>;

  /** Apply the desired selector through AppNet and return the final AppNet profile result. */
  apply is ArmResourceActionAsync<
    AppNetProfile,
    void,
    AppNetProfile,
    BaseParameters<AppNetProfile> & IfMatchParameters<AppNetProfile>
  >;
}
