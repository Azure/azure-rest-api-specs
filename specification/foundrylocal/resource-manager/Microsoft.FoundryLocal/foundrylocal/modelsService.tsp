import "./modelDeployment.tsp";

using Azure.ResourceManager;

namespace Microsoft.FoundryLocal;

@doc("A service that groups model deployments on an Azure Arc-enabled Kubernetes cluster. Only one ModelsService can exist per Custom Location.")
model ModelsService is TrackedResource<ModelsServiceProperties> {
  ...ResourceNameParameter<
    ModelsService,
    KeyName = "modelsServiceName",
    SegmentName = "modelsServices",
    NamePattern = "^[a-z]([a-z0-9]*(-[a-z0-9]+)*)?$"
  >;
  ...RequiredExtendedLocationProperty;
}

@@minLength(ModelsService.name, 1);
@@maxLength(ModelsService.name, 63);

@doc("Properties of a ModelsService.")
model ModelsServiceProperties {
  @doc("Human-readable service name.")
  @maxLength(256)
  displayName?: string;

  @doc("Provisioning state of the service.")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  @doc("Observed status of the service.")
  @visibility(Lifecycle.Read)
  status?: ModelsServiceStatus;
}

@doc("Observed status of a ModelsService.")
model ModelsServiceStatus {
  @doc("Latest status message. Explains why the latest create or update failed.")
  message?: string;
}

@doc("Update to a ModelsService.")
model ModelsServiceUpdate {
  ...Foundations.ArmTagsProperty;

  @doc("Properties to update.")
  properties?: ModelsServiceUpdateProperties;
}

@doc("The updatable service properties.")
model ModelsServiceUpdateProperties {
  @doc("Human-readable service name.")
  @maxLength(256)
  displayName?: string;
}

@armResourceOperations
interface ModelsServices {
  get is ArmResourceRead<ModelsService>;
  createOrUpdate is ArmResourceCreateOrUpdateAsync<ModelsService>;
  update is ArmCustomPatchAsync<
    ModelsService,
    ModelsServiceUpdate,
    LroHeaders = ArmCombinedLroHeaders<ArmOperationStatus, ModelsService> &
      Azure.Core.Foundations.RetryAfterHeader
  >;
  delete is ArmResourceDeleteWithoutOkAsync<
    ModelsService,
    LroHeaders = ArmCombinedLroHeaders<ArmOperationStatus, ModelsService> &
      Azure.Core.Foundations.RetryAfterHeader
  >;
  listByResourceGroup is ArmResourceListByParent<ModelsService>;
  listBySubscription is ArmListBySubscription<ModelsService>;
}
