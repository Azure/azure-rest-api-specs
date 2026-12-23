import "@azure-tools/typespec-client-generator-core";
import "./main.tsp";

using Azure.ClientGenerator.Core;
using Azure.ClientGenerator.Core.Legacy;
using Azure.Core;
using Microsoft.SignalRService;
using Http;

@@clientName(
  Microsoft.SignalRService,
  "WebPubSubManagementClient",
  "javascript,python"
);

@@clientDoc(
  Microsoft.SignalRService.EventHandler.urlTemplate,
  """
    Gets or sets the URL template for the event handler. The actual URL is calculated when the corresponding event is triggered. 
    The template supports predefined parameters syntax: `{event}`, `{hub}`, and KeyVault reference syntax `{&#64;Microsoft.KeyVault(SecretUri=_your_secret_identifier_)}` 
    For example, if the template is `http://example.com/api/{event}`, when `connect` event is triggered, a POST request will be sent to the URL `http://example.com/chat/api/connect`.
    Note: Parameters are not allowed in the hostname of the URL, and curly brackets `{}` are reserved for parameter syntax only. If your URL path contains literal curly brackets, please URL-encode them to ensure proper handling.
    """,
  DocumentationMode.replace,
  "java"
);

@@clientName(WebPubSubProperties.externalIP, "externalIp", "java");
@@clientName(WebPubSubProperties.hostName, "hostname", "java");
@@clientName(WebPubSubProperties.hostNamePrefix, "hostnamePrefix", "java");
@@clientName(ACLAction, "AclAction", "java");
@@clientName(NetworkACL, "NetworkAcl", "java");
@@clientName(IPRule, "IpRule", "java");
@@clientName(PrivateEndpointACL, "PrivateEndpointAcl", "java");
@@clientName(Microsoft.SignalRService.WebPubSubResource, "ResourceInfo", "go");
@@clientName(
  Microsoft.SignalRService.WebPubSubResourceList,
  "ResourceInfoList",
  "go"
);
@@clientName(EventHandler, "WebPubSubEventHandler", "csharp");
@@clientName(WebPubSubRequestType.RESTAPI, "RestApi", "csharp");
@@clientName(ProvisioningState, "WebPubSubProvisioningState", "csharp");
@@clientName(
  NameAvailabilityParameters,
  "WebPubSubNameAvailabilityContent",
  "csharp"
);
@@clientName(NameAvailabilityParameters.type, "ResourceType", "csharp");
@@clientName(
  RegenerateKeyParameters,
  "WebPubSubRegenerateKeyContent",
  "csharp"
);

@@scope(Operations.list, "!csharp");

@@clientName(ACLAction, "AclAction", "csharp");
@@clientName(PrivateEndpointACL, "PrivateEndpointAcl", "csharp");
@@clientName(NetworkACL, "PublicNetworkAcls", "csharp");
@@usage(
  ShareablePrivateLinkResourceProperties,
  Usage.input | Usage.output,
  "csharp"
);
@@clientName(
  ShareablePrivateLinkResourceProperties,
  "ShareablePrivateLinkProperties",
  "csharp"
);
@@usage(ShareablePrivateLinkResourceType, Usage.input | Usage.output, "csharp");
@@clientName(
  ShareablePrivateLinkResourceType,
  "ShareablePrivateLinkType",
  "csharp"
);
@@clientName(KeyType, "WebPubSubKeyType", "csharp");
@@clientName(NameAvailability, "WebPubSubNameAvailability", "csharp");
@@clientName(WebPubSubNetworkACLs, "WebPubSubNetworkAcls", "csharp");
@@clientName(PrivateLinkResource, "WebPubSubPrivateLink", "csharp");
@@clientName(
  PrivateLinkResourceProperties.shareablePrivateLinkResourceTypes,
  "ShareablePrivateLinkTypes",
  "csharp"
);
@@clientName(
  PrivateLinkServiceConnectionStatus,
  "WebPubSubPrivateLinkServiceConnectionStatus",
  "csharp"
);
@@clientName(
  SharedPrivateLinkResourceStatus,
  "WebPubSubSharedPrivateLinkStatus",
  "csharp"
);

@@clientName(WebPubSubResource, "WebPubSub", "csharp");
#suppress "@azure-tools/typespec-client-generator-core/client-option" "RBAC roles for provisioning"
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "RBAC roles for provisioning"
@@clientOption(
  WebPubSubResource,
  "resource-rbac-roles",
  #{
    WebPubSubServiceReader: "bfb1c7d2-fb1a-466b-b2ba-aee63b92deaf",
    WebPubSubServiceOwner: "12cf5a90-567b-43ae-8102-96cf46c7d9b4",
    WebPubSubContributor: "8cf5e20a-e4b2-4e9d-b3a1-5ceb692c2761",
  },
  "csharp"
);
@@clientName(WebPubSubProperties.disableAadAuth, "IsAadAuthDisabled", "csharp");
@@clientName(
  WebPubSubTlsSettings.clientCertEnabled,
  "IsClientCertEnabled",
  "csharp"
);
@@clientName(
  WebPubSubProperties.disableLocalAuth,
  "IsLocalAuthDisabled",
  "csharp"
);
@@clientName(WebPubSubProperties.networkACLs, "NetworkAcls", "csharp");
@@clientName(
  PrivateEndpointConnectionProperties.privateLinkServiceConnectionState,
  "ConnectionState",
  "csharp"
);
@@clientName(CustomCertificate, "WebPubSubCustomCertificate", "csharp");
@@alternateType(CustomCertificateProperties.keyVaultBaseUri, url, "csharp");
@@clientName(CustomDomain, "WebPubSubCustomDomain", "csharp");
@@alternateType(ResourceReference.id, armResourceIdentifier, "csharp");
@@alternateType(PrivateEndpoint.id, armResourceIdentifier, "csharp");
@@clientName(
  PrivateEndpointConnection,
  "WebPubSubPrivateEndpointConnection",
  "csharp"
);
@@clientName(
  PrivateLinkServiceConnectionState,
  "WebPubSubPrivateLinkServiceConnectionState",
  "csharp"
);
@@clientName(
  PrivateLinkServiceConnectionStatus,
  "WebPubSubPrivateLinkServiceConnectionStatus",
  "csharp"
);
@@alternateType(
  SharedPrivateLinkResourceProperties.privateLinkResourceId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(Replica, "WebPubSubReplica", "csharp");
@@clientName(
  ReplicaProperties.regionEndpointEnabled,
  "IsRegionEndpointEnabled",
  "csharp"
);
@@clientName(
  WebPubSubProperties.regionEndpointEnabled,
  "IsRegionEndpointEnabled",
  "csharp"
);
@@alternateType(
  WebPubSubResource.identity,
  Azure.ResourceManager.CommonTypes.ManagedServiceIdentity,
  "csharp"
);
@@alternateType(
  Azure.ResourceManager.LocationParameter.location,
  azureLocation,
  "csharp"
);
@@clientName(
  WebPubSubOperationGroup.checkNameAvailability,
  "CheckWebPubSubNameAvailability",
  "csharp"
);
@@clientName(SharedPrivateLinkResource, "WebPubSubSharedPrivateLink", "csharp");
@@clientName(
  SharedPrivateLinkResourceStatus,
  "WebPubSubSharedPrivateLinkStatus",
  "csharp"
);
@@clientName(UsagesOperationGroup.list, "GetUsages", "csharp");
@@clientName(Sku, "WebPubSubSku", "csharp");
@@alternateType(Sku.resourceType, armResourceType, "csharp");
@@clientName(ResourceSku, "BillingInfoSku", "csharp");
@@clientName(SkuCapacity, "WebPubSubSkuCapacity", "csharp");
@@clientName(ScaleType, "WebPubSubScaleType", "csharp");
@@clientName(
  ApplicationFirewallSettings,
  "WebPubSubApplicationFirewallSettings",
  "csharp"
);
@@clientName(
  ClientConnectionCountRule,
  "WebPubSubClientConnectionCountRule",
  "csharp"
);
@@clientName(
  ClientTrafficControlRule,
  "WebPubSubClientTrafficControlRule",
  "csharp"
);
@@clientName(EventHubEndpoint, "WebPubSubEventHubEndpoint", "csharp");
@@clientName(EventListener, "WebPubSubEventListener", "csharp");
@@clientName(EventListenerEndpoint, "WebPubSubEventListenerEndpoint", "csharp");
@@clientName(EventListenerFilter, "WebPubSubEventListenerFilter", "csharp");
@@clientName(EventNameFilter, "WebPubSubEventNameFilter", "csharp");
@@clientName(
  GroupPresenceEventFilters,
  "WebPubSubGroupPresenceEventFilters",
  "csharp"
);
@@clientName(
  GroupPresenceEventName,
  "WebPubSubGroupPresenceEventName",
  "csharp"
);
@@clientName(IPRule, "WebPubSubIPRule", "csharp");
@@clientName(ServiceKind, "WebPubSubServiceKind", "csharp");
@@clientName(
  ThrottleByJwtCustomClaimRule,
  "WebPubSubThrottleByJwtCustomClaimRule",
  "csharp"
);
@@clientName(
  ThrottleByJwtSignatureRule,
  "WebPubSubThrottleByJwtSignatureRule",
  "csharp"
);
@@clientName(ThrottleByUserIdRule, "WebPubSubThrottleByUserIdRule", "csharp");
@@clientName(
  TrafficThrottleByJwtCustomClaimRule,
  "WebPubSubTrafficThrottleByJwtCustomClaimRule",
  "csharp"
);
@@clientName(
  TrafficThrottleByJwtSignatureRule,
  "WebPubSubTrafficThrottleByJwtSignatureRule",
  "csharp"
);
@@clientName(
  TrafficThrottleByUserIdRule,
  "WebPubSubTrafficThrottleByUserIdRule",
  "csharp"
);
@@clientName(UpstreamAuthSettings.type, "AuthType", "csharp");
@@alternateType(SignalRServiceUsage.id, armResourceIdentifier, "csharp");
@@clientName(LiveTraceCategory.enabled, "IsEnabled", "csharp");
@@clientName(LiveTraceConfiguration.enabled, "IsEnabled", "csharp");
@@clientName(
  WebPubSubResources.list,
  "GetWebPubSubPrivateLinkResources",
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Change the base type back to TrackedResource for backward compatibility"
@@markAsPageable(Replicas.listReplicaSkus, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Change the base type back to TrackedResource for backward compatibility"
@@markAsPageable(WebPubSubResources.listSkus, "csharp");

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-core/casing-style" "customization"
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op WebPubSubHubsGetCustomized(
  ...Azure.ResourceManager.ProviderNamespace<WebPubSubHub>,
  ...Azure.ResourceManager.CommonTypes.ApiVersionParameter,
  ...Azure.ResourceManager.CommonTypes.SubscriptionIdParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  hubName: string,

  ...Azure.ResourceManager.CommonTypes.ResourceGroupNameParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  resourceName: string,
): WebPubSubHub;

@@override(
  WebPubSubHubs.get,
  WebPubSubHubsGetCustomized,
  "go,python,javascript"
);

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-core/casing-style" "customization"
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op WebPubSubHubsCreateOrUpdateCustomized(
  ...Azure.ResourceManager.ProviderNamespace<WebPubSubHub>,
  ...Azure.ResourceManager.CommonTypes.ApiVersionParameter,
  ...Azure.ResourceManager.CommonTypes.SubscriptionIdParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  hubName: string,

  ...Azure.ResourceManager.CommonTypes.ResourceGroupNameParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  resourceName: string,

  @body
  parameters: WebPubSubHub,
): void;

@@override(
  WebPubSubHubs.createOrUpdate,
  WebPubSubHubsCreateOrUpdateCustomized,
  "go,python,javascript"
);

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-core/casing-style" "customization"
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op WebPubSubHubsDeleteCustomized(
  ...Azure.ResourceManager.ProviderNamespace<WebPubSubHub>,
  ...Azure.ResourceManager.CommonTypes.ApiVersionParameter,
  ...Azure.ResourceManager.CommonTypes.SubscriptionIdParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  hubName: string,

  ...Azure.ResourceManager.CommonTypes.ResourceGroupNameParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  resourceName: string,
): void;

@@override(
  WebPubSubHubs.delete,
  WebPubSubHubsDeleteCustomized,
  "go,python,javascript"
);

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-core/casing-style" "customization"
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op PrivateEndpointConnectionsGetCustomized(
  ...Azure.ResourceManager.ProviderNamespace<PrivateEndpointConnection>,
  ...Azure.ResourceManager.CommonTypes.ApiVersionParameter,
  ...Azure.ResourceManager.CommonTypes.SubscriptionIdParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  privateEndpointConnectionName: string,

  ...Azure.ResourceManager.CommonTypes.ResourceGroupNameParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  resourceName: string,
): PrivateEndpointConnection;

@@override(
  PrivateEndpointConnections.get,
  PrivateEndpointConnectionsGetCustomized,
  "go,python,javascript"
);

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-core/casing-style" "customization"
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op PrivateEndpointConnectionsUpdateCustomized(
  ...Azure.ResourceManager.ProviderNamespace<PrivateEndpointConnection>,
  ...Azure.ResourceManager.CommonTypes.ApiVersionParameter,
  ...Azure.ResourceManager.CommonTypes.SubscriptionIdParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  privateEndpointConnectionName: string,

  ...Azure.ResourceManager.CommonTypes.ResourceGroupNameParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  resourceName: string,

  @body
  parameters: PrivateEndpointConnection,
): PrivateEndpointConnection;

@@override(
  PrivateEndpointConnections.update,
  PrivateEndpointConnectionsUpdateCustomized,
  "go,python,javascript"
);

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-core/casing-style" "customization"
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op PrivateEndpointConnectionsDeleteCustomized(
  ...Azure.ResourceManager.ProviderNamespace<PrivateEndpointConnection>,
  ...Azure.ResourceManager.CommonTypes.ApiVersionParameter,
  ...Azure.ResourceManager.CommonTypes.SubscriptionIdParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  privateEndpointConnectionName: string,

  ...Azure.ResourceManager.CommonTypes.ResourceGroupNameParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  resourceName: string,
): void;

@@override(
  PrivateEndpointConnections.delete,
  PrivateEndpointConnectionsDeleteCustomized,
  "go,python,javascript"
);

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-core/casing-style" "customization"
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op WebPubSubSharedPrivateLinkResourcesGetCustomized(
  ...Azure.ResourceManager.Legacy.Provider,
  ...Azure.ResourceManager.CommonTypes.ApiVersionParameter,
  ...Azure.ResourceManager.CommonTypes.SubscriptionIdParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  sharedPrivateLinkResourceName: string,

  ...Azure.ResourceManager.CommonTypes.ResourceGroupNameParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  resourceName: string,
): SharedPrivateLinkResource;

@@override(
  WebPubSubSharedPrivateLinkResources.get,
  WebPubSubSharedPrivateLinkResourcesGetCustomized,
  "go,python,javascript"
);

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-core/casing-style" "customization"
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op WebPubSubSharedPrivateLinkResourcesCreateOrUpdateCustomized(
  ...Azure.ResourceManager.Legacy.Provider,
  ...Azure.ResourceManager.CommonTypes.ApiVersionParameter,
  ...Azure.ResourceManager.CommonTypes.SubscriptionIdParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  sharedPrivateLinkResourceName: string,

  ...Azure.ResourceManager.CommonTypes.ResourceGroupNameParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  resourceName: string,

  @body
  parameters: SharedPrivateLinkResource,
): void;

@@override(
  WebPubSubSharedPrivateLinkResources.createOrUpdate,
  WebPubSubSharedPrivateLinkResourcesCreateOrUpdateCustomized,
  "go,python,javascript"
);

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-core/casing-style" "customization"
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op WebPubSubSharedPrivateLinkResourcesDeleteCustomized(
  ...Azure.ResourceManager.Legacy.Provider,
  ...Azure.ResourceManager.CommonTypes.ApiVersionParameter,
  ...Azure.ResourceManager.CommonTypes.SubscriptionIdParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  sharedPrivateLinkResourceName: string,

  ...Azure.ResourceManager.CommonTypes.ResourceGroupNameParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  resourceName: string,
): void;

@@override(
  WebPubSubSharedPrivateLinkResources.delete,
  WebPubSubSharedPrivateLinkResourcesDeleteCustomized,
  "go,python,javascript"
);
@@clientName(
  Microsoft.SignalRService.ClientConnectionCountRuleDiscriminator,
  "WebPubSubClientConnectionCountRuleKind",
  "csharp"
);
@@clientName(
  Microsoft.SignalRService.ClientTrafficControlRuleDiscriminator,
  "WebPubSubClientTrafficControlRuleKind",
  "csharp"
);
@@clientName(
  Microsoft.SignalRService.EventListenerEndpointDiscriminator,
  "WebPubSubEventListenerEndpointKind",
  "csharp"
);
@@clientName(
  Microsoft.SignalRService.EventListenerFilterDiscriminator,
  "WebPubSubEventListenerFilterKind",
  "csharp"
);
