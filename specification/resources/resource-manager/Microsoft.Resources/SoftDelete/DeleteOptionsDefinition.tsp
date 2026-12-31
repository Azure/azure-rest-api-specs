import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Resources;

/**
 * A delete options response definition.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published DeleteOptionsDefinition resource does not expose the standard ARM LIST operation."
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name 'DeleteOptions' approved in .NET API review; matches the ARM 'deleteOptions' resource type"
@singleton("default")
model DeleteOptionsDefinition
  is Azure.ResourceManager.ProxyResource<DeleteOptionsProperties> {
  ...ResourceNameParameter<
    Resource = DeleteOptionsDefinition,
    KeyName = "deleteOption",
    SegmentName = "deleteOptions",
    NamePattern = ""
  >;
}

/** The target resource for delete options. */
model DeleteOptionsScopeParameter is Extension.ScopeParameter;

@@doc(
  DeleteOptionsScopeParameter.scope,
  "The fully qualified Azure Resource Manager ID of a resource inside a resource group, including child and extension resources. For example, '/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/virtualNetworks/{virtualNetworkName}/subnets/{subnetName}'. Subscription, resource group, management group, and tenant scopes are not supported."
);

@armResourceOperations
interface DeleteOptionsOps
  extends Azure.ResourceManager.Legacy.ExtensionOperations<
      {
        ...ApiVersionParameter,
        ...DeleteOptionsScopeParameter,
      },
      {},
      {
        ...Extension.ExtensionProviderNamespace<DeleteOptionsDefinition>,

        /**
         * The delete options singleton name.
         */
        @path
        @segment("deleteOptions")
        @key
        deleteOption: "default",
      },
      "DeleteOptions"
    > {}

@armResourceOperations
interface DeleteOptionsDefinitions {
  /**
   * Get delete options of resource.
   * The target must be a resource inside a resource group, including child and extension resources.
   * Subscription, resource group, management group, and tenant scopes are not supported.
   */
  get is DeleteOptionsOps.Read<DeleteOptionsDefinition>;

  /**
   * Create delete options resource.
   * The target must be a resource inside a resource group, including child and extension resources.
   * Subscription, resource group, management group, and tenant scopes are not supported.
   */
  create is DeleteOptionsOps.CreateOrUpdateSync<DeleteOptionsDefinition>;

  /**
   * Delete delete options of resource.
   * The target must be a resource inside a resource group, including child and extension resources.
   * Subscription, resource group, management group, and tenant scopes are not supported.
   */
  delete is DeleteOptionsOps.DeleteSync<DeleteOptionsDefinition>;
}

@@doc(
  DeleteOptionsDefinition.name,
  "The name of the delete options resource. Must be 'default'."
);
@@doc(DeleteOptionsDefinition.properties, "Delete option properties");
@@doc(
  DeleteOptionsDefinitions.create::parameters.resource,
  "The definition to create deleteOptions resource."
);
