import "@typespec/rest";
import "@typespec/http";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/versioning";
import "@typespec/openapi";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using Azure.ResourceManager.Foundations;
using TypeSpec.Versioning;
using TypeSpec.OpenAPI;

namespace Dynatrace.Observability;

/**
 * Ingestion key with secret and read-only attributes for all API versions.
 */
@secret
@extension("readOnly", true)
scalar SecretIngestionKey extends string;

/**
 * Shorthand for setting length limit, used by the 2021-06-01-preview API version.
 */
@minLength(5)
@maxLength(50)
scalar MediumString extends string;

/**
 * A read-only string, used by the 2021-06-01-preview API version.
 */
@extension("readOnly", true)
scalar ReadOnlyString extends string;

/**
 * Indicates whether metrics are being sent.
 */
union SendingMetricsStatus {
  string,

  /** Metrics sending is enabled. */
  Enabled: "Enabled",

  /** Metrics sending is disabled. */
  Disabled: "Disabled",
}

/**
 * Indicates whether logs are being sent.
 */
union SendingLogsStatus {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Enabled: "Enabled",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Disabled: "Disabled",
}

/**
 * Indicates whether Smartscape is enabled.
 */
@added(Dynatrace.Observability.Versions.v2026_01_07_preview)
union SmartscapeStatus {
  string,

  /** Smartscape is enabled. */
  Enabled: "Enabled",

  /** Smartscape is disabled. */
  Disabled: "Disabled",
}

/**
 * The operation for the patch on the resource.
 */
union SubscriptionListOperation {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  AddBegin: "AddBegin",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  AddComplete: "AddComplete",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  DeleteBegin: "DeleteBegin",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  DeleteComplete: "DeleteComplete",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Active: "Active",
}

/**
 * The state of monitoring.
 */
union Status {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  InProgress: "InProgress",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Active: "Active",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Failed: "Failed",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Deleting: "Deleting",
}

/**
 * Indicates whether AAD logs are being sent.
 */
union SendAadLogsStatus {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Enabled: "Enabled",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Disabled: "Disabled",
}

/**
 * Indicates whether subscription logs are being sent.
 */
union SendSubscriptionLogsStatus {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Enabled: "Enabled",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Disabled: "Disabled",
}

/**
 * Indicates whether activity logs are being sent.
 */
union SendActivityLogsStatus {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Enabled: "Enabled",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Disabled: "Disabled",
}

/**
 * Valid actions for a filtering tag. Exclusion takes priority over inclusion.
 */
union TagAction {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Include: "Include",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Exclude: "Exclude",
}

/**
 * Provisioning state of the monitoring resource
 */
union ProvisioningState {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Accepted: "Accepted",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Creating: "Creating",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Updating: "Updating",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Deleting: "Deleting",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Succeeded: "Succeeded",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Failed: "Failed",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Canceled: "Canceled",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Deleted: "Deleted",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  NotSpecified: "NotSpecified",
}

/**
 * Install/Uninstall action.
 */
union Action {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Install: "Install",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Uninstall: "Uninstall",
}

/**
 * Add or Remove connectors for SRE agents.
 */
@added(Dynatrace.Observability.Versions.v2025_11_03_preview)
union ConnectorAction {
  string,

  /**
   * Add connector actions
   */
  Add: "Add",

  /**
   * Remove connector action
   */
  Remove: "Remove",
}

/**
 * Flag specifying if the resource monitoring is enabled or disabled.
 */
union MonitoringStatus {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Enabled: "Enabled",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Disabled: "Disabled",
}

/**
 * Flag specifying the Marketplace Subscription Status of the resource. If payment is not made in time, the resource will go in Suspended state.
 */
union MarketplaceSubscriptionStatus {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Active: "Active",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Suspended: "Suspended",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @added(Versions.v2024_04_24_preview)
  Unsubscribed: "Unsubscribed",
}

/**
 * Marketplace resource autorenew flag
 */
union MarketplaceSaasAutoRenew {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  On: "On",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Off: "Off",
}

/**
 * Various states of the SSO resource
 */
union SingleSignOnStates {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Initial: "Initial",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Enable: "Enable",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Disable: "Disable",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Existing: "Existing",
}

/**
 * Liftr resource category
 */
union LiftrResourceCategories {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Unknown: "Unknown",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  MonitorLogs: "MonitorLogs",
}

/**
 * The kind of managed identity assigned to this resource.
 */
union ManagedIdentityType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  SystemAssigned: "SystemAssigned",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  UserAssigned: "UserAssigned",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @added(Versions.v2022_10_01_preview)
  SystemAndUserAssigned: "SystemAndUserAssigned",
}

/**
 * The type of identity that created the resource.
 */
union CreatedByType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  User: "User",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Application: "Application",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  ManagedIdentity: "ManagedIdentity",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Key: "Key",
}

/**
 * The intended executor of the operation; as in Resource Based Access Control (RBAC) and audit logs UX. Default value is "user,system"
 */
union Origin {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  user: "user",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  system: "system",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  `user,system`: "user,system",
}

/**
 * Enum. Indicates the action type. "Internal" refers to actions that are for internal only APIs.
 */
union ActionType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Internal: "Internal",
}

/**
 * The monitoring mode of OneAgent
 */
union MonitoringType {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  CLOUD_INFRASTRUCTURE: "CLOUD_INFRASTRUCTURE",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  FULL_STACK: "FULL_STACK",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @added(Versions.v2024_04_24_preview)
  DISCOVERY: "DISCOVERY",
}

/**
 * Update settings of OneAgent.
 */
union AutoUpdateSetting {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  ENABLED: "ENABLED",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  DISABLED: "DISABLED",
}

/**
 * The current update status of OneAgent.
 */
union UpdateStatus {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  INCOMPATIBLE: "INCOMPATIBLE",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  OUTDATED: "OUTDATED",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  SCHEDULED: "SCHEDULED",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  SUPPRESSED: "SUPPRESSED",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  UNKNOWN: "UNKNOWN",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  UP2DATE: "UP2DATE",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  UPDATE_IN_PROGRESS: "UPDATE_IN_PROGRESS",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  UPDATE_PENDING: "UPDATE_PENDING",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  UPDATE_PROBLEM: "UPDATE_PROBLEM",
}

/**
 * The availability state of OneAgent.
 */
union AvailabilityState {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  CRASHED: "CRASHED",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  LOST: "LOST",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  MONITORED: "MONITORED",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  PRE_MONITORED: "PRE_MONITORED",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  SHUTDOWN: "SHUTDOWN",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  UNEXPECTED_SHUTDOWN: "UNEXPECTED_SHUTDOWN",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  UNKNOWN: "UNKNOWN",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  UNMONITORED: "UNMONITORED",
}

/**
 * Tells whether log modules are enabled or not
 */
union LogModule {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  ENABLED: "ENABLED",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  DISABLED: "DISABLED",
}

/**
 * Indicates whether SSO is enabled or not
 */
union SSOStatus {
  string,
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Enabled: "Enabled",
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  Disabled: "Disabled",
}

/**
 * Request for getting log status for given monitored resource Ids
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model LogStatusRequest {
  /**
   * List of azure resource Id of monitored resources for which we get the log status
   */
  monitoredResourceIds?: string[];
}

/**
 * List of all the resources being monitored by Dynatrace monitor resource
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model MonitoredResourceListResponse is Azure.Core.Page<MonitoredResource>;

/**
 * Details of resource being monitored by Dynatrace monitor resource
 */
model MonitoredResource {
  /**
   * The ARM id of the resource.
   */
  id?: string;

  /**
   * Flag indicating if resource is sending metrics to Dynatrace.
   */
  sendingMetrics?: SendingMetricsStatus;

  /**
   * Reason for why the resource is sending metrics (or why it is not sending).
   */
  reasonForMetricsStatus?: string;

  /**
   * Flag indicating if resource is sending logs to Dynatrace.
   */
  sendingLogs?: SendingLogsStatus;

  /**
   * Reason for why the resource is sending logs (or why it is not sending).
   */
  reasonForLogsStatus?: string;
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model MonitoredSubscriptionPropertiesList
  is Azure.Core.Page<MonitoredSubscriptionProperties>;

/**
 * The request to update subscriptions needed to be monitored by the Dynatrace monitor resource.
 */
model SubscriptionList {
  /**
   * The operation for the patch on the resource.
   */
  @visibility(Lifecycle.Create, Lifecycle.Update)
  operation?: SubscriptionListOperation;

  /**
   * List of subscriptions and the state of the monitoring.
   */
  @identifiers(#[])
  monitoredSubscriptionList?: MonitoredSubscription[];

  /**
   * Provisioning State of the resource
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/**
 * The list of subscriptions and it's monitoring status by current Dynatrace monitor.
 */
model MonitoredSubscription {
  /**
   * The subscriptionId to be monitored.
   */
  subscriptionId: string;

  /**
   * The state of monitoring.
   */
  status?: Status;

  /**
   * The reason of not monitoring the subscription.
   */
  error?: string;

  /**
   * Properties for the Tag rules resource of a Monitor account.
   */
  tagRules?: MonitoringTagRulesProperties;
}

/**
 * Properties for the Tag rules resource of a Monitor account.
 */
model MonitoringTagRulesProperties {
  /**
   * Set of rules for sending logs for the Monitor resource.
   */
  logRules?: LogRules;

  /**
   * Set of rules for sending metrics for the Monitor resource.
   */
  @added(Versions.v2022_10_01_preview)
  metricRules?: MetricRules;

  /**
   * Flag specifying if Smartscape is enabled for the Monitor resource.
   */
  @added(Dynatrace.Observability.Versions.v2026_01_07_preview)
  smartscape?: SmartscapeStatus;

  /**
   * Provisioning state of the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/**
 * Set of rules for sending logs for the Monitor resource.
 */
model LogRules {
  /**
   * Flag specifying if AAD logs should be sent for the Monitor resource.
   */
  sendAadLogs?: SendAadLogsStatus;

  /**
   * Flag specifying if subscription logs should be sent for the Monitor resource.
   */
  sendSubscriptionLogs?: SendSubscriptionLogsStatus;

  /**
   * Flag specifying if activity logs from Azure resources should be sent for the Monitor resource.
   */
  sendActivityLogs?: SendActivityLogsStatus;

  /**
   * List of filtering tags to be used for capturing logs. This only takes effect if SendActivityLogs flag is enabled. If empty, all resources will be captured.
   * If only Exclude action is specified, the rules will apply to the list of all available resources. If Include actions are specified, the rules will only include resources with the associated tags.
   */
  @identifiers(#[])
  filteringTags?: FilteringTag[];
}

/**
 * The definition of a filtering tag. Filtering tags are used for capturing resources and include/exclude them from being monitored.
 */
model FilteringTag {
  /**
   * The name (also known as the key) of the tag.
   */
  name?: string;

  /**
   * The value of the tag.
   */
  value?: string;

  /**
   * Valid actions for a filtering tag. Exclusion takes priority over inclusion.
   */
  action?: TagAction;
}

/**
 * Set of rules for sending metrics for the Monitor resource.
 */
model MetricRules {
  /**
   * Flag specifying if metrics from Azure resources should be sent for the Monitor resource.
   */
  sendingMetrics?: SendingMetricsStatus;

  /**
   * List of filtering tags to be used for capturing metrics. If empty, all resources will be captured. If only Exclude action is specified, the rules will apply to the list of all available resources. If Include actions are specified, the rules will only include resources with the associated tags.
   */
  @identifiers(#[])
  filteringTags?: FilteringTag[];
}

/**
 * Dynatrace resource can be created or not.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model CreateResourceSupportedResponse {
  /**
   * Represents the properties of the resource.
   */
  @identifiers(#[])
  value?: CreateResourceSupportedProperties[];

  /**
   * The link to the next page of items
   */
  nextLink?: string;
}

/**
 * Properties related to the support for creating Dynatrace resources.
 */
model CreateResourceSupportedProperties {
  /**
   * The ARM id of the subscription.
   */
  @visibility(Lifecycle.Read)
  name?: string;

  /**
   * Indicates if selected subscription supports Dynatrace resource creation, if not it is already being monitored for the selected organization via multi subscription feature.
   */
  @visibility(Lifecycle.Read)
  creationSupported?: boolean;
}

/**
 * Response of payload to be passed while installing VM agent.
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model VMExtensionPayload {
  /**
   * Ingestion key of the environment
   */
  ingestionKey?: SecretIngestionKey;

  /**
   * Id of the environment created
   */
  environmentId?: string;
}

/**
 * Resource types for monitored compute resources.
 */
@added(Dynatrace.Observability.Versions.v2025_11_03_preview)
union MonitoredComputeResourceType {
  string,

  /** All monitored compute resource types */
  All: "All",

  /** Azure Kubernetes Service managed clusters */
  ManagedClusters: "managedClusters",
}

/**
 * Request body for listing monitored compute resources. If not provided, returns all monitored compute resources.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@added(Dynatrace.Observability.Versions.v2025_11_03_preview)
model MonitoredComputeResourcesRequest {
  /**
   * The type of compute resources to filter by. Use "All" to get all resource types, or specify a specific type like "managedClusters".
   */
  resourceType?: MonitoredComputeResourceType;
}

/**
 * Response of a list operation for monitored compute resources.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@added(Dynatrace.Observability.Versions.v2025_11_03_preview)
model MonitoredComputeResourceListResponse
  is Azure.Core.Page<MonitoredComputeResourceInfo> {
  /**
   * The type of compute resources in this response. Returns the filter value used in the request (e.g., "managedClusters" or "All").
   */
  resourceType?: string;
}

/**
 * Details of a monitored compute resource monitored by the Dynatrace monitor.
 */
@added(Dynatrace.Observability.Versions.v2025_11_03_preview)
model MonitoredComputeResourceInfo {
  /**
   * The full ARM resource ID of the monitored resource.
   */
  monitoredResourceId?: Azure.Core.armResourceIdentifier;

  /**
   * Flag indicating if the resource is currently being monitored.
   */
  isMonitored?: boolean;

  /**
   * Reason for monitoring status.
   */
  reasonForMonitoringStatus?: string;
}

/**
 * Request for performing Dynatrace agent install/uninstall action through the Azure Dynatrace resource on the provided list of agent resources.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model ManageAgentInstallationRequest {
  /**
   * The list of resources.
   */
  manageAgentInstallationList: ManageAgentList[];

  /**
   * Install/Uninstall action.
   */
  action: Action;
}

/**
 * Request for adding/removing Dynatrace MCP connectors on SRE Agent resource.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@added(Dynatrace.Observability.Versions.v2025_11_03_preview)
model SreAgentConnectorRequest {
  /**
   * The list of ARM resource ID of the MCP connector integrated with SRE Agent resource.
   */
  @Azure.ResourceManager.identifiers(#["mcpConnectorResourceId"])
  mcpConnectorResourceIdList: SreAgentConfiguration[];

  /**
   * Add/Remove action.
   */
  action: ConnectorAction;
}

/**
 * Details of resource that has Dynatrace agent installed through the Azure Dynatrace resource.
 */
model ManageAgentList {
  /**
   * The ARM id of the resource to install/uninstall agent.
   */
  id?: string;
}

/**
 * Properties specific to the monitor resource.
 */
model MonitorProperties {
  /**
   * Status of the monitor.
   */
  monitoringStatus?: MonitoringStatus;

  /**
   * Marketplace subscription status.
   */
  marketplaceSubscriptionStatus?: MarketplaceSubscriptionStatus;

  /**
   * Marketplace resource autorenew flag
   */
  @added(Versions.v2023_09_20_preview)
  marketplaceSaasAutoRenew?: MarketplaceSaasAutoRenew;

  /**
   * Properties of the Dynatrace environment.
   */
  dynatraceEnvironmentProperties?: DynatraceEnvironmentProperties;

  /**
   * Properties of the Dynatrace ingestion.
   */
  @added(Dynatrace.Observability.Versions.v2026_01_07_preview)
  dynatraceIngestionProperties?: DynatraceIngestionProperties;

  /**
   * User info.
   */
  userInfo?: UserInfo;

  /**
   * Billing plan information.
   */
  planData?: PlanData;

  /**
   * Liftr Resource category.
   */
  @visibility(Lifecycle.Read)
  liftrResourceCategory?: LiftrResourceCategories;

  /**
   * The priority of the resource.
   */
  @visibility(Lifecycle.Read)
  liftrResourcePreference?: int32;

  /**
   * Provisioning state of the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  /**
   * SaaS details
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the standard abbreviation for Software as a Service"
  @added(Dynatrace.Observability.Versions.v2026_01_07_preview)
  saaSData?: SaaSData;

  /**
   * SRE Agent configuration to connect to MCP server of Dynatrace for given environment.
   */
  @Azure.ResourceManager.identifiers(#["mcpConnectorResourceId"])
  @added(Dynatrace.Observability.Versions.v2025_11_03_preview)
  @visibility(Lifecycle.Update)
  sreAgentConfiguration?: SreAgentConfiguration[];
}

/**
 * Properties of the Dynatrace environment.
 */
model DynatraceEnvironmentProperties {
  /**
   * User id
   */
  @typeChangedFrom(Versions.v2022_10_01_preview, ReadOnlyString)
  userId?: string;

  /**
   * Dynatrace Account Information
   */
  accountInfo?: AccountInfo;

  /**
   * Dynatrace Environment Information
   */
  environmentInfo?: EnvironmentInfo;

  /**
   * The details of a Dynatrace single sign-on.
   */
  @added(Versions.v2022_10_01_preview)
  singleSignOnProperties?: DynatraceSingleSignOnProperties;
}

/**
 * Properties of the Dynatrace ingestion.
 */
@added(Dynatrace.Observability.Versions.v2026_01_07_preview)
model DynatraceIngestionProperties {
  /**
   * The type of ingestion used for the Dynatrace environment.
   */
  ingestionType?: IngestionType;
}

/**
 * The type of ingestion used for the Dynatrace environment.
 */
@added(Dynatrace.Observability.Versions.v2026_01_07_preview)
union IngestionType {
  string,

  /**
   * Ingestion via Data Acquisition Controller (DAC).
   */
  DataAcquisitionController: "DataAcquisitionController",

  /**
   * Ingestion via Dynatrace ActiveGate.
   */
  ActiveGate: "ActiveGate",
}

/**
 * Response of a list operation.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@added(Dynatrace.Observability.Versions.v2025_11_03_preview)
model SreAgentConfigurationListResponse
  is Azure.Core.Page<SreAgentConfiguration>;

/**
 * SRE Agent configuration to connect to MCP server of Dynatrace for a given organization.
 */
@added(Dynatrace.Observability.Versions.v2025_11_03_preview)
model SreAgentConfiguration {
  /**
   * The ARM resource ID of the MCP connector integrated with SRE Agent resource.
   */
  mcpConnectorResourceId: string;
}

/**
 * Dynatrace Account Information
 */
model AccountInfo {
  /**
   * Account Id of the account this environment is linked to
   */
  @typeChangedFrom(Versions.v2022_10_01_preview, ReadOnlyString)
  accountId?: string;

  /**
   * Region in which the account is created
   */
  @typeChangedFrom(Versions.v2022_10_01_preview, ReadOnlyString)
  regionId?: string;

  /**
   * Name of the customer account / company
   */
  @added(Versions.v2023_11_24_preview)
  companyName?: string;
}

/**
 * Dynatrace Environment Information
 */
model EnvironmentInfo {
  /**
   * Id of the environment created
   */
  @typeChangedFrom(Versions.v2022_10_01_preview, ReadOnlyString)
  environmentId?: string;

  /**
   * Ingestion key of the environment
   */
  ingestionKey?: SecretIngestionKey;

  /**
   * Ingestion endpoint used for sending logs
   */
  @typeChangedFrom(Versions.v2022_10_01_preview, ReadOnlyString)
  logsIngestionEndpoint?: string;

  /**
   * Landing URL for Dynatrace environment
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @added(Versions.v2022_10_01_preview)
  landingURL?: string;

  /**
   * API URL for Dynatrace environment API endpoints
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
  @added(Versions.v2024_04_24)
  apiUrl?: string;
}

/**
 * The details of a Dynatrace single sign-on.
 */
model DynatraceSingleSignOnProperties {
  /**
   * State of Single Sign On
   */
  singleSignOnState?: SingleSignOnStates;

  /**
   * Version of the Dynatrace agent installed on the VM.
   */
  enterpriseAppId?: string;

  /**
   * The login URL specific to this Dynatrace Environment
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
  singleSignOnUrl?: string;

  /**
   * array of Aad(azure active directory) domains
   */
  aadDomains?: string[];

  /**
   * Provisioning state of the resource.
   */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/**
 * User info.
 */
model UserInfo {
  /**
   * First Name of the user
   */
  @typeChangedFrom(Versions.v2022_10_01_preview, MediumString)
  firstName?: string;

  /**
   * Last Name of the user
   */
  @typeChangedFrom(Versions.v2022_10_01_preview, MediumString)
  lastName?: string;

  /**
   * Email of the user used by Dynatrace for contacting them if needed
   */
  @pattern("^[A-Za-z0-9._%+-]+@(?:[A-Za-z0-9-]+\\.)+[A-Za-z]{2,}$")
  emailAddress?: string;

  /**
   * Phone number of the user used by Dynatrace for contacting them if needed
   */
  @maxLength(40)
  phoneNumber?: string;

  /**
   * Company name of the user
   */
  @added(Versions.v2026_01_07_preview)
  company?: string;

  /**
   * Country of the user
   */
  country?: string;

  /**
   * State of the user
   */
  @added(Versions.v2026_01_07_preview)
  state?: string;

  /**
   * Job title of the user
   */
  @added(Versions.v2026_01_07_preview)
  jobTitle?: string;
}

/**
 * Billing plan information.
 */
model PlanData {
  /**
   * different usage type like PAYG/COMMITTED. this could be enum
   */
  @typeChangedFrom(Versions.v2022_10_01_preview, MediumString)
  usageType?: string;

  /**
   * different billing cycles like MONTHLY/WEEKLY. this could be enum
   */
  @typeChangedFrom(Versions.v2022_10_01_preview, MediumString)
  billingCycle?: string;

  /**
   * plan id as published by Dynatrace
   */
  @typeChangedFrom(Versions.v2022_10_01_preview, MediumString)
  planDetails?: string;

  /**
   * date when plan was applied
   */
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  effectiveDate?: utcDateTime;

  /**
   * offer id as published by Dynatrace
   */
  @added(Versions.v2026_01_07_preview)
  offerId?: string;

  /**
   * publisher id as published by Dynatrace
   */
  @added(Versions.v2026_01_07_preview)
  publisherId?: string;
}

/**
 * The properties of the managed service identities assigned to this resource.
 */
model IdentityProperties {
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
  @madeRequired(Versions.v2022_10_01_preview)
  type: ManagedIdentityType;

  /**
   * The identities assigned to this resource by the user.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @added(Versions.v2022_10_01_preview)
  userAssignedIdentities?: Record<UserAssignedIdentity>;
}

/**
 * The updatable properties of the MonitorResource.
 */
model MonitorResourceUpdate {
  /**
   * Resource tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FixME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  tags?: Record<string>;

  /**
   * Status of the monitor.
   */
  @removed(Versions.v2022_10_01_preview)
  monitoringStatus?: MonitoringStatus;

  /**
   * Marketplace subscription status.
   */
  @removed(Versions.v2022_10_01_preview)
  marketplaceSubscriptionStatus?: MarketplaceSubscriptionStatus;

  /**
   * Properties of the Dynatrace environment.
   */
  @removed(Versions.v2022_10_01_preview)
  dynatraceEnvironmentProperties?: DynatraceEnvironmentProperties;

  /**
   * User info.
   */
  @removed(Versions.v2022_10_01_preview)
  userInfo?: UserInfo;

  /**
   * Billing plan information.
   */
  @removed(Versions.v2022_10_01_preview)
  planData?: PlanData;

  /**
   * The set of properties that can be updated in a PATCH request to a monitor resource.
   */
  @added(Versions.v2023_08_14_preview)
  properties?: MonitorUpdateProperties;

  /**
   * The managed service identities assigned to this resource.
   */
  @added(Versions.v2024_04_24_preview)
  identity?: Azure.ResourceManager.CommonTypes.ManagedServiceIdentity;
}

/**
 * The set of properties that can be updated in a PATCH request to a monitor resource.
 */
model MonitorUpdateProperties {
  /**
   * The new Billing plan information.
   */
  planData?: PlanData;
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
 * Request for getting connected resources count for a Marketplace Subscription Id
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model MarketplaceSubscriptionIdRequest {
  /**
   * Marketplace Subscription Id
   */
  marketplaceSubscriptionId: string;
}

/**
 * Response for getting Connected resources for a MP SaaS Resource
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model ConnectedResourcesCountResponse {
  /**
   * Count of the connected resources
   */
  connectedResourcesCount?: int64;
}

/**
 * Request for getting Marketplace SaaS resource details for a tenant Id
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model MarketplaceSaaSResourceDetailsRequest {
  /**
   * Tenant Id
   */
  tenantId: string;
}

/**
 * Marketplace SaaS resource details linked to the given tenant Id
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model MarketplaceSaaSResourceDetailsResponse {
  /**
   * Id of the Marketplace SaaS Resource
   */
  marketplaceSaaSResourceId?: string;

  /**
   * Id of the plan
   */
  planId?: string;

  /**
   * Id of the offer
   */
  @added(Versions.v2026_01_07_preview)
  offerId?: string;

  /**
   * Marketplace subscription status
   */
  marketplaceSubscriptionStatus?: MarketplaceSubscriptionStatus;

  /**
   * Name of the Marketplace SaaS Resource
   */
  @added(Versions.v2023_09_20_preview)
  marketplaceSaaSResourceName?: string;
}

/**
 * Response of a list VM Host Operation.
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model VMHostsListResponse is Azure.Core.Page<VMInfo>;

/**
 * Details of VM Resource having Dynatrace OneAgent installed
 */
model VMInfo {
  /**
   * Azure VM resource ID
   */
  resourceId?: string;

  /**
   * Version of the Dynatrace agent installed on the VM.
   */
  version?: string;

  /**
   * The monitoring mode of OneAgent
   */
  monitoringType?: MonitoringType;

  /**
   * Update settings of OneAgent.
   */
  autoUpdateSetting?: AutoUpdateSetting;

  /**
   * The current update status of OneAgent.
   */
  updateStatus?: UpdateStatus;

  /**
   * The availability state of OneAgent.
   */
  availabilityState?: AvailabilityState;

  /**
   * Tells whether log modules are enabled or not
   */
  logModule?: LogModule;

  /**
   * The name of the host group
   */
  hostGroup?: string;

  /**
   * The name of the host
   */
  hostName?: string;
}

/**
 * Request for getting metric status for given monitored resource Ids
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model MetricStatusRequest {
  /**
   * List of azure resource Id of monitored resources for which we get the metric status
   */
  monitoredResourceIds?: string[];
}

/**
 * Response of get metrics status operation
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model MetricsStatusResponse {
  /**
   * Azure resource IDs
   */
  azureResourceIds?: string[];
}

/**
 * Response of a list App Services Operation.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model AppServiceListResponse is Azure.Core.Page<AppServiceInfo>;

/**
 * Details of App Services having Dynatrace OneAgent installed
 */
model AppServiceInfo {
  /**
   * App service resource ID
   */
  resourceId?: string;

  /**
   * Version of the Dynatrace agent installed on the App Service.
   */
  version?: string;

  /**
   * The monitoring mode of OneAgent
   */
  monitoringType?: MonitoringType;

  /**
   * Update settings of OneAgent.
   */
  autoUpdateSetting?: AutoUpdateSetting;

  /**
   * The current update status of OneAgent.
   */
  updateStatus?: UpdateStatus;

  /**
   * The availability state of OneAgent.
   */
  availabilityState?: AvailabilityState;

  /**
   * Tells whether log modules are enabled or not
   */
  logModule?: LogModule;

  /**
   * The name of the host group
   */
  hostGroup?: string;

  /**
   * The name of the host
   */
  hostName?: string;
}

/**
 * The billing plan properties for the upgrade plan call.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model UpgradePlanRequest {
  /**
   * The new Billing plan information.
   */
  planData?: PlanData;
}

/**
 * Request for getting sso details for a user
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model SSODetailsRequest {
  /**
   * user principal id of the user
   */
  userPrincipal: string;
}

/**
 * SSO details from the Dynatrace partner
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model SSODetailsResponse {
  /**
   * Whether the SSO is enabled for this resource or not.
   */
  isSsoEnabled?: SSOStatus;

  /**
   * URL for Azure AD metadata
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
  metadataUrl?: string;

  /**
   * The login URL specific to this Dynatrace Environment
   */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
  singleSignOnUrl?: string;

  /**
   * array of Aad(azure active directory) domains
   */
  aadDomains?: string[];

  /**
   * Array of admin user emails.
   */
  adminUsers?: string[];
}

/**
 * Request for getting all the linkable environments for a user
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model LinkableEnvironmentRequest {
  /**
   * Tenant Id of the user in which they want to link the environment
   */
  tenantId: string;

  /**
   * user principal id of the user
   */
  userPrincipal: string;

  /**
   * Azure region in which we want to link the environment
   */
  region: string;
}

/**
 * Response for getting all the linkable environments
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model LinkableEnvironmentListResponse
  is Azure.Core.Page<LinkableEnvironmentResponse>;

/**
 * Response for getting all the linkable environments
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model LinkableEnvironmentResponse {
  /**
   * environment id for which user is an admin
   */
  environmentId?: string;

  /**
   * Name of the environment
   */
  environmentName?: string;

  /**
   * Billing plan information.
   */
  planData?: PlanData;
}

/**
 * SaaS guid for activate and Validate SaaS Resource
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the standard abbreviation for Software as a Service"
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@added(Dynatrace.Observability.Versions.v2026_01_07_preview)
model ActivateSaaSParameterRequest {
  /**
   * SaaS guid of marketplace SaaS subscription to be activated.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the standard abbreviation for Software as a Service"
  saaSGuid?: string;

  /**
   * Admin user details
   */
  adminUserDetails: AdminUserDetails;
}

/**
 * Dynatrace Account Admin user details
 */
@added(Dynatrace.Observability.Versions.v2026_01_07_preview)
model AdminUserDetails {
  /**
   * First name of the admin user
   */
  firstName: string;

  /**
   * Last name of the admin user
   */
  lastName: string;

  /**
   * Email of the user used by Dynatrace for contacting them if needed
   */
  @pattern("^[A-Za-z0-9._%+-]+@(?:[A-Za-z0-9-]+\\.)+[A-Za-z]{2,}$")
  emailAddress: string;

  /**
   * Phone number of the user used by Dynatrace for contacting them if needed
   */
  @maxLength(40)
  phoneNumber?: string;

  /**
   * Company name of the admin user
   */
  company: string;

  /**
   * Country of the admin user
   */
  country: string;

  /**
   * State of the admin user
   */
  state?: string;

  /**
   * Job title of the admin user
   */
  jobTitle?: string;
}

/**
 * Response of get latest linked SaaS resource operation
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the standard abbreviation for Software as a Service"
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@added(Dynatrace.Observability.Versions.v2026_01_07_preview)
model LatestLinkedSaaSResponse {
  /**
   * Flag indicating if the SaaS resource is hidden
   */
  isHiddenSaaS?: boolean;

  /**
   * SaaS resource id
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the standard abbreviation for Software as a Service"
  saaSResourceId?: string;
}

/**
 * SaaS details
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the standard abbreviation for Software as a Service"
@added(Dynatrace.Observability.Versions.v2026_01_07_preview)
model SaaSData {
  /**
   * SaaS resource id
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the standard abbreviation for Software as a Service"
  saaSResourceId?: string;
}

/**
 * Marketplace SaaS resource details.
 */
#suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the standard abbreviation for Software as a Service"
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "Using extends for proxy resource model"
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@added(Dynatrace.Observability.Versions.v2026_01_07_preview)
model SaaSResourceDetailsResponse
  extends Azure.ResourceManager.Foundations.ProxyResource {
  /**
   * Id of the Marketplace SaaS Resource
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is the standard abbreviation for Software as a Service"
  saaSGuid?: string;
}

/**
 * Updatable properties of TagRule.
 */
@removed(Versions.v2022_10_01_preview)
model TagRuleUpdate {
  /**
   * Set of rules for sending logs for the Monitor resource.
   */
  logRules?: LogRules;
}

/**
 * Dynatrace account API Key
 */
@removed(Versions.v2022_10_01_preview)
model AccountInfoSecure {
  /**
   * Account Id of the account this environment is linked to
   */
  @visibility(Lifecycle.Read)
  accountId?: string;

  /**
   * API Key of the user account
   */
  @visibility(Lifecycle.Read)
  @secret
  apiKey?: string;

  /**
   * Region in which the account is created
   */
  @visibility(Lifecycle.Read)
  regionId?: string;
}

/**
 * The request is unauthorized. Returned by API versions before 2024-04-24-preview.
 */
@removed(Versions.v2024_04_24_preview)
@error
model UnauthorizedNoBody {
  /**
   * The status code.
   */
  @statusCode
  _: 401;
}

/**
 * The requested resource was not found. Returned by API versions before 2024-04-24-preview.
 */
@removed(Versions.v2024_04_24_preview)
@error
model NotFoundNoBody {
  /**
   * The status code.
   */
  @statusCode
  _: 404;
}
