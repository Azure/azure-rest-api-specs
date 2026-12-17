import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Azure.Core;
using LiftrBase;
using LiftrBase.Storage;

@@clientName(MarketplaceDetails.saasResourceId, "SaaSResourceID", "go");

@@clientName(Dell.Storage, "DellStorageMgmtClient", "python");
@@clientName(Dell.Storage, "DellStorageMgmtClient", "java");

// CSharp
@@clientName(FileSystemResource, "DellFileSystem", "csharp");
@@clientName(
  FileSystemResourceProperties,
  "DellFileSystemProperties",
  "csharp"
);
@@clientName(
  Dell.Storage.LatestLinkedSaaSResponse,
  "DellFileSystemLatestLinkedSaasResult",
  "csharp"
);
@@clientName(
  Dell.Storage.LatestLinkedSaaSResponse.saaSResourceId,
  "SaasResourceId",
  "csharp"
);
@@clientName(
  Dell.Storage.LatestLinkedSaaSResponse.isHiddenSaaS,
  "IsHiddenSaas",
  "csharp"
);
@@clientName(
  Dell.Storage.FileSystems.latestLinkedSaaS,
  "GetLatestLinkedSaas",
  "csharp"
);
@@clientName(Capacity, "DellFileSystemCapacity", "csharp");
@@clientName(
  EncryptionIdentityProperties,
  "DellFileSystemEncryptionIdentityProperties",
  "csharp"
);
@@clientName(
  EncryptionIdentityType,
  "DellFileSystemEncryptionIdentityType",
  "csharp"
);
@@clientName(
  EncryptionIdentityUpdateProperties,
  "DellFileSystemEncryptionIdentityPatchProperties",
  "csharp"
);
@@clientName(
  EncryptionProperties,
  "DellFileSystemEncryptionProperties",
  "csharp"
);
@@clientName(
  EncryptionUpdateProperties,
  "DellFileSystemEncryptionPatchProperties",
  "csharp"
);
@@clientName(MarketplaceDetails, "DellFileSystemMarketplaceDetails", "csharp");
@@clientName(
  MarketplaceSubscriptionStatus,
  "DellFileSystemMarketplaceSubscriptionStatus",
  "csharp"
);
@@clientName(ProvisioningState, "DellFileSystemProvisioningState", "csharp");
@@clientName(UserDetails, "DellFileSystemUserDetails", "csharp");
@@clientName(ResourceEncryptionType, "DellFileSystemEncryptionType", "csharp");
@@clientName(
  ResourceEncryptionType.`Microsoft-managed keys (MMK)`,
  "MicrosoftManagedKeysMmk",
  "csharp"
);
@@clientName(
  ResourceEncryptionType.`Customer-managed keys (CMK)`,
  "CustomerManagedKeysCmk",
  "csharp"
);
@@alternateType(
  EncryptionIdentityProperties.identityResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  EncryptionIdentityUpdateProperties.identityResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  FileSystemResourceProperties.delegatedSubnetId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  FileSystemResourceUpdateProperties.delegatedSubnetId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(FileSystemResourceProperties.oneFsUrl, url, "csharp");
@@alternateType(
  FileSystemResourceUpdateProperties.delegatedSubnetId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  FileSystemResourceUpdate.identity,
  Azure.ResourceManager.Foundations.ManagedServiceIdentity,
  "csharp"
);
@@alternateType(
  MarketplaceDetails.saasResourceId,
  armResourceIdentifier,
  "csharp"
);
@@alternateType(
  Dell.Storage.LatestLinkedSaaSResponse.saaSResourceId,
  armResourceIdentifier,
  "csharp"
);
