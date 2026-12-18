import "./main.tsp";
import "@typespec/versioning";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using TypeSpec.Versioning;
using Microsoft.DeviceRegistry;

// Java Client configuration
@@clientNamespace(
  Microsoft.DeviceRegistry,
  "com.azure.resourcemanager.deviceregistry",
  "java"
);

@@clientName(
  Microsoft.DeviceRegistry,
  "DeviceRegistryManagementClient",
  "java"
);

// Python Client configuration
@@clientName(Microsoft.DeviceRegistry, "DeviceRegistryMgmtClient", "python");

// Preserve the legacy Python enum member name.
@@clientName(Format.Delta_1_0, exact("DELTA1_0"), "python");

// CSharp Client configuration
@@scope(OperationStatus.get, "!csharp");
@@scope(AsyncOperationStatus.get, "!csharp");

@@clientName(Asset, "DeviceRegistryAsset", "csharp");
@@clientName(AssetProperties.enabled, "IsEnabled", "csharp");
@@clientName(AssetStatus, "DeviceRegistryAssetStatus", "csharp");
@@clientName(AssetStatusDataset, "DeviceRegistryAssetStatusDataset", "csharp");
@@clientName(AssetStatusError, "DeviceRegistryAssetStatusError", "csharp");
@@clientName(AssetStatusEvent, "DeviceRegistryAssetStatusEvent", "csharp");
@@clientName(
  AssetEndpointProfile,
  "DeviceRegistryAssetEndpointProfile",
  "csharp"
);
@@clientName(
  AssetEndpointProfileProperties,
  "DeviceRegistryAssetEndpointProfileProperties",
  "csharp"
);
@@clientName(DataPoint, "DeviceRegistryDataPoint", "csharp");
@@clientName(DataPointBase, "DeviceRegistryDataPointBase", "csharp");
@@clientName(Dataset, "DeviceRegistryDataset", "csharp");
@@clientName(DiscoveredAsset, "DeviceRegistryDiscoveredAsset", "csharp");
@@clientName(
  DiscoveredAssetProperties,
  "DeviceRegistryDiscoveredAssetProperties",
  "csharp"
);
@@clientName(
  DiscoveredAssetEndpointProfile,
  "DeviceRegistryDiscoveredAssetEndpointProfile",
  "csharp"
);
@@clientName(Event, "DeviceRegistryEvent", "csharp");
@@clientName(EventBase, "DeviceRegistryEventBase", "csharp");
@@clientName(Format, "DeviceRegistrySchemaFormat", "csharp");
@@clientName(Schema, "DeviceRegistrySchema", "csharp");
@@clientName(SchemaProperties, "DeviceRegistrySchemaProperties", "csharp");
@@clientName(SchemaRegistry, "DeviceRegistrySchemaRegistry", "csharp");
@@clientName(
  SchemaRegistryProperties,
  "DeviceRegistrySchemaRegistryProperties",
  "csharp"
);
@@clientName(SchemaType, "DeviceRegistrySchemaType", "csharp");
@@clientName(SchemaVersion, "DeviceRegistrySchemaVersion", "csharp");
@@clientName(
  SchemaVersionProperties,
  "DeviceRegistrySchemaVersionProperties",
  "csharp"
);
@@clientName(BillingContainer, "DeviceRegistryBillingContainer", "csharp");
@@clientName(ExtendedLocation, "DeviceRegistryExtendedLocation", "csharp");
@@clientName(ExtendedLocation.type, "ExtendedLocationType", "csharp");
@@clientName(TopicRetainType, "DeviceRegistryTopicRetainType", "csharp");
@@clientName(ProvisioningState, "DeviceRegistryProvisioningState", "csharp");
@@clientName(Authentication, "DeviceRegistryAuthentication", "csharp");
@@clientName(Topic, "DeviceRegistryTopic", "csharp");
@@clientName(
  UsernamePasswordCredentials,
  "DeviceRegistryUsernamePasswordCredentials",
  "csharp"
);
@@clientName(X509Credentials, "DeviceRegistryX509Credentials", "csharp");
@@alternateType(
  SchemaRegistryProperties.storageAccountContainerUrl,
  url,
  "csharp"
);
@@alternateType(AssetProperties.manufacturerUri, url, "csharp");
@@alternateType(AssetProperties.documentationUri, url, "csharp");
@@alternateType(BillingContainer.etag, Azure.Core.eTag, "csharp");
@@alternateType(DiscoveredAssetProperties.manufacturerUri, url, "csharp");
@@alternateType(DiscoveredAssetProperties.documentationUri, url, "csharp");
@@alternateType(
  SchemaRegistryProperties.storageAccountContainerUrl,
  url,
  "csharp"
);
@@clientName(Namespace, "DeviceRegistryNamespace", "csharp");
@@clientName(
  NamespaceProperties,
  "DeviceRegistryNamespaceProperties",
  "csharp"
);
@@clientName(NamespaceAsset, "DeviceRegistryNamespaceAsset", "csharp");
@@clientName(
  NamespaceAssetProperties,
  "DeviceRegistryNamespaceAssetProperties",
  "csharp"
);
@@clientName(NamespaceDevice, "DeviceRegistryNamespaceDevice", "csharp");
@@clientName(
  NamespaceDeviceProperties,
  "DeviceRegistryNamespaceDeviceProperties",
  "csharp"
);
@@clientName(
  NamespaceDiscoveredAsset,
  "DeviceRegistryNamespaceDiscoveredAsset",
  "csharp"
);
@@clientName(
  NamespaceDiscoveredAssetProperties,
  "DeviceRegistryNamespaceDiscoveredAssetProperties",
  "csharp"
);
@@clientName(
  NamespaceDiscoveredDevice,
  "DeviceRegistryNamespaceDiscoveredDevice",
  "csharp"
);
@@clientName(
  NamespaceDiscoveredDeviceProperties,
  "DeviceRegistryNamespaceDiscoveredDeviceProperties",
  "csharp"
);
@@clientName(ErrorDetails, "DeviceRegistryErrorDetails", "csharp");
@@clientName(
  NamespaceAssetStatus,
  "DeviceRegistryNamespaceAssetStatus",
  "csharp"
);
@@clientName(
  NamespaceAssetStatusDataset,
  "DeviceRegistryNamespaceAssetStatusDataset",
  "csharp"
);
@@clientName(
  NamespaceAssetStatusEvent,
  "DeviceRegistryNamespaceAssetStatusEvent",
  "csharp"
);
@@clientName(
  NamespaceAssetStatusEventGroup,
  "DeviceRegistryNamespaceAssetStatusEventGroup",
  "csharp"
);
@@clientName(
  NamespaceAssetStatusManagementAction,
  "DeviceRegistryNamespaceAssetStatusManagementAction",
  "csharp"
);
@@clientName(
  NamespaceAssetStatusManagementGroup,
  "DeviceRegistryNamespaceAssetStatusManagementGroup",
  "csharp"
);
@@clientName(
  NamespaceAssetStatusStream,
  "DeviceRegistryNamespaceAssetStatusStream",
  "csharp"
);
@@clientName(
  NamespaceMessageSchemaReference,
  "DeviceRegistryNamespaceMessageSchemaReference",
  "csharp"
);
@@clientName(StatusConfig, "DeviceRegistryStatusConfig", "csharp");
@@clientName(StatusError, "DeviceRegistryStatusError", "csharp");
@@clientName(NamespaceMigrateRequest, "NamespaceMigrateContent", "csharp");
@@clientName(BillingContainer.etag, "ETag", "csharp");
@@clientName(MqttDestinationQos, "MqttDestinationQo", "csharp");

// Rename models with reserved C# suffixes (Request -> Content, Response -> Result)
// to satisfy @azure-tools/typespec-client-generator-core/csharp-model-suffix.
@@clientName(
  ActivateCertificateAuthorityRequest,
  "ActivateCertificateAuthorityContent",
  "csharp"
);
@@clientName(
  NamespaceUpdateComplianceReportRequest,
  "NamespaceUpdateComplianceReportContent",
  "csharp"
);
@@clientName(
  GroupBestUpdatesComplianceReportRequest,
  "GroupBestUpdatesComplianceReportContent",
  "csharp"
);
@@clientName(
  GroupInstallableUpdatesReportRequest,
  "GroupInstallableUpdatesReportContent",
  "csharp"
);
@@clientName(GroupMemberCountResponse, "GroupMemberCountResult", "csharp");
@@clientName(GroupListMembersRequest, "GroupListMembersContent", "csharp");
@@clientName(JobRunResultsRequest, "JobRunResultsContent", "csharp");
@@clientName(JobRunResultListResponse, "JobRunResultListResult", "csharp");
@@clientName(
  GetDeviceAuthenticationProfileKeysResponse,
  "GetDeviceAuthenticationProfileKeysResult",
  "csharp"
);
@@clientName(
  NamespaceAssetExecuteActionRequest,
  "NamespaceAssetExecuteActionContent",
  "csharp"
);

// C# API review naming, typing, and doc fixes for 2026-11-01
@@clientName(HealthState, "DeviceRegistryHealthState", "csharp");
@@clientName(HealthStatus, "DeviceRegistryHealthStatus", "csharp");
@@alternateType(HealthState.lastTransitionTime, utcDateTime, "csharp");
@@clientName(HealthState.lastTransitionTime, "LastTransitionOn", "csharp");
@@alternateType(HealthState.lastUpdateTime, utcDateTime, "csharp");
@@clientName(HealthState.lastUpdateTime, "LastUpdatedOn", "csharp");
@@alternateType(
  ManagementEndpoint.resourceId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@clientDoc(
  ManagementEndpoint.resourceId,
  "The management endpoint Azure resource Id.",
  DocumentationMode.replace,
  "csharp"
);
@@alternateType(
  MessagingEndpoint.resourceId,
  Azure.Core.armResourceIdentifier,
  "csharp"
);
@@alternateType(RegistryDevice.etag, Azure.Core.eTag, "csharp");
@@clientName(RegistryDevice.etag, "ETag", "csharp");
@@clientName(CertificateAuthorityKeyType.ECC, "Ecc", "csharp");
@@clientName(ProvisioningEndpointType.DPS, "Dps", "csharp");
@@clientName(Format.JsonLD_1_1, exact("JsonLd1_1"), "csharp");

// JavaScript Client configuration
@@clientName(
  Microsoft.DeviceRegistry,
  "DeviceRegistryManagementClient",
  "javascript"
);

// JavaScript SDK: use update-specific models for Policies.update to exclude
// server-side read-only and create-only fields (e.g. provisioningState, keyType, subject, etc.)

// Standalone update models - no @removed so they do not reference deleted types

@added(Versions.v2026_03_01_preview)
@removed(Versions.v2026_04_01)
@doc("The configuration to set up an ICA.")
model CertificateAuthorityConfigurationUpdate {
  @added(Versions.v2026_03_01_preview)
  @doc("Configuration for Bring Your Own Root.")
  bringYourOwnRoot?: BringYourOwnRootUpdate;
}

#suppress "@azure-tools/typespec-azure-resource-manager/no-empty-model" ""
@added(Versions.v2026_03_01_preview)
@removed(Versions.v2026_04_01)
@doc("Configuration for Bring Your Own Root. When enabled, customers provide their own CA-signed certificates instead of using the service-managed CA.")
model BringYourOwnRootUpdate {}

@added(Versions.v2026_03_01_preview)
@removed(Versions.v2026_04_01)
@doc("The updatable leaf certificate configuration for Policy.")
model LeafCertificateConfigurationUpdate {
  @doc("The validity period in days.")
  @minValue(7)
  @maxValue(90)
  validityPeriodInDays: int32;
}

@added(Versions.v2026_03_01_preview)
@removed(Versions.v2026_04_01)
@doc("The updatable certificate configuration for Policy.")
model CertificateConfigurationUpdate {
  @doc("The configuration to set up an ICA.")
  certificateAuthorityConfiguration?: CertificateAuthorityConfigurationUpdate;

  @doc("The leaf certificate configuration.")
  leafCertificateConfiguration: LeafCertificateConfigurationUpdate;
}

@added(Versions.v2026_03_01_preview)
@removed(Versions.v2026_04_01)
@doc("Details of the Credential Policy.")
model PolicyUpdateProperties {
  @doc("The certificate configuration.")
  certificate?: CertificateConfigurationUpdate;
}

@added(Versions.v2026_03_01_preview)
@removed(Versions.v2026_04_01)
@doc("A Credential Policy")
model PolicyUpdate {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Standard ARM resource tags bag with customer-supplied string keys/values, so a Record<string> map is the required shape. PolicyUpdate is @removed as of 2026-04-01 and is not present in the versions shipped by this PR."
  @doc("Resource tags.")
  tags?: Record<string>;

  @doc("The resource-specific properties for this resource.")
  properties?: PolicyUpdateProperties;
}

@@alternateType(
  Microsoft.DeviceRegistry.Policies.update::parameters.properties,
  PolicyUpdate,
  "javascript"
);
