import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;

namespace Customizations;

/** Client options for Azure Web PubSub. */
model WebPubSubClientOptions {
  /** Target hub name, which should start with alphabetic characters and only contain
     alpha-numeric characters or underscore. */
  hub: string;
}

@@clientInitialization(
  WebPubSubService,
  {
    parameters: WebPubSubClientOptions,
  }
);

@@access(WebPubSubService.generateClientToken, Access.internal, "python");
@@access(WebPubSubService.listConnectionsInGroup, Access.internal, "python");
@@access(WebPubSubService.checkPermission, Access.internal, "python");
@@access(WebPubSubService.addConnectionsToGroups, Access.internal, "python");
@@access(WebPubSubService.removeConnectionsFromGroups, Access.internal, "python");
@@access(WebPubSubService.GroupMember, Access.internal, "python");
