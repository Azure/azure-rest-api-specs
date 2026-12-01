// --------------------------------------------------------------------------------------------
// Copyright (c) Microsoft Corporation. All rights reserved.
// Licensed under the MIT License. See License.txt in the project root for license information.
// --------------------------------------------------------------------------------------------

import "./common.tsp";

import "./models.tsp";
import "./models-items.tsp";

using TypeSpec.Rest;
using TypeSpec.Versioning;

namespace Quantum.Workspace;

/** The type of the job. */
union JobType {
  string,

  /** Unknown job type. */
  Unknown: "Unknown",

  /** Quantum Computing job type. */
  QuantumComputing: "QuantumComputing",

  /** Optimization job type. */
  Optimization: "Optimization",
}

/** The status of the job. */
union JobStatus {
  string,

  /** The job has been queued. */
  Queued: "Queued",

  /** The job is waiting in the queue to be executed. */
  Waiting: "Waiting",

  /** The job is being executed. */
  Executing: "Executing",

  /** Cancellation of the job has been requested. */
  CancellationRequested: "CancellationRequested",

  /** The job is in the process of being cancelled. */
  Cancelling: "Cancelling",

  /** The job is in the process of being finished. */
  Finishing: "Finishing",

  /** The job completed. */
  Completed: "Completed",

  /** The job completed with success. */
  Succeeded: "Succeeded",

  /** The job completed with failure. */
  Failed: "Failed",

  /** The job was cancelled. */
  Cancelled: "Cancelled",
}

/** Quantum computing data. */
model QuantumComputingData {
  /** The number of quantum computing items in the job. */
  @visibility(Lifecycle.Read)
  count: int64;
}

/** A job to be run in the workspace. */
@resource("jobs")
@parentResource(Quantum.Workspace.QuantumWorkspace)
model JobDetails extends ItemDetails {
  /** Id of the job. */
  #suppress "@azure-tools/typespec-azure-core/key-visibility-required" "False-positive"
  @key("jobId")
  @visibility(Lifecycle.Read)
  id: WorkspaceItemId;

  /** Type of the Quantum Workspace item is Job. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  itemType: ItemType.Job;

  /** The type of job. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  jobType?: JobType;

  /** The ID of the session that the job is part of. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  sessionId?: string;

  /** The blob container SAS uri, the container is used to host job data. */
  @removed(QuantumWorkspaceAPIVersion.v2026_11_01_preview)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  containerUri: string;

  /** The input blob URI, if specified, it will override the default input blob in the container. */
  @removed(QuantumWorkspaceAPIVersion.v2026_11_01_preview)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  inputDataUri?: string;

  /** A reference to the job's input artifact. Use its id as the path parameter when retrieving the artifact. */
  @added(QuantumWorkspaceAPIVersion.v2026_11_01_preview)
  @visibility(Lifecycle.Read)
  inputArtifact?: JobArtifact;

  /** The format of the input data. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  inputDataFormat?: string;

  /** The status of the job. */
  @visibility(Lifecycle.Read)
  status?: JobStatus;

  /** The job metadata. Metadata provides client the ability to store client-specific information */
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  metadata?: {};

  /** The time when a job was successfully cancelled. */
  @visibility(Lifecycle.Read)
  cancellationTime?: utcDateTime;

  /** Quantum computing data. */
  @visibility(Lifecycle.Read)
  quantumComputingData?: QuantumComputingData;

  /** The input parameters for the job. JSON object used by the target solver. It is expected that the size of this object is small and only used to specify parameters for the execution target, not the input data. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  inputParams?: {};

  /** The output blob uri. When a job finishes successfully, results will be uploaded to this blob. */
  @removed(QuantumWorkspaceAPIVersion.v2026_11_01_preview)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  outputDataUri?: string;

  /** A reference to the job's output artifact. Use its id as the path parameter when retrieving the artifact. */
  @added(QuantumWorkspaceAPIVersion.v2026_11_01_preview)
  @visibility(Lifecycle.Read)
  outputArtifact?: JobArtifact;

  /** The format of the output data. */
  @visibility(Lifecycle.Read, Lifecycle.Create)
  outputDataFormat?: string;
}

/** Options for updating a job. */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@parentResource(Quantum.Workspace.QuantumWorkspace)
@resource("jobs")
model JobUpdateOptions {
  /** Id of the job. */
  #suppress "@azure-tools/typespec-azure-core/key-visibility-required" "False-positive"
  @key("jobId")
  @visibility(Lifecycle.Read)
  id: WorkspaceItemId;

  /** Priority of job. */
  @visibility(Lifecycle.Update)
  priority?: Priority;

  /** The name of the job. */
  @visibility(Lifecycle.Read, Lifecycle.Update)
  name?: string;

  /** List of user-supplied tags associated with the job. */
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  tags?: string[];
}

/** Response returned when a job update succeeds. */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model JobUpdateResponse {
  /** The name of the job. */
  name: string;

  /** Priority of job. */
  priority?: Priority;

  /** List of user-supplied tags associated with the job. */
  tags: string[];
}
