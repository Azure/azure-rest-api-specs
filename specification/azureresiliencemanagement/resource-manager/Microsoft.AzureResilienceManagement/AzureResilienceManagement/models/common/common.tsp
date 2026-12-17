import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using TypeSpec.Http;
using Azure.ResourceManager;
using Azure.ResourceManager.Foundations;
using Azure.Core;
using TypeSpec.Versioning;

@service(#{ title: "Microsoft.AzureResilienceManagement" })
@armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v5)
namespace Microsoft.AzureResilienceManagement;

alias ServiceGroupRoute = "/providers/Microsoft.Management/serviceGroups";

@added(Versions.v2026_11_30_preview)
@doc("The workload protected by a recovery configuration profile.")
union WorkloadType {
  @added(Versions.v2026_11_30_preview)
  @doc("An Azure virtual machine workload.")
  AzureVm: "AzureVm",

  @added(Versions.v2026_11_30_preview)
  @doc("A SQL database workload hosted in an Azure virtual machine.")
  SqlDatabaseInAzureVm: "SqlDatabaseInAzureVm",

  @added(Versions.v2026_11_30_preview)
  @doc("An SAP HANA workload hosted in an Azure virtual machine.")
  SapHanaInAzureVm: "SapHanaInAzureVm",

  @added(Versions.v2026_11_30_preview)
  @doc("An SAP ASE workload hosted in an Azure virtual machine.")
  SapAseInAzureVm: "SapAseInAzureVm",

  @added(Versions.v2026_11_30_preview)
  @doc("An Oracle workload hosted in an Azure virtual machine.")
  OracleInAzureVm: "OracleInAzureVm",

  @added(Versions.v2026_11_30_preview)
  @doc("An Azure Files workload.")
  AzureFileShare: "AzureFileShare",

  string,
}

@added(Versions.v2026_11_30_preview)
@doc("Specifies the resiliency type for recovery plan properties.")
union ResiliencyType {
  @added(Versions.v2026_11_30_preview)
  @doc("Infrastructure resiliency properties.")
  InfrastructureResiliency: "InfrastructureResiliency",

  @added(Versions.v2026_11_30_preview)
  @doc("Cyber resiliency properties.")
  CyberResiliency: "CyberResiliency",

  string,
}

@doc("Definition of associated identity linked with the various resources.")
model AssociatedIdentity {
  @doc("Identity type linked with the resource")
  type: Azure.ResourceManager.CommonTypes.ManagedServiceIdentityType;

  @doc("User assigned identity id linked with the resource")
  userAssignedIdentity?: armResourceIdentifier<[
    {
      type: "Microsoft.ManagedIdentity/userAssignedIdentities";
    }
  ]>;
}

@doc("The status of the current operation.")
@Azure.Core.lroStatus
union ProvisioningState {
  ResourceProvisioningState,

  @doc("Initial provisioning in progress")
  Provisioning: "Provisioning",

  @doc("Update in progress")
  Updating: "Updating",

  @doc("Deletion in progress")
  Deleting: "Deleting",

  @doc("Change accepted for processing")
  Accepted: "Accepted",

  @added(Versions.v2026_08_31_preview)
  @doc("The resource needs attention from the user.")
  NeedsAttention: "NeedsAttention",
}

/**
 * Query parameters for list operations.
 */
model QueryParameters {
  /**
   * Skip over when retrieving results.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skipToken query parameter in the operation contract."
  @query("$skipToken")
  skipToken?: string;

  /**
   * Number of elements to return when retrieving results.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
  @maxValue(100)
  @minValue(1)
  @query("$top")
  top?: int32;
}

@doc("ServiceGroup as parameter")
model ServiceGroupBaseParameters {
  @path
  @doc("The name of the service group.")
  @pattern("^[a-zA-Z0-9\\-_().~]{1,90}$")
  serviceGroupName: string;
}

@doc("ServiceGroup as parameter")
model ServiceGroupParameters is ServiceGroupBaseParameters {
  ...Azure.ResourceManager.CommonTypes.ApiVersionParameter;
}

@doc("ServiceGroup tenant as parameter")
model ServiceGroupTenantParameters is ServiceGroupBaseParameters {
  ...TenantBaseParameters;
  ...QueryParameters;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-path-segment-invalid-chars" "Existing Template"
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-key-invalid-chars" "Existing template"
@doc("Mandatory request headers.")
model RequiredRequestHeaders {
  @header
  @doc("A GUID that represents the Long Running OperationId.")
  operationId: string;
}

@doc("ServiceGroup tenant and request headers as parameter")
model ServiceGroupAndRequestHeadersParameters is ServiceGroupParameters {
  ...RequiredRequestHeaders;
}

@doc("Definition of Name Value collection.")
model AdditionalParameter {
  @doc("Name of the key")
  @pattern("^[a-zA-Z0-9-]{3,24}$")
  key: string;

  @doc("Value of the key")
  value: string;
}

@doc("Specifies the state of the recovery orchestration plan.")
union RecoveryPlanState {
  @doc("The recovery orchestration plan is currently being edited.")
  UnderEdit: "UnderEdit",

  @doc("The recovery orchestration plan is in a warning state.")
  Warning: "Warning",

  @doc("The recovery orchestration plan is ready.")
  Ready: "Ready",

  string,
}

// These are the common types used across the resource types in the Microsoft.AzureResilienceManagement namespace.
@doc("A state type that indicates inclusion of the resource with respect to the resiliency support.")
union ResourceInclusionState {
  @doc("A state that indicates the resource is included.")
  Included: "Included",

  @doc("A state that indicates the resource is excluded.")
  Excluded: "Excluded",

  string,
}

@doc("A state type that indicates the protection status of a resource with an Azure solution for regional or zonal recovery.")
union ResourceProtectionStatus {
  @doc("The protection status of the resource is unknown.")
  Unknown: "Unknown",

  @doc("A state indicating that the resource is protected by the recovery solution.")
  Protected: "Protected",

  @doc("A state indicating that the resource is not protected by any recovery solution.")
  NotProtected: "NotProtected",

  @added(Versions.v2026_03_01_preview)
  @doc("A state indicating that the resource is protected by the highly available recovery solution.")
  HighlyAvailable: "HighlyAvailable",

  string,
}

@doc("A job type indicates the kind of job.")
union JobType {
  @doc("Abstract job - invalid.")
  Invalid: "Invalid",

  @doc("Recovery Orchestration Plan created job.")
  RecoveryPlan: "RecoveryPlan",

  @doc("Recovery Orchestration Plan child created job.")
  @removed(Versions.v2026_04_01_preview)
  RecoveryPlanChild: "RecoveryPlanChild",

  @doc("Drill Oober job which represents a given instance of Drill.")
  DrillRun: "DrillRun",

  @doc("Drill Run child job.")
  @removed(Versions.v2026_04_01_preview)
  DrillRunChild: "DrillRunChild",

  @doc("Chaos job created by Drill to represent a Experiment Run.")
  @removed(Versions.v2026_04_01_preview)
  ChaosExperiment: "ChaosExperiment",

  @doc("Chaos job's child job.")
  @removed(Versions.v2026_04_01_preview)
  ChaosExperimentChild: "ChaosExperimentChild",

  string,
}

@doc("A job resource type indicates the kind of jobresource.")
union JobResourceType {
  @doc("Abstract job resource - invalid.")
  Invalid: "Invalid",

  @doc("Recovery Orchestration Plan created job resource.")
  RecoveryPlan: "RecoveryPlan",

  @doc("Recovery Orchestration Plan child created job resource.")
  @removed(Versions.v2026_04_01_preview)
  RecoveryPlanChild: "RecoveryPlanChild",

  @doc("Drill Run job resource.")
  DrillRun: "DrillRun",

  @doc("Chaos job resource created by Drill to represent a Experiment Run.")
  @removed(Versions.v2026_04_01_preview)
  ChaosExperiment: "ChaosExperiment",

  string,
}

@added(Versions.v2026_03_01_preview)
@doc("An action task type indicates the type of action task.")
union ActionTask {
  @added(Versions.v2026_03_01_preview)
  @doc("No action task.")
  None: "None",

  @added(Versions.v2026_03_01_preview)
  @doc("Pre-action task.")
  PreActionTask: "PreActionTask",

  @added(Versions.v2026_03_01_preview)
  @doc("Post-action task.")
  PostActionTask: "PostActionTask",

  string,
}

@doc("Types of Failover directions.")
union FailoverDirectionTypes {
  @doc("Failover resources from specific locations.")
  FromSpecificLocations: "FromSpecificLocations",

  string,
}

@added(Versions.v2026_03_01_preview)
@doc("User consent for performing recovery action.")
union UserConsent {
  @doc("User consent is not specified for the operation.")
  Unspecified: "Unspecified",

  @doc("Action is allowed with user consent.")
  Allowed: "Allowed",

  string,
}

@added(Versions.v2026_03_01_preview)
@doc("Execution configurations for recovery action.")
model ExecutionConfigurations {
  @added(Versions.v2026_03_01_preview)
  @doc("User consent for performing recovery action.")
  userConsent: UserConsent;
}

@doc("Additional properties for Failover.")
model FailoverRequestProperties {
  @doc("Source locations from where resources to be failed-over.")
  sourceLocations: string[];

  @added(Versions.v2026_03_01_preview)
  @doc("Selected recovery resource Ids to be processed. If not provided, all qualified resources based on the source location(s) will be processed.")
  selectedResourceIds?: armResourceIdentifier[];

  @added(Versions.v2026_03_01_preview)
  @doc("Execution configurations for the recovery action.")
  executionConfigurations?: ExecutionConfigurations;
}

@doc("Failover post action request.")
model FailoverRequest {
  @doc("Type of Failover direction.")
  failoverDirection: FailoverDirectionTypes;

  @doc("Additional properties for Failover.")
  failoverRequestProperties?: FailoverRequestProperties;
}

@added(Versions.v2026_03_01_preview)
@doc("Additional properties for Reprotect.")
model ReprotectRequestProperties {
  @added(Versions.v2026_03_01_preview)
  @doc("Selected recovery resource Ids to be processed. If not provided, all qualified resources will be processed.")
  selectedResourceIds?: armResourceIdentifier[];
}

@added(Versions.v2026_03_01_preview)
@doc("Reprotect post action request.")
model ReprotectRequest {
  @added(Versions.v2026_03_01_preview)
  @doc("Additional properties for Reprotect.")
  reprotectRequestProperties?: ReprotectRequestProperties;
}

@doc("Protection solution type for the resources by which recovery takes place")
union ResourceProtectionSolutionType {
  @doc("Resource is not protected with any protection solution.")
  None: "None",

  @doc("Resource is protected with the Azure native solution provided by the native Azure service.")
  AzureNative: "AzureNative",

  @doc("Resource protected with the Azure solution provided by the native Azure Site Service for Azure VMs.")
  AzureSiteRecovery: "AzureSiteRecovery",

  @doc("Cross zone recovery enabled Azure VMs.")
  CrossZoneVMRecovery: "CrossZoneVMRecovery",

  @doc("Resource is not protected with native solution and using custom runbook automation scripts for recovery verbs.")
  CustomRunbook: "CustomRunbook",

  @added(Versions.v2026_10_31_preview)
  @doc("Resource recovery is orchestrated by deploying an Azure Resource Manager template.")
  AzureTemplate: "AzureTemplate",

  @added(Versions.v2026_10_31_preview)
  @doc("Resource is protected with Azure Storage account customer-managed failover.")
  AzureStorageAccount: "AzureStorageAccount",

  @added(Versions.v2026_10_31_preview)
  @doc("Resource is protected with Azure Service Bus geo-replication, where a premium namespace replicates data to a secondary region and recovery promotes that secondary in place.")
  AzureServiceBus: "AzureServiceBus",

  @added(Versions.v2026_10_31_preview)
  @doc("Resource is protected with Azure NetApp Files cross-region replication, where recovery fails over to the destination volume.")
  AzureNetAppFiles: "AzureNetAppFiles",

  @added(Versions.v2026_10_31_preview)
  @doc("Resource is protected with Azure Cosmos DB multiregion replication using customer-managed failover, where recovery promotes a secondary region to the write region.")
  AzureCosmosDB: "AzureCosmosDB",

  @added(Versions.v2026_12_30_preview)
  @doc("Resource is protected with Azure Backup using a Recovery Services vault.")
  AzureBackupRecoveryServices: "AzureBackupRecoveryServices",

  @added(Versions.v2026_12_30_preview)
  @doc("Resource is protected with Azure Backup using a Data Protection backup vault.")
  AzureBackupDataProtection: "AzureBackupDataProtection",

  string,
}

@doc("ISO 8601 duration formats.")
union IsoDuration {
  @doc("15 minutes.")
  PT15M: "PT15M",

  @doc("1 hour.")
  PT1H: "PT1H",

  @doc("4 hours.")
  PT4H: "PT4H",

  @doc("24 hours.")
  PT24H: "PT24H",

  string,
}

@doc("Model for service group membership.")
@removed(Versions.v2026_09_30_preview)
model ServiceGroupMembership {
  @doc("Arm Id of the service group.")
  serviceGroupId: armResourceIdentifier;

  @doc("Membership type of the service group to resource.")
  membershipType: MembershipType;
}

@doc("Membership type of the service group to resource.")
@removed(Versions.v2026_09_30_preview)
union MembershipType {
  @doc("Resource is direct member of service group.")
  Direct: "Direct",

  @doc("Resource is member of service group through subscription.")
  ThroughSubscription: "ThroughSubscription",

  @doc("Resource is member of service group through resource group.")
  ThroughResourceGroup: "ThroughResourceGroup",

  string,
}
