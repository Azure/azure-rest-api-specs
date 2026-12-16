import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";
import "@typespec/versioning";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.ClientGenerator.Core;
using Azure.Core;
using Azure.ResourceManager;
using Microsoft.CloudHealth;

@@clientName(Microsoft.CloudHealth, "CloudHealthMgmtClient", "python");

// Java: retain the SDK names while avoiding collisions with version-removed members.
@@clientName(AzureResourceHealthSignal.enabled, "legacyEnabled", "java");
@@clientName(AzureResourceHealthSignal.configuration, "enabled", "java");
@@clientName(
  ResourceHealthAvailabilityStateSignalBehavior.Enabled,
  "LegacyEnabled",
  "java"
);
@@clientName(
  ResourceHealthAvailabilityStateSignalBehavior.Automatic,
  "Enabled",
  "java"
);

// CSharp
@@clientName(
  AuthenticationSetting,
  "HealthModelAuthenticationSetting",
  "csharp"
);
@@clientName(
  AuthenticationSettingProperties,
  "HealthModelAuthenticationSettingProperties",
  "csharp"
);
@@clientName(DiscoveryRule, "HealthModelDiscoveryRule", "csharp");
@@clientName(
  DiscoveryRuleProperties,
  "HealthModelDiscoveryRuleProperties",
  "csharp"
);
@@clientName(DiscoveryError, "HealthModelDiscoveryError", "csharp");
@@clientName(
  DiscoveryRuleSpecification,
  "HealthModelDiscoveryRuleSpecification",
  "csharp"
);
@@clientName(
  DiscoveryRuleRecommendedSignalsBehavior,
  "HealthModelDiscoveryRuleRecommendedSignalsBehavior",
  "csharp"
);
@@clientName(
  DiscoveryRuleRelationshipDiscoveryBehavior,
  "HealthModelDiscoveryRuleRelationshipDiscoveryBehavior",
  "csharp"
);
@@clientName(Entity, "HealthModelEntity", "csharp");
@@clientName(EntityProperties, "HealthModelEntityProperties", "csharp");
@@clientName(EntityCoordinates, "HealthModelEntityCoordinates", "csharp");
@@clientName(
  EntityCoordinatesUpdate,
  "HealthModelEntityCoordinatesContent",
  "csharp"
);
@@clientName(EntityImpact, "HealthModelEntityImpact", "csharp");
@@clientName(Relationship, "HealthModelRelationship", "csharp");
@@clientName(
  RelationshipProperties,
  "HealthModelRelationshipProperties",
  "csharp"
);
@@clientName(SignalDefinition, "HealthModelSignalDefinition", "csharp");
@@clientName(
  SignalDefinitionProperties,
  "HealthModelSignalDefinitionProperties",
  "csharp"
);

@@clientName(AlertConfiguration, "EntityAlertConfiguration", "csharp");
@@clientName(AlertSeverity, "EntityAlertSeverity", "csharp");
@@clientName(AuthenticationKind, "HealthModelAuthenticationKind", "csharp");
@@clientName(EvaluationRule, "EntitySignalEvaluationRule", "csharp");
@@clientName(HealthState, "EntityHealthState", "csharp");
@@clientName(AggregationType, "HealthStateAggregationType", "csharp");
@@clientName(AggregationUnit, "HealthStateAggregationUnit", "csharp");
@@clientName(IconDefinition, "HealthModelEntityIcon", "csharp");
@@clientName(IconDefinitionUpdate, "HealthModelEntityIconContent", "csharp");
@@clientName(RefreshInterval, "EntitySignalRefreshInterval", "csharp");
@@clientName(RefreshInterval.PT1M, "OneMinute", "csharp");
@@clientName(RefreshInterval.PT5M, "FiveMinutes", "csharp");
@@clientName(RefreshInterval.PT10M, "TenMinutes", "csharp");
@@clientName(RefreshInterval.PT15M, "FifteenMinutes", "csharp");
@@clientName(RefreshInterval.PT30M, "ThirtyMinutes", "csharp");
@@clientName(RefreshInterval.PT1H, "OneHour", "csharp");
@@clientName(RefreshInterval.PT2H, "TwoHours", "csharp");
@@clientName(SignalKind, "EntitySignalKind", "csharp");
@@clientName(SignalOperator, "EntitySignalOperator", "csharp");

@@clientName(
  DynamicThresholdSensitivity,
  "EntityDynamicThresholdSensitivity",
  "csharp"
);

@@clientName(DataAnnotation, "EntityDataAnnotation", "csharp");
@@clientName(
  GetDataAnnotationsRequest,
  "EntityGetDataAnnotationsContent",
  "csharp"
);
@@clientName(
  GetDataAnnotationsResponse,
  "EntityGetDataAnnotationsResult",
  "csharp"
);
@@clientName(EntityHistoryRequest, "EntityHistoryContent", "csharp");
@@clientName(EntityHistoryResponse, "EntityHistoryResult", "csharp");
@@clientName(SignalHistoryRequest, "EntitySignalHistoryContent", "csharp");
@@clientName(SignalHistoryResponse, "EntitySignalHistoryResult", "csharp");
@@clientName(
  AddDataAnnotationRequest,
  "EntityAddDataAnnotationContent",
  "csharp"
);
@@clientName(
  GetSignalRecommendationsResponse,
  "EntityGetSignalRecommendationsResult",
  "csharp"
);
@@clientName(HealthReportRequest, "EntityHealthReportContent", "csharp");
@@clientName(
  MetricAggregationType,
  "HealthModelMetricAggregationType",
  "csharp"
);
@@clientName(SignalConfiguration, "HealthModelSignalConfiguration", "csharp");
@@alternateType(
  SignalConfiguration.applicableResourceTypes,
  Azure.Core.armResourceType[],
  "csharp"
);
@@clientName(
  SignalInstanceProperties,
  "HealthModelSignalInstanceProperties",
  "csharp"
);
@@clientName(SignalStatus, "HealthModelSignalStatus", "csharp");
@@clientName(
  SignalHistoryDataPoint,
  "HealthModelSignalHistoryDataPoint",
  "csharp"
);
@@clientName(
  SignalRecommendationConfiguration,
  "HealthModelSignalRecommendationConfiguration",
  "csharp"
);
@@clientName(ThresholdRuleV2, "EntitySignalThresholdRule", "csharp");
@@clientName(ThresholdRuleV2.operator, "SignalOperator", "csharp");
@@clientName(SignalGroups, "EntitySignalGroups", "csharp");
@@clientName(AzureResourceSignal, "HealthModelResourceMetricSignal", "csharp");
@@clientName(AzureResourceSignals, "HealthModelResourceSignals", "csharp");
@@clientName(ExternalSignal, "HealthModelExternalSignal", "csharp");
@@clientName(AzureMonitorWorkspaceSignals, "MonitorWorkspaceSignals", "csharp");
@@clientName(
  AzureResourceHealthSignalStatus,
  "ResourceHealthSignalStatus",
  "csharp"
);
@@clientName(AzureResourceHealthSignal, "ResourceHealthSignal", "csharp");
@@clientName(
  SignalAggregationGroup,
  "HealthModelSignalAggregationGroup",
  "csharp"
);
@@clientName(
  SignalAggregationGroup.ignoreUnknown,
  "shouldIgnoreUnknown",
  "csharp"
);
@@clientName(
  DependenciesSignalGroupV2,
  "HealthModelDependenciesSignalGroup",
  "csharp"
);
@@clientName(
  DependenciesSignalGroupV2.ignoreUnknown,
  "shouldIgnoreUnknown",
  "csharp"
);
@@clientName(LookBackWindow, "DynamicThresholdLookBackWindow", "csharp");
@@clientName(PublicNetworkAccess, "HealthModelPublicNetworkAccess", "csharp");
@@clientName(GenevaMetricDimension.operator, "filterOperator", "csharp");
@@clientName(GenevaMetricsEnvironment.Int, "Integration", "csharp");
@@clientName(GenevaMetricsEnvironment.UsSec, "USSec", "csharp");
@@clientName(GenevaMetricsEnvironment.UsNat, "USNat", "csharp");
@@clientName(GenevaMetricsEnvironment.PPE, "Ppe", "csharp");
@@clientName(GenevaMetricsSamplingType.Min, "Minimum", "csharp");
@@clientName(GenevaMetricsSamplingType.Max, "Maximum", "csharp");
@@clientName(
  GenevaMetricsSignalDefinitionProperties.`namespace`,
  "metricNamespace",
  "csharp"
);

#suppress "@azure-tools/typespec-client-generator-core/client-option" "Preserve the public platform signal container as signals are added."
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "Preserve the public platform signal container as signals are added."
@@clientOption(PlatformSignals, "disable-safe-flatten", true, "csharp");

// JavaScript SDK visibility workaround:
// For write operations whose body models contain server-side read-only properties
// that are also required, provide write-specific models that omit those fields so
// JS SDK users are not forced to supply server-computed values.
// Pattern: https://github.com/Azure/azure-rest-api-specs/pull/42784
#suppress "@azure-tools/typespec-azure-resource-manager/missing-operations-endpoint" "Write-only helper models for JS SDK alternate types; operations are defined on the original resources in main.tsp"
namespace Microsoft.CloudHealth {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" ""
  @doc("Discovery rule properties for create/update operations, omitting server-side read-only fields (entityName is required+read-only in the canonical model).")
  model DiscoveryRulePropertiesCreate {
    @doc("Display name")
    @minLength(1)
    @maxLength(260)
    displayName?: string;

    @doc("Reference to the name of the authentication setting which is used for querying Azure Resource Graph. The same authentication setting will also be assigned to any discovered entities.")
    authenticationSetting: authenticationSettingName;

    @doc("Whether to create relationships between the discovered entities based on a set of built-in rules. These relationships cannot be manually deleted.")
    discoverRelationships: DiscoveryRuleRelationshipDiscoveryBehavior;

    @doc("Whether to add all recommended signals to the discovered entities.")
    addRecommendedSignals: DiscoveryRuleRecommendedSignalsBehavior;

    @doc("Specification of the discovery rule defining how entities are discovered.")
    specification: DiscoveryRuleSpecification;

    @added(Versions.v2026_05_01_preview)
    @removed(Versions.v2026_12_01_preview)
    @doc("Whether to automatically add a signal for the Azure resource's availability state from Azure Resource Health to the discovered entities. Defaults to `Enabled`.")
    addResourceHealthSignal?: ResourceHealthAvailabilityStateSignalBehavior;

    @added(Versions.v2026_12_01_preview)
    @doc("Platform signal policies for discovered resources. Omission uses Automatic; responses include normalized policy without entity signal state.")
    platformSignals?: PlatformSignals;
  }

  @parentResource(HealthModel)
  @doc("Discovery rule resource for create/update operations.")
  model DiscoveryRuleResourceCreate
    is Azure.ResourceManager.ProxyResource<DiscoveryRulePropertiesCreate> {
    @doc("Name of the discovery rule. Must be unique within a health model.")
    @key("discoveryRuleName")
    @segment("discoveryrules")
    @path
    name: discoveryRuleName;
  }
}

@@alternateType(
  DiscoveryRules.createOrUpdate::parameters.resource,
  DiscoveryRuleResourceCreate,
  "javascript"
);
