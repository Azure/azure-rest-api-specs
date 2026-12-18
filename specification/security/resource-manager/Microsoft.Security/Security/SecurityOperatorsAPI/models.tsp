import "@typespec/rest";
import "@typespec/http";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "../Common/main.tsp";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.Core;
using Azure.ResourceManager;
using Azure.ResourceManager.Foundations;
using Common;

namespace SecurityOperatorsAPI;

/**
 * List of SecurityOperator response.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
model SecurityOperatorList {
  /**
   * List of SecurityOperator configurations
   */
  @pageItems
  value: SecurityOperator[];
}
