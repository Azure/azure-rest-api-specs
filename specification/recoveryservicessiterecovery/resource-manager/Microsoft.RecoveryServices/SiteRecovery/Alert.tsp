import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.RecoveryServices;
/**
 * Implements the Alert class.
 */
@parentResource(Vault)
model Alert is Azure.ResourceManager.ProxyResource<AlertProperties> {
  ...ResourceNameParameter<
    Resource = Alert,
    KeyName = "alertSettingName",
    SegmentName = "replicationAlertSettings",
    NamePattern = ""
  >;

  /**
   * Resource Location
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  location?: string;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published Alert tracked resource does not expose a PATCH operation."
#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations
@tag("ReplicationAlertSettings")
interface Alerts {
  /**
   * Gets the details of the specified email notification(alert) configuration.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation does not define an error response."
  @summary("Gets an email notification(alert) configuration.")
  get is ArmResourceRead<Alert, Error = never>;

  /**
   * Create or update an email notification(alert) configuration.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation does not define an error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing PUT request payload for backward compatibility."
  @summary("Configures email notifications for this vault.")
  create is Azure.ResourceManager.Legacy.CreateOrUpdateSync<
    Alert,
    Request = ConfigureAlertRequest,
    Response = ArmResourceUpdatedResponse<Alert>,
    Error = never
  >;

  /**
   * Gets the list of email notification(alert) configurations for the vault.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation does not define an error response."
  @summary("Gets the list of configured email notification(alert) configurations.")
  list is ArmResourceListByParent<
    Alert,
    Response = ArmResponse<AlertCollection>,
    Error = never
  >;
}

@@doc(Alert.name, "The name of the email notification configuration.");
@@doc(Alert.properties, "Alert related data.");
@@doc(
  Alerts.create::parameters.resource,
  "The input to configure the email notification(alert)."
);
