import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./VirtualMachineScaleSet.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Common;

namespace Compute;
/**
 * The status of the latest virtual machine scale set rolling upgrade.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published RollingUpgradeStatusInfo resource does not expose the standard ARM LIST operation."
@singleton("latest")
@parentResource(VirtualMachineScaleSet)
model RollingUpgradeStatusInfo
  is Azure.ResourceManager.TrackedResource<RollingUpgradeStatusInfoProperties> {
  ...ResourceNameParameter<
    Resource = RollingUpgradeStatusInfo,
    KeyName = "rollingUpgrade",
    SegmentName = "rollingUpgrades",
    NamePattern = ""
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published RollingUpgradeStatusInfo tracked resource does not expose a PATCH/PUT operation."
@armResourceOperations(#{ omitTags: true })
@tag("VirtualMachineScaleSetRollingUpgrades")
interface RollingUpgradeStatusInfos {
  /**
   * Gets the status of the latest virtual machine scale set rolling upgrade.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  @operationId("VirtualMachineScaleSetRollingUpgrades_GetLatest")
  getLatest is ComputeResourceRead<RollingUpgradeStatusInfo>;
}

@@doc(RollingUpgradeStatusInfo.name, "");
@@doc(
  RollingUpgradeStatusInfo.properties,
  "The status of the latest virtual machine scale set rolling upgrade."
);
