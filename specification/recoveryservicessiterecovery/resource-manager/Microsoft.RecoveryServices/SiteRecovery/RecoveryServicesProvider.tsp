import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Fabric.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.RecoveryServices;
/**
 * Provider details.
 */
@parentResource(Fabric)
model RecoveryServicesProvider
  is Azure.ResourceManager.ProxyResource<RecoveryServicesProviderProperties> {
  ...ResourceNameParameter<
    Resource = RecoveryServicesProvider,
    KeyName = "providerName",
    SegmentName = "replicationRecoveryServicesProviders",
    NamePattern = ""
  >;

  /**
   * Resource Location
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  location?: string;
}

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model RecoveryServicesProviderAcceptedLroResponse<
  FinalResult extends
    | TypeSpec.Reflection.Model
    | unknown
    | void = RecoveryServicesProvider
>
  is ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = FinalResult> &
    Azure.Core.Foundations.RetryAfterHeader>;

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published RecoveryServicesProvider tracked resource does not expose a PATCH operation."
@armResourceOperations
@tag("ReplicationRecoveryServicesProviders")
interface RecoveryServicesProviders {
  /**
   * Gets the details of registered recovery services provider.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation does not define an error response."
  @summary("Gets the details of a recovery services provider.")
  get is ArmResourceRead<RecoveryServicesProvider, Error = never>;

  /**
   * The operation to add a recovery services provider.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation does not define an error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing PUT request payload for backward compatibility."
  @summary("Adds a recovery services provider.")
  create is Azure.ResourceManager.Legacy.CreateOrUpdateAsync<
    RecoveryServicesProvider,
    Request = AddRecoveryServicesProviderInput,
    Response =
      | ArmResourceUpdatedResponse<RecoveryServicesProvider>
      | ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = RecoveryServicesProvider> &
          Azure.Core.Foundations.RetryAfterHeader>,
    Error = never
  >;

  /**
   * The operation to purge(force delete) a recovery services provider from the vault.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation does not define an error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @summary("Purges recovery service provider from fabric.")
  purge is ArmResourceDeleteWithoutOkAsync<
    RecoveryServicesProvider,
    Error = never
  >;

  /**
   * Lists the registered recovery services providers for the specified fabric.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation does not define an error response."
  @summary("Gets the list of registered recovery services providers for the fabric.")
  listByReplicationFabrics is ArmResourceListByParent<
    RecoveryServicesProvider,
    Response = ArmResponse<RecoveryServicesProviderCollection>,
    Error = never
  >;

  /**
   * The operation to refresh the information from the recovery services provider.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation does not define an error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @summary("Refresh details from the recovery services provider.")
  refreshProvider is ArmResourceActionAsyncBase<
    RecoveryServicesProvider,
    void,
    | ArmResponse<RecoveryServicesProvider>
    | RecoveryServicesProviderAcceptedLroResponse,
    Azure.ResourceManager.Foundations.DefaultBaseParameters<RecoveryServicesProvider>,
    Error = never
  >;

  /**
   * The operation to removes/delete(unregister) a recovery services provider from the vault.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation does not define an error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("remove")
  @summary("Deletes provider from fabric. Note: Deleting provider for any fabric other than SingleHost is unsupported. To maintain backward compatibility for released clients the object \"deleteRspInput\" is used (if the object is empty we assume that it is old client and continue the old behavior).")
  delete is ArmResourceActionAsyncBase<
    RecoveryServicesProvider,
    void,
    NoContentResponse | RecoveryServicesProviderAcceptedLroResponse<void>,
    Azure.ResourceManager.Foundations.DefaultBaseParameters<RecoveryServicesProvider>,
    Error = never
  >;
}

@@doc(RecoveryServicesProvider.name, "Recovery services provider name.");
@@doc(RecoveryServicesProvider.properties, "Provider properties.");
@@doc(
  RecoveryServicesProviders.create::parameters.resource,
  "Add provider input."
);
