import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@azure-tools/typespec-client-generator-core";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Versioning;
using TypeSpec.Rest;
using Azure.ResourceManager;
using Azure.ClientGenerator.Core;

namespace Microsoft.AzureStackHCI;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@added(Versions.v2026_10_01)
interface OwnershipVouchers {
  /**
   * Validates ownership vouchers.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  @action("validateOwnershipVouchers")
  validate is ArmResourceActionSync<
    ResourceGroupLocationResource,
    ValidateOwnershipVouchersRequest,
    ValidateOwnershipVouchersResponse
  >;
}

@@doc(
  OwnershipVouchers.validate::parameters.body,
  "Ownership vouchers to be validated."
);
@@clientName(OwnershipVouchers.validate::parameters.body, "validationRequest");
