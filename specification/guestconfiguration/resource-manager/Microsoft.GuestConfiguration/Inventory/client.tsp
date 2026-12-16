import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;

@@clientName(
  Microsoft.GuestConfiguration,
  "GuestConfigurationInventoryManagementClient",
  "javascript"
);
@@clientName(
  Microsoft.GuestConfiguration,
  "GuestConfigurationInventoryMgmtClient",
  "python"
);
