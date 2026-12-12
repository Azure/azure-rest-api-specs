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
@@clientName(
  Microsoft.ApiManagement.AiGatewayResource,
  "ApiManagementAIGateway",
  "csharp"
);
@@clientName(
  Microsoft.ApiManagement.AiGatewayProperties,
  "AIGatewayProperties",
  "csharp"
);
@@clientName(
  Microsoft.ApiManagement.AiGatewayProvisioningState,
  "AIGatewayProvisioningState",
  "csharp"
);
@@clientName(
  Microsoft.ApiManagement.AiGatewayUpdateParameters,
  "ApiManagementAIGatewayPatch",
  "csharp"
);
@@clientName(
  Microsoft.ApiManagement.AiGatewaySkuUpdate,
  "AIGatewaySkuPatch",
  "csharp"
);
@@alternateType(
  Azure.ResourceManager.EntityTagProperty.eTag,
  Azure.Core.eTag,
  "csharp"
);
@@alternateType(
  Azure.ResourceManager.CommonTypes.IfMatchHeader.ifMatch,
  Azure.Core.eTag,
  "csharp"
);
