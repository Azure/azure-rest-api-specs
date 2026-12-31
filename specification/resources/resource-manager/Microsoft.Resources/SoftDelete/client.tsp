import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.Resources;

@@clientName(Microsoft.Resources, "SoftDeleteMgmtClient", "python");

@@clientLocation(DeleteOptionsDefinitions.get, "DeleteOptions");
@@clientLocation(DeleteOptionsDefinitions.create, "DeleteOptions");
@@clientName(
  DeleteOptionsDefinitions.create::parameters.resource,
  "deleteOptionsDefinition"
);
@@clientLocation(DeleteOptionsDefinitions.delete, "DeleteOptions");

@@clientLocation(DeletedResourcesDefinitions.get, "DeletedResources");
@@clientLocation(
  DeletedResourcesDefinitions.list,
  "DeletedResourcesByResourceGroupName"
);
@@clientLocation(
  DeletedResourcesDefinitions.deletedResourcesBySubscriptionIdList,
  "DeletedResourcesBySubscriptionId",
  "!csharp"
);
@@clientName(
  DeletedResourcesDefinitions.deletedResourcesBySubscriptionIdList,
  "List",
  "!csharp"
);
@@clientLocation(
  DeletedResourcesDefinitions.purge,
  "DeletedResource",
  "!csharp"
);
@@clientLocation(
  DeletedResourcesDefinitions.undelete,
  "DeletedResource",
  "!csharp"
);

// .NET-only names; the wire contract is unchanged.
@@clientName(DeletedResourcesDefinition, "DeletedResource", "csharp");
@@clientName(DeletedResourcesProperties, "DeletedResourceProperties", "csharp");
@@clientName(DeleteOptionsDefinition, "DeleteOptions", "csharp");
@@clientName(
  DeletedResourcesProperties.purgeTime,
  "scheduledPurgeOn",
  "csharp"
);
@@clientName(
  DeletedResourceGroupProperties.purgeTime,
  "scheduledPurgeOn",
  "csharp"
);
@@alternateType(
  DeletedResourcesProperties.originalResourceId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  DeletedResourcesProperties.originalResourceLocation,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  DeletedResourceGroupProperties.deletedResourceGroupId,
  Azure.Core.uuid,
  "csharp"
);
@@alternateType(
  DeletedResourcesProperties.deletedResourceId,
  Azure.Core.uuid,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Flatten deleteOptions properties so the C# SDK exposes RetentionTime instead of DeleteOptionsRetentionTime"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  DeleteOptionsDefinition.properties,
  "csharp"
);
