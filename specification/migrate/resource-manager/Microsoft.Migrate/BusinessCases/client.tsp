import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.Migrate;

@@clientName(Microsoft.Migrate, "MigrateBusinessCasesMgmtClient", "python");

@@clientName(ErrorDetail, "AvsErrorDetail", "python");
@@clientName(ErrorDetail, "AvsErrorDetail", "java,csharp");
