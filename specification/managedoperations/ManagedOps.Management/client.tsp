import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.ManagedOps;

@@clientName(Microsoft.ManagedOps, "ManagedOpsMgmtClient", "python");
@@clientName(ManagedOps, "ManagedOperations", "csharp");
@@clientName(
  AzureMonitorInformation,
  "ManagedOpsAzureMonitorInformation",
  "csharp"
);
@@clientName(
  ChangeTrackingInformation,
  "ManagedOpsChangeTrackingInformation",
  "csharp"
);
@@clientName(
  UpdateManagerInformation,
  "ManagedOpsUpdateManagerInformation",
  "csharp"
);
@@clientName(
  GuestConfigurationInformation,
  "ManagedOpsGuestConfigurationInformation",
  "csharp"
);
@@clientName(
  DefenderForServersInformation,
  "ManagedOpsDefenderForServersInformation",
  "csharp"
);
@@clientName(
  DefenderCspmInformation,
  "ManagedOpsDefenderCspmInformation",
  "csharp"
);
@@clientName(ErrorDetails, "ManagedOpsErrorDetails", "csharp");
@@clientName(EnablementState, "ManagedOpsEnablementStatus", "csharp");
@@clientName(ProvisioningState, "ManagedOpsProvisioningState", "csharp");
@@clientName(ServiceInformation, "ManagedOpsServiceInformation", "csharp");
@@clientName(DesiredConfiguration, "ManagedOpsDesiredConfiguration", "csharp");
@@clientName(
  DesiredConfigurationUpdate,
  "ManagedOpsDesiredConfigurationPatch",
  "csharp"
);
@@clientName(
  DesiredEnablementState,
  "ManagedOpsDesiredEnablementState",
  "csharp"
);
