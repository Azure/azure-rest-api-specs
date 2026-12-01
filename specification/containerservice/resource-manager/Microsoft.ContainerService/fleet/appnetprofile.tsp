import "@azure-tools/typespec-azure-core";
import "./selector.tsp";

using Azure.ResourceManager;
using Azure.ResourceManager.Foundations;
using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;

namespace Microsoft.ContainerService;

@doc("An AppNet profile configures application networking for selected Fleet members.")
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

@doc("The properties of an AppNet profile.")
@added(Versions.v2027_02_02_preview)
model AppNetProfileProperties {
  @doc("The status of the last operation on the AppNet profile.")
  @visibility(Lifecycle.Read)
  provisioningState?: AppNetProfileProvisioningState;

  @doc("""
    Selects Fleet members using key/value label expressions with the `=` operator.
    An omitted selector or an empty `byLabel` selects no members. PUT replaces the selector.
    Membership changes take effect only when the apply operation is called.
    """)
  @visibility(Lifecycle.Create, Lifecycle.Read)
  memberSelector?: MemberSelector;

  @doc("""
    The associated AppNet resource and details of the last profile operation.
    This status does not report network connectivity or health.
    """)
  @visibility(Lifecycle.Read)
  status?: AppNetProfileStatus;
}

@doc("The provisioning state of the AppNet profile resource.")
@added(Versions.v2027_02_02_preview)
@Azure.Core.lroStatus
union AppNetProfileProvisioningState {
  string,
  ResourceProvisioningState,

  @doc("The AppNet profile and its associated AppNet resource are being created.")
  Creating: "Creating",

  @doc("The AppNet profile is being applied to the selected Fleet members.")
  Applying: "Applying",

  @doc("The AppNet profile and its associated AppNet resources are being deleted.")
  Deleting: "Deleting",
}

@doc("The associated AppNet resource and details of the last profile operation.")
@added(Versions.v2027_02_02_preview)
model AppNetProfileStatus {
  @doc("""
    The resource ID of the AppNet managed by this profile. This value does not indicate whether
    provisioning or membership changes have completed. You cannot specify or replace this resource.
    """)
  @visibility(Lifecycle.Read)
  appNetResourceId?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.AppLink/appLinks";
    }
  ]>;

  @doc("The ID of the last operation on the AppNet profile.")
  @visibility(Lifecycle.Read)
  lastOperationId?: string;

  @doc("The error from the last operation on the AppNet profile.")
  @visibility(Lifecycle.Read)
  lastOperationError?: ErrorDetail;
}

@doc("Manages AppNet profiles within a Fleet.")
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

  @doc("""
    Deletes the AppNet profile, its AppNet memberships, and its associated AppNet resource.
    The AKS clusters are not deleted. After these resources are removed, the empty managed
    resource group is deleted if no remaining Fleet resource or pending operation requires it.
    """)
  delete is ArmResourceDeleteWithoutOkAsync<
    AppNetProfile,
    BaseParameters<AppNetProfile> & IfMatchParameters<AppNetProfile>
  >;

  listByFleet is ArmResourceListByParent<AppNetProfile>;

  @doc("""
    Applies the member selector to update AppNet membership and returns the AppNet profile
    when the operation completes.
    """)
  apply is ArmResourceActionAsync<
    AppNetProfile,
    void,
    AppNetProfile,
    BaseParameters<AppNetProfile> & IfMatchParameters<AppNetProfile>
  >;
}
