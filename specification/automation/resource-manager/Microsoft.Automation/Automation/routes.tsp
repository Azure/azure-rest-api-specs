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

namespace Microsoft.Automation;

#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface deletedAutomationAccountsOperationGroup {
  /**
   * Retrieve deleted automation account.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Automation.deletedAutomationAccountsOperationGroup.listBySubscription and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @operationId("deletedAutomationAccounts_ListBySubscription")
  @tag("DeletedAutomationAccounts")
  @autoRoute
  @get
  @action("deletedAutomationAccounts")
  listBySubscription is ArmProviderActionSync<
    Response = DeletedAutomationAccountListResult,
    Scope = SubscriptionActionScope
  >;
}
