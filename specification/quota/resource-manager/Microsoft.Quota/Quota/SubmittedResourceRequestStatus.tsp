import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./GroupQuotasEntity.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Quota;
/**
 * Status of a single GroupQuota request.
 */
@parentResource(GroupQuotasEntity)
model SubmittedResourceRequestStatus
  is Azure.ResourceManager.ProxyResource<SubmittedResourceRequestStatusProperties> {
  ...ResourceNameParameter<
    Resource = SubmittedResourceRequestStatus,
    KeyName = "requestId",
    SegmentName = "groupQuotaRequests",
    NamePattern = ""
  >;
}

@armResourceOperations
interface SubmittedResourceRequestStatuses {
  /**
   * Get API to check the status of a GroupQuota request by requestId.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /providers/Microsoft.Management/managementGroups/{managementGroupId} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  get is Extension.Read<
    Extension.ManagementGroup<"managementGroupId">,
    SubmittedResourceRequestStatus
  >;
}

@@doc(SubmittedResourceRequestStatus.name, "Request Id.");
@@doc(SubmittedResourceRequestStatus.properties, "");
