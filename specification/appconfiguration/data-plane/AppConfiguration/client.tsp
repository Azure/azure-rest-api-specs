import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.Core;
using Azure.ClientGenerator.Core;
using AzureAppConfiguration;

namespace SdkCustomizations;

// Scope SDK names explicitly to preserve released AutoRest output.
@@clientName(
  FeatureFlagAllocation.group,
  "groupAllocations",
  "csharp, java, python, javascript, go"
);
@@clientName(
  FeatureFlagAllocation.percentile,
  "percentileAllocations",
  "csharp, java, python, javascript, go"
);
@@clientName(
  FeatureFlagAllocation.user,
  "userAllocations",
  "csharp, java, python, javascript, go"
);

@@clientName(
  RequirementType,
  "FeatureFlagRequirementType",
  "csharp, java, python, javascript, go"
);
@@clientName(
  StatusOverride,
  "FeatureFlagStatusOverride",
  "csharp, java, python, javascript, go"
);
@@clientName(
  UserAllocation,
  "FeatureFlagUserAllocation",
  "csharp, java, python, javascript, go"
);
@@clientName(
  GroupAllocation,
  "FeatureFlagGroupAllocation",
  "csharp, java, python, javascript, go"
);
@@clientName(
  PercentileAllocation,
  "FeatureFlagPercentileAllocation",
  "csharp, java, python, javascript, go"
);
@@clientName(
  FeatureFlagVariantDefinition,
  "FeatureFlagVariant",
  "csharp, java, python, javascript, go"
);

// Java specific customizations
@@clientName(AzureAppConfiguration, "AzureAppConfiguration", "java");
@@clientName(Azure.Core.Foundations.Error, "CommonError", "java");
@@clientName(getKeyValues, "listConfigurationSettings", "java");
@@clientName(putKeyValue, "setConfigurationSetting", "java");
@@clientName(deleteKeyValue, "deleteConfigurationSetting", "java");
@@clientName(FeatureFlagFilter, "FeatureFilter", "java");
@@clientName(CompositionType, "SnapshotComposition", "java");
@@clientName(LabelFields, "SettingLabelFields", "java");
@@clientName(SnapshotStatus, "ConfigurationSnapshotStatus", "java");
@@clientName(KeyValueFilter, "ConfigurationSettingsFilter", "java");
@@clientName(KeyValueFields, "SettingFields", "java");
@@clientName(KeyValueFields.locked, "isReadOnly", "java");
@@clientName(Label, "SettingLabel", "java");
@@clientName(Snapshot, "ConfigurationSnapshot", "java");
@@clientName(Snapshot.compositionType, "snapshotComposition", "java");
@@clientName(Snapshot.created, "createdAt", "java");
@@clientName(Snapshot.expires, "expiresAt", "java");
@@clientName(Snapshot.size, "sizeInBytes", "java");
@@clientName(Snapshot.itemsCount, "itemCount", "java");
@@clientName(Snapshot.etag, "eTag", "java");
@@clientName(SnapshotFields.composition_type, "snapshotComposition", "java");
@@clientName(SnapshotFields.created, "createdAt", "java");
@@clientName(SnapshotFields.expires, "expiresAt", "java");
@@clientName(SnapshotFields.size, "sizeInBytes", "java");
@@clientName(SnapshotFields.items_count, "itemCount", "java");
@@clientName(FeatureFlag.etag, "eTag", "java");

// Python specific customizations
@@clientName(KeyValueFields, "ConfigurationSettingFields", "python");
@@clientName(CompositionType, "SnapshotComposition", "python");
@@access(putKeyValue, Access.internal, "python");
@@access(updateSnapshot, Access.internal, "python");
@@access(SnapshotUpdateParameters, Access.public, "python");
@@clientName(Azure.Core.Foundations.Error, "CommonError", "python");

//
// .NET specific customizations

// Method renames
@@clientName(getKeyValue, "GetConfigurationSetting", "csharp");
@@clientName(getKeyValues, "GetConfigurationSettings", "csharp");
@@clientName(putKeyValue, "SetConfigurationSettingInternal", "csharp");
@@clientName(deleteKeyValue, "DeleteConfigurationSetting", "csharp");
@@clientName(updateSnapshot, "UpdateSnapshotStatus", "csharp");
@@clientName(putLock, "CreateReadOnlyLock", "csharp");
@@clientName(deleteLock, "DeleteReadOnlyLock", "csharp");
@@clientName(Error, "AppConfigurationError", "csharp");

@@clientName(FeatureFlag.enabled, "IsEnabled", "csharp");
@@clientName(FeatureFlagTelemetryConfiguration.enabled, "IsEnabled", "csharp");
@@clientName(FeatureFlagFields.enabled, "IsEnabled", "csharp");

// Access changes key values
@@access(putKeyValue, Access.internal, "csharp");
@@access(putLock, Access.internal, "csharp");
@@access(createSnapshot, Access.internal, "csharp");
@@access(deleteKeyValue, Access.internal, "csharp");
@@access(deleteLock, Access.internal, "csharp");
@@access(getKeyValue, Access.internal, "csharp");
@@access(getSnapshot, Access.internal, "csharp");
@@access(updateSnapshot, Access.internal, "csharp");

// Access changes feature flags
@@access(getFeatureFlag, Access.internal, "csharp");
@@access(checkFeatureFlag, Access.internal, "csharp");
@@access(getFeatureFlags, Access.internal, "csharp");
@@access(checkFeatureFlags, Access.internal, "csharp");
@@access(putFeatureFlag, Access.internal, "csharp");
@@access(deleteFeatureFlag, Access.internal, "csharp");
@@access(getFeatureFlagRevisions, Access.internal, "csharp");
@@access(checkFeatureFlagRevisions, Access.internal, "csharp");

// Move feature flag operations into a dedicated FeatureFlagClient (all languages)
@@clientLocation(getFeatureFlag, "FeatureFlagClient");
@@clientLocation(checkFeatureFlag, "FeatureFlagClient");
@@clientLocation(getFeatureFlags, "FeatureFlagClient");
@@clientLocation(checkFeatureFlags, "FeatureFlagClient");
@@clientLocation(putFeatureFlag, "FeatureFlagClient");
@@clientLocation(deleteFeatureFlag, "FeatureFlagClient");
@@clientLocation(getFeatureFlagRevisions, "FeatureFlagClient");
@@clientLocation(checkFeatureFlagRevisions, "FeatureFlagClient");

// Alternate types for select parameters
@@alternateType(FeatureFlagRevisionsRequestParams.select, string[], "csharp");
@@alternateType(FeatureFlagsRequestParams.select, string[], "csharp");
@@alternateType(KeyValuesRequestParams.select, string[], "csharp");
@@alternateType(RevisionsRequestParams.select, string[], "csharp");
@@alternateType(FeatureFlagFilter.parameters, Record<string>, "csharp");

// Surface the feature flag etag as Azure.ETag to match ConfigurationSetting.ETag
@@alternateType(FeatureFlag.etag, Azure.Core.eTag, "csharp");

// TypeScript specific customizations
@@clientName(Snapshot.expires, "expiresOn", "javascript");
@@clientName(Snapshot.created, "createdOn", "javascript");
@@clientName(
  Snapshot.retentionPeriod,
  "retentionPeriodInSeconds",
  "javascript"
);
@@clientName(Snapshot.size, "sizeInBytes", "javascript");
@@clientName(KeyValueFilter.key, "keyFilter", "javascript");
@@clientName(KeyValueFilter.label, "labelFilter", "javascript");
@@clientName(KeyValueFilter.tags, "tagsFilter", "javascript");
@@clientName(KeyValueFilter, "ConfigurationSettingsFilter", "javascript");
@@clientName(Snapshot, "ConfigurationSnapshot", "javascript");
@@clientName(AzureAppConfiguration, "AppConfigurationClient", "javascript");

// Go specific customizations
#suppress "@azure-tools/typespec-azure-core/no-closed-literal-union" "Needs fix: https://github.com/microsoft/typespec/issues/2853"
#suppress "@azure-tools/typespec-azure-core/documentation-required"
union PutKeyValueRequestContentTypeGo {
  "application/vnd.microsoft.appconfig.kv+json",
  "application/vnd.microsoft.appconfig.kvset+json",
  "application/json",
  "text/json",

  @clientName("applicationAnyJson", "go")
  "application/*+json",

  "application/json-patch+json",
}
@@clientName(AppConfigResponseHeaders.etagHeader, "ETag", "go");
@@clientName(KeyValueFields, "SettingFields", "go");
@@clientName(KeyValueListResult.etag, "ETag", "go");
@@clientName(
  PutKeyValueRequestContentTypeGo,
  "PutKeyValueRequestContentType",
  "go"
);
@@clientName(SnapshotFields.etag, "ETag", "go");
@@alternateType(
  PutKeyValueRequestContentType.contentType,
  PutKeyValueRequestContentTypeGo,
  "go"
);
@@access(PutKeyValueRequestContentTypeGo, Access.internal, "!go");
@@scope(PutKeyValueRequestContentTypeGo, "go");
