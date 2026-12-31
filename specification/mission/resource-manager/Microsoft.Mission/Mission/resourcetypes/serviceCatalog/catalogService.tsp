import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/versioning";

using Azure.ResourceManager;
using TypeSpec.Versioning;

@doc("Microsoft Mission Resource Provider management API.")
namespace Microsoft.Mission;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Read-only proxy resource (GET and list only); entries are service-managed and have no provisioning lifecycle."
@added(Microsoft.Mission.Versions.v2026_11_01_preview)
@doc("Properties of a service that can be added to a service catalog.")
model CatalogServiceProperties {
  @doc("Display name of the service.")
  @visibility(Lifecycle.Read)
  displayName: string;

  @doc("Manifest group the service belongs to, e.g. common.")
  @visibility(Lifecycle.Read)
  group?: string;

  @doc("Active versions of the service, ordered newest first. Any of these can be used as services[].version.")
  @visibility(Lifecycle.Read)
  versions: string[];
}
