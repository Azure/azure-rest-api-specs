import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "../Common/main.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Microsoft.Common;

namespace Microsoft.RoleManagementAlerts;
/**
 * The alert.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-duplicate-base-parameter" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@extensionResource
model Alert is Azure.ResourceManager.ExtensionResource<AlertProperties> {
  ...ResourceNameParameter<
    Resource = Alert,
    KeyName = "alertId",
    SegmentName = "roleManagementAlerts",
    NamePattern = ""
  >;
}

@armResourceOperations
interface Alerts {
  /**
   * Get the specified alert.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is Extension.Read<Extension.ScopeParameter, Alert, Error = CloudError>;

  /**
   * Update an alert.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @patch(#{ implicitOptionality: false })
  update is Extension.CustomPatchSync<
    Extension.ScopeParameter,
    Alert,
    PatchModel = Alert,
    Response = ArmNoContentResponse,
    Error = CloudError
  >;

  /**
   * Gets alerts for a resource scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listForScope is Extension.ListByTarget<
    Extension.ScopeParameter,
    Alert,
    Error = CloudError
  >;

  /**
   * Refresh an alert.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  refresh is Extension.ActionAsyncBase<
    Extension.ScopeParameter,
    Alert,
    void,
    Response = ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = AlertOperationResult>> &
      Azure.Core.Foundations.RetryAfterHeader & {
        @bodyRoot
        _: AlertOperationResult;
      },
    Error = CloudError
  >;
}

@@doc(Alert.name, "The name of the alert to get.");
@@doc(Alert.properties, "Alert properties.");
@@doc(Alerts.update::parameters.properties, "Parameters for the alert.");
