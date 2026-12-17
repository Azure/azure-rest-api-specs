import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Azure.Core;
using Microsoft.Windows365;

@@clientName(
  Microsoft.Windows365,
  "Windows365ServiceConnectorMgmtClient",
  "python"
);

// Exclude C# from renaming the operation group to singular "ServiceConnector"
// because the .NET package namespace ends with ".ServiceConnector", which would
// otherwise collide and cause the C# emitter to escape it to "_ServiceConnector".
@@clientLocation(ServiceConnectors.get, "ServiceConnector", "!csharp");
@@clientLocation(
  ServiceConnectors.createOrUpdate,
  "ServiceConnector",
  "!csharp"
);
@@clientLocation(ServiceConnectors.update, "ServiceConnector", "!csharp");
@@clientLocation(ServiceConnectors.delete, "ServiceConnector", "!csharp");
@@clientLocation(
  ServiceConnectors.listByResourceGroup,
  "ServiceConnector",
  "!csharp"
);
@@clientLocation(
  ServiceConnectors.listBySubscription,
  "ServiceConnector",
  "!csharp"
);

// principalId is documented as a Microsoft Entra GUID; surface it as System.Guid
// in C# without changing the ARM OpenAPI string+pattern wire contract.
@@alternateType(
  TargetResourceIdentityMapping.principalId,
  Azure.Core.uuid,
  "csharp"
);

// Qualify C# resource, model, and provisioning-state names with "Windows365"
// so extension methods and public models do not collide with Azure Service
// Connector (Microsoft.ServiceLinker) or other Azure.ResourceManager packages.
@@clientName(ServiceConnector, "Windows365ServiceConnector", "csharp");
@@clientName(
  ServiceConnectorProperties,
  "Windows365ServiceConnectorProperties",
  "csharp"
);
@@clientName(
  ServiceConnectorUpdate,
  "Windows365ServiceConnectorPatch",
  "csharp"
);
@@clientName(
  Azure.ResourceManager.ResourceProvisioningState,
  "Windows365ServiceConnectorProvisioningState",
  "csharp"
);

// Flatten ServiceConnectorUpdate.properties directly onto the patch model so C#
// exposes TargetResourceIdentityMappings instead of
// ServiceConnectorUpdateTargetResourceIdentityMappings.
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Flatten ServiceConnectorUpdate.properties for C# so the patch model exposes TargetResourceIdentityMappings consistently with Windows365ServiceConnectorProperties."
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  ServiceConnectorUpdate.properties,
  "csharp"
);
