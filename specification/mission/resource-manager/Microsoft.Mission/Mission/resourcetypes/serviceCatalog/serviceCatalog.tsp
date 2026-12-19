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

  @doc("Version of the service. Omit to use the newest active version.")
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

  @doc("List of services in the service catalog.")
  @identifiers(#[])
  services?: ServiceCatalogItem[];
}

@added(Microsoft.Mission.Versions.v2026_11_01_preview)
@doc("Service Catalog patchable Properties")
model ServiceCatalogPatchProperties {
  @doc("List of services in the service catalog.")
  @identifiers(#[])
  services?: ServiceCatalogItem[];
}

@added(Microsoft.Mission.Versions.v2026_11_01_preview)
@doc("Service Catalog Patch Resource")
model ServiceCatalogPatchModel {
  @doc("The ServiceCatalog resource properties.")
  properties?: ServiceCatalogPatchProperties;

  ...Azure.ResourceManager.Foundations.ArmTagsProperty;
}
