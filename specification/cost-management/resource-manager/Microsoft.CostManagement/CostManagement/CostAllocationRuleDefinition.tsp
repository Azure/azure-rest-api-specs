import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.CostManagement;
/**
 * The cost allocation rule model definition
 */
@tenantResource
model CostAllocationRuleDefinition
  is Azure.ResourceManager.ProxyResource<CostAllocationRuleProperties> {
  ...ResourceNameParameter<
    Resource = CostAllocationRuleDefinition,
    KeyName = "ruleName",
    SegmentName = "costAllocationRules",
    NamePattern = "[A-Za-z0-9\\-_]+"
  >;
}

alias CostAllocationRuleDefinitionsOps = Extension.ExternalResource<
  "microsoft.Billing",
  "billingAccounts",
  "billingAccountId",
  Description = "BillingAccount ID",
  ParentType = "Tenant"
>;

@armResourceOperations
interface CostAllocationRuleDefinitions {
  /**
   * Get a cost allocation rule by rule name and billing account or enterprise enrollment.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing GET operation uses /providers/microsoft.Billing/billingAccounts/{billingAccountId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  get is Extension.Read<
    CostAllocationRuleDefinitionsOps,
    CostAllocationRuleDefinition,
    Error = ErrorResponse
  >;

  /**
   * Create/Update a rule to allocate cost between different resources within a billing account or enterprise enrollment.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing PUT operation uses /providers/microsoft.Billing/billingAccounts/{billingAccountId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  createOrUpdate is Extension.CreateOrReplaceSync<
    CostAllocationRuleDefinitionsOps,
    CostAllocationRuleDefinition,
    Error = ErrorResponse
  >;

  /**
   * Delete cost allocation rule for billing account or enterprise enrollment.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing DELETE operation uses /providers/microsoft.Billing/billingAccounts/{billingAccountId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  delete is Extension.DeleteSync<
    CostAllocationRuleDefinitionsOps,
    CostAllocationRuleDefinition,
    Error = ErrorResponse
  >;

  /**
   * Get the list of all cost allocation rules for a billing account or enterprise enrollment.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing GET operation uses /providers/microsoft.Billing/billingAccounts/{billingAccountId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  list is Extension.ListByTarget<
    CostAllocationRuleDefinitionsOps,
    CostAllocationRuleDefinition,
    Response = ArmResponse<CostAllocationRuleList>,
    Error = ErrorResponse
  >;
}

@@doc(
  CostAllocationRuleDefinition.name,
  "Cost allocation rule name. The name cannot include spaces or any non alphanumeric characters other than '_' and '-'. The max length is 260 characters."
);
@@doc(
  CostAllocationRuleDefinition.properties,
  "Cost allocation rule properties"
);
@@doc(
  CostAllocationRuleDefinitions.createOrUpdate::parameters.resource,
  "Cost allocation rule to be created or updated"
);
