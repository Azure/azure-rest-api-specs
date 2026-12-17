import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./AdminRuleCollection.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
// FIXME: BaseAdminRule has no properties property
/**
 * Network base admin rule.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@featureFile(Features.networkManager)
@parentResource(AdminRuleCollection)
@discriminator("kind")
model BaseAdminRule is ChildResourceWithoutPropertiesInstance<{}> {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("ruleName")
  @segment("rules")
  name: string;

  /**
   * The system metadata related to this resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "The generic resource marker exposes this legacy resource envelope property."
  @visibility(Lifecycle.Read)
  systemData?: Azure.ResourceManager.Foundations.SystemData;

  /**
   * Whether the rule is custom or default.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  kind: AdminRuleKind;
}

@featureFile(Features.networkManager)
@armResourceOperations(#{ omitTags: true })
interface BaseAdminRules {
  /**
   * Gets a network manager security configuration admin rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @tag("AdminRules")
  get is ArmResourceRead<BaseAdminRule, Error = CommonErrorResponse>;

  /**
   * Creates or updates an admin rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @tag("AdminRules")
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    BaseAdminRule,
    Error = CommonErrorResponse
  >;

  /**
   * Deletes an admin rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("AdminRules")
  delete is ArmResourceDeleteWithoutOkAsync<
    BaseAdminRule,
    Parameters = {
      /**
       * Deletes the resource even if it is part of a deployed configuration. If the configuration has been deployed, the service will do a cleanup deployment in the background, prior to the delete.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing BaseAdminRules.delete.force retains the force query parameter for DELETE operations; preserve wire compatibility."
      @query("force")
      force?: boolean;
    },
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CommonErrorResponse
  >;

  /**
   * List all network manager security configuration admin rules.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @tag("AdminRules")
  list is ArmResourceListByParent<
    BaseAdminRule,
    Parameters = {
      /**
       * An optional query parameter which specifies the maximum number of records to be returned by the server.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @maxValue(20)
      @minValue(1)
      @query("$top")
      $top?: int32;

      /**
       * SkipToken is only used if a previous operation returned a partial result. If a previous response contains a nextLink element, the value of the nextLink element will include a skipToken parameter that specifies a starting point to use for subsequent calls.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skipToken query parameter in the operation contract."
      @query("$skipToken")
      $skipToken?: string;
    },
    Response = AdminRuleListResult,
    Error = CommonErrorResponse
  >;
}

@@doc(BaseAdminRule.name, "The name of the rule.");
@@doc(
  BaseAdminRules.createOrUpdate::parameters.resource,
  "The admin rule to create or update"
);
