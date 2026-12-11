import "@typespec/rest";
import "@typespec/http";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "./routes.tsp";
import "./client.tsp";

using TypeSpec.Rest;
using TypeSpec.Http;
using TypeSpec.Versioning;
using Azure.Core;

/**
 * The key vault client performs cryptographic key operations and vault operations against the Key Vault service.
 */
@useAuth(
  OAuth2Auth<[
    {
      type: OAuth2FlowType.implicit,
      authorizationUrl: "https://login.microsoftonline.com/common/oauth2/authorize",
      scopes: ["https://vault.azure.net/.default"],
    }
  ]>
)
@service(#{ title: "KeyVaultClient" })
@versioned(Versions)
@server(
  "{vaultBaseUrl}",
  "The key vault client performs cryptographic key operations and vault operations against the Key Vault service.",
  {
    vaultBaseUrl: url,
  }
)
namespace KeyVault;

/**
 * The available API versions.
 */
enum Versions {
  /**
   * The 7.5 API version.
   */
  `v7.5`: "7.5",

  /**
   * The 7.6-preview.2 API version.
   */
  `v7.6_preview.2`: "7.6-preview.2",

  /**
   * The 7.6 API version.
   */
  `v7.6`: "7.6",

  /**
   * The 2025-06-01-preview API version.
   */
  v2025_06_01_preview: "2025-06-01-preview",

  /**
   * The 2025-07-01 API version.
   */
  v2025_07_01: "2025-07-01",

  /**
   * The 2026-01-01-preview API version.
   */
  v2026_01_01_preview: "2026-01-01-preview",

  /**
   * The 2026-03-01-preview API version.
   */
  v2026_03_01_preview: "2026-03-01-preview",

  /**
   * The 2026-04-01 API version.
   */
  v2026_04_01: "2026-04-01",

  /**
   * The 2026-05-01-preview API version.
   */
  v2026_05_01_preview: "2026-05-01-preview",

  /**
   * The 2026-07-01-preview API version.
   */
  v2026_07_01_preview: "2026-07-01-preview",

  /**
   * The 2027-01-01 API version.
   */
  v2027_01_01: "2027-01-01",
}
