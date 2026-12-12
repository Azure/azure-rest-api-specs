import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-client-generator-core";
import "./main.tsp";

using Azure.ClientGenerator.Core;

/**
 * .NET SDK does not like the model name ends with Response
 */
@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityResponse,
  "CheckNameAvailabilityResult"
);

@@clientName(
  Microsoft.DeviceUpdate,
  "DeviceRegistrySoftwareUpdateMgmtClient",
  "python"
);

// C#-scoped naming, type, and documentation customizations for Azure.ResourceManager.DeviceRegistry.SoftwareUpdate.
@@clientName(
  Microsoft.DeviceUpdate.UpdateInstances.checkNameAvailability,
  "checkUpdateInstanceNameAvailability",
  "csharp"
);

@@clientName(
  Microsoft.DeviceUpdate.ProvisioningState,
  "UpdateInstanceProvisioningState",
  "csharp"
);

@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityRequest,
  "UpdateInstanceNameAvailabilityContent",
  "csharp"
);

@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityRequest.type,
  "ResourceType",
  "csharp"
);

@@alternateType(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityRequest.type,
  Azure.Core.armResourceType,
  "csharp"
);

@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityResponse,
  "UpdateInstanceNameAvailabilityResult",
  "csharp"
);

@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityResponse.nameAvailable,
  "isNameAvailable",
  "csharp"
);

@@clientName(
  Azure.ResourceManager.CommonTypes.CheckNameAvailabilityReason,
  "UpdateInstanceNameUnavailableReason",
  "csharp"
);

@@clientDoc(
  Microsoft.DeviceUpdate.UpdateInstanceProperties,
  "Properties of an Update Instance resource. All properties are read-only and managed by the service.",
  DocumentationMode.replace,
  "csharp"
);

@@clientDoc(
  Microsoft.DeviceUpdate.UpdateInstanceProperties.linking,
  "Account linking information. Populated once this Update Instance is linked to an Azure Device Registry namespace.",
  DocumentationMode.replace,
  "csharp"
);

@@clientDoc(
  Microsoft.DeviceUpdate.AccountLinking,
  "Account linking information for an Update Instance linked to an Azure Device Registry namespace.",
  DocumentationMode.replace,
  "csharp"
);

@@clientDoc(
  Microsoft.DeviceUpdate.AccountLinkingState.Orphaned,
  "The linked Azure Device Registry namespace was deleted. This is a terminal state and the Update Instance cannot be re-linked; the resource is not automatically deleted and must be explicitly deleted.",
  DocumentationMode.replace,
  "csharp"
);
