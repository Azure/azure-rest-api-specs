import "@typespec/rest";
import "@typespec/http";
import "@typespec/openapi";
import "@typespec/versioning";
import "@azure-tools/typespec-autorest";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@azure-tools/typespec-client-generator-core";

import "./model.tsp";

using Azure.Core;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;

@doc("Microsoft Mission Resource Provider management API.")
namespace Microsoft.Mission;

@doc("Workload Interface")
@armResourceOperations
interface Workload {
  get is ArmResourceRead<WorkloadResource>;
  @useFinalStateVia("azure-async-operation")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    WorkloadResource,
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmAsyncOperationHeader
  >;
  #suppress "@typespec/http/deprecated-implicit-optionality" "Legacy implicit optionality - DO NOT COPY"
  @patch(#{ implicitOptionality: true })
  update is ArmCustomPatchAsync<
    WorkloadResource,
    PatchModel = WorkloadPatchModel
  >;
  delete is ArmResourceDeleteWithoutOkAsync<WorkloadResource>;
  listByEnclaveResource is ArmResourceListByParent<WorkloadResource>;
  listBySubscription is ArmListBySubscription<WorkloadResource>;
}

@doc("Virtual Enclave Interface")
@armResourceOperations
interface VirtualEnclave {
  get is ArmResourceRead<EnclaveResource>;
  @useFinalStateVia("azure-async-operation")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    EnclaveResource,
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmAsyncOperationHeader
  >;
  #suppress "@typespec/http/deprecated-implicit-optionality" "Legacy implicit optionality - DO NOT COPY"
  @patch(#{ implicitOptionality: true })
  update is ArmCustomPatchAsync<
    EnclaveResource,
    PatchModel = VirtualEnclavePatchModel
  >;
  delete is ArmResourceDeleteWithoutOkAsync<EnclaveResource>;
  listByResourceGroup is ArmResourceListByParent<EnclaveResource>;
  listBySubscription is ArmListBySubscription<EnclaveResource>;

  @doc("Callback that triggers on approval state change.")
  @armResourceAction(EnclaveResource)
  @added(Microsoft.Mission.Versions.v2024_12_01_preview)
  @renamedFrom(
    Microsoft.Mission.Versions.v2025_05_01_preview,
    "approvalCallback"
  )
  handleApprovalCreation is ArmResourceActionAsync<
    EnclaveResource,
    ApprovalCallbackRequest,
    ApprovalActionResponse
  >;
  @doc("Callback that triggers on approval deletion state change.")
  @armResourceAction(EnclaveResource)
  @added(Microsoft.Mission.Versions.v2024_12_01_preview)
  @renamedFrom(
    Microsoft.Mission.Versions.v2025_05_01_preview,
    "approvalDeletionCallback"
  )
  handleApprovalDeletion is ArmResourceActionAsync<
    EnclaveResource,
    ApprovalDeletionCallbackRequest,
    ApprovalActionResponse
  >;
}

@doc("Community Interface")
@armResourceOperations
interface Community {
  get is ArmResourceRead<CommunityResource>;
  @useFinalStateVia("azure-async-operation")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    CommunityResource,
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmAsyncOperationHeader
  >;
  #suppress "@typespec/http/deprecated-implicit-optionality" "Legacy implicit optionality - DO NOT COPY"
  @patch(#{ implicitOptionality: true })
  update is ArmCustomPatchAsync<
    CommunityResource,
    PatchModel = CommunityPatchModel
  >;
  delete is ArmResourceDeleteWithoutOkAsync<CommunityResource>;
  listByResourceGroup is ArmResourceListByParent<CommunityResource>;
  listBySubscription is ArmListBySubscription<CommunityResource>;

  @autoRoute
  @doc("Checks that the IP Address Space to be allocated for this Community is available.")
  @armResourceAction(CommunityResource)
  @post
  checkAddressSpaceAvailability(
    ...ResourceInstanceParameters<CommunityResource>,

    @doc("Check IP Address Space request body.")
    @bodyRoot
    checkAddressSpaceAvailabilityRequest: CheckAddressSpaceAvailabilityRequest,
  ): ArmResponse<CheckAddressSpaceAvailabilityResponse> | ErrorResponse;
}

@doc("TransitHub Interface")
@armResourceOperations
interface TransitHub {
  get is ArmResourceRead<TransitHubResource>;
  @useFinalStateVia("azure-async-operation")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    TransitHubResource,
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmAsyncOperationHeader
  >;
  #suppress "@typespec/http/deprecated-implicit-optionality" "Legacy implicit optionality - DO NOT COPY"
  @patch(#{ implicitOptionality: true })
  update is ArmCustomPatchAsync<
    TransitHubResource,
    PatchModel = TransitHubPatchModel
  >;
  delete is ArmResourceDeleteWithoutOkAsync<TransitHubResource>;
  listByCommunityResource is ArmResourceListByParent<TransitHubResource>;
  listBySubscription is ArmListBySubscription<TransitHubResource>;
}

@doc("Enclave Connection Interface")
@armResourceOperations
interface EnclaveConnection {
  get is ArmResourceRead<EnclaveConnectionResource>;
  @useFinalStateVia("azure-async-operation")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    EnclaveConnectionResource,
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmAsyncOperationHeader
  >;
  #suppress "@typespec/http/deprecated-implicit-optionality" "Legacy implicit optionality - DO NOT COPY"
  @patch(#{ implicitOptionality: true })
  update is ArmCustomPatchAsync<
    EnclaveConnectionResource,
    PatchModel = EnclaveConnectionPatchModel
  >;
  delete is ArmResourceDeleteWithoutOkAsync<EnclaveConnectionResource>;
  listByResourceGroup is ArmResourceListByParent<EnclaveConnectionResource>;
  listBySubscription is ArmListBySubscription<EnclaveConnectionResource>;

  @doc("Callback that triggers on approval state change.")
  @armResourceAction(EnclaveConnectionResource)
  @renamedFrom(
    Microsoft.Mission.Versions.v2025_05_01_preview,
    "approvalCallback"
  )
  handleApprovalCreation is ArmResourceActionAsync<
    EnclaveConnectionResource,
    ApprovalCallbackRequest,
    ApprovalActionResponse
  >;
  @doc("Callback that triggers on approval deletion state change.")
  @armResourceAction(EnclaveConnectionResource)
  @renamedFrom(
    Microsoft.Mission.Versions.v2025_05_01_preview,
    "approvalDeletionCallback"
  )
  handleApprovalDeletion is ArmResourceActionAsync<
    EnclaveConnectionResource,
    ApprovalDeletionCallbackRequest,
    ApprovalActionResponse
  >;
}

@doc("Enclave Endpoint Interface")
@armResourceOperations
interface EnclaveEndpoints {
  get is ArmResourceRead<EnclaveEndpointResource>;
  @useFinalStateVia("azure-async-operation")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    EnclaveEndpointResource,
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmAsyncOperationHeader
  >;
  #suppress "@typespec/http/deprecated-implicit-optionality" "Legacy implicit optionality - DO NOT COPY"
  @patch(#{ implicitOptionality: true })
  update is ArmCustomPatchAsync<
    EnclaveEndpointResource,
    PatchModel = EnclaveEndpointPatchModel
  >;
  delete is ArmResourceDeleteWithoutOkAsync<EnclaveEndpointResource>;
  listByEnclaveResource is ArmResourceListByParent<EnclaveEndpointResource>;
  listBySubscription is ArmListBySubscription<EnclaveEndpointResource>;

  @doc("Callback that triggers on approval state change.")
  @armResourceAction(EnclaveEndpointResource)
  @added(Microsoft.Mission.Versions.v2024_12_01_preview)
  @renamedFrom(
    Microsoft.Mission.Versions.v2025_05_01_preview,
    "approvalCallback"
  )
  handleApprovalCreation is ArmResourceActionAsync<
    EnclaveEndpointResource,
    ApprovalCallbackRequest,
    ApprovalActionResponse
  >;
  @doc("Callback that triggers on approval deletion state change.")
  @armResourceAction(EnclaveEndpointResource)
  @added(Microsoft.Mission.Versions.v2024_12_01_preview)
  @renamedFrom(
    Microsoft.Mission.Versions.v2025_05_01_preview,
    "approvalDeletionCallback"
  )
  handleApprovalDeletion is ArmResourceActionAsync<
    EnclaveEndpointResource,
    ApprovalDeletionCallbackRequest,
    ApprovalActionResponse
  >;
}

@doc("Community Endpoint Interface")
@armResourceOperations
interface CommunityEndpoints {
  get is ArmResourceRead<CommunityEndpointResource>;
  @useFinalStateVia("azure-async-operation")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    CommunityEndpointResource,
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmAsyncOperationHeader
  >;
  #suppress "@typespec/http/deprecated-implicit-optionality" "Legacy implicit optionality - DO NOT COPY"
  @patch(#{ implicitOptionality: true })
  update is ArmCustomPatchAsync<
    CommunityEndpointResource,
    PatchModel = CommunityEndpointPatchModel
  >;
  delete is ArmResourceDeleteWithoutOkAsync<CommunityEndpointResource>;
  listByCommunityResource is ArmResourceListByParent<CommunityEndpointResource>;
  listBySubscription is ArmListBySubscription<CommunityEndpointResource>;

  @doc("Callback that triggers on approval state change.")
  @armResourceAction(CommunityEndpointResource)
  @added(Microsoft.Mission.Versions.v2024_12_01_preview)
  @renamedFrom(
    Microsoft.Mission.Versions.v2025_05_01_preview,
    "approvalCallback"
  )
  handleApprovalCreation is ArmResourceActionAsync<
    CommunityEndpointResource,
    ApprovalCallbackRequest,
    ApprovalActionResponse
  >;
  @doc("Callback that triggers on approval deletion state change.")
  @armResourceAction(CommunityEndpointResource)
  @added(Microsoft.Mission.Versions.v2024_12_01_preview)
  @renamedFrom(
    Microsoft.Mission.Versions.v2025_05_01_preview,
    "approvalDeletionCallback"
  )
  handleApprovalDeletion is ArmResourceActionAsync<
    CommunityEndpointResource,
    ApprovalDeletionCallbackRequest,
    ApprovalActionResponse
  >;

  @doc("Triggers a manual re-sync of community endpoint connections to all configured sync destinations.")
  @armResourceAction(CommunityEndpointResource)
  @post
  @added(Microsoft.Mission.Versions.v2026_10_01_preview)
  sync is ArmResourceActionAsync<
    CommunityEndpointResource,
    void,
    CommunityEndpointResource
  >;
}

@doc("DedicatedHub Interface")
@added(Microsoft.Mission.Versions.v2025_11_01_preview)
@armResourceOperations
interface DedicatedHub {
  get is ArmResourceRead<DedicatedHubResource>;
  @useFinalStateVia("azure-async-operation")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    DedicatedHubResource,
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmAsyncOperationHeader
  >;
  @patch
  update is ArmCustomPatchAsync<
    DedicatedHubResource,
    PatchModel = DedicatedHubPatchModel
  >;
  delete is ArmResourceDeleteWithoutOkAsync<DedicatedHubResource>;
  listByCommunityResource is ArmResourceListByParent<DedicatedHubResource>;
  listBySubscription is ArmListBySubscription<DedicatedHubResource>;
}

@doc("ServiceCatalog Interface")
@added(Microsoft.Mission.Versions.v2026_11_01_preview)
@armResourceOperations
interface ServiceCatalog {
  get is ArmResourceRead<ServiceCatalogResource>;
  @useFinalStateVia("azure-async-operation")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    ServiceCatalogResource,
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmAsyncOperationHeader
  >;
  @patch
  update is ArmCustomPatchAsync<
    ServiceCatalogResource,
    PatchModel = ServiceCatalogPatchModel,
    LroHeaders = ArmCombinedLroHeaders<FinalResult = ServiceCatalogResource> &
      Azure.Core.Foundations.RetryAfterHeader
  >;
  delete is ArmResourceDeleteWithoutOkAsync<
    ServiceCatalogResource,
    LroHeaders = ArmCombinedLroHeaders<FinalResult = void> &
      Azure.Core.Foundations.RetryAfterHeader
  >;
  listByResourceGroup is ArmResourceListByParent<ServiceCatalogResource>;
  listBySubscription is ArmListBySubscription<ServiceCatalogResource>;
}

@doc("CatalogServices Interface")
@added(Microsoft.Mission.Versions.v2026_11_01_preview)
@armResourceOperations
interface CatalogServices {
  @doc("Gets a service that can be added to a service catalog.")
  get is ArmResourceRead<CatalogServiceResource>;

  @doc("Lists the services that can be added to a service catalog. Returns the services offered in this cloud; the list doesn't depend on the calling subscription.")
  listBySubscription is ArmListBySubscription<CatalogServiceResource>;
}

@doc("Approval Interface")
@armResourceOperations
interface Approval {
  get is ArmResourceRead<ApprovalResource>;
  @useFinalStateVia("azure-async-operation")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    ApprovalResource,
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmAsyncOperationHeader
  >;
  listByParent is ArmResourceListByParent<ApprovalResource>;
  #suppress "@typespec/http/deprecated-implicit-optionality" "Legacy implicit optionality - DO NOT COPY"
  @patch(#{ implicitOptionality: true })
  update is ArmCustomPatchAsync<
    ApprovalResource,
    PatchModel = ApprovalPatchModel
  >;
  delete is ArmResourceDeleteWithoutOkAsync<ApprovalResource>;
  @doc("Upon receiving approval or rejection from approver, this facilitates actions on approval resource")
  @armResourceAction(ApprovalResource)
  @renamedFrom(
    Microsoft.Mission.Versions.v2025_05_01_preview,
    "initiatorCallback"
  )
  notifyInitiator is ArmResourceActionAsync<
    ApprovalResource,
    ApprovalActionRequest,
    ApprovalActionResponse
  >;
}
