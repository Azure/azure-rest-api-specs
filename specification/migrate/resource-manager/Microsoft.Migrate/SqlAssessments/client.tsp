import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.Migrate;

// cspell:ignore Recieved Cluter

@@clientName(AssessmentDetails, "SqlAssessmentDetails", "csharp");
@@clientName(AssessmentSource, "SqlAssessmentSource", "csharp");
@@clientName(AssessmentStatus, "SqlAssessmentStatus", "csharp");
@@clientName(AzureCurrency, "SqlAssessmentCurrency", "csharp");
@@clientName(AzureLocation, "SqlAssessmentLocation", "csharp");
@@clientName(AzureOffer, "SqlAssessmentOffer", "csharp");
@@clientName(AzureTarget, "SqlAssessmentTarget", "csharp");
@@clientName(MigrateWorkloadType, "SqlAssessmentWorkloadType", "csharp");
@@clientName(MigrationDetails, "SqlAssessmentMigrationDetails", "csharp");
@@clientName(MigrationIssues, "SqlMigrationIssue", "csharp");
@@clientName(MigrationIssuesCategory, "SqlMigrationIssueCategory", "csharp");
@@clientName(MigrationPlatform, "SqlAssessmentMigrationPlatform", "csharp");
@@clientName(MigrationType, "SqlAssessmentMigrationType", "csharp");
@@clientName(
  AzureManagementOfferingType,
  "SqlAssessmentManagementOfferingType",
  "csharp"
);
@@clientName(
  PerformanceData,
  "SqlAssessmentPerformanceConfiguration",
  "csharp"
);

@@alternateType(DownloadUrl.assessmentReportUrl, TypeSpec.url, "csharp");
@@alternateType(MoreInformation.url, TypeSpec.url, "csharp");
@@alternateType(Linkages.armId, Azure.Core.armResourceIdentifier, "csharp");
@@alternateType(
  Scope.serverGroupId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  SqlAssessmentV3Properties.fallbackMachineAssessmentArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  SqlAvailabilityGroupDataOverview.sqlAvailabilityGroupSdsArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  SqlEntityRecommendations.fallbackMachineAssessmentArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  AssessmentSettings.azureLocation,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  SqlAssessmentSettings.azureLocation,
  Azure.Core.azureLocation,
  "csharp"
);

@@clientName(
  AssessedNetworkAdaptersV3.megabytesPerSecondRecieved,
  "megabytesPerSecondReceived",
  "csharp"
);
@@clientName(
  AssessedSqlNetworkAdaptersV3.megabytesPerSecondRecieved,
  "megabytesPerSecondReceived",
  "csharp"
);
@@clientName(
  SqlMigrationGuidelineCategory.FailoverCluterInstanceGuideLine,
  "FailoverClusterInstanceGuideline",
  "csharp"
);
