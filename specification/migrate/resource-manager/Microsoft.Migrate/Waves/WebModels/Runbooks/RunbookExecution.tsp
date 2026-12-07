import "../../Common/ArmModels/AzureResourceProperties.tsp";
import "./Runbook.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

namespace Microsoft.Migrate;

@added(ApiVersions.v2026_08_01_preview)
@doc("Runbook execution resource.")
@parentResource(Runbook)
model RunbookExecution is ProxyResource<RunbookExecutionProperties> {
  @doc("Runbook execution ARM name")
  @key("runbookExecutionName")
  @segment("executions")
  @path
  @pattern("^[a-zA-Z0-9](?:[a-zA-Z0-9._-]{0,258}[a-zA-Z0-9])?$")
  name: string;

  ...EntityTagProperty;
}

@added(ApiVersions.v2026_08_01_preview)
@doc("Runbook execution properties.")
model RunbookExecutionProperties is AzureResourceProperties {
  @doc("The version identifier of the runbook artifact being executed.")
  @visibility(Lifecycle.Read)
  runbookArtifactVersionId?: string;

  @doc("Resource id of the stored execution artifact.")
  @visibility(Lifecycle.Read)
  executionArtifactId?: armResourceIdentifier;

  @doc("The status of the execution.")
  status?: string;

  @doc("The start time of the execution.")
  @visibility(Lifecycle.Read)
  startTime?: utcDateTime;

  @doc("The end time of the execution.")
  @visibility(Lifecycle.Read)
  endTime?: utcDateTime;
}

@added(ApiVersions.v2026_08_01_preview)
@doc("The updatable properties of a runbook execution.")
model RunbookExecutionUpdate {
  @doc("The properties to update.")
  properties?: RunbookExecutionUpdateProperties;
}

@added(ApiVersions.v2026_08_01_preview)
@doc("The updatable properties of a runbook execution.")
model RunbookExecutionUpdateProperties {
  @doc("The status of the execution.")
  status?: string;
}

@added(ApiVersions.v2026_08_01_preview)
@doc("The action to perform on a runbook execution.")
union RunbookExecutionAction {
  @doc("Start the execution.")
  Start: "Start",

  @doc("Pause the execution.")
  Pause: "Pause",

  @doc("Resume the execution.")
  Resume: "Resume",

  @doc("Cancel the execution.")
  Cancel: "Cancel",

  @doc("Retry the execution.")
  Retry: "Retry",

  @doc("Complete the execution.")
  Complete: "Complete",

  @doc("Approve the execution.")
  Approve: "Approve",

  string,
}

@added(ApiVersions.v2026_08_01_preview)
@doc("Request body for an action on a runbook execution or one of its steps.")
model RunbookExecutionActionRequest {
  @doc("The action to perform.")
  action: RunbookExecutionAction;

  @doc("A comment for the action.")
  @maxLength(256)
  comment?: string;

  @doc("The identifier of the target of the action.")
  targetId?: string;

  @doc("The entities the action applies to.")
  entities?: string[];
}
