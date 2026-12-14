import "@typespec/http";
import "@typespec/rest";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using Azure.ResourceManager;

namespace Microsoft.FoundryLocal;

// ----------------------------------------------------------------------------
// Shared envelope models
// ----------------------------------------------------------------------------

@doc("Provisioning state of a resource.")
union ProvisioningState {
  ResourceProvisioningState,

  @doc("The resource request has been accepted for processing.")
  Accepted: "Accepted",

  @doc("The resource is being provisioned.")
  Provisioning: "Provisioning",

  @doc("The resource is being deleted.")
  Deleting: "Deleting",

  string,
}

@doc("Required extended location for a Foundry Local resource.")
model RequiredExtendedLocationProperty {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "Arc-only resources require extendedLocation in the resource envelope (Extended Locations §18)."
  @doc("Custom Location of the Arc-enabled Kubernetes cluster. Cannot be changed after creation.")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  extendedLocation: Foundations.ExtendedLocation;
}

// ----------------------------------------------------------------------------
// Status types
// ----------------------------------------------------------------------------

@doc("Observed lifecycle phase of a model deployment on the cluster.")
union ModelDeploymentPhase {
  @doc("Accepted but not yet scheduled.")
  Pending: "Pending",

  @doc("Being created.")
  Creating: "Creating",

  @doc("Starting and not yet ready.")
  Starting: "Starting",

  @doc("Running. Readiness is reported in `conditions`.")
  Running: "Running",

  @doc("Being updated.")
  Updating: "Updating",

  @doc("Failed. See `message`.")
  Error: "Error",

  @doc("Being deleted.")
  Terminating: "Terminating",

  string,
}

@doc("Standard Kubernetes-style condition type for a model deployment.")
union ModelDeploymentConditionType {
  @doc("Whether the deployment is available and serving traffic.")
  Available: "Available",

  @doc("Whether a rollout is in progress or has completed.")
  Progressing: "Progressing",

  @doc("Whether the deployment is in a degraded state.")
  Degraded: "Degraded",

  string,
}

@doc("Standard Kubernetes-style condition status.")
union ModelDeploymentConditionStatus {
  @doc("The condition is currently true.")
  True: "True",

  @doc("The condition is currently false.")
  False: "False",

  @doc("The current condition status is unknown.")
  Unknown: "Unknown",

  string,
}

@doc("Detailed status condition reported for a model deployment.")
model ModelDeploymentCondition {
  @doc("Condition type.")
  type: ModelDeploymentConditionType;

  @doc("Condition status.")
  status: ModelDeploymentConditionStatus;

  @doc("Machine-readable reason for the last transition.")
  reason?: string;

  @doc("Human-readable message describing the condition.")
  message?: string;

  @doc("Time of the last transition.")
  lastTransitionTime?: utcDateTime;
}

@doc("The model the deployment is currently serving.")
model ResolvedModel {
  @doc("Model name.")
  name?: string;

  @doc("Model variant.")
  variant?: string;

  @doc("Model asset ID.")
  @maxLength(256)
  assetId?: string;
}

@doc("Observed status of a model deployment.")
model ModelDeploymentStatus {
  @doc("Current lifecycle phase.")
  phase?: ModelDeploymentPhase;

  @doc("Latest status message. Explains why the latest create or update failed, and whether the previous configuration is still serving.")
  message?: string;

  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
  @doc("Inference endpoint URL, once ready.")
  endpointUrl?: url;

  @doc("Number of replicas ready to serve.")
  @minValue(0)
  readyReplicas?: int32;

  @doc("Latest conditions.")
  @identifiers(#["type"])
  conditions?: ModelDeploymentCondition[];

  @doc("The model currently serving. Can differ from `properties.model` after a failed update.")
  resolvedModel?: ResolvedModel;

  @doc("Time the status was last updated.")
  lastObservedAt?: utcDateTime;
}

// ----------------------------------------------------------------------------
// Workload and runtime configuration
// ----------------------------------------------------------------------------

@doc("Supported compute types for a model deployment.")
union ComputeType {
  @doc("CPU compute.")
  Cpu: "Cpu",

  @doc("GPU compute.")
  Gpu: "Gpu",

  string,
}

@doc("Type of inference workload served by a model deployment.")
union WorkloadType {
  @doc("Generative inference workload.")
  Generative: "Generative",

  @doc("Predictive inference workload, such as classification or object detection. Requires a `Custom` model.")
  Predictive: "Predictive",

  string,
}

@doc("Inference runtime engine that serves the model.")
union RuntimeType {
  @doc("ONNX Runtime GenAI engine.")
  OnnxGenai: "OnnxGenai",

  @doc("vLLM engine. Requires GPU compute.")
  Vllm: "Vllm",

  @doc("Forwards inference requests to a Models-as-a-Service deployment. Required for `Maas` models.")
  Maas: "Maas",

  string,
}

@doc("Inference-aware load balancing across replicas.")
model EppConfig {
  @doc("Whether inference-aware load balancing is enabled. If omitted, the cluster default applies.")
  enabled?: boolean;
}

@doc("vLLM settings.")
model VllmConfig {
  @doc("Model cache size per replica, in GiB. The cache is not persisted. If omitted, the cluster default applies.")
  @minValue(1)
  modelCacheStorageGi?: int32;

  @doc("Inference-aware load balancing settings.")
  epp?: EppConfig;
}

// ----------------------------------------------------------------------------
// Resource requirements, tolerations, endpoint
// ----------------------------------------------------------------------------

@doc("Resources reserved for each replica.")
model ResourceRequests {
  @doc("CPU request, for example '500m' or '2'. If omitted, the cluster default applies.")
  cpu?: string;

  @doc("Memory request, for example '512Mi' or '4Gi'. If omitted, the cluster default applies.")
  memory?: string;
}

@doc("Maximum resources for each replica.")
model ResourceLimits {
  @doc("CPU limit. If omitted, the cluster default applies.")
  cpu?: string;

  @doc("Memory limit. If omitted, the cluster default applies.")
  memory?: string;

  @doc("Number of GPUs. Required when `compute` is `Gpu`.")
  @minValue(0)
  @maxValue(8)
  gpu?: int32;
}

@doc("Resource requests and limits for each replica.")
model ResourceRequirements {
  @doc("Resource requests.")
  requests?: ResourceRequests;

  @doc("Resource limits.")
  limits?: ResourceLimits;
}

@doc("Toleration operator.")
union TolerationOperator {
  @doc("Toleration value must equal the taint value.")
  Equal: "Equal",

  @doc("Toleration matches any value.")
  Exists: "Exists",

  string,
}

@doc("Taint effect.")
union TolerationEffect {
  @doc("Replicas are not scheduled on the node unless they tolerate the taint.")
  NoSchedule: "NoSchedule",

  @doc("Scheduling on the node is avoided but not prevented.")
  PreferNoSchedule: "PreferNoSchedule",

  @doc("Running replicas that do not tolerate the taint are evicted.")
  NoExecute: "NoExecute",

  string,
}

@doc("A Kubernetes toleration that allows replicas to run on tainted nodes.")
model Toleration {
  #suppress "@azure-tools/typespec-azure-resource-manager/secret-prop" "Kubernetes taint key is an identifier, not a secret."
  @doc("Taint key to tolerate.")
  @minLength(1)
  key: string;

  @doc("`Equal` matches key and value; `Exists` matches the key only.")
  operator: TolerationOperator;

  @doc("Taint value. Required when `operator` is `Equal`.")
  value?: string;

  @doc("Taint effect to tolerate.")
  effect: TolerationEffect;

  @doc("Seconds to tolerate the taint. Valid only for `NoExecute`.")
  @minValue(0)
  tolerationSeconds?: int32;
}

@doc("Where the inference endpoint is reachable from.")
union EndpointExposure {
  @doc("Reachable only from within the cluster.")
  Internal: "Internal",

  @doc("Reachable from outside the cluster.")
  External: "External",

  @doc("Not exposed.")
  None: "None",

  string,
}

@doc("Inference endpoint configuration.")
model EndpointConfig {
  @doc("Where the endpoint is reachable from. Defaults to `Internal`.")
  exposure?: EndpointExposure;

  @doc("Hostname the endpoint is served on.")
  @maxLength(253)
  host?: string;

  @doc("URL path of the endpoint. Defaults to the deployment name.")
  path?: string;

  @doc("Path that incoming requests are rewritten to.")
  rewritePath?: string;
}

// ----------------------------------------------------------------------------
// Model (discriminated union)
// ----------------------------------------------------------------------------

@doc("Kind of model served by a deployment.")
union ModelKind {
  @doc("Model from the Foundry Local catalog.")
  Catalog: "Catalog",

  @doc("Models-as-a-Service deployment.")
  Maas: "Maas",

  @doc("Model from an Azure Machine Learning registry.")
  Custom: "Custom",

  string,
}

@doc("The model served by a deployment. `kind` selects the model type.")
@discriminator("kind")
model Model {
  @doc("The model type.")
  kind: ModelKind;
}

@doc("Reference to a model from the Foundry Local catalog.")
model CatalogModel extends Model {
  kind: ModelKind.Catalog;

  @doc("Asset ID of a Foundry Local catalog model, including an exact version. 'latest' is not supported.")
  @minLength(1)
  @maxLength(256)
  @pattern("^azureml://registries/[A-Za-z0-9][A-Za-z0-9_-]*/models/[A-Za-z0-9][A-Za-z0-9_.-]*/versions/[A-Za-z0-9][A-Za-z0-9_.-]*$")
  assetId: string;
}

@doc("Type of custom model source.")
union CustomModelSourceKind {
  @doc("Azure Machine Learning registry source.")
  AzureML: "AzureML",

  string,
}

@doc("Source of a custom model.")
@discriminator("kind")
model CustomModelSource {
  @doc("The custom source type.")
  kind: CustomModelSourceKind;
}

@doc("An Azure Machine Learning registry model. Specify either `assetId`, or `registry`, `model` and `tag`; with `registry`, `model` and `tag`, `compute` and `runtime` are required.")
model AzureMlCustomModelSource extends CustomModelSource {
  kind: CustomModelSourceKind.AzureML;

  @doc("Asset ID of a private model registered on the cluster, including an exact version. `compute` and `runtime` are inferred if omitted and must match the model if set. Omit `task`. Responses may return the equivalent `registry`, `model` and `tag`.")
  @minLength(1)
  @maxLength(256)
  @pattern("^azureml://registries/[A-Za-z0-9][A-Za-z0-9_-]*/models/[A-Za-z0-9][A-Za-z0-9_.-]*/versions/[A-Za-z0-9][A-Za-z0-9_.-]*$")
  assetId?: string;

  @doc("Registry name, not a URL or resource ID. Case-insensitive.")
  @minLength(1)
  @maxLength(253)
  @pattern("^[A-Za-z0-9][A-Za-z0-9_-]*$")
  registry?: string;

  @doc("Model name in the registry. Case-sensitive.")
  @minLength(1)
  @maxLength(253)
  `model`?: string;

  @doc("Model version, or 'latest' for the newest version when deployed.")
  @minLength(1)
  @maxLength(1024)
  tag?: string;
}

@doc("A custom model.")
model CustomModel extends Model {
  kind: ModelKind.Custom;

  @doc("Inference task, such as chat-completion or automatic-speech-recognition.")
  @minLength(1)
  @maxLength(64)
  task?: string;

  @doc("Where the model comes from.")
  source: CustomModelSource;
}

@doc("SKU for a Models-as-a-Service deployment.")
model MaasSku {
  @doc("SKU name, for example 'ProvisionedManaged'. Cannot be changed after creation.")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  @minLength(1)
  @maxLength(64)
  name: string;

  @doc("Capacity units.")
  @minValue(1)
  @maxValue(100000)
  capacity: int32;
}

@doc("MaaS model format.")
union MaasFormat {
  @doc("OpenAI-compatible API.")
  OpenAI: "OpenAI",

  string,
}

@doc("A Models-as-a-Service (MaaS) deployment that inference requests are forwarded to. If set, `runtime` must be `Maas` and `compute` must be `Cpu`.")
model MaasModel extends Model {
  kind: ModelKind.Maas;

  @doc("API format.")
  format: MaasFormat;

  @doc("MaaS model name, for example 'gpt-4o'.")
  @minLength(1)
  @maxLength(253)
  modelName: string;

  @doc("MaaS model version, for example '2024-08-06'.")
  @minLength(1)
  @maxLength(64)
  modelVersion: string;

  @doc("Name of a MaaS backend configured on the cluster. Cannot be changed after creation.")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  @minLength(1)
  @maxLength(47)
  @pattern("^[a-z][a-z0-9-]{0,46}$")
  backendRef: string;

  @doc("Name of the MaaS deployment. Cannot be changed after creation.")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  @minLength(1)
  @maxLength(25)
  @pattern("^[a-z0-9]([a-z0-9-]{0,23}[a-z0-9])?$")
  maasDeploymentName: string;

  @doc("SKU for the MaaS deployment.")
  sku: MaasSku;
}

// ----------------------------------------------------------------------------
// ModelDeployment resource
// ----------------------------------------------------------------------------

@doc("Properties of a model deployment.")
model ModelDeploymentProperties {
  @doc("Provisioning state. `Failed` means the latest create or update was not applied; after a failed update the previous configuration can keep serving.")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  @doc("The model to serve. Can be changed after creation, but not to or from a `Maas` model.")
  `model`: Model;

  @doc("Compute type. Derived from the model for catalog and registered models. Cannot be set after creation, but can change when the model changes.")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  compute?: ComputeType;

  @doc("Inference workload type. Defaults to `Generative`. Cannot be changed after creation.")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  workloadType?: WorkloadType = WorkloadType.Generative;

  @doc("Inference runtime. Derived from the model for catalog and registered models. Cannot be set after creation, but can change when the model changes.")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  runtime?: RuntimeType;

  @doc("Human-readable deployment name.")
  @maxLength(256)
  displayName?: string;

  @doc("Number of replicas. Defaults to 1.")
  @minValue(1)
  @maxValue(100)
  replicas?: int32 = 1;

  @doc("vLLM settings. Used only when `runtime` is `Vllm`.")
  vllmConfig?: VllmConfig;

  @doc("Resource requests and limits for each replica.")
  resources?: ResourceRequirements;

  @doc("Tolerations that allow replicas to run on tainted nodes.")
  @identifiers(#[])
  tolerations?: Toleration[];

  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Kubernetes node selector labels are user-defined and free-form (any cluster admin can introduce new node labels). The cluster, not ARM, owns the schema for these keys. Pending review at ARM modeling office hours pre-GA."
  @doc("Node labels that replicas must be scheduled on.")
  nodeSelector?: Record<string>;

  @doc("Inference endpoint configuration.")
  endpoint?: EndpointConfig;

  @doc("Observed status of the deployment.")
  @visibility(Lifecycle.Read)
  status?: ModelDeploymentStatus;
}

@doc("A model deployment in a ModelsService. Its location and Custom Location must match the parent ModelsService.")
@TypeSpec.Rest.parentResource(ModelsService)
model ModelDeployment is TrackedResource<ModelDeploymentProperties> {
  ...ResourceNameParameter<
    ModelDeployment,
    NamePattern = "^[a-z]([a-z0-9]*(-[a-z0-9]+)*)?$"
  >;
  ...RequiredExtendedLocationProperty;
}

@@minLength(ModelDeployment.name, 1);
@@maxLength(ModelDeployment.name, 63);

@doc("Update to a model deployment.")
model ModelDeploymentUpdate {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Standard ARM resource tags are modeled as Record<string>."
  @doc("Resource tags.")
  tags?: Record<string>;

  @doc("Properties to update.")
  properties?: ModelDeploymentUpdateProperties;
}

@doc("Updatable properties of a model deployment.")
model ModelDeploymentUpdateProperties {
  @doc("The model to serve. Cannot be changed to or from a `Maas` model.")
  `model`?: Model;

  @doc("Human-readable deployment name.")
  @maxLength(256)
  displayName?: string;

  @doc("Number of replicas.")
  @minValue(1)
  @maxValue(100)
  replicas?: int32;

  @doc("vLLM settings.")
  vllmConfig?: VllmConfig;

  @doc("Resource requests and limits for each replica.")
  resources?: ResourceRequirements;

  @doc("Tolerations that allow replicas to run on tainted nodes.")
  @identifiers(#[])
  tolerations?: Toleration[];

  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Kubernetes node selector labels are user-defined and free-form. Pending review at ARM modeling office hours pre-GA."
  @doc("Node labels that replicas must be scheduled on.")
  nodeSelector?: Record<string>;

  @doc("Inference endpoint configuration.")
  endpoint?: EndpointConfig;
}

@armResourceOperations
interface ModelDeployments {
  get is ArmResourceRead<ModelDeployment>;
  createOrUpdate is ArmResourceCreateOrUpdateAsync<ModelDeployment>;
  delete is ArmResourceDeleteWithoutOkAsync<
    ModelDeployment,
    LroHeaders = ArmCombinedLroHeaders<ArmOperationStatus, ModelDeployment> &
      Azure.Core.Foundations.RetryAfterHeader
  >;
  update is ArmCustomPatchAsync<
    ModelDeployment,
    ModelDeploymentUpdate,
    LroHeaders = ArmCombinedLroHeaders<ArmOperationStatus, ModelDeployment> &
      Azure.Core.Foundations.RetryAfterHeader
  >;
  listByModelsService is ArmResourceListByParent<ModelDeployment>;
}
