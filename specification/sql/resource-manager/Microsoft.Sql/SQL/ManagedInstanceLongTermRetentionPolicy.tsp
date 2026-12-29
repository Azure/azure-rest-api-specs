import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./ManagedDatabase.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Sql;
/**
 * A long term retention policy.
 */
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@parentResource(ManagedDatabase)
@Azure.ResourceManager.Legacy.feature(
  Features.ManagedInstanceLongTermRetentionPolicies
)
model ManagedInstanceLongTermRetentionPolicy
  is Azure.ResourceManager.ProxyResource<ManagedInstanceLongTermRetentionPolicyProperties> {
  ...ResourceNameParameter<
    Resource = ManagedInstanceLongTermRetentionPolicy,
    KeyName = "policyName",
    SegmentName = "backupLongTermRetentionPolicies",
    NamePattern = "",
    Type = ManagedInstanceLongTermRetentionPolicyName
  >;
}

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations
@Azure.ResourceManager.Legacy.feature(
  Features.ManagedInstanceLongTermRetentionPolicies
)
interface ManagedInstanceLongTermRetentionPolicies {
  /**
   * Gets a managed database's long term retention policy.
   */
  get is ArmResourceRead<ManagedInstanceLongTermRetentionPolicy>;

  /**
   * Sets a managed database's long term retention policy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    ManagedInstanceLongTermRetentionPolicy,
    Response =
      | ArmResourceUpdatedResponse<ManagedInstanceLongTermRetentionPolicy>
      | ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = ManagedInstanceLongTermRetentionPolicy> &
          Azure.Core.Foundations.RetryAfterHeader>
  >;

  /**
   * Deletes a managed database's long term retention policy.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-response-mismatch" "Back compat: Preserve the existing shipped LRO response and final-result contract; aligning them would change generated OpenAPI and SDKs."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "Existing DELETE 200 response body is retained for backward compatibility."
  delete is ArmResourceDeleteWithoutOkAsync<
    ManagedInstanceLongTermRetentionPolicy,
    Response =
      | ArmResponse<ManagedInstanceLongTermRetentionPolicy>
      | ArmDeleteAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = ManagedInstanceLongTermRetentionPolicy>>
  >;

  /**
   * Gets a database's long term retention policy.
   */
  listByDatabase is ArmResourceListByParent<ManagedInstanceLongTermRetentionPolicy>;
}

@@doc(
  ManagedInstanceLongTermRetentionPolicy.name,
  "The policy name. Should always be Default."
);
@@doc(
  ManagedInstanceLongTermRetentionPolicy.properties,
  "Resource properties."
);
@@doc(
  ManagedInstanceLongTermRetentionPolicies.createOrUpdate::parameters.resource,
  "The long term retention policy info."
);
