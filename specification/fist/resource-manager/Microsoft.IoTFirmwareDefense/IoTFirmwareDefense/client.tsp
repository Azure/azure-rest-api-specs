import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;

using Microsoft.IoTFirmwareDefense;

// Keep SDK-only update shapes separate from the service's wire models.
namespace FirmwareAnalysisCustomizations;

@@clientName(
  Microsoft.IoTFirmwareDefense,
  "IoTFirmwareDefenseMgmtClient",
  "python"
);

@@clientName(
  Microsoft.IoTFirmwareDefense,
  "IoTFirmwareDefenseMgmtClient",
  "java"
);

// flatten
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Azure.ResourceManager.TrackedResource.properties,
  "java,python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Azure.ResourceManager.Foundations.ResourceUpdateModel.properties,
  "java,python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Azure.ResourceManager.Foundations.ProxyResourceUpdateModel.properties,
  "java,python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Microsoft.IoTFirmwareDefense.BinaryHardeningResource.properties,
  "java,python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Microsoft.IoTFirmwareDefense.CryptoCertificateResource.properties,
  "java,python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Microsoft.IoTFirmwareDefense.CryptoKeyResource.properties,
  "java,python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Microsoft.IoTFirmwareDefense.CveResource.properties,
  "java,python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Microsoft.IoTFirmwareDefense.Firmware.properties,
  "java,python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Microsoft.IoTFirmwareDefense.PasswordHashResource.properties,
  "java,python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Microsoft.IoTFirmwareDefense.SbomComponentResource.properties,
  "java,python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Microsoft.IoTFirmwareDefense.UsageMetric.properties,
  "java,python"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "property flatten for SDK backward compatibility"
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Microsoft.IoTFirmwareDefense.FirmwareUpdateDefinition.properties,
  "java,python"
);

// AutoRest published these resource stems explicitly. Without the C# names,
// TypeSpec changes the GA types, extension methods, and child accessors.
@@clientName(Workspace, "FirmwareAnalysisWorkspace", "csharp");
@@clientName(Firmware, "IotFirmware", "csharp");
@@clientName(SummaryResource, "FirmwareAnalysisSummary", "csharp");
@@clientName(
  SummaryResourceProperties,
  "FirmwareAnalysisSummaryProperties",
  "csharp"
);
@@clientName(SummaryType, "FirmwareAnalysisSummaryType", "csharp");

// These GA model names distinguish firmware state from other ARM libraries'
// Status, StatusMessage, and ProvisioningState types.
@@clientName(Status, "FirmwareAnalysisStatus", "csharp");
@@clientName(StatusMessage, "FirmwareAnalysisStatusMessage", "csharp");
@@clientName(ProvisioningState, "FirmwareProvisioningState", "csharp");

// The shipped SDK flattened these properties into *Result ResourceData models.
// Keep those names, and name their implementation bags separately to avoid
// colliding with the original TypeSpec property-model names.
@@clientName(BinaryHardeningResource, "BinaryHardeningResult", "csharp");
@@clientName(BinaryHardeningResult, "BinaryHardeningProperties", "csharp");
@@clientName(CryptoCertificateResource, "CryptoCertificateResult", "csharp");
@@clientName(CryptoKeyResource, "CryptoKeyResult", "csharp");
@@clientName(CveResource, "CveResult", "csharp");
@@clientName(CveResult, "CveProperties", "csharp");
@@clientName(PasswordHashResource, "PasswordHashResult", "csharp");
@@clientName(SbomComponentResource, "SbomComponentResult", "csharp");

// Summary payloads are not ArmResource clients. Preserve the GA payload names;
// the newer CVE discriminator needs its own name beside the existing CveSummary.
@@clientName(
  BinaryHardeningSummaryResource,
  "BinaryHardeningSummary",
  "csharp"
);
@@clientName(
  CryptoCertificateSummaryResource,
  "CryptoCertificateSummary",
  "csharp"
);
@@clientName(CryptoKeySummaryResource, "CryptoKeySummary", "csharp");
@@clientName(CveSummaryResource, "CveAnalysisSummary", "csharp");
@@clientName(PasswordHashSummaryResource, "PasswordHashSummary", "csharp");
@@clientName(SbomSummaryResource, "SbomSummary", "csharp");
@@clientName(LatestCveSummaryResource, "LatestCveSummary", "csharp");
@@clientName(
  UnsafeFunctionCallsSummaryResource,
  "UnsafeFunctionCallsSummary",
  "csharp"
);

// New result-only models carry data, not ARM instance operations; Resource
// would incorrectly imply the ArmResource role used by the SDK's clients.
@@clientName(LatestCveResource, "LatestCveData", "csharp");
@@clientName(UnsafeFunctionCallsResource, "UnsafeFunctionCallsData", "csharp");

// Match the published upload and paired-key API, including Uri terminology.
// The service's URL wire names remain unchanged by these C# names.
@@clientName(PairedKey, "CryptoPairedKey", "csharp");
// The common "type" field was published as PairedKeyType, not Type.
@@clientName(PairedKey.type, "PairedKeyType", "csharp");
@@clientName(UrlToken, "FirmwareUriToken", "csharp");
@@clientName(GenerateUploadUrlRequest, "FirmwareUploadUriContent", "csharp");
@@clientName(CryptoKey.keyType, "CryptoKeyType", "csharp");
@@clientName(CryptoKey.usage, "CryptoKeyUsage", "csharp");
@@clientName(CertificateUsage.OCSPSigning, "OcspSigning", "csharp");

// AutoRest exposed setters on these response models. Keep their input usage
// in C# so migrating list-only operations does not remove those GA setters.
@@usage(BinaryHardeningResource, Usage.input | Usage.output, "csharp");
@@usage(CryptoCertificateResource, Usage.input | Usage.output, "csharp");
@@usage(CryptoKeyResource, Usage.input | Usage.output, "csharp");
@@usage(CveResource, Usage.input | Usage.output, "csharp");
@@usage(PasswordHashResource, Usage.input | Usage.output, "csharp");
@@usage(SbomComponentResource, Usage.input | Usage.output, "csharp");
@@usage(SummaryResourceProperties, Usage.input | Usage.output, "csharp");
@@usage(SummaryResource, Usage.input | Usage.output, "csharp");
@@usage(UsageMetric, Usage.input | Usage.output, "csharp");

// The GA workspace patch accepts a SKU without a name. The ARM common Sku
// requires a name for PUT; use a C#-only optional shape for PATCH instead of
// changing the service schema or reusing the required-name PUT constructor.
/** SKU settings for a workspace update, with an optional name. */
model IotFirmwareDefenseSkuUpdate {
  ...OptionalProperties<Azure.ResourceManager.CommonTypes.Sku>;
}
/** The workspace properties that can be updated. */
model WorkspacePatch {
  ...OmitProperties<
    Azure.ResourceManager.Foundations.ResourceUpdateModel<
      Workspace,
      WorkspaceProperties
    >,
    "sku"
  >;

  /** The SKU settings to update. */
  sku?: IotFirmwareDefenseSkuUpdate;
}
@@clientName(WorkspacePatch, "FirmwareAnalysisWorkspacePatch", "csharp");
@@alternateType(
  Workspaces.update::parameters.properties,
  WorkspacePatch,
  "csharp"
);

// AutoRest's explicit operation names are part of the GA contract (notably
// GetBinaryHardeningResults). Inheriting listByFirmware loses the result kind
// when all eight operations are placed on IotFirmwareResource.
@@clientName(
  BinaryHardening.listByFirmware,
  "GetBinaryHardeningResults",
  "csharp"
);
@@clientName(
  CryptoCertificates.listByFirmware,
  "GetCryptoCertificates",
  "csharp"
);
@@clientName(CryptoKeys.listByFirmware, "GetCryptoKeys", "csharp");
@@clientName(Cves.listByFirmware, "GetCves", "csharp");
@@clientName(PasswordHashes.listByFirmware, "GetPasswordHashes", "csharp");
@@clientName(SbomComponents.listByFirmware, "GetSbomComponents", "csharp");
@@clientName(LatestCves.listByFirmware, "GetLatestCves", "csharp");
@@clientName(
  UnsafeFunctionCalls.listByFirmware,
  "GetUnsafeFunctionCalls",
  "csharp"
);

// These new timestamps use the SDK's On suffix, while serialization continues
// to use the service's dateAdded and lastCveDatabaseUpdate fields.
@@clientName(KevProperties.dateAdded, "AddedOn", "csharp");
@@clientName(
  LatestCveSummaryResource.lastCveDatabaseUpdate,
  "LastCveDatabaseUpdatedOn",
  "csharp"
);

// The service's diff fields are changes since the prior analysis, not a
// separate diff object; spell out that meaning on the new C# API.
@@clientName(
  LatestCveSummaryResource.diffCriticalCveCount,
  "CriticalCveCountChange",
  "csharp"
);
@@clientName(
  LatestCveSummaryResource.diffHighCveCount,
  "HighCveCountChange",
  "csharp"
);
@@clientName(
  LatestCveSummaryResource.diffMediumCveCount,
  "MediumCveCountChange",
  "csharp"
);
@@clientName(
  LatestCveSummaryResource.diffLowCveCount,
  "LowCveCountChange",
  "csharp"
);
@@clientName(
  LatestCveSummaryResource.diffUnknownCveCount,
  "UnknownCveCountChange",
  "csharp"
);
@@clientName(
  LatestCveSummaryResource.diffCisaKevCount,
  "CisaKevCountChange",
  "csharp"
);

// AutoRest's x-ms-client-flatten exposed these bags directly in the GA SDK.
// Without the C# scope, existing Data.FileName/ProvisioningState calls break.
// UsageMetric.properties intentionally stays nested, matching the GA surface.
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# workspace properties without an extra Properties wrapper."
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Azure.ResourceManager.TrackedResource.properties,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# workspace patch properties without an extra Properties wrapper."
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Azure.ResourceManager.Foundations.ResourceUpdateModel.properties,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# proxy-resource patch properties without an extra Properties wrapper."
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Azure.ResourceManager.Foundations.ProxyResourceUpdateModel.properties,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# binary hardening result properties."
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  BinaryHardeningResource.properties,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# certificate result properties."
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  CryptoCertificateResource.properties,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# key result properties."
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  CryptoKeyResource.properties,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# CVE result properties."
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  CveResource.properties,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# firmware data properties."
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  Firmware.properties,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# password hash result properties."
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  PasswordHashResource.properties,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# SBOM result properties."
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  SbomComponentResource.properties,
  "csharp"
);
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "Preserve the shipped C# firmware patch properties."
@@Azure.ClientGenerator.Core.Legacy.flattenProperty(
  FirmwareUpdateDefinition.properties,
  "csharp"
);
