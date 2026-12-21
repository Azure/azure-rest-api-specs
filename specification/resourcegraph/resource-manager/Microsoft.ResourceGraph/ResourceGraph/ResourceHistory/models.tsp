import "@typespec/rest";
import "@typespec/http";
import "@azure-tools/typespec-azure-resource-manager";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using Azure.ResourceManager.Foundations;

namespace ResourceHistory;

alias ResultFormat = ResourceGraphCommon.ResultFormat;
alias DateTimeInterval = ResourceGraphCommon.DateTimeInterval;

/**
 * Describes a history request to be executed.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model ResourcesHistoryRequest {
  /**
   * Azure subscriptions against which to execute the query.
   */
  subscriptions?: string[];

  /**
   * The resources query.
   */
  query?: string;

  /**
   * The history request evaluation options
   */
  options?: ResourcesHistoryRequestOptions;

  /**
   * Azure management groups against which to execute the query. Example: [ 'mg1', 'mg2' ]
   */
  managementGroups?: string[];
}

/**
 * The options for history request evaluation
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model ResourcesHistoryRequestOptions {
  /**
   * The time interval used to fetch history.
   */
  interval?: DateTimeInterval;

  /**
   * The maximum number of rows that the query should return. Overrides the page size when ```$skipToken``` property is present.
   */
  @maxValue(1000)
  @minValue(1)
  $top?: int32;

  /**
   * The number of rows to skip from the beginning of the results. Overrides the next page offset when ```$skipToken``` property is present.
   */
  @minValue(0)
  $skip?: int32;

  /**
   * Continuation token for pagination, capturing the next page size and offset, as well as the context of the query.
   */
  $skipToken?: string;

  /**
   * Defines in which format query result returned.
   */
  resultFormat?: ResultFormat;
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Preserve the existing ResourcesHistoryResult additional-properties contract for backward compatibility."
model ResourcesHistoryResult {
  ...Record<unknown>;
}
