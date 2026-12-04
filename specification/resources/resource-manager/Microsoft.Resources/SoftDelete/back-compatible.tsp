import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.Resources;

@@clientLocation(DeleteOptionsDefinitions.get, "DeleteOptions");
@@clientLocation(DeleteOptionsDefinitions.create, "DeleteOptions");
@@clientName(
  DeleteOptionsDefinitions.create::parameters.resource,
  "deleteOptionsDefinition"
);
@@clientLocation(DeleteOptionsDefinitions.delete, "DeleteOptions");

@@clientLocation(DeletedResourcesDefinitions.get, "DeletedResources");
@@clientLocation(
  DeletedResourcesDefinitions.list,
  "DeletedResourcesByResourceGroupName"
);
@@clientLocation(
  DeletedResourcesDefinitions.deletedResourcesBySubscriptionIdList,
  "DeletedResourcesBySubscriptionId"
);
@@clientName(
  DeletedResourcesDefinitions.deletedResourcesBySubscriptionIdList,
  "List"
);
@@clientLocation(DeletedResourcesDefinitions.purge, "DeletedResource");
@@clientLocation(DeletedResourcesDefinitions.undelete, "DeletedResource");
