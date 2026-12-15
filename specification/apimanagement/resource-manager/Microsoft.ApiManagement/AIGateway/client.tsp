import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;

@@clientName(Microsoft.ApiManagement, "AIGatewayMgmtClient", "python");

@@clientName(
  Microsoft.ApiManagement.AiGatewayResourceExistsResponse,
  "AiGatewayResourceExistsResult",
  "csharp"
);
@@clientName(
  Microsoft.ApiManagement.AiGatewayCheckNameAvailabilityRequest,
  "AiGatewayCheckNameAvailabilityContent",
  "csharp"
);
@@clientName(
  Microsoft.ApiManagement.AiGatewayCheckNameAvailabilityResponse,
  "AiGatewayCheckNameAvailabilityResult",
  "csharp"
);
@@clientName(
  Microsoft.ApiManagement.AiGatewayToolServerLoginLinksRequest,
  "AiGatewayToolServerLoginLinksContent",
  "csharp"
);
@@clientName(
  Microsoft.ApiManagement.AiGatewayToolServerResources.getOauth2LoginLinks,
  "GetOAuth2LoginLinks",
  "go"
);
@@clientName(
  Microsoft.ApiManagement.AiGatewayToolServerOauth2LoginLinks,
  "ToolServerOAuth2LoginLinks",
  "go"
);
@@clientName(
  Microsoft.ApiManagement.AiGatewayEndpoint.baseUrl,
  "baseUri",
  "csharp"
);
@@alternateType(
  Microsoft.ApiManagement.AiGatewayResource.eTag,
  Azure.Core.eTag,
  "csharp"
);
@@clientName(
  Microsoft.ApiManagement.AiGatewayResource.eTag,
  exact("Etag"),
  "csharp"
);
