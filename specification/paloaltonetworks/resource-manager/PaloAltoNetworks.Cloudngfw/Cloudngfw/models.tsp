import "@typespec/rest";
import "@typespec/http";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/versioning";

using Azure.ResourceManager;
using TypeSpec.Versioning;

namespace PaloAltoNetworks.Cloudngfw;

/**
 * Rulestack Type
 */
union ScopeType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  LOCAL: "LOCAL",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  GLOBAL: "GLOBAL",
}

/**
 * Type for Default Mode for rules creation
 */
union DefaultMode {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  IPS: "IPS",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  FIREWALL: "FIREWALL",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  NONE: "NONE",
}

/**
 * Provisioning state of the firewall resource.
 */
union ProvisioningState {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Accepted: "Accepted",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Creating: "Creating",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Updating: "Updating",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Deleting: "Deleting",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Succeeded: "Succeeded",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Failed: "Failed",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Canceled: "Canceled",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Deleted: "Deleted",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  NotSpecified: "NotSpecified",
}

/**
 * The kind of managed identity assigned to this resource.
 */
union ManagedIdentityType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  None: "None",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  SystemAssigned: "SystemAssigned",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  UserAssigned: "UserAssigned",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  SystemAndUserAssigned: "SystemAssigned,UserAssigned",
}

/**
 * The type of identity that created the resource.
 */
union CreatedByType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  User: "User",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Application: "Application",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  ManagedIdentity: "ManagedIdentity",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Key: "Key",
}

/**
 * Boolean Enum
 */
union BooleanEnum {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  TRUE: "TRUE",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  FALSE: "FALSE",
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
union AdvSecurityObjectTypeEnum {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  urlCustom: "urlCustom",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  feeds: "feeds",
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
union SecurityServicesTypeEnum {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  antiSpyware: "antiSpyware",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  antiVirus: "antiVirus",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  ipsVulnerability: "ipsVulnerability",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  urlFiltering: "urlFiltering",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  fileBlocking: "fileBlocking",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  dnsSubscription: "dnsSubscription",
}

/**
 * Enabled or Disabled Enum
 */
union StateEnum {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  DISABLED: "DISABLED",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  ENABLED: "ENABLED",
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
union ActionEnum {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Allow: "Allow",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  DenySilent: "DenySilent",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  DenyResetServer: "DenyResetServer",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  DenyResetBoth: "DenyResetBoth",
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
union DecryptionRuleTypeEnum {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  SSLOutboundInspection: "SSLOutboundInspection",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  SSLInboundInspection: "SSLInboundInspection",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  None: "None",
}

/**
 * The intended executor of the operation; as in Resource Based Access Control (RBAC) and audit logs UX. Default value is "user,system"
 */
union Origin {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  user: "user",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  system: "system",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  `user,system`: "user,system",
}

/**
 * Enum. Indicates the action type. "Internal" refers to actions that are for internal only APIs.
 */
union ActionType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Internal: "Internal",
}

/**
 * NetworkType Enum
 */
union NetworkType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  VNET: "VNET",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  VWAN: "VWAN",
}

/**
 * Egress NAT
 */
union EgressNat {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  DISABLED: "DISABLED",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  ENABLED: "ENABLED",
}

/**
 * DNS Proxy
 */
union DNSProxy {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  DISABLED: "DISABLED",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  ENABLED: "ENABLED",
}

/**
 * Enabled DNS type values
 */
union EnabledDNSType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  CUSTOM: "CUSTOM",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  AZURE: "AZURE",
}

/**
 * Protocol Enum
 */
union ProtocolType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  TCP: "TCP",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  UDP: "UDP",
}

/**
 * Usage Type
 */
union UsageType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  PAYG: "PAYG",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  COMMITTED: "COMMITTED",
}

/**
 * Billing cycle
 */
union BillingCycle {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  WEEKLY: "WEEKLY",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  MONTHLY: "MONTHLY",
}

/**
 * Firewall SKU type
 */
@added(Versions.v2026_01_26_preview)
union FirewallSkuType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  STANDARD: "STANDARD",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  PREMIUM: "PREMIUM",
}

/**
 * Marketplace Subscription Status
 */
union MarketplaceSubscriptionStatus {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  PendingFulfillmentStart: "PendingFulfillmentStart",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Subscribed: "Subscribed",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Suspended: "Suspended",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Unsubscribed: "Unsubscribed",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  NotStarted: "NotStarted",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  FulfillmentRequested: "FulfillmentRequested",
}

/**
 * Registration status
 */
union RegistrationStatus {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Registered: "Registered",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  `Not Registered`: "Not Registered",
}

/**
 * Enable status
 */
union EnableStatus {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Enabled: "Enabled",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Disabled: "Disabled",
}

/**
 * Whether a TCP reset is sent when a session is terminated
 */
@added(Versions.v2026_08_27_preview)
union TcpReset {
  string,

  /**
   * A TCP reset is sent to the client and server
   */
  Enabled: "Enabled",

  /**
   * No TCP reset is sent
   */
  Disabled: "Disabled",
}

/**
 * The firewall mode a Marketplace plan provisions. The value is derived by the service from the
 * Marketplace plan the firewall is purchased under and is never supplied by the caller.
 */
@added(Versions.v2026_09_25_preview)
union FirewallMode {
  string,

  /**
   * Cloud Next-Generation Firewall.
   */
  CNGFW: "CNGFW",

  /**
   * Managed AI Runtime Security.
   */
  AIRSM: "AIRSM",
}

/**
 * Hash algorithm used to distribute inbound traffic
 */
@added(Versions.v2026_08_27_preview)
union LoadDistribution {
  string,

  /**
   * Five-tuple hash: source IP, source port, destination IP, destination port and protocol
   */
  Default: "Default",

  /**
   * Two-tuple hash: source IP and destination IP
   */
  SourceIP: "SourceIP",
}

/**
 * Possible log types
 */
union LogType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  TRAFFIC: "TRAFFIC",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  THREAT: "THREAT",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  DECRYPTION: "DECRYPTION",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  WILDFIRE: "WILDFIRE",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  DLP: "DLP",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  AUDIT: "AUDIT",
}

/**
 * Log options possible
 */
union LogOption {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  SAME_DESTINATION: "SAME_DESTINATION",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  INDIVIDUAL_DESTINATION: "INDIVIDUAL_DESTINATION",
}

/**
 * Status Codes for the Firewall
 */
union HealthStatus {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  GREEN: "GREEN",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  YELLOW: "YELLOW",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  RED: "RED",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  INITIALIZING: "INITIALIZING",
}

/**
 * Connectivity Status for Panorama Server
 */
union ServerStatus {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  UP: "UP",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  DOWN: "DOWN",
}

/**
 * Provisioning state of the firewall resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
union ReadOnlyProvisioningState {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Succeeded: "Succeeded",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Failed: "Failed",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Deleted: "Deleted",
}

/**
 * allocation status of the product serial number
 */
#suppress "@azure-tools/typespec-azure-core/no-enum" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
enum ProductSerialStatusValues {
  Allocated,
  InProgress,
}

/**
 * PAN Rulestack Describe Object
 */
model RulestackProperties {
  /**
   * PanEtag info
   */
  panEtag?: string;

  /**
   * Rulestack Location, Required for GlobalRulestacks, Not for LocalRulestacks
   */
  panLocation?: string;

  /**
   * Rulestack Type
   */
  scope?: ScopeType;

  /**
   * subscription scope of global rulestack
   */
  associatedSubscriptions?: string[];

  /**
   * rulestack description
   */
  description?: string;

  /**
   * Mode for default rules creation
   */
  defaultMode?: DefaultMode;

  /**
   * minimum version
   */
  minAppIdVersion?: string;

  /**
   * Provisioning state of the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Security Profile
   */
  securityServices?: SecurityServices;
}

/**
 * security services
 */
model SecurityServices {
  /**
   * IPs Vulnerability Profile Data
   */
  vulnerabilityProfile?: string;

  /**
   * Anti spyware Profile data
   */
  antiSpywareProfile?: string;

  /**
   * anti virus profile data
   */
  antiVirusProfile?: string;

  /**
   * URL filtering profile data
   */
  urlFilteringProfile?: string;

  /**
   * File blocking profile data
   */
  fileBlockingProfile?: string;

  /**
   * DNS Subscription profile data
   */
  dnsSubscription?: string;

  /**
   * Untrusted Egress Decryption profile data
   */
  outboundUnTrustCertificate?: string;

  /**
   * Trusted Egress Decryption profile data
   */
  outboundTrustCertificate?: string;
}

/**
 * The properties of the managed service identities assigned to this resource.
 */
model AzureResourceManagerManagedIdentityProperties {
  /**
   * The Active Directory tenant id of the principal.
   */
  @visibility(Lifecycle.Read)
  tenantId?: string;

  /**
   * The active directory identifier of this principal.
   */
  @visibility(Lifecycle.Read)
  principalId?: string;

  /**
   * The type of managed identity assigned to this resource.
   */
  type: ManagedIdentityType;

  /**
   * The identities assigned to this resource by the user.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  userAssignedIdentities?: Record<AzureResourceManagerUserAssignedIdentity>;
}

/**
 * A managed identity assigned by the user.
 */
model AzureResourceManagerUserAssignedIdentity {
  /**
   * The active directory client identifier for this principal.
   */
  clientId?: string;

  /**
   * The active directory identifier for this principal.
   */
  principalId?: string;
}

/**
 * The type used for update operations of the GlobalRulestackResource.
 */
model GlobalRulestackResourceUpdate {
  /**
   * Global Location
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  location?: string;

  /**
   * The managed service identities assigned to this resource.
   */
  identity?: AzureResourceManagerManagedIdentityProperties;

  /**
   * The updatable properties of the GlobalRulestackResource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  properties?: GlobalRulestackResourceUpdateProperties;
}

/**
 * The updatable properties of the GlobalRulestackResource.
 */
model GlobalRulestackResourceUpdateProperties {
  /**
   * PanEtag info
   */
  panEtag?: string;

  /**
   * Rulestack Location, Required for GlobalRulestacks, Not for LocalRulestacks
   */
  panLocation?: string;

  /**
   * Rulestack Type
   */
  scope?: ScopeType;

  /**
   * subscription scope of global rulestack
   */
  associatedSubscriptions?: string[];

  /**
   * rulestack description
   */
  description?: string;

  /**
   * Mode for default rules creation
   */
  defaultMode?: DefaultMode;

  /**
   * minimum version
   */
  minAppIdVersion?: string;

  /**
   * Security Profile
   */
  securityServices?: SecurityServices;
}

/**
 * certificate used for inbound and outbound decryption
 */
model CertificateObject {
  /**
   * Resource Id of certificate signer, to be populated only when certificateSelfSigned is false
   */
  certificateSignerResourceId?: string;

  /**
   * use certificate self signed
   */
  certificateSelfSigned: BooleanEnum;

  /**
   * comment for this object
   */
  auditComment?: string;

  /**
   * user description for this object
   */
  description?: string;

  /**
   * read only string representing last create or update
   */
  etag?: string;

  /**
   * Provisioning state of the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/**
 * fqdn object
 */
model FqdnObject {
  /**
   * fqdn object description
   */
  description?: string;

  /**
   * fqdn list
   */
  fqdnList: string[];

  /**
   * etag info
   */
  etag?: string;

  /**
   * comment for this object
   */
  auditComment?: string;

  /**
   * Provisioning state of the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/**
 * Changelog list
 */
model Changelog {
  /**
   * list of changes
   */
  changes: string[];

  /**
   * lastCommitted timestamp
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastCommitted?: utcDateTime;

  /**
   * lastModified timestamp
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastModified?: utcDateTime;
}

/**
 * advanced security object
 */
model AdvSecurityObjectListResponse {
  /**
   * response value
   */
  value: AdvSecurityObjectModel;

  /**
   * next link
   */
  nextLink?: string;
}

/**
 * List of custom and predefined url category
 */
model AdvSecurityObjectModel {
  /**
   * type of object
   */
  type?: string;

  /**
   * URL entry
   */
  @identifiers(#[])
  entry: NameDescriptionObject[];
}

/**
 * object type info
 */
model NameDescriptionObject {
  /**
   * name value
   */
  name: string;

  /**
   * description value
   */
  description?: string;
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model ListAppIdResponse {
  /*
   *List of AppIds
   */
  @TypeSpec.pageItems
  value: string[];

  /*
   *next Link
   */
  @TypeSpec.nextLink
  nextLink?: string;
}

/**
 * Countries Response Object
 */
model CountriesResponse is Azure.Core.Page<Country>;

/**
 * Country Description
 */
model Country {
  /**
   * country code
   */
  code: string;

  /**
   * code description
   */
  description?: string;
}

/**
 * List firewalls response
 */
model ListFirewallsResponse {
  /**
   * firewalls list
   */
  value: string[];

  /**
   * next link
   */
  nextLink?: string;
}

/**
 * predefined url categories response
 */
model PredefinedUrlCategoriesResponse is Azure.Core.Page<PredefinedUrlCategory>;

/**
 * Predefined URL category object
 */
model PredefinedUrlCategory {
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  action: string;
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  name: string;
}

/**
 * Security services list response
 */
model SecurityServicesResponse {
  /**
   * response value
   */
  value: SecurityServicesTypeList;

  /**
   * next link
   */
  nextLink?: string;
}

/**
 * Security services type list
 */
model SecurityServicesTypeList {
  /**
   * security services type
   */
  type?: string;

  /**
   * list
   */
  @identifiers(#[])
  entry: NameDescriptionObject[];
}

/**
 * definition of rule
 */
model RuleEntry {
  /**
   * etag info
   */
  etag?: string;

  /**
   * rule name
   */
  ruleName: string;

  #suppress "@azure-tools/typespec-azure-resource-manager/no-repeated-path-info" "Back compat: The published response includes this read-only priority; the rule also checks response-only properties."
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  priority?: int32;

  /**
   * rule description
   */
  description?: string;

  /**
   * state of this rule
   */
  ruleState?: StateEnum;

  /**
   * source address
   */
  source?: SourceAddr;

  /**
   * cidr should not be 'any'
   */
  negateSource?: BooleanEnum;

  /**
   * destination address
   */
  destination?: DestinationAddr;

  /**
   * cidr should not be 'any'
   */
  negateDestination?: BooleanEnum;

  /**
   * array of rule applications
   */
  applications?: string[];

  /**
   * rule category
   */
  category?: Category;

  /**
   * any, application-default, TCP:number, UDP:number
   */
  protocol?: string = "application-default";

  /**
   * prot port list
   */
  protocolPortList?: string[];

  /**
   * inbound Inspection Certificate
   */
  inboundInspectionCertificate?: string;

  /**
   * rule comment
   */
  auditComment?: string;

  /**
   * rule action
   */
  actionType?: ActionEnum;

  /**
   * enable or disable logging
   */
  enableLogging?: StateEnum;

  /**
   * enable or disable decryption
   */
  decryptionRuleType?: DecryptionRuleTypeEnum;

  /**
   * tag for rule
   */
  @identifiers(#[])
  tags?: TagInfo[];

  /**
   * Provisioning state of the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/**
 * Address properties
 */
model SourceAddr {
  /**
   * special value 'any'
   */
  cidrs?: string[];

  /**
   * list of countries
   */
  countries?: string[];

  /**
   * list of feeds
   */
  feeds?: string[];

  /**
   * prefix list
   */
  prefixLists?: string[];
}

/**
 * destination address
 */
model DestinationAddr {
  /**
   * special value 'any'
   */
  cidrs?: string[];

  /**
   * list of countries
   */
  countries?: string[];

  /**
   * list of feeds
   */
  feeds?: string[];

  /**
   * prefix list
   */
  prefixLists?: string[];

  /**
   * fqdn list
   */
  fqdnLists?: string[];
}

/**
 * URL/EDL to match
 */
model Category {
  /**
   * custom URL
   */
  urlCustom: string[];

  /**
   * feed list
   */
  feeds: string[];
}

/**
 * Tag
 */
model TagInfo {
  /**
   * tag name
   */
  key: string;

  /**
   * tag value
   */
  value: string;
}

/**
 * Rule counter
 */
model RuleCounter {
  /**
   * priority number
   */
  priority: string;

  /**
   * rule Stack Name
   */
  ruleStackName?: string;

  /**
   * rule list name
   */
  ruleListName?: string;

  /**
   * firewall name
   */
  firewallName?: string;

  /**
   * rule name
   */
  ruleName: string;

  /**
   * hit count
   */
  hitCount?: int32;

  /**
   * apps seen
   */
  appSeen?: AppSeenData;

  /**
   * timestamp of response
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  timestamp?: utcDateTime;

  /**
   * timestamp of request
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  requestTimestamp?: utcDateTime;

  /**
   * last updated timestamp
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  lastUpdatedTimestamp?: utcDateTime;
}

/**
 * Data Type for App Seen
 */
model AppSeenData {
  /**
   * number of rows
   */
  count: int32;

  /**
   * array of appSeen
   */
  @identifiers(#[])
  appSeenList: AppSeenInfo[];
}

/**
 * Definition for App Seen
 */
model AppSeenInfo {
  /**
   * title
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  title: string;

  /**
   * category
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  category: string;

  /**
   * subCategory
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  subCategory: string;

  /**
   * risk
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  risk: string;

  /**
   * tag
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  tag: string;

  /**
   * technology
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  technology: string;

  /**
   * standardPorts
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  standardPorts: string;
}

/**
 * Rule counter reset
 */
model RuleCounterReset {
  /**
   * priority number
   */
  @visibility(Lifecycle.Read)
  priority?: string;

  /**
   * rule Stack Name
   */
  ruleStackName?: string;

  /**
   * rule list name
   */
  ruleListName?: string;

  /**
   * firewall name
   */
  firewallName?: string;

  /**
   * rule name
   */
  ruleName?: string;
}

/**
 * prefix entry
 */
model PrefixObject {
  /**
   * prefix description
   */
  description?: string;

  /**
   * prefix list
   */
  prefixList: string[];

  /**
   * etag info
   */
  etag?: string;

  /**
   * comment for this object
   */
  auditComment?: string;

  /**
   * Provisioning state of the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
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
 * Create Product Serial Number Request status
 */
model ProductSerialNumberRequestStatus {
  /**
   * allocation status of the product serial number
   */
  status: string;
}

/**
 * Properties specific to the Firewall resource deployment.
 */
model FirewallDeploymentProperties {
  /**
   * panEtag info
   */
  panEtag?: string;

  /**
   * Firewall SKU type, Default will be STANDARD.
   */
  @added(Versions.v2026_01_26_preview)
  firewallSku?: string = "STANDARD";

  /**
   * Time in minutes to keep serving existing traffic during scale-in or upgrade events before removing a firewall instance. Can only be set on PUT, not updatable via PATCH, Default will be 15.
   */
  @added(Versions.v2026_08_27_preview)
  @minValue(15)
  @maxValue(120)
  sessionDrainTimeoutInMinutes?: int32 = 15;

  /**
   * Network settings
   */
  networkProfile: NetworkProfile;

  /**
   * Panorama Managed: Default is False. Default will be CloudSec managed
   */
  isPanoramaManaged?: BooleanEnum;

  /**
   * Strata Cloud Managed: Default is False. Default will be CloudSec managed
   */
  isStrataCloudManaged?: BooleanEnum;

  /**
   * Panorama Configuration
   */
  panoramaConfig?: PanoramaConfig;

  /**
   * Strata Cloud Manager Configuration, only applicable if Strata Cloud Manager is selected.
   */
  strataCloudManagerConfig?: StrataCloudManagerConfig;

  /**
   * The firewall mode this resource provisions, derived by the service from the Marketplace plan.
   * This property is read-only: any caller-supplied value is discarded and replaced with the mode
   * derived from the plan. It is absent on firewalls stored before this property was introduced,
   * and a reader must treat an absent value as CNGFW.
   */
  @added(Versions.v2026_09_25_preview)
  @visibility(Lifecycle.Read)
  firewallMode?: FirewallMode;

  /**
   * AI Gateway configuration. Required when firewallMode is AIRSM; must be absent for CNGFW firewalls.
   */
  @added(Versions.v2026_11_27_preview)
  aigwConfig?: AiGatewayConfig;

  /**
   * Associated Rulestack
   */
  associatedRulestack?: RulestackDetails;

  /**
   * DNS settings for Firewall
   */
  dnsSettings: DNSSettings;

  /**
   * Frontend settings for Firewall
   */
  @identifiers(#[])
  frontEndSettings?: FrontendSetting[];

  /**
   * Provisioning state of the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * Billing plan information.
   */
  planData: PlanData;

  /**
   * Marketplace details
   */
  marketplaceDetails: MarketplaceDetails;
}

/**
 * Network settings for Firewall
 */
model NetworkProfile {
  /**
   * Vnet configurations
   */
  vnetConfiguration?: VnetConfiguration;

  /**
   * Vwan configurations
   */
  vwanConfiguration?: VwanConfiguration;

  /**
   * vnet or vwan, cannot be updated
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  networkType: NetworkType;

  /**
   * List of IPs associated with the Firewall
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  @identifiers(#[])
  publicIps: IPAddress[];

  /**
   * Enable egress NAT, enabled by default
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  enableEgressNat: EgressNat;

  /**
   * Egress nat IP to use
   */
  @identifiers(#[])
  egressNatIp?: IPAddress[];

  /**
   * Non-RFC 1918 address
   */
  trustedRanges?: string[];

  /**
   * Array of ipv4 destination address for which source NAT is to be performed
   */
  privateSourceNatRulesDestination?: string[];

  /**
   * Time in minutes an outbound source NAT session can stay inactive before termination, Default will be 4.
   */
  @added(Versions.v2026_08_27_preview)
  @minValue(4)
  @maxValue(120)
  outboundIdleTimeoutInMinutes?: int32;

  /**
   * Send a TCP reset when an inactive outbound source NAT session is terminated, Default will be Enabled.
   */
  @added(Versions.v2026_08_27_preview)
  outboundTcpReset?: TcpReset;
}

/**
 * VnetInfo for Firewall Networking
 */
model VnetConfiguration {
  /**
   * Azure Virtual Network
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  vnet: IPAddressSpace;

  /**
   * Trust Subnet
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  trustSubnet: IPAddressSpace;

  /**
   * Untrust Subnet
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  unTrustSubnet: IPAddressSpace;

  /**
   * IP of trust subnet for UDR
   */
  ipOfTrustSubnetForUdr?: IPAddress;
}

/**
 * IP Address Space
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model IPAddressSpace {
  /**
   * Resource Id
   */
  resourceId?: string;

  /**
   * Address Space
   */
  addressSpace?: string;
}

/**
 * IP Address
 */
model IPAddress {
  /**
   * Resource Id
   */
  resourceId?: string;

  /**
   * Address value
   */
  address?: string;
}

/**
 * VwanInfo for Firewall Networking
 */
model VwanConfiguration {
  /**
   * Network Virtual Appliance resource ID
   */
  networkVirtualApplianceId?: string;

  /**
   * vHub Address
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  vHub: IPAddressSpace;

  /**
   * Trust Subnet
   */
  trustSubnet?: IPAddressSpace;

  /**
   * Untrust Subnet
   */
  unTrustSubnet?: IPAddressSpace;

  /**
   * IP of trust subnet for UDR
   */
  ipOfTrustSubnetForUdr?: IPAddress;
}

/**
 * Panorama Config
 */
model PanoramaConfig {
  /**
   * Base64 encoded string representing Panorama parameters to be used by Firewall to connect to Panorama. This string is generated via azure plugin in Panorama
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  configString: string;

  /**
   * VM auth key for panorama connectivity
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/secret-prop" "Sensitive value returned by this read-only property in the released contract since the first stable version (2022-08-29). Applying @secret now emits `format: password` + `x-ms-secret: true`, which openapi-diff reports as TypeFormatChanged (Error) against every shipped version, and @secret cannot be version-gated (no versioning decorator targets it). Deferred to a future breaking-change window."
  @visibility(Lifecycle.Read)
  vmAuthKey?: string;

  /**
   * Primary Panorama Server IP address value in dotted format for IPv4
   */
  @visibility(Lifecycle.Read)
  panoramaServer?: string;

  /**
   * Secondary Panorama Server IP address value in dotted format for IPv4
   */
  @visibility(Lifecycle.Read)
  panoramaServer2?: string;

  /**
   * Panorama Device Group to join
   */
  @visibility(Lifecycle.Read)
  dgName?: string;

  /**
   * Panorama Template Stack to join - (Once configured we can not edit the value)
   */
  @visibility(Lifecycle.Read)
  tplName?: string;

  /**
   * Panorama Collector Group to join - (Once configured we can not edit the value)
   */
  @visibility(Lifecycle.Read)
  cgName?: string;

  /**
   * Resource name(may be unique) for PN admin
   */
  @visibility(Lifecycle.Read)
  hostName?: string;
}

/**
 * This field is only present if Strata Cloud Manager is managing the policy for this firewall
 */
model StrataCloudManagerConfig {
  /**
   * Strata Cloud Manager name which is intended to manage the policy for this firewall.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  cloudManagerName: string;

  /**
   * The Strata Cloud Manager link code supplied by the customer and validated through the
   * resolveStrataCloudManager provider action.
   */
  @added(Versions.v2026_09_25_preview)
  scmLinkCode?: string;
}

/**
 * Associated rulestack details
 */
model RulestackDetails {
  /**
   * Resource Id
   */
  resourceId?: string;

  /**
   * Associated rulestack Id
   */
  rulestackId?: string;

  /**
   * Rulestack location
   */
  location?: string;
}

/**
 * DNS Proxy settings for Firewall
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model DNSSettings {
  /**
   * Enable DNS proxy, disabled by default
   */
  enableDnsProxy?: DNSProxy;

  /**
   * Enabled DNS proxy type, disabled by default
   */
  enabledDnsType?: EnabledDNSType;

  /**
   * List of IPs associated with the Firewall
   */
  @identifiers(#[])
  dnsServers?: IPAddress[];
}

/**
 * Frontend setting for Firewall
 */
model FrontendSetting {
  /**
   * Settings name
   */
  name: string;

  /**
   * Protocol Type
   */
  protocol: ProtocolType;

  /**
   * Frontend configurations
   */
  frontendConfiguration: EndpointConfiguration;

  /**
   * Backend configurations
   */
  backendConfiguration: EndpointConfiguration;

  /**
   * Time in minutes an inbound session can stay inactive before termination, Default will be 4.
   */
  @added(Versions.v2026_08_27_preview)
  @minValue(4)
  @maxValue(100)
  idleTimeoutInMinutes?: int32;

  /**
   * Send a TCP reset when an inactive inbound session is terminated, Default will be Disabled.
   */
  @added(Versions.v2026_08_27_preview)
  tcpReset?: TcpReset;

  /**
   * Hash algorithm used to distribute inbound traffic, Default will be a five-tuple hash.
   */
  @added(Versions.v2026_08_27_preview)
  loadDistribution?: LoadDistribution;
}

/**
 * Endpoint Configuration for frontend and backend
 */
model EndpointConfiguration {
  /**
   * port ID
   */
  port: string;

  /**
   * Address Space
   */
  address: IPAddress;
}

/**
 * Billing plan information.
 */
model PlanData {
  /**
   * different usage type like PAYG/COMMITTED
   */
  usageType?: UsageType;

  /**
   * different billing cycles like MONTHLY/WEEKLY
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  billingCycle: BillingCycle;

  /**
   * plan id as published by Liftr.PAN
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  @maxLength(50)
  planId: string;

  /**
   * date when plan was applied
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  effectiveDate?: utcDateTime;
}

/**
 * MarketplaceDetails of PAN Firewall resource
 */
model MarketplaceDetails {
  /**
   * Marketplace Subscription Id
   */
  @visibility(Lifecycle.Read)
  marketplaceSubscriptionId?: string;

  /**
   * Offer Id
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  offerId: string;

  /**
   * Publisher Id
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  publisherId: string;

  /**
   * Marketplace Subscription Status
   */
  marketplaceSubscriptionStatus?: MarketplaceSubscriptionStatus;
}

/**
 * Cloud Manager Tenant
 */
model CloudManagerTenantList {
  /**
   * List of Cloud Manager Tenants
   */
  value: string[];
}

/**
 * Product serial and status for the service
 */
model ProductSerialNumberStatus {
  /**
   * product Serial associated with given resource
   */
  serialNumber?: string;

  /**
   * allocation status of the product serial number
   */
  status: ProductSerialStatusValues;
}

/**
 * Support information for the service
 */
model SupportInfoModel {
  /**
   * product SKU associated with given resource
   */
  productSku?: string;

  /**
   * product Serial associated with given resource
   */
  productSerial?: string;

  /**
   * account registered in Customer Support Portal
   */
  accountRegistrationStatus?: RegistrationStatus;

  /**
   * Support account associated with given resource
   */
  accountId?: string;

  /**
   * Product usage is in free trial period
   */
  freeTrial?: EnableStatus;

  /**
   * Free trial days remaining
   */
  freeTrialDaysLeft?: int32;

  /**
   * Free trial credit remaining
   */
  freeTrialCreditLeft?: int32;

  /**
   * URL for paloaltonetworks live community
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  helpURL?: string;

  /**
   * URL for paloaltonetworks Customer Service Portal
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  supportURL?: string;

  /**
   * URL for registering product in paloaltonetworks Customer Service Portal
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  registerURL?: string;

  /**
   * URL for Strata Cloud Manager
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
  hubUrl?: string;

  /**
   * credits purchased, unit per hour
   */
  credits?: int32;

  /**
   * monthly credit is computed as credits * days in calendar month
   */
  monthlyCreditLeft?: int32;

  /**
   * date in format yyyy-mm-dd
   */
  startDateForCredits?: string;

  /**
   * date in format yyyy-mm-dd
   */
  endDateForCredits?: string;
}

/**
 * The type used for update operations of the FirewallResource.
 */
model FirewallResourceUpdate {
  /**
   * The managed service identities assigned to this resource.
   */
  identity?: AzureResourceManagerManagedIdentityProperties;

  /**
   * Resource tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  tags?: Record<string>;

  /**
   * The updatable properties of the FirewallResource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  properties?: FirewallResourceUpdateProperties;
}

/**
 * The updatable properties of the FirewallResource.
 */
model FirewallResourceUpdateProperties {
  /**
   * panEtag info
   */
  panEtag?: string;

  /**
   * Network settings
   */
  networkProfile?: NetworkProfile;

  /**
   * Panorama Managed: Default is False. Default will be CloudSec managed
   */
  isPanoramaManaged?: BooleanEnum;

  /**
   * Strata Cloud Managed: Default is False. Default will be CloudSec managed
   */
  isStrataCloudManaged?: BooleanEnum;

  /**
   * Panorama Configuration
   */
  panoramaConfig?: PanoramaConfig;

  /**
   * Strata Cloud Manager Configuration, only applicable if Strata Cloud Manager is selected.
   */
  strataCloudManagerConfig?: StrataCloudManagerConfig;

  /**
   * Associated Rulestack
   */
  associatedRulestack?: RulestackDetails;

  /**
   * DNS settings for Firewall
   */
  dnsSettings?: DNSSettings;

  /**
   * Frontend settings for Firewall
   */
  @identifiers(#[])
  frontEndSettings?: FrontendSetting[];

  /**
   * Billing plan information.
   */
  planData?: PlanData;

  /**
   * Marketplace details
   */
  marketplaceDetails?: MarketplaceDetails;

  /**
   * AI Gateway configuration updates for an AIRSM firewall.
   */
  @added(Versions.v2026_11_27_preview)
  aigwConfig?: AiGatewayConfigUpdate;
}

/**
 * PAN Rulestack Describe Object
 */
model GlobalRulestackInfo {
  /**
   * rulestack description
   */
  azureId: string;
}

/**
 * Log Settings for Firewall
 */
model LogSettings {
  /**
   * One of possible log type
   */
  logType?: LogType;

  /**
   * Log option SAME/INDIVIDUAL
   */
  logOption?: LogOption;

  /**
   * Application Insight details
   */
  applicationInsights?: ApplicationInsights;

  /**
   * Common destination configurations
   */
  commonDestination?: LogDestination;

  /**
   * Traffic destination configurations
   */
  trafficLogDestination?: LogDestination;

  /**
   * Threat destination configurations
   */
  threatLogDestination?: LogDestination;

  /**
   * Decrypt destination configurations
   */
  decryptLogDestination?: LogDestination;
}

/**
 * Application Insights key
 */
model ApplicationInsights {
  /**
   * Resource id for Application Insights
   */
  id?: string;

  /**
   * Application Insights key
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/secret-prop" "Sensitive value present in the released contract since the first stable version (2022-08-29). Applying @secret now emits `format: password` + `x-ms-secret: true`, which openapi-diff reports as TypeFormatChanged (Error) against every shipped version, and @secret cannot be version-gated (no versioning decorator targets it). Deferred to a future breaking-change window."
  key?: string;
}

/**
 * Log Destination
 */
model LogDestination {
  /**
   * Storage account configurations
   */
  storageConfigurations?: StorageAccount;

  /**
   * Event Hub configurations
   */
  eventHubConfigurations?: EventHub;

  /**
   * Monitor Log configurations
   */
  monitorConfigurations?: MonitorLog;
}

/**
 * Storage Account configurations
 */
model StorageAccount {
  /**
   * Resource ID of storage account
   */
  id?: string;

  /**
   * Subscription Id
   */
  subscriptionId?: string;

  /**
   * Storage account name
   */
  accountName?: string;
}

/**
 * EventHub configurations
 */
model EventHub {
  /**
   * Resource ID of EventHub
   */
  id?: string;

  /**
   * Subscription Id
   */
  subscriptionId?: string;

  /**
   * EventHub name
   */
  name?: string;

  /**
   * EventHub namespace
   */
  nameSpace?: string;

  /**
   * EventHub policy name
   */
  policyName?: string;
}

/**
 * MonitorLog configurations
 */
model MonitorLog {
  /**
   * Resource ID of MonitorLog
   */
  id?: string;

  /**
   * Subscription Id
   */
  subscriptionId?: string;

  /**
   * MonitorLog workspace
   */
  workspace?: string;

  /**
   * Primary Key value for Monitor
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/secret-prop" "Sensitive value present in the released contract since the first stable version (2022-08-29). Applying @secret now emits `format: password` + `x-ms-secret: true`, which openapi-diff reports as TypeFormatChanged (Error) against every shipped version, and @secret cannot be version-gated (no versioning decorator targets it). Deferred to a future breaking-change window."
  primaryKey?: string;

  /**
   * Secondary Key value for Monitor
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/secret-prop" "Sensitive value present in the released contract since the first stable version (2022-08-29). Applying @secret now emits `format: password` + `x-ms-secret: true`, which openapi-diff reports as TypeFormatChanged (Error) against every shipped version, and @secret cannot be version-gated (no versioning decorator targets it). Deferred to a future breaking-change window."
  secondaryKey?: string;
}

/**
 * Log collection using the Azure Monitor Log Ingestion API (Data Collection Rule based).
 * This supersedes the legacy HTTP Data Collector `MonitorLog` for firewalls that have migrated
 * to the modern DCR ingestion path. When this block is supplied, all four fields are required.
 */
@added(Versions.v2026_07_29_preview)
model MonitorLogV2 {
  /**
   * ARM resource ID of the Data Collection Rule (DCR) that governs how these logs are transformed and routed.
   */
  dcrId: Azure.Core.armResourceIdentifier;

  /**
   * HTTPS logs ingestion endpoint that receives the data (the DCR's logs ingestion endpoint or its Data Collection Endpoint).
   */
  logIngestionEndpoint: url;

  /**
   * Immutable ID of the Data Collection Rule (the value that begins with `dcr-`).
   */
  dcrImmutableId: string;

  /**
   * DCR input stream that receives the data. For a custom table this is typically `Custom-<TableName>`.
   */
  streamName: string;
}

/**
 * Log Destination for the Azure Monitor Log Ingestion (Data Collection Rule) method. Carries the DCR-based `monitorConfigurationsV2`.
 */
@added(Versions.v2026_07_29_preview)
model LogDestinationV2 {
  /**
   * Storage account configurations
   */
  storageConfigurations?: StorageAccount;

  /**
   * Event Hub configurations
   */
  eventHubConfigurations?: EventHub;

  /**
   * Azure Monitor Log Ingestion (Data Collection Rule) configuration for this destination.
   */
  monitorConfigurationsV2?: MonitorLogV2;
}

/**
 * Log Ingestion Settings for a firewall (Azure Monitor Log Ingestion / Data Collection Rule based).
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Sync proxy resource: log ingestion settings are forwarded to the partner synchronously (no async provisioning), so there is intentionally no provisioningState field — consistent with the firewall's other sync child resources."
@added(Versions.v2026_07_29_preview)
model LogIngestionSettingsProperties {
  /**
   * One of possible log type
   */
  logType?: LogType;

  /**
   * Log option SAME/INDIVIDUAL
   */
  logOption?: LogOption;

  /**
   * Application Insight details
   */
  applicationInsights?: ApplicationInsights;

  /**
   * Common destination configurations
   */
  commonDestination?: LogDestinationV2;

  /**
   * Traffic destination configurations
   */
  trafficLogDestination?: LogDestinationV2;

  /**
   * Threat destination configurations
   */
  threatLogDestination?: LogDestinationV2;

  /**
   * Decrypt destination configurations
   */
  decryptLogDestination?: LogDestinationV2;
}

/**
 * Support information for the resource
 */
model SupportInfo {
  /**
   * product SKU associated with given resource
   */
  productSku?: string;

  /**
   * product Serial associated with given resource
   */
  productSerial?: string;

  /**
   * account registered in Customer Support Portal
   */
  accountRegistered?: BooleanEnum;

  /**
   * Support account associated with given resource
   */
  accountId?: string;

  /**
   * user domain is supported in Customer Support Portal
   */
  userDomainSupported?: BooleanEnum;

  /**
   * user registered in Customer Support Portal
   */
  userRegistered?: BooleanEnum;

  /**
   * Product usage is in free trial period
   */
  freeTrial?: BooleanEnum;

  /**
   * Free trial days remaining
   */
  freeTrialDaysLeft?: int32;

  /**
   * Free trial credit remaining
   */
  freeTrialCreditLeft?: int32;

  /**
   * URL for paloaltonetworks live community
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  helpURL?: string;

  /**
   * URL for paloaltonetworks Customer Service Portal
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  supportURL?: string;

  /**
   * URL for registering product in paloaltonetworks Customer Service Portal
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  registerURL?: string;
}

/**
 * Config for Metrics for firewall metrics
 */
model MetricsObject {
  /**
   * Resource Id of application insights resource
   */
  applicationInsightsResourceId: string;

  /**
   * Connection string of application insights resource
   */
  applicationInsightsConnectionString: string;

  /**
   * read only string representing last create or update
   */
  panEtag?: string;

  /**
   * Provisioning state of the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/**
 * Firewall Status
 */
model FirewallStatusProperty {
  /**
   * Panorama Managed: Default is False. Default will be CloudSec managed
   */
  @visibility(Lifecycle.Read)
  isPanoramaManaged?: BooleanEnum;

  /**
   * Current status of the Firewall
   */
  @visibility(Lifecycle.Read)
  healthStatus?: HealthStatus;

  /**
   * Detail description of current health of the Firewall
   */
  @visibility(Lifecycle.Read)
  healthReason?: string;

  /**
   * Panorama Status
   */
  @visibility(Lifecycle.Read)
  panoramaStatus?: PanoramaStatus;

  /**
   * Provisioning state of the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ReadOnlyProvisioningState;

  /**
   * Strata Cloud Manager
   */
  @visibility(Lifecycle.Read)
  isStrataCloudManaged?: BooleanEnum;

  /**
   * This field is only present if Strata Cloud Manager is managing the policy for this firewall
   */
  strataCloudManagerInfo?: StrataCloudManagerInfo;
}

/**
 * Panorama connectivity information
 */
model PanoramaStatus {
  /**
   * Primary Panorama connection status
   */
  @visibility(Lifecycle.Read)
  panoramaServerStatus?: ServerStatus;

  /**
   * Secondary Panorama connection status
   */
  @visibility(Lifecycle.Read)
  panoramaServer2Status?: ServerStatus;
}

/**
 * Strata Cloud Manager Info
 */
model StrataCloudManagerInfo {
  /**
   * Strata Cloud Manager folder in which this firewall has been placed
   */
  folderName?: string;

  /**
   * URL for Strata Cloud Manager
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
  hubUrl?: string;
}

/**
 * The type used for update operations of the LocalRulestackResource.
 */
model LocalRulestackResourceUpdate {
  /**
   * The managed service identities assigned to this resource.
   */
  identity?: AzureResourceManagerManagedIdentityProperties;

  /**
   * Resource tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  tags?: Record<string>;

  /**
   * The updatable properties of the LocalRulestackResource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  properties?: LocalRulestackResourceUpdateProperties;
}

/**
 * The updatable properties of the LocalRulestackResource.
 */
model LocalRulestackResourceUpdateProperties {
  /**
   * PanEtag info
   */
  panEtag?: string;

  /**
   * Rulestack Location, Required for GlobalRulestacks, Not for LocalRulestacks
   */
  panLocation?: string;

  /**
   * Rulestack Type
   */
  scope?: ScopeType;

  /**
   * subscription scope of global rulestack
   */
  associatedSubscriptions?: string[];

  /**
   * rulestack description
   */
  description?: string;

  /**
   * Mode for default rules creation
   */
  defaultMode?: DefaultMode;

  /**
   * minimum version
   */
  minAppIdVersion?: string;

  /**
   * Security Profile
   */
  securityServices?: SecurityServices;
}

@added(Versions.v2026_05_11_preview)
@doc("Network protocol filter for packet capture.")
union CustomCaptureConfigurationsProtocol {
  string,

  @doc("Transmission Control Protocol.")
  "TCP",

  @doc("User Datagram Protocol.")
  "UDP",
}

@added(Versions.v2026_05_11_preview)
@doc("Firewall stage at which to capture packets.")
union CustomCaptureConfigurationsStage {
  string,

  @doc("Capture packets when received by the firewall.")
  "Receive",

  @doc("Capture packets when transmitted by the firewall.")
  "Transmit",

  @doc("Capture packets at the firewall processing stage.")
  "Firewall",

  @doc("Capture packets that were dropped by the firewall.")
  "Drop",
}

@added(Versions.v2026_05_11_preview)
@doc("Current state of the custom capture operation. Single source of truth — clients poll until this reaches a terminal value (Success / Failed).")
union CustomCaptureConfigurationsStatus {
  string,

  @doc("Capture is still running.")
  "InProgress",

  @doc("Capture completed successfully and the file has been written to storage.")
  "Success",

  @doc("Capture failed; see properties.pcapDetailReason and the root error envelope for details.")
  "Failed",
}

@added(Versions.v2026_05_11_preview)
@doc("A single packet-capture filter rule. sourcePort is OPTIONAL — when omitted, any source port matches.")
model CustomCaptureConfigurationsFilter {
  @doc("Network protocol — TCP or UDP.")
  protocol: CustomCaptureConfigurationsProtocol;

  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  @doc("Source IPv4 address in dotted format (e.g., 10.0.0.5).")
  sourceIpAddress: string;

  @doc("Source port number (1-65535). Optional — omit to match any source port.")
  @minValue(1)
  @maxValue(65535)
  sourcePort?: int32;

  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  @doc("Destination IPv4 address in dotted format (e.g., 52.39.204.87).")
  destinationIpAddress: string;

  @doc("Destination port number (1-65535). Required.")
  @minValue(1)
  @maxValue(65535)
  destinationPort: int32;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Sync proxy resource: capture state is tracked by the read-only `pcapStatus` field, which is the single source of truth; a separate provisioningState is intentionally omitted."
@added(Versions.v2026_05_11_preview)
@doc("Properties of a Custom Capture Configuration. NOTE: this is a sync proxy resource, NOT an LRO — there is intentionally no provisioningState field.")
model CustomCaptureConfigurationsProperties {
  @doc("List of filters to match packets against (1-4 entries). Required on PUT (input). May be omitted in GET responses while pcapStatus is InProgress because the backend has not finalized echo-back yet; echoed in terminal Success responses.")
  @identifiers(#[])
  @minItems(1)
  @maxItems(4)
  pcapFilter?: CustomCaptureConfigurationsFilter[];

  @doc("List of firewall stages where packets should be captured (1-4 entries). Required on PUT (input). May be omitted in GET responses while pcapStatus is InProgress because the backend has not finalized echo-back yet; echoed in terminal Success responses.")
  @minItems(1)
  @maxItems(4)
  pcapStages?: CustomCaptureConfigurationsStage[];

  @doc("Capture duration in seconds (1-180). Required on PUT (input). May be omitted in GET responses while pcapStatus is InProgress because the backend has not finalized echo-back yet; echoed in terminal Success responses.")
  @minValue(1)
  @maxValue(180)
  durationInSec?: int32;

  @doc("ARM resource ID of the customer's storage account where the capture file will be written. Required on PUT (input). May be omitted in GET responses while pcapStatus is InProgress because the backend has not finalized echo-back yet; echoed in terminal Success responses.")
  storageAccountResourceId?: string;

  @doc("Current capture status. Read-only. Clients should poll GET until this is Success or Failed.")
  @visibility(Lifecycle.Read)
  pcapStatus?: CustomCaptureConfigurationsStatus;

  @doc("Detailed reason for the current status, populated by PAN. Typically set when pcapStatus is Failed. Read-only.")
  @visibility(Lifecycle.Read)
  pcapDetailReason?: string;

  @doc("Polling-cadence hint in seconds. Set on non-terminal responses (pcapStatus = InProgress) so clients know how long to wait before the next GET. Omitted on terminal responses (Success / Failed). Read-only.")
  @visibility(Lifecycle.Read)
  nextCheckInSeconds?: int32;

  @doc("Human-readable status message for display in client UIs (Portal blade, CLI output, etc.). English only. Read-only.")
  @visibility(Lifecycle.Read)
  message?: string;
}

/**
 * A single Marketplace plan, enriched with the firewall mode it provisions.
 */
@added(Versions.v2026_09_25_preview)
model MarketplacePlanInfo {
  /**
   * The Marketplace plan identifier.
   */
  planId: string;

  /**
   * The plan display name shown to the customer. The property is omitted when the Marketplace
   * catalogue does not publish a display name for the plan.
   */
  displayName?: string;

  /**
   * The plan description.
   */
  description?: string;

  /**
   * The firewall mode this plan provisions. The property is omitted when the plan cannot be
   * classified into exactly one mode, in which case the mode is left out rather than guessed.
   */
  firewallMode?: FirewallMode;
}

/**
 * A single Marketplace offer and the plans it exposes to the caller. The entry carries the standard
 * Azure Resource Manager proxy-resource identity.
 */
@subscriptionResource
@added(Versions.v2026_09_25_preview)
model OfferPlanGroup
  is Azure.ResourceManager.ProxyResource<OfferPlanGroupProperties> {
  /**
   * The Marketplace offer identifier.
   */
  ...ResourceNameParameter<
    Resource = OfferPlanGroup,
    KeyName = "offerName",
    SegmentName = "marketplaceOffers",
    NamePattern = "^[A-Za-z0-9_-]{1,50}$"
  >;
}

@@doc(OfferPlanGroup.name, "The Marketplace offer identifier.");

/**
 * The plans belonging to a single Marketplace offer.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "marketplaceOffers is a read-only pure proxy resource with no provisioning lifecycle."
@added(Versions.v2026_09_25_preview)
model OfferPlanGroupProperties {
  /**
   * The Marketplace publisher identifier.
   */
  publisherId: string;

  /**
   * The Marketplace offer identifier.
   */
  offerId: string;

  /**
   * The plans visible to the caller for this offer. The list may be empty.
   */
  @identifiers(#[])
  plans: MarketplacePlanInfo[];
}

/**
 * The Marketplace offers available to the subscription, each carrying the plans visible to the caller.
 */
@added(Versions.v2026_09_25_preview)
model MarketplaceOffersResult {
  /**
   * The offer groups. An empty catalogue is returned as an empty list.
   */
  @identifiers(#[])
  @TypeSpec.pageItems
  value: OfferPlanGroup[];

  /**
   * The link to the next page of offer groups. The catalogue is returned in a single page today,
   * so this is not populated; it is declared so that pagination can be introduced later without a
   * breaking change. Clients must follow it when present and stop when it is absent.
   */
  @TypeSpec.nextLink
  nextLink?: url;
}

/**
 * The Strata Cloud Manager link code to resolve.
 */
@added(Versions.v2026_09_25_preview)
model ScmLinkCodeRequest {
  /**
   * The Strata Cloud Manager link code supplied by the customer.
   */
  scmLinkCode: string;
}

/**
 * The Strata Cloud Manager instance a link code is bound to.
 */
@added(Versions.v2026_09_25_preview)
model StrataCloudManagerInstance {
  /**
   * The resolved Strata Cloud Manager instance name. This value feeds
   * properties.strataCloudManagerConfig.cloudManagerName on the firewall create payload.
   */
  cloudManagerTenantName: string;
}

/**
 * AI Gateway configuration for an AIRSM firewall. If the port is omitted
 * from a create or replace request, the service uses its default.
 */
@added(Versions.v2026_11_27_preview)
model AiGatewayConfig {
  /**
   * AI Gateway name.
   */
  @minLength(2)
  @maxLength(64)
  @pattern("^(?![-_])(?!.*[-_]{2})(?!.*[-_]$)[a-zA-Z0-9][a-zA-Z0-9-]{1,63}$")
  name: string;

  /**
   * Prefix of the AI Gateway fully qualified domain name.
   */
  @minLength(2)
  @maxLength(64)
  @pattern("^(?![-_])(?!.*[-_]{2})(?!.*[-_]$)[a-zA-Z0-9][a-zA-Z0-9-]{1,63}$")
  fqdnPrefix: string;

  /**
   * Public IP address the AI Gateway is exposed on.
   */
  publicIp: IPAddress;

  /**
   * Port the AI Gateway listens on.
   */
  @minValue(1)
  @maxValue(65534)
  port?: int32;
}

/**
 * AI Gateway configuration properties to update.
 */
@added(Versions.v2026_11_27_preview)
model AiGatewayConfigUpdate {
  ...OptionalProperties<AiGatewayConfig>;
}

/**
 * Destination type for AI Gateway logs.
 */
@added(Versions.v2026_11_27_preview)
union AiGatewayLogTargetType {
  string,

  /**
   * Logs are written to an Azure Storage account blob container.
   */
  StorageAccount: "STORAGE_ACCOUNT",
}

/**
 * Storage account destination for AI Gateway logs.
 */
@added(Versions.v2026_11_27_preview)
model AiGatewayLogStorageAccount {
  /**
   * Resource ID of the storage account.
   */
  armId: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Storage/storageAccounts";
    }
  ]>;

  /**
   * Name of the blob container the logs are written to.
   */
  containerName: string;
}

/**
 * AI Gateway log settings for an AIRSM firewall.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Synchronous proxy resource: operation outcomes are returned directly; the resource has no ongoing provisioning lifecycle."
@added(Versions.v2026_11_27_preview)
model AiGatewayLogSettingsProperties {
  /**
   * Log destination type.
   */
  targetType: AiGatewayLogTargetType;

  /**
   * Storage account destination for the logs.
   */
  storageAccount: AiGatewayLogStorageAccount;
}
