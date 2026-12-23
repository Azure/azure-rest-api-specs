// cspell:enableCompoundWords
// cspell:words managedonbehalfofconfiguration

import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/rest";
import "@typespec/versioning";
import "../shared/provisioningstate.tsp";
import "../shared/resourceid.tsp";

using Azure.Core;
using Azure.ResourceManager;
using TypeSpec.Versioning;

@doc("Microsoft Mission Resource Provider management API.")
namespace Microsoft.Mission;

@added(Microsoft.Mission.Versions.v2026_11_01_preview)
@doc("Service Catalog Item")
model ServiceCatalogItem {
  @doc("Service name.")
  serviceName: string;

  @doc("Version of the service. If omitted, the newest active version is used, which upgrades an installed service. To keep an installed service unchanged, specify its installed version.")
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  version?: string;

  @doc("Active versions of this service, newest first. Any of these can be set as version. If version is not the first entry, an update is available; if version is not in the list, the installed version is retired.")
  @visibility(Lifecycle.Read)
  availableVersions?: string[];

  @doc("Template spec resource ID.")
  @visibility(Lifecycle.Read)
  templateSpecId?: TemplateSpecResourceId;
}

@added(Microsoft.Mission.Versions.v2026_11_01_preview)
@doc("Describes the properties of a Service Catalog.")
model ServiceCatalogProperties {
  @doc("The status of the last operation.")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  @doc("Managed resource group name.")
  @visibility(Lifecycle.Read)
  managedResourceGroupName?: string;

  @doc("Managed On Behalf Of Configuration.")
  @visibility(Lifecycle.Read)
  managedOnBehalfOfConfiguration?: CommonTypes.ManagedOnBehalfOfConfiguration;

  @doc("Services in the service catalog. Each serviceName (case-insensitive) may appear at most once. On create, omitting services installs every offered service at its newest active version, and an empty list creates an empty catalog. On update, a PUT must include services, and a PUT or PATCH that sends services must list every installed service; a request that omits an installed service is rejected with 400 Bad Request, so services are never removed implicitly. To keep an installed service unchanged, list it with its installed version.")
  @identifiers(#["serviceName"])
  services?: ServiceCatalogItem[];
}

@added(Microsoft.Mission.Versions.v2026_11_01_preview)
@doc("Service Catalog patchable Properties")
model ServiceCatalogPatchProperties {
  @doc("Services to install or update. Each serviceName (case-insensitive) may appear at most once. When sent, the list must include every installed service; a request that omits an installed service is rejected with 400 Bad Request. To keep an installed service unchanged, list it with its installed version. Omitting services leaves the installed services unchanged.")
  @identifiers(#["serviceName"])
  services?: ServiceCatalogItem[];
}

@added(Microsoft.Mission.Versions.v2026_11_01_preview)
@doc("Service Catalog Patch Resource")
model ServiceCatalogPatchModel {
  @doc("The ServiceCatalog resource properties.")
  properties?: ServiceCatalogPatchProperties;

  ...Azure.ResourceManager.Foundations.ArmTagsProperty;
}
