import "@azure-tools/typespec-client-generator-core";
import "./main.tsp";

using Azure.ClientGenerator.Core;
using Microsoft.AzureDataTransfer;

@@clientName(ActionType, "DateTransferActionType", "!autorest");
@@clientName(Microsoft.AzureDataTransfer, "DataTransferMgmtClient", "python");

// Exclude end-of-life operations from C# SDK
@@scope(AzureDataTransfer.listApprovedSchemas, "!csharp");
@@scope(AzureDataTransfer.validateSchema, "!csharp");
@@scope(Pipelines.listSchemasList, "!csharp");

// Exclude end-of-life properties from C# SDK
@@scope(FlowProperties.policies, "!csharp");
@@scope(FlowProperties.flowType, "!csharp");
@@scope(FlowProperties.dataType, "!csharp");
@@scope(FlowProperties.schema, "!csharp");
@@scope(PendingFlow.policies, "!csharp");
@@scope(PendingFlow.flowType, "!csharp");
@@scope(PendingFlow.dataType, "!csharp");
@@scope(PendingFlow.schema, "!csharp");
@@scope(ConnectionProperties.flowTypes, "!csharp");
@@scope(ConnectionProperties.policies, "!csharp");
@@scope(ConnectionProperties.schemas, "!csharp");
@@scope(ConnectionProperties.schemaUris, "!csharp");
@@scope(PendingConnection.flowTypes, "!csharp");
@@scope(PendingConnection.policies, "!csharp");
@@scope(PendingConnection.schemas, "!csharp");
@@scope(PendingConnection.schemaUris, "!csharp");
@@scope(PipelineProperties.policies, "!csharp");
@@scope(PipelineProperties.flowTypes, "!csharp");
@@scope(PipelinesPatch.properties, "!csharp");
@@scope(ApiFlowOptions.remoteEndpoint, "!csharp");
@@scope(ApiFlowOptions.identityTranslation, "!csharp");
@@scope(ApiFlowOptions.senderClientId, "!csharp");
@@scope(ApiFlowOptions.remoteCallingModeClientId, "!csharp");
@@scope(ApiFlowOptions.audienceOverride, "!csharp");

// Prefix bare resource names and tenant-level provider actions
@@clientName(Pipeline, "DataTransferPipeline", "csharp");
@@clientName(Connection, "DataTransferConnection", "csharp");
@@clientName(Flow, "DataTransferFlow", "csharp");
@@clientName(PipelinesPatch, "DataTransferPipelinePatch", "csharp");
@@clientName(ConnectionsPatch, "DataTransferConnectionPatch", "csharp");
@@clientName(FlowsPatch, "DataTransferFlowPatch", "csharp");
@@clientName(FlowsPatchProperties, "DataTransferFlowPatchProperties", "csharp");
@@clientName(
  AzureDataTransfer.listFlowProfiles,
  "getDataTransferFlowProfiles",
  "csharp"
);
@@clientName(
  AzureDataTransfer.listPipelineMetadata,
  "getDataTransferPipelineMetadata",
  "csharp"
);

// Clarify paging/list operation names
@@clientName(Connections.list, "getPendingConnections", "csharp");
@@clientName(Connections.listPendingFlowsList, "getPendingFlows", "csharp");
@@clientName(Pipelines.list, "getFlowsByConnection", "csharp");

// Rename models and enums to follow .NET SDK naming guidelines
@@clientName(Action, "DataTransferAction", "csharp");
@@clientName(ActionType, "DataTransferActionType", "csharp");
@@clientName(AntivirusSolutions, "AntivirusSolution", "csharp");
@@clientName(ApiFlowOptions, "ApiFlowConfig", "csharp");
@@clientName(MessagingOptions, "MessagingConfig", "csharp");
@@clientName(OperationStatusEnum, "ConnectionPatchOperationStatus", "csharp");
@@clientName(
  InternalMetadataProperties,
  "PipelineConnectionMetadata",
  "csharp"
);
@@clientName(
  GetDestinationEndpointsResult,
  "FlowDestinationEndpointsResult",
  "csharp"
);
@@clientName(
  GetDestinationEndpointPortsResult,
  "FlowDestinationEndpointPortsResult",
  "csharp"
);
@@clientName(
  GetStreamConnectionStringResult,
  "FlowStreamConnectionStringResult",
  "csharp"
);
@@clientName(
  SetDestinationEndpoints,
  "FlowDestinationEndpointsContent",
  "csharp"
);
@@clientName(
  SetDestinationEndpointPorts,
  "FlowDestinationEndpointPortsContent",
  "csharp"
);
@@clientName(SetSourceAddresses, "FlowSourceAddressesContent", "csharp");
@@clientName(SetStreamPassphrase, "FlowStreamPassphraseContent", "csharp");
@@clientName(ListFlowsByPipelineResult, "PipelineFlowsResult", "csharp");
@@clientName(
  ListFlowsByPipelineConnection,
  "PipelineConnectionFlows",
  "csharp"
);
@@clientName(ListPipelineMetadataResult, "PipelineMetadataResult", "csharp");
@@clientName(ReadPipelineConnection, "PipelineConnection", "csharp");
@@clientName(ListFlowProfilesRequest, "FlowProfileFilterContent", "csharp");
@@clientName(
  ListPipelineMetadataRequest,
  "PipelineMetadataFilterContent",
  "csharp"
);
@@clientName(ListTransferFlowsRequestBody, "TransferFlowFilter", "csharp");
@@clientName(TransferFlowRequestBody, "TransferFlowApprovalContent", "csharp");
@@clientName(TransferFlowResponseBody, "TransferFlowApprovalResult", "csharp");
@@clientName(TransferFlowIdBody, "TransferFlowApprovalStatus", "csharp");
@@clientName(ResourceBody, "DataTransferResourceReference", "csharp");
@@clientName(SelectedResource, "SelectedResourceInfo", "csharp");
@@clientName(Subscriber, "PipelineSubscriber", "csharp");
@@clientName(Authentication, "ApiFlowAuthentication", "csharp");
@@clientName(Direction, "DataTransferDirection", "csharp");
@@clientName(Casing, "TextMatchingCasing", "csharp");
@@clientName(MatchType, "TextMatchType", "csharp");
@@clientName(FilterType, "MimeFilterType", "csharp");
@@clientName(TargetType, "DataTransferActionTargetType", "csharp");

// PascalCase acronyms in enum members
@@clientName(ApiMode.SDK, "Sdk", "csharp");
@@clientName(AuthenticationType.JWT, "Jwt", "csharp");
@@clientName(DataClassType.API, "Api", "csharp");
@@clientName(DataClass.ApiSDK, "ApiSdk", "csharp");
@@clientName(FlowType.API, "Api", "csharp");
@@clientName(FlowType.MissionOpaqueXML, "MissionOpaqueXml", "csharp");
@@clientName(StreamProtocol.UDP, "Udp", "csharp");
@@clientName(StreamProtocol.SRT, "Srt", "csharp");
@@clientName(StreamProtocol.RTP, "Rtp", "csharp");

// Property renames
@@clientName(ConnectionProperties.dateSubmitted, "submittedOn", "csharp");
@@clientName(PendingConnection.dateSubmitted, "submittedOn", "csharp");
@@clientName(FlowProperties.sourceAddresses, "sourceAddressSettings", "csharp");
@@clientName(PendingFlow.sourceAddresses, "sourceAddressSettings", "csharp");
@@clientName(
  FlowProperties.streamLatency,
  "streamLatencyInMilliseconds",
  "csharp"
);
@@clientName(
  PendingFlow.streamLatency,
  "streamLatencyInMilliseconds",
  "csharp"
);
@@clientName(
  FlowsPatchProperties.streamLatency,
  "streamLatencyInMilliseconds",
  "csharp"
);
@@clientName(FlowProperties.flowDataType, "dataClass", "csharp");
@@clientName(PendingFlow.flowDataType, "dataClass", "csharp");
@@clientName(AntivirusRuleset.avSolutions, "solutions", "csharp");
@@clientName(
  PipelineConnectionProperties.internalMetadata,
  "metadata",
  "csharp"
);
@@clientName(TransferFlowRequestBody.id, "transferFlowIds", "csharp");
@@clientName(TransferFlowResponseBody.id, "transferFlows", "csharp");
@@clientName(ConnectionProperties.flowProfileList, "flowProfiles", "csharp");
@@clientName(PendingConnection.flowProfileList, "flowProfiles", "csharp");
@@clientName(
  PipelineProperties.disabledDataClass,
  "disabledDataClasses",
  "csharp"
);
@@clientName(ApiFlowOptions.authentication, "authenticationMethods", "csharp");
@@clientName(
  RemoteEndpointSettings.authentication,
  "authenticationMethods",
  "csharp"
);

// Semantic types
@@alternateType(LocationMapping.location, Azure.Core.azureLocation, "csharp");
@@alternateType(
  LocationMapping.pairedLocation,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(RemoteEndpointSettings.endpoint, url, "csharp");
@@alternateType(ResourceBody.id, Azure.Core.armResourceIdentifier, "csharp");
@@alternateType(
  SelectedResource.id,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(SelectedResource.location, Azure.Core.azureLocation, "csharp");
@@alternateType(Authentication.authority, url, "csharp");
@@alternateType(FlowProperties.keyVaultUri, url, "csharp");
@@alternateType(PendingFlow.keyVaultUri, url, "csharp");
@@alternateType(
  FlowProperties.linkedFlowId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  PendingFlow.linkedFlowId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  ConnectionProperties.linkedConnectionId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  PendingConnection.linkedConnectionId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  ListFlowsByPipelineConnection.id,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  ConnectionIdList.value,
  Azure.Core.armResourceIdentifier[],
  "csharp"
);
@@alternateType(
  ReadPipelineConnection.id,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  ReadPipelineConnection.type,
  Azure.Core.armResourceType,
  "csharp"
);
@@alternateType(
  ReadPipelineConnection.location,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(ReadPipelineConnection.etag, Azure.Core.eTag, "csharp");
@@alternateType(FlowProfileProperties.flowProfileId, Azure.Core.uuid, "csharp");
@@alternateType(FlowProfileMetadata.flowProfileId, Azure.Core.uuid, "csharp");
@@alternateType(FlowProperties.flowId, Azure.Core.uuid, "csharp");
@@alternateType(PendingFlow.flowId, Azure.Core.uuid, "csharp");
@@alternateType(CommonTransferFlowProperties.flowId, Azure.Core.uuid, "csharp");
@@alternateType(
  StorageTransferFlowProperties.flowId,
  Azure.Core.uuid,
  "csharp"
);
@@alternateType(
  MessagingTransferFlowProperties.flowId,
  Azure.Core.uuid,
  "csharp"
);
