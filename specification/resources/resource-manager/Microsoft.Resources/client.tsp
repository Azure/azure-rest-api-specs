import "@azure-tools/typespec-client-generator-core";
import "./deploymentScripts/main.tsp";
import "./databoundaries/main.tsp";

using Azure.ClientGenerator.Core;
using Azure.ClientGenerator.Core.Legacy;

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the published ResourceData base type while retaining location and tags as deployment script properties."
@@hierarchyBuilding(
  DeploymentScriptsClient.DeploymentScript,
  Azure.ResourceManager.Foundations.Resource,
  "csharp"
);

// Merged services must agree on their shared ARM common-types dependency.
@@Azure.ResourceManager.armCommonTypesVersion(
  DeploymentScriptsClient.Versions.v2019_10_01_preview,
  Azure.ResourceManager.CommonTypes.Versions.v5
);
@@Azure.ResourceManager.armCommonTypesVersion(
  DeploymentScriptsClient.Versions.v2020_10_01,
  Azure.ResourceManager.CommonTypes.Versions.v5
);
@@Azure.ResourceManager.armCommonTypesVersion(
  DeploymentScriptsClient.Versions.v2023_08_01,
  Azure.ResourceManager.CommonTypes.Versions.v5
);

@client({
  name: "ResourceManagementClient",
  service: [DeploymentScriptsClient, DataBoundariesClient],
  autoMergeService: true,
})
namespace ResourcesSdk {

}

@@clientName(
  DeploymentScriptsClient.DeploymentScript,
  "ArmDeploymentScript",
  "csharp"
);
@@clientName(
  DeploymentScriptsClient.DeploymentScriptUpdateParameter,
  "ArmDeploymentScriptPatch",
  "csharp"
);
@@clientName(
  DeploymentScriptsClient.DeploymentScriptPropertiesBase,
  "ArmDeploymentScriptPropertiesBase",
  "csharp"
);
@@clientName(
  DeploymentScriptsClient.DeploymentScriptListResult,
  "ArmDeploymentScriptListResult",
  "csharp"
);
@@clientName(
  DeploymentScriptsClient.ManagedServiceIdentity,
  "ArmDeploymentScriptManagedIdentity",
  "csharp"
);
@@clientName(
  DeploymentScriptsClient.ManagedServiceIdentityType,
  "ArmDeploymentScriptManagedIdentityType",
  "csharp"
);
@@clientName(
  DeploymentScriptsClient.ManagedServiceIdentity.type,
  "IdentityType",
  "csharp"
);
@@clientName(
  DeploymentScriptsClient.EnvironmentVariable,
  "ScriptEnvironmentVariable",
  "csharp"
);
@@clientName(
  DeploymentScriptsClient.StorageAccountConfiguration,
  "ScriptStorageConfiguration",
  "csharp"
);
@@clientName(
  DeploymentScriptsClient.cleanupOptions,
  "ScriptCleanupOptions",
  "csharp"
);
@@clientName(
  DeploymentScriptsClient.ScriptStatus.expirationTime,
  "ExpireOn",
  "csharp"
);
@@alternateType(
  DeploymentScriptsClient.ManagedServiceIdentity.tenantId,
  Azure.Core.uuid,
  "csharp"
);
@@alternateType(
  DeploymentScriptsClient.ScriptConfigurationBase.primaryScriptUri,
  url,
  "csharp"
);
@@alternateType(
  DeploymentScriptsClient.ScriptConfigurationBase.supportingScriptUris,
  url[],
  "csharp"
);
@@alternateType(
  DeploymentScriptsClient.DeploymentScriptPropertiesBase.outputs,
  unknown,
  "csharp"
);
@@access(DeploymentScriptsClient.ScriptType, Access.internal, "csharp");
@@clientName(
  Azure.ResourceManager.CommonTypes.ErrorAdditionalInfo.type,
  "ErrorAdditionalInfoType",
  "csharp"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Use the log resource type for API version overrides, matching the existing pageable logs API."
@@markAsPageable(DeploymentScriptsClient.DeploymentScripts.getLogs, "csharp");

@@clientName(
  DataBoundariesClient.DataBoundaryDefinition,
  "DataBoundary",
  "csharp"
);
@@clientName(DataBoundariesClient.DataBoundary, "DataBoundaryRegion", "csharp");
@@clientName(DataBoundariesClient.DefaultName, "DataBoundaryName", "csharp");
@@clientName(
  DataBoundariesClient.ProvisioningState,
  "DataBoundaryProvisioningState",
  "csharp"
);
@@clientName(
  DataBoundariesClient.DataBoundaryDefinition.name,
  "name",
  "csharp"
);

#suppress "@azure-tools/typespec-client-generator-core/client-option" "Preserve the published TenantDataBoundary resource for the tenant-scoped path."
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "Preserve the published TenantDataBoundary resource for the tenant-scoped path."
@@clientOption(
  DataBoundariesClient.DataBoundaryDefinitions.getTenant,
  "resource-name",
  "TenantDataBoundary",
  "csharp"
);

@@scope(DataBoundariesClient.Operations.list, "!csharp");
