import "@typespec/rest";
import "@typespec/http";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using TypeSpec.Rest;
using TypeSpec.Http;
using TypeSpec.Versioning;
using Azure.ResourceManager;
using Azure.ResourceManager.Foundations;

namespace Microsoft.Management;

/**
 * The provisioning state of the serviceGroup. For example, Running
 */
union ProvisioningState {
  string,

  /**
   * NotStarted
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  NotStarted: "NotStarted",

  /**
   * Running
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Running: "Running",

  /**
   * Succeeded
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Succeeded: "Succeeded",

  /**
   * Failed
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Failed: "Failed",

  /**
   * Canceled
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Canceled: "Canceled",
}

/**
 * The type of identity that created the resource.
 */
union CreatedByType {
  string,

  /**
   * User
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  User: "User",

  /**
   * Application
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Application: "Application",

  /**
   * ManagedIdentity
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  ManagedIdentity: "ManagedIdentity",

  /**
   * Key
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Key: "Key",
}

/**
 * The classification of a service group.
 */
@added(Versions.v2026_09_01_preview)
union ServiceGroupClassification {
  string,

  /**
   * A service group that owns names prefixed with its name and `::`.
   */
  Namespace: "Namespace",
}

/**
 * ServiceGroup creation request body parameters.
 */
model ServiceGroupProperties {
  /**
   * The provisioning state of the serviceGroup. For example, Running
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * The display name of the serviceGroup. For example, ServiceGroupTest1
   */
  displayName?: string;

  /**
   * The attributes of the serviceGroup.
   */
  @added(Versions.v2026_08_01)
  attributes?: ServiceGroupAttributes;

  /**
   * The classification of the service group. Set this to `Namespace` to own service group names prefixed with this service group's name and `::`. A namespace's own name cannot contain `::`. Set at creation and cannot be changed. PUT requests for an existing namespace must include its current classification; PATCH requests may omit it.
   */
  @added(Versions.v2026_09_01_preview)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  classification?: ServiceGroupClassification;

  /**
   * The details of the parent serviceGroup.
   */
  parent?: ParentServiceGroupProperties;
}

/**
 * The details of the parent serviceGroup.
 */
model ParentServiceGroupProperties {
  /**
   * The fully qualified ID of the parent serviceGroup.  For example, '/providers/Microsoft.Management/serviceGroups/TestServiceGroup'
   */
  resourceId?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Management/serviceGroups";
    }
  ]>;
}

/**
 * The attributes of the serviceGroup.
 */
@added(Versions.v2026_08_01)
model ServiceGroupAttributes {
  /** The criticality designation of the service group. Valid values range from 0 through 4. */
  @minValue(0)
  @maxValue(4)
  criticality?: int32;

  /**
   * The Azure region name of the service group (for example, 'eastus2'). Only supported on service groups of kind 'StorageGroup'. Cannot be changed once set.
   */
  @added(Versions.v2026_09_01_preview)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  memberLocationConstraint?: string;

  /**
   * The server-managed depth of the service group within its chain of StorageGroup ancestors. The top-most StorageGroup has a value of 1, and each StorageGroup child increases the value by 1. Only present on service groups of kind 'StorageGroup'.
   */
  @added(Versions.v2026_09_01_preview)
  @visibility(Lifecycle.Read)
  storageGroupDepthIndex?: int32;
}

/**
 * Response holding an array of service groups and a nextLink that supports pagination
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model ServiceGroupCollectionResponse is Azure.Core.Page<ServiceGroup>;

/**
 * Request body for the listDescendants action.
 */
@added(Versions.v2026_09_01_preview)
model ListDescendantsRequest {
  /**
   * An opaque continuation token returned in the previous response. Pass this
   * value unchanged to fetch the next page. Do not decode or modify it.
   */
  skipToken?: string;
}

/**
 * Response for the listDescendants action. Contains a page of service groups
 * plus an opaque skipToken for fetching subsequent pages.
 */
@added(Versions.v2026_09_01_preview)
model ListDescendantsResponse {
  /**
   * The page of descendant service groups.
   */
  value: ServiceGroup[];

  /**
   * Opaque pagination token. When present, more results are available; callers
   * must re-POST to the same listDescendants URL with this value in the request
   * body to fetch the next page. When absent, the current page is the last page.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/secret-prop" "skipToken is the standard Azure OData paging continuation token, not a secret. The linter flags it due to the 'Token' substring in the name; the property carries opaque pagination state and is not sensitive."
  skipToken?: string;
}

/**
 * Controls which members are returned by the listMembers action. Currently
 * only "allMembers" is supported. If omitted, the service behaves as if
 * "allMembers" was specified.
 */
@added(Versions.v2026_09_01_preview)
union ListMembersExpand {
  string,

  /**
   * Return all members of the service group.
   */
  AllMembers: "allMembers",
}

/**
 * Request body for the listMembers action.
 */
@added(Versions.v2026_09_01_preview)
model ListMembersRequest {
  /**
   * Controls which members are returned. Only "allMembers" is supported;
   * if omitted, the service defaults to "allMembers".
   */
  expand?: ListMembersExpand;

  /**
   * An opaque pagination token returned in the previous response's skipToken field.
   * Include this value in the request body to fetch the next page of results.
   */
  skipToken?: string;
}

/**
 * Response for the listMembers action. Contains a page of service group members
 * plus an opaque skipToken for fetching subsequent pages.
 */
@added(Versions.v2026_09_01_preview)
model ListMembersResponse {
  /**
   * Resource members found for the requested service group.
   */
  value: ServiceGroupMember[];

  /**
   * An opaque continuation token. When present, more results are available.
   * Pass this value unchanged in the next listMembers request. Do not decode or
   * modify it. This property is omitted when there are no more results.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/secret-prop" "skipToken is the standard Azure OData paging continuation token, not a secret. The linter flags it due to the 'Token' substring in the name; the property carries opaque pagination state and is not sensitive."
  skipToken?: string;

  /**
   * Warnings for subscriptions that were skipped while producing partial results.
   */
  @identifiers(#["subscriptionId", "code"])
  warnings?: ListMembersWarning[];
}

/**
 * A resource member returned by the listMembers action.
 */
@added(Versions.v2026_09_01_preview)
model ServiceGroupMember {
  /**
   * The fully qualified Azure Resource Manager ID of the member. For example,
   * /subscriptions/{subId}/resourceGroups/{rgName}/providers/Microsoft.KeyVault/vaults/{vaultName}.
   */
  @visibility(Lifecycle.Read)
  id: Azure.Core.armResourceIdentifier;
}

/**
 * A warning produced when listMembers returns partial results.
 */
@added(Versions.v2026_09_01_preview)
model ListMembersWarning {
  /**
   * The subscription that was skipped.
   */
  subscriptionId: string;

  /**
   * The warning code. SubscriptionInaccessible indicates that the subscription
   * could not be read and was skipped while other accessible members were returned.
   */
  code: ListMembersWarningCode;

  /**
   * A caller-facing description of the warning.
   */
  message: string;
}

/**
 * The code for a listMembers partial-result warning.
 */
@added(Versions.v2026_09_01_preview)
union ListMembersWarningCode {
  string,

  /**
   * The subscription could not be read and was skipped while other accessible
   * members were returned.
   */
  SubscriptionInaccessible: "SubscriptionInaccessible",
}
