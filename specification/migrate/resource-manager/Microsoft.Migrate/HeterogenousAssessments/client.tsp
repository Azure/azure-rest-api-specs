import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.Migrate;

@@clientName(
  AssessmentSizingCriterion,
  "HeterogeneousAssessmentSizingCriterion",
  "csharp"
);
@@clientName(AssessmentStatus, "HeterogeneousAssessmentStatus", "csharp");
@@clientName(MigrationType, "HeterogeneousAssessmentMigrationType", "csharp");
@@clientName(
  MigrationPlatform,
  "HeterogeneousAssessmentMigrationPlatform",
  "csharp"
);
@@clientName(SummaryType, "HeterogeneousAssessmentSummaryType", "csharp");
@@clientName(
  HeterogeneousAssessmentSummaryProperties.savingComponent,
  "savingComponents",
  "csharp"
);
@@alternateType(
  HeterogeneousAssessmentProperties.assessmentArmIds,
  Azure.Core.armResourceIdentifier[],
  "csharp"
);
@@alternateType(
  HeterogeneousAssessmentProperties.azureLocation,
  Azure.Core.azureLocation,
  "csharp"
);
