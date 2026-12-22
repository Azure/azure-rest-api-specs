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
 * Configuration Assignment
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published ConfigurationAssignment resource does not expose the standard ARM LIST operation."
model ConfigurationAssignment
  is Azure.ResourceManager.ProxyResource<ConfigurationAssignmentProperties> {
  ...ResourceNameParameter<
    Resource = ConfigurationAssignment,
    KeyName = "configurationAssignmentName",
    SegmentName = "configurationAssignments",
    NamePattern = ""
  >;

  /**
   * Location of the resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  location?: string;
}

@armResourceOperations
interface ConfigurationAssignmentOps
  extends Azure.ResourceManager.Legacy.ExtensionOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,

        /**
         * Resource provider name
         */
        @path
        @key
        @segment("providers")
        providerName: string,

        /**
         * Resource parent type
         */
        @path @key resourceParentType: string,

        /**
         * Resource parent name
         */
        @path @key resourceParentName: string,

        /**
         * Resource type
         */
        @path @key resourceType: string,

        /**
         * Resource name
         */
        @path @key resourceName: string,
      },
      {
        ...Extension.ExtensionProviderNamespace<ConfigurationAssignment>,
        ...ParentKeysOf<ConfigurationAssignment>,
      },
      {
        ...Extension.ExtensionProviderNamespace<ConfigurationAssignment>,
        ...KeysOf<ResourceNameParameter<
          Resource = ConfigurationAssignment,
          KeyName = "configurationAssignmentName",
          SegmentName = "configurationAssignments",
          NamePattern = ""
        >>,
      },
      "MaintenanceConfigurationAssignment"
    > {}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published ConfigurationAssignment tracked resource does not expose a PATCH operation."
@armResourceOperations
interface ConfigurationAssignments {
  /**
   * Get configuration assignment for resource..
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  getParent is ConfigurationAssignmentOps.Read<
    ConfigurationAssignment,
    ErrorType = MaintenanceError
  >;

  /**
   * Register configuration for resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  createOrUpdateParent is ConfigurationAssignmentOps.CreateOrUpdateSync<
    ConfigurationAssignment,
    ErrorType = MaintenanceError
  >;

  /**
   * Unregister configuration for resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "Existing DELETE 200 response body is retained for backward compatibility."
  deleteParent is ConfigurationAssignmentOps.DeleteSync<
    ConfigurationAssignment,
    Response =
      | ArmResponse<ConfigurationAssignment>
      | ArmDeletedNoContentResponse,
    ErrorType = MaintenanceError
  >;

  /**
   * List configurationAssignments for resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  listParent is ConfigurationAssignmentOps.List<
    ConfigurationAssignment,
    Response = ArmResponse<ListConfigurationAssignmentsResult>,
    ErrorType = MaintenanceError
  >;
}

@armResourceOperations
interface ConfigurationAssignmentOperationGroupOps
  extends Azure.ResourceManager.Legacy.ExtensionOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,

        /**
         * Resource provider name
         */
        @path
        @key
        @segment("providers")
        providerName: string,

        /**
         * Resource parent type
         */
        @path @key resourceType: string,

        /**
         * Resource parent name
         */
        @path @key resourceName: string,
      },
      {
        ...Extension.ExtensionProviderNamespace<ConfigurationAssignment>,
        ...ParentKeysOf<ConfigurationAssignment>,
      },
      {
        ...Extension.ExtensionProviderNamespace<ConfigurationAssignment>,
        ...KeysOf<ResourceNameParameter<
          Resource = ConfigurationAssignment,
          KeyName = "configurationAssignmentName",
          SegmentName = "configurationAssignments",
          NamePattern = ""
        >>,
      },
      "MaintenanceGroupConfigurationAssignment"
    > {}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published ConfigurationAssignment tracked resource does not expose a PATCH operation."
@armResourceOperations
interface ConfigurationAssignmentOperationGroup {
  /**
   * Get configuration assignment for resource..
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  get is ConfigurationAssignmentOperationGroupOps.Read<
    ConfigurationAssignment,
    ErrorType = MaintenanceError
  >;

  /**
   * Register configuration for resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  createOrUpdate is ConfigurationAssignmentOperationGroupOps.CreateOrUpdateSync<
    ConfigurationAssignment,
    ErrorType = MaintenanceError
  >;

  /**
   * Unregister configuration for resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "Existing DELETE 200 response body is retained for backward compatibility."
  delete is ConfigurationAssignmentOperationGroupOps.DeleteSync<
    ConfigurationAssignment,
    Response =
      | ArmResponse<ConfigurationAssignment>
      | ArmDeletedNoContentResponse,
    ErrorType = MaintenanceError
  >;
}

@armResourceOperations
interface ConfigurationAssignmentsForSubscriptionOps
  extends Azure.ResourceManager.Legacy.ExtensionOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
      },
      {
        ...Extension.ExtensionProviderNamespace<ConfigurationAssignment>,
        ...ParentKeysOf<ConfigurationAssignment>,
      },
      {
        ...Extension.ExtensionProviderNamespace<ConfigurationAssignment>,
        ...KeysOf<ResourceNameParameter<
          Resource = ConfigurationAssignment,
          KeyName = "configurationAssignmentName",
          SegmentName = "configurationAssignments",
          NamePattern = ""
        >>,
      },
      "MaintenanceSubscriptionConfigurationAssignment"
    > {}

@armResourceOperations
interface ConfigurationAssignmentsForSubscriptions {
  /**
   * Get configuration assignment for resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  get is ConfigurationAssignmentsForSubscriptionOps.Read<
    ConfigurationAssignment,
    ErrorType = MaintenanceError
  >;

  /**
   * Register configuration for resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  createOrUpdate is ConfigurationAssignmentsForSubscriptionOps.CreateOrUpdateSync<
    ConfigurationAssignment,
    ErrorType = MaintenanceError
  >;

  /**
   * Register configuration for resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  @patch(#{ implicitOptionality: false })
  update is ConfigurationAssignmentsForSubscriptionOps.CustomPatchSync<
    ConfigurationAssignment,
    PatchModel = ConfigurationAssignment,
    ErrorType = MaintenanceError
  >;

  /**
   * Unregister configuration for resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "Existing DELETE 200 response body is retained for backward compatibility."
  delete is ConfigurationAssignmentsForSubscriptionOps.DeleteSync<
    ConfigurationAssignment,
    Response =
      | ArmResponse<ConfigurationAssignment>
      | ArmDeletedNoContentResponse,
    ErrorType = MaintenanceError
  >;

  /**
   * [UNSUPPORTED] Get configuration assignment within a subscription. This API is not implemented yet.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  list is ConfigurationAssignmentsForSubscriptionOps.List<
    ConfigurationAssignment,
    Response = ArmResponse<ListConfigurationAssignmentsResult>,
    ErrorType = MaintenanceError
  >;
}
@armResourceOperations
interface ConfigurationAssignmentsForResourceGroupOps
  extends Azure.ResourceManager.Legacy.ExtensionOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
      },
      {
        ...Extension.ExtensionProviderNamespace<ConfigurationAssignment>,
        ...ParentKeysOf<ConfigurationAssignment>,
      },
      {
        ...Extension.ExtensionProviderNamespace<ConfigurationAssignment>,
        ...KeysOf<ResourceNameParameter<
          Resource = ConfigurationAssignment,
          KeyName = "configurationAssignmentName",
          SegmentName = "configurationAssignments",
          NamePattern = "^.+$"
        >>,
      },
      "MaintenanceResourceGroupConfigurationAssignment"
    > {}

@armResourceOperations
interface ConfigurationAssignmentsForResourceGroup {
  /**
   * Get configuration assignment for resource..
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  get is ConfigurationAssignmentsForResourceGroupOps.Read<
    ConfigurationAssignment,
    ErrorType = MaintenanceError
  >;

  /**
   * Register configuration for resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  createOrUpdate is ConfigurationAssignmentsForResourceGroupOps.CreateOrUpdateSync<
    ConfigurationAssignment,
    ErrorType = MaintenanceError
  >;

  /**
   * Register configuration for resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  @patch(#{ implicitOptionality: false })
  update is ConfigurationAssignmentsForResourceGroupOps.CustomPatchSync<
    ConfigurationAssignment,
    PatchModel = ConfigurationAssignment,
    ErrorType = MaintenanceError
  >;

  /**
   * Unregister configuration for resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses MaintenanceError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "Existing DELETE 200 response body is retained for backward compatibility."
  delete is ConfigurationAssignmentsForResourceGroupOps.DeleteSync<
    ConfigurationAssignment,
    Response =
      | ArmResponse<ConfigurationAssignment>
      | ArmDeletedNoContentResponse,
    ErrorType = MaintenanceError
  >;
}

@@doc(ConfigurationAssignment.name, "Configuration assignment name");
@@doc(
  ConfigurationAssignment.properties,
  "Properties of the configuration assignment"
);
@@doc(
  ConfigurationAssignments.createOrUpdateParent::parameters.resource,
  "The configurationAssignment"
);
@@doc(
  ConfigurationAssignmentOperationGroup.createOrUpdate::parameters.resource,
  "The configurationAssignment"
);
@@doc(
  ConfigurationAssignmentsForSubscriptions.createOrUpdate::parameters.resource,
  "The configurationAssignment"
);
@@doc(
  ConfigurationAssignmentsForSubscriptions.update::parameters.properties,
  "The configurationAssignment"
);
@@doc(
  ConfigurationAssignmentsForResourceGroup.createOrUpdate::parameters.resource,
  "The configurationAssignment"
);
@@doc(
  ConfigurationAssignmentsForResourceGroup.update::parameters.properties,
  "The configurationAssignment"
);
