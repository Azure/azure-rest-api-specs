// FIXME: Operations in this file are not detected as a resource operation, please confirm the conversion result manually

import "@azure-tools/typespec-azure-core";
import "@typespec/rest";
import "./models.tsp";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using TypeSpec.OpenAPI;

namespace PrivateLinkScopesApi;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface PrivateLinkScopeOperationStatusOperationGroup {
  /**
   * Get the status of an azure asynchronous operation associated with a private link scope operation.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published GET operation PrivateLinkScopesApi.PrivateLinkScopeOperationStatusOperationGroup.get and its existing wire contract while ARM operation registration is migrated."
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Insights/privateLinkScopeOperationStatuses/{asyncOperationId}")
  @get
  @tag("asyncOperations")
  get(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ResourceGroupParameter,

    /**
     * The operation Id.
     */
    @path
    asyncOperationId: string,
  ): ArmResponse<OperationStatus> | ErrorResponse;
}
