import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.AlertsManagement;
/**
 * Alert processing rule object containing target scopes, conditions and scheduling logic.
 */
model AlertProcessingRule
  is Azure.ResourceManager.TrackedResource<AlertProcessingRuleProperties> {
  ...ResourceNameParameter<
    Resource = AlertProcessingRule,
    KeyName = "alertProcessingRuleName",
    SegmentName = "actionRules",
    NamePattern = ""
  >;
}

@armResourceOperations
interface AlertProcessingRules {
  /**
   * Get an alert processing rule by name.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: Preserve the published custom ErrorResponse payload."
  getByName is ArmResourceRead<
    AlertProcessingRule,
    Response = ArmResponse<AlertProcessingRule> &
      Azure.Core.RequestIdResponseHeader,
    Error = ErrorResponse
  >;

  /**
   * Create or update an alert processing rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: Preserve the published custom ErrorResponse payload."
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    AlertProcessingRule,
    Response =
      | (ArmResourceUpdatedResponse<AlertProcessingRule> &
          Azure.Core.RequestIdResponseHeader)
      | (ArmResourceCreatedSyncResponse<AlertProcessingRule> &
          Azure.Core.RequestIdResponseHeader),
    Error = ErrorResponse
  >;

  /**
   * Enable, disable, or update tags for an alert processing rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: Preserve the published custom ErrorResponse payload."
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchSync<
    AlertProcessingRule,
    PatchModel = PatchObject,
    Response = ArmResponse<AlertProcessingRule> &
      Azure.Core.RequestIdResponseHeader,
    Error = ErrorResponse
  >;

  /**
   * Delete an alert processing rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: Preserve the published custom ErrorResponse payload."
  delete is ArmResourceDeleteSync<
    AlertProcessingRule,
    Response =
      | (ArmDeletedResponse & Azure.Core.RequestIdResponseHeader)
      | (ArmDeletedNoContentResponse & Azure.Core.RequestIdResponseHeader),
    Error = ErrorResponse
  >;

  /**
   * List all alert processing rules in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: Preserve the published custom ErrorResponse payload."
  listByResourceGroup is ArmResourceListByParent<
    AlertProcessingRule,
    Response = ArmResponse<AlertProcessingRulesList> &
      Azure.Core.RequestIdResponseHeader,
    Error = ErrorResponse
  >;

  /**
   * List all alert processing rules in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: Preserve the published custom ErrorResponse payload."
  listBySubscription is ArmListBySubscription<
    AlertProcessingRule,
    Response = ArmResponse<AlertProcessingRulesList> &
      Azure.Core.RequestIdResponseHeader,
    Error = ErrorResponse
  >;
}

@@doc(
  AlertProcessingRule.name,
  "The name of the alert processing rule that needs to be fetched."
);
@@doc(AlertProcessingRule.properties, "Alert processing rule properties.");
@@doc(
  AlertProcessingRules.createOrUpdate::parameters.resource,
  "Alert processing rule to be created/updated."
);
@@doc(
  AlertProcessingRules.update::parameters.properties,
  "Parameters supplied to the operation."
);
