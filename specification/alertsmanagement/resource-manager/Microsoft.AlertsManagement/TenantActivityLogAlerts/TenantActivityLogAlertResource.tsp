import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.AlertsManagement;
/**
 * A Tenant Activity Log Alert rule resource.
 */
model TenantActivityLogAlertResource is Azure.ResourceManager.ProxyResource<
  AlertRuleProperties,
  false
> {
  ...ResourceNameParameter<
    Resource = TenantActivityLogAlertResource,
    KeyName = "alertRuleName",
    SegmentName = "tenantActivityLogAlerts",
    NamePattern = "^[-\\w\\._\\(\\)]+$"
  >;

  /** The location of the resource. Since Azure Activity Log Alerts is a global service, the location of the rules should always be 'global'. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read, Lifecycle.Create)
  location?: string = "global";

  /** The tags of the resource. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  tags?: Record<string>;
}

@armResourceOperations
interface TenantActivityLogAlertResources {
  /**
   * Get a list of all Tenant Activity Log Alert rules in the tenant.
   */
  listByTenant is Extension.ListByTarget<
    Extension.Tenant,
    TenantActivityLogAlertResource,
    Response = ArmResponse<TenantAlertRuleList>
  >;

  /**
   * Get Tenant Activity Log Alert rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing GET operation uses /providers/Microsoft.Management/managementGroups/{managementGroupName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  get is Extension.Read<ManagementGroup, TenantActivityLogAlertResource>;

  /**
   * Create a new Tenant Activity Log Alert rule or update an existing one.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing PUT operation uses /providers/Microsoft.Management/managementGroups/{managementGroupName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  createOrUpdate is Extension.CreateOrReplaceSync<
    ManagementGroup,
    TenantActivityLogAlertResource
  >;

  /**
   * Updates 'tags' and 'enabled' fields in an existing Tenant Alert rule. This method is used to update the Alert rule tags, and to enable or disable the Alert rule. To update other fields use CreateOrUpdate operation.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing PATCH operation uses /providers/Microsoft.Management/managementGroups/{managementGroupName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @patch(#{ implicitOptionality: false })
  update is Extension.CustomPatchSync<
    ManagementGroup,
    TenantActivityLogAlertResource,
    PatchModel = TenantAlertRulePatchObject
  >;

  /**
   * Delete a Tenant Activity Log Alert rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing DELETE operation uses /providers/Microsoft.Management/managementGroups/{managementGroupName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  delete is Extension.DeleteSync<
    ManagementGroup,
    TenantActivityLogAlertResource
  >;

  /**
   * Get a list of all Tenant Activity Log Alert rules in a management group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing GET operation uses /providers/Microsoft.Management/managementGroups/{managementGroupName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  listByManagementGroup is Extension.ListByTarget<
    ManagementGroup,
    TenantActivityLogAlertResource,
    Response = ArmResponse<TenantAlertRuleList>
  >;
}

@@doc(
  TenantActivityLogAlertResource.name,
  "The name of the Tenant Activity Log Alert rule."
);
@@doc(
  TenantActivityLogAlertResource.properties,
  "The Activity Log Alert rule properties of the resource."
);
@@doc(
  TenantActivityLogAlertResources.createOrUpdate::parameters.resource,
  "The Tenant Activity Log Alert rule to create or use for the update."
);
@@doc(
  TenantActivityLogAlertResources.update::parameters.properties,
  "Parameters supplied to the operation."
);
