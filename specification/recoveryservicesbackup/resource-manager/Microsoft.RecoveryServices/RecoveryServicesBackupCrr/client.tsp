import "@azure-tools/typespec-client-generator-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./main.tsp";

using Azure.ClientGenerator.Core;
using Azure.ClientGenerator.Core.Legacy;
using Microsoft.RecoveryServices;

@@clientName(
  Microsoft.RecoveryServices,
  "RecoveryServicesCrossRegionRestoreMgmtClient",
  "python"
);

@@clientName(
  BackupResourceStorageConfigs.update::parameters.resource,
  "parameters"
);
@@clientName(BackupResourceStorageConfigs.patch, "patch");
@@clientName(
  BackupResourceStorageConfigs.patch::parameters.properties,
  "parameters"
);

@@clientName(RecoveryPoints.getAccessToken::parameters.body, "parameters");

@@clientName(CrossRegionRestore.trigger::parameters.body, "parameters");

@@clientName(BackupCrrJobDetails.get::parameters.body, "parameters");

@@clientName(BackupCrrJobs.list::parameters.body, "parameters");

@@clientName(
  Microsoft.RecoveryServices.ErrorDetail,
  "CrrErrorDetail",
  "csharp,java,python"
);

// Preserve original SDK model names after PascalCase spec renames (casing-style).
// Spec names favor standard TypeSpec casing; these mappings keep SDK/wire-adjacent
// names identical to the shipped RecoveryServicesBackup contract to avoid SDK breaks.
@@clientName(AadPropertiesResource, "AADPropertiesResource");
@@clientName(AadPropertiesModel, "AADProperties");
@@clientName(BmsBackupSummariesQueryObject, "BMSBackupSummariesQueryObject");
@@clientName(KpiResourceHealthDetails, "KPIResourceHealthDetails");
@@clientName(TargetAfsRestoreInfo, "TargetAFSRestoreInfo");
@@clientName(
  AzureIaasClassicComputeVmProtectedItem,
  "AzureIaaSClassicComputeVMProtectedItem"
);
@@clientName(AzureIaasVmHealthDetails, "AzureIaaSVMHealthDetails");
@@clientName(
  AzureIaasVmProtectedItemExtendedInfo,
  "AzureIaaSVMProtectedItemExtendedInfo"
);
@@clientName(
  AzureIaasComputeVmProtectedItem,
  "AzureIaaSComputeVMProtectedItem"
);
@@clientName(AzureIaasVmErrorInfo, "AzureIaaSVMErrorInfo");
@@clientName(AzureIaasVmJobExtendedInfo, "AzureIaaSVMJobExtendedInfo");
@@clientName(AzureIaasVmJobTaskDetails, "AzureIaaSVMJobTaskDetails");
@@clientName(
  AzureVmWorkloadSapAseDatabaseProtectedItem,
  "AzureVmWorkloadSAPAseDatabaseProtectedItem"
);
@@clientName(
  AzureVmWorkloadSapHanaDatabaseProtectedItem,
  "AzureVmWorkloadSAPHanaDatabaseProtectedItem"
);
@@clientName(
  AzureVmWorkloadSqlDatabaseProtectedItem,
  "AzureVmWorkloadSQLDatabaseProtectedItem"
);
@@clientName(
  AzureWorkloadSqlRecoveryPointExtendedInfo,
  "AzureWorkloadSQLRecoveryPointExtendedInfo"
);
@@clientName(SqlDataDirectory, "SQLDataDirectory");
@@clientName(SqlDataDirectoryMapping, "SQLDataDirectoryMapping");
@@clientName(BekDetails, "BEKDetails");
@@clientName(BmsrpQueryObject, "BMSRPQueryObject");
@@clientName(DpmProtectedItemExtendedInfo, "DPMProtectedItemExtendedInfo");
@@clientName(KekDetails, "KEKDetails");
@@clientName(BmsAadPropertiesQueryObject, "BMSAADPropertiesQueryObject");

// Group-2 models whose original name is also the wire x-ms-discriminator-value.
// The spec symbol is renamed to PascalCase; the discriminator string literals
// (objectType and x-ms-discriminator-value) are left verbatim, and these mappings
// keep the emitted definition key / SDK name identical to the original contract.
@@clientName(AzureIaasVmProtectedItem, "AzureIaaSVMProtectedItem");
@@clientName(DpmProtectedItem, "DPMProtectedItem");
@@clientName(IaasVmRecoveryPoint, "IaasVMRecoveryPoint");
@@clientName(IaasVmRestoreRequest, "IaasVMRestoreRequest");
@@clientName(
  OperationStatusProvisionIlrExtendedInfo,
  "OperationStatusProvisionILRExtendedInfo"
);
@@clientName(
  AzureWorkloadSapHanaRecoveryPoint,
  "AzureWorkloadSAPHanaRecoveryPoint"
);
@@clientName(
  AzureWorkloadSapHanaRestoreRequest,
  "AzureWorkloadSAPHanaRestoreRequest"
);
@@clientName(
  AzureWorkloadSapHanaPointInTimeRecoveryPoint,
  "AzureWorkloadSAPHanaPointInTimeRecoveryPoint"
);
@@clientName(
  AzureWorkloadSapHanaPointInTimeRestoreRequest,
  "AzureWorkloadSAPHanaPointInTimeRestoreRequest"
);
@@clientName(AzureWorkloadSqlRecoveryPoint, "AzureWorkloadSQLRecoveryPoint");
@@clientName(AzureWorkloadSqlRestoreRequest, "AzureWorkloadSQLRestoreRequest");
@@clientName(
  AzureWorkloadSqlPointInTimeRecoveryPoint,
  "AzureWorkloadSQLPointInTimeRecoveryPoint"
);
@@clientName(
  AzureWorkloadSqlPointInTimeRestoreRequest,
  "AzureWorkloadSQLPointInTimeRestoreRequest"
);

// Preserve the frozen nested discriminator hierarchy on the wire and in SDKs.
// The models are declared flat (each subtype `extends ProtectedItem`) to satisfy
// composition-over-inheritance; these @@hierarchyBuilding mappings re-parent each
// leaf onto its intermediate at emit time so the emitted swagger keeps the original
// nested `allOf` and generated SDKs keep the original is-a inheritance chain.
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility"
@@hierarchyBuilding(
  AzureIaasClassicComputeVmProtectedItem,
  AzureIaasVmProtectedItem
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility"
@@hierarchyBuilding(AzureIaasComputeVmProtectedItem, AzureIaasVmProtectedItem);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility"
@@hierarchyBuilding(
  AzureVmWorkloadSapAseDatabaseProtectedItem,
  AzureVmWorkloadProtectedItem
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility"
@@hierarchyBuilding(
  AzureVmWorkloadSapHanaDatabaseProtectedItem,
  AzureVmWorkloadProtectedItem
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility"
@@hierarchyBuilding(
  AzureVmWorkloadSqlDatabaseProtectedItem,
  AzureVmWorkloadProtectedItem
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility"
@@hierarchyBuilding(
  AzureWorkloadSapHanaRecoveryPoint,
  AzureWorkloadRecoveryPoint
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility"
@@hierarchyBuilding(
  AzureWorkloadPointInTimeRecoveryPoint,
  AzureWorkloadRecoveryPoint
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility"
@@hierarchyBuilding(AzureWorkloadSqlRecoveryPoint, AzureWorkloadRecoveryPoint);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility"
@@hierarchyBuilding(
  AzureWorkloadSapHanaPointInTimeRecoveryPoint,
  AzureWorkloadPointInTimeRecoveryPoint
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility"
@@hierarchyBuilding(
  AzureWorkloadSqlPointInTimeRecoveryPoint,
  AzureWorkloadSqlRecoveryPoint
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility"
@@hierarchyBuilding(
  AzureWorkloadPointInTimeRestoreRequest,
  AzureWorkloadRestoreRequest
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility"
@@hierarchyBuilding(
  AzureWorkloadSapHanaRestoreRequest,
  AzureWorkloadRestoreRequest
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility"
@@hierarchyBuilding(
  AzureWorkloadSqlRestoreRequest,
  AzureWorkloadRestoreRequest
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility"
@@hierarchyBuilding(
  AzureWorkloadSapHanaPointInTimeRestoreRequest,
  AzureWorkloadSapHanaRestoreRequest
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Required for backward compatibility"
@@hierarchyBuilding(
  AzureWorkloadSqlPointInTimeRestoreRequest,
  AzureWorkloadSqlRestoreRequest
);
