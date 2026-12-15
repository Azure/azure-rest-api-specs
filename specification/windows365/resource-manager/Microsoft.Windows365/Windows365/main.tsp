import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-autorest";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./ServiceConnector.tsp";
import "./client.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

/** Windows 365 Resource Provider management API. */
@armProviderNamespace("Microsoft.Windows365")
@service(#{ title: "Windows365" })
@versioned(Versions)
@armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v5)
namespace Microsoft.Windows365;

/** The available API versions. */
enum Versions {
  /** The 2026-11-01-preview API version. */
  @previewVersion
  v2026_11_01_preview: "2026-11-01-preview",
}

interface Operations extends Azure.ResourceManager.Operations {}
