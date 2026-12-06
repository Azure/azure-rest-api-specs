import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "./routes.tsp";
import "./client.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;

@service(#{ title: "ContentSafety Service" })
@versioned(ContentSafety.Versions)
@useAuth(

    | ApiKeyAuth<ApiKeyLocation.header, "Ocp-Apim-Subscription-Key">
    | OAuth2Auth<[
        {
          type: OAuth2FlowType.clientCredentials,
          tokenUrl: "https://login.microsoftonline.com/common/oauth2/v2.0/token",
          refreshUrl: "https://login.microsoftonline.com/common/oauth2/v2.0/token",
          scopes: ["https://cognitiveservices.azure.com/.default"],
        }
      ]>
)
@server(
  "{endpoint}/contentsafety",
  "Analyze harmful content",
  {
    @doc("""
      Supported Cognitive Services endpoints (protocol and hostname, for example:
      https://<resource-name>.cognitiveservices.azure.com).
      """)
    endpoint: url,
  }
)
@doc("Analyze harmful content")
namespace ContentSafety;

enum Versions {
  v2023_10_01: "2023-10-01",
  v2024_09_01: "2024-09-01",

  @doc("Public preview that adds the synchronous Unified Moderate operation.")
  v2026_09_01_preview: "2026-09-01-preview",

  @doc("Public preview that evolves Unified Moderate to canonical Agent Hooks context evaluation while preserving previously released contracts.")
  v2026_10_15_preview: "2026-10-15-preview",

  @doc("Public preview that adds optional category descriptions to text analysis.")
  @Azure.Core.previewVersion
  v2027_02_01_preview: "2027-02-01-preview",
}
