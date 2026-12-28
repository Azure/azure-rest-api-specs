import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./SBNamespace.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;

namespace Microsoft.ServiceBus;
/**
 * Single item in List or Get Migration Config operation
 */
@parentResource(SBNamespace)
model MigrationConfigProperties
  is Azure.ResourceManager.ProxyResource<MigrationConfigPropertiesProperties> {
  ...ResourceNameParameter<
    Resource = MigrationConfigProperties,
    KeyName = "configName",
    SegmentName = "migrationConfigurations",
    NamePattern = "",
    Type = MigrationConfigurationName
  >;

  /**
   * The geo-location where the resource lives
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "Required to preserve wire compatibility with the legacy Service Bus ARM REST contract during OpenAPI-to-TypeSpec conversion; changing this shape would be a breaking change."
  @visibility(Lifecycle.Read)
  location?: string;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published MigrationConfigProperties tracked resource does not expose a PATCH operation."
@armResourceOperations
interface MigrationConfigs {
  /**
   * Retrieves Migration Config
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  get is ArmResourceRead<MigrationConfigProperties, Error = ErrorResponse>;

  /**
   * Creates Migration configuration and starts migration of entities from Standard to Premium namespace
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  createAndStartMigration is ArmResourceCreateOrReplaceAsync<
    MigrationConfigProperties,
    LroHeaders = ArmLroLocationHeader<FinalResult = MigrationConfigProperties> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = ErrorResponse
  >;

  /**
   * Deletes a MigrationConfiguration
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  delete is ArmResourceDeleteSync<
    MigrationConfigProperties,
    Error = ErrorResponse
  >;

  /**
   * Gets all migrationConfigurations
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  list is ArmResourceListByParent<
    MigrationConfigProperties,
    Response = ArmResponse<MigrationConfigListResult>,
    Error = ErrorResponse
  >;
  /**
   * This operation Completes Migration of entities by pointing the connection strings to Premium namespace and any entities created after the operation will be under Premium Namespace. CompleteMigration operation will fail when entity migration is in-progress.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published MigrationConfigs_CompleteMigration POST response is HTTP 200 without a body."
  @action("upgrade")
  completeMigration is ArmResourceActionSync<
    MigrationConfigProperties,
    void,
    OkResponse,
    Error = ErrorResponse
  >;

  /**
   * This operation reverts Migration
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published MigrationConfigs_Revert POST response is HTTP 200 without a body."
  revert is ArmResourceActionSync<
    MigrationConfigProperties,
    void,
    OkResponse,
    Error = ErrorResponse
  >;
}

@@doc(
  MigrationConfigProperties.name,
  "The configuration name. Should always be $default."
);
@@doc(
  MigrationConfigProperties.properties,
  "Properties required to the Create Migration Configuration"
);
@@doc(
  MigrationConfigs.createAndStartMigration::parameters.resource,
  "Parameters required to create Migration Configuration"
);
