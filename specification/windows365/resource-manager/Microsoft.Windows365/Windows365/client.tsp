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
