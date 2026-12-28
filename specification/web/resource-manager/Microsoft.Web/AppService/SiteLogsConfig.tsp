import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Site.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Web;
/**
 * Configuration of App Service site logs.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published SiteLogsConfig resource does not expose the standard ARM LIST operation."
@singleton("logs")
@parentResource(Site)
model SiteLogsConfig
  is Azure.ResourceManager.ProxyResource<SiteLogsConfigProperties> {
  ...ResourceNameParameter<
    Resource = SiteLogsConfig,
    KeyName = "config",
    SegmentName = "config",
    NamePattern = ""
  >;

  /**
   * Kind of resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  kind?: string;
}

@armResourceOperations
interface SiteLogsConfigOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,

        /** Name of the app. */
        @path
        @segment("sites")
        @key
        name: string,
      },
      {
        /** undefined */
        @path
        @segment("config")
        @key
        logs: "logs",
      },
      ResourceName = "LogsSiteConfig"
    > {}

@tag("WebApps")
@armResourceOperations(#{ omitTags: true })
interface SiteLogsConfigs {
  /**
   * Description for Gets the logging configuration of an app.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Gets the logging configuration of an app.")
  getDiagnosticLogsConfiguration is SiteLogsConfigOps.Read<
    SiteLogsConfig,
    OverrideErrorType = DefaultErrorResponse
  >;

  /**
   * Description for Updates the logging configuration of an app.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: updateDiagnosticLogsConfig retains the existing App Service PUT path sites/{name}/config/logs."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @summary("Updates the logging configuration of an app.")
  updateDiagnosticLogsConfig is SiteLogsConfigOps.CreateOrUpdateSync<
    SiteLogsConfig,
    Response = ArmResourceUpdatedResponse<SiteLogsConfig>,
    OverrideErrorType = DefaultErrorResponse
  >;
}
@armResourceOperations
interface SiteLogsConfigOperationGroupOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,

        /** Name of the app. */
        @path
        @segment("sites")
        @key
        name: string,

        /** Name of the deployment slot. If a slot is not specified, the API will get the logging configuration for the production slot. */
        @path
        @segment("slots")
        @key
        slot: string,
      },
      {
        /** undefined */
        @path
        @segment("config")
        @key
        logs: "logs",
      },
      ResourceName = "LogsSiteSlotConfig"
    > {}

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@tag("WebApps")
@armResourceOperations(#{ omitTags: true })
interface SiteLogsConfigOperationGroup {
  /**
   * Description for Gets the logging configuration of an app.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  @summary("Gets the logging configuration of an app.")
  getDiagnosticLogsConfigurationSlot is SiteLogsConfigOperationGroupOps.Read<
    SiteLogsConfig,
    OverrideErrorType = DefaultErrorResponse
  >;

  /**
   * Description for Updates the logging configuration of an app.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: updateDiagnosticLogsConfigSlot retains the existing App Service PUT path sites/{name}/slots/{slot}/config/logs."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses DefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @summary("Updates the logging configuration of an app.")
  updateDiagnosticLogsConfigSlot is SiteLogsConfigOperationGroupOps.CreateOrUpdateSync<
    SiteLogsConfig,
    Response = ArmResourceUpdatedResponse<SiteLogsConfig>,
    OverrideErrorType = DefaultErrorResponse
  >;
}

@@doc(SiteLogsConfig.name, "");
@@doc(SiteLogsConfig.properties, "SiteLogsConfig resource specific properties");
@@doc(
  SiteLogsConfigs.updateDiagnosticLogsConfig::parameters.resource,
  "A SiteLogsConfig JSON object that contains the logging configuration to change in the \"properties\"property"
);

@@doc(
  SiteLogsConfigOperationGroup.updateDiagnosticLogsConfigSlot::parameters.resource,
  "A SiteLogsConfig JSON object that contains the logging configuration to change in the \"properties\"property"
);
