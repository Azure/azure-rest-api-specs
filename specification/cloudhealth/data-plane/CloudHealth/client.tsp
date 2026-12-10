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
  "CloudHealthDataPlaneClient",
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

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.HealthState,
  "CloudHealthState",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.AggregationType,
  "CloudHealthAggregationType",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.AggregationUnit,
  "CloudHealthAggregationUnit",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.DataAnnotation,
  "CloudHealthAnnotation",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.ThresholdRule,
  "HealthReportThresholdRule",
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
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityDiagnosticAggregationConfiguration.ignoreUnknown,
  "ShouldIgnoreUnknown",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityHealthObjectiveAnalysis.timestamp,
  "ObjectiveResolvedOn",
  "csharp"
);

@@clientDoc(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.EntityHealthObjectiveAnalysis.timestamp,
  "This identifies the effective time of the configuration used to resolve the health objective, not the analysis window's end or an analysis-completion time.",
  DocumentationMode.append,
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
