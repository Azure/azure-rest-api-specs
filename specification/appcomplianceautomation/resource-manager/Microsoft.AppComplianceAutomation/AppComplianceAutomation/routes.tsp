import "@azure-tools/typespec-azure-core";
import "@typespec/rest";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "./models/models.tsp";

using Azure.ResourceManager;

namespace Microsoft.AppComplianceAutomation;

interface Operations extends Azure.ResourceManager.Operations {}

alias PlaceholderResource = Azure.ResourceManager.Foundations.ProxyResource;

alias ArmProviderActionAsync<
  Request extends {} | void,
  Response extends {} | void,
  Parameters extends {} = {},
  LroHeaders extends TypeSpec.Reflection.Model = ArmLroLocationHeader &
    Azure.Core.Foundations.RetryAfterHeader
> = Azure.ResourceManager.ArmResourceActionAsync<
  PlaceholderResource,
  Request,
  Response | ArmAcceptedLroResponse<"Accepted", LroHeaders>,
  BaseParameters = ApiVersionParameter,
  Parameters = Parameters,
  LroHeaders = ArmLroLocationHeader<
    Azure.Core.StatusMonitorPollingOptions<ArmOperationStatus>,
    Response,
    string
  >
>;

alias ArmProviderActionSync<
  Request extends {} | void,
  Response extends {} | void,
  Parameters extends {} = {}
> = Azure.ResourceManager.ArmResourceActionSync<
  PlaceholderResource,
  Request,
  Response,
  BaseParameters = ApiVersionParameter,
  Parameters = Parameters
>;

@armResourceOperations
@tag("AppComplianceAutomation")
interface ProviderActions {
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  @doc("Check if the given name is available for a report.")
  checkNameAvailability is ArmProviderActionSync<
    Azure.ResourceManager.Foundations.CheckNameAvailabilityRequest,
    Azure.ResourceManager.Foundations.CheckNameAvailabilityResponse
  >;

  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  @doc("Get the count of reports.")
  getCollectionCount is ArmProviderActionSync<
    GetCollectionCountRequest,
    GetCollectionCountResponse
  >;

  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  @doc("Get the resource overview status.")
  getOverviewStatus is ArmProviderActionSync<
    GetOverviewStatusRequest,
    GetOverviewStatusResponse
  >;

  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  @doc("Onboard given subscriptions to Microsoft.AppComplianceAutomation provider.")
  onboard is ArmProviderActionAsync<OnboardRequest, OnboardResponse>;

  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  @doc("Trigger quick evaluation for the given subscriptions.")
  triggerEvaluation is ArmProviderActionAsync<
    TriggerEvaluationRequest,
    TriggerEvaluationResponse
  >;

  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  @doc("List the storage accounts which are in use by related reports")
  listInUseStorageAccounts is ArmProviderActionSync<
    ListInUseStorageAccountsRequest,
    ListInUseStorageAccountsResponse
  >;
}
#suppress "deprecated" "LEGACY - DO NOT COPY - FIX"
@@encodedName(
  ArmProviderActionAsync::parameters.body,
  "application/json",
  "parameters"
);
#suppress "deprecated" "LEGACY - DO NOT COPY - FIX"
@@encodedName(
  ArmProviderActionSync::parameters.body,
  "application/json",
  "parameters"
);
