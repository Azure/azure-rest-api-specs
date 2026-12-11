import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./common/provisioningState.tsp";
import "./common/groupTypes.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.ResourceManager;
using Azure.Core;

namespace Microsoft.DeviceRegistry;

@added(Versions.v2026_11_02_preview)
@parentResource(Namespace)
@doc("A flexible grouping mechanism that allows devices to be grouped by their property values.")
model Group is TrackedResource<GroupProperties> {
  @doc("The name of the group.")
  @key("groupName")
  @segment("groups")
  @pattern("^[0-9a-zA-Z][a-zA-Z0-9-]*$")
  @path
  @minLength(3)
  @maxLength(63)
  name: string;
}

@@added(GroupType, Versions.v2026_11_02_preview);
@@added(GroupMembershipState, Versions.v2026_11_02_preview);
@@added(GroupPropertiesBase, Versions.v2026_11_02_preview);

@added(Versions.v2026_11_02_preview)
@doc("The group properties.")
model GroupProperties {
  ...GroupPropertiesBase;

  @doc("Provisioning state of the resource.")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

@added(Versions.v2026_11_02_preview)
@doc("Response for the get current member count operation.")
model GroupMemberCountResponse {
  @doc("The current count of members in the group.")
  count?: int64;
}

@added(Versions.v2026_11_02_preview)
@doc("Request body for listing current members of a namespace group.")
model GroupListMembersRequest {
  @doc("""
    Optional maximum number of group members to return in the requested page. The maximum page size is 1000 members.
    """)
  @maxValue(1000)
  pageSize?: int32;

  #suppress "@azure-tools/typespec-azure-resource-manager/secret-prop" "This is a paging cursor, not a credential or secret."
  @doc("Opaque continuation token from a previous listMembers response.")
  skipToken?: string;
}

@added(Versions.v2026_11_02_preview)
@doc("Response for the list members operation.")
model GroupListMembersResult {
  @doc("The group members returned in this page.")
  @identifiers(#["id"])
  members: GroupListMember[];

  #suppress "@azure-tools/typespec-azure-resource-manager/secret-prop" "This is a paging cursor, not a credential or secret."
  @doc("Opaque continuation token to use in the next listMembers request, if more results remain after the requested page.")
  skipToken?: string;
}

@added(Versions.v2026_11_02_preview)
@doc("An individual member of the group, returned as part of the list members operation.")
model GroupListMember {
  @doc("The ARM resource ID of the group member.")
  id: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.DeviceRegistry/namespaces/registryDevices";
    }
  ]>;
}

@added(Versions.v2026_11_02_preview)
model RefreshGroupMembersResult is ArmOperationStatus {
  @doc("The total count of members in the group after the refresh.")
  @visibility(Lifecycle.Read)
  totalMemberCount?: int64;

  @doc("The count of members added during the refresh.")
  @visibility(Lifecycle.Read)
  membersAddedCount?: int64;

  @doc("The count of members removed during the refresh.")
  @visibility(Lifecycle.Read)
  membersRemovedCount?: int64;

  @doc("The count of members that failed to be processed during the refresh.")
  @visibility(Lifecycle.Read)
  membersFailedCount?: int64;

  @doc("The timestamp of the last successful refresh.")
  @visibility(Lifecycle.Read)
  lastRefreshTimestamp?: utcDateTime;
}

alias RefreshMembersLroHeaders = Azure.Core.Foundations.RetryAfterHeader &
  ArmCombinedLroHeaders<FinalResult = RefreshGroupMembersResult>;

@added(Versions.v2026_11_02_preview)
@armResourceOperations
interface Groups {
  get is ArmResourceRead<Group>;
  createOrReplace is ArmResourceCreateOrReplaceSync<Group>;
  // Using 'ArmCustomPatchSync' instead of 'ArmResourcePatchSync' to define the correct patch payload for the resource.
  // This is a workaround to fix the patch payload that otherwise will expose the 'location' field (not present in patch),
  // since otherwise it extends the ARM TrackedResource type.
  update is ArmCustomPatchSync<
    Group,
    Azure.ResourceManager.Foundations.ResourceUpdateModel<
      Group,
      GroupProperties
    >
  >;
  delete is ArmResourceDeleteSync<Group>;
  listByNamespace is ArmResourceListByParent<Group>;

  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "The final response has no content, so 204 is returned."
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-response-mismatch" "Back compat: Preserve the existing 204 response and RefreshGroupMembersResult polling result, including member counts and refresh timing, rather than removing the typed result from the established refreshMembers contract."
  @doc("Refreshes the members of this group.")
  @useFinalStateVia("azure-async-operation")
  refreshMembers is ArmResourceActionNoContentAsync<
    Resource = Group,
    Request = void,
    LroHeaders = RefreshMembersLroHeaders
  >;

  @doc("Returns the current count of members of this group.")
  countMembers is ArmResourceActionSync<Group, void, GroupMemberCountResponse>;

  @doc("Lists the current members of a namespace group.")
  listMembers is ArmResourceActionSync<
    Group,
    GroupListMembersRequest,
    GroupListMembersResult
  >;
}
