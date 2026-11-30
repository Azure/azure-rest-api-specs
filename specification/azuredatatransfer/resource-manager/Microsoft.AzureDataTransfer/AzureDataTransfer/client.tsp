import "@azure-tools/typespec-client-generator-core";
import "./models.tsp";
import "./models.flowprofile.tsp";

using Azure.ClientGenerator.Core;
using Microsoft.AzureDataTransfer;

@@clientName(ActionType, "DateTransferActionType", "!autorest");
@@clientName(Microsoft.AzureDataTransfer, "DataTransferMgmtClient", "python");

@@clientName(Action, "DataTransferAction", "csharp");
@@clientName(ActionType, "DataTransferActionType", "csharp");
@@clientName(AntivirusSolutions, "AntivirusSolution", "csharp");
@@clientName(ApiFlowOptions, "ApiFlowSettings", "csharp");
@@clientName(MessagingOptions, "MessagingSettings", "csharp");
@@clientName(ListTransferFlowsRequestBody, "TransferFlowFilter", "csharp");
@@clientName(TransferFlowRequestBody, "TransferFlowContent", "csharp");
@@clientName(TransferFlowResponseBody, "TransferFlowResult", "csharp");
@@clientName(ListApprovedSchemasRequest, "ApprovedSchemaFilterContent", "csharp");
@@clientName(ListFlowProfilesRequest, "FlowProfileFilterContent", "csharp");
@@clientName(ListPipelineMetadataRequest, "PipelineMetadataFilterContent", "csharp");
@@clientName(ApiMode.SDK, "Sdk", "csharp");
@@clientName(AuthenticationType.JWT, "Jwt", "csharp");
@@clientName(ConnectionProperties.dateSubmitted, "SubmittedOn", "csharp");
@@clientName(FlowProperties.sourceAddresses, "SourceAddressSettings", "csharp");
@@clientName(FlowProperties.streamLatency, "StreamLatencyInMilliseconds", "csharp");
@@clientName(FlowsPatchProperties.streamLatency, "StreamLatencyInMilliseconds", "csharp");

@@alternateType(LocationMapping.location, Azure.Core.azureLocation, "csharp");
@@alternateType(LocationMapping.pairedLocation, Azure.Core.azureLocation, "csharp");
@@alternateType(RemoteEndpointSettings.endpoint, url, "csharp");
@@alternateType(ResourceBody.id, Azure.Core.armResourceIdentifier, "csharp");
@@alternateType(SelectedResource.id, Azure.Core.armResourceIdentifier, "csharp");
@@alternateType(Authentication.authority, url, "csharp");
@@alternateType(FlowProperties.keyVaultUri, url, "csharp");
