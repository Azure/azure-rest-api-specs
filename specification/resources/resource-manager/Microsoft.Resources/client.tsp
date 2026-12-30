import "@azure-tools/typespec-client-generator-core";
import "./deploymentScripts/main.tsp";
import "./resources/main.tsp";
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
@@Azure.ResourceManager.armCommonTypesVersion(
  Microsoft.Resources.Versions.v2025_04_01,
  Azure.ResourceManager.CommonTypes.Versions.v5
);

@client({
  name: "ResourceManagementClient",
  service: [DeploymentScriptsClient, Microsoft.Resources, DataBoundariesClient],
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

#suppress "@azure-tools/typespec-azure-core/no-private-usage" "Preserve distinct tenant and scope resource clients sharing the same data model."
@@Azure.ResourceManager.Private.extensionResourceOperation(
  DataBoundariesClient.DataBoundaryDefinitions.getTenant,
  Azure.ResourceManager.Extension.Tenant,
  DataBoundariesClient.DataBoundaryDefinition,
  "read",
  "TenantDataBoundary"
);
#suppress "@azure-tools/typespec-azure-core/no-private-usage" "Preserve distinct tenant and scope resource clients sharing the same data model."
@@Azure.ResourceManager.Private.extensionResourceOperation(
  DataBoundariesClient.DataBoundaryDefinitions.put,
  Azure.ResourceManager.Extension.Tenant,
  DataBoundariesClient.DataBoundaryDefinition,
  "createOrUpdate",
  "TenantDataBoundary"
);

// These APIs are already implemented by Azure.ResourceManager.
@@scope(Microsoft.Resources.Operations.list, "!csharp");
@@scope(
  Microsoft.Resources.ProvidersOperationGroup.listAtTenantScope,
  "!csharp"
);
@@scope(Microsoft.Resources.ProvidersOperationGroup.unregister, "!csharp");
@@scope(
  Microsoft.Resources.ProvidersOperationGroup.registerAtManagementGroupScope,
  "!csharp"
);
@@scope(
  Microsoft.Resources.ProvidersOperationGroup.providerPermissions,
  "!csharp"
);
@@scope(Microsoft.Resources.ProvidersOperationGroup.register, "!csharp");
@@scope(Microsoft.Resources.ProvidersOperationGroup.list, "!csharp");
@@scope(Microsoft.Resources.ProvidersOperationGroup.get, "!csharp");
@@scope(
  Microsoft.Resources.ProvidersOperationGroup.getAtTenantScope,
  "!csharp"
);
@@scope(
  Microsoft.Resources.ProviderResourceTypesOperationGroup.list,
  "!csharp"
);
@@scope(Microsoft.Resources.ResourcesOperationGroup.list, "!csharp");
@@scope(Microsoft.Resources.Resources.checkExistenceById, "!csharp");
@@scope(Microsoft.Resources.Resources.getById, "!csharp");
@@scope(Microsoft.Resources.Resources.createOrUpdateById, "!csharp");
@@scope(Microsoft.Resources.Resources.updateById, "!csharp");
@@scope(Microsoft.Resources.Resources.deleteById, "!csharp");
@@scope(Microsoft.Resources.SpecificResources.checkExistence, "!csharp");
@@scope(Microsoft.Resources.SpecificResources.get, "!csharp");
@@scope(Microsoft.Resources.SpecificResources.createOrUpdate, "!csharp");
@@scope(Microsoft.Resources.SpecificResources.update, "!csharp");
@@scope(Microsoft.Resources.SpecificResources.delete, "!csharp");
@@scope(Microsoft.Resources.ResourceGroups.get, "!csharp");
@@scope(Microsoft.Resources.ResourceGroups.checkExistence, "!csharp");
@@scope(Microsoft.Resources.ResourceGroups.createOrUpdate, "!csharp");
@@scope(Microsoft.Resources.ResourceGroups.update, "!csharp");
@@scope(Microsoft.Resources.ResourceGroups.delete, "!csharp");
@@scope(Microsoft.Resources.ResourceGroups.list, "!csharp");
@@scope(Microsoft.Resources.ResourceGroups.listByResourceGroup, "!csharp");
@@scope(Microsoft.Resources.ResourceGroups.moveResources, "!csharp");
@@scope(Microsoft.Resources.ResourceGroups.validateMoveResources, "!csharp");
@@scope(Microsoft.Resources.ResourceGroups.exportTemplate, "!csharp");
@@scope(Microsoft.Resources.TagsResources.getAtScope, "!csharp");
@@scope(Microsoft.Resources.TagsResources.createOrUpdateAtScope, "!csharp");
@@scope(Microsoft.Resources.TagsResources.updateAtScope, "!csharp");
@@scope(Microsoft.Resources.TagsResources.deleteAtScope, "!csharp");
@@scope(Microsoft.Resources.TagsOperationGroup.deleteValue, "!csharp");
@@scope(Microsoft.Resources.TagsOperationGroup.createOrUpdateValue, "!csharp");
@@scope(Microsoft.Resources.TagsOperationGroup.createOrUpdate, "!csharp");
@@scope(Microsoft.Resources.TagsOperationGroup.delete, "!csharp");
@@scope(Microsoft.Resources.TagsOperationGroup.list, "!csharp");
@@scope(DataBoundariesClient.Operations.list, "!csharp");
