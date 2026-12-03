import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.Windows365;

@@clientName(
  Microsoft.Windows365,
  "Windows365ServiceConnectorMgmtClient",
  "python"
);

@@clientLocation(ServiceConnectors.get, "ServiceConnector");
@@clientLocation(ServiceConnectors.createOrUpdate, "ServiceConnector");
@@clientLocation(ServiceConnectors.update, "ServiceConnector");
@@clientLocation(ServiceConnectors.delete, "ServiceConnector");
@@clientLocation(ServiceConnectors.listByResourceGroup, "ServiceConnector");
@@clientLocation(ServiceConnectors.listBySubscription, "ServiceConnector");
