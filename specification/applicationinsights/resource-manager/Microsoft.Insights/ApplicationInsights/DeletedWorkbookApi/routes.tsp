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

using ApplicationInsightsCommonTypes;

namespace DeletedWorkbookApi;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface DeletedWorkbooksOperationGroup {
  /**
   * Get all recently deleted Workbooks in a specified subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published deleted workbooks operation uses DeletedWorkbookError."
  @autoRoute
  @get
  @list
  @action("deletedWorkbooks")
  listBySubscription is ArmProviderActionSync<
    Response = DeletedWorkbooksListResult,
    Scope = SubscriptionActionScope,
    Parameters = {
      /**
       * Category of workbook to return.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing category query parameter in the operation contract."
      @query("category")
      category?: CategoryType;

      /**
       * Tags presents on each workbook returned.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing tags query parameter in the operation contract."
      @query("tags")
      tags?: string[];
    },
    Error = DeletedWorkbookError
  >;
}
