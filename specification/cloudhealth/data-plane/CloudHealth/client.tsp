import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";
import "@typespec/http";

using Azure.ClientGenerator.Core;
using Azure.ClientGenerator.Core.Legacy;

namespace CloudHealthClientCustomizations;

/** C# method parameters whose client projections differ from the service contract. */
model ClientParameters {
  @doc("Lookback periods measured back from `endAt`. Each must be a unique, positive fixed ISO 8601 duration whose window starts within the last 30 days.")
  @TypeSpec.Http.query
  @minItems(1)
  @maxItems(10)
  @alternateType(duration[], "csharp")
  lookbacks: string[];

  @doc("Health report payload. Must not exceed 32 KiB (32768 bytes).")
  @TypeSpec.Http.body
  @clientName("healthReport", "csharp")
  body: Microsoft.CloudHealth.HealthIntelligence.DataPlane.HealthReportPayload;
}

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.Model,
  "HealthModel",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.Entity,
  "HealthEntity",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane,
  "CloudHealthClient",
  "csharp"
);

@@clientLocation(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.Model.status,
  Microsoft.CloudHealth.HealthIntelligence.DataPlane,
  "csharp"
);

@@clientLocation(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.Entity.get,
  Microsoft.CloudHealth.HealthIntelligence.DataPlane,
  "csharp"
);

@@clientLocation(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.Entity.listDiagnosis,
  Microsoft.CloudHealth.HealthIntelligence.DataPlane,
  "csharp"
);

@@clientLocation(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityHealthAnalysis.getHealthAnalysis,
  Microsoft.CloudHealth.HealthIntelligence.DataPlane,
  "csharp"
);

@@clientLocation(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityHealthStateHistory.list,
  Microsoft.CloudHealth.HealthIntelligence.DataPlane,
  "csharp"
);

@@clientLocation(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityTransitionHistory.list,
  Microsoft.CloudHealth.HealthIntelligence.DataPlane,
  "csharp"
);

@@clientLocation(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.SignalHistory.list,
  Microsoft.CloudHealth.HealthIntelligence.DataPlane,
  "csharp"
);

@@clientLocation(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.DataAnnotations.list,
  Microsoft.CloudHealth.HealthIntelligence.DataPlane,
  "csharp"
);

@@clientLocation(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.HealthReportIngestion.ingestHealthReport,
  Microsoft.CloudHealth.HealthIntelligence.DataPlane,
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.Model.status,
  "GetStatus",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.Entity.get,
  "GetEntity",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.Entity.listDiagnosis,
  "GetEntityDiagnosis",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityHealthAnalysis.getHealthAnalysis,
  "GetHealthAnalysis",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityHealthStateHistory.list,
  "GetHealthStateHistory",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityTransitionHistory.list,
  "GetHealthStateTransitions",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.SignalHistory.list,
  "GetSignalHistory",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.DataAnnotations.list,
  "GetDataAnnotations",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.HealthReportIngestion.ingestHealthReport,
  "IngestHealthReport",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.QueryEchoResult,
  "HealthModelStatus",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.HealthReportPayload,
  "HealthReport",
  "csharp"
);

#suppress "experimental-feature" "Parameter replacement preserves the original operation's HTTP metadata."
@@override(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.HealthReportIngestion.ingestHealthReport,
  replaceParameter(
    Microsoft.CloudHealth.HealthIntelligence.DataPlane.HealthReportIngestion.ingestHealthReport,
    "body",
    ClientParameters.body
  ),
  "csharp"
);

#suppress "experimental-feature" "Parameter replacement preserves the original operation's HTTP metadata."
@@override(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityHealthAnalysis.getHealthAnalysis,
  replaceParameter(
    Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityHealthAnalysis.getHealthAnalysis,
    "lookbacks",
    ClientParameters.lookbacks
  ),
  "csharp"
);

// Expose the bounded analysis results as one C# page without changing other SDKs.
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Standard paging decorators have no language scope."
@@markAsPageable(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityHealthAnalysis.getHealthAnalysis,
  "csharp"
);

@@alternateType(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityDiagnosisFragment.azureResourceId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);

@@alternateType(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityDiagnosisDependencyEvidence.azureResourceId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityDiagnosisAggregationBound.inclusive,
  "IsInclusive",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityDiagnosisSignalHistory.truncated,
  "IsTruncated",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityHealthObjectiveAnalysis.timestamp,
  "ObjectiveAnalysisTimestamp",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.IngestHealthReportResult.accepted,
  "IsAccepted",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.QueryEchoResult.healthModelExists,
  "HasHealthModel",
  "csharp"
);
