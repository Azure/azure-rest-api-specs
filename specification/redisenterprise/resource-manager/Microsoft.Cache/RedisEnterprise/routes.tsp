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

namespace Microsoft.Cache;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "Suppressed warnings during typespec conversion that are required to avoid breaking changes."
interface OperationsStatusOperationGroup {
  /**
   * Gets the status of operation.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published GET operation Microsoft.Cache.OperationsStatusOperationGroup.get and its existing wire contract while ARM operation registration is migrated."
  @route("/subscriptions/{subscriptionId}/providers/Microsoft.Cache/locations/{location}/operationsStatus/{operationId}")
  @get
  get(
    ...ApiVersionParameter,
    ...LocationResourceParameter,
    ...SubscriptionIdParameter,

    /**
     * The ID of an ongoing async operation.
     */
    @minLength(1)
    @path
    operationId: string,
  ): ArmResponse<OperationStatus> | ErrorResponse;
}
