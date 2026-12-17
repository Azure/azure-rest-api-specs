import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./SBSubscription.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;

namespace Microsoft.ServiceBus;
/**
 * Description of Rule Resource.
 */
@parentResource(SBSubscription)
model Rule is Azure.ResourceManager.ProxyResource<Ruleproperties> {
  ...ResourceNameParameter<
    Resource = Rule,
    KeyName = "ruleName",
    SegmentName = "rules",
    NamePattern = ""
  >;

  /**
   * The geo-location where the resource lives
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "Required to preserve wire compatibility with the legacy Service Bus ARM REST contract during OpenAPI-to-TypeSpec conversion; changing this shape would be a breaking change."
  @visibility(Lifecycle.Read)
  location?: string;
}

@armResourceOperations
interface Rules {
  /**
   * Retrieves the description for the specified rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  get is ArmResourceRead<Rule, Error = ErrorResponse>;

  /**
   * Creates a new rule and updates an existing rule
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "Required to preserve wire compatibility with the legacy Service Bus ARM REST contract during OpenAPI-to-TypeSpec conversion; changing this shape would be a breaking change."
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    Rule,
    Response = ArmResourceUpdatedResponse<Rule>,
    Error = ErrorResponse
  >;

  /**
   * Deletes an existing rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  delete is ArmResourceDeleteSync<Rule, Error = ErrorResponse>;

  /**
   * List all the rules within given topic-subscription
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  listBySubscriptions is ArmResourceListByParent<
    Rule,
    Parameters = {
      /**
       * Skip is only used if a previous operation returned a partial result. If a previous response contains a nextLink element, the value of the nextLink element will include a skip parameter that specifies a starting point to use for subsequent calls.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skip query parameter in the operation contract."
      @maxValue(1000)
      @query("$skip")
      $skip?: int32;

      /**
       * May be used to limit the number of results to the most recent N usageDetails.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @maxValue(1000)
      @minValue(1)
      @query("$top")
      $top?: int32;
    },
    Error = ErrorResponse
  >;
}

@@maxLength(Rule.name, 50);
@@minLength(Rule.name, 1);
@@doc(Rule.name, "The rule name.");
@@doc(Rule.properties, "Properties of Rule resource");
@@doc(
  Rules.createOrUpdate::parameters.resource,
  "Parameters supplied to create a rule."
);
