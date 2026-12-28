import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;

// Keep the standalone client names when isolating this service from the Resources namespace.
@@clientName(DataBoundariesClient, "ResourcesClient", "java,go,csharp");

@@clientName(DataBoundariesClient, "DataBoundaryMgmtClient", "python");
@@clientName(
  DataBoundariesClient,
  "DataboundariesManegementClient",
  "javascript"
);
