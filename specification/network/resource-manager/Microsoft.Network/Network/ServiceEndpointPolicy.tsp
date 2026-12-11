import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./ServiceEndpointPolicy.models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;

@featureFile(Features.expressRoute)
@armResourceOperations
interface ServiceEndpointPolicies {
  /**
   * Gets the specified service Endpoint Policies in a specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<
    ServiceEndpointPolicy,
    Parameters = {
      /**
       * Expands referenced resources.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ServiceEndpointPolicies.get.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    },
    Error = CloudError
  >;

  /**
   * Creates or updates a service Endpoint Policies.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    ServiceEndpointPolicy,
    Error = CloudError
  >;

  /**
   * Updates tags of a service endpoint policy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchSync<
    ServiceEndpointPolicy,
    PatchModel = TagsObject,
    Error = CloudError
  >;

  /**
   * Deletes the specified service endpoint policy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteWithoutOkAsync<
    ServiceEndpointPolicy,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Gets all service endpoint Policies in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByResourceGroup is ArmResourceListByParent<
    ServiceEndpointPolicy,
    Error = CloudError
  >;

  /**
   * Gets all the service endpoint policies in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is ArmListBySubscriptionWithResourceName<
    ServiceEndpointPolicy,
    OverrideResourceName = "ServiceEndpointPolicy",
    Error = CloudError
  >;
}

@@doc(ServiceEndpointPolicy.name, "The name of the service endpoint policy.");
@@doc(
  ServiceEndpointPolicy.properties,
  "Properties of the service end point policy."
);
@@doc(
  ServiceEndpointPolicies.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update service endpoint policy operation."
);
@@doc(
  ServiceEndpointPolicies.updateTags::parameters.properties,
  "Parameters supplied to update service endpoint policy tags."
);
