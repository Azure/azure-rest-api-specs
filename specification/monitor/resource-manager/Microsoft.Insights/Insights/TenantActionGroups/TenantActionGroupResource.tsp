import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace TenantActionGroups;
/**
 * A tenant action group resource.
 */
model TenantActionGroupResource
  is Azure.ResourceManager.TrackedResource<TenantActionGroup> {
  ...ResourceNameParameter<
    Resource = TenantActionGroupResource,
    KeyName = "tenantActionGroupName",
    SegmentName = "tenantActionGroups",
    NamePattern = "^[A-Za-z][A-Za-z0-9]*$"
  >;
}

alias xmsClientTenantIdParameter = {
  /**
   * The tenant ID of the client making the request.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @header
  `x-ms-client-tenant-id`: string;
};

alias QuotaCounterKeyParentParameters = {
  ...ApiVersionParameter;

  /**
   * The management group id.
   */
  @path
  @segment("managementGroups")
  @key
  managementGroupId: string;

  /**
   *  The name of the action group.
   */
  @path
  @segment("tenantActionGroups")
  @key
  @pattern("^[A-Za-z][A-Za-z0-9]*$")
  @minLength(1)
  @maxLength(260)
  tenantActionGroupName: string;
};

alias QuotaCounterKeyParameters = {
  /**
   * The notification id
   */
  @path
  @key
  @segment("notificationStatus")
  notificationId: string;
};

alias TenantActionGroupResourcesOps = Azure.ResourceManager.Legacy.RoutedOperations<
  QuotaCounterKeyParentParameters,
  QuotaCounterKeyParameters,
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/microsoft.ApiManagement/service/{serviceName}/quotas/{quotaCounterKey}",
  }
>;

@armResourceOperations(#{ omitTags: true, allowStaticRoutes: true })
interface TenantActionGroupResources {
  /**
   * Get a tenant action group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /providers/Microsoft.Management/managementGroups/{managementGroupId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  get is Extension.Read<
    Extension.ManagementGroup<"managementGroupId">,
    TenantActionGroupResource,
    Parameters = {
      ...xmsClientTenantIdParameter;
    },
    Error = Microsoft.Common.ErrorResponse
  >;

  /**
   * Create a new tenant action group or update an existing one.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published PUT operation uses /providers/Microsoft.Management/managementGroups/{managementGroupId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  createOrUpdate is Extension.CreateOrReplaceSync<
    Extension.ManagementGroup<"managementGroupId">,
    TenantActionGroupResource,
    Parameters = {
      ...xmsClientTenantIdParameter;
    },
    Error = Microsoft.Common.ErrorResponse
  >;

  /**
   * Updates an existing tenant action group's tags. To update other fields use the CreateOrUpdate method.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published PATCH operation uses /providers/Microsoft.Management/managementGroups/{managementGroupId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @patch(#{ implicitOptionality: false })
  update is Extension.CustomPatchSync<
    Extension.ManagementGroup<"managementGroupId">,
    TenantActionGroupResource,
    PatchModel = ActionGroupPatchBody,
    Parameters = {
      ...xmsClientTenantIdParameter;
    },
    Error = Microsoft.Common.ErrorResponse
  >;

  /**
   * Delete a tenant action group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published DELETE operation uses /providers/Microsoft.Management/managementGroups/{managementGroupId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  delete is Extension.DeleteSync<
    Extension.ManagementGroup<"managementGroupId">,
    TenantActionGroupResource,
    Parameters = {
      ...xmsClientTenantIdParameter;
    },
    Error = Microsoft.Common.ErrorResponse
  >;

  /**
   * Get a list of all tenant action groups in a management group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /providers/Microsoft.Management/managementGroups/{managementGroupId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  listByManagementGroupId is Extension.ListByTarget<
    Extension.ManagementGroup<"managementGroupId">,
    TenantActionGroupResource,
    Parameters = {
      ...xmsClientTenantIdParameter;
    },
    Response = ArmResponse<TenantActionGroupList>,
    Error = Microsoft.Common.ErrorResponse
  >;
}

/**
 * Send test notifications to a set of provided receivers
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published POST operation uses /providers/Microsoft.Management/managementGroups/{managementGroupId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
@action("createNotifications")
op createNotificationsAtTenantActionGroupResourceLevel is Extension.ActionAsync<
  Extension.ManagementGroup<"managementGroupId">,
  TenantActionGroupResource,
  TenantNotificationRequestBody,
  Response = TestNotificationDetailsResponse,
  Parameters = {
    ...xmsClientTenantIdParameter;
  }
>;

/**
 * Get the test notifications by the notification id
 */
#suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /providers/microsoft.Management/managementGroups/{managementGroupId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
@get
@action("{notificationId}")
@route("/providers/microsoft.Management/managementGroups/{managementGroupId}/providers/microsoft.Insights/tenantActionGroups/{tenantActionGroupName}/notificationStatus/{notificationId}")
op getTestNotificationsAtTenantActionGroupResourceLevel is TenantActionGroupResourcesOps.ActionSync<
  TenantActionGroupResource,
  void,
  ArmResponse<TestNotificationDetailsResponse>,
  Parameters = {
    ...xmsClientTenantIdParameter;
  },
  OverrideErrorType = Microsoft.Common.ErrorResponse
>;
@@maxLength(TenantActionGroupResource.name, 260);
@@minLength(TenantActionGroupResource.name, 1);
@@doc(TenantActionGroupResource.name, "The name of the action group.");
@@doc(
  TenantActionGroupResource.properties,
  "The tenant action groups properties of the resource."
);
@@doc(
  TenantActionGroupResources.createOrUpdate::parameters.resource,
  "The tenant action group to create or use for the update."
);
@@doc(
  TenantActionGroupResources.update::parameters.properties,
  "Parameters supplied to the operation."
);
@@doc(
  createNotificationsAtTenantActionGroupResourceLevel::parameters.body,
  "The notification request body which includes the contact details"
);
