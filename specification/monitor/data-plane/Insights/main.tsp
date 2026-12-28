import "@typespec/http";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./routes.tsp";
import "./client.tsp";

using TypeSpec.Http;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

const MetricsConfigurations: AzureServiceConfigurations = #{
  public: #{
    endpoint: "{endpoint}",
    description: "Azure Monitor Metrics Query Service",
    parameters: typeref({
      /**
       * The regional endpoint to use, for example https://eastus.metrics.monitor.azure.com. The region should match
       * the region of the requested resources. For global resources, the region should be 'global'.
       *
       */
      endpoint: url,
    }),
    authentication: typeref(
      OAuth2Auth<[
        {
          type: OAuth2FlowType.implicit,
          authorizationUrl: "https://login.microsoftonline.com/common/oauth2/authorize",
          scopes: ["https://metrics.monitor.azure.com/.default"],
        }
      ]>
    ),
  },
  government: #{
    endpoint: "{endpoint}",
    description: "Azure Monitor Metrics Query Service (US Government)",
    parameters: typeref({
      /**
       * The regional endpoint to use, for example https://usgovvirginia.metrics.monitor.azure.us. The region should match
       * the region of the requested resources. For global resources, the region should be 'global'.
       *
       */
      endpoint: url,
    }),
    authentication: typeref(
      OAuth2Auth<[
        {
          type: OAuth2FlowType.implicit,
          authorizationUrl: "https://login.microsoftonline.us/common/oauth2/authorize",
          scopes: ["https://metrics.monitor.azure.us/.default"],
        }
      ]>
    ),
  },
  china: #{
    endpoint: "{endpoint}",
    description: "Azure Monitor Metrics Query Service (China)",
    parameters: typeref({
      /**
       * The regional endpoint to use, for example https://chinaeast2.metrics.monitor.azure.cn. The region should match
       * the region of the requested resources. For global resources, the region should be 'global'.
       *
       */
      endpoint: url,
    }),
    authentication: typeref(
      OAuth2Auth<[
        {
          type: OAuth2FlowType.implicit,
          authorizationUrl: "https://login.chinacloudapi.cn/common/oauth2/authorize",
          scopes: ["https://metrics.monitor.azure.cn/.default"],
        }
      ]>
    ),
  },
};

@azureServiceConfigurations(MetricsConfigurations)
@service(#{ title: "Monitor Query Metrics" })
@versioned(Versions)
namespace MonitorQueryMetrics {
  /** Service API versions */
  enum Versions {
    /** The 2024-02-01 API version. */
    @armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v5)
    v2024_02_01: "2024-02-01",
  }
}
