import "@typespec/rest";
import "@azure-tools/typespec-azure-resource-manager";
import "./aimanager.tsp";
import "./helpers.tsp";
import "./aimodel.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

namespace Microsoft.ContainerService;

#suppress "@azure-tools/typespec-azure-core/casing-style" "AIModel is a valid name"
@doc("""
  A custom AI model registered by the user and scoped to a specific
  AIManager.
  """)
@resource("customAIModels")
@parentResource(AIManager)
model CustomAIModel is ProxyResource<CustomAIModelProperties> {
  ...ResourceNameParameter<
    Resource = CustomAIModel,
    KeyName = "customAIModelName",
    SegmentName = "customAIModels",
    NamePattern = "^[a-z0-9]([-a-z0-9]*[a-z0-9])?$"
  >;
  ...EntityTagProperty;
}

#suppress "@azure-tools/typespec-azure-core/casing-style" "AIModel is a valid name"
@doc("Custom AI model properties.")
model CustomAIModelProperties {
  @visibility(Lifecycle.Read)
  @doc("The status of the last operation.")
  provisioningState?: CustomAIModelProvisioningState;

  @visibility(Lifecycle.Create, Lifecycle.Read)
  @doc("""
    The model identifier, interpreted per the referenced ModelSource type.
    For `HuggingFace` sources this is the upstream `<org>/<repo>` id, e.g.
    `meta-llama/Llama-2-7b-chat`. For `MicrosoftFoundry` sources this is
    `modelName/version`, e.g. `private-llama/1`. Immutable after creation.
    """)
  modelId: string;

  @visibility(Lifecycle.Create, Lifecycle.Read)
  @doc("The base model this custom model was trained from (id + config.json). Immutable after creation.")
  baseModel: BaseModelReference;

  @visibility(Lifecycle.Create, Lifecycle.Read)
  @doc("Azure resource id of the ModelSource to use when pulling artifacts. Used to determine model location and access. Immutable after creation.")
  modelSourceResourceId: ModelSourceResourceId;

  @visibility(Lifecycle.Create, Lifecycle.Read)
  @maxItems(10)
  @identifiers(#["name"])
  @doc("""
    LoRA adapters served together with this model. Every deployment of this
    model loads all of the listed adapters. Adapter names must be unique
    within the model; this is validated by the service, and a request with
    duplicate names is rejected with HTTP 400 (Bad Request). Immutable after
    creation: to change the adapters, create a new `CustomAIModel`.
    """)
  loraAdapters?: LoraAdapter[];

  @doc("Optional. Free-form description of the model. Mutable.")
  @maxLength(250)
  description?: string;

  @visibility(Lifecycle.Read)
  @doc("Read-only. Platform-resolved specification of the model.")
  spec?: CustomAIModelSpec;
}

#suppress "@azure-tools/typespec-azure-core/casing-style" "AIModel is a valid name"
@doc("Platform-resolved specification of a custom model. Extends `ModelSpec` with custom model-specific metadata. All fields are read-only. Reserved so custom-model-specific fields can be added without changing the SDK surface.")
model CustomAIModelSpec is ModelSpec;

@doc("The base model a custom model was trained from. A HuggingFace repository supplied by the user because the platform may lack access to private source repositories.")
model BaseModelReference {
  @visibility(Lifecycle.Create, Lifecycle.Read)
  @doc("The HuggingFace `<org>/<repo>` id of the base model, e.g. `meta-llama/Llama-2-7b-chat`. Immutable after creation.")
  id: string;

  @visibility(Lifecycle.Create, Lifecycle.Read)
  @doc("The total size of the model weights in bytes. eg `28000000000`. Required if the base model is not publicly accessible on HuggingFace.")
  totalWeightSizeBytes?: int64;

  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "config.json is opaque upstream JSON"
  @visibility(Lifecycle.Create, Lifecycle.Read)
  @doc("The verbatim `config.json` of the base model, supplied by the user. Required if the base model is not publicly accessible on HuggingFace.  For more information on CustomAIModel configuration see https://aka.ms/aks/aim-customaimodel.")
  config?: Record<unknown>;
}

@doc("""
  A LoRA adapter served together with a custom AI model. Exactly one of
  `image` or `persistentVolumeClaim` must be set. This constraint is
  validated by the service, and a request that sets both or neither is
  rejected with HTTP 400 (Bad Request).
  """)
model LoraAdapter {
  @visibility(Lifecycle.Create, Lifecycle.Read)
  @maxLength(31)
  @pattern("^[a-z0-9]([-a-z0-9]*[a-z0-9])?$")
  @doc("The adapter name. Must be unique within the model.")
  name: string;

  @visibility(Lifecycle.Create, Lifecycle.Read)
  @doc("An OCI image that contains the adapter files in its `/data` directory.")
  image?: LoraAdapterImageSource;

  @visibility(Lifecycle.Create, Lifecycle.Read)
  @doc("An existing PersistentVolumeClaim that contains the adapter files.")
  persistentVolumeClaim?: LoraAdapterPersistentVolumeClaimSource;
}

@doc("An OCI image source for a LoRA adapter.")
model LoraAdapterImageSource {
  @visibility(Lifecycle.Create, Lifecycle.Read)
  @doc("The image reference, e.g. `contoso.azurecr.io/adapters/legal:v1`.")
  reference: string;

  @visibility(Lifecycle.Create, Lifecycle.Read)
  @doc("Azure resource ID of a `ContainerRegistry` ModelSource whose credential is used to pull the image. Omit for images in public registries.")
  modelSourceResourceId?: ModelSourceResourceId;
}

@doc("""
  A PersistentVolumeClaim source for a LoRA adapter. The claim is resolved
  by name in the AI Manager namespace of each deployment that uses the
  model, so every namespace that deploys the model must contain a claim
  with this name. The claim is mounted read-only.
  """)
model LoraAdapterPersistentVolumeClaimSource {
  @visibility(Lifecycle.Create, Lifecycle.Read)
  @maxLength(253)
  @pattern("^[a-z0-9]([-.a-z0-9]*[a-z0-9])?$")
  @doc("The name of the PersistentVolumeClaim.")
  claimName: string;
}

#suppress "@azure-tools/typespec-azure-core/casing-style" "AIModel is a valid name"
@doc("Provisioning state of a CustomAIModel resource.")
union CustomAIModelProvisioningState {
  string,
  ResourceProvisioningState,

  @doc("Resource is being created.")
  Creating: "Creating",

  @doc("Resource is updating.")
  Updating: "Updating",

  @doc("Resource is deleting.")
  Deleting: "Deleting",
}

#suppress "@azure-tools/typespec-azure-core/casing-style" "AIModel is a valid name"
@armResourceOperations
interface CustomAIModels {
  get is ArmResourceRead<CustomAIModel>;

  @doc("Create or update a `CustomAIModel`. This is a full-replace operation: any optional property omitted from the request body is reset to its default value, or cleared if it has no default. To safely modify a subset of fields (e.g. `description`), perform a GET, modify the returned resource, and PUT it back using the returned ETag via the `If-Match` header. A PUT that changes the immutable `modelId`, `modelSourceResourceId`, or `loraAdapters` is rejected; omitting `loraAdapters` from a PUT on a model that has adapters counts as a change.")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    CustomAIModel,
    BaseParameters = Azure.ResourceManager.Foundations.BaseParameters<CustomAIModel> &
      IfMatchParameters<CustomAIModel> &
      IfNoneMatchParameters<CustomAIModel>
  >;

  delete is ArmResourceDeleteWithoutOkAsync<
    CustomAIModel,
    Azure.ResourceManager.Foundations.BaseParameters<CustomAIModel> &
      IfMatchParameters<CustomAIModel>
  >;

  list is ArmResourceListByParent<CustomAIModel>;

  @doc("Returns a ranked list of GPU SKU pricing plans for deploying this custom model in the target region, each annotated with feasibility and per-replica hourly cost. Feasibility is determined by region availability, GPU quota, and model architecture fit (verified at registration time). `servingPerformanceEstimation` is omitted for custom models. No Azure or Kubernetes resources are provisioned.")
  @post
  @action("calculateCost")
  calculateCost is ArmResourceActionSync<
    CustomAIModel,
    void,
    ArmResponse<CalculateCostResponse>
  >;
}

@@maxLength(CustomAIModel.name, 63);
@@minLength(CustomAIModel.name, 1);
@@doc(CustomAIModel.name, "The name of the custom AI model resource.");
