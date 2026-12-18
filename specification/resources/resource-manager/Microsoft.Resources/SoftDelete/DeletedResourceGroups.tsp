import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./models.tsp";
import "./DeletedResourcesDefinition.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

namespace Microsoft.Resources;

/** Provisioning state of the deleted resource group. */
@added(Versions.v2026_10_01_preview)
union DeletedResourceGroupProvisioningState {
  string,

  /** DeletedResourceGroup soft delete or recovery has succeeded. */
  Succeeded: "Succeeded",

  /** DeletedResourceGroup soft delete or recovery has failed. */
  Failed: "Failed",

  /** DeletedResourceGroup operation was canceled. */
  Canceled: "Canceled",

  /** DeletedResourceGroup is being soft deleted. */
  SoftDeleting: "SoftDeleting",

  /** DeletedResourceGroup is being recovered. */
  Recovering: "Recovering",

  /** DeletedResourceGroup is being purged. */
  Deleting: "Deleting",
}

/** Deleted resource group properties. */
@added(Versions.v2026_10_01_preview)
model DeletedResourceGroupProperties {
  /** Unique identifier for the soft-deleted resource group. */
  @visibility(Lifecycle.Read)
  deletedResourceGroupId: uuid;

  /** Name of the original resource group before it was soft deleted. */
  @visibility(Lifecycle.Read)
  originalResourceGroupName: string;

  /** Azure region where the original resource group was located. */
  @visibility(Lifecycle.Read)
  originalResourceGroupLocation: azureLocation;

  /** Provisioning state of the soft-deleted resource group record. */
  @visibility(Lifecycle.Read)
  provisioningState?: DeletedResourceGroupProvisioningState;

  /** The time at which the deleted resource group will be permanently purged. */
  @visibility(Lifecycle.Read)
  purgeTime: utcDateTime;

  /** The time at which the original resource group was soft deleted. */
  @visibility(Lifecycle.Read)
  softDeletedTime: utcDateTime;
}

/** Deleted resource group information. */
@added(Versions.v2026_10_01_preview)
model DeletedResourceGroup is ProxyResource<DeletedResourceGroupProperties> {
  /** The unique identifier (GUID) of the soft-deleted resource group. This is not the original resource group name. */
  @key("deletedResourceGroupId")
  @segment("deletedResourceGroups")
  @pattern("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$")
  @visibility(Lifecycle.Read)
  @path
  name: string;
}

/** Status of a resource group undelete (recovery) operation. */
@added(Versions.v2026_10_01_preview)
union DeletedResourceGroupUndeleteStatus {
  string,

  /** The operation has been accepted and is in progress. */
  Accepted: "Accepted",

  /** The operation completed successfully. */
  Succeeded: "Succeeded",

  /** The operation failed. */
  Failed: "Failed",

  /** The operation was canceled. */
  Canceled: "Canceled",
}

/** Result of a resource group undelete (recovery) operation. */
@added(Versions.v2026_10_01_preview)
model DeletedResourceGroupUndeleteResult {
  /** The fully qualified ID of the resource group being recovered. */
  id: armResourceIdentifier<[
    {
      type: "Microsoft.Resources/resourceGroups";
    }
  ]>;

  /** The status of the undelete operation. */
  status: DeletedResourceGroupUndeleteStatus;
}

/** Paged list of deleted resource groups. */
@added(Versions.v2026_10_01_preview)
model DeletedResourceGroupListResult {
  /** The list of deleted resource groups. */
  @pageItems
  value: DeletedResourceGroup[];

  /** URL to retrieve the next page of results. */
  @nextLink
  nextLink?: url;
}

/**
 * Operations on soft-deleted resource groups.
 * Paths use the `/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/` root.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "subscription-scoped operations on soft-deleted records with custom purge/undelete actions; modeled with explicit @route rather than ARM resource templates"
@added(Versions.v2026_10_01_preview)
interface DeletedResourceGroups {
  /** Gets a soft deleted resource group record. */
  @route("/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}")
  @get
  get(
    ...SubscriptionIdParameter,
    ...ApiVersionParameter,

    /** The unique identifier (GUID) of the soft-deleted resource group. */
    @path deletedResourceGroupId: uuid,
  ): ArmResponse<DeletedResourceGroup> | ErrorResponse;

  /** Gets all soft-deleted resource group records in a subscription. */
  @route("/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups")
  @get
  @list
  listBySubscription(
    ...SubscriptionIdParameter,
    ...ApiVersionParameter,

    /** The maximum number of deleted resource groups to return. */
    @minValue(1)
    @maxValue(1000)
    @query("$top")
    top?: int32,

    /** The opaque continuation token returned in a previous nextLink, used to retrieve the next page of results. */
    @query("$skiptoken")
    skiptoken?: string,
  ): ArmResponse<DeletedResourceGroupListResult> | ErrorResponse;

  /** Recovers a soft-deleted resource group. */
  @route("/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}/undelete")
  @post
  undelete(
    ...SubscriptionIdParameter,
    ...ApiVersionParameter,

    /** The unique identifier (GUID) of the soft-deleted resource group. */
    @path deletedResourceGroupId: uuid,
  ):
    | ArmResponse<DeletedResourceGroupUndeleteResult>
    | ArmAcceptedLroResponse<
        "Resource operation accepted.",
        ArmLroLocationHeader<FinalResult = DeletedResourceGroupUndeleteResult> &
          Azure.Core.Foundations.RetryAfterHeader
      >
    | ErrorResponse;

  /** Permanently deletes a soft-deleted resource group. */
  @route("/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}/purge")
  @post
  purge(
    ...SubscriptionIdParameter,
    ...ApiVersionParameter,

    /** The unique identifier (GUID) of the soft-deleted resource group. */
    @path deletedResourceGroupId: uuid,
  ): OkResponse | ArmAcceptedLroResponse | NoContentResponse | ErrorResponse;
}

/**
 * Operations on soft-deleted resources scoped under a soft-deleted resource group.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "nested soft-deleted resource records under a deleted resource group; modeled with explicit @route rather than ARM resource templates"
@added(Versions.v2026_10_01_preview)
interface DeletedResourcesByDeletedResourceGroup {
  /** Gets a soft-deleted resource scoped under a soft-deleted resource group. */
  @route("/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}/deletedResources/{deletedResourceId}")
  @get
  get(
    ...SubscriptionIdParameter,
    ...ApiVersionParameter,

    /** The unique identifier (GUID) of the soft-deleted resource group. */
    @path deletedResourceGroupId: uuid,

    /** The unique identifier (GUID) of the soft-deleted resource. */
    @path deletedResourceId: string,
  ): ArmResponse<DeletedResourcesDefinition> | ErrorResponse;

  /** Lists all soft-deleted resources under a soft-deleted resource group. */
  @route("/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}/deletedResources")
  @get
  @list
  list(
    ...SubscriptionIdParameter,
    ...ApiVersionParameter,

    /** The unique identifier (GUID) of the soft-deleted resource group. */
    @path deletedResourceGroupId: uuid,

    /**
     * The filter to apply on the operation. Supported filters are resourceId eq '{value}' or resourceType eq '{value}'. Only the eq operator and a single key are supported; use '' to escape a single quote.
     */
    @query("$filter")
    filter?: string,

    /** The maximum number of deleted resources to return. */
    @minValue(1)
    @maxValue(1000)
    @query("$top")
    top?: int32,

    /** The opaque continuation token returned in a previous nextLink, used to retrieve the next page of results. */
    @query("$skiptoken")
    skiptoken?: string,
  ): ArmResponse<DeletedResourcesListResult> | ErrorResponse;

  /** Permanently purges a soft-deleted resource scoped under a soft-deleted resource group. */
  @route("/subscriptions/{subscriptionId}/providers/Microsoft.Resources/deletedResourceGroups/{deletedResourceGroupId}/deletedResources/{deletedResourceId}/purge")
  @post
  purge(
    ...SubscriptionIdParameter,
    ...ApiVersionParameter,

    /** The unique identifier (GUID) of the soft-deleted resource group. */
    @path deletedResourceGroupId: uuid,

    /** The unique identifier (GUID) of the soft-deleted resource. */
    @path deletedResourceId: string,
  ): OkResponse | ArmAcceptedLroResponse | NoContentResponse | ErrorResponse;
}
