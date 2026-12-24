import "@azure-tools/typespec-client-generator-core";
import "./main.tsp";
import "@typespec/http";
import "@typespec/rest";

using Http;
using TypeSpec.Rest;
using Azure.Core;
using Azure.ClientGenerator.Core;
using Azure.ClientGenerator.Core.Legacy;
using Microsoft.CognitiveServices;
using Azure.ResourceManager;

@TypeSpec.Versioning.versioned(Microsoft.CognitiveServices.Versions)
namespace CognitiveServicesClientCustomizations {
  /**
   * Writable Arc deployment content for the JavaScript SDK.
   */
  @TypeSpec.Versioning.added(Versions.v2026_07_15_preview)
  @TypeSpec.Versioning.removed(Versions.v2026_09_01)
  @TypeSpec.Versioning.added(Versions.v2026_09_15_preview)
  @TypeSpec.Versioning.removed(Versions.v2026_11_01)
  @TypeSpec.Versioning.added(Versions.v2026_11_15_preview)
  model ArcDeploymentCreateOrUpdateContent {
    /**
     * Properties used to create or replace an Arc deployment.
     */
    properties: TypeSpec.CreateOrUpdate<ArcDeploymentProperties>;

    /**
     * The Arc deployment SKU.
     */
    sku: ArcDeploymentSku;
  }

  /** The scope used to aggregate available managed compute capacity. */
  @TypeSpec.Versioning.added(Versions.v2026_11_01)
  union CognitiveServicesManagedComputeCapacityOfferScope {
    string,

    /** Capacity aggregated globally. */
    Global: "Global",

    /** Capacity aggregated within a data zone. */
    DataZone: "DataZone",
  }
}

@@clientName(
  Microsoft.CognitiveServices,
  "CognitiveServicesManagementClient",
  "javascript,python"
);

@@clientName(AgentProtocol.A2A, "A2_A", "python");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  ConnectionsListParameters.includeAll,
  false,
  "python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  AgentDeploymentsListParameters.count,
  30,
  "python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  AgentDeploymentsListParameters.orderByAsc,
  false,
  "python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  AgentApplicationsListParameters.count,
  30,
  "python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy decorator required for Python SDK compatibility"
@@Azure.ClientGenerator.Core.Legacy.clientDefaultValue(
  AgentApplicationsListParameters.orderByAsc,
  false,
  "python"
);

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op checkDomainAvailabilityCustom(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...SubscriptionActionScope,
  ...Azure.ResourceManager.Legacy.Provider,
  subdomainName: string,
  type: string,
  kind?: string,
): DomainAvailability;
@@override(
  checkDomainAvailability,
  checkDomainAvailabilityCustom,
  "javascript"
);
#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op checkSkuAvailabilityCustom(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...SubscriptionActionScope,
  ...Azure.ResourceManager.Legacy.Provider,
  ...LocationParameter,
  skus: string[],
  type: string,
  kind: string,
): SkuAvailabilityListResult;
@@override(checkSkuAvailability, checkSkuAvailabilityCustom, "javascript");
#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op calculateModelCapacityCustom(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...Azure.ResourceManager.Legacy.Provider,
  `model`?: DeploymentModel,
  skuName?: string,

  @identifiers(#[])
  workloads?: ModelCapacityCalculatorWorkload[],
): CalculateModelCapacityResult;

@@override(calculateModelCapacity, calculateModelCapacityCustom, "javascript");

// Exclude read-only response fields recursively from the JavaScript PUT input.
@@alternateType(
  ArcDeployments.createOrUpdate::parameters.resource,
  CognitiveServicesClientCustomizations.ArcDeploymentCreateOrUpdateContent,
  "javascript"
);

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op regenerateKeyCustom(
  ...ApiVersionParameter,
  ...SubscriptionIdParameter,
  ...ResourceGroupParameter,
  ...Azure.ResourceManager.Legacy.Provider,

  @path
  @segment("accounts")
  @key
  @pattern("^[a-zA-Z0-9][a-zA-Z0-9_.-]*$")
  @minLength(2)
  @maxLength(64)
  accountName: string,

  keyName: KeyName,
): ApiKeys;
@@override(Accounts.regenerateKey, regenerateKeyCustom, "javascript");

@@clientName(
  PATAuthTypeConnectionProperties,
  "PatAuthTypeConnectionProperties",
  "java"
);
@@clientName(
  SASAuthTypeConnectionProperties,
  "SasAuthTypeConnectionProperties",
  "java"
);
@@clientName(
  AADAuthTypeConnectionProperties,
  "AadAuthTypeConnectionProperties",
  "java"
);

@@clientLocation(checkDomainAvailability, "ManagementClient", "go");
@@clientLocation(checkSkuAvailability, "ManagementClient", "go");
@@clientLocation(calculateModelCapacity, "ManagementClient", "go");
@@clientName(AttachedAksClusters, "AttachedAKSClusters", "go");

@@alternateType(
  Azure.ResourceManager.CommonTypes.Resource.id,
  armResourceIdentifier,
  "csharp"
);
@@clientLocation(
  ModelsOperationGroup.list,
  "CognitiveServicesModels",
  "csharp"
);
@@clientName(ModelsOperationGroup.list, "GetModels", "csharp");
@@clientName(ResourceSkusOperationGroup.list, "GetResourceSkus", "csharp");
@@clientName(
  CommitmentTiersOperationGroup.list,
  "GetCommitmentTiers",
  "csharp"
);

@@clientName(Account, "CognitiveServicesAccount", "csharp");
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Keep the nullable provider properties setter public so PATCH can clear all blocking actions."
@@clientOption(
  CostControlProviderPropertiesPatch,
  "disable-safe-flatten",
  true,
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "RBAC roles for provisioning"
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "RBAC roles for provisioning"
@@clientOption(
  Account,
  "resource-rbac-roles",
  #{
    AzureAIDeveloper: "64702f94-c441-49e6-a78b-ef80e0188fee",
    AzureAIEnterpriseNetworkConnectionApprover: "b556d68e-0be0-4f35-a333-ad7ee1ce17ea",
    AzureAIInferenceDeploymentOperator: "3afb7f49-54cb-416e-8c09-6dc049efa503",
    CognitiveServicesContributor: "25fbc0a9-bd7c-42a3-aa1a-3b75d497ee68",
    CognitiveServicesCustomVisionContributor: "c1ff6cc2-c111-46fe-8896-e0ef812ad9f3",
    CognitiveServicesCustomVisionDeployment: "5c4089e1-6d96-4d2f-b296-c1bc7137275f",
    CognitiveServicesCustomVisionLabeler: "88424f51-ebe7-446f-bc41-7fa16989e96c",
    CognitiveServicesCustomVisionReader: "93586559-c37d-4a6b-ba08-b9f0940c2d73",
    CognitiveServicesCustomVisionTrainer: "0a5ae4ab-0d65-4eeb-be61-29fc9b54394b",
    CognitiveServicesDataReader: "b59867f0-fa02-499b-be73-45a86b5b3e1c",
    CognitiveServicesFaceRecognizer: "9894cab4-e18a-44aa-828b-cb588cd6f2d7",
    CognitiveServicesMetricsAdvisorAdministrator: "cb43c632-a144-4ec5-977c-e80c4affc34a",
    CognitiveServicesOpenAIContributor: "a001fd3d-188f-4b5d-821b-7da978bf7442",
    CognitiveServicesOpenAIUser: "5e0bd9bd-7b93-4f28-af87-19fc36ad61bd",
    CognitiveServicesQnAMakerEditor: "f4cc2bf9-21be-47a1-bdf1-5c5804381025",
    CognitiveServicesQnAMakerReader: "466ccd10-b268-4a11-b098-b4849f024126",
    CognitiveServicesUsagesReader: "bba48692-92b0-4667-a9ad-c31c7b334ac2",
    CognitiveServicesUser: "a97b65f3-24c7-4388-baec-2e87135dc908",
  },
  "csharp"
);
@@alternateType(Account.location, azureLocation, "csharp");
@@alternateType(Account.etag, eTag, "csharp");
@@alternateType(
  Account.identity,
  Azure.ResourceManager.CommonTypes.ManagedServiceIdentity,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Ensure backward compatibility for the .NET SDK"
@@hierarchyBuilding(
  Account,
  Azure.ResourceManager.Foundations.TrackedResource,
  "csharp"
);
@@scope(AccountProperties.internalId, "!csharp"); // Exclude 'internalId' from .NET SDK surface as it's not present in the existing API
@@alternateType(CommitmentPlan.location, azureLocation, "csharp");
@@alternateType(CommitmentPlan.etag, eTag, "csharp");
@@clientName(Deployment, "CognitiveServicesAccountDeployment", "csharp");
@@alternateType(Deployment.etag, eTag, "csharp");
@@alternateType(ArcDeploymentModel.assetId, url, "csharp");
@@clientName(
  RaiAcsAnnotatorDefinition,
  "RaiAcsAnnotatorConfiguration",
  "csharp"
);
@@clientName(AgentApplication, "CognitiveServicesAgentApplication", "csharp");
@@clientName(
  AgenticApplicationProperties,
  "CognitiveServicesAgenticApplicationProperties",
  "csharp"
);
@@clientName(
  AgenticApplicationProvisioningState,
  "CognitiveServicesAgenticApplicationProvisioningState",
  "csharp"
);
@@clientName(AssignedIdentity, "CognitiveServicesAssignedIdentity", "csharp");
@@alternateType(
  UserAssignedIdentity,
  Azure.ResourceManager.CommonTypes.UserAssignedIdentity,
  "csharp"
);
@@clientName(AgentDeployment, "CognitiveServicesAgentDeployment", "csharp");
@@clientName(
  ArcDeploymentVllmParameters,
  "CognitiveServicesArcDeploymentVllmProperties",
  "csharp"
);
@@clientName(
  AgentDeploymentProperties,
  "CognitiveServicesAgentDeploymentProperties",
  "csharp"
);
@@clientName(
  AgentDeploymentProvisioningState,
  "CognitiveServicesAgentDeploymentProvisioningState",
  "csharp"
);
@@clientName(
  AgentDeploymentState,
  "CognitiveServicesAgentDeploymentState",
  "csharp"
);
@@clientName(AgentProtocol, "CognitiveServicesAgentProtocol", "csharp");
@@clientName(
  AgentProtocolVersion,
  "CognitiveServicesAgentProtocolVersion",
  "csharp"
);
@@clientName(AgentReference, "CognitiveServicesAgentReference", "csharp");
@@clientName(
  AgentReferenceProperties,
  "CognitiveServicesAgentReferenceProperties",
  "csharp"
);
@@clientName(EncryptionScope, "CognitiveServicesEncryptionScope", "csharp");
@@alternateType(EncryptionScope.etag, eTag, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Legacy usage decorator to flatten PrivateEndpointConnection.properties for SDK backward compatibility"
@@flattenProperty(
  Microsoft.CognitiveServices.PrivateEndpointConnection.properties,
  "csharp"
);
@@alternateType(
  Azure.ResourceManager.CommonTypes.PrivateEndpoint.id,
  armResourceIdentifier,
  "csharp"
);
@@clientName(
  Microsoft.CognitiveServices.PrivateEndpointConnection,
  "CognitiveServicesPrivateEndpointConnection",
  "csharp"
);
@@alternateType(
  Microsoft.CognitiveServices.PrivateEndpointConnection.location,
  azureLocation,
  "csharp"
);
@@alternateType(
  Microsoft.CognitiveServices.PrivateEndpointConnection.etag,
  eTag,
  "csharp"
);
@@clientName(
  Microsoft.CognitiveServices.PrivateEndpointConnectionProperties,
  "CognitiveServicesPrivateEndpointConnectionProperties",
  "csharp"
);
@@clientName(
  Microsoft.CognitiveServices.PrivateEndpointConnectionProperties.privateLinkServiceConnectionState,
  "ConnectionState",
  "csharp"
);
@@clientName(
  Microsoft.CognitiveServices.PrivateEndpointOutboundRule,
  "CognitiveServicesPrivateEndpointOutboundRule",
  "csharp"
);
@@clientName(
  Microsoft.CognitiveServices.PrivateEndpointOutboundRuleDestination,
  "CognitiveServicesPrivateEndpointOutboundRuleDestination",
  "csharp"
);
@@alternateType(
  Microsoft.CognitiveServices.PrivateEndpointOutboundRuleDestination.serviceResourceId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(Project, "CognitiveServicesProject", "csharp");
@@alternateType(Project.location, azureLocation, "csharp");
@@alternateType(Project.etag, eTag, "csharp");
@@alternateType(
  Project.identity,
  Azure.ResourceManager.CommonTypes.ManagedServiceIdentity,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Ensure backward compatibility for the .NET SDK"
@@hierarchyBuilding(
  Project,
  Azure.ResourceManager.Foundations.TrackedResource,
  "csharp"
);
@@clientName(CapabilityHost, "CognitiveServicesCapabilityHost", "csharp");
@@clientName(
  ConnectionPropertiesV2BasicResource,
  "CognitiveServicesConnection",
  "csharp"
);
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Name constraints for provisioning"
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "Name constraints for provisioning"
@@clientOption(
  ConnectionPropertiesV2BasicResource,
  "resource-name-constraint",
  #{ pattern: "^[a-zA-Z0-9][a-zA-Z0-9_-]{2,32}$" },
  "csharp"
);
// Keep public SDK types while credential visibility excludes ordinary reads.
@@alternateType(AccountWrite, Account);
@@alternateType(AccountPropertiesRead, AccountProperties);
@@alternateType(
  ConnectionPropertiesV2BasicResourceRead,
  ConnectionPropertiesV2BasicResource
);
@@clientName(
  ProjectCapabilityHost,
  "CognitiveServicesProjectScopedCapabilityHost",
  "csharp"
);
@@clientName(
  ProjectCapabilityHostProperties,
  "CognitiveServicesProjectScopedCapabilityHostProperties",
  "csharp"
);

@@clientName(
  AADAuthTypeConnectionProperties,
  "AadAuthTypeConnectionProperties",
  "csharp"
);
@@clientName(AccountModel, "CognitiveServicesAccountModel", "csharp");
@@clientName(AccountProperties, "CognitiveServicesAccountProperties", "csharp");
@@clientName(
  AccountProperties.networkInjections,
  "AIFoundryNetworkInjections",
  "csharp"
);
@@clientName(AccountProperties.dateCreated, "CreatedOn", "csharp");
@@alternateType(AccountProperties.dateCreated, utcDateTime, "csharp");
@@clientName(AccountProperties.deletionDate, "DeletedOn", "csharp");
@@alternateType(AccountProperties.deletionDate, utcDateTime, "csharp");
@@clientName(
  AccountProperties.dynamicThrottlingEnabled,
  "EnableDynamicThrottling",
  "csharp"
);
@@clientName(AccountSku, "CognitiveServicesAccountSku", "csharp");
@@alternateType(AccountSku.resourceType, armResourceType, "csharp");
@@clientName(ApiKeys, "ServiceAccountApiKeys", "csharp");
@@clientName(ApiProperties, "ServiceAccountApiProperties", "csharp");
@@alternateType(ApiProperties.aadClientId, uuid, "csharp");
@@alternateType(ApiProperties.aadTenantId, uuid, "csharp");
@@alternateType(
  ApiProperties.qnaAzureSearchEndpointId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(ApiProperties.statisticsEnabled, "EnableStatistics", "csharp");
@@clientName(ByPassSelection, "TrustedServicesByPassSelection", "csharp");
@@clientName(
  CalculateModelCapacityParameter,
  "CalculateModelCapacityContent",
  "csharp"
);
@@clientName(CallRateLimit, "ServiceAccountCallRateLimit", "csharp");
@@clientName(
  CapabilityHostProperties,
  "CognitiveServicesCapabilityHostProperties",
  "csharp"
);
@@clientName(CapacityConfig, "CognitiveServicesCapacityConfig", "csharp");
@@clientName(
  CheckDomainAvailabilityParameter,
  "CognitiveServicesDomainAvailabilityContent",
  "csharp"
);
@@clientName(CheckDomainAvailabilityParameter.type, "ResourceType", "csharp");
@@alternateType(
  CheckDomainAvailabilityParameter.type,
  armResourceType,
  "csharp"
);
@@clientName(
  CheckSkuAvailabilityParameter,
  "CognitiveServicesSkuAvailabilityContent",
  "csharp"
);
@@clientName(CheckSkuAvailabilityParameter.type, "ResourceType", "csharp");
@@alternateType(CheckSkuAvailabilityParameter.type, armResourceType, "csharp");
@@clientName(
  ConnectionAccessKey,
  "CognitiveServicesConnectionAccessKey",
  "csharp"
);
@@clientName(
  ConnectionCategory,
  "CognitiveServicesConnectionCategory",
  "csharp"
);
@@clientName(ConnectionCategory.ADLSGen2, "AdlsGen2", "csharp");
@@clientName(ConnectionCategory.AzureMariaDb, "AzureMariaDB", "csharp");
@@clientName(ConnectionCategory.AzureMySqlDb, "AzureMySqlDB", "csharp");
@@clientName(ConnectionCategory.AzurePostgresDb, "AzurePostgresDB", "csharp");
@@clientName(ConnectionCategory.AzureSqlDb, "AzureSqlDB", "csharp");
@@clientName(ConnectionCategory.AzureSqlMi, "AzureSqlMI", "csharp");
@@clientName(ConnectionCategory.CosmosDb, "CosmosDB", "csharp");
@@clientName(
  ConnectionCategory.CosmosDbMongoDbApi,
  "CosmosDBMongoDBApi",
  "csharp"
);
@@clientName(ConnectionCategory.MariaDb, "MariaDB", "csharp");
@@clientName(ConnectionCategory.MongoDbAtlas, "MongoDBAtlas", "csharp");
@@clientName(ConnectionCategory.MongoDbV2, "MongoDBV2", "csharp");
@@clientName(ConnectionGroup, "CognitiveServicesConnectionGroup", "csharp");
@@clientName(
  ConnectionManagedIdentity,
  "CognitiveServicesConnectionManagedIdentity",
  "csharp"
);
@@clientName(ConnectionOAuth2, "CognitiveServicesConnectionOAuth2", "csharp");
@@alternateType(ConnectionOAuth2.tenantId, uuid, "csharp");
@@clientName(
  ConnectionPropertiesV2,
  "CognitiveServicesConnectionProperties",
  "csharp"
);
@@clientName(
  ConnectionServicePrincipal,
  "CognitiveServicesConnectionServicePrincipal",
  "csharp"
);
@@alternateType(ConnectionServicePrincipal.tenantId, uuid, "csharp");
@@clientName(
  ConnectionUpdateContent,
  "CognitiveServicesConnectionPatch",
  "csharp"
);
@@clientName(
  ConnectionUsernamePassword,
  "CognitiveServicesConnectionUsernamePassword",
  "csharp"
);
@@clientName(ContentLevel, "RaiPolicyContentLevel", "csharp");
@@clientName(
  DeploymentModel,
  "CognitiveServicesAccountDeploymentModel",
  "csharp"
);
@@clientName(
  DeploymentProperties,
  "CognitiveServicesAccountDeploymentProperties",
  "csharp"
);
@@clientName(
  DeploymentProperties.dynamicThrottlingEnabled,
  "IsDynamicThrottlingEnabled",
  "csharp"
);
@@clientName(
  DeploymentProvisioningState,
  "CognitiveServicesAccountDeploymentProvisioningState",
  "csharp"
);
@@clientName(
  DeploymentScaleSettings,
  "CognitiveServicesAccountDeploymentScaleSettings",
  "csharp"
);
@@clientName(
  DeploymentScaleType,
  "CognitiveServicesAccountDeploymentScaleType",
  "csharp"
);
@@clientName(
  DomainAvailability,
  "CognitiveServicesDomainAvailabilityList",
  "csharp"
);
@@clientName(DomainAvailability.type, "DomainAvailabilityType", "csharp");
@@clientName(
  Microsoft.CognitiveServices.Encryption,
  "ServiceAccountEncryptionProperties",
  "csharp"
);
@@clientName(
  EncryptionScopeProperties,
  "CognitiveServicesEncryptionScopeProperties",
  "csharp"
);
@@clientName(HostingModel, "ServiceAccountHostingModel", "csharp");
@@clientName(IpRule, "CognitiveServicesIPRule", "csharp");
@@clientName(KeyName, "ServiceAccountKeyName", "csharp");
@@clientName(KeySource, "ServiceAccountEncryptionKeySource", "csharp");
@@clientName(
  KeyVaultProperties,
  "CognitiveServicesKeyVaultProperties",
  "csharp"
);
@@alternateType(KeyVaultProperties.identityClientId, uuid, "csharp");
@@alternateType(KeyVaultProperties.keyVaultUri, url, "csharp");
@@clientName(MetricName, "ServiceAccountUsageMetricName", "csharp");
@@clientName(Model, "CognitiveServicesModel", "csharp");
@@clientName(
  ModelDeprecationInfo,
  "ServiceAccountModelDeprecationInfo",
  "csharp"
);
@@clientName(ModelDeprecationInfo.fineTune, "FineTuneOn", "csharp");
@@alternateType(ModelDeprecationInfo.fineTune, utcDateTime, "csharp");
@@clientName(ModelDeprecationInfo.inference, "InferenceOn", "csharp");
@@alternateType(ModelDeprecationInfo.inference, utcDateTime, "csharp");
@@clientName(ModelSku, "CognitiveServicesModelSku", "csharp");
@@clientName(
  MultiRegionSettings,
  "CognitiveServicesMultiRegionSettings",
  "csharp"
);
@@clientName(NetworkInjection, "AIFoundryNetworkInjection", "csharp");
@@alternateType(NetworkInjection.subnetArmId, armResourceIdentifier, "csharp");
@@clientName(NetworkRuleAction, "CognitiveServicesNetworkRuleAction", "csharp");
@@clientName(NetworkRuleSet, "CognitiveServicesNetworkRuleSet", "csharp");
@@clientName(NetworkRuleSet.ipRules, "IPRules", "csharp");
@@clientName(
  NetworkSecurityPerimeter,
  "CognitiveServicesNetworkSecurityPerimeter",
  "csharp"
);
@@alternateType(NetworkSecurityPerimeter.location, azureLocation, "csharp");
@@alternateType(NetworkSecurityPerimeter.perimeterGuid, uuid, "csharp");
@@clientName(
  PATAuthTypeConnectionProperties,
  "PatAuthTypeConnectionProperties",
  "csharp"
);
@@clientName(PatchResourceTags, "CognitiveServicesPatchResourceTags", "csharp");
@@clientName(
  Microsoft.CognitiveServices.PrivateLinkResource,
  "CognitiveServicesPrivateLinkResource",
  "csharp"
);
@@clientName(
  Microsoft.CognitiveServices.PrivateLinkResourceProperties,
  "CognitiveServicesPrivateLinkResourceProperties",
  "csharp"
);
@@clientName(ProjectProperties, "CognitiveServicesProjectProperties", "csharp");
@@clientName(
  ProvisioningIssue,
  "NetworkSecurityPerimeterProvisioningIssue",
  "csharp"
);
@@clientName(
  ProvisioningIssueProperties,
  "NetworkSecurityPerimeterProvisioningIssueProperties",
  "csharp"
);
@@clientName(ProvisioningState, "ServiceAccountProvisioningState", "csharp");
@@clientName(ProvisioningState.ResolvingDNS, "ResolvingDns", "csharp");
@@clientName(
  PublicNetworkAccess,
  "ServiceAccountPublicNetworkAccess",
  "csharp"
);
@@clientName(QuotaLimit, "ServiceAccountQuotaLimit", "csharp");
@@clientName(QuotaUsageStatus, "ServiceAccountQuotaUsageStatus", "csharp");
@@clientName(
  RaiBlocklistItemBulkRequest,
  "RaiBlocklistItemBulkContent",
  "csharp"
);
@@clientName(RegionSetting, "CognitiveServicesRegionSetting", "csharp");
@@clientName(
  RegenerateKeyParameters,
  "RegenerateServiceAccountKeyContent",
  "csharp"
);
@@clientName(
  RequestMatchPattern,
  "ServiceAccountThrottlingMatchPattern",
  "csharp"
);
@@clientName(ResourceBase, "CognitiveServicesResourceBase", "csharp");
@@clientName(
  Microsoft.CognitiveServices.ResourceSku,
  "AvailableCognitiveServicesSku",
  "csharp"
);
@@clientName(
  ResourceSkuRestrictionInfo,
  "CognitiveServicesSkuRestrictionInfo",
  "csharp"
);
@@clientName(
  ResourceSkuRestrictions,
  "CognitiveServicesSkuRestrictions",
  "csharp"
);
@@clientName(ResourceSkuRestrictions.type, "RestrictionsType", "csharp");
@@clientName(
  ResourceSkuRestrictionsReasonCode,
  "CognitiveServicesSkuRestrictionReasonCode",
  "csharp"
);
@@clientName(
  ResourceSkuRestrictionsType,
  "CognitiveServicesSkuRestrictionsType",
  "csharp"
);
@@clientName(RoutingMethods, "CognitiveServicesRoutingMethod", "csharp");
@@clientName(ScenarioType, "AIFoundryNetworkInjectionScenarioType", "csharp");
@@clientName(SkuAvailability, "CognitiveServicesSkuAvailabilityList", "csharp");
@@clientName(SkuAvailability.type, "SkuAvailabilityType", "csharp");
@@clientName(SkuAvailability.skuAvailable, "IsSkuAvailable", "csharp");
@@clientName(SkuCapability, "CognitiveServicesSkuCapability", "csharp");
@@clientName(SkuChangeInfo, "CognitiveServicesSkuChangeInfo", "csharp");
@@clientName(SkuChangeInfo.lastChangeDate, "LastChangedOn", "csharp");
@@alternateType(SkuChangeInfo.lastChangeDate, utcDateTime, "csharp");
@@clientName(SkuResource, "CognitiveServicesResourceSku", "csharp");
@@clientName(SkuTier, "CognitiveServicesSkuTier", "csharp");
@@clientName(ThrottlingRule, "ServiceAccountThrottlingRule", "csharp");
@@clientName(
  ThrottlingRule.dynamicThrottlingEnabled,
  "IsDynamicThrottlingEnabled",
  "csharp"
);
@@clientName(UnitType, "ServiceAccountUsageUnitType", "csharp");
@@clientName(
  Microsoft.CognitiveServices.Usage,
  "ServiceAccountUsage",
  "csharp"
);
@@alternateType(
  Microsoft.CognitiveServices.Usage.type,
  armResourceType,
  "csharp"
);
@@clientName(UserOwnedStorage, "ServiceAccountUserOwnedStorage", "csharp");
@@alternateType(UserOwnedStorage.resourceId, armResourceIdentifier, "csharp");
@@alternateType(UserOwnedStorage.identityClientId, uuid, "csharp");
@@clientName(
  VirtualNetworkRule,
  "CognitiveServicesVirtualNetworkRule",
  "csharp"
);
@@alternateType(VirtualNetworkRule.id, armResourceIdentifier, "csharp");
@@clientName(
  ManagedNetworkProvisionStatus.status,
  "ManagedNetworkStatus",
  "csharp"
);
@@clientName(
  ManagedNetworkSettingsPropertiesBasicResource,
  "CognitiveServicesManagedNetworkSettings",
  "csharp"
);
@@clientName(
  ManagedNetworkSettingsProperties,
  "CognitiveServicesManagedNetworkSettingsProperties",
  "csharp"
);
@@clientName(
  OutboundRuleBasicResource,
  "CognitiveServicesOutboundRuleBasic",
  "csharp"
);
@@clientName(
  OutboundRule,
  "CognitiveServicesOutboundRuleBasicProperties",
  "csharp"
);
@@clientName(QuotaTier, "CognitiveServicesQuotaTier", "csharp");
@@clientName(
  QuotaTierProperties,
  "CognitiveServicesQuotaTierProperties",
  "csharp"
);
@@clientName(CommitmentPeriod.startDate, "StartOn", "csharp");
@@alternateType(CommitmentPeriod.startDate, utcDateTime, "csharp");
@@clientName(CommitmentPeriod.endDate, "EndOn", "csharp");
@@alternateType(CommitmentPeriod.endDate, utcDateTime, "csharp");
@@alternateType(CommitmentPlanProperties.commitmentPlanGuid, uuid, "csharp");
@@clientName(FirewallSku, "CognitiveServicesFirewallSku", "csharp");
@@clientName(FqdnOutboundRule, "CognitiveServicesFqdnOutboundRule", "csharp");
@@clientName(
  HostedAgentDeployment,
  "CognitiveServicesHostedAgentDeployment",
  "csharp"
);
@@clientName(IdentityKind, "CognitiveServicesIdentityKind", "csharp");
@@clientName(
  IdentityManagementType,
  "CognitiveServicesIdentityManagementType",
  "csharp"
);
@@clientName(
  IdentityProvisioningState,
  "CognitiveServicesIdentityProvisioningState",
  "csharp"
);
@@clientName(IsolationMode, "CognitiveServicesIsolationMode", "csharp");
@@clientName(
  ManagedAgentDeployment,
  "CognitiveServicesManagedAgentDeployment",
  "csharp"
);
@@clientName(
  ManagedNetworkKind,
  "CognitiveServicesManagedNetworkKind",
  "csharp"
);
@@clientName(
  ManagedNetworkProvisioningState,
  "CognitiveServicesManagedNetworkProvisioningState",
  "csharp"
);
@@clientName(
  ManagedNetworkProvisionOptions,
  "CognitiveServicesManagedNetworkProvisionConfig",
  "csharp"
);
@@clientName(
  FoundryAutoUpgrade.plannedByMicrosoft,
  "IsPlannedByMicrosoft",
  "csharp"
);
@@clientName(
  ManagedNetworkProvisionStatus,
  "CognitiveServicesManagedNetworkProvisionStatus",
  "csharp"
);
@@clientName(
  ManagedNetworkSettingsBasicResource,
  "CognitiveServicesManagedNetworkSettingsContent",
  "csharp"
);
@@clientName(
  ManagedNetworkSettings,
  "CognitiveServicesManagedNetworkConfiguration",
  "csharp"
);
@@clientName(
  ManagedNetworkSettingsEx,
  "CognitiveServicesManagedNetworkConfigurationExtended",
  "csharp"
);
@@clientName(
  ManagedNetworkStatus,
  "CognitiveServicesManagedNetworkStatus",
  "csharp"
);
@@clientName(DeploymentRouting, "CognitiveServicesDeploymentRouting", "csharp");
@@clientName(DeprecationStatus, "CognitiveServicesDeprecationStatus", "csharp");
@@clientName(
  OutboundRuleListResult,
  "CognitiveServicesOutboundRuleListResult",
  "csharp"
);
@@alternateType(
  ModelCapacityListResultValueItem.location,
  azureLocation,
  "csharp"
);

@@alternateType(RaiBlocklist.etag, eTag, "csharp");
@@alternateType(RaiBlocklistItem.etag, eTag, "csharp");
@@alternateType(CommitmentPlanAccountAssociation.etag, eTag, "csharp");
@@alternateType(RaiExternalSafetyProviderSchema.etag, eTag, "csharp");
@@alternateType(RaiPolicy.etag, eTag, "csharp");
@@alternateType(RaiToolLabel.etag, eTag, "csharp");
@@alternateType(RaiTopic.etag, eTag, "csharp");
@@alternateType(DefenderForAISetting.etag, eTag, "csharp");
@@clientName(DeploymentState, "CognitiveServicesDeploymentState", "csharp");
@@alternateType(
  Azure.ResourceManager.LocationParameter.location,
  azureLocation,
  "csharp"
);
@@clientName(
  CommitmentPlanOperationGroup.listPlansBySubscription,
  "GetCognitiveServicesCommitmentPlans",
  "csharp"
);
@@clientName(Accounts.list, "GetCognitiveServicesAccounts", "csharp");
@@clientName(Accounts.listUsages, "GetUsages", "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "This operation is pageable for .Net SDK"
@@markAsPageable(Accounts.listUsages, "csharp");
@@clientName(Accounts.listSkus, "GetSkus", "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "This operation is pageable for .Net SDK"
@@markAsPageable(Accounts.listSkus, "csharp");
@@clientName(Accounts.listModels, "GetModels", "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "This operation is pageable for .Net SDK"
@@markAsPageable(checkSkuAvailability, "csharp");
@@clientName(
  Accounts.privateLinkResourcesList,
  "GetPrivateLinkResources",
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "This operation is pageable for .Net SDK"
@@markAsPageable(Accounts.privateLinkResourcesList, "csharp");
@@alternateType(
  AgentReferenceResourceArmPaginatedResult.value,
  AgentReference[],
  "csharp"
);
@@alternateType(
  AgentReferenceResourceArmPaginatedResult.nextLink,
  string,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "This operation is pageable for .Net SDK"
@@markAsPageable(AgentApplications.listAgents, "csharp");
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "This operation is pageable for .Net SDK"
@@markAsPageable(PrivateEndpointConnections.list, "csharp");
@@clientName(RaiBlocklists.batchAdd, "BatchAddRaiBlocklistItem", "csharp");
@@clientName(RaiBlocklists.batchAdd::parameters.body, "content", "csharp");
@@clientName(
  RaiBlocklists.batchDelete,
  "BatchDeleteRaiBlocklistItem",
  "csharp"
);
@@clientName(
  LocationBasedModelCapacitiesOperationGroup.list,
  "GetLocationBasedModelCapacities",
  "csharp"
);
@@clientName(UsagesOperationGroup.list, "GetUsages", "csharp");
@@clientName(
  ModelCapacitiesOperationGroup.list,
  "GetModelCapacities",
  "csharp"
);
@@clientName(
  DeletedAccounts.list,
  "GetCognitiveServicesDeletedAccounts",
  "csharp"
);
@@clientName(
  ManagedNetworkSettingsPropertiesBasicResources.post,
  "UpdateOutboundRules",
  "csharp"
);
@@clientName(RaiActionType.BLOCKING, "Blocking", "csharp");
@@clientName(RaiActionType.ANNOTATING, "Annotating", "csharp");
@@clientName(RaiActionType.HITL, "Hitl", "csharp");
@@clientName(RaiActionType.RETRY, "Retry", "csharp");
@@alternateType(
  RaiMonitorConfig.adxStorageResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(RaiMonitorConfig.identityClientId, uuid, "csharp");
@@clientName(RaiPolicyProperties.type, "PolicyType", "csharp");
@@clientName(ServiceTier, "CognitiveServicesDeploymentServiceTier", "csharp");
@@clientName(TierUpgradePolicy, "CognitiveServicesTierUpgradePolicy", "csharp");
@@clientName(
  TrafficRoutingProtocol,
  "CognitiveServicesTrafficRoutingProtocol",
  "csharp"
);
@@clientName(
  TrafficRoutingRule,
  "CognitiveServicesTrafficRoutingRule",
  "csharp"
);
@@clientName(
  UpgradeAvailabilityStatus,
  "QuotaTierUpgradeAvailabilityStatus",
  "csharp"
);
@@alternateType(UserOwnedAmlWorkspace.identityClientId, uuid, "csharp");
@@alternateType(
  UserOwnedAmlWorkspace.resourceId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(
  VersionedAgentReference,
  "CognitiveServicesVersionedAgentReference",
  "csharp"
);
@@alternateType(
  CommitmentPlanAssociation.commitmentPlanId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(
  ReplacementConfig,
  "CognitiveServicesModelReplacementConfiguration",
  "csharp"
);
@@clientName(RoutingMode, "CognitiveServicesRoutingMode", "csharp");
@@clientName(
  ServiceTagOutboundRule,
  "CognitiveServicesServiceTagOutboundRule",
  "csharp"
);
@@clientName(
  ServiceTagOutboundRuleDestination,
  "CognitiveServicesServiceTagOutboundRuleDestination",
  "csharp"
);
@@clientName(
  RuleAction,
  "CognitiveServicesServiceTagOutboundRuleAction",
  "csharp"
);
@@clientName(
  RuleCategory,
  "CognitiveServicesServiceTagOutboundRuleCategory",
  "csharp"
);
@@clientName(
  RuleStatus,
  "CognitiveServicesServiceTagOutboundRuleStatus",
  "csharp"
);
@@clientName(RaiSafetyProviderConfig.blocking, "IsBlocking", "csharp");
@@clientName(RaiTopicConfig.blocking, "IsBlocking", "csharp");
@@clientName(RaiBlocklistConfig.blocking, "IsBlocking", "csharp");
@@clientName(RaiPolicyContentFilter.blocking, "IsBlocking", "csharp");
@@clientName(RaiPolicyContentFilter.enabled, "IsEnabled", "csharp");
@@clientName(QuotaScopeType, "CognitiveServicesQuotaScopeType", "csharp");

@@scope(ComputeOperations.get, "!csharp"); // Core lib supports query operation status, so scope out this operation for .NET.

@@usage(
  NetworkSecurityPerimeterConfiguration,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  RaiContentFilter,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  BillingMeterInfo,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  AccountModel,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  CapacityConfig,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  ModelSku,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  NetworkSecurityPerimeter,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  Microsoft.CognitiveServices.PrivateLinkResource,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  ModelSkuCapacityProperties,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  NetworkSecurityPerimeterAccessRule,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  NetworkSecurityPerimeterAccessRuleProperties,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  NetworkSecurityPerimeterConfigurationAssociationInfo,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  NetworkSecurityPerimeterConfigurationProperties,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  NetworkSecurityPerimeterProfileInfo,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  ProvisioningIssue,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  ProvisioningIssueProperties,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  RaiContentFilterProperties,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  ModelCapacityListResultValueItem,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);
@@usage(
  CallRateLimit,

    | Azure.ClientGenerator.Core.Usage.input
    | Azure.ClientGenerator.Core.Usage.output,
  "csharp"
);

@@access(AbusePenalty, Access.public, "csharp");
@@access(ApiProperties, Access.public, "csharp");
@@access(CallRateLimit, Access.public, "csharp");
@@access(CommitmentPlanAssociation, Access.public, "csharp");
@@access(KeyVaultProperties, Access.public, "csharp");
@@access(MultiRegionSettings, Access.public, "csharp");
@@access(NetworkRuleSet, Access.public, "csharp");
@@access(ProvisioningState, Access.public, "csharp");
@@access(PublicNetworkAccess, Access.public, "csharp");
@@access(QuotaLimit, Access.public, "csharp");
@@access(RaiMonitorConfig, Access.public, "csharp");
@@access(Sku, Access.public, "csharp");
@@access(SkuCapability, Access.public, "csharp");
@@access(SkuChangeInfo, Access.public, "csharp");
@@access(UserOwnedAmlWorkspace, Access.public, "csharp");
@@access(UserOwnedStorage, Access.public, "csharp");

// --- C# SDK review comment resolutions ---

// Resource renames: add service context to generic names
@@clientName(Compute, "CognitiveServicesCompute", "csharp");
@@clientName(ComputeProperties, "CognitiveServicesComputeProperties", "csharp");
@@clientName(Workbench, "CognitiveServicesWorkbench", "csharp");
@@clientName(
  WorkbenchProperties,
  "CognitiveServicesWorkbenchProperties",
  "csharp"
);
@@alternateType(
  ContainerInstanceComputeProperties.targetClusterId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  WorkbenchProperties.targetClusterId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  WorkbenchUpdateProperties.targetClusterId,
  armResourceIdentifier,
  "csharp"
);

// Model renames: suffix fixes and generic name resolution
@@clientName(
  EvaluateDeploymentPoliciesRequest,
  "EvaluateDeploymentPoliciesContent",
  "csharp"
);
@@clientName(
  EvaluateDeploymentPoliciesResponse,
  "EvaluateDeploymentPoliciesResult",
  "csharp"
);
@@clientName(
  AdapterDeploymentLastOperation,
  "CognitiveServicesAdapterDeploymentLastOperationInfo",
  "csharp"
);
@@clientName(RaiAcsRegoPolicyDefinition, "RaiAcsRegoPolicy", "csharp");
@@clientName(RaiAcsToolDefinition, "RaiAcsTool", "csharp");
@@clientName(Identity, "CognitiveServicesComputeIdentity", "csharp");
@@alternateType(Identity.tenantId, uuid, "csharp");
@@alternateType(Identity.principalId, uuid, "csharp");
@@alternateType(
  ResourceIdentityType,
  Azure.ResourceManager.CommonTypes.ManagedServiceIdentityType,
  "csharp"
);
@@clientName(Pool, "CognitiveServicesComputePool", "csharp");
@@clientName(
  ConnectivityEndpoints,
  "CognitiveServicesComputeConnectivityEndpoints",
  "csharp"
);
@@clientName(SshSettings, "CognitiveServicesComputeSshSettings", "csharp");
@@clientName(SafetyProviderConfig, "RaiSafetyProviderSourceConfig", "csharp");
@@clientName(
  AgentHostingConfiguration,
  "FoundryAgentHostingConfiguration",
  "csharp"
);
@@clientName(
  ManagedClusterAgentHostingConfiguration,
  "ManagedClusterFoundryAgentHostingConfiguration",
  "csharp"
);
@@clientName(ToolControls, "CognitiveServicesProjectToolControls", "csharp");
@@clientName(
  ToolControlEntry,
  "CognitiveServicesProjectToolControlEntry",
  "csharp"
);
@@clientName(
  ToolControlsDefaultAction,
  "CognitiveServicesProjectToolControlsDefaultAction",
  "csharp"
);
@@clientName(
  ToolControlType,
  "CognitiveServicesProjectToolControlType",
  "csharp"
);
@@clientName(
  WorkbenchUpdateProperties,
  "CognitiveServicesWorkbenchPatchProperties",
  "csharp"
);
@@clientName(WorkbenchStatus, "CognitiveServicesWorkbenchStatus", "csharp");
@@clientName(
  WorkbenchProvisioningState,
  "CognitiveServicesWorkbenchProvisioningState",
  "csharp"
);

// Property renames: boolean prefix and DateTimeOffset suffix conventions
@@clientName(
  AccountProperties.storedCompletionsDisabled,
  "IsStoredCompletionsDisabled",
  "csharp"
);
@@clientName(
  AccountProperties.a365LoggingEnabled,
  "IsA365LoggingEnabled",
  "csharp"
);
@@clientName(
  ManagedComputeDeploymentProvisioningDetails.lastOperationTimestamp,
  "LastOperationOn",
  "csharp"
);
@@clientName(
  ArcDeploymentProvisioningDetails.lastOperationTimestamp,
  "LastOperationOn",
  "csharp"
);
@@clientName(
  ArcDeploymentVllmParameters.enforceEager,
  "IsEagerExecutionEnforced",
  "csharp"
);
@@clientName(SshSettings.adminEnabled, "IsAdminEnabled", "csharp");
@@clientName(AttachedAksClusterListItem.type, "ResourceType", "csharp");
@@clientName(
  AttachedAksClusterHealthComponent.lastObservedAtUtc,
  "LastObservedOn",
  "csharp"
);
@@clientName(
  AttachedAksClusterHealthStatus.lastObservedAtUtc,
  "LastObservedOn",
  "csharp"
);
@@clientName(
  AttachedAksClusterProjectBinding.kubeRayReady,
  "IsKubeRayReady",
  "csharp"
);
@@clientName(
  AttachedAksClusterProjectBinding.foundryNativeReady,
  "IsFoundryNativeReady",
  "csharp"
);
@@clientName(AttachedAksClusterCapabilityStatus.ready, "IsReady", "csharp");
@@clientName(
  AttachedAksClusterReadinessStatus.connectorReady,
  "IsConnectorReady",
  "csharp"
);
@@clientName(
  AttachedAksClusterHealthStatus.newWorkAdmissionAllowed,
  "IsNewWorkAdmissionAllowed",
  "csharp"
);
@@clientName(
  AttachedAksClusterStatus.connectorObservedAtUtc,
  "ConnectorObservedOn",
  "csharp"
);
@@clientName(
  AttachedAksClusterStatus.lastUpdatedTimeUtc,
  "LastUpdatedOn",
  "csharp"
);

// Type changes: use standard ARM types for etag, location, identity
@@alternateType(AttachedAksClusterListItem.type, armResourceType, "csharp");
@@alternateType(ArcDeployment.etag, eTag, "csharp");
@@alternateType(Compute.etag, eTag, "csharp");
@@alternateType(ComputeProperties.location, azureLocation, "csharp");
@@alternateType(
  Compute.identity,
  Azure.ResourceManager.CommonTypes.ManagedServiceIdentity,
  "csharp"
);
@@alternateType(Workbench.etag, eTag, "csharp");
@@alternateType(Workbench.location, azureLocation, "csharp");

// Prefix generic type names with service context (2026-05-15-preview)
@@clientName(VmPriority, "CognitiveServicesVmPriority", "csharp");
@@clientName(
  DeploymentSizeCapacity,
  "CognitiveServicesManagedComputeDeploymentSizeCapacity",
  "csharp"
);
@@clientName(
  CertificateBundleReference,
  "CognitiveServicesCertificateBundleReference",
  "csharp"
);
@@clientName(
  TrustedCertificateSource,
  "CognitiveServicesTrustedCertificateSource",
  "csharp"
);
@@clientName(
  TrustedCertificateSourceType,
  "CognitiveServicesTrustedCertificateSourceType",
  "csharp"
);
@@clientName(
  ManagedComputeCapacities.list,
  "GetCognitiveServicesManagedComputeCapacities",
  "csharp"
);
@@clientName(
  ManagedComputeCapacity,
  "CognitiveServicesManagedComputeCapacity",
  "csharp"
);
@@clientName(
  ManagedComputeCapacityProperties,
  "CognitiveServicesManagedComputeCapacityProperties",
  "csharp"
);
@@clientName(
  ManagedComputeUsage,
  "CognitiveServicesManagedComputeUsage",
  "csharp"
);
@@clientName(
  PolicyEvaluationOutcome,
  "DeploymentPolicyEvaluationOutcome",
  "csharp"
);
@@clientName(
  PolicyAssignmentEvaluationDetails,
  "DeploymentPolicyAssignmentEvaluationDetails",
  "csharp"
);
@@clientName(
  PolicyExpressionEvaluationDetails,
  "DeploymentPolicyExpressionEvaluationDetails",
  "csharp"
);
@@clientName(
  ApplicationAuthorizationPolicy,
  "CognitiveServicesApplicationAuthorizationPolicy",
  "csharp"
);
@@clientName(
  ApplicationTrafficRoutingPolicy,
  "CognitiveServicesApplicationTrafficRoutingPolicy",
  "csharp"
);
@@clientName(
  ClusterComputeProperties,
  "CognitiveServicesClusterComputeProperties",
  "csharp"
);
@@clientName(
  RoleBasedBuiltInAuthorizationPolicy,
  "CognitiveServicesRoleBasedBuiltInAuthorizationPolicy",
  "csharp"
);
@@alternateType(
  Workbench.identity,
  Azure.ResourceManager.CommonTypes.ManagedServiceIdentity,
  "csharp"
);
@@alternateType(ManagedComputeDeployment.etag, eTag, "csharp");
@@alternateType(
  ManagedComputeCapacityProperties.location,
  azureLocation,
  "csharp"
);

// Additional renames: add CognitiveServices prefix for consistency
@@clientName(
  ManagedComputeDeployment,
  "CognitiveServicesManagedComputeDeployment",
  "csharp"
);
@@clientName(
  ManagedComputeDeploymentProperties,
  "CognitiveServicesManagedComputeDeploymentProperties",
  "csharp"
);
@@clientName(
  ManagedComputeDeploymentInfo,
  "CognitiveServicesManagedComputeDeploymentInfo",
  "csharp"
);
@@clientName(
  ManagedComputeDeploymentProvisioningDetails,
  "CognitiveServicesManagedComputeDeploymentProvisioningDetails",
  "csharp"
);
@@clientName(
  ManagedComputeDeploymentRoutes,
  "CognitiveServicesManagedComputeDeploymentRoutes",
  "csharp"
);
@@clientName(
  ComputeProvisioningState,
  "CognitiveServicesComputeProvisioningState",
  "csharp"
);
@@clientName(
  AccountCostControl,
  "CognitiveServicesAccountCostControl",
  "csharp"
);
@@clientName(
  ProjectCostControl,
  "CognitiveServicesProjectCostControl",
  "csharp"
);
@@alternateType(AdapterDeployment.etag, eTag, "csharp");
@@alternateType(RaiBinding.etag, eTag, "csharp");
@@alternateType(RaiRego.etag, eTag, "csharp");
@@alternateType(
  ClusterComputeProperties.subnetArmId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  ManagedComputeDeploymentInfo.deploymentId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  ManagedComputeDeploymentInfo.projectId,
  armResourceIdentifier,
  "csharp"
);
@@clientName(
  CapabilitySettings,
  "CognitiveServicesAgentCapabilitySettings",
  "csharp"
);
@@clientName(ConnectionCategory.OpenAPI, "OpenApi", "csharp");
@@clientName(
  RaiPolicyCustomExternalSafetyProviderReference.blocking,
  "IsBlocking",
  "csharp"
);

@@alternateType(
  ManagedComputeCapacityListParameters.deploymentId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  ManagedComputeCapacityListParameters.location,
  azureLocation,
  "csharp"
);
@@alternateType(
  DeploymentProperties.contextCacheContainerId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  ManagedComputeCapacityProperties.offerScope,
  CognitiveServicesClientCustomizations.CognitiveServicesManagedComputeCapacityOfferScope,
  "csharp"
);
@@clientName(
  RaiEgressHeaderValueRef,
  "RaiEgressHeaderValueReference",
  "csharp"
);
@@clientName(
  RaiEgressManagedIdentityRef,
  "RaiEgressManagedIdentityReference",
  "csharp"
);
@@clientName(RaiEgressSecretRef, "RaiEgressSecretReference", "csharp");
@@clientName(RaiEgressHeaderTransform.valueRef, "ValueReference", "csharp");
@@clientName(RaiEgressHeaderValueRef.secretRef, "SecretReference", "csharp");
@@clientName(
  RaiEgressHeaderValueRef.managedIdentityRef,
  "ManagedIdentityReference",
  "csharp"
);

// C# naming and type alignment for the 2026-11-15-preview models
@@clientName(AttachedAksClusterCapability.aiManager, "AIManager", "csharp");
@@clientName(AttachedAksClusterCapability.kuberay, "KubeRay", "csharp");
@@clientName(
  AttachedAksClusterAiManagerStatus,
  "AttachedAksClusterAIManagerStatus",
  "csharp"
);
@@clientName(AttachedAksClusterStatus.aiManager, "AIManager", "csharp");
@@alternateType(AttachedAksClusterIdentityStatus.clientId, uuid, "csharp");
@@alternateType(AttachedAksClusterIdentityStatus.principalId, uuid, "csharp");
@@alternateType(AttachedAksClusterIdentityStatus.tenantId, uuid, "csharp");
@@alternateType(
  AttachedAksClusterAccountIdentityStatus.principalId,
  uuid,
  "csharp"
);
@@alternateType(
  AttachedAksClusterAccountIdentityStatus.tenantId,
  uuid,
  "csharp"
);
@@alternateType(
  AttachedAksClusterConnectorRegistration.connectorClientId,
  uuid,
  "csharp"
);
@@alternateType(
  AttachedAksClusterConnectorRegistration.connectorTenantId,
  uuid,
  "csharp"
);
@@alternateType(
  AttachedAksClusterConnectorRegistration.projectLocation,
  azureLocation,
  "csharp"
);
@@alternateType(
  AttachedAksClusterListProperties.projectLocation,
  azureLocation,
  "csharp"
);
@@alternateType(
  AttachedAksClusterProjectBinding.workloadIdentityClientId,
  uuid,
  "csharp"
);
@@clientName(ToolControlType.a2a, "A2A", "csharp");
@@clientName(ToolControlType.a2a_preview, "A2APreview", "csharp");
@@clientName(ToolControlType.azure_ai_search, "AzureAISearch", "csharp");
@@clientName(ToolControlType.openapi, "OpenApi", "csharp");
@@clientName(
  ToolControlType.fabric_dataagent_preview,
  "FabricDataAgentPreview",
  "csharp"
);
@@clientName(
  ToolControlType.sharepoint_grounding_preview,
  "SharePointGroundingPreview",
  "csharp"
);
@@clientName(ToolControlType.work_iq_preview, "WorkIQPreview", "csharp");
@@clientName(ToolControlType.fabric_iq_preview, "FabricIQPreview", "csharp");
@@clientName(ToolControlType.web_iq_preview, "WebIQPreview", "csharp");
@@clientName(CostControlNotification.enabled, "IsEnabled", "csharp");
@@alternateType(
  ManagedComputeDeploymentProperties.computeId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(ArcDeploymentProperties.inferenceEndpoint, url, "csharp");
@@alternateType(WorkbenchProperties.webEndpoint, url, "csharp");
@@alternateType(
  ContainerInstanceComputeProperties.idleTimeBeforeShutdown,
  duration,
  "csharp"
);
@@alternateType(WorkbenchProperties.idleTimeBeforeShutdown, duration, "csharp");
@@alternateType(
  WorkbenchUpdateProperties.idleTimeBeforeShutdown,
  duration,
  "csharp"
);
@@clientName(
  RaiAcsModerationBindingExtension.harmConfigs,
  "HarmConfigurations",
  "csharp"
);
@@clientName(
  RaiAcsHarmConfiguration.harmConfigId,
  "HarmConfigurationId",
  "csharp"
);
@@clientName(RaiPolicyFormat.ACS, "Acs", "csharp");
