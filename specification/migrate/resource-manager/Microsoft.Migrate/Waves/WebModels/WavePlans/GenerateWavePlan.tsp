import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "../Enums/Enums.tsp";
import "./WavePlanCommon.tsp";

using TypeSpec.Versioning;
using Azure.Core;

namespace Microsoft.Migrate;

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@doc("Data model of Download URL for wave recommendation report.")
@added(ApiVersions.v2025_12_01_preview)
model GenerateWavePlanRequest {
  @doc("ARM Id of the assessment for which the wave plan report is to be generated.")
  @typeChangedFrom(ApiVersions.v2026_09_01_preview, string)
  assessmentArmId?: armResourceIdentifier;

  @doc("Optional. Specify the migration path for which the wave plan report is to be generated. If not specified, the default will be used")
  migrationPath?: string;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@doc("Data model of Download URL for wave recommendation report.")
@added(ApiVersions.v2025_12_01_preview)
model GenerateWavePlanResponse {
  @removed(ApiVersions.v2026_06_01_preview)
  @doc("Hyperlink to download report.")
  @visibility(Lifecycle.Read)
  sasUri: string;

  @removed(ApiVersions.v2026_06_01_preview)
  @doc("Expiry date of download url.")
  @visibility(Lifecycle.Read)
  expirationTime: utcDateTime;

  @doc("The deterministic wave-plan resource name matching the persisted row's wavePlanName.")
  @added(ApiVersions.v2026_06_01_preview)
  @visibility(Lifecycle.Read)
  wavePlanName: string;

  @doc("The provisioning state of the persisted wave-plan row.")
  @added(ApiVersions.v2026_06_01_preview)
  @visibility(Lifecycle.Read)
  provisioningState: ProvisioningState;

  @doc("The plan source (SystemGenerated for all generated runs).")
  @added(ApiVersions.v2026_06_01_preview)
  @visibility(Lifecycle.Read)
  planSource: PlanSource;

  @doc("The assessment ARM ID this plan was generated for.")
  @added(ApiVersions.v2026_06_01_preview)
  @typeChangedFrom(ApiVersions.v2026_09_01_preview, string)
  @visibility(Lifecycle.Read)
  assessmentArmId: armResourceIdentifier;

  @doc("The canonical migration-path string this plan was generated for.")
  @added(ApiVersions.v2026_06_01_preview)
  @visibility(Lifecycle.Read)
  migrationPath: string;

  @doc("The Artifact Store identity (artifactId, versionId) this run's files are committed under, used to resolve time-bound download access.")
  @added(ApiVersions.v2026_06_01_preview)
  @visibility(Lifecycle.Read)
  artifactProperties: ArtifactProperties;

  @doc("The plan-level summary (number of waves, risk, confidence).")
  @added(ApiVersions.v2026_06_01_preview)
  @visibility(Lifecycle.Read)
  summary?: WavePlanSummary;
}
