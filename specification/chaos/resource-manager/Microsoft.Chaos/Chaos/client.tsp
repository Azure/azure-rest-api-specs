import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.Chaos;

// Go
@@clientName(
  WorkspaceDiscoveryWarningReason.RbacValidationFailed,
  "RBACValidationFailed",
  "go"
);

// csharp
@@alternateType(
  WorkspaceCustomerManagedKeyOnboarding.applicationId,
  Azure.Core.uuid,
  "csharp"
);
@@clientName(
  WorkspaceCustomerManagedKeyEncryption.keyEncryptionKeyUrl,
  "keyEncryptionKeyUri",
  "csharp"
);
@@clientName(
  WorkspaceCustomerManagedKeyEncryptionPatch,
  "WorkspaceCustomerManagedKeyEncryptionPatch",
  "csharp"
);
@@clientName(
  WorkspaceCustomerManagedKeyEncryptionPatch.keyEncryptionKeyUrl,
  "keyEncryptionKeyUri",
  "csharp"
);
@@clientName(
  WorkspaceEncryptionStatus.observedKeyEncryptionKeyUrl,
  "observedKeyEncryptionKeyUri",
  "csharp"
);
@@clientName(Workspace, "ChaosWorkspace", "csharp");
@@clientName(Scenario, "ChaosScenario", "csharp");
@@clientName(ScenarioTemplate, "ChaosScenarioTemplate", "csharp");
@@clientName(ScenarioTemplateVersion, "ChaosScenarioTemplateVersion", "csharp");
@@clientName(ScenarioRun, "ChaosScenarioRun", "csharp");
@@clientName(
  ScenarioRunSummaryResource,
  "ScenarioRunResourceSummary",
  "csharp"
);
@@clientName(ScenarioConfiguration, "ChaosScenarioConfiguration", "csharp");
@@clientName(DiscoveredResource, "ChaosDiscovered", "csharp");
@@clientName(PrivateAccess, "ChaosPrivateAccess", "csharp");
@@clientName(PrivateAccessPatch, "ChaosPrivateAccessPatch", "csharp");
@@clientName(PrivateAccessProperties, "ChaosPrivateAccessProperties", "csharp");
@@clientName(Connection, "ChaosConnection", "csharp");
@@clientName(ConnectionProperties, "ChaosConnectionProperties", "csharp");
@@clientName(ConnectionKind, "ChaosConnectionKind", "csharp");
@@clientName(ConnectionStatus, "ChaosConnectionStatus", "csharp");
@@clientName(ConnectionListResult, "ChaosConnectionListResult", "csharp");
@@clientName(ExperimentExecution, "ChaosExperimentExecution", "csharp");
@@clientName(Experiment, "ChaosExperiment", "csharp");
@@clientName(ExperimentExecution, "ChaosExperimentExecution", "csharp");
@@clientName(Target, "ChaosTarget", "csharp");
@@clientName(TargetType, "ChaosTargetMetadata", "csharp");
@@clientName(Capability, "ChaosCapability", "csharp");
@@clientName(CapabilityType, "ChaosCapabilityMetadata", "csharp");
@@clientName(TargetReference, "ChaosTargetReference", "csharp");
@@clientName(TargetReferenceType, "ChaosTargetReferenceType", "csharp");
@@clientName(ProvisioningState, "ChaosProvisioningState", "csharp");
@@clientName(KeyValuePair, "ChaosKeyValuePair", "csharp");
@@clientName(StepStatus, "ChaosExperimentRunStepStatus", "csharp");
@@clientName(BranchStatus, "ChaosExperimentRunBranchStatus", "csharp");
@@clientName(ActionStatus, "ChaosExperimentRunActionStatus", "csharp");
@@clientName(ContinuousAction, "ChaosContinuousAction", "csharp");
@@clientName(DiscreteAction, "ChaosDiscreteAction", "csharp");
@@clientName(DelayAction, "ChaosDelayAction", "csharp");
@@clientName(
  CapabilityTypePropertiesRuntimeProperties,
  "ChaosCapabilityMetadataRuntimeProperties",
  "csharp"
);
@@clientName(TargetReference.type, "ReferenceType", "csharp");
@@clientName(
  ExperimentExecutions.getExecutionDetails,
  "ExecutionDetails",
  "csharp"
);
@@clientName(
  Microsoft.Chaos.PrivateAccesses.listAll,
  "getPrivateAccesses",
  "csharp"
);
@@clientName(Microsoft.Chaos.Workspaces.listAll, "getWorkspaces", "csharp");
@@clientName(
  FixResourcePermissionsRequest,
  "ChaosFixResourcePermissionsRequestContent",
  "csharp"
);
@@clientName(ScenarioParameter, "ChaosScenarioParameterInfo", "csharp");
@@clientName(Action, "ChaosAction", "csharp");
@@clientName(ActionVersion, "ChaosActionVersion", "csharp");
@@clientName(ActionKind, "ChaosActionKind", "csharp");
@@clientName(
  ConfigurationExclusions,
  "ChaosScenarioConfigurationExclusions",
  "csharp"
);
@@clientName(
  ConfigurationFilters,
  "ChaosScenarioConfigurationFilters",
  "csharp"
);
@@clientName(OperationError, "ChaosOperationError", "csharp");
@@clientName(ScenarioParameter.required, "IsRequired", "csharp");
@@clientName(ParameterType, "ChaosScenarioParameterType", "csharp");
@@clientName(FixResourcePermissionsRequest.whatIf, "IsWhatIf", "csharp");
@@clientName(PermissionsFix, "ChaosPermissionsFixData", "csharp");
@@clientName(PermissionsFixProperties.whatIfMode, "IsWhatIfMode", "csharp");
@@clientName(Recommendation, "ChaosScenarioRecommendation", "csharp");
@@clientName(Validation, "ChaosScenarioValidationData", "csharp");
@@clientName(WorkspaceEvaluation, "ChaosWorkspaceTemplateEvaluation", "csharp");
@@clientName(
  LegacyWorkspaceEvaluation,
  "ChaosWorkspaceEvaluationData",
  "csharp"
);
@@clientName(
  ActionSupportedTargetType,
  "ChaosActionSupportedTargetType",
  "csharp"
);
@@clientName(ActionError, "ScenarioActionError", "csharp");
@@clientName(ActionErrorDetail, "ScenarioActionErrorDetail", "csharp");
@@clientName(FailureBehavior, "ScenarioFailureBehavior", "csharp");
@@clientName(ParameterFormatType, "ScenarioParameterFormatType", "csharp");
@@clientName(
  ScenarioRunSummaryAction.failureSuppressed,
  "IsFailureSuppressed",
  "csharp"
);
@@clientName(
  WorkspaceDiscoveryProperties.warningsTruncated,
  "IsWarningListTruncated",
  "csharp"
);
@@clientName(
  WorkspaceEvaluationProperties.numTemplatesToEvaluate,
  "TemplatesToEvaluateCount",
  "csharp"
);
@@clientName(
  WorkspaceEvaluationProperties.numTemplatesEvaluatedSucceeded,
  "TemplatesEvaluatedSucceededCount",
  "csharp"
);
@@clientName(
  WorkspaceEvaluationProperties.numTemplatesEvaluatedFailed,
  "TemplatesEvaluatedFailedCount",
  "csharp"
);
@@clientName(
  WorkspaceEvaluationProperties.numTemplatesEvaluatedCancelled,
  "TemplatesEvaluatedCancelledCount",
  "csharp"
);

// 2026-08-01-preview: `resultsV2` is the TypeSpec property name (renamed to avoid
// collision with the legacy `results: ScenarioEvaluationResultItem[]`), but the
// wire format is `results` via @encodedName and SDKs should expose it as `Results`.
@@clientName(WorkspaceEvaluationProperties.resultsV2, "Results");

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "update base model for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(
  ExperimentExecutionDetails,
  Azure.ResourceManager.Foundations.ProxyResource,
  "csharp"
);

// typescript
@@clientName(Microsoft.Chaos, "ChaosManagementClient", "javascript");

// python
@@clientName(Microsoft.Chaos, "ChaosManagementClient", "python");

// go
@@clientName(
  WorkspaceDiscoveryWarningReason.RbacValidationFailed,
  exact("RBACValidationFailed"),
  "go"
);

// java
@@clientName(Microsoft.Chaos, "ChaosManagementClient", "java");
@@clientName(
  Azure.ResourceManager.Foundations.ManagedServiceIdentity,
  "ResourceIdentity",
  "java"
);
@@clientName(
  Azure.ResourceManager.CommonTypes.OperationStatusResult,
  "OperationStatus",
  "java"
);

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Experiment.properties,
  "!javascript"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  ExperimentExecution.properties,
  "!javascript"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  TargetType.properties,
  "!javascript"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Capability.properties,
  "!javascript"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  CapabilityType.properties,
  "!javascript"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  ExperimentExecutionDetails.properties,
  "!javascript"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Action.properties,
  "!javascript"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  ActionVersion.properties,
  "!javascript"
);

@@clientName(Microsoft.Chaos.Operations.list, "listAll", "javascript,python");
@@clientName(Microsoft.Chaos.FilterType, "ChaosTargetFilterType", "csharp");
@@clientName(Microsoft.Chaos.SelectorType, "ChaosTargetSelectorType", "csharp");
