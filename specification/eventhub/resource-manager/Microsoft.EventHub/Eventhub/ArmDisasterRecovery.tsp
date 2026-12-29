import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./EHNamespace.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.EventHub;
/**
 * Single item in List or Get Alias(Disaster Recovery configuration) operation
 */
@parentResource(EHNamespace)
model ArmDisasterRecovery
  is Azure.ResourceManager.ProxyResource<ArmDisasterRecoveryProperties> {
  ...ResourceNameParameter<
    Resource = ArmDisasterRecovery,
    KeyName = "alias",
    SegmentName = "disasterRecoveryConfigs",
    NamePattern = ""
  >;

  /**
   * The geo-location where the resource lives
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "This property is an existing envelope property from the original OpenAPI specification and cannot be changed without breaking compatibility."
  @visibility(Lifecycle.Read)
  location?: string;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published ArmDisasterRecovery tracked resource does not expose a PATCH operation."
@armResourceOperations
interface ArmDisasterRecoveries {
  /**
   * Retrieves Alias(Disaster Recovery configuration) for primary or secondary namespace
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  get is ArmResourceRead<ArmDisasterRecovery, Error = ErrorResponse>;

  /**
   * Creates or updates a new Alias(Disaster Recovery configuration)
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    ArmDisasterRecovery,
    Error = ErrorResponse
  >;

  /**
   * Deletes an Alias(Disaster Recovery configuration)
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  delete is ArmResourceDeleteSync<ArmDisasterRecovery, Error = ErrorResponse>;

  /**
   * Gets all Alias(Disaster Recovery configurations)
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  list is ArmResourceListByParent<ArmDisasterRecovery, Error = ErrorResponse>;

  /**
   * This operation disables the Disaster Recovery and stops replicating changes from primary to secondary namespaces
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published DisasterRecoveryConfigs_BreakPairing POST response is HTTP 200 without a body."
  breakPairing is ArmResourceActionSync<
    ArmDisasterRecovery,
    void,
    OkResponse,
    Error = ErrorResponse
  >;

  /**
   * Invokes GEO DR failover and reconfigure the alias to point to the secondary namespace
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published DisasterRecoveryConfigs_FailOver POST response is HTTP 200 without a body."
  @action("failover")
  failOver is ArmResourceActionSync<
    ArmDisasterRecovery,
    void,
    OkResponse,
    Error = ErrorResponse
  >;
}

@@maxLength(ArmDisasterRecovery.name, 50);
@@minLength(ArmDisasterRecovery.name, 1);
@@doc(ArmDisasterRecovery.name, "The Disaster Recovery configuration name");
@@doc(
  ArmDisasterRecovery.properties,
  "Properties required to the Create Or Update Alias(Disaster Recovery configurations)"
);
@@doc(
  ArmDisasterRecoveries.createOrUpdate::parameters.resource,
  "Parameters required to create an Alias(Disaster Recovery configuration)"
);
