import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.Model,
  "HealthModel",
  "csharp"
);

@@clientName(
  Microsoft.CloudHealth.HealthIntelligence.DataPlane.Entity,
  "HealthEntity",
  "csharp"
);
