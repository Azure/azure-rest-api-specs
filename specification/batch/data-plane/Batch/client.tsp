import "@azure-tools/typespec-client-generator-core";
import "./main.tsp";
import "./java-client.tsp";

using Azure.ClientGenerator.Core;

@TypeSpec.Versioning.useDependency(Azure.Batch.Versions.v2025_06_01)
namespace Client;
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" ""
#suppress "@azure-tools/typespec-azure-core/no-rpc-path-params" ""
#suppress "deprecated" ""
@client({
  name: "BatchClient",
  service: Azure.Batch,
})
interface BatchClient {
  listApplications is Azure.Batch.Applications.listApplications;
  getApplication is Azure.Batch.Applications.getApplication;

  listPoolUsageMetrics is Azure.Batch.Pools.listPoolUsageMetrics;
  createPool is Azure.Batch.Pools.createPool;
  listPools is Azure.Batch.Pools.listPools;
  deletePool is Azure.Batch.Pools.deletePool;
  poolExists is Azure.Batch.Pools.poolExists;
  getPool is Azure.Batch.Pools.getPool;
  updatePool is Azure.Batch.Pools.updatePool;
  disablePoolAutoScale is Azure.Batch.Pools.disablePoolAutoScale;
  enablePoolAutoScale is Azure.Batch.Pools.enablePoolAutoScale;
  evaluatePoolAutoScale is Azure.Batch.Pools.evaluatePoolAutoScale;
  resizePool is Azure.Batch.Pools.resizePool;
  stopPoolResize is Azure.Batch.Pools.stopPoolResize;
  replacePoolProperties is Azure.Batch.Pools.replacePoolProperties;
  removeNodes is Azure.Batch.Pools.removeNodes;
  listSupportedImages is Azure.Batch.Pools.listSupportedImages;
  listPoolNodeCounts is Azure.Batch.Pools.listPoolNodeCounts;

  deleteJob is Azure.Batch.Jobs.deleteJob;
  getJob is Azure.Batch.Jobs.getJob;
  updateJob is Azure.Batch.Jobs.updateJob;
  replaceJob is Azure.Batch.Jobs.replaceJob;
  disableJob is Azure.Batch.Jobs.disableJob;
  enableJob is Azure.Batch.Jobs.enableJob;
  terminateJob is Azure.Batch.Jobs.terminateJob;
  createJob is Azure.Batch.Jobs.createJob;
  listJobs is Azure.Batch.Jobs.listJobs;
  listJobsFromSchedule is Azure.Batch.Jobs.listJobsFromSchedule;
  listJobPreparationAndReleaseTaskStatus is Azure.Batch.Jobs.listJobPreparationAndReleaseTaskStatus;
  getJobTaskCounts is Azure.Batch.Jobs.getJobTaskCounts;

  jobScheduleExists is Azure.Batch.JobSchedules.jobScheduleExists;
  deleteJobSchedule is Azure.Batch.JobSchedules.deleteJobSchedule;
  getJobSchedule is Azure.Batch.JobSchedules.getJobSchedule;
  updateJobSchedule is Azure.Batch.JobSchedules.updateJobSchedule;
  replaceJobSchedule is Azure.Batch.JobSchedules.replaceJobSchedule;
  disableJobSchedule is Azure.Batch.JobSchedules.disableJobSchedule;
  enableJobSchedule is Azure.Batch.JobSchedules.enableJobSchedule;
  terminateJobSchedule is Azure.Batch.JobSchedules.terminateJobSchedule;
  createJobSchedule is Azure.Batch.JobSchedules.createJobSchedule;
  listJobSchedules is Azure.Batch.JobSchedules.listJobSchedules;

  createTask is Azure.Batch.Tasks.createTask;
  listTasks is Azure.Batch.Tasks.listTasks;
  createTaskCollection is Azure.Batch.Tasks.createTaskCollection;
  deleteTask is Azure.Batch.Tasks.deleteTask;
  getTask is Azure.Batch.Tasks.getTask;
  replaceTask is Azure.Batch.Tasks.replaceTask;
  listSubTasks is Azure.Batch.Tasks.listSubTasks;
  terminateTask is Azure.Batch.Tasks.terminateTask;
  reactivateTask is Azure.Batch.Tasks.reactivateTask;
  deleteTaskFile is Azure.Batch.Tasks.deleteTaskFile;
  getTaskFile is Azure.Batch.Tasks.getTaskFile;
  getTaskFileProperties is Azure.Batch.Tasks.getTaskFileProperties;
  listTaskFiles is Azure.Batch.Tasks.listTaskFiles;

  createNodeUser is Azure.Batch.Nodes.createNodeUser;
  deleteNodeUser is Azure.Batch.Nodes.deleteNodeUser;
  replaceNodeUser is Azure.Batch.Nodes.replaceNodeUser;
  getNode is Azure.Batch.Nodes.getNode;
  rebootNode is Azure.Batch.Nodes.rebootNode;
  startNode is Azure.Batch.Nodes.startNode;
  reimageNode is Azure.Batch.Nodes.reimageNode;
  deallocateNode is Azure.Batch.Nodes.deallocateNode;
  disableNodeScheduling is Azure.Batch.Nodes.disableNodeScheduling;
  enableNodeScheduling is Azure.Batch.Nodes.enableNodeScheduling;
  getNodeRemoteLoginSettings is Azure.Batch.Nodes.getNodeRemoteLoginSettings;
  uploadNodeLogs is Azure.Batch.Nodes.uploadNodeLogs;
  listNodes is Azure.Batch.Nodes.listNodes;
  getNodeExtension is Azure.Batch.Nodes.getNodeExtension;
  listNodeExtensions is Azure.Batch.Nodes.listNodeExtensions;
  deleteNodeFile is Azure.Batch.Nodes.deleteNodeFile;
  getNodeFile is Azure.Batch.Nodes.getNodeFile;
  getNodeFileProperties is Azure.Batch.Nodes.getNodeFileProperties;
  listNodeFiles is Azure.Batch.Nodes.listNodeFiles;
}

/* JAVA NAMING OVERRIDES */
@@clientName(Azure.Batch.IPFamily, "IpFamily", "java");
@@clientName(Azure.Batch.IPTag, "IpTag", "java");
@@clientName(Azure.Batch.UserAccount, "TaskUserAccount", "java");
@@clientName(Azure.Batch.UserIdentity, "TaskUserIdentity", "java");
@@clientName(Azure.Batch.VMSizeProperties, "VmSizeProperties", "java");
@@clientName(
  Azure.Batch.VMSizeProperties.vCPUsAvailable,
  "vCpusAvailable",
  "java"
);
@@clientName(Azure.Batch.VMSizeProperties.vCPUsPerCore, "vCpusPerCore", "java");
@@clientName(Azure.Batch.InboundEndpoint.publicFQDN, "publicFqdn", "java");
@@clientName(
  Azure.Batch.BatchOsDisk.ephemeralOSDiskSettings,
  "ephemeralOsDiskSettings",
  "java"
);
@@clientName(
  Azure.Batch.MaxInstancePercentPerZonePolicy.value,
  "maxInstancePercent",
  "java"
);
@@clientName(Azure.Batch.BatchErrorMessage.lang, "language", "java");
@@clientName(
  Azure.Batch.FileProperties.contentLength,
  "contentLengthInBytes",
  "java"
);

@@clientName(
  Azure.Batch.BatchPool.mountConfiguration,
  "mountConfigurations",
  "java"
);
@@clientName(
  Azure.Batch.BatchPoolCreateOptions.mountConfiguration,
  "mountConfigurations",
  "java"
);
@@clientName(
  Azure.Batch.BatchPoolSpecification.mountConfiguration,
  "mountConfigurations",
  "java"
);
@@clientName(
  Azure.Batch.BatchPoolUpdateOptions.mountConfiguration,
  "mountConfigurations",
  "java"
);

@@clientName(Azure.Batch.BatchJob.executionInfo, "executionDetails", "java");
@@clientName(
  Azure.Batch.BatchJobPreparationAndReleaseTaskStatus.jobPreparationTaskExecutionInfo,
  "jobPreparationTaskExecutionDetails",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobPreparationAndReleaseTaskStatus.jobReleaseTaskExecutionInfo,
  "jobReleaseTaskExecutionDetails",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobPreparationTaskExecutionInfo.containerInfo,
  "containerDetails",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobPreparationTaskExecutionInfo.failureInfo,
  "failureDetails",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobReleaseTaskExecutionInfo.containerInfo,
  "containerDetails",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobReleaseTaskExecutionInfo.failureInfo,
  "failureDetails",
  "java"
);
@@clientName(Azure.Batch.BatchJobUpdateOptions.poolInfo, "poolDetails", "java");
@@clientName(Azure.Batch.BatchNode.nodeAgentInfo, "nodeAgentDetails", "java");
@@clientName(Azure.Batch.BatchNode.startTaskInfo, "startTaskDetails", "java");
@@clientName(
  Azure.Batch.BatchStartTaskInfo.containerInfo,
  "containerDetails",
  "java"
);
@@clientName(
  Azure.Batch.BatchStartTaskInfo.failureInfo,
  "failureDetails",
  "java"
);
@@clientName(
  Azure.Batch.BatchSubtask.containerInfo,
  "containerDetails",
  "java"
);
@@clientName(Azure.Batch.BatchSubtask.failureInfo, "failureDetails", "java");
@@clientName(Azure.Batch.BatchSubtask.nodeInfo, "nodeDetails", "java");
@@clientName(Azure.Batch.BatchTask.affinityInfo, "affinityDetails", "java");
@@clientName(Azure.Batch.BatchTask.executionInfo, "executionDetails", "java");
@@clientName(Azure.Batch.BatchTask.nodeInfo, "nodeDetails", "java");
@@clientName(
  Azure.Batch.BatchTaskCreateOptions.affinityInfo,
  "affinityDetails",
  "java"
);
@@clientName(
  Azure.Batch.BatchTaskExecutionInfo.containerInfo,
  "containerDetails",
  "java"
);
@@clientName(
  Azure.Batch.BatchTaskExecutionInfo.failureInfo,
  "failureDetails",
  "java"
);
@@clientName(
  Azure.Batch.BatchTaskInfo.executionInfo,
  "executionDetails",
  "java"
);

@@clientName(Azure.Batch.AutoScaleRun.timestamp, "lastEvaluatedAt", "java");
@@clientName(Azure.Batch.BatchJob.creationTime, "createdAt", "java");
@@clientName(Azure.Batch.BatchJob.lastModified, "lastModifiedAt", "java");
@@clientName(
  Azure.Batch.BatchJob.previousStateTransitionTime,
  "previousStateTransitionedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchJob.stateTransitionTime,
  "stateTransitionedAt",
  "java"
);
@@clientName(Azure.Batch.BatchJobExecutionInfo.endTime, "endedAt", "java");
@@clientName(Azure.Batch.BatchJobExecutionInfo.startTime, "startedAt", "java");
@@clientName(
  Azure.Batch.BatchJobPreparationTaskExecutionInfo.endTime,
  "endedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobPreparationTaskExecutionInfo.lastRetryTime,
  "lastRetriedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobPreparationTaskExecutionInfo.startTime,
  "startedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobReleaseTaskExecutionInfo.endTime,
  "endedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobReleaseTaskExecutionInfo.startTime,
  "startedAt",
  "java"
);
@@clientName(Azure.Batch.BatchJobSchedule.creationTime, "createdAt", "java");
@@clientName(
  Azure.Batch.BatchJobSchedule.lastModified,
  "lastModifiedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobSchedule.previousStateTransitionTime,
  "previousStateTransitionedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobSchedule.stateTransitionTime,
  "stateTransitionedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobScheduleExecutionInfo.endTime,
  "endedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobScheduleExecutionInfo.nextRunTime,
  "nextRunAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobScheduleStatistics.lastUpdateTime,
  "lastUpdatedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobScheduleStatistics.startTime,
  "startedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchJobStatistics.lastUpdateTime,
  "lastUpdatedAt",
  "java"
);
@@clientName(Azure.Batch.BatchJobStatistics.startTime, "startedAt", "java");
@@clientName(Azure.Batch.BatchNode.allocationTime, "allocatedAt", "java");
@@clientName(Azure.Batch.BatchNode.lastBootTime, "lastBootedAt", "java");
@@clientName(
  Azure.Batch.BatchNode.stateTransitionTime,
  "stateTransitionedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchNodeAgentInfo.lastUpdateTime,
  "lastUpdatedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchNodeUserCreateOptions.expiryTime,
  "expiresAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchNodeUserUpdateOptions.expiryTime,
  "expiresAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchPool.allocationStateTransitionTime,
  "allocationStateTransitionedAt",
  "java"
);
@@clientName(Azure.Batch.BatchPool.creationTime, "createdAt", "java");
@@clientName(Azure.Batch.BatchPool.lastModified, "lastModifiedAt", "java");
@@clientName(
  Azure.Batch.BatchPool.stateTransitionTime,
  "stateTransitionedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchPoolResourceStatistics.lastUpdateTime,
  "lastUpdatedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchPoolResourceStatistics.startTime,
  "startedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchPoolStatistics.lastUpdateTime,
  "lastUpdatedAt",
  "java"
);
@@clientName(Azure.Batch.BatchPoolStatistics.startTime, "startedAt", "java");
@@clientName(Azure.Batch.BatchStartTaskInfo.endTime, "endedAt", "java");
@@clientName(
  Azure.Batch.BatchStartTaskInfo.lastRetryTime,
  "lastRetriedAt",
  "java"
);
@@clientName(Azure.Batch.BatchStartTaskInfo.startTime, "startedAt", "java");
@@clientName(Azure.Batch.BatchSubtask.endTime, "endedAt", "java");
@@clientName(
  Azure.Batch.BatchSubtask.previousStateTransitionTime,
  "previousStateTransitionedAt",
  "java"
);
@@clientName(Azure.Batch.BatchSubtask.startTime, "startedAt", "java");
@@clientName(
  Azure.Batch.BatchSubtask.stateTransitionTime,
  "stateTransitionedAt",
  "java"
);
@@clientName(Azure.Batch.BatchTask.creationTime, "createdAt", "java");
@@clientName(Azure.Batch.BatchTask.lastModified, "lastModifiedAt", "java");
@@clientName(
  Azure.Batch.BatchTask.previousStateTransitionTime,
  "previousStateTransitionedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchTask.stateTransitionTime,
  "stateTransitionedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchTaskCreateResult.lastModified,
  "lastModifiedAt",
  "java"
);
@@clientName(Azure.Batch.BatchTaskExecutionInfo.endTime, "endedAt", "java");
@@clientName(
  Azure.Batch.BatchTaskExecutionInfo.lastRequeueTime,
  "lastRequeuedAt",
  "java"
);
@@clientName(
  Azure.Batch.BatchTaskExecutionInfo.lastRetryTime,
  "lastRetriedAt",
  "java"
);
@@clientName(Azure.Batch.BatchTaskExecutionInfo.startTime, "startedAt", "java");
@@clientName(
  Azure.Batch.BatchTaskStatistics.lastUpdateTime,
  "lastModifiedAt",
  "java"
);
@@clientName(Azure.Batch.BatchTaskStatistics.startTime, "startedAt", "java");
@@clientName(Azure.Batch.FileProperties.creationTime, "createdAt", "java");
@@clientName(Azure.Batch.FileProperties.lastModified, "lastModifiedAt", "java");

/* C SHARP OVERRIDES */
// Api overrides

@@access(Azure.Batch.Pools.removeNodes, Access.internal, "csharp");
@@clientName(BatchClient.removeNodes, "removeNodesInternal", "csharp");
@@access(Azure.Batch.Pools.resizePool, Access.internal, "csharp");
@@clientName(BatchClient.resizePool, "resizePoolInternal", "csharp");
@@access(Azure.Batch.Pools.stopPoolResize, Access.internal, "csharp");
@@clientName(BatchClient.stopPoolResize, "stopPoolResizeInternal", "csharp");
@@access(Azure.Batch.Jobs.deleteJob, Access.internal, "csharp");
@@clientName(BatchClient.deleteJob, "deleteJobInternal", "csharp");
@@access(Azure.Batch.Jobs.terminateJob, Access.internal, "csharp");
@@clientName(BatchClient.terminateJob, "terminateJobInternal", "csharp");
@@access(Azure.Batch.JobSchedules.deleteJobSchedule, Access.internal, "csharp");
@@clientName(
  BatchClient.deleteJobSchedule,
  "deleteJobScheduleInternal",
  "csharp"
);
@@access(
  Azure.Batch.JobSchedules.terminateJobSchedule,
  Access.internal,
  "csharp"
);
@@clientName(
  BatchClient.terminateJobSchedule,
  "terminateJobScheduleInternal",
  "csharp"
);
@@access(Azure.Batch.Pools.deletePool, Access.internal, "csharp");
@@clientName(BatchClient.deletePool, "deletePoolInternal", "csharp");

@@access(Azure.Batch.Nodes.deallocateNode, Access.internal, "csharp");
@@clientName(BatchClient.deallocateNode, "deallocateNodeInternal", "csharp");
@@access(Azure.Batch.Nodes.startNode, Access.internal, "csharp");
@@clientName(BatchClient.startNode, "startNodeInternal", "csharp");
@@access(Azure.Batch.Nodes.rebootNode, Access.internal, "csharp");
@@clientName(BatchClient.rebootNode, "rebootNodeInternal", "csharp");
@@access(Azure.Batch.Nodes.reimageNode, Access.internal, "csharp");
@@clientName(BatchClient.reimageNode, "reimageNodeInternal", "csharp");
@@access(Azure.Batch.Jobs.disableJob, Access.internal, "csharp");
@@clientName(BatchClient.disableJob, "disableJobInternal", "csharp");
@@access(Azure.Batch.Jobs.enableJob, Access.internal, "csharp");
@@clientName(BatchClient.enableJob, "enableJobInternal", "csharp");
@@convenientAPI(Azure.Batch.Pools.poolExists, false, "csharp");
@@access(Azure.Batch.Pools.poolExists, Access.internal, "csharp");
@@clientName(BatchClient.poolExists, "poolExistsInternal", "csharp");
@@access(Azure.Batch.JobSchedules.jobScheduleExists, Access.internal, "csharp");
@@convenientAPI(Azure.Batch.JobSchedules.jobScheduleExists, false, "csharp");
@@clientName(
  BatchClient.jobScheduleExists,
  "jobScheduleExistsInternal",
  "csharp"
);
@@access(Azure.Batch.Tasks.getTaskFileProperties, Access.internal, "csharp");
@@clientName(
  BatchClient.getTaskFileProperties,
  "getTaskFilePropertiesInternal",
  "csharp"
);
@@access(Azure.Batch.Nodes.getNodeFileProperties, Access.internal, "csharp");
@@clientName(
  BatchClient.getNodeFileProperties,
  "getNodeFilePropertiesInternal",
  "csharp"
);
@@alternateType(Azure.Batch.DiskCustomerManagedKey.keyUrl, url, "csharp");
@@clientName(Azure.Batch.DiskCustomerManagedKey.keyUrl, "keyUri", "csharp");

@@clientName(
  BatchClient.listJobsFromSchedule,
  "listJobsFromSchedule",
  "csharp"
);
@@clientName(
  BatchClient.listJobPreparationAndReleaseTaskStatus,
  "listJobPreparationAndReleaseTaskStatuses",
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Back compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  Azure.Batch.CommonParameters.returnClientRequestId,
  true,
  "csharp"
);

@@clientName(
  Azure.Batch.BatchPoolLifetimeOption.JobSchedule,
  "jobScheduleOption",
  "csharp"
);

// Model property overrides
@@clientName(Azure.Batch.BatchPoolLifetimeOption.Job, "jobOption", "csharp");
@@clientName(Azure.Batch.BatchPoolStatistics.url, "uri", "csharp");
@@clientName(Azure.Batch.BatchJobStatistics.url, "uri", "csharp");
@@clientName(Azure.Batch.BatchNodeFile.url, "uri", "csharp");
@@clientName(Azure.Batch.BatchJobSchedule.url, "uri", "csharp");
@@clientName(
  Azure.Batch.BatchJobScheduleConfiguration.doNotRunUntil,
  "doNotRunBefore ",
  "csharp"
);
@@clientName(
  Azure.Batch.SecurityProfile.encryptionAtHost,
  "isEncryptedAtHost",
  "csharp"
);
@@clientName(
  Azure.Batch.ContainerRegistryReference.registryServer,
  "registryServerUri",
  "csharp"
);
@@clientName(
  Azure.Batch.ResourceFile.storageContainerUrl,
  "storageContainerUri",
  "csharp"
);
@@clientName(Azure.Batch.ResourceFile.httpUrl, "httpUri", "csharp");
@@clientName(
  Azure.Batch.OutputFileBlobContainerDestination.containerUrl,
  "containerUri",
  "csharp"
);
@@clientName(
  Azure.Batch.VMExtension.autoUpgradeMinorVersion,
  "isMinorVersionAutoUpgradeEnabled",
  "csharp"
);
@@clientName(
  Azure.Batch.VMExtension.enableAutomaticUpgrade,
  "isAutomaticUpgradeEnabled",
  "csharp"
);
@@clientName(
  Azure.Batch.BatchOsDisk.writeAcceleratorEnabled,
  "isWriteAcceleratorEnabled",
  "csharp"
);
@@clientName(
  Azure.Batch.AzureFileShareConfiguration.azureFileUrl,
  "azureFileUri",
  "csharp"
);
@@clientName(Azure.Batch.RecentBatchJob.url, "uri", "csharp");
@@clientName(Azure.Batch.BatchJobScheduleStatistics.url, "uri", "csharp");
@@clientName(
  Azure.Batch.BatchJobScheduleStatistics.wallClockTime,
  "duration",
  "csharp"
);
@@clientName(Azure.Batch.BatchJob.url, "uri", "csharp");
@@clientName(
  Azure.Batch.BatchJobDisableOptions.disableTasks,
  "jobOption",
  "csharp"
);
@@clientName(
  Azure.Batch.BatchJobPreparationAndReleaseTaskStatus.nodeUrl,
  "nodeUri",
  "csharp"
);
@@clientName(
  Azure.Batch.BatchJobPreparationTaskExecutionInfo.taskRootDirectoryUrl,
  "taskRootDirectoryUri",
  "csharp"
);
@@clientName(
  Azure.Batch.BatchCreateTaskCollectionResult.value,
  "results",
  "csharp"
);
@@clientName(Azure.Batch.BatchNodeCounts.upgradingOS, "upgradingOS", "csharp");
@@clientName(
  Azure.Batch.HostEndpointSettingsModeTypes,
  "HostEndpointSettingsModeType",
  "csharp"
);
@@clientName(Azure.Batch.NameValuePair, "BatchNameValuePair", "csharp");
@@clientName(Azure.Batch.InboundEndpoint.publicFQDN, "publicFqdn", "csharp");
@@clientName(
  Azure.Batch.ExitConditions.default,
  "defaultExitOptions ",
  "csharp"
);
@@clientName(
  Azure.Batch.BatchJobReleaseTaskExecutionInfo.taskRootDirectoryUrl,
  "taskRootDirectoryUri",
  "csharp"
);
@@clientName(
  Azure.Batch.CommonListParameters.maxresults,
  "maxResults",
  "csharp"
);
@@clientName(Azure.Batch.BatchPool.url, "uri", "csharp");
@@clientName(Azure.Batch.BatchTask.url, "uri", "csharp");
@@clientName(Azure.Batch.BatchNodeInfo.nodeUrl, "nodeUri", "csharp");
@@clientName(
  Azure.Batch.BatchNodeInfo.taskRootDirectoryUrl,
  "taskRootDirectoryUri",
  "csharp"
);
@@clientName(Azure.Batch.BatchTaskStatistics.url, "uri", "csharp");
@@clientName(
  Azure.Batch.RollingUpgradePolicy.enableCrossZoneUpgrade,
  "isCrossZoneUpgradeEnabled",
  "csharp"
);
@@clientName(
  Azure.Batch.Historical.RollingUpgradePolicy,
  "RollingUpgradePolicy",
  "autorest"
);
@@clientNamespace(
  Azure.Batch.Historical.RollingUpgradePolicy,
  "Azure.Batch",
  "go,javascript"
);
@@clientName(
  Azure.Batch.Historical.BatchPoolResourceStatistics,
  "BatchPoolResourceStatistics",
  "autorest"
);
@@clientNamespace(
  Azure.Batch.Historical.BatchPoolResourceStatistics,
  "Azure.Batch",
  "go,javascript"
);
@@clientName(Azure.Batch.BatchTaskGroup.value, "tasks", "csharp");
@@clientName(Azure.Batch.BatchNode.url, "uri", "csharp");
@@clientName(Azure.Batch.BatchTaskInfo.taskUrl, "taskUri", "csharp");
@@clientName(
  Azure.Batch.UploadBatchServiceLogsOptions.containerUrl,
  "containerUri",
  "csharp"
);

/* PYTHON OVERRIDES */
@@access(Azure.Batch.Tasks.getTaskFileProperties, Access.internal, "python");
@@clientName(
  BatchClient.getTaskFileProperties,
  "getTaskFilePropertiesInternal",
  "python"
);
@@access(Azure.Batch.Nodes.getNodeFileProperties, Access.internal, "python");
@@clientName(
  BatchClient.getNodeFileProperties,
  "getNodeFilePropertiesInternal",
  "python"
);

@@clientName(BatchClient.getTaskFile, "download_task_file", "python");

@@clientName(BatchClient.getNodeFile, "download_node_file", "python");

@@clientName(BatchClient.listSubTasks, "list_subtasks", "python");
// Re-export LRO option models so they are public in azure.batch.models
@@access(Azure.Batch.BatchJobTerminateOptions, Access.public, "python");
@@access(Azure.Batch.BatchNodeDeallocateOptions, Access.public, "python");
@@access(Azure.Batch.BatchNodeRebootOptions, Access.public, "python");
@@access(Azure.Batch.BatchNodeReimageOptions, Access.public, "python");
// Python LRO private methods
@@access(Azure.Batch.Pools.removeNodes, Access.internal, "python");
@@clientName(BatchClient.removeNodes, "removeNodesInternal", "python");
@@access(Azure.Batch.Pools.resizePool, Access.internal, "python");
@@clientName(BatchClient.resizePool, "resizePoolInternal", "python");
@@access(Azure.Batch.Pools.stopPoolResize, Access.internal, "python");
@@clientName(BatchClient.stopPoolResize, "stopPoolResizeInternal", "python");
@@access(Azure.Batch.Jobs.deleteJob, Access.internal, "python");
@@clientName(BatchClient.deleteJob, "deleteJobInternal", "python");
@@access(Azure.Batch.Jobs.terminateJob, Access.internal, "python");
@@clientName(BatchClient.terminateJob, "terminateJobInternal", "python");
@@access(Azure.Batch.JobSchedules.deleteJobSchedule, Access.internal, "python");
@@clientName(
  BatchClient.deleteJobSchedule,
  "deleteJobScheduleInternal",
  "python"
);
@@clientName(
  Azure.Batch.OutputFileUploadConfig,
  "OutputFileUploadConfiguration",
  "python"
);
@@access(
  Azure.Batch.JobSchedules.terminateJobSchedule,
  Access.internal,
  "python"
);
@@clientName(
  BatchClient.terminateJobSchedule,
  "terminateJobScheduleInternal",
  "python"
);
@@clientName(Azure.Batch.AutoScaleRunError.values, "error_values", "python");
@@clientName(Azure.Batch.BatchTaskGroup.value, "task_values", "python");
@@clientName(Azure.Batch.ResizeError.values, "error_values", "python");
@@clientName(
  Azure.Batch.BatchCreateTaskCollectionResult.value,
  "result_values",
  "python"
);
@@clientName(Azure.Batch.BatchError.values, "error_values", "python");
@@clientName(Azure.Batch.BatchJob.eTag, "etag", "python");
@@clientName(Azure.Batch.BatchJobSchedule.eTag, "etag", "python");
@@clientName(Azure.Batch.BatchPool.eTag, "etag", "python");
@@clientName(Azure.Batch.BatchTask.eTag, "etag", "python");
@@clientName(Azure.Batch.BatchTaskCreateResult.eTag, "etag", "python");
@@clientName(
  Azure.Batch.BatchPoolResourceStatistics.avgDiskGiB,
  "avg_disk_gib ",
  "python"
);
@@clientName(
  Azure.Batch.BatchPoolResourceStatistics.avgMemoryGiB,
  "avg_memory_gib ",
  "python"
);
@@clientName(
  Azure.Batch.BatchPoolResourceStatistics.peakMemoryGiB,
  "peak_memory_gib ",
  "python"
);
@@clientName(
  Azure.Batch.BatchPoolResourceStatistics.peakDiskGiB,
  "peak_disk_gib ",
  "python"
);
@@clientName(
  Azure.Batch.BatchPoolResourceStatistics.diskReadGiB,
  "disk_read_gib ",
  "python"
);
@@clientName(
  Azure.Batch.BatchPoolResourceStatistics.diskWriteGiB,
  "disk_write_gib ",
  "python"
);
@@clientName(
  Azure.Batch.BatchPoolResourceStatistics.networkReadGiB,
  "network_read_gib ",
  "python"
);
@@clientName(
  Azure.Batch.BatchPoolResourceStatistics.networkWriteGiB,
  "network_write_gib ",
  "python"
);
@@clientName(
  Azure.Batch.BatchNodeUserUpdateOptions,
  "BatchNodeUserReplaceOptions",
  "python"
);
@@access(Azure.Batch.Pools.deletePool, Access.internal, "python");
@@clientName(BatchClient.deletePool, "deletePoolInternal", "python");
@@access(Azure.Batch.Nodes.deallocateNode, Access.internal, "python");
@@clientName(BatchClient.deallocateNode, "deallocateNodeInternal", "python");
@@access(Azure.Batch.Nodes.startNode, Access.internal, "python");
@@clientName(BatchClient.startNode, "startNodeInternal", "python");
@@access(Azure.Batch.Nodes.rebootNode, Access.internal, "python");
@@clientName(BatchClient.rebootNode, "rebootNodeInternal", "python");
@@access(Azure.Batch.Nodes.reimageNode, Access.internal, "python");
@@clientName(BatchClient.reimageNode, "reimageNodeInternal", "python");
@@access(Azure.Batch.Jobs.disableJob, Access.internal, "python");
@@clientName(BatchClient.disableJob, "disableJobInternal", "python");
@@access(Azure.Batch.Jobs.enableJob, Access.internal, "python");
@@clientName(BatchClient.enableJob, "enableJobInternal", "python");

// Set Python models to public
@@access(Azure.Batch.BatchPoolResizeOptions, Access.public, "python");
@@access(Azure.Batch.BatchNodeRemoveOptions, Access.public, "python");
@@access(Azure.Batch.BatchJobDisableOptions, Access.public, "python");
@@access(Azure.Batch.BatchNodeDeallocationOption, Access.public, "python");
@@access(Azure.Batch.DisableBatchJobOption, Access.public, "python");

// Fix Sphinx docutils warnings: render glob wildcards as literals and flatten the licenseType value list
@@clientDoc(
  Azure.Batch.OutputFile.filePattern,
  "A pattern indicating which file(s) to upload. Both relative and absolute paths are supported. Relative paths are relative to the Task working directory. The following wildcards are supported: `*` matches 0 or more characters (for example pattern `abc*` would match `abc` or `abcdef`), `**` matches any directory, `?` matches any single character, `[abc]` matches one character in the brackets, and `[a-c]` matches one character in the range. Brackets can include a negation to match any character not specified (for example `[!abc]` matches any character but a, b, or c). If a file name starts with \".\" it is ignored by default but may be matched by specifying it explicitly (for example `*.gif` will not match `.a.gif`, but `.*.gif` will). A simple example: `**/*.txt` matches any file that does not start in '.' and ends with .txt in the Task working directory or any subdirectory. If the filename contains a wildcard character it can be escaped using brackets (for example `abc[*]` would match a file named `abc*`). On Windows, backslashes and forward slashes are treated as directory separators; on Linux, only forward slashes are separators. Environment variables (`%var%` on Windows or `$var` on Linux) are expanded prior to the pattern being applied.",
  DocumentationMode.replace,
  "python"
);
@@clientDoc(
  Azure.Batch.VirtualMachineConfiguration.licenseType,
  "This only applies to Images that contain the Windows operating system, and should only be used when you hold valid on-premises licenses for the Compute Nodes which will be deployed. If omitted, no on-premises licensing discount is applied. Values are: `Windows_Server` - The on-premises license is for Windows Server. `Windows_Client` - The on-premises license is for Windows Client.",
  DocumentationMode.replace,
  "python"
);

/* JAVASCRIPT OVERRIDES */
@@clientName(
  Azure.Batch.CommonListParameters.maxresults,
  "maxResults",
  "javascript"
);
@@clientName(
  Azure.Batch.CommonParameters.timeOut,
  "timeoutInSeconds",
  "javascript"
);
@@clientName(Azure.Batch.CommonParameters.ocpdate, "ocpDate", "javascript");
@@clientName(
  Azure.Batch.BatchSupportedImage.batchSupportEndOfLife,
  "supportEndDate",
  "javascript"
);
@@clientName(Azure.Batch.VMExtension.type, "extensionType", "javascript");
@@clientName(
  Azure.Batch.ListPoolUsageMetricsOptionalParameters.endtime,
  "endTime",
  "javascript"
);
@@clientName(
  Azure.Batch.BatchNodeDeallocateOptions.nodeDeallocateOption,
  "nodeDeallocationOption",
  "javascript"
);
@@clientName(
  Azure.Batch.ExitConditions.default,
  "defaultOptions",
  "javascript"
);
@@clientName(
  Azure.Batch.CifsMountConfiguration,
  "BatchCifsMountConfiguration",
  "javascript"
);

/* GO OVERRIDES */
// don't export API for this operation because it retired before the first Go SDK release
@@access(Azure.Batch.Pools.listPoolUsageMetrics, Access.internal, "go");
// ODataNextLink -> NextLink
@@clientName(
  Azure.Batch.BatchAccountListSupportedImagesResult.`odata.nextLink`,
  "NextLink",
  "go"
);
@@clientName(
  Azure.Batch.BatchApplicationListResult.`odata.nextLink`,
  "NextLink",
  "go"
);
@@clientName(Azure.Batch.BatchJobListResult.`odata.nextLink`, "NextLink", "go");
@@clientName(
  Azure.Batch.BatchJobPreparationAndReleaseTaskStatusListResult.`odata.nextLink`,
  "NextLink",
  "go"
);
@@clientName(
  Azure.Batch.BatchJobScheduleListResult.`odata.nextLink`,
  "NextLink",
  "go"
);
@@clientName(
  Azure.Batch.BatchNodeFileListResult.`odata.nextLink`,
  "NextLink",
  "go"
);
@@clientName(
  Azure.Batch.BatchNodeListResult.`odata.nextLink`,
  "NextLink",
  "go"
);
@@clientName(
  Azure.Batch.BatchNodeVMExtensionListResult.`odata.nextLink`,
  "NextLink",
  "go"
);
@@clientName(
  Azure.Batch.BatchPoolListResult.`odata.nextLink`,
  "NextLink",
  "go"
);
@@clientName(
  Azure.Batch.BatchPoolListUsageMetricsResult.`odata.nextLink`,
  "NextLink",
  "go"
);
@@clientName(
  Azure.Batch.BatchPoolNodeCountsListResult.`odata.nextLink`,
  "NextLink",
  "go"
);
@@clientName(
  Azure.Batch.BatchTaskListResult.`odata.nextLink`,
  "NextLink",
  "go"
);
@@clientName(
  Azure.Batch.BatchTaskListSubtasksResult.`odata.nextLink`,
  "NextLink",
  "go"
);
// capitalize initialisms
@@clientName(
  Azure.Batch.AutomaticOsUpgradePolicy,
  "AutomaticOSUpgradePolicy",
  "go"
);
@@clientName(
  Azure.Batch.AzureBlobFileSystemConfiguration.sasKey,
  "SASKey",
  "go"
);
@@clientName(Azure.Batch.BatchJobScheduleStatistics.readIOps, "ReadIOPS", "go");
@@clientName(
  Azure.Batch.BatchJobScheduleStatistics.writeIOps,
  "WriteIOPS",
  "go"
);
@@clientName(
  Azure.Batch.BatchPoolResourceStatistics.diskReadIOps,
  "DiskReadIOPS",
  "go"
);
@@clientName(
  Azure.Batch.BatchPoolResourceStatistics.diskWriteIOps,
  "DiskWriteIOPS",
  "go"
);
@@clientName(Azure.Batch.BatchTaskStatistics.readIOps, "ReadIOPS", "go");
@@clientName(Azure.Batch.BatchTaskStatistics.writeIOps, "WriteIOPS", "go");
@@clientName(
  Azure.Batch.CifsMountConfiguration,
  "CIFSMountConfiguration",
  "go"
);
@@clientName(Azure.Batch.CommonListParameters.maxresults, "MaxResults", "go");
@@clientName(Azure.Batch.BatchInboundNatPool, "InboundNATPool", "go");
@@clientName(
  Azure.Batch.IpAddressProvisioningType,
  "IPAddressProvisioningType",
  "go"
);
@@clientName(Azure.Batch.LinuxUserConfiguration.gid, "GID", "go");
@@clientName(Azure.Batch.NfsMountConfiguration, "NFSMountConfiguration", "go");
@@clientName(
  Azure.Batch.BatchPublicIpAddressConfiguration,
  "PublicIPAddressConfiguration",
  "go"
);
@@clientName(Azure.Batch.BatchUefiSettings, "UEFISettings", "go");
@@clientName(Azure.Batch.BatchUefiSettings.vTpmEnabled, "VTPMEnabled", "go");
// align model names with method names
@@clientName(Azure.Batch.BatchJobCreateOptions, "CreateJobOptions", "go");
@@clientName(Azure.Batch.BatchJobDisableOptions, "DisableJobOptions", "go");
@@clientName(
  Azure.Batch.BatchJobScheduleCreateOptions,
  "CreateJobScheduleOptions",
  "go"
);
@@clientName(Azure.Batch.BatchJobTerminateOptions, "TerminateJobOptions", "go");
@@clientName(Azure.Batch.BatchJobUpdateOptions, "UpdateJobOptions", "go");
@@clientName(
  Azure.Batch.BatchJobScheduleUpdateOptions,
  "UpdateJobScheduleOptions",
  "go"
);
@@clientName(
  Azure.Batch.BatchNodeDeallocateOptions,
  "DeallocateNodeOptions",
  "go"
);
@@clientName(
  Azure.Batch.BatchNodeDisableSchedulingOptions,
  "DisableNodeSchedulingOptions",
  "go"
);
@@clientName(Azure.Batch.BatchPoolCreateOptions, "CreatePoolOptions", "go");
@@clientName(
  Azure.Batch.BatchPoolEnableAutoScaleOptions,
  "EnablePoolAutoScaleOptions",
  "go"
);
@@clientName(
  Azure.Batch.BatchPoolEvaluateAutoScaleOptions,
  "EvaluatePoolAutoScaleOptions",
  "go"
);
@@clientName(
  Azure.Batch.BatchPoolListUsageMetricsResult,
  "ListPoolUsageMetricsResult",
  "go"
);
@@clientName(
  Azure.Batch.BatchPoolNodeCountsListResult,
  "ListPoolNodeCountsResult",
  "go"
);
@@clientName(Azure.Batch.BatchPoolReplaceOptions, "ReplacePoolOptions", "go");
@@clientName(Azure.Batch.BatchPoolResizeOptions, "ResizePoolOptions", "go");
@@clientName(Azure.Batch.BatchPoolUpdateOptions, "UpdatePoolOptions", "go");
@@clientName(
  Azure.Batch.BatchCreateTaskCollectionResult,
  "CreateTaskCollectionResult",
  "go"
);
@@clientName(Azure.Batch.BatchTaskCreateOptions, "CreateTaskOptions", "go");
@@clientName(Azure.Batch.BatchNodeRebootOptions, "RebootNodeOptions", "go");
@@clientName(Azure.Batch.BatchNodeReimageOptions, "ReimageNodeOptions", "go");
@@clientName(Azure.Batch.BatchNodeRemoveOptions, "RemoveNodeOptions", "go");
@@clientName(
  Azure.Batch.BatchNodeUserCreateOptions,
  "CreateNodeUserOptions",
  "go"
);
@@clientName(
  Azure.Batch.BatchNodeUserUpdateOptions,
  "UpdateNodeUserOptions",
  "go"
);
@@clientName(
  Azure.Batch.UploadBatchServiceLogsOptions,
  "UploadNodeLogsOptions",
  "go"
);
@@clientName(
  Azure.Batch.UploadBatchServiceLogsResult,
  "UploadNodeLogsResult",
  "go"
);
// remove "Batch" from field names
@@clientName(
  Azure.Batch.ContainerHostBatchBindMountEntry,
  "ContainerHostBindMountEntry",
  "go"
);
@@clientName(Azure.Batch.DisableBatchJobOption, "DisableJobOption", "go");
@@clientName(
  Azure.Batch.BatchAllTasksCompleteMode,
  "AllTasksCompleteMode",
  "go"
);
@@clientName(Azure.Batch.BatchTaskFailureMode, "TaskFailureMode", "go");
@@clientName(Azure.Batch.RecentBatchJob, "RecentJob", "go");
@@clientName(
  Azure.Batch.BatchVmDiskSecurityProfile,
  "VMDiskSecurityProfile",
  "go"
);
