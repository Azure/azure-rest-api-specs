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
 * Definition of the dsc node configuration.
 */
@parentResource(AutomationAccount)
model DscNodeConfiguration
  is Azure.ResourceManager.ProxyResource<DscNodeConfigurationProperties> {
  ...ResourceNameParameter<
    Resource = DscNodeConfiguration,
    KeyName = "nodeConfigurationName",
    SegmentName = "nodeConfigurations",
    NamePattern = ""
  >;
}

@tag("DscNodeConfiguration")
@armResourceOperations(#{ omitTags: true })
interface DscNodeConfigurations {
  /**
   * Retrieve the Dsc node configurations by node configuration.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/dscnodeconfigurations")
  get is ArmResourceRead<DscNodeConfiguration>;

  /**
   * Create the node configuration identified by node configuration name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing PUT request payload for backward compatibility."
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/dscnodeconfigurations")
  createOrUpdate is Azure.ResourceManager.Legacy.CreateOrUpdateAsync<
    DscNodeConfiguration,
    Request = DscNodeConfigurationCreateOrUpdateParameters,
    Response =
      | OkResponse
      | ArmResourceCreatedResponse<
          DscNodeConfiguration,
          ArmLroLocationHeader<FinalResult = DscNodeConfiguration> &
            Azure.Core.Foundations.RetryAfterHeader
        >
  >;

  /**
   * Delete the Dsc node configurations by node configuration.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/dscnodeconfigurations")
  delete is ArmResourceDeleteSync<
    DscNodeConfiguration,
    Response = ArmDeletedResponse
  >;

  /**
   * Retrieve a list of dsc node configurations.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/dscnodeconfigurations")
  listByAutomationAccount is ArmResourceListByParent<
    DscNodeConfiguration,
    Parameters = {
      /**
       * The filter to apply on the operation.
       */
      @query("$filter")
      $filter?: string;

      /**
       * The number of rows to skip.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skip query parameter in the operation contract."
      @query("$skip")
      $skip?: int32;

      /**
       * The number of rows to take.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @query("$top")
      $top?: int32;

      /**
       * Return total rows.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $inlinecount query parameter in the operation contract."
      @query("$inlinecount")
      $inlinecount?: string;
    },
    Response = ArmResponse<DscNodeConfigurationListResult>
  >;
}

@@doc(DscNodeConfiguration.name, "The Dsc node configuration name.");
@@doc(
  DscNodeConfiguration.properties,
  "Gets or sets the configuration properties."
);
@@doc(
  DscNodeConfigurations.createOrUpdate::parameters.resource,
  "The create or update parameters for configuration."
);
