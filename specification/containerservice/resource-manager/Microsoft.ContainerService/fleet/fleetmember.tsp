import "@typespec/rest";
import "./helpers.tsp";
import "./filter-metadata.tsp";
import "./meshmember.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;
using TypeSpec.OpenAPI;

namespace Microsoft.ContainerService;

@doc("A member of the Fleet. It contains a reference to an existing Kubernetes cluster on Azure.")
@resource("members")
@parentResource(Fleet)
model FleetMember is ProxyResource<FleetMemberProperties> {
  @doc("The name of the Fleet member resource.")
  @pattern("^[a-z0-9]([-a-z0-9]*[a-z0-9])?$")
  @minLength(1)
  @maxLength(50)
  @key("fleetMemberName")
  @path
  @segment("members")
  @visibility(Lifecycle.Create, Lifecycle.Read)
  name: string;

  ...EntityTagProperty;
}

scalar ClusterResourceId
  extends Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.ContainerService/managedClusters",
    }
  ]>;

@doc("A member of the Fleet. It contains a reference to an existing Kubernetes cluster on Azure.")
model FleetMemberProperties {
  // adding a response header in the model currently impacts the model used in the List result model.
  // omitting it for now as response headers do not impact SDK generation.
  // ...EtagResponseEnvelope;

  @visibility(Lifecycle.Create, Lifecycle.Read)
  @doc("The ARM resource id of the cluster that joins the Fleet. Must be a valid Azure resource id. e.g.: '/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.ContainerService/managedClusters/{clusterName}'.")
  clusterResourceId: ClusterResourceId;

  @doc("The group this member belongs to for multi-cluster update management.")
  @pattern("^[a-z0-9]([-a-z0-9]*[a-z0-9])?$")
  @minLength(1)
  @maxLength(50)
  @added(Versions.v2023_03_15_preview)
  group?: string;

  @visibility(Lifecycle.Read)
  @doc("The status of the last operation.")
  provisioningState?: FleetMemberProvisioningState;

  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Records is the most semantically correct choice for this use-case"
  @added(Versions.v2025_04_01_preview)
  @doc("The labels for the fleet member.")
  labels?: Record<string>;

  @added(Versions.v2025_03_01)
  @visibility(Lifecycle.Read)
  @doc("Status information of the last operation for fleet member.")
  status?: FleetMemberStatus;

  @added(Versions.v2026_03_02_preview)
  @removed(Versions.v2026_06_01)
  @added(Versions.v2026_06_02_preview)
  @visibility(Lifecycle.Read)
  @doc("The Mesh Member Properties associated with this Fleet Member.")
  meshProperties?: MeshProperties;
}

@added(Versions.v2025_03_01)
@doc("Status information for the fleet member")
model FleetMemberStatus {
  @visibility(Lifecycle.Read)
  @doc("The last operation ID for the fleet member")
  lastOperationId?: string;

  @visibility(Lifecycle.Read)
  @doc("The last operation error of the fleet member")
  lastOperationError?: Azure.ResourceManager.Foundations.ErrorDetail;
}

@lroStatus
@doc("The provisioning state of the last accepted operation.")
union FleetMemberProvisioningState {
  string,
  ResourceProvisioningState,

  @doc("The provisioning state of a member joining a fleet.")
  Joining: "Joining",

  @doc("The provisioning state of a member leaving a fleet.")
  Leaving: "Leaving",

  @doc("The provisioning state of a member being updated.")
  Updating: "Updating",
}

@doc("Fields supported by the FleetMembers list filter. Values are profile names in the same Fleet.")
model FleetMemberFilterFields {
  @doc("Members associated with this ClusterMeshProfile.")
  @added(Versions.v2026_03_02_preview)
  @removed(Versions.v2026_06_01)
  @added(Versions.v2026_06_02_preview)
  clusterMeshProfile: string;

  @doc("Preview members matching this ClusterMeshProfile's selector on each returned page.")
  @added(Versions.v2026_03_02_preview)
  @removed(Versions.v2026_06_01)
  @added(Versions.v2026_06_02_preview)
  #suppress "@azure-tools/typespec-azure-core/casing-style" "The filter key is case-sensitive and contains a dot."
  `clusterMeshProfile.Selector`: string;

  @doc("Members associated with this IdentityBindingProfile.")
  @added(Versions.v2026_11_02_preview)
  identityBindingProfile: string;

  @doc("Preview members matching this IdentityBindingProfile's selector on each returned page.")
  @added(Versions.v2026_11_02_preview)
  #suppress "@azure-tools/typespec-azure-core/casing-style" "The filter key is case-sensitive and contains a dot."
  `identityBindingProfile.Selector`: string;
}

@doc("Field names for constructing a FleetMembers list filter. These are not complete filter expressions.")
@added(Versions.v2026_03_02_preview)
@removed(Versions.v2026_06_01)
@added(Versions.v2026_06_02_preview)
#suppress "@azure-tools/typespec-azure-core/no-enum" "These are named filter fragments for SDKs, not a wire parameter enum."
enum FleetMemberFilterKey {
  @doc("Members associated with this ClusterMeshProfile.")
  ClusterMeshProfile: "clusterMeshProfile",

  @doc("Preview members matching this ClusterMeshProfile's selector on each returned page.")
  ClusterMeshProfileSelector: "clusterMeshProfile.Selector",

  @doc("Members associated with this IdentityBindingProfile.")
  @added(Versions.v2026_11_02_preview)
  IdentityBindingProfile: "identityBindingProfile",

  @doc("Preview members matching this IdentityBindingProfile's selector on each returned page.")
  @added(Versions.v2026_11_02_preview)
  IdentityBindingProfileSelector: "identityBindingProfile.Selector",
}

@doc("The filter parameter for listing FleetMembers.")
model FleetMemberListFilterParameter {
  @query("$filter")
  @doc("Filter FleetMembers using '<field> eq <profileName>', for example 'clusterMeshProfile eq my-profile'. The clusterMeshProfile and clusterMeshProfile.Selector fields are available in 2026-03-02-preview, absent in 2026-06-01, and available again from 2026-06-02-preview. The identityBindingProfile and identityBindingProfile.Selector fields are available from 2026-11-02-preview. Profile fields select members associated with that profile. '.Selector' fields preview members matching its selector on each returned page; an empty page does not mean no later pages match. Supply one expression per $filter query parameter.")
  @fleetFilter(FleetMemberFilterKey, FleetMemberFilterFields, FleetFilterOperator.Equal)
  filter?: string;
}

@armResourceOperations
interface FleetMembers {
  get is ArmResourceRead<FleetMember>;

  #suppress "@azure-tools/typespec-azure-core/invalid-final-state" "must change at next release"
  @Azure.Core.useFinalStateVia("azure-async-operation")
  create is ArmResourceCreateOrUpdateAsync<
    FleetMember,
    Azure.ResourceManager.Foundations.BaseParameters<FleetMember> &
      IfMatchParameters<FleetMember> &
      IfNoneMatchParameters<FleetMember>,
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader
  >;

  #suppress "@azure-tools/typespec-providerhub/non-breaking-versioning" "Actual breaking change"
  @sharedRoute
  @added(Versions.v2023_03_15_preview)
  @removed(Versions.v2023_06_15_preview)
  update is ArmCustomPatchSync<
    FleetMember,
    Azure.ResourceManager.Foundations.ResourceUpdateModel<
      FleetMember,
      FleetMemberProperties
    >,
    Azure.ResourceManager.Foundations.BaseParameters<FleetMember> &
      IfMatchParameters<FleetMember>
  >;

  #suppress "@azure-tools/typespec-azure-core/no-openapi" "Use operationId to keep same name as deprecated sync operation"
  @sharedRoute
  @added(Versions.v2023_06_15_preview)
  @operationId("FleetMembers_Update")
  @Azure.Core.useFinalStateVia("original-uri")
  updateAsync is ArmCustomPatchAsync<
    FleetMember,
    Azure.ResourceManager.Foundations.ResourceUpdateModel<
      FleetMember,
      FleetMemberProperties
    >,
    Azure.ResourceManager.Foundations.BaseParameters<FleetMember> &
      IfMatchParameters<FleetMember>
  >;

  #suppress "deprecated" "Existing API"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "Existing API"
  @sharedRoute // why do we need to set shared route on delete? compiler complains with an error
  // All shared routes must agree on the value of the shared parameter.TypeSpec(@typespec/http/shared-inconsistency)
  delete is ArmResourceDeleteAsync<
    FleetMember,
    Azure.ResourceManager.Foundations.BaseParameters<FleetMember> &
      IfMatchParameters<FleetMember>
  >;

  /** List FleetMember resources by Fleet */
  listByFleet is ArmResourceListByParent<
    FleetMember,
    Parameters = TopQueryParameter &
      SkipTokenQueryParameter &
      FleetMemberListFilterParameter
  >;
}
