import "../../Common/ArmModels/AzureResourceProperties.tsp";
import "../../Common/ArmModels/MigrateProject.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

namespace Microsoft.Migrate;

@added(ApiVersions.v2026_08_01_preview)
@doc("Migration runbook resource.")
@parentResource(MigrateProject)
model Runbook is ProxyResource<RunbookProperties> {
  @doc("Runbook ARM name")
  @key("runbookName")
  @segment("runbooks")
  @path
  @pattern("^[a-zA-Z0-9](?:[a-zA-Z0-9._-]{0,258}[a-zA-Z0-9])?$")
  name: string;

  ...EntityTagProperty;
}

@added(ApiVersions.v2026_08_01_preview)
@doc("Runbook properties.")
model RunbookProperties is AzureResourceProperties {
  @doc("The scope the runbook applies to.")
  scope: RunbookScope;

  @doc("Resource id of the stored runbook artifact.")
  @visibility(Lifecycle.Read)
  artifactId?: armResourceIdentifier;

  @doc("The current state of the runbook.")
  @visibility(Lifecycle.Read)
  state?: string;

  @doc("Description of the runbook.")
  @maxLength(256)
  description?: string;
}

@added(ApiVersions.v2026_08_01_preview)
@doc("The scope of a runbook.")
model RunbookScope {
  @doc("The type of the runbook scope.")
  scopeType: RunbookScopeType;
}

@added(ApiVersions.v2026_08_01_preview)
@doc("The type of the runbook scope.")
union RunbookScopeType {
  @doc("The runbook applies to a wave.")
  Wave: "Wave",

  string,
}

@added(ApiVersions.v2026_08_01_preview)
@doc("The reference of a runbook step definition.")
union RunbookStepRef {
  @doc("A manual step.")
  `common.manual`: "common.manual",

  @doc("A step that waits for approval.")
  `common.approval`: "common.approval",

  @doc("A script step.")
  `common.script`: "common.script",

  string,
}

@added(ApiVersions.v2026_08_01_preview)
@doc("What a step dependency waits for.")
union RunbookDependencyWaitFor {
  @doc("Wait for a step to complete.")
  Step: "Step",

  @doc("Wait for specific entities to complete the step.")
  Entity: "Entity",

  @doc("Wait for the mapped entities to complete the step.")
  MappedEntities: "MappedEntities",

  string,
}

@added(ApiVersions.v2026_08_01_preview)
@doc("A dependency of a runbook step.")
model RunbookStepDependency {
  @doc("What the step waits for.")
  waitFor: RunbookDependencyWaitFor;

  @doc("The identifier of the step that is depended on.")
  stepId: string;

  @doc("The entity pairs, where a dependent entity waits for another entity.")
  @identifiers(#[])
  entityPairs?: RunbookEntityPair[];
}

@added(ApiVersions.v2026_08_01_preview)
@doc("A pair of entities where one entity waits for another.")
model RunbookEntityPair {
  @doc("The entity that waits.")
  dependentEntity: string;

  @doc("The entity that is waited for.")
  waitsFor: string;
}

@added(ApiVersions.v2026_08_01_preview)
@doc("Request body for adding a step to a runbook.")
model AddRunbookStepRequest {
  @doc("The step definition reference.")
  stepRef: RunbookStepRef;

  @doc("The identifier of the workstream the step is added to.")
  workstreamId: string;

  @doc("The display name of the step.")
  @maxLength(64)
  displayName: string;

  @doc("The description of the step.")
  @maxLength(256)
  description?: string;

  @doc("The dependencies of the step.")
  @identifiers(#[])
  dependsOn?: RunbookStepDependency[];
}

@added(ApiVersions.v2026_08_01_preview)
@doc("Request body for updating a step of a runbook.")
model UpdateRunbookStepRequest {
  @doc("The identifier of the step to update.")
  stepId: string;

  @doc("The display name of the step.")
  @maxLength(64)
  displayName?: string;

  @doc("The description of the step.")
  @maxLength(256)
  description?: string;

  @doc("The dependencies of the step.")
  @identifiers(#[])
  dependsOn?: RunbookStepDependency[];
}

@added(ApiVersions.v2026_08_01_preview)
@doc("Request body for deleting a step from a runbook.")
model DeleteRunbookStepRequest {
  @doc("The identifier of the step to delete.")
  stepId: string;
}

@added(ApiVersions.v2026_08_01_preview)
@doc("Request body for splitting steps of a workstream into a new workstream.")
model SplitRunbookWorkstreamRequest {
  @doc("The identifier of the workstream to split.")
  sourceWorkstreamId: string;

  @doc("The identifiers of the steps moved to the new workstream.")
  stepIds: string[];

  @doc("The display name of the new workstream.")
  @maxLength(64)
  displayName: string;
}

@added(ApiVersions.v2026_08_01_preview)
@doc("Request body for merging workstreams of a runbook.")
model MergeRunbookWorkstreamsRequest {
  @doc("The identifiers of the workstreams to merge.")
  workstreamIds: string[];

  @doc("The display name of the merged workstream.")
  @maxLength(64)
  displayName: string;
}

@added(ApiVersions.v2026_08_01_preview)
@doc("The download mode of runbook content.")
union RunbookDownloadMode {
  @doc("Download a directory.")
  Directory: "Directory",

  @doc("Download a single file.")
  File: "File",

  string,
}

@added(ApiVersions.v2026_08_01_preview)
@doc("Request body for generating a download URL.")
model GenerateDownloadUrlRequest {
  @doc("The download mode.")
  mode: RunbookDownloadMode;
}

@added(ApiVersions.v2026_08_01_preview)
@doc("Response of generating a download URL.")
model GenerateDownloadUrlResponse {
  @doc("The download mode.")
  mode: RunbookDownloadMode;

  @doc("The name of the artifact.")
  artifactName: string;

  @doc("The path of the content.")
  path: string;

  @doc("The download URL.")
  @secret
  @visibility(Lifecycle.Read)
  downloadUrl: string;

  @doc("The expiry timestamp (UTC) of the URL.")
  expiresAt: utcDateTime;
}

@added(ApiVersions.v2026_08_01_preview)
@doc("Request body for generating an upload URL.")
model GenerateUploadUrlRequest {
  @doc("The path to upload the content to.")
  path: string;
}

@added(ApiVersions.v2026_08_01_preview)
@doc("Response of generating an upload URL.")
model GenerateUploadUrlResponse {
  @doc("The path the content is uploaded to.")
  path: string;

  @doc("The upload URL.")
  @secret
  @visibility(Lifecycle.Read)
  uploadUrl: string;

  @doc("The expiry timestamp (UTC) of the URL.")
  expiresAt: utcDateTime;
}
