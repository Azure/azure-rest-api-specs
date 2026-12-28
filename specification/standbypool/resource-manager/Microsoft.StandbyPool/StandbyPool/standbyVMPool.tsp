// -----------------------------------------------------------------------
// <copyright file="standbyVMPool.tsp" company="Microsoft Corporation">
// Copyright (c) Microsoft Corporation. All rights reserved.
// </copyright>
// -----------------------------------------------------------------------

import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./service.tsp";

using Azure.Core;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;

namespace Microsoft.StandbyPool;

@doc("A StandbyVirtualMachinePoolResource.")
model StandbyVirtualMachinePoolResource
  is TrackedResource<StandbyVirtualMachinePoolResourceProperties> {
  @pattern("^[a-zA-Z0-9-]{3,24}$")
  @key("standbyVirtualMachinePoolName")
  @segment("standbyVirtualMachinePools")
  @visibility(Lifecycle.Read)
  @doc("Name of the standby virtual machine pool")
  @path
  name: string;
}

@doc("Details of the StandbyVirtualMachinePool.")
model StandbyVirtualMachinePoolResourceProperties {
  @doc("Specifies the elasticity profile of the standby virtual machine pools.")
  @added(Microsoft.StandbyPool.Versions.`2023-12-01-preview`)
  elasticityProfile?: StandbyVirtualMachinePoolElasticityProfile;

  @doc("Specifies the desired state of virtual machines in the pool.")
  virtualMachineState: VirtualMachineState;

  @added(Microsoft.StandbyPool.Versions.`2026-04-01`)
  @doc("Specifies the distribution of virtual machine states in the pool when virtualMachineState is set to Mix.")
  vmStateDistribution?: VmStateDistribution;

  @doc("Specifies the fully qualified resource ID of a virtual machine scale set the pool is attached to.")
  @added(Microsoft.StandbyPool.Versions.`2023-12-01-preview`)
  attachedVirtualMachineScaleSetId?: armResourceIdentifier<[
    {
      type: "Microsoft.Compute/virtualMachineScaleSet";
    }
  ]>;

  @doc("The status of the last operation.")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

@doc("State of standby virtual machines")
union VirtualMachineState {
  string,

  @doc("The virtual machine is up and running.")
  Running: "Running",

  @doc("The virtual machine has released the lease on the underlying hardware and is powered off.")
  Deallocated: "Deallocated",

  @added(Microsoft.StandbyPool.Versions.`2025-03-01`)
  @doc("The virtual machine has released the lease on the underlying hardware and is powered off. Memory contents of the VM are stored in the OS disk.  When started again, applications and processes that were previously running in your VM resume from the state prior to hibernation.")
  Hibernated: "Hibernated",

  @added(Microsoft.StandbyPool.Versions.`2026-04-01`)
  @doc("The pool contains a mix of virtual machines in different states, as defined by the vmStateDistribution property.")
  Mix: "Mix",
}

@added(Microsoft.StandbyPool.Versions.`2026-04-01`)
@doc("Specifies the distribution of virtual machine states in the pool.")
model VmStateDistribution {
  @doc("Specifies the percentage of virtual machines in the Running state in the standby pool.")
  @minValue(0)
  @maxValue(100)
  runningPercent?: int32;

  @doc("Specifies the percentage of virtual machines in the Deallocated state in the standby pool.")
  @minValue(0)
  @maxValue(100)
  deallocatedPercent?: int32;

  @doc("Specifies the percentage of virtual machines in the Hibernated state in the standby pool.")
  @minValue(0)
  @maxValue(100)
  hibernatedPercent?: int32;
}

@added(Microsoft.StandbyPool.Versions.`2023-12-01-preview`)
@doc("Details of the elasticity profile.")
model StandbyVirtualMachinePoolElasticityProfile {
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  @doc("Specifies the maximum number of virtual machines in the standby virtual machine pool.")
  @minValue(0)
  @maxValue(2000)
  @removed(Microsoft.StandbyPool.Versions.`2025-10-01`)
  @renamedFrom(Microsoft.StandbyPool.Versions.`2025-10-01`, "maxReadyCapacity")
  oldMaxReadyCapacity: int64;

  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  @added(Microsoft.StandbyPool.Versions.`2025-10-01`)
  @doc("Specifies the maximum number of virtual machines in the standby virtual machine pool.")
  @minValue(0)
  maxReadyCapacity: int64;

  @added(Microsoft.StandbyPool.Versions.`2024-03-01-preview`)
  @doc("Specifies the desired minimum number of virtual machines in the standby virtual machine pool. MinReadyCapacity cannot exceed MaxReadyCapacity.")
  @minValue(0)
  @maxValue(2000)
  @removed(Microsoft.StandbyPool.Versions.`2025-10-01`)
  @renamedFrom(Microsoft.StandbyPool.Versions.`2025-10-01`, "minReadyCapacity")
  oldMinReadyCapacity?: int64;

  @added(Microsoft.StandbyPool.Versions.`2025-10-01`)
  @doc("Specifies the desired minimum number of virtual machines in the standby virtual machine pool. MinReadyCapacity cannot exceed MaxReadyCapacity.")
  @minValue(0)
  minReadyCapacity?: int64;

  @added(Microsoft.StandbyPool.Versions.`2025-10-01`)
  @doc("Specifies the duration to wait after virtual machine provisioning before the virtual machine becomes available for use. The duration should be specified in ISO 8601 format (e.g., PT2S for 2 seconds).")
  postProvisioningDelay?: string;

  @added(Microsoft.StandbyPool.Versions.`2025-10-01`)
  @doc("Specifies the dynamic sizing configuration.")
  dynamicSizing?: DynamicSizing;
}

@armResourceOperations
interface StandbyVirtualMachinePools {
  get is ArmResourceRead<StandbyVirtualMachinePoolResource>;
  #suppress "@azure-tools/typespec-azure-core/invalid-final-state" "MUST CHANGE ON NEXT UPDATE"
  @Azure.Core.useFinalStateVia("azure-async-operation")
  createOrUpdate is ArmResourceCreateOrUpdateAsync<
    StandbyVirtualMachinePoolResource,
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader
  >;
  delete is ArmResourceDeleteWithoutOkAsync<StandbyVirtualMachinePoolResource>;
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchSync<
    StandbyVirtualMachinePoolResource,
    Azure.ResourceManager.Foundations.ResourceUpdateModel<
      StandbyVirtualMachinePoolResource,
      StandbyVirtualMachinePoolResourceProperties
    >
  >;
  listByResourceGroup is ArmResourceListByParent<StandbyVirtualMachinePoolResource>;
  listBySubscription is ArmListBySubscription<StandbyVirtualMachinePoolResource>;
}
