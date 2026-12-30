import "@typespec/rest";
import "@typespec/http";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-resource-manager";

using TypeSpec.Rest;
using TypeSpec.Http;
using TypeSpec.Versioning;
using Azure.ResourceManager;
using Azure.ResourceManager.Foundations;

namespace Microsoft.Resources;

/**
 * State of the deletedResource.
 */
union DeletedResourceProvisioningState {
  string,

  /**
   * An async request on deleted resource has been accepted and is pending processing.
   */
  Accepted: "Accepted",

  /**
   * The soft deletion operation completed successfully and the deleted resource is now in a successful state.
   */
  Succeeded: "Succeeded",

  /**
   * The deletion failed.
   */
  Failed: "Failed",

  /**
   * The deletion was canceled.
   */
  Canceled: "Canceled",

  /**
   * The deleted resource is being purged.
   */
  @added(Versions.v2026_10_01_preview)
  Deleting: "Deleting",
}

/**
 * Localized display information for this particular operation.
 */
model OperationDisplay {
  /**
   * The localized friendly form of the resource provider name, e.g. "Microsoft Monitoring Insights" or "Microsoft Compute".
   */
  @visibility(Lifecycle.Read)
  provider?: string;

  /**
   * The localized friendly name of the resource type related to this operation. E.g. "Virtual Machines" or "Job Schedule Collections".
   */
  @visibility(Lifecycle.Read)
  resource?: string;

  /**
   * The concise, localized friendly name for the operation; suitable for dropdowns. E.g. "Create or Update Virtual Machine", "Restart Virtual Machine".
   */
  @visibility(Lifecycle.Read)
  operation?: string;

  /**
   * The short, localized friendly description of the operation; suitable for tool tips and detailed views.
   */
  @visibility(Lifecycle.Read)
  description?: string;
}

/**
 * Delete option properties
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "deleteOptions is a configuration singleton whose PUT completes synchronously, so it has no provisioningState; matches the shipped 2024-10-01-preview and 2025-03-01 contracts."
model DeleteOptionsProperties {
  /**
   * ISO 8601 duration format (e.g., P3Y6M4DT12H30M5S)
   */
  retentionTime?: string;
}

/**
 * Deleted Resource properties
 */
model DeletedResourcesProperties {
  /**
   * GUID representing deleted resource id.
   */
  @visibility(Lifecycle.Read)
  deletedResourceId?: string;

  /**
   * Resource location
   */
  originalResourceLocation?: string;

  /**
   * The fully qualified resource ID of the original resource. Ex: /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/subnets/{subnetName}
   */
  originalResourceId?: string;

  /**
   * State of the deletedResource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: DeletedResourceProvisioningState;

  /**
   * The time at which deleted resource should be purged.
   */
  @visibility(Lifecycle.Read)
  purgeTime?: utcDateTime;

  /**
   * The time at which original resource got deleted.
   */
  @visibility(Lifecycle.Read)
  softDeletedTime?: utcDateTime;
}
