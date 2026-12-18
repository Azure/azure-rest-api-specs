import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Maintenance;
/**
 * Maintenance configuration record type
 */
model MaintenanceConfiguration
  is Azure.ResourceManager.ProxyResource<MaintenanceConfigurationProperties> {
  ...ResourceNameParameter<
    Resource = MaintenanceConfiguration,
    KeyName = "resourceName",
    SegmentName = "publicMaintenanceConfigurations",
    NamePattern = ""
  >;

  /**
   * Gets or sets location of the resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  location?: string;

  /**
   * Gets or sets tags of the resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  tags?: Record<string>;
}

@armResourceOperations
interface MaintenanceConfigurationOps
  extends Azure.ResourceManager.Legacy.ExtensionOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
      },
      {
        ...Extension.ExtensionProviderNamespace<MaintenanceConfiguration>,
        ...ParentKeysOf<MaintenanceConfiguration>,
      },
      {
        ...Extension.ExtensionProviderNamespace<MaintenanceConfiguration>,
        ...KeysOf<ResourceNameParameter<
          Resource = MaintenanceConfiguration,
          KeyName = "resourceName",
          SegmentName = "publicMaintenanceConfigurations",
          NamePattern = ""
        >>,
      },
      "MaintenancePublicConfiguration"
    > {}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published MaintenanceConfiguration tracked resource does not expose a PATCH/PUT operation."
@armResourceOperations
interface MaintenanceConfigurations {
  /**
   * Get Public Maintenance Configuration record
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  get is MaintenanceConfigurationOps.Read<
    MaintenanceConfiguration,
    ErrorType = MaintenanceError
  >;

  /**
   * Get Public Maintenance Configuration records
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  list is Extension.ListByTarget<
    Extension.Subscription,
    MaintenanceConfiguration,
    Response = ArmResponse<ListMaintenanceConfigurationsResult>,
    Error = MaintenanceError
  >;
}
@armResourceOperations
interface MaintenanceConfigurationOperationGroupOps
  extends Azure.ResourceManager.Legacy.ExtensionOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
      },
      {
        ...Extension.ExtensionProviderNamespace<MaintenanceConfiguration>,
        ...ParentKeysOf<MaintenanceConfiguration>,
      },
      {
        ...Extension.ExtensionProviderNamespace<MaintenanceConfiguration>,
        ...KeysOf<ResourceNameParameter<
          Resource = MaintenanceConfiguration,
          KeyName = "resourceName",
          SegmentName = "maintenanceConfigurations",
          NamePattern = ""
        >>,
      },
      "MaintenanceConfiguration"
    > {}

@armResourceOperations
interface MaintenanceConfigurationOperationGroup {
  /**
   * Get Configuration record
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  get is MaintenanceConfigurationOperationGroupOps.Read<
    MaintenanceConfiguration,
    ErrorType = MaintenanceError
  >;

  /**
   * Create or Update configuration record
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  createOrUpdate is MaintenanceConfigurationOperationGroupOps.CreateOrUpdateSync<
    MaintenanceConfiguration,
    ErrorType = MaintenanceError
  >;

  /**
   * Patch configuration record
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  @patch(#{ implicitOptionality: false })
  update is MaintenanceConfigurationOperationGroupOps.CustomPatchSync<
    MaintenanceConfiguration,
    PatchModel = MaintenanceConfiguration,
    ErrorType = MaintenanceError
  >;

  /**
   * Delete Configuration record
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "Existing DELETE 200 response body is retained for backward compatibility."
  delete is MaintenanceConfigurationOperationGroupOps.DeleteSync<
    MaintenanceConfiguration,
    Response =
      | ArmResponse<MaintenanceConfiguration>
      | ArmDeletedNoContentResponse,
    ErrorType = MaintenanceError
  >;

  /**
   * Get Configuration records within a subscription and resource group
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  @segment("maintenanceConfigurations")
  list is Extension.ListByTarget<
    Extension.ResourceGroup,
    MaintenanceConfiguration,
    Response = ArmResponse<ListMaintenanceConfigurationsResult>,
    Error = MaintenanceError
  >;

  /**
   * Get Configuration records within a subscription
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  @segment("maintenanceConfigurations")
  maintenanceConfigurationsList is Extension.ListByTarget<
    Extension.Subscription,
    MaintenanceConfiguration,
    Response = ArmResponse<ListMaintenanceConfigurationsResult>,
    Error = MaintenanceError
  >;
}

@@doc(MaintenanceConfiguration.name, "Maintenance Configuration Name");
@@doc(
  MaintenanceConfiguration.properties,
  "Gets or sets properties of the resource"
);
@@doc(
  MaintenanceConfigurationOperationGroup.createOrUpdate::parameters.resource,
  "The configuration"
);
@@doc(
  MaintenanceConfigurationOperationGroup.update::parameters.properties,
  "The configuration"
);
