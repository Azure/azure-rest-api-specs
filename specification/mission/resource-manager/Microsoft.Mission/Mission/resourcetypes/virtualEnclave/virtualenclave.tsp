// cspell:enableCompoundWords
// cspell:words managedonbehalfofconfiguration

import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/rest";
import "@typespec/versioning";
import "../shared/maintenancemodeconfiguration.tsp";

using Azure.Core;
using Azure.ResourceManager;
using TypeSpec.Versioning;

@doc("Microsoft Mission Resource Provider management API.")
namespace Microsoft.Mission;

@doc("Specifies the destination of where to store diagnostic logs.")
union DiagnosticDestination {
  string,

  @doc("DiagnosticDestination Type CommunityOnly")
  CommunityOnly: "CommunityOnly",

  @doc("DiagnosticDestination Type EnclaveOnly")
  EnclaveOnly: "EnclaveOnly",

  @doc("DiagnosticDestination Type Both")
  Both: "Both",

  @added(Microsoft.Mission.Versions.v2026_10_01_preview)
  @doc("DiagnosticDestination Type Unspecified")
  Unspecified: "Unspecified",
}

@doc("Rbac Inheritance Mode")
union RbacInheritanceMode {
  string,

  @doc("RbacInheritanceMode Type Enabled")
  Enabled: "Enabled",

  @doc("RbacInheritanceMode Type Disabled")
  Disabled: "Disabled",
}

@doc("Resource Visibility Mode")
union ResourceVisibilityMode {
  string,

  @doc("ResourceVisibilityMode Type Enabled")
  Enabled: "Enabled",

  @doc("ResourceVisibilityMode Type Disabled")
  Disabled: "Disabled",
}

@doc("Subnet Configuration")
model SubnetConfiguration {
  @renamedFrom(Microsoft.Mission.Versions.v2025_05_01_preview, "name")
  @doc("Subnet name.")
  subnetName: string;

  @renamedFrom(Microsoft.Mission.Versions.v2025_05_01_preview, "id")
  @doc("Subnet Resource ID.")
  @visibility(Lifecycle.Read)
  subnetResourceId?: SubnetResourceId;

  @doc("Network prefix size.")
  networkPrefixSize: int32;

  @doc("Subnet delegation.")
  subnetDelegation?: string;

  @doc("Address prefix.")
  @visibility(Lifecycle.Read)
  addressPrefix?: string;

  @renamedFrom(
    Microsoft.Mission.Versions.v2025_05_01_preview,
    "networkSecurityGroupId"
  )
  @doc("Network security group ID.")
  @visibility(Lifecycle.Read)
  networkSecurityGroupResourceId?: NsgResourceId;

  @added(Microsoft.Mission.Versions.v2026_10_01_preview)
  @doc("The purpose of the subnet, used to determine automatic configuration behavior.")
  subnetPurpose?: SubnetPurpose;
}

@removed(Microsoft.Mission.Versions.v2026_10_01_preview)
@doc("Enclave Virtual Network Properties")
model EnclaveVirtualNetworkModel {
  @renamedFrom(Microsoft.Mission.Versions.v2025_05_01_preview, "name")
  @doc("Network Name.")
  networkName?: string;

  @doc("Network Size.")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  networkSize?: string;

  @doc("Custom CIDR Range.")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  customCidrRange?: string;

  @doc("Subnet Configurations.")
  @identifiers(#[])
  subnetConfigurations?: SubnetConfiguration[];

  @doc("Allow Subnet Communication.")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  allowSubnetCommunication?: boolean = false;

  @removed(Microsoft.Mission.Versions.v2025_05_01_preview)
  @doc("Connect to Azure Services (True or False).")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  connectToAzureServices?: boolean = false;
}

@doc("Virtual Enclave Default Settings")
model EnclaveDefaultSettingsPatchModel
  is UpdateableProperties<OmitDefaults<EnclaveDefaultSettingsModel>>;

@doc("Virtual Enclave Default Settings")
model EnclaveDefaultSettingsModel {
  @doc("Key Vault Resource Id.")
  @visibility(Lifecycle.Read)
  keyVaultResourceId?: KeyVaultResourceId;

  @doc("Storage Account Resource Id.")
  @visibility(Lifecycle.Read)
  storageAccountResourceId?: StorageAccountResourceId;

  @doc("Log Analytics Resource Ids.")
  @visibility(Lifecycle.Read)
  logAnalyticsResourceIdCollection?: LogAnalyticsResourceId[];

  @doc("Diagnostic Destination.")
  diagnosticDestination?: DiagnosticDestination = DiagnosticDestination.EnclaveOnly;
}

@doc("Enclave Address Spaces")
model EnclaveAddressSpacesModel {
  @doc("Enclave Address Space")
  enclaveAddressSpace?: string;

  @doc("Managed Address Space")
  managedAddressSpace?: string;
}

@added(Microsoft.Mission.Versions.v2026_10_01_preview)
@doc("The purpose of the subnet, used to determine automatic configuration behavior.")
union SubnetPurpose {
  string,

  @doc("General purpose subnet with no specialized configuration (default).")
  General: "General",

  @doc("Subnet configured for Azure Kubernetes Service (AKS) workloads.")
  AKS: "AKS",

  @doc("Subnet configured for the Azure Kubernetes Service (AKS) API server.")
  AKSApiServer: "AKSApiServer",
}

@added(Microsoft.Mission.Versions.v2026_10_01_preview)
@doc("Indicates who manages the address space lifecycle.")
union AddressSpaceOwnership {
  string,

  @doc("Customer-provided address space. Customer specifies prefixLength, RP allocates CIDR.")
  CustomerManaged: "CustomerManaged",

  @doc("Product-managed address space. RP-injected for internal platform use (e.g., hub connectivity).")
  ProductManaged: "ProductManaged",
}

@added(Microsoft.Mission.Versions.v2026_10_01_preview)
@doc("A customer-requested address space for the enclave. The RP returns this entry exactly as provided.")
model AddressSpaceEntry {
  @doc("CIDR prefix length (e.g., 22, 23, 24). Determines the size of the address space.")
  @minValue(8)
  @maxValue(26)
  prefixLength?: int32;

  @doc("CIDR notation address space (e.g., '10.0.0.0/23'). Optional — if omitted, RP allocates based on prefixLength. If provided, used as-is (custom address space).")
  addressSpace?: string;
}

@added(Microsoft.Mission.Versions.v2026_10_01_preview)
@doc("An address space computed by the RP for the enclave. Customer-requested entries have ownership 'CustomerManaged'; the RP-managed address space has ownership 'ProductManaged' and is always the last element.")
model ComputedAddressSpaceEntry {
  @doc("CIDR prefix length of the address space.")
  prefixLength?: int32;

  @doc("CIDR notation address space allocated to the enclave (e.g., '10.0.0.0/23').")
  addressSpace?: string;

  @doc("Indicates whether this address space is customer-managed or product-managed.")
  ownership?: AddressSpaceOwnership;
}

@added(Microsoft.Mission.Versions.v2025_11_01_preview)
@doc("Virtual Enclave ApprovalSettings Properties for 2025-11-01-preview and later versions")
model VirtualEnclaveApprovalSettings {
  @doc("Approval configuration for enclave endpoint updates.")
  enclaveEndpointUpdate?: ApprovalSettingConfiguration;

  @doc("Approval configuration for connection creation.")
  connectionCreation?: ApprovalSettingConfiguration;

  @doc("Approval configuration for connection updates.")
  connectionUpdate?: ApprovalSettingConfiguration;

  @doc("Approval configuration for enclave maintenance mode.")
  enclaveMaintenanceMode?: ApprovalSettingConfiguration;
}

@added(Microsoft.Mission.Versions.v2025_11_01_preview)
@doc("Virtual Enclave ApprovalSettings Patch Properties")
model VirtualEnclaveApprovalSettingsPatchProperties
  is UpdateableProperties<OmitDefaults<VirtualEnclaveApprovalSettings>>;

@added(Microsoft.Mission.Versions.v2026_11_01_preview)
@doc("An IPv4 address in dotted-decimal notation, for example 10.0.0.4.")
@pattern("^(([0-9]|[1-9][0-9]|1[0-9]{2}|2[0-4][0-9]|25[0-5])\\.){3}([0-9]|[1-9][0-9]|1[0-9]{2}|2[0-4][0-9]|25[0-5])$")
scalar Ipv4Address extends Azure.Core.ipV4Address;

@doc("Virtual Enclave Resource properties")
model VirtualEnclaveBaseModel {
  @doc("Provisioning State.")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  @doc("Virtual Network.")
  @removed(Microsoft.Mission.Versions.v2026_10_01_preview)
  enclaveVirtualNetwork: EnclaveVirtualNetworkModel;

  @doc("Enclave Address Spaces")
  @visibility(Lifecycle.Read)
  @removed(Microsoft.Mission.Versions.v2026_10_01_preview)
  enclaveAddressSpaces?: EnclaveAddressSpacesModel;

  @doc("Community Resource Id.")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  communityResourceId: CommunityResourceId;

  @doc("List of resource ids created by Virtual Enclave.")
  @visibility(Lifecycle.Read)
  resourceCollection?: armResourceIdentifier[];

  @renamedFrom(
    Microsoft.Mission.Versions.v2025_05_01_preview,
    "managedResourceGroupConfiguration"
  )
  @typeChangedFrom(
    Microsoft.Mission.Versions.v2025_05_01_preview,
    ManagedResourceGroupConfiguration
  )
  @doc("Managed resource group name.")
  @visibility(Lifecycle.Read)
  managedResourceGroupName?: string;

  @added(Microsoft.Mission.Versions.v2025_05_01_preview)
  @doc("Managed On Behalf Of Configuration.")
  @visibility(Lifecycle.Read)
  managedOnBehalfOfConfiguration?: CommonTypes.ManagedOnBehalfOfConfiguration;

  @doc("Deploy Bastion service (True or False).")
  bastionEnabled?: boolean = false;

  @added(Microsoft.Mission.Versions.v2025_11_01_preview)
  @doc("Specifies whether resources in the workload resource group(s) are visible through standard RBAC")
  workloadResourceVisibility?: ResourceVisibilityMode = ResourceVisibilityMode.Disabled;

  @added(Microsoft.Mission.Versions.v2025_11_01_preview)
  @doc("Controls whether standard Azure RBAC role inheritance applies to the workload resource group(s)")
  rbacInheritance?: RbacInheritanceMode = RbacInheritanceMode.Disabled;

  @added(Microsoft.Mission.Versions.v2024_12_01_preview)
  @doc("Enclave role assignments")
  @identifiers(#[])
  enclaveRoleAssignments?: RoleAssignmentItem[];

  @added(Microsoft.Mission.Versions.v2024_12_01_preview)
  @doc("Workload role assignments")
  @identifiers(#[])
  workloadRoleAssignments?: RoleAssignmentItem[];

  @added(Microsoft.Mission.Versions.v2025_05_01_preview)
  @doc("Enclave specific policies")
  @identifiers(#[])
  governedServiceList?: GovernedServiceItem[];

  @added(Microsoft.Mission.Versions.v2026_10_01_preview)
  @doc("Customer-requested address spaces for the enclave. Supports multiple entries. Each entry specifies a prefixLength for the RP to allocate, or a custom addressSpace CIDR. The RP returns these entries exactly as provided; allocated values are reported in computedAddressSpaces.")
  @identifiers(#[])
  addressSpaces?: AddressSpaceEntry[];

  @added(Microsoft.Mission.Versions.v2026_10_01_preview)
  @doc("Address spaces computed by the RP for the enclave. Contains an entry for each customer-requested address space with its allocated CIDR, followed by the product-managed address space.")
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  computedAddressSpaces?: ComputedAddressSpaceEntry[];

  @added(Microsoft.Mission.Versions.v2026_10_01_preview)
  @doc("The name of the enclave's virtual network.")
  @visibility(Lifecycle.Read)
  networkName?: string;

  @added(Microsoft.Mission.Versions.v2026_10_01_preview)
  @doc("Subnet configurations for the enclave network.")
  @identifiers(#["subnetName"])
  subnetConfigurations?: SubnetConfiguration[];

  @added(Microsoft.Mission.Versions.v2026_10_01_preview)
  @doc("Whether subnets within the enclave can communicate with each other.")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  allowSubnetCommunication?: boolean = false;

  @added(Microsoft.Mission.Versions.v2026_11_01_preview)
  @doc("Ordered list of up to 20 unique IPv4 DNS server addresses. An empty list, or omitting the property on PUT, uses Azure-provided DNS. On PATCH, omitting the property leaves the current setting unchanged.")
  @maxItems(20)
  @uniqueItems
  dnsServers?: Ipv4Address[];
}

@doc("Virtual Enclave Resource properties")
model VirtualEnclaveProperties is VirtualEnclaveBaseModel {
  @doc("Enclave default settings.")
  enclaveDefaultSettings?: EnclaveDefaultSettingsModel;

  @doc("Maintenance Mode configuration.")
  maintenanceModeConfiguration?: MaintenanceModeConfigurationModel;

  @added(Microsoft.Mission.Versions.v2025_11_01_preview)
  @doc("DedicatedHub Resource ID.")
  dedicatedHubResourceId?: DedicatedHubResourceId;

  @added(Microsoft.Mission.Versions.v2025_11_01_preview)
  @doc("Approval requirements for various actions on the enclave's resources.")
  approvalSettings?: VirtualEnclaveApprovalSettings;

  @added(Microsoft.Mission.Versions.v2026_03_01_preview)
  @doc("Virtual Enclave Monitoring Settings for diagnostic and virtual network flow logs")
  monitoringSettings?: MonitoringSettingsModel;
}

@doc("Virtual Enclave Patchable Properties")
model VirtualEnclavePatchProperties
  is UpdateableProperties<OmitDefaults<VirtualEnclaveBaseModel>> {
  @doc("Enclave default settings.")
  enclaveDefaultSettings?: EnclaveDefaultSettingsPatchModel;

  @doc("Maintenance Mode configuration.")
  maintenanceModeConfiguration?: MaintenanceModeConfigurationPatchModel;

  @added(Microsoft.Mission.Versions.v2025_11_01_preview)
  @doc("DedicatedHub Resource ID.")
  dedicatedHubResourceId?: DedicatedHubResourceId;

  @added(Microsoft.Mission.Versions.v2025_11_01_preview)
  @doc("Approval requirements for various actions on the enclave's resources.")
  approvalSettings?: VirtualEnclaveApprovalSettingsPatchProperties;

  @added(Microsoft.Mission.Versions.v2026_03_01_preview)
  @doc("Virtual Enclave Monitoring Settings for diagnostic and virtual network flow logs")
  monitoringSettings?: MonitoringSettingsPatchModel;
}

@doc("Virtual Enclave Patch Model")
model VirtualEnclavePatchModel {
  @doc("Virtual Enclave Patch properties")
  properties?: VirtualEnclavePatchProperties;

  ...ManagedServiceIdentityProperty;
  ...Azure.ResourceManager.Foundations.ArmTagsProperty;
}
