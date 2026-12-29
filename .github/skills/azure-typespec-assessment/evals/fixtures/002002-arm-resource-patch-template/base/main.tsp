import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./cloud-account.tsp";

using Azure.ResourceManager;
using TypeSpec.Versioning;

/** Microsoft.Widget resource provider management API. */
@armProviderNamespace
@service(#{ title: "Widget" })
@versioned(Versions)
@armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v3)
namespace Microsoft.Widget;

/** The available API versions. */
enum Versions {
  v2023_09_15_preview: "2023-09-15-preview",
}
