import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.Migrate;

@@clientName(Linkages.armId, "ARMID", "go");

@@clientName(
  Microsoft.Migrate,
  "MigrateContainerAppsAssessmentsMgmtClient",
  "python"
);

@@clientName(DownloadUrl.assessmentReportUrl, "assessmentReportUri", "csharp");
@@clientName(
  ContainerAppsAssessmentOperations.downloadUrl,
  "getReportDownloadUri",
  "csharp"
);
@@clientName(
  ContainerAppsAssessmentOptions,
  "ContainerAppsAssessmentConfig",
  "csharp"
);
@@clientName(
  ContainerAppsAssessmentOptionsOutboundEdgeGroup.licensingProgram,
  "licensingPrograms",
  "csharp"
);
@@clientName(
  ContainerAppsAssessmentOptionsOutboundEdgeGroup.sku,
  "skus",
  "csharp"
);

@@clientName(
  ContainerAppsOptionsOperations,
  "ContainerAppsOptionsOperations",
  "autorest"
);
@@clientName(
  ContainerAppsAssessmentOperations,
  "ContainerAppsAssessmentOperations",
  "autorest"
);
@@clientName(
  ContainerAppsManagedEnvironmentOperations,
  "ContainerAppsManagedEnvironmentOperations",
  "autorest"
);
@@clientName(
  ContainerAppsCostDetailOperations,
  "ContainerAppsCostDetailOperations",
  "autorest"
);
@@clientName(
  ContainerAppsSummaryOperations,
  "ContainerAppsSummaryOperations",
  "autorest"
);

// C# assessment contracts must be unambiguous before the first package release.
@@clientName(
  AssessmentSizingCriterion,
  "ContainerAppsAssessmentSizingCriterion",
  "csharp"
);
@@clientName(
  PerformanceData,
  "ContainerAppsAssessmentPerformanceConfiguration",
  "csharp"
);
@@clientName(
  AssessmentSettings.performanceData,
  "performanceConfiguration",
  "csharp"
);
@@clientName(
  ContainerAppsAssessmentSettings.performanceData,
  "performanceConfiguration",
  "csharp"
);
@@clientName(
  PerformanceData.perfDataStartTime,
  "performanceDataStartsOn",
  "csharp"
);
@@clientName(
  PerformanceData.perfDataEndTime,
  "performanceDataEndsOn",
  "csharp"
);
@@clientName(ComputeResource, "ContainerAppsComputeRequirements", "csharp");
@@clientName(Scope, "ContainerAppsAssessmentScope", "csharp");
@@clientName(ScopeType, "ContainerAppsAssessmentScopeType", "csharp");
@@clientName(
  BillingSettings,
  "ContainerAppsAssessmentBillingSettings",
  "csharp"
);
@@clientName(
  CloudSuitabilityCommon,
  "ContainerAppsAssessmentReadiness",
  "csharp"
);
@@clientName(
  Configuration,
  "ContainerAppsAssessmentRecommendationConfiguration",
  "csharp"
);
@@clientName(CostDetailsCommon, "ContainerAppsAssessmentCostDetails", "csharp");
@@clientName(CostType, "ContainerAppsAssessmentCostType", "csharp");
@@clientName(
  DownloadUrl,
  "ContainerAppsAssessmentReportDownloadResult",
  "csharp"
);
@@clientName(
  EnvironmentType,
  "ContainerAppsAssessmentEnvironmentType",
  "csharp"
);
@@clientName(
  Microsoft.Migrate.LicensingProgram,
  "ContainerAppsAssessmentLicensingProgram",
  "csharp"
);
@@clientName(LinkageKind, "ContainerAppsAssessmentLinkageKind", "csharp");
@@clientName(Linkages, "ContainerAppsAssessmentLinkage", "csharp");
@@clientName(LinkageType, "ContainerAppsAssessmentLinkageType", "csharp");
@@clientName(
  ManagementDetails,
  "ContainerAppsAssessmentManagementDetails",
  "csharp"
);
@@clientName(ManagementDetails.readinessSummary, "readinessCounts", "csharp");
@@clientName(MigrationDetails.readinessSummary, "readinessCounts", "csharp");
@@clientName(
  MoreInformation,
  "ContainerAppsAssessmentInformationLink",
  "csharp"
);
@@clientName(MigrationIssues.moreInformation, "informationLinks", "csharp");
@@clientName(Percentile, "ContainerAppsAssessmentPercentile", "csharp");
@@clientName(
  ProvisioningState,
  "ContainerAppsAssessmentProvisioningState",
  "csharp"
);
@@clientName(
  RecommendationResult,
  "ContainerAppsAssessmentRecommendationResult",
  "csharp"
);
@@clientName(Recommendations.totalCost, "totalCosts", "csharp");
@@clientName(
  SavingsDetailsCommon,
  "ContainerAppsAssessmentSavingsDetails",
  "csharp"
);
@@clientName(
  SavingsSettings,
  "ContainerAppsAssessmentSavingsSettings",
  "csharp"
);
@@clientName(SavingsType, "ContainerAppsAssessmentSavingsType", "csharp");
@@clientName(SavingsOptions, "ContainerAppsAssessmentSavingsOption", "csharp");
@@clientName(SavingsSettings.savingsOptions, "savingsOption", "csharp");
@@clientName(CostDetailsCommon.savingOptions, "savingsOption", "csharp");
@@clientName(SavingsDetailsCommon.savingOptions, "savingsOption", "csharp");
@@clientName(CostDetailsCommon.costDetail, "costAmounts", "csharp");
@@clientName(SavingsDetailsCommon.savingsDetail, "savingsAmounts", "csharp");
@@clientName(SkuDetails, "ContainerAppsAssessmentSkuDetails", "csharp");
@@clientName(SkuDetails.totalCost, "totalCosts", "csharp");
@@clientName(SkuKind, "ContainerAppsAssessmentSkuKind", "csharp");
@@clientName(SkuType, "ContainerAppsAssessmentSkuType", "csharp");
@@clientName(SourceDetails, "ContainerAppsAssessmentSourceDetails", "csharp");
@@clientName(StrategyType, "ContainerAppsAssessmentStrategyType", "csharp");
@@clientName(SummaryType, "ContainerAppsAssessmentSummaryType", "csharp");
@@clientName(TargetDetails, "ContainerAppsAssessmentTargetDetails", "csharp");
@@clientName(
  TargetSourcePair,
  "ContainerAppsAssessmentTargetSourceMapping",
  "csharp"
);
@@clientName(TargetSourcePair.sourceRef, "source", "csharp");
@@clientName(TargetSourcePair.targetRef, "target", "csharp");
@@clientName(
  ContainerAppsSummaryProperties.targetSourceMapping,
  "targetSourceMappings",
  "csharp"
);
@@clientName(TimeRange, "ContainerAppsAssessmentTimeRange", "csharp");
@@clientName(
  ContainerAppsCostDetailOperations.listByParent,
  "getContainerAppsCostDetails",
  "csharp"
);

// Keep service JSON names and values while exposing the corresponding .NET value types.
@@alternateType(
  ContainerApp.containerAppId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  ContainerAppsCostDetailProperties.containerAppId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(Linkages.armId, Azure.Core.armResourceIdentifier, "csharp");
@@alternateType(
  Scope.serverGroupId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(DownloadUrl.assessmentReportUrl, TypeSpec.url, "csharp");
@@alternateType(MoreInformation.url, TypeSpec.url, "csharp");
@@alternateType(
  AssessmentSettings.azureLocation,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  ContainerAppsAssessmentSettings.azureLocation,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  ContainerAppEnvironment.region,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  ContainerAppsManagedEnvironmentProperties.region,
  Azure.Core.azureLocation,
  "csharp"
);

@@clientName(StrategyType.PaaSPreferred, "PaasPreferred", "csharp");
@@clientName(MigrationPlatform.IaaS, "Iaas", "csharp");
@@clientName(MigrationPlatform.PaaS, "Paas", "csharp");
@@clientName(MigrationPlatform.SaaS, "Saas", "csharp");
@@clientName(AssessmentSource.IIS, "Iis", "csharp");
@@clientName(WebServerType.IIS, "Iis", "csharp");
@@clientName(AssessmentSource.SAPInstance, "SapInstance", "csharp");
@@clientName(AssessmentSource.MySQLServer, "MySqlServer", "csharp");
@@clientName(AzureTarget.AKS, "Aks", "csharp");
@@clientName(AzureTarget.SAPAzureInstance, "SapAzureInstance", "csharp");
@@clientName(AzureTarget.MySQLAzureFlexServer, "MySqlFlexibleServer", "csharp");
@@clientName(AzureTarget.AzureSQLVM, "AzureSqlVm", "csharp");
@@clientName(AzureTarget.AzureVM, "AzureVm", "csharp");
@@clientName(AzureTarget.OracleIaasVM, "OracleIaasVm", "csharp");
@@clientName(AzureTarget.SqlMI, "SqlManagedInstance", "csharp");
@@clientName(AzureTarget.FlexServerPG, "PostgreSqlFlexibleServer", "csharp");
@@clientName(Microsoft.Migrate.LicensingProgram.MCA, "Mca", "csharp");
// cspell:ignore Scom
@@clientName(
  AzureManagementOfferingType.SCOMMI,
  "ScomManagedInstance",
  "csharp"
);
@@clientName(AzureManagementOfferingType.AUM, "AzureUpdateManager", "csharp");
@@clientName(AzureManagementOfferingType.AzMon, "AzureMonitor", "csharp");
@@clientName(AzureCurrency.USD, "Usd", "csharp");
@@clientName(AzureCurrency.DKK, "Dkk", "csharp");
@@clientName(AzureCurrency.CAD, "Cad", "csharp");
@@clientName(AzureCurrency.IDR, "Idr", "csharp");
@@clientName(AzureCurrency.JPY, "Jpy", "csharp");
@@clientName(AzureCurrency.KRW, "Krw", "csharp");
@@clientName(AzureCurrency.NZD, "Nzd", "csharp");
@@clientName(AzureCurrency.NOK, "Nok", "csharp");
@@clientName(AzureCurrency.RUB, "Rub", "csharp");
@@clientName(AzureCurrency.SAR, "Sar", "csharp");
@@clientName(AzureCurrency.ZAR, "Zar", "csharp");
@@clientName(AzureCurrency.SEK, "Sek", "csharp");
@@clientName(AzureCurrency.TRY, "Try", "csharp");
@@clientName(AzureCurrency.GBP, "Gbp", "csharp");
@@clientName(AzureCurrency.MXN, "Mxn", "csharp");
@@clientName(AzureCurrency.MYR, "Myr", "csharp");
@@clientName(AzureCurrency.INR, "Inr", "csharp");
@@clientName(AzureCurrency.HKD, "Hkd", "csharp");
@@clientName(AzureCurrency.BRL, "Brl", "csharp");
@@clientName(AzureCurrency.TWD, "Twd", "csharp");
@@clientName(AzureCurrency.EUR, "Eur", "csharp");
@@clientName(AzureCurrency.CHF, "Chf", "csharp");
@@clientName(AzureCurrency.ARS, "Ars", "csharp");
@@clientName(AzureCurrency.AUD, "Aud", "csharp");
@@clientName(AzureCurrency.CNY, "Cny", "csharp");

@@clientName(
  Microsoft.Migrate,
  "MigrateContainerAppsAssessmentsManagementClient",
  "javascript"
);
