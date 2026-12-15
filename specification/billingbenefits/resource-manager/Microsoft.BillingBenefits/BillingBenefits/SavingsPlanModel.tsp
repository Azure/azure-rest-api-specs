import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@azure-tools/typespec-client-generator-core";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./SavingsPlanOrderModel.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Azure.ClientGenerator.Core;

namespace Microsoft.BillingBenefits;
/**
 * Savings plan
 */
@parentResource(SavingsPlanOrderModel)
model SavingsPlanModel
  is Azure.ResourceManager.ProxyResource<SavingsPlanModelProperties> {
  ...ResourceNameParameter<
    Resource = SavingsPlanModel,
    KeyName = "savingsPlanId",
    SegmentName = "savingsPlans",
    NamePattern = ""
  >;

  /**
   * Savings plan SKU
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  sku: ResourceSku;
}

@armResourceOperations
interface SavingsPlanModels {
  /**
   * Get savings plan.
   */
  get is ArmResourceRead<
    SavingsPlanModel,
    Parameters = {
      /**
       * May be used to expand the detail information of some properties.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing savings plan GET requests use $expand to include additional property details."
      @query("$expand")
      $expand?: string;
    }
  >;

  /**
   * Update savings plan.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published savings plan update returns a bodyless 404 response."
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchAsync<
    SavingsPlanModel,
    PatchModel = SavingsPlanUpdateRequest,
    Response =
      | ArmResponse<SavingsPlanModel>
      | ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = SavingsPlanModel>>
      | ArmNotFoundResponse
  >;

  /**
   * List savings plans in an order.
   */
  list is ArmResourceListByParent<
    SavingsPlanModel,
    Response = ArmResponse<SavingsPlanModelList>
  >;

  /**
   * Validate savings plan patch.
   */
  @action("validate")
  validateUpdate is ArmResourceActionSync<
    SavingsPlanModel,
    SavingsPlanUpdateValidateRequest,
    ArmResponse<SavingsPlanValidateResponse>
  >;
}

@@doc(SavingsPlanModel.name, "ID of the savings plan");
@@doc(SavingsPlanModel.properties, "Savings plan properties");
@@doc(
  SavingsPlanModels.update::parameters.properties,
  "Request body for patching a savings plan order alias"
);
@@doc(
  SavingsPlanModels.validateUpdate::parameters.body,
  "Request body for validating a savings plan patch request"
);

@@clientInitialization(
  Microsoft.BillingBenefits,
  {
    parameters: ExpandParameter,
  },
  "!go,!javascript"
);
