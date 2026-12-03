import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using Azure.ResourceManager;
using TypeSpec.Versioning;

/**
 * Monitor Management Client
 */
#suppress "@azure-tools/typespec-azure-resource-manager/missing-operations-endpoint" "Operations API was moved to its own service."
@armProviderNamespace("Microsoft.Monitor")
@service(#{ title: "Azure Monitor Workspaces Control Plane API" })
@versioned(Versions)
namespace Microsoft.Monitor;

/**
 * The available API versions.
 */
enum Versions {
  /**
   * The 2025-05-03-preview API version.
   */
  @armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v6)
  @doc("API Version 2025-05-03-preview")
  v2025_05_03: "2025-05-03-preview",

  /**
   * The 2025-10-03-preview API version.
   */
  @armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v6)
  @doc("API Version 2025-10-03-preview")
  v2025_10_03: "2025-10-03-preview",

  /**
   * The 2025-10-03 GA API version.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/version-progression" "Existing API"
  @armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v6)
  @doc("API Version 2025-10-03")
  v2025_10_03_stable: "2025-10-03",

  /**
   * The 2026-09-03-preview API version.
   */
  @armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v6)
  @doc("API Version 2026-09-03-preview")
  v2026_09_03_preview: "2026-09-03-preview",

  /**
   * The 2026-12-03-preview API version.
   */
  @Azure.Core.previewVersion
  @armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v6)
  @doc("API Version 2026-12-03-preview")
  v2026_12_03_preview: "2026-12-03-preview",
}

interface Operations extends Azure.ResourceManager.Operations {}
