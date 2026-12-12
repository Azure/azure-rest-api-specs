import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Azure.ClientGenerator.Core.Legacy;
using Microsoft.App;

// Rename models whose names end with reserved suffixes that the .NET analyzer
// (AZC0030) disallows ('Collection', 'Parameter'). These renames only affect
// the generated C# type names.
@@clientName(AgentConnectorCollection, "AgentConnectorList", "csharp");
@@clientName(
  AgentConnectorWithSecretsCollection,
  "AgentConnectorWithSecretsList",
  "csharp"
);

// Boolean properties must use a verb prefix (BOOL001).
@@clientName(SupportedAgentModelProperties.default, "IsDefault", "csharp");
@@clientName(AgentIdentity.enabled, "IsEnabled", "csharp");

// Add RP/domain context to otherwise-generic type names to avoid future
// breaking renames before GA (RESNAME001 / contextual naming).
@@clientName(Agent, "SreAgent", "csharp");
@@clientName(DefaultModel, "SreAgentDefaultModel", "csharp");

// ClientId is documented as a GUID; surface it as System.Guid in C# only,
// without changing the wire/spec type (Type mapping).
@@alternateType(AgentIdentity.clientId, Azure.Core.uuid, "csharp");
@@alternateType(
  ApplicationInsightsConfiguration.appId,
  Azure.Core.uuid,
  "csharp"
);

// Surface URL string properties as System.Uri in C# only, without changing the
// wire/spec type.
@@alternateType(IncidentManagementConfiguration.connectionUrl, url, "csharp");
@@alternateType(AgentProperties.agentEndpoint, url, "csharp");

// Expand abbreviations in C# model and enum names.
@@clientName(
  IncidentManagementConfiguration.oboUser,
  "OnBehalfOfUser",
  "csharp"
);
@@clientName(SandboxPackageSpec, "SandboxPackageSpecification", "csharp");
@@clientName(SandboxPackageManager.Nuget, "NuGet", "csharp");

// Give subscription-level and action operations descriptive C# names.
@@clientName(
  SupportedAgentModels.listByLocation,
  "GetSreAgentSupportedModels",
  "csharp"
);
@@clientName(
  AgentsConnectors.listWithSecretsByAgent,
  "GetAgentConnectorsWithSecrets",
  "csharp"
);

// Mark listConnectorsWithSecrets as pageable in C# because it returns
// Azure.Core.Page with nextLink.
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Expose paginated listConnectorsWithSecrets action as Pageable in C#"
@@markAsPageable(AgentsConnectors.listWithSecretsByAgent, "csharp");

// Add RP/domain context to otherwise-generic type names to avoid ambiguity in
// IntelliSense and future breaking renames (contextual naming).
@@clientName(ActionConfiguration, "AgentActionConfiguration", "csharp");
@@clientName(
  ConnectorProvisioningState,
  "AgentConnectorProvisioningState",
  "csharp"
);
@@clientName(
  IncidentManagementConfiguration,
  "AgentIncidentManagementConfiguration",
  "csharp"
);
@@clientName(
  KnowledgeGraphConfiguration,
  "AgentKnowledgeGraphConfiguration",
  "csharp"
);
@@clientName(UpgradeChannel, "AgentUpgradeChannel", "csharp");

// Set Python management client name to match azure-mgmt-appservicesreagent and
// satisfy Python [CLIENT-NAME] validation.
@@clientName(Microsoft.App, "AppServiceSreAgentMgmtClient", "python");
