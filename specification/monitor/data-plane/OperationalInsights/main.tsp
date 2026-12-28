import "@typespec/http";
import "@azure-tools/typespec-azure-core";
import "./routes.tsp";
import "./client.tsp";

using TypeSpec.Http;
using TypeSpec.Versioning;
using Azure.Core;

const LogsConfigurations: AzureServiceConfigurations = #{
  public: #{
    endpoint: "{endpoint}/{apiVersion}",
    description: "Azure Monitor Logs Query Service",
    parameters: typeref({
      /** The Log Analytics service endpoint. */
      endpoint: url = "https://api.loganalytics.io",

      /** The service API version. */
      apiVersion: MonitorQueryLogs.Versions,
    }),
    authentication: typeref(
      OAuth2Auth<[
        {
          type: OAuth2FlowType.implicit,
          authorizationUrl: "https://login.microsoftonline.com/common/oauth2/authorize",
          scopes: ["https://api.loganalytics.io/.default"],
        }
      ]>
    ),
  },
  government: #{
    endpoint: "{endpoint}/{apiVersion}",
    description: "Azure Monitor Logs Query Service (US Government)",
    parameters: typeref({
      /** The Log Analytics service endpoint. */
      endpoint: url = "https://api.loganalytics.us",

      /** The service API version. */
      apiVersion: MonitorQueryLogs.Versions,
    }),
    authentication: typeref(
      OAuth2Auth<[
        {
          type: OAuth2FlowType.implicit,
          authorizationUrl: "https://login.microsoftonline.us/common/oauth2/authorize",
          scopes: ["https://api.loganalytics.us/.default"],
        }
      ]>
    ),
  },
  china: #{
    endpoint: "{endpoint}/{apiVersion}",
    description: "Azure Monitor Logs Query Service (China)",
    parameters: typeref({
      /** The Log Analytics service endpoint. */
      endpoint: url = "https://api.loganalytics.azure.cn",

      /** The service API version. */
      apiVersion: MonitorQueryLogs.Versions,
    }),
    authentication: typeref(
      OAuth2Auth<[
        {
          type: OAuth2FlowType.implicit,
          authorizationUrl: "https://login.chinacloudapi.cn/common/oauth2/authorize",
          scopes: ["https://api.loganalytics.azure.cn/.default"],
        }
      ]>
    ),
  },
};

@azureServiceConfigurations(LogsConfigurations)
@service(#{ title: "Monitor Query Logs" })
@versioned(Versions)
namespace MonitorQueryLogs {
  /** Service API versions */
  enum Versions {
    /** The V1 API version. */
    V1: "v1",
  }
}
