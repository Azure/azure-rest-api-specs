import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * Differentiated Services Code Point configuration for any given network interface
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
@featureFile(Features.virtualNetwork)
model DscpConfiguration is ResourceInstance<DscpConfigurationPropertiesFormat> {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("dscpConfigurationName")
  @segment("dscpConfigurations")
  name: string;

  /** A unique read-only string that changes whenever the resource is updated. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published DscpConfiguration tracked resource does not expose a PATCH operation."
@featureFile(Features.virtualNetwork)
@armResourceOperations(#{ omitTags: true })
interface DscpConfigurations {
  /**
   * Gets a DSCP Configuration.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("DscpConfiguration")
  get is ArmResourceRead<DscpConfiguration, Error = CloudError>;

  /**
   * Creates or updates a DSCP Configuration.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("DscpConfiguration")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    DscpConfiguration,
    LroHeaders = ArmLroLocationHeader<FinalResult = DscpConfiguration> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Deletes a DSCP Configuration.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("DscpConfiguration")
  delete is ArmResourceDeleteWithoutOkAsync<
    DscpConfiguration,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Gets a DSCP Configuration.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("DscpConfigurations")
  list is ArmResourceListByParent<DscpConfiguration, Error = CloudError>;

  /**
   * Gets all dscp configurations in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("DscpConfigurations")
  listAll is ArmListBySubscriptionWithResourceName<
    DscpConfiguration,
    OverrideResourceName = "DscpConfiguration",
    Error = CloudError
  >;
}

@@doc(DscpConfiguration.name, "The name of the resource.");
@@doc(DscpConfiguration.properties, "Properties of the network interface.");
@@doc(
  DscpConfigurations.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update DscpConfiguration operation."
);
