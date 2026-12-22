import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.Compute.WorkloadManager;

@@clientName(ProvisioningState, "WorkloadManagerProvisioningState", "csharp");
@@clientName(
  AggregateOperationStatus,
  "WorkloadSpaceAggregateOperationStatus",
  "csharp"
);
@@clientName(DependencyStatus, "WorkloadSpaceDependencyStatus", "csharp");
@@clientName(DependencyState, "WorkloadSpaceDependencyState", "csharp");
@@clientName(
  CapabilityDependencyStatus,
  "WorkloadSpaceCapabilityDependencyStatus",
  "csharp"
);
@@clientName(VersionPolicy, "WorkloadCapabilityVersionPolicy", "csharp");
@@clientName(CapabilityKind, "WorkloadCapabilityKind", "csharp");
@@clientName(EgressMode, "RuntimeEgressMode", "csharp");
@@clientName(CapacityProfile, "RuntimeLinkCapacityProfile", "csharp");
@@clientName(
  CapacityProfileUpdate,
  "RuntimeLinkCapacityProfilePatch",
  "csharp"
);
@@access(CapacityProfileUpdate, Access.public, "csharp");
@@clientName(CapabilitySetting, "WorkloadCapabilitySetting", "csharp");
@@clientName(CapabilityState, "WorkloadCapabilityState", "csharp");
@@clientName(CapabilityProperties, "WorkloadCapabilityProperties", "csharp");
@@clientName(Capability, "WorkloadCapability", "csharp");
@@clientName(CapabilityUpdate, "WorkloadCapabilityPatch", "csharp");
@@alternateType(
  WorkloadSpace.identity,
  Azure.ResourceManager.Foundations.ManagedServiceIdentity,
  "csharp"
);
@@clientName(
  RuntimeLinkMutableProperties.capacityProfile,
  "CapacityProfile",
  "csharp"
);
@@clientName(
  CapabilityMutableProperties.versionPolicy,
  "VersionPolicy",
  "csharp"
);

@@clientName(
  Microsoft.Compute.WorkloadManager,
  "ComputeWorkloadManagerMgmtClient",
  "python"
);
