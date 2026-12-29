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

  @doc("The complete set of services in the service catalog. Each serviceName (case-insensitive) may appear at most once; an empty list means an empty catalog. On create or update, listed services are installed or updated, and installed services not in the list are removed. To keep an installed service unchanged, list it with its installed version; this is accepted even if that version is no longer offered.")
  @identifiers(#["serviceName"])
  services: ServiceCatalogItem[];
}

@added(Microsoft.Mission.Versions.v2026_11_01_preview)
@doc("Service Catalog patchable Properties")
model ServiceCatalogPatchProperties {
  @doc("The complete set of services in the service catalog. When sent, the list replaces the installed services as a whole: listed services are installed or updated, and installed services not in the list are removed; an empty list removes all services. Each serviceName (case-insensitive) may appear at most once. To keep an installed service unchanged, list it with its installed version; this is accepted even if that version is no longer offered. Omitting services leaves the installed services unchanged.")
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
