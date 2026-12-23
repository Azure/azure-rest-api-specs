// cspell:ignore Scom
import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.Migrate;

@@clientName(AssessmentStatus, "WebAppCompoundAssessmentStatus", "csharp");
@@clientName(AssessmentSource, "WebAppCompoundAssessmentSource", "csharp");
@@clientName(AzureTarget, "WebAppCompoundAssessmentAzureTarget", "csharp");
@@clientName(
  AzureManagementOfferingType,
  "WebAppCompoundAssessmentAzureManagementOfferingType",
  "csharp"
);
@@clientName(
  MigrateWorkloadType,
  "WebAppCompoundAssessmentWorkloadType",
  "csharp"
);
@@clientName(
  MigrationDetails,
  "WebAppCompoundAssessmentMigrationDetails",
  "csharp"
);
@@clientName(
  MigrationPlatform,
  "WebAppCompoundAssessmentMigrationPlatform",
  "csharp"
);
@@clientName(MigrationType, "WebAppCompoundAssessmentMigrationType", "csharp");
@@clientName(WebServerType, "WebAppCompoundAssessmentWebServerType", "csharp");
@@clientName(SavingsOptions, "WebAppCompoundAssessmentSavingsOption", "csharp");

@@clientName(AssessmentSource.IIS, "Iis", "csharp");
@@clientName(AssessmentSource.SAPInstance, "SapInstance", "csharp");
@@clientName(AssessmentSource.MySQLServer, "MySqlServer", "csharp");
@@clientName(
  AzureManagementOfferingType.SCOMMI,
  "ScomManagedInstance",
  "csharp"
);
@@clientName(AzureManagementOfferingType.AzMon, "AzureMonitor", "csharp");
@@clientName(AzureManagementOfferingType.AUM, "AzureUpdateManager", "csharp");
@@clientName(AzureTarget.AKS, "Aks", "csharp");
@@clientName(AzureTarget.SAPAzureInstance, "SapAzureInstance", "csharp");
@@clientName(AzureTarget.AzureSQLVM, "AzureSqlVm", "csharp");
@@clientName(AzureTarget.AzureVM, "AzureVm", "csharp");
@@clientName(
  AzureTarget.MySQLAzureFlexServer,
  "MySqlAzureFlexServer",
  "csharp"
);
@@clientName(AzureTarget.OracleIaasVM, "OracleIaasVm", "csharp");
@@clientName(MigrationPlatform.PaaS, "Paas", "csharp");
@@clientName(MigrationPlatform.IaaS, "Iaas", "csharp");
@@clientName(MigrationPlatform.SaaS, "Saas", "csharp");
@@clientName(WebAppType.ASPNET, "AspNet", "csharp");
@@clientName(WebServerType.IIS, "Iis", "csharp");

@@clientName(
  DownloadUrl,
  "WebAppCompoundAssessmentReportDownloadResult",
  "csharp"
);
@@clientName(DownloadUrl.assessmentReportUrl, "assessmentReportUri", "csharp");
@@alternateType(DownloadUrl.assessmentReportUrl, url, "csharp");
@@alternateType(
  TargetAssessmentArmIds.aks,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  TargetAssessmentArmIds.azureAppService,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  TargetAssessmentArmIds.azureAppServiceContainer,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(
  CompoundAssessmentProperties.fallbackMachineAssessmentArmId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@clientName(TargetSourcePair.sourceRef, "Source", "csharp");
@@clientName(TargetSourcePair.targetRef, "Target", "csharp");
