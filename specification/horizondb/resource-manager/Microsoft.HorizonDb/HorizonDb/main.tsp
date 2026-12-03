import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./shared.tsp";
import "./capabilities.tsp";
import "./clusters.tsp";
import "./pools.tsp";
import "./firewall-rules.tsp";
import "./private-endpoint-connections.tsp";
import "./private-link-resources.tsp";
import "./parameter-groups.tsp";
import "./default-parameter-groups.tsp";
import "./microsoft-entra-administrators.tsp";
import "./authentications.tsp";
import "./password-authentications.tsp";
import "./microsoft-entra-authentications.tsp";
import "./change-data-capture.tsp";
import "./endpoints.tsp";
import "./maintenance-event.tsp";
import "./nodes.tsp";
import "./log-files.tsp";
import "./client.tsp";

using TypeSpec.Versioning;
using Azure.ResourceManager;
using Azure.Core;

@doc("Azure Resource Provider API for managing HorizonDB clusters, pools, endpoints, nodes, and firewall rules")
@armProviderNamespace
@service(#{ title: "Microsoft HorizonDB Management API" })
@versioned(Versions)
@armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v6)
namespace Microsoft.HorizonDb;

@doc("The available API versions.")
enum Versions {
  @doc("The 2026-10-01-preview API version.")
  @Azure.Core.previewVersion
  v2026_10_01_preview: "2026-10-01-preview",
}

interface Operations extends Azure.ResourceManager.Operations {}
