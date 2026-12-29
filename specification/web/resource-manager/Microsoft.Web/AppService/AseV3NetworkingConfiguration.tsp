import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./AppServiceEnvironmentResource.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Web;
/**
 * Full view of networking configuration for an ASE.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published AseV3NetworkingConfiguration resource does not expose the standard ARM LIST operation."
@singleton("networking")
@parentResource(AppServiceEnvironmentResource)
model AseV3NetworkingConfiguration
  is Azure.ResourceManager.ProxyResource<AseV3NetworkingConfigurationProperties> {
  ...ResourceNameParameter<
    Resource = AseV3NetworkingConfiguration,
    KeyName = "configuration",
    SegmentName = "configurations",
    NamePattern = ""
  >;

  /**
   * Kind of resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  kind?: string;
}

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@tag("AppServiceEnvironments")
@armResourceOperations(#{ omitTags: true })
interface AseV3NetworkingConfigurations {
  /**
   * Description for Get networking configuration of an App Service Environment
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Get networking configuration of an App Service Environment")
  getAseV3NetworkingConfiguration is ArmResourceRead<
    AseV3NetworkingConfiguration,
    Error = DefaultErrorResponse
  >;

  /**
   * Description for Update networking configuration of an App Service Environment
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: updateAseNetworkingConfiguration retains the existing App Service PUT path hostingEnvironments/{name}/configurations/networking."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @summary("Update networking configuration of an App Service Environment")
  updateAseNetworkingConfiguration is ArmResourceCreateOrReplaceSync<
    AseV3NetworkingConfiguration,
    Response = ArmResourceUpdatedResponse<AseV3NetworkingConfiguration>,
    Error = DefaultErrorResponse
  >;
}

@@doc(AseV3NetworkingConfiguration.name, "");
@@doc(
  AseV3NetworkingConfiguration.properties,
  "AseV3NetworkingConfiguration resource specific properties"
);
@@doc(
  AseV3NetworkingConfigurations.updateAseNetworkingConfiguration::parameters.resource,
  ""
);
