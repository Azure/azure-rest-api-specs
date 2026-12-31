import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.IoTOperations;

#suppress "@azure-tools/typespec-azure-core/casing-style"
@@clientName(Microsoft.IoTOperations, "IoTOperationsMgmtClient", "python");
@@clientName(Microsoft.IoTOperations, "IoTOperationsManagementClient", "java");

// CSharp Client configuration
@@clientName(
  BrokerAuthenticationResource,
  "IotOperationsBrokerAuthentication",
  "csharp"
);
@@clientName(
  BrokerAuthenticationProperties,
  "IotOperationsBrokerAuthenticationProperties",
  "csharp"
);
@@clientName(
  BrokerAuthorizationResource,
  "IotOperationsBrokerAuthorization",
  "csharp"
);
@@clientName(
  BrokerAuthorizationProperties,
  "IotOperationsBrokerAuthorizationProperties",
  "csharp"
);
@@clientName(BrokerListenerResource, "IotOperationsBrokerListener", "csharp");
@@clientName(
  BrokerListenerProperties,
  "IotOperationsBrokerListenerProperties",
  "csharp"
);
@@clientName(
  BrokerListenerProperties.serviceType,
  "ListenerServiceType",
  "csharp"
);
@@clientName(BrokerResource, "IotOperationsBroker", "csharp");
@@clientName(BrokerProperties, "IotOperationsBrokerProperties", "csharp");
@@clientName(
  DataflowEndpointResource,
  "IotOperationsDataflowEndpoint",
  "csharp"
);
@@clientName(
  DataflowEndpointProperties,
  "IotOperationsDataflowEndpointProperties",
  "csharp"
);
@@clientName(DataflowProfileResource, "IotOperationsDataflowProfile", "csharp");
@@clientName(
  DataflowProfileProperties,
  "IotOperationsDataflowProfileProperties",
  "csharp"
);
@@clientName(DataflowResource, "IotOperationsDataflow", "csharp");
@@clientName(DataflowProperties, "IotOperationsDataflowProperties", "csharp");
@@clientName(InstanceResource, "IotOperationsInstance", "csharp");
@@clientName(InstanceProperties, "IotOperationsInstanceProperties", "csharp");
@@clientName(InstanceFeature, "IotOperationsInstanceFeature", "csharp");
@@clientName(InstanceFeatureMode, "IotOperationsInstanceFeatureMode", "csharp");
@@clientName(InstanceSku, "IotOperationsInstanceSku", "csharp");
@@clientName(InstanceSkuName, "IotOperationsInstanceSkuName", "csharp");
@@clientName(EdgeRegistryResource, "IotOperationsEdgeRegistry", "csharp");
@@clientName(
  EdgeRegistryProperties,
  "IotOperationsEdgeRegistryProperties",
  "csharp"
);
@@clientName(AdvancedSettings, "BrokerAdvancedSettings", "csharp");
@@clientName(AuthorizationConfig, "BrokerAuthorizationConfig", "csharp");
@@clientName(AuthorizationRule, "BrokerAuthorizationRule", "csharp");
@@clientName(BackendChain, "BrokerBackendChain", "csharp");
@@clientName(BatchingConfiguration, "IotOperationsBatchingConfig", "csharp");
@@clientName(Cardinality, "BrokerCardinality", "csharp");
@@clientName(CertManagerCertOptions, "CertManagerCertConfig", "csharp");
@@clientName(ClientConfig, "BrokerClientConfig", "csharp");
@@clientName(DataflowOperation, "DataflowOperationProperties", "csharp");
@@clientName(EndpointType, "DataflowEndpointType", "csharp");
@@clientName(ExtendedLocation, "IotOperationsExtendedLocation", "csharp");
@@clientName(
  ExtendedLocationType,
  "IotOperationsExtendedLocationType",
  "csharp"
);
@@clientName(FilterType, "DataflowFilterType", "csharp");
@@clientName(Frontend, "BrokerFrontend", "csharp");
@@clientName(ListenerPort, "BrokerListenerPort", "csharp");
@@clientName(Metrics, "IotOperationsMetrics", "csharp");
@@clientName(MetricProperties, "IotOperationsMetricsProperties", "csharp");
@@clientName(OperationalMode, "IotOperationsOperationalMode", "csharp");
@@clientName(OperationType, "DataflowOperationType", "csharp");
@@clientName(OperatorValues, "BrokerOperatorValue", "csharp");
@@clientName(PrincipalDefinition, "PrincipalConfig", "csharp");
@@clientName(ProfileDiagnostics, "DataflowProfileDiagnostics", "csharp");
@@clientName(ProvisioningState, "IotOperationsProvisioningState", "csharp");
@@clientName(SelfCheck, "BrokerDiagnosticSelfCheck", "csharp");
@@clientName(SelfTracing, "DiagnosticSelfTracing", "csharp");
@@clientName(ServiceType, "BrokerListenerServiceType", "csharp");
@@clientName(ServiceType.ClusterIp, "ClusterIP", "csharp");
@@clientName(
  SourceSerializationFormat,
  "DataflowSourceSerializationFormat",
  "csharp"
);
@@clientName(
  BrokerAuthenticatorValidationMethods,
  "BrokerAuthenticatorValidationMethod",
  "csharp"
);
@@clientName(TlsCertMethod, "ListenerPortTlsCertMethod", "csharp");
@@clientName(X509ManualCertificate, "BrokerX509ManualCertificate", "csharp");
@@clientName(TlsProperties, "IotOperationsTlsProperties", "csharp");
@@clientName(Traces, "BrokerDiagnosticTraces", "csharp");
@@clientName(AkriConnectorResource, "IotOperationsAkriConnector", "csharp");
@@clientName(
  AkriConnectorProperties,
  "IotOperationsAkriConnectorProperties",
  "csharp"
);
@@clientName(
  AkriConnectorTemplateResource,
  "IotOperationsAkriConnectorTemplate",
  "csharp"
);
@@clientName(
  AkriConnectorTemplateProperties,
  "IotOperationsAkriConnectorTemplateProperties",
  "csharp"
);
@@clientName(DataflowGraphResource, "IotOperationsDataflowGraph", "csharp");
@@clientName(
  DataflowGraphProperties,
  "IotOperationsDataflowGraphProperties",
  "csharp"
);
@@clientName(
  RegistryEndpointResource,
  "IotOperationsRegistryEndpoint",
  "csharp"
);
@@clientName(
  RegistryEndpointProperties,
  "IotOperationsRegistryEndpointProperties",
  "csharp"
);
@@clientName(
  BrokerResourceDefinitionMethods,
  "BrokerResourceDefinitionMethod",
  "csharp"
);
@@clientName(DataflowEndpointKafkaAcks, "DataflowEndpointKafkaAck", "csharp");
@@clientName(SanForCert.ip, "IP", "csharp");
@@clientName(
  StateStoreResourceDefinitionMethods,
  "StateStoreResourceDefinitionMethod",
  "csharp"
);
@@clientName(StateStoreResourceKeyTypes, "StateStoreResourceKeyType", "csharp");
@@clientName(AkriServiceResource, "AkriService", "csharp");
@@clientName(AkriServiceProperties, "AkriServiceProperties", "csharp");
@@clientName(
  ResourceHealthStatus,
  "IotOperationsResourceHealthStatus",
  "csharp"
);

// Surface the RFC3339 timestamp properties as DateTimeOffset in the C# SDK
// without changing the wire contract (service still emits/accepts strings).
@@alternateType(ResourceHealthStatus.lastTransitionTime, utcDateTime, "csharp");
@@alternateType(ResourceHealthStatus.lastUpdateTime, utcDateTime, "csharp");

@@clientName(Versions.`2024-11-01`, exact("V2024-11-01"), "javascript");
@@clientName(Versions.`2025-04-01`, "V20250401", "javascript");
@@clientName(Versions.`2025-10-01`, "V20251001", "javascript");
@@clientName(Versions.`2026-03-01`, "V20260301", "javascript");

@@clientName(
  AkriConnectorTemplateHelmDeleteConfiguration.wait,
  "waitForResources",
  "java"
);
@@clientName(
  AkriConnectorTemplateHelmInstallConfiguration.wait,
  "waitForResources",
  "java"
);
@@clientName(
  AkriConnectorTemplateHelmUpgradeConfiguration.wait,
  "waitForResources",
  "java"
);

@@clientName(McpGateway, "MCPGatewayClient", "go");
@@clientName(McpServerConnection, "MCPServerConnectionClient", "go");
@@clientName(McpAuthorizationPolicy, "MCPAuthorizationPolicyClient", "go");

@@clientName(
  McpAuthorizationPolicyResource,
  "MCPAuthorizationPolicyResource",
  "go"
);
@@clientName(
  McpAuthorizationPolicyProperties,
  "MCPAuthorizationPolicyProperties",
  "go"
);
@@clientName(McpAuthorizationPolicyRule, "MCPAuthorizationPolicyRule", "go");
@@clientName(McpAuthorizationAction, "MCPAuthorizationAction", "go");
@@clientName(McpAuthorizationPrincipal, "MCPAuthorizationPrincipal", "go");
@@clientName(
  McpAuthorizationPrincipalType,
  "MCPAuthorizationPrincipalType",
  "go"
);
@@clientName(
  McpAuthorizationIdentitiesPrincipal,
  "MCPAuthorizationIdentitiesPrincipal",
  "go"
);
@@clientName(
  McpAuthorizationRolePrincipal,
  "MCPAuthorizationRolePrincipal",
  "go"
);

@@clientName(McpGatewayResource, "MCPGatewayResource", "go");
@@clientName(McpGatewayProperties, "MCPGatewayProperties", "go");
@@clientName(McpGatewayEndpoint, "MCPGatewayEndpoint", "go");
@@clientName(McpGatewayAuthentication, "MCPGatewayAuthentication", "go");
@@clientName(McpGatewayStatus, "MCPGatewayStatus", "go");

@@clientName(McpServerConnectionResource, "MCPServerConnectionResource", "go");
@@clientName(
  McpServerConnectionProperties,
  "MCPServerConnectionProperties",
  "go"
);
@@clientName(McpServerConnectionService, "MCPServerConnectionService", "go");
@@clientName(
  McpServerConnectionAuthentication,
  "MCPServerConnectionAuthentication",
  "go"
);
@@clientName(
  McpServerConnectionServiceAccountTokenSettings,
  "MCPServerConnectionServiceAccountTokenSettings",
  "go"
);
@@clientName(
  McpServerConnectionAuthorization,
  "MCPServerConnectionAuthorization",
  "go"
);
@@clientName(
  McpServerConnectionAuthorizationMode,
  "MCPServerConnectionAuthorizationMode",
  "go"
);
@@clientName(
  McpServerConnectionPolicyBasedAuthorization,
  "MCPServerConnectionPolicyBasedAuthorization",
  "go"
);
@@clientName(
  McpServerConnectionDisabledAuthorization,
  "MCPServerConnectionDisabledAuthorization",
  "go"
);
@@clientName(
  McpAuthorizationPolicyReference,
  "MCPAuthorizationPolicyReference",
  "go"
);
@@clientName(McpServerConnectionStatus, "MCPServerConnectionStatus", "go");
@@clientName(
  McpServerConnectionProperties.mcpProtocolVersion,
  "MCPProtocolVersion",
  "go"
);
@@clientName(AioApplicationExposedServiceProtocol.Grpc, "GRPC", "go");
