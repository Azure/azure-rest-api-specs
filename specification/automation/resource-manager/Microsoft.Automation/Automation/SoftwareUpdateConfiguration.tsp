import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./AutomationAccount.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Automation;
/**
 * Software update configuration properties.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published softwareUpdateConfiguration resource does not expose the standard ARM LIST operation."
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-resource-manager/resource-name" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@parentResource(AutomationAccount)
model softwareUpdateConfiguration is Azure.ResourceManager.ProxyResource<
  softwareUpdateConfigurationProperties,
  false
> {
  ...ResourceNameParameter<
    Resource = softwareUpdateConfiguration,
    KeyName = "softwareUpdateConfigurationName",
    SegmentName = "softwareUpdateConfigurations",
    NamePattern = ""
  >;
}

@tag("Software Update Configuration")
@armResourceOperations(#{ omitTags: true })
interface SoftwareUpdateConfigurations {
  /**
   * Get a single software update configuration by name.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/softwareupdateconfigurationoperations")
  getByName is ArmResourceRead<
    softwareUpdateConfiguration,
    Parameters = {
      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;
    }
  >;

  /**
   * Create a new software update configuration with the name given in the URI.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/softwareupdateconfigurationoperations")
  create is ArmResourceCreateOrReplaceSync<
    softwareUpdateConfiguration,
    Parameters = {
      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;
    }
  >;

  /**
   * delete a specific software update configuration.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/softwareupdateconfigurationoperations")
  delete is ArmResourceDeleteSync<
    softwareUpdateConfiguration,
    Parameters = {
      /**
       * Identifies this specific client request.
       */
      @header("clientRequestId")
      clientRequestId?: string;
    }
  >;
}

@@doc(
  softwareUpdateConfiguration.name,
  "The name of the software update configuration to be created."
);
@@doc(
  softwareUpdateConfiguration.properties,
  "Software update configuration properties."
);
@@doc(
  SoftwareUpdateConfigurations.create::parameters.resource,
  "Request body."
);
