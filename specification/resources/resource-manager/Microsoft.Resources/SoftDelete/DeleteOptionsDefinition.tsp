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

@armResourceOperations
interface DeleteOptionsOps
  extends Azure.ResourceManager.Legacy.ExtensionOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,

        /**
         * The provider namespace.
         */
        @path
        @segment("providers")
        @key
        resourceProviderNamespace: string,

        /**
         * The resource type name. For example the type name of a web app is 'sites' (from Microsoft.Web/sites).
         */
        @path(#{ allowReserved: true }) @key resourceType: string,

        /**
         * The name of the resource.
         */
        @path
        @key
        @minLength(3)
        @maxLength(63)
        @pattern("^[a-z][a-z0-9]*$")
        resourceName: string,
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
   */
  get is DeleteOptionsOps.Read<DeleteOptionsDefinition>;

  /**
   * Create delete options resource.
   */
  create is DeleteOptionsOps.CreateOrUpdateSync<DeleteOptionsDefinition>;

  /**
   * Delete delete options of resource.
   */
  delete is DeleteOptionsOps.DeleteSync<DeleteOptionsDefinition>;
}

@@doc(DeleteOptionsDefinition.name, "");
@@doc(DeleteOptionsDefinition.properties, "Delete option properties");
@@doc(
  DeleteOptionsDefinitions.create::parameters.resource,
  "The definition to create deleteOptions resource."
);
