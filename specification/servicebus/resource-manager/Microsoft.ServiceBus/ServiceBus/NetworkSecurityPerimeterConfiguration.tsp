import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./SBNamespace.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.ServiceBus;
/**
 * Network Security Perimeter related configurations of a given namespace
 */
@parentResource(SBNamespace)
model NetworkSecurityPerimeterConfiguration
  is Azure.ResourceManager.ProxyResource<NetworkSecurityPerimeterConfigurationProperties> {
  ...ResourceNameParameter<
    Resource = NetworkSecurityPerimeterConfiguration,
    KeyName = "resourceAssociationName",
    SegmentName = "networkSecurityPerimeterConfigurations",
    NamePattern = ""
  >;

  /**
   * The geo-location where the resource lives
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "For backward compatibility"
  @visibility(Lifecycle.Read)
  location?: string;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published NetworkSecurityPerimeterConfiguration tracked resource does not expose a PATCH/PUT operation."
@armResourceOperations
interface NetworkSecurityPerimeterConfigurations {
  /**
   * Return a NetworkSecurityPerimeterConfigurations resourceAssociationName
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  getResourceAssociationName is ArmResourceRead<
    NetworkSecurityPerimeterConfiguration,
    Error = ErrorResponse
  >;

  /**
   * Gets list of current NetworkSecurityPerimeterConfiguration for Namespace
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  @operationId("NetworkSecurityPerimeterConfiguration_List")
  list is ArmResourceListByParent<
    NetworkSecurityPerimeterConfiguration,
    Response = ArmResponse<NetworkSecurityPerimeterConfigurationList>,
    Error = ErrorResponse
  >;

  /**
   * Refreshes any information about the association.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published NetworkSecurityPerimeterConfigurations_Reconcile POST response is HTTP 200 without a body."
  reconcile is ArmResourceActionSync<
    NetworkSecurityPerimeterConfiguration,
    void,
    OkResponse,
    Error = ErrorResponse
  >;
}

@@doc(
  NetworkSecurityPerimeterConfiguration.name,
  "The ResourceAssociation Name"
);
@@doc(
  NetworkSecurityPerimeterConfiguration.properties,
  "Properties of the Network Security Perimeter Configuration"
);
