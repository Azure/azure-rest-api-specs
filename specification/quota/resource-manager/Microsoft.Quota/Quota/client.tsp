import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";
import "@typespec/http";

using Azure.ClientGenerator.Core;
using Http;
using Microsoft.Quota;

// csharp
@@clientName(LimitJsonObject, "QuotaLimitJsonObject", "csharp");
@@clientName(LimitObject, "QuotaLimitObject", "csharp");
@@clientName(OperationList, "QuotaOperationListResult", "csharp");
@@clientName(OperationResponse, "QuotaOperationResult", "csharp");
@@clientName(OperationDisplay, "QuotaOperationDisplay", "csharp");
@@clientName(ResourceName, "QuotaRequestResourceName", "csharp");
@@clientName(SubRequest, "QuotaSubRequestDetail", "csharp");
@@alternateType(SubRequest.subRequestId, Azure.Core.uuid, "csharp");
@@clientName(UsagesObject, "QuotaUsagesObject", "csharp");
@@clientName(UsagesProperties, "QuotaUsagesProperties", "csharp");
@@alternateType(UsagesProperties.quotaPeriod, duration, "csharp");
@@clientName(UsagesTypes, "QuotaUsagesType", "csharp");
@@clientName(UsagesProperties.resourceType, "ResourceTypeName", "csharp");
@@clientName(QuotaProperties.resourceType, "ResourceTypeName", "csharp");
@@alternateType(QuotaProperties.quotaPeriod, duration, "csharp");
@@clientName(SubRequest.resourceType, "ResourceTypeName", "csharp");
@@clientName(GroupQuotasEntity, "GroupQuotaEntity", "csharp");
@@clientName(GroupQuotasEntityBase, "GroupQuotaEntityBase", "csharp");
@@clientName(GroupQuotaSubscriptionId, "GroupQuotaSubscription", "csharp");
// The legacy management-group route otherwise derives a path-prefixed resource
// name, removing the shipped GroupQuotaSubscriptionResource and its accessors.
// Keep the GA resource stem independently of the service model's name.
#suppress "@azure-tools/typespec-client-generator-core/client-option" "Preserve the published C# resource name."
#suppress "@azure-tools/typespec-client-generator-core/client-option-requires-scope" "C#-only resource naming."
@@clientOption(
  GroupQuotaSubscriptionIds.get,
  "resource-name",
  "GroupQuotaSubscription",
  "csharp"
);
@@clientName(
  GroupQuotaSubscriptionIdProperties,
  "GroupQuotaSubscriptionProperties",
  "csharp"
);
@@clientName(
  QuotaAllocationRequestStatusProperties.requestSubmitTime,
  "RequestSubmittedOn",
  "csharp"
);
@@clientName(
  SubmittedResourceRequestStatus,
  "GroupQuotaRequestStatus",
  "csharp"
);
@@clientName(
  SubmittedResourceRequestStatusProperties,
  "GroupQuotaRequestStatusProperties",
  "csharp"
);
@@clientName(
  SubmittedResourceRequestStatusProperties.requestSubmitTime,
  "RequestSubmittedOn",
  "csharp"
);
@@clientName(AllocatedToSubscription, "SubscriptionAllocatedQuota", "csharp");
@@clientName(RequestState, "QuotaRequestStatus", "csharp");
@@clientName(ResourceUsages, "GroupQuotaResourceUsages", "csharp");
@@clientName(
  GroupQuotasEntities.groupQuotaLimitsRequestList,
  "GetGroupQuotaLimitsRequests",
  "csharp"
);
@@clientName(
  GroupQuotasEntities.groupQuotaUsagesList,
  "GetGroupQuotaUsages",
  "csharp"
);
@@clientName(QuotaRequestDetails, "QuotaRequestDetail", "csharp");
@@clientName(QuotaLimitTypes, "QuotaLimitType", "csharp");
@@clientName(GroupQuotasEntityPatch, "GroupQuotaEntityPatch", "csharp");
@@clientName(GroupQuotasEntityBase, "GroupQuotaEntityBase", "csharp");
@@clientName(GroupQuotaLimitLists.list, "get", "csharp");
@@clientName(SubscriptionQuotaAllocationsLists.list, "get", "csharp");
@@clientName(
  IncomingQuotaTransfers.listBySubscription,
  "getIncomingQuotaTransfers",
  "csharp"
);

// Avoids .NET analyzer AZC0030, which rejects model names ending in "Request".
@@clientName(
  QuotaTransferCancelRequest,
  "QuotaTransferCancelContent",
  "csharp"
);
@@clientName(
  IncomingQuotaTransferApproveRequest,
  "IncomingQuotaTransferApproveContent",
  "csharp"
);
@@clientName(
  IncomingQuotaTransferRejectRequest,
  "IncomingQuotaTransferRejectContent",
  "csharp"
);

@@clientName(
  QuotaTransferProperties.autoApprove,
  "IsAutoApproveEnabled",
  "csharp"
);
@@clientName(ApprovalRecord, "QuotaTransferApprovalRecord", "csharp");
@@clientName(CancellationRecord, "QuotaTransferCancellationRecord", "csharp");
@@clientName(RejectionRecord, "QuotaTransferRejectionRecord", "csharp");
// Generic transfer state names collide when other SDK namespaces are imported.
// Keep both new types in the existing QuotaTransfer naming family.
@@clientName(TransferStatus, "QuotaTransferStatus", "csharp");
@@clientName(
  TransferProvisioningState,
  "QuotaTransferProvisioningState",
  "csharp"
);
// The service uses British spelling, unlike the published .NET Canceled states.
// Rename only the C# member and retain the "Cancelled" wire value.
@@clientName(TransferStatus.Cancelled, "Canceled", "csharp");
@@alternateType(QuotaTransfer.etag, Azure.Core.eTag, "csharp");
@@alternateType(IncomingQuotaTransfer.etag, Azure.Core.eTag, "csharp");
@@alternateType(
  IncomingQuotaTransferProperties.sourceEtag,
  Azure.Core.eTag,
  "csharp"
);

// These optional server-generated identifiers are GUIDs, but the service models
// declare plain strings. Map both projections to Guid? without changing the
// donor-chosen transferName path key or the JSON string representation.
@@alternateType(QuotaTransferProperties.transferId, Azure.Core.uuid, "csharp");
@@alternateType(
  IncomingQuotaTransferProperties.transferId,
  Azure.Core.uuid,
  "csharp"
);

// The service calls the donor ARM resource ID transferRef. Spell out its purpose
// in C# so callers do not confuse this resource reference with the transfer GUID;
// clientName preserves the service's transferRef JSON key.
@@clientName(
  IncomingQuotaTransferProperties.transferRef,
  "TransferResourceId",
  "csharp"
);

// Preserve the standard .NET ETag acronym instead of the service's Etag casing;
// only the C# member changes, not the sourceEtag JSON key.
@@clientName(
  IncomingQuotaTransferProperties.sourceEtag,
  "SourceETag",
  "csharp"
);

@@usage(QuotaAllocationRequestStatus, Usage.input, "csharp");
@@usage(QuotaAllocationRequestBase, Usage.input, "csharp");
@@usage(GroupQuotaSubscriptionRequestStatusProperties, Usage.input, "csharp");
@@usage(GroupQuotaSubscriptionIdProperties, Usage.input, "csharp");
@@usage(SubmittedResourceRequestStatusProperties, Usage.input, "csharp");
@@usage(GroupQuotaRequestBase, Usage.input, "csharp");
@@usage(GroupQuotaSubscriptionRequestStatus, Usage.input, "csharp");
@@usage(GroupQuotaSubscriptionId, Usage.input, "csharp");
@@usage(SubmittedResourceRequestStatus, Usage.input, "csharp");

@@clientName(Microsoft.Quota, "QuotaMgmtClient", "python");

// Java-specific fixes for breaking changes
@@clientName(ResponseETagHeader.eTag, "etag", "java");

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op currentQuotaLimitBasesCreateOrUpdate(
  ...Azure.ResourceManager.ApiVersionParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  extensionProvider: "Microsoft.Quota",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  resourceName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  scope: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  createQuotaRequest: CurrentQuotaLimitBase,
): CurrentQuotaLimitBase;

@@override(
  CurrentQuotaLimitBases.createOrUpdate,
  currentQuotaLimitBasesCreateOrUpdate,
  "java,python,go,javascript"
);

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op currentQuotaLimitBasesGet(
  ...Azure.ResourceManager.ApiVersionParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  extensionProvider: "Microsoft.Quota",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  resourceName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  scope: string,
): CurrentQuotaLimitBase;

@@override(
  CurrentQuotaLimitBases.get,
  currentQuotaLimitBasesGet,
  "java,python,go,javascript"
);

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op currentQuotaLimitBasesUpdate(
  ...Azure.ResourceManager.ApiVersionParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  extensionProvider: "Microsoft.Quota",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  resourceName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  scope: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  createQuotaRequest: CurrentQuotaLimitBase,
): CurrentQuotaLimitBase;

@@override(
  CurrentQuotaLimitBases.update,
  currentQuotaLimitBasesUpdate,
  "java,python,go,javascript"
);

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op quotaRequestStatusGet(
  ...Azure.ResourceManager.ApiVersionParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  extensionProvider: "Microsoft.Quota",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  id: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  scope: string,
): QuotaRequestDetails;

@@override(
  QuotaRequestStatus.get,
  quotaRequestStatusGet,
  "java,python,go,javascript"
);

#suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: This SDK-only parameter override is not a REST operation and preserves the existing client signature."
#suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-api-version" "FIXME: review suppression and update justification"
#suppress "@azure-tools/typespec-azure-resource-manager/use-interface" "customization"
#suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
op currentUsagesBasesGet(
  ...Azure.ResourceManager.ApiVersionParameter,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  extensionProvider: "Microsoft.Quota",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  resourceName: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "override"
  @path
  scope: string,
): CurrentUsagesBase;

@@override(
  CurrentUsagesBases.get,
  currentUsagesBasesGet,
  "java,python,go,javascript"
);
