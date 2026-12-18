// FIXME: Operations in this file are not detected as a resource operation, please confirm the conversion result manually

import "@azure-tools/typespec-azure-core";
import "@typespec/rest";
import "./models.tsp";
import "@azure-tools/typespec-azure-resource-manager";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;

namespace Microsoft.Education;

#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
@doc("code redeemed")
model RedeemCodeResponse {
  ...OkResponse;
}

/**
 * Redeem invite code to join a redeemable lab
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponseBody for its error response."
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "For backward compatibility"
@tag("JoinRequest")
@autoRoute
op redeemInvitationCode is ArmProviderActionSync<
  Request = RedeemRequest,
  Response = RedeemCodeResponse,
  Error = DefaultErrorResponse
>;

@@Azure.ClientGenerator.Core.clientName(
  redeemInvitationCode::parameters.body,
  "parameters"
);
