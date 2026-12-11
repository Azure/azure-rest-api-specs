import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-resource-manager";
import "@azure-tools/typespec-azure-core";
import "./common.tsp";

using Azure.Core;
using Azure.ResourceManager;
using TypeSpec.Versioning;

@armProviderNamespace("Microsoft.AzureResilienceManagement")
namespace Microsoft.AzureResilienceManagement;

@doc("Job Statuses")
union JobStatus {
  @added(Versions.v2026_03_01_preview)
  @doc("The job status is not applicable.")
  NotApplicable: "NotApplicable",

  @doc("The job has not started yet.")
  NotStarted: "NotStarted",

  @doc("The job is pending execution, awaiting the completion of dependent stages.")
  Pending: "Pending",

  @doc("The job is currently in progress.")
  InProgress: "InProgress",

  @doc("The job has been completed successfully.")
  Completed: "Completed",

  @doc("The job has been completed with warnings.")
  CompletedWithWarnings: "CompletedWithWarnings",

  @doc("The job has failed.")
  Failed: "Failed",

  @doc("The job skipped for the resource (resource not qualified or not applicable).")
  Skipped: "Skipped",

  @doc("The job is in the process of being cancelled.")
  Cancelling: "Cancelling",

  @doc("The job has been cancelled.")
  Cancelled: "Cancelled",

  @doc("The job is currently paused.")
  Paused: "Paused",

  string,
}

@doc("Job TriggeredBy")
union JobTriggeredBy {
  @doc("Triggered by the system.")
  System: "System",

  @doc("Triggered by the user.")
  User: "User",

  string,
}

@added(Versions.v2026_03_01_preview)
@doc("The type of user comment.")
union CommentType {
  @added(Versions.v2026_03_01_preview)
  @doc("A general description comment.")
  Description: "Description",

  @added(Versions.v2026_03_01_preview)
  @doc("A comment indicating the reason for resuming a job.")
  ResumeReason: "ResumeReason",

  string,
}

@doc("Job User's Comment.")
model JobUserComment {
  @added(Versions.v2026_03_01_preview)
  @doc("The type of the user comment.")
  @visibility(Lifecycle.Read)
  commentType?: CommentType;

  @doc("The time of user comment.")
  @visibility(Lifecycle.Read)
  commentTime?: utcDateTime;

  @doc("User Comment")
  @visibility(Lifecycle.Read)
  comments?: string;
}

@doc("Job task details.")
model JobTaskDetail {
  ...JobExecutionDetails;

  @doc("Identifier of the task.")
  @visibility(Lifecycle.Read)
  taskId?: string;

  @doc("Friendly name of the task.")
  @visibility(Lifecycle.Read)
  taskName?: string;

  @doc("Identifiers of linked jobs to this task.")
  @visibility(Lifecycle.Read)
  linkedJobIds?: armResourceIdentifier[];

  @identifiers(#[])
  @doc("User Comments.")
  @visibility(Lifecycle.Read)
  userComments?: JobUserComment[];

  @identifiers(#[])
  @doc("List of sub-tasks associated with this job.")
  @visibility(Lifecycle.Read)
  subTasksList?: JobTaskDetail[];

  @added(Versions.v2026_03_01_preview)
  @identifiers(#[])
  @doc("Retry details of the task.")
  @visibility(Lifecycle.Read)
  retryDetails?: JobRetryDetails[];
}

@doc("Additional information for job.")
model JobExtendedInfo {
  @identifiers(#[])
  @doc("List of tasks associated with this job.")
  @visibility(Lifecycle.Read)
  tasksList?: JobTaskDetail[];

  @doc("Non localized error message on job execution.")
  @visibility(Lifecycle.Read)
  dynamicErrorMessage?: string;

  @added(Versions.v2026_12_31_preview)
  @identifiers(#["name"])
  @doc("Additional job details as name-value pairs. The service can add new names without an API version change; clients should ignore unrecognized names.")
  @visibility(Lifecycle.Read)
  additionalDetails?: JobAdditionalDetail[];
}

@added(Versions.v2026_12_31_preview)
@doc("A name-value pair that provides an additional job detail.")
model JobAdditionalDetail {
  @doc("The name of the job detail.")
  name: string;

  @doc("The value of the job detail.")
  value: string;
}

@doc("Job Error information.")
model JobErrorInfo {
  @doc("A code representing the error.")
  @visibility(Lifecycle.Read)
  errorCode?: string;

  @doc("A detailed message explaining the error.")
  @visibility(Lifecycle.Read)
  errorMessage?: string;

  @doc("A list of recommendations to resolve the error.")
  @visibility(Lifecycle.Read)
  recommendations?: string[];

  @added(Versions.v2026_12_30_preview)
  @doc("Structured child errors that provide additional details about this error. Each child can contain further errors.")
  @visibility(Lifecycle.Read)
  @identifiers(#[])
  additionalErrorDetails?: JobErrorInfo[];
}

@doc("Job Retry Details.")
model JobRetryDetails {
  ...JobExecutionDetails;

  @doc("The retry attempt number of the job.")
  retryAttempt: int32;

  @added(Versions.v2026_03_01_preview)
  @identifiers(#[])
  @doc("User Comments.")
  @visibility(Lifecycle.Read)
  userComments?: JobUserComment[];
}

@doc("Job Execution Details.")
model JobExecutionDetails {
  @doc("The current status of the job execution.")
  @visibility(Lifecycle.Read)
  status?: JobStatus;

  @doc("The start time of the job execution.")
  @visibility(Lifecycle.Read)
  startTime?: utcDateTime;

  @doc("The end time of the job execution.")
  @visibility(Lifecycle.Read)
  endTime?: utcDateTime;

  @doc("The time elapsed during the execution of this job.")
  @visibility(Lifecycle.Read)
  duration?: duration;

  @doc("Details of any errors that occurred during the execution of this job.")
  errorDetails?: JobErrorInfo;
}

// Define the main model
@doc("Definition of a job, including its type, status, timing, and additional details.")
model BaseJobProperties {
  ...JobExecutionDetails;

  @doc("The resource for which this job was created. This is typically the resource that the job is intended to manage or operate on.")
  @visibility(Lifecycle.Read)
  resourceId?: armResourceIdentifier;

  @doc("The operation that this job is intended to perform.")
  @visibility(Lifecycle.Read)
  operation?: string;

  @identifiers(#[])
  @doc("Details of any retries that have been attempted for this job.")
  retryDetails?: JobRetryDetails[];

  @doc("Additional information about the job.")
  jobExtendedInfo?: JobExtendedInfo;

  @identifiers(#[])
  @doc("User Comments.")
  @visibility(Lifecycle.Read)
  userComments?: JobUserComment[];
}

// Define the main model
@doc("Definition of a job, including its type, status, timing, and additional details.")
@discriminator("jobType")
model JobProperties {
  ...BaseJobProperties;

  @doc("The type of job.")
  @visibility(Lifecycle.Read)
  jobType?: JobType;

  @added(Versions.v2026_03_01_preview)
  @doc("Execution configurations for the job.")
  @visibility(Lifecycle.Read)
  executionConfigurations?: ExecutionConfigurations;

  @doc("Indicates whether the job was triggered by the system or a user.")
  @visibility(Lifecycle.Read)
  triggeredBy?: JobTriggeredBy;
}
