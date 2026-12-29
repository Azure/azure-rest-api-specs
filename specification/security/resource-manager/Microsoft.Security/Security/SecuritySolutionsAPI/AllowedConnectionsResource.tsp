import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "../Common/main.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Common;

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
namespace SecuritySolutionsAPI;
/**
 * The resource whose properties describes the allowed traffic between Azure resources
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published AllowedConnectionsResource resource does not expose the standard ARM LIST operation."
@parentResource(ArmLocationResource)
model AllowedConnectionsResource
  is Azure.ResourceManager.ProxyResource<AllowedConnectionsResourceProperties> {
  ...ResourceNameParameter<
    Resource = AllowedConnectionsResource,
    KeyName = "connectionType",
    SegmentName = "allowedConnections",
    NamePattern = "",
    Type = ConnectionType
  >;

  /**
   * Location where the resource is stored
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  location: string;
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armVirtualResource
@resourceBaseType("ResourceGroup")
model ArmLocationResource {
  /**
   * The location where ASC stores the data of the subscription. can be retrieved from Get locations
   */
  #suppress "@azure-tools/typespec-azure-core/key-visibility-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @path
  @segment("locations")
  @key
  ascLocation: Azure.Core.azureLocation;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published AllowedConnectionsResource tracked resource does not expose a PATCH/PUT operation."
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations
@tag("AllowedConnections")
interface AllowedConnectionsResources {
  /**
   * Gets the list of all possible traffic between resources for the subscription and location, based on connection type.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<AllowedConnectionsResource, Error = CloudError>;

  /**
   * Gets the list of all possible traffic between resources for the subscription and location.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByHomeRegion is Azure.ResourceManager.Extension.ListByTarget<
    Azure.ResourceManager.Extension.Subscription,
    AllowedConnectionsResource,
    Response = ArmResponse<AllowedConnectionsList>,
    Error = CloudError
  >;
}

@@doc(
  AllowedConnectionsResource.name,
  "The type of allowed connections (Internal, External)"
);
@@doc(
  AllowedConnectionsResource.properties,
  "Describes the allowed traffic between Azure resources"
);
