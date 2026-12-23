import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.StorageMover;
using Azure.Core;

@@alternateType(
  Azure.ResourceManager.ProxyResource.id,
  armResourceIdentifier,
  "csharp"
);

@@clientName(Endpoint, "StorageMoverEndpoint", "csharp");
@@clientName(
  EndpointBaseUpdateParameters,
  "StorageMoverEndpointPatch",
  "csharp"
);
@@clientName(Project, "StorageMoverProject", "csharp");
@@clientName(Agent, "StorageMoverAgent", "csharp");
@@clientName(
  AgentPropertiesErrorDetails,
  "StorageMoverAgentPropertiesErrorDetails",
  "csharp"
);
@@clientName(AgentStatus, "StorageMoverAgentStatus", "csharp");
@@clientName(CopyMode, "StorageMoverCopyMode", "csharp");
@@clientName(Credentials, "StorageMoverCredentials", "csharp");
@@clientName(DayOfWeek, "ScheduleDayOfWeek", "csharp");
@@clientName(Minute, "ScheduleMinute", "csharp");
@@clientName(ProvisioningState, "StorageMoverProvisioningState", "csharp");
@@clientName(WeeklyRecurrence, "ScheduleWeeklyRecurrence", "csharp");
@@clientName(Recurrence, "ScheduleRecurrence", "csharp");
@@clientName(Time, "ScheduleTime", "csharp");
@@clientName(
  JobRunResourceId.jobRunResourceId,
  "JobRunResourceIdValue",
  "csharp"
);

@@alternateType(
  JobDefinitionProperties.agentResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  JobDefinitionProperties.latestJobRunResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  JobDefinitionProperties.sourceResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  JobDefinitionProperties.targetResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  JobRunProperties.agentResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  JobRunProperties.sourceResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  JobRunProperties.targetResourceId,
  armResourceIdentifier,
  "csharp"
);

@@alternateType(
  JobRunResourceId.jobRunResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  AzureStorageBlobContainerEndpointProperties.storageAccountResourceId,
  string,
  "csharp"
);
@@alternateType(
  AzureStorageBlobContainerEndpointProperties.allowedStorageAccounts,
  string[],
  "csharp"
);
@@alternateType(
  AzureStorageBlobContainerEndpointUpdateProperties.allowedStorageAccounts,
  string[],
  "csharp"
);
@@alternateType(
  AzureStorageSmbFileShareEndpointProperties.allowedStorageAccounts,
  string[],
  "csharp"
);
@@alternateType(
  AzureStorageSmbFileShareEndpointUpdateProperties.allowedStorageAccounts,
  string[],
  "csharp"
);
@@alternateType(
  JobDefinitionProperties.crossTenantEndpointResourceId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(
  AzureKeyVaultSmbCredentials.passwordUri,
  "PasswordUriString",
  "csharp"
);
@@clientName(
  AzureKeyVaultSmbCredentials.usernameUri,
  "UsernameUriString",
  "csharp"
);
@@clientName(
  ConnectionProperties,
  "StorageMoverConnectionProperties",
  "csharp"
);
@@clientName(Connection, "StorageMoverConnection", "csharp");
@@clientName(ConnectionStatus, "StorageMoverConnectionStatus", "csharp");

@@clientName(Minute.`0`, "Zero", "csharp,go,python,javascript");
@@clientName(Minute.`30`, "Thirty", "csharp,go,python,javascript");
@@usage(JobRun, Usage.input, "csharp");
@@usage(JobRunError, Usage.output, "csharp");
@@clientName(Microsoft.StorageMover, "StorageMoverMgmtClient", "python");

// Java SDK migration fixes
@@clientName(AgentProperties.localIPAddress, "localIpAddress", "java");

// C# naming fixes for review comments
@@clientName(Frequency, "StorageMoverScheduleFrequency", "csharp");
@@clientName(EndpointKind, "StorageMoverEndpointKind", "csharp");
@@clientName(TriggerType, "StorageMoverJobTriggerType", "csharp");
@@clientName(ScheduleInfo, "StorageMoverScheduleInfo", "csharp");
@@clientName(SchedulerTime, "StorageMoverSchedulerTime", "csharp");
@@clientName(
  DataIntegrityValidation,
  "StorageMoverDataIntegrityValidation",
  "csharp"
);
@@clientName(
  JobDefinitionProperties.preservePermissions,
  "IsPermissionsPreserved",
  "csharp"
);
@@clientName(S3WithHmacSourceType.MINIO, "Minio", "csharp");
@@clientName(S3WithHmacSourceType.IBM, "Ibm", "csharp");
@@clientName(S3WithHmacSourceType.GCS, "Gcs", "csharp");
@@clientName(S3WithHmacSourceType.ALIBABA, "Alibaba", "csharp");
@@clientName(S3WithHmacSourceType.DELL_EMC, "DellEmc", "csharp");
@@clientName(S3WithHmacSourceType.OTHER, "Other", "csharp");
@@clientName(
  Microsoft.StorageMover.CredentialType,
  "StorageMoverCredentialType",
  "csharp"
);
@@clientName(
  Microsoft.StorageMover.EndpointType,
  "StorageMoverEndpointType",
  "csharp"
);
