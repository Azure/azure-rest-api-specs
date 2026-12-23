import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.Migrate;

// Both settings wrappers flatten an isolationRequired property into the same model.
@@clientName(
  AppSvcNativeSettings.isolationRequired,
  "nativeIsolationRequired",
  "csharp"
);
@@clientName(
  AppSvcContainerSettings.isolationRequired,
  "containerIsolationRequired",
  "csharp"
);

// Keep the first C# release distinct from the sibling assessment library.
@@clientName(AssessmentDetails, "WebAppAssessmentDetails", "csharp");
@@clientName(AssessmentSource, "WebAppAssessmentSource", "csharp");
@@clientName(AssessmentStatus, "WebAppAssessmentStatus", "csharp");
@@clientName(AzureCurrency, "WebAppAssessmentCurrency", "csharp");
@@clientName(
  AzureManagementOfferingType,
  "WebAppAssessmentManagementOfferingType",
  "csharp"
);
@@clientName(AzureOffer, "WebAppAssessmentAzureOffer", "csharp");
@@clientName(AzureTarget, "WebAppAssessmentAzureTarget", "csharp");
@@clientName(MigrateWorkloadType, "WebAppAssessmentWorkloadType", "csharp");
@@clientName(MigrationDetails, "WebAppAssessmentMigrationDetails", "csharp");
@@clientName(MigrationIssues, "WebAppAssessmentMigrationIssues", "csharp");
@@clientName(
  MigrationIssuesCategory,
  "WebAppAssessmentMigrationIssuesCategory",
  "csharp"
);
@@clientName(MigrationPlatform, "WebAppAssessmentMigrationPlatform", "csharp");
@@clientName(MigrationType, "WebAppAssessmentMigrationType", "csharp");
@@clientName(WebServerType, "WebAppAssessmentWebServerType", "csharp");
@@clientName(Configuration, "WebAppAssessmentConfiguration", "csharp");
@@clientName(Scope, "WebAppAssessmentScope", "csharp");
@@clientName(PerformanceData, "WebAppAssessmentPerformanceSettings", "csharp");
@@clientName(SavingsOptions, "WebAppAssessmentSavingsOption", "csharp");
@@clientName(
  WepAppGraphAssessmentOptions,
  "WebAppGraphAssessmentOptions",
  "csharp"
);
@@clientName(
  WepAppGraphAssessmentOptionsProperties,
  "WebAppGraphAssessmentOptionsProperties",
  "csharp"
);
@@clientName(
  WepAppAssessmentOptionsOutboundEdgeGroup,
  "WebAppAssessmentOptionsOutboundEdgeGroup",
  "csharp"
);

// Preserve the service's JSON names while using shared .NET value types.
@@alternateType(DownloadUrl.assessmentReportUrl, TypeSpec.url, "csharp");
@@alternateType(MoreInformation.url, TypeSpec.url, "csharp");
@@alternateType(Linkages.armId, Azure.Core.armResourceIdentifier, "csharp");
@@alternateType(
  Scope.serverGroupId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  WebAppAssessmentV3Properties.fallbackMachineAssessmentArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  AssessmentSettings.azureLocation,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  WebAppAssessmentSettings.azureLocation,
  Azure.Core.azureLocation,
  "csharp"
);
@@alternateType(
  AssessmentOptionsOutboundEdgeGroupBase.targetLocations,
  Azure.Core.azureLocation[],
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
@@clientName(AzureSecurityOfferingType.MDC, "Mdc", "csharp");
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
