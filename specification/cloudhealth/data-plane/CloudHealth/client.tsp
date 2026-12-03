import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;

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
