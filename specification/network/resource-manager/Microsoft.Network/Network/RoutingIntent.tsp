import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./VirtualHub.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * The routing intent child resource of a Virtual hub.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
@featureFile(Features.virtualWAN)
@parentResource(VirtualHub)
model RoutingIntent is SubResourceInstance<RoutingIntentProperties> {
  /**
   * The name of the resource that is unique within a resource group. This name can be used to access the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("routingIntentName")
  @segment("routingIntent")
  name: string;

  /**
   * A unique read-only string that changes whenever the resource is updated.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;
}

@featureFile(Features.virtualWAN)
@armResourceOperations(#{ omitTags: true })
interface RoutingIntents {
  /**
   * Retrieves the details of a RoutingIntent.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<RoutingIntent, Error = CloudError>;

  /**
   * Creates a RoutingIntent resource if it doesn't exist else updates the existing RoutingIntent.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    RoutingIntent,
    Error = CloudError
  >;

  /**
   * Deletes a RoutingIntent.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteWithoutOkAsync<
    RoutingIntent,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Retrieves the details of all RoutingIntent child resources of the VirtualHub.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is ArmResourceListByParent<
    RoutingIntent,
    Response = ArmResponse<ListRoutingIntentResult>,
    Error = CloudError
  >;
}

@@doc(
  RoutingIntent.name,
  "The name of the resource that is unique within a resource group. This name can be used to access the resource."
);
@@doc(RoutingIntent.properties, "Properties of the RoutingIntent resource.");
@@doc(
  RoutingIntents.createOrUpdate::parameters.resource,
  "Parameters supplied to create or update RoutingIntent."
);
