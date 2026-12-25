import "@azure-tools/typespec-client-generator-core";
import "./models.tsp";

using Azure.ClientGenerator.Core;
using Microsoft.AzureDataTransfer;

@@clientName(ActionType, "DateTransferActionType", "!autorest");
@@clientName(Microsoft.AzureDataTransfer, "DataTransferMgmtClient", "python");

#suppress "@azure-tools/typespec-client-generator-core/client-option" "Avoid duplicate SourceAddresses members (CS0102) in the C# SDK"
@@clientOption(StreamSourceAddresses, "disable-safe-flatten", true, "csharp");
