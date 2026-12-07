import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "./main.tsp";

using TypeSpec.Rest;
using TypeSpec.Http;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

namespace Microsoft.GuestConfiguration;

// ============================================================================
// Resources
// ============================================================================

/**
 * An application installed on a machine.
 */
@added(Versions.v2026_03_19_preview)
model InventoryApplication
  is Azure.ResourceManager.ProxyResource<InventoryApplicationProperties> {
  ...ResourceNameParameter<
    InventoryApplication,
    "applicationName",
    "applications",
    NamePattern = "^[a-zA-Z0-9][-a-zA-Z0-9_.]*[a-zA-Z0-9]$"
  >;
}

/**
 * A certificate present on a machine.
 */
@added(Versions.v2026_03_19_preview)
model InventoryCertificate
  is Azure.ResourceManager.ProxyResource<InventoryCertificateProperties> {
  ...ResourceNameParameter<
    InventoryCertificate,
    "certificateName",
    "certificates",
    NamePattern = "^[a-zA-Z0-9][-a-zA-Z0-9_.]*[a-zA-Z0-9]$"
  >;
}

/**
 * Device information (BIOS and system details) of a machine.
 */
@added(Versions.v2026_03_19_preview)
model InventoryDeviceInfo
  is Azure.ResourceManager.ProxyResource<InventoryDeviceInfoProperties> {
  ...ResourceNameParameter<
    InventoryDeviceInfo,
    "deviceInfoName",
    "deviceInfos",
    NamePattern = "^[a-zA-Z0-9][-a-zA-Z0-9_.]*[a-zA-Z0-9]$"
  >;
}

/**
 * A firmware resource of a machine.
 */
@added(Versions.v2026_03_19_preview)
model InventoryFirmwareResource
  is Azure.ResourceManager.ProxyResource<InventoryFirmwareResourceProperties> {
  ...ResourceNameParameter<
    InventoryFirmwareResource,
    "firmwareResourceName",
    "firmwareResources",
    NamePattern = "^[a-zA-Z0-9][-a-zA-Z0-9_.]*[a-zA-Z0-9]$"
  >;
}

/**
 * A local group of a machine.
 */
@added(Versions.v2026_03_19_preview)
model InventoryGroup
  is Azure.ResourceManager.ProxyResource<InventoryGroupProperties> {
  ...ResourceNameParameter<
    InventoryGroup,
    "groupName",
    "groups",
    NamePattern = "^[a-zA-Z0-9][-a-zA-Z0-9_.]*[a-zA-Z0-9]$"
  >;
}

/**
 * A service of a machine.
 */
@added(Versions.v2026_03_19_preview)
model InventoryService
  is Azure.ResourceManager.ProxyResource<InventoryServiceProperties> {
  ...ResourceNameParameter<
    InventoryService,
    "serviceName",
    "services",
    NamePattern = "^[a-zA-Z0-9][-a-zA-Z0-9_.]*[a-zA-Z0-9]$"
  >;
}

/**
 * A local user of a machine.
 */
@added(Versions.v2026_03_19_preview)
model InventoryUser
  is Azure.ResourceManager.ProxyResource<InventoryUserProperties> {
  ...ResourceNameParameter<
    InventoryUser,
    "userName",
    "users",
    NamePattern = "^[a-zA-Z0-9][-a-zA-Z0-9_.]*[a-zA-Z0-9]$"
  >;
}

/**
 * A Windows role or feature of a machine.
 */
@added(Versions.v2026_03_19_preview)
model InventoryWindowsRole
  is Azure.ResourceManager.ProxyResource<InventoryWindowsRoleProperties> {
  ...ResourceNameParameter<
    InventoryWindowsRole,
    "windowsRoleName",
    "windowsRoles",
    NamePattern = "^[a-zA-Z0-9][-a-zA-Z0-9_.]*[a-zA-Z0-9]$"
  >;
}

// ============================================================================
// Properties
// ============================================================================

/**
 * Properties of an installed application.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Inventory resources are read-only and have no provisioning lifecycle."
@added(Versions.v2026_03_19_preview)
model InventoryApplicationProperties {
  /** The time the application was last observed. */
  @visibility(Lifecycle.Read)
  lastObservedAt?: utcDateTime;

  /** The version of the application. */
  @visibility(Lifecycle.Read)
  version?: string;

  /** The publisher of the application. */
  @visibility(Lifecycle.Read)
  publisher?: string;

  /** The architecture of the application. */
  @visibility(Lifecycle.Read)
  architecture?: string;

  /** The type of the application. */
  @visibility(Lifecycle.Read)
  applicationType?: string;

  /** The display name of the application. */
  @visibility(Lifecycle.Read)
  displayName?: string;

  /** The product code of the application. */
  @visibility(Lifecycle.Read)
  productCode?: string;

  /** The package code of the application. */
  @visibility(Lifecycle.Read)
  packageCode?: string;

  /** The description of the application. */
  @visibility(Lifecycle.Read)
  description?: string;

  /** The date the application was installed. */
  @visibility(Lifecycle.Read)
  installDate?: utcDateTime;

  /** The location the application is installed to. */
  @visibility(Lifecycle.Read)
  installLocation?: string;

  /** The source the application was installed from. */
  @visibility(Lifecycle.Read)
  installSource?: string;

  /** The package source of the application. */
  @visibility(Lifecycle.Read)
  packageSource?: string;

  /** The URL of the application. */
  @visibility(Lifecycle.Read)
  url?: url;

  /** The command used to uninstall the application. */
  @visibility(Lifecycle.Read)
  uninstallString?: string;
}

/**
 * Properties of a certificate.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Inventory resources are read-only and have no provisioning lifecycle."
@added(Versions.v2026_03_19_preview)
model InventoryCertificateProperties {
  /** The time the certificate was last observed. */
  @visibility(Lifecycle.Read)
  lastObservedAt?: utcDateTime;

  /** The subject of the certificate. */
  @visibility(Lifecycle.Read)
  subject?: string;

  /** The issuer of the certificate. */
  @visibility(Lifecycle.Read)
  issuer?: string;

  /** The time before which the certificate is not valid. */
  @visibility(Lifecycle.Read)
  notBefore?: utcDateTime;

  /** The time after which the certificate is not valid. */
  @visibility(Lifecycle.Read)
  notAfter?: utcDateTime;

  /** The thumbprint of the certificate. */
  @visibility(Lifecycle.Read)
  thumbprint?: string;

  /** The serial number of the certificate. */
  @visibility(Lifecycle.Read)
  serialNumber?: string;

  /** Whether the certificate has a private key. */
  @visibility(Lifecycle.Read)
  hasPrivateKey?: boolean;

  /** The key algorithm of the certificate. */
  @visibility(Lifecycle.Read)
  keyAlgorithm?: string;

  /** The key size of the certificate. */
  @visibility(Lifecycle.Read)
  keySize?: int32;

  /** The key usages of the certificate. */
  @visibility(Lifecycle.Read)
  keyUsage?: string[];

  /** The enhanced key usages of the certificate. */
  @visibility(Lifecycle.Read)
  eku?: string[];

  /** The subject alternative names of the certificate. */
  @visibility(Lifecycle.Read)
  san?: string[];
}

/**
 * Properties of device information.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Inventory resources are read-only and have no provisioning lifecycle."
@added(Versions.v2026_03_19_preview)
model InventoryDeviceInfoProperties {
  /** The time the device information was last observed. */
  @visibility(Lifecycle.Read)
  lastObservedAt?: utcDateTime;

  /** The BIOS version. */
  @visibility(Lifecycle.Read)
  biosVersion?: string;

  /** The BIOS release date. */
  @visibility(Lifecycle.Read)
  biosReleaseDate?: utcDateTime;

  /** The system manufacturer. */
  @visibility(Lifecycle.Read)
  systemManufacturer?: string;

  /** The system product name. */
  @visibility(Lifecycle.Read)
  systemProductName?: string;
}

/**
 * Properties of a firmware resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Inventory resources are read-only and have no provisioning lifecycle."
@added(Versions.v2026_03_19_preview)
model InventoryFirmwareResourceProperties {
  /** The time the firmware resource was last observed. */
  @visibility(Lifecycle.Read)
  lastObservedAt?: utcDateTime;

  /** The firmware classes. */
  @visibility(Lifecycle.Read)
  firmwareClasses?: string[];
}

/**
 * Properties of a local group.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Inventory resources are read-only and have no provisioning lifecycle."
@added(Versions.v2026_03_19_preview)
model InventoryGroupProperties {
  /** The time the group was last observed. */
  @visibility(Lifecycle.Read)
  lastObservedAt?: utcDateTime;

  /** The identifier of the group. */
  @visibility(Lifecycle.Read)
  groupId?: string;

  /** Whether the group is a local account. */
  @visibility(Lifecycle.Read)
  localAccount?: boolean;

  /** A comment describing the group. */
  @visibility(Lifecycle.Read)
  comment?: string;

  /** The members of the group. */
  @visibility(Lifecycle.Read)
  members?: string[];
}

/**
 * Properties of a service.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Inventory resources are read-only and have no provisioning lifecycle."
@added(Versions.v2026_03_19_preview)
model InventoryServiceProperties {
  /** The time the service was last observed. */
  @visibility(Lifecycle.Read)
  lastObservedAt?: utcDateTime;

  /** The display name of the service. */
  @visibility(Lifecycle.Read)
  displayName?: string;

  /** The type of the service. */
  @visibility(Lifecycle.Read)
  serviceType?: string;

  /** The description of the service. */
  @visibility(Lifecycle.Read)
  description?: string;

  /** The status of the service. */
  @visibility(Lifecycle.Read)
  status?: string;

  /** The state of the service. */
  @visibility(Lifecycle.Read)
  state?: string;

  /** The process identifier of the service. */
  @visibility(Lifecycle.Read)
  processId?: int32;

  /** The start type of the service. */
  @visibility(Lifecycle.Read)
  startType?: string;

  /** The path name of the service executable. */
  @visibility(Lifecycle.Read)
  pathName?: string;

  /** The name of the user the service runs as. */
  @visibility(Lifecycle.Read)
  userName?: string;

  /** Whether the service accepts pause. */
  @visibility(Lifecycle.Read)
  acceptPause?: boolean;

  /** Whether the service accepts stop. */
  @visibility(Lifecycle.Read)
  acceptStop?: boolean;

  /** Whether the service has a delayed automatic start. */
  @visibility(Lifecycle.Read)
  delayedAutoStart?: boolean;

  /** Whether the service is started. */
  @visibility(Lifecycle.Read)
  started?: boolean;

  /** The exit code of the service. */
  @visibility(Lifecycle.Read)
  exitCode?: int32;

  /** The error control of the service. */
  @visibility(Lifecycle.Read)
  errorControl?: string;

  /** The check point of the service. */
  @visibility(Lifecycle.Read)
  checkPoint?: int32;

  /** Whether the service can interact with the desktop. */
  @visibility(Lifecycle.Read)
  desktopInteract?: boolean;
}

/**
 * Properties of a local user.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Inventory resources are read-only and have no provisioning lifecycle."
@added(Versions.v2026_03_19_preview)
model InventoryUserProperties {
  /** The time the user was last observed. */
  @visibility(Lifecycle.Read)
  lastObservedAt?: utcDateTime;

  /** The full name of the user. */
  @visibility(Lifecycle.Read)
  fullName?: string;

  /** The description of the user. */
  @visibility(Lifecycle.Read)
  description?: string;

  /** The security identifier of the user. */
  @visibility(Lifecycle.Read)
  sid?: string;

  /** The domain of the user. */
  @visibility(Lifecycle.Read)
  domain?: string;

  /** Whether the user is enabled. */
  @visibility(Lifecycle.Read)
  enabled?: boolean;

  /** Whether the user is locked out. */
  @visibility(Lifecycle.Read)
  lockout?: boolean;

  /** Whether the user can change the password. */
  @visibility(Lifecycle.Read)
  userPasswordChangePermission?: boolean;

  /** Whether the password expires. */
  @visibility(Lifecycle.Read)
  passwordExpires?: boolean;

  /** The time the password expires, in UTC. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Wire name fixed by the service contract."
  @visibility(Lifecycle.Read)
  passwordExpiresInUTC?: utcDateTime;

  /** The time the password was last set. */
  @visibility(Lifecycle.Read)
  passwordLastSet?: utcDateTime;

  /** Whether a password is required. */
  @visibility(Lifecycle.Read)
  passwordRequired?: boolean;

  /** The time the account expires. */
  @visibility(Lifecycle.Read)
  accountExpires?: utcDateTime;
}

/**
 * Properties of a Windows role or feature.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Inventory resources are read-only and have no provisioning lifecycle."
@added(Versions.v2026_03_19_preview)
model InventoryWindowsRoleProperties {
  /** The time the role was last observed. */
  @visibility(Lifecycle.Read)
  lastObservedAt?: utcDateTime;

  /** The display name of the role. */
  @visibility(Lifecycle.Read)
  displayName?: string;

  /** The description of the role. */
  @visibility(Lifecycle.Read)
  description?: string;

  /** The installed state of the role. */
  @visibility(Lifecycle.Read)
  installedState?: string;

  /** The path of the role. */
  @visibility(Lifecycle.Read)
  path?: string;

  /** The parent role. */
  @visibility(Lifecycle.Read)
  parentRole?: string;

  /** The roles this role depends on. */
  @visibility(Lifecycle.Read)
  dependsOn?: string[];

  /** The sub features of the role. */
  @visibility(Lifecycle.Read)
  subFeatures?: string[];
}

// ============================================================================
// List results
// ============================================================================

/** A list of installed applications. */
@added(Versions.v2026_03_19_preview)
model InventoryApplicationList {
  /** The applications. */
  @pageItems
  value?: InventoryApplication[];

  /** The link to the next page of results. */
  @nextLink
  @visibility(Lifecycle.Read)
  nextLink?: url;
}

/** A list of certificates. */
@added(Versions.v2026_03_19_preview)
model InventoryCertificateList {
  /** The certificates. */
  @pageItems
  value?: InventoryCertificate[];

  /** The link to the next page of results. */
  @nextLink
  @visibility(Lifecycle.Read)
  nextLink?: url;
}

/** A list of device information resources. */
@added(Versions.v2026_03_19_preview)
model InventoryDeviceInfoList {
  /** The device information resources. */
  @pageItems
  value?: InventoryDeviceInfo[];

  /** The link to the next page of results. */
  @nextLink
  @visibility(Lifecycle.Read)
  nextLink?: url;
}

/** A list of firmware resources. */
@added(Versions.v2026_03_19_preview)
model InventoryFirmwareResourceList {
  /** The firmware resources. */
  @pageItems
  value?: InventoryFirmwareResource[];

  /** The link to the next page of results. */
  @nextLink
  @visibility(Lifecycle.Read)
  nextLink?: url;
}

/** A list of local groups. */
@added(Versions.v2026_03_19_preview)
model InventoryGroupList {
  /** The groups. */
  @pageItems
  value?: InventoryGroup[];

  /** The link to the next page of results. */
  @nextLink
  @visibility(Lifecycle.Read)
  nextLink?: url;
}

/** A list of services. */
@added(Versions.v2026_03_19_preview)
model InventoryServiceList {
  /** The services. */
  @pageItems
  value?: InventoryService[];

  /** The link to the next page of results. */
  @nextLink
  @visibility(Lifecycle.Read)
  nextLink?: url;
}

/** A list of local users. */
@added(Versions.v2026_03_19_preview)
model InventoryUserList {
  /** The users. */
  @pageItems
  value?: InventoryUser[];

  /** The link to the next page of results. */
  @nextLink
  @visibility(Lifecycle.Read)
  nextLink?: url;
}

/** A list of Windows roles. */
@added(Versions.v2026_03_19_preview)
model InventoryWindowsRoleList {
  /** The Windows roles. */
  @pageItems
  value?: InventoryWindowsRole[];

  /** The link to the next page of results. */
  @nextLink
  @visibility(Lifecycle.Read)
  nextLink?: url;
}

// ============================================================================
// Operation templates
// ============================================================================

alias VirtualMachineInventoryOps<
  Resource extends {},
  ResourceName extends valueof string
> = Azure.ResourceManager.Legacy.ExtensionOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    /** the provider namespace */
    @path
    @segment("providers")
    @key
    providerNamespace: "Microsoft.Compute";

    /**
     * The name of the virtual machine.
     */
    @segment("virtualMachines")
    @pattern("^[a-zA-Z0-9](?:[-a-zA-Z0-9_.]*[a-zA-Z0-9])?$")
    @key
    @path
    vmName: string;
  },
  {
    ...Extension.ExtensionProviderNamespace<Resource>;
  },
  {
    ...Extension.ExtensionProviderNamespace<Resource>;
    ...KeysOf<Resource>;
  },
  ResourceName
>;

alias ArcMachineInventoryOps<
  Resource extends {},
  ResourceName extends valueof string
> = Azure.ResourceManager.Legacy.ExtensionOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    /** the provider namespace */
    @path
    @segment("providers")
    @key
    providerNamespace: "Microsoft.HybridCompute";

    /**
     * The name of the Arc-enabled machine.
     */
    @segment("machines")
    @pattern("^[a-zA-Z0-9](?:[-a-zA-Z0-9_.]*[a-zA-Z0-9])?$")
    @key
    @path
    machineName: string;
  },
  {
    ...Extension.ExtensionProviderNamespace<Resource>;
  },
  {
    ...Extension.ExtensionProviderNamespace<Resource>;
    ...KeysOf<Resource>;
  },
  ResourceName
>;

// ============================================================================
// Virtual machine operations
// ============================================================================

alias VmApplicationOps = VirtualMachineInventoryOps<
  InventoryApplication,
  "VirtualMachineInventoryApplication"
>;
alias VmCertificateOps = VirtualMachineInventoryOps<
  InventoryCertificate,
  "VirtualMachineInventoryCertificate"
>;
alias VmDeviceInfoOps = VirtualMachineInventoryOps<
  InventoryDeviceInfo,
  "VirtualMachineInventoryDeviceInfo"
>;
alias VmFirmwareResourceOps = VirtualMachineInventoryOps<
  InventoryFirmwareResource,
  "VirtualMachineInventoryFirmwareResource"
>;
alias VmGroupOps = VirtualMachineInventoryOps<
  InventoryGroup,
  "VirtualMachineInventoryGroup"
>;
alias VmServiceOps = VirtualMachineInventoryOps<
  InventoryService,
  "VirtualMachineInventoryService"
>;
alias VmUserOps = VirtualMachineInventoryOps<
  InventoryUser,
  "VirtualMachineInventoryUser"
>;
alias VmWindowsRoleOps = VirtualMachineInventoryOps<
  InventoryWindowsRole,
  "VirtualMachineInventoryWindowsRole"
>;

alias ArcApplicationOps = ArcMachineInventoryOps<
  InventoryApplication,
  "ArcMachineInventoryApplication"
>;
alias ArcCertificateOps = ArcMachineInventoryOps<
  InventoryCertificate,
  "ArcMachineInventoryCertificate"
>;
alias ArcDeviceInfoOps = ArcMachineInventoryOps<
  InventoryDeviceInfo,
  "ArcMachineInventoryDeviceInfo"
>;
alias ArcFirmwareResourceOps = ArcMachineInventoryOps<
  InventoryFirmwareResource,
  "ArcMachineInventoryFirmwareResource"
>;
alias ArcGroupOps = ArcMachineInventoryOps<
  InventoryGroup,
  "ArcMachineInventoryGroup"
>;
alias ArcServiceOps = ArcMachineInventoryOps<
  InventoryService,
  "ArcMachineInventoryService"
>;
alias ArcUserOps = ArcMachineInventoryOps<
  InventoryUser,
  "ArcMachineInventoryUser"
>;
alias ArcWindowsRoleOps = ArcMachineInventoryOps<
  InventoryWindowsRole,
  "ArcMachineInventoryWindowsRole"
>;

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface VirtualMachineInventoryApplications {
  /** Gets an installed application of a virtual machine. */
  get is VmApplicationOps.Read<InventoryApplication, ErrorType = ErrorResponse>;

  /** Lists the installed applications of a virtual machine. */
  list is VmApplicationOps.List<
    InventoryApplication,
    Response = ArmResponse<InventoryApplicationList>,
    ErrorType = ErrorResponse
  >;
}

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface VirtualMachineInventoryCertificates {
  /** Gets a certificate of a virtual machine. */
  get is VmCertificateOps.Read<InventoryCertificate, ErrorType = ErrorResponse>;

  /** Lists the certificates of a virtual machine. */
  list is VmCertificateOps.List<
    InventoryCertificate,
    Response = ArmResponse<InventoryCertificateList>,
    ErrorType = ErrorResponse
  >;
}

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface VirtualMachineInventoryDeviceInfos {
  /** Gets the device information of a virtual machine. */
  get is VmDeviceInfoOps.Read<InventoryDeviceInfo, ErrorType = ErrorResponse>;

  /** Lists the device information of a virtual machine. */
  list is VmDeviceInfoOps.List<
    InventoryDeviceInfo,
    Response = ArmResponse<InventoryDeviceInfoList>,
    ErrorType = ErrorResponse
  >;
}

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface VirtualMachineInventoryFirmwareResources {
  /** Gets a firmware resource of a virtual machine. */
  get is VmFirmwareResourceOps.Read<
    InventoryFirmwareResource,
    ErrorType = ErrorResponse
  >;

  /** Lists the firmware resources of a virtual machine. */
  list is VmFirmwareResourceOps.List<
    InventoryFirmwareResource,
    Response = ArmResponse<InventoryFirmwareResourceList>,
    ErrorType = ErrorResponse
  >;
}

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface VirtualMachineInventoryGroups {
  /** Gets a local group of a virtual machine. */
  get is VmGroupOps.Read<InventoryGroup, ErrorType = ErrorResponse>;

  /** Lists the local groups of a virtual machine. */
  list is VmGroupOps.List<
    InventoryGroup,
    Response = ArmResponse<InventoryGroupList>,
    ErrorType = ErrorResponse
  >;
}

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface VirtualMachineInventoryServices {
  /** Gets a service of a virtual machine. */
  get is VmServiceOps.Read<InventoryService, ErrorType = ErrorResponse>;

  /** Lists the services of a virtual machine. */
  list is VmServiceOps.List<
    InventoryService,
    Response = ArmResponse<InventoryServiceList>,
    ErrorType = ErrorResponse
  >;
}

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface VirtualMachineInventoryUsers {
  /** Gets a local user of a virtual machine. */
  get is VmUserOps.Read<InventoryUser, ErrorType = ErrorResponse>;

  /** Lists the local users of a virtual machine. */
  list is VmUserOps.List<
    InventoryUser,
    Response = ArmResponse<InventoryUserList>,
    ErrorType = ErrorResponse
  >;
}

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface VirtualMachineInventoryWindowsRoles {
  /** Gets a Windows role of a virtual machine. */
  get is VmWindowsRoleOps.Read<InventoryWindowsRole, ErrorType = ErrorResponse>;

  /** Lists the Windows roles of a virtual machine. */
  list is VmWindowsRoleOps.List<
    InventoryWindowsRole,
    Response = ArmResponse<InventoryWindowsRoleList>,
    ErrorType = ErrorResponse
  >;
}

// ============================================================================
// Arc-enabled machine operations
// ============================================================================

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface ArcMachineInventoryApplications {
  /** Gets an installed application of an Arc-enabled machine. */
  get is ArcApplicationOps.Read<
    InventoryApplication,
    ErrorType = ErrorResponse
  >;

  /** Lists the installed applications of an Arc-enabled machine. */
  list is ArcApplicationOps.List<
    InventoryApplication,
    Response = ArmResponse<InventoryApplicationList>,
    ErrorType = ErrorResponse
  >;
}

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface ArcMachineInventoryCertificates {
  /** Gets a certificate of an Arc-enabled machine. */
  get is ArcCertificateOps.Read<
    InventoryCertificate,
    ErrorType = ErrorResponse
  >;

  /** Lists the certificates of an Arc-enabled machine. */
  list is ArcCertificateOps.List<
    InventoryCertificate,
    Response = ArmResponse<InventoryCertificateList>,
    ErrorType = ErrorResponse
  >;
}

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface ArcMachineInventoryDeviceInfos {
  /** Gets the device information of an Arc-enabled machine. */
  get is ArcDeviceInfoOps.Read<InventoryDeviceInfo, ErrorType = ErrorResponse>;

  /** Lists the device information of an Arc-enabled machine. */
  list is ArcDeviceInfoOps.List<
    InventoryDeviceInfo,
    Response = ArmResponse<InventoryDeviceInfoList>,
    ErrorType = ErrorResponse
  >;
}

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface ArcMachineInventoryFirmwareResources {
  /** Gets a firmware resource of an Arc-enabled machine. */
  get is ArcFirmwareResourceOps.Read<
    InventoryFirmwareResource,
    ErrorType = ErrorResponse
  >;

  /** Lists the firmware resources of an Arc-enabled machine. */
  list is ArcFirmwareResourceOps.List<
    InventoryFirmwareResource,
    Response = ArmResponse<InventoryFirmwareResourceList>,
    ErrorType = ErrorResponse
  >;
}

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface ArcMachineInventoryGroups {
  /** Gets a local group of an Arc-enabled machine. */
  get is ArcGroupOps.Read<InventoryGroup, ErrorType = ErrorResponse>;

  /** Lists the local groups of an Arc-enabled machine. */
  list is ArcGroupOps.List<
    InventoryGroup,
    Response = ArmResponse<InventoryGroupList>,
    ErrorType = ErrorResponse
  >;
}

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface ArcMachineInventoryServices {
  /** Gets a service of an Arc-enabled machine. */
  get is ArcServiceOps.Read<InventoryService, ErrorType = ErrorResponse>;

  /** Lists the services of an Arc-enabled machine. */
  list is ArcServiceOps.List<
    InventoryService,
    Response = ArmResponse<InventoryServiceList>,
    ErrorType = ErrorResponse
  >;
}

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface ArcMachineInventoryUsers {
  /** Gets a local user of an Arc-enabled machine. */
  get is ArcUserOps.Read<InventoryUser, ErrorType = ErrorResponse>;

  /** Lists the local users of an Arc-enabled machine. */
  list is ArcUserOps.List<
    InventoryUser,
    Response = ArmResponse<InventoryUserList>,
    ErrorType = ErrorResponse
  >;
}

@added(Versions.v2026_03_19_preview)
@armResourceOperations(#{ allowStaticRoutes: true })
interface ArcMachineInventoryWindowsRoles {
  /** Gets a Windows role of an Arc-enabled machine. */
  get is ArcWindowsRoleOps.Read<
    InventoryWindowsRole,
    ErrorType = ErrorResponse
  >;

  /** Lists the Windows roles of an Arc-enabled machine. */
  list is ArcWindowsRoleOps.List<
    InventoryWindowsRole,
    Response = ArmResponse<InventoryWindowsRoleList>,
    ErrorType = ErrorResponse
  >;
}
