import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./VirtualHub.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.Network;
/**
 * ConnectionPolicy resource defined for VirtualHub.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
@added(Versions.v2025_07_01)
@featureFile(Features.virtualWAN)
@parentResource(VirtualHub)
model ConnectionPolicy is ProxyResourceInstance<ConnectionPolicyProperties> {
  /**
   * The name of the ConnectionPolicy that is unique within a VirtualHub. This name can be used to access the resource.
   */
  @visibility(Lifecycle.Read)
  @path
  @key("connectionPolicyName")
  @segment("connectionPolicies")
  @pattern("^(?![.-])[a-zA-Z0-9_.-]{1,128}$")
  name: string;
}

@added(Versions.v2025_07_01)
@featureFile(Features.virtualWAN)
@armResourceOperations(#{ omitTags: true })
interface ConnectionPolicies {
  /**
   * Retrieves the details of a ConnectionPolicy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<ConnectionPolicy, Error = CloudError>;

  /**
   * Creates a ConnectionPolicy if it doesn't exist else updates the existing one.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    ConnectionPolicy,
    Error = CloudError
  >;

  /**
   * Deletes a ConnectionPolicy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  delete is ArmResourceDeleteWithoutOkAsync<
    ConnectionPolicy,
    Error = CloudError
  >;

  /**
   * Retrieves the details of all ConnectionPolicies.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is ArmResourceListByParent<
    ConnectionPolicy,
    Response = ArmResponse<ListConnectionPoliciesResult>,
    Error = CloudError
  >;
}

@@doc(
  ConnectionPolicy.name,
  "The name of the ConnectionPolicy that is unique within a VirtualHub. This name can be used to access the resource."
);
@@doc(
  ConnectionPolicy.properties,
  "Properties of the ConnectionPolicy resource."
);
@@doc(
  ConnectionPolicies.createOrUpdate::parameters.resource,
  "Parameters supplied to create or update a ConnectionPolicy."
);
