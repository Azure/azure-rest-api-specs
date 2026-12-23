import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.Migrate;

@@clientName(
  CollectorAgentPropertiesBase.lastHeartbeatUtc,
  "LastHeartbeatOn",
  "csharp"
);
@@alternateType(CollectorAgentSpnPropertiesBase.authority, url, "csharp");
