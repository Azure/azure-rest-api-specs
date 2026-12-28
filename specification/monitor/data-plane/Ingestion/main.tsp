import "@typespec/http";
import "@azure-tools/typespec-azure-core";
import "./routes.tsp";
import "./client.tsp";

using TypeSpec.Http;
using TypeSpec.Versioning;
using Azure.Core;

const IngestionConfigurations: AzureServiceConfigurations = #{
  public: #{
    endpoint: "{endpoint}",
    description: "Azure Monitor Logs Ingestion API",
    parameters: typeref({
      /** The Data Collection Endpoint for the Data Collection Rule. For example, https://dce-name.eastus-2.ingest.monitor.azure.com */
      endpoint: url,
    }),
    authentication: typeref(
      OAuth2Auth<[
        {
          type: OAuth2FlowType.implicit,
          authorizationUrl: "https://login.microsoftonline.com/common/oauth2/authorize",
          scopes: ["https://monitor.azure.com/.default"],
        }
      ]>
    ),
  },
  government: #{
    endpoint: "{endpoint}",
    description: "Azure Monitor Logs Ingestion API (US Government)",
    parameters: typeref({
      /** The Data Collection Endpoint for the Data Collection Rule. */
      endpoint: url,
    }),
    authentication: typeref(
      OAuth2Auth<[
        {
          type: OAuth2FlowType.implicit,
          authorizationUrl: "https://login.microsoftonline.us/common/oauth2/authorize",
          scopes: ["https://monitor.azure.us/.default"],
        }
      ]>
    ),
  },
  china: #{
    endpoint: "{endpoint}",
    description: "Azure Monitor Logs Ingestion API (China)",
    parameters: typeref({
      /** The Data Collection Endpoint for the Data Collection Rule. */
      endpoint: url,
    }),
    authentication: typeref(
      OAuth2Auth<[
        {
          type: OAuth2FlowType.implicit,
          authorizationUrl: "https://login.chinacloudapi.cn/common/oauth2/authorize",
          scopes: ["https://monitor.azure.cn/.default"],
        }
      ]>
    ),
  },
};

/**
 * Azure Monitor data collection client.
 */
@azureServiceConfigurations(IngestionConfigurations)
@service(#{ title: "Azure Monitor Ingestion" })
@versioned(Versions)
namespace LogsIngestion {
  @doc("Service API versions")
  enum Versions {
    /**
     * The 2023-01-01 API version.
     */
    v2023_01_01: "2023-01-01",
  }
}
