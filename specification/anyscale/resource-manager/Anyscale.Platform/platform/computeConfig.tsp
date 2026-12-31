import "@typespec/rest";
import "@typespec/http";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./versions.tsp";
import "./cloud.tsp";

using Rest;
using Http;
using Azure.ResourceManager;
using TypeSpec.Versioning;

namespace Anyscale.Platform;

/** A compute configuration for launching Anyscale clusters. */
@parentResource(Cloud)
@resource("computeConfigs")
model ComputeConfig is ProxyResource<ComputeConfigProperties> {
  /** The name of the compute config. */
  @pattern("^[a-zA-Z0-9_-]+$")
  @maxLength(256)
  @key("computeConfigName")
  @path
  @segment("computeConfigs")
  name: string;
}

/** Properties of the compute config. */
model ComputeConfigProperties {
  /** Compute config specification. */
  spec: ComputeConfigSpec;

  /** The URL to the compute config overview page in the Anyscale console. */
  @visibility(Lifecycle.Read)
  url?: url;

  /** The current revision number. This is incremented when the compute config is updated. */
  @visibility(Lifecycle.Read)
  revision?: int32;

  /** The provisioning state of the compute config. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/** An inline compute config spec or a predefined compute config which is used in the workload. */
model ComputeConfigSpecOrReference {
  /** The inlined compute config spec. */
  spec?: ComputeConfigSpec;

  /** The resource ID of an existing predefined compute config. */
  computeConfigName?: Azure.Core.armResourceIdentifier<[
    {
      type: "Anyscale.Platform/clouds/computeConfigs";
    }
  ]>;
}

/** Compute config specifications. */
model ComputeConfigSpec {
  /** A list of the compute config options. */
  @identifiers(#[])
  options?: ComputeConfigSpecOption[];
}

/** One compute config option. */
model ComputeConfigSpecOption {
  /** The resource IDs of the cloud resources to use for this compute config under the Anyscale cloud to launch the cluster. If not specified, all cloud resources will be used. */
  cloudResourceNames?: Azure.Core.armResourceIdentifier<[
    {
      type: "Anyscale.Platform/clouds/cloudResources";
    }
  ]>[];

  /** The node type to use for the head node. */
  headNode: NodeType;

  /** The node types to use for the worker nodes. */
  @identifiers(#["name"])
  workerNodes?: WorkerNode[];

  /** The availability zones that sessions are allowed to be launched in, e.g. "eastus-1". If not specified or "any" is provided as the option, any AZ may be used. If "any" is provided, it must be the only item in the list. */
  zones?: string[];

  /** Advanced configurations for this deployment compute config to pass to the cloud provider when launching this instance. */
  advancedInstanceConfig?: string;

  /** A set of advanced cluster-level flags that can be used to configure a particular workload. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Cluster flags have dynamic keys and mixed values (Dict[str, Any]); preserve the Anyscale contract: https://docs.anyscale.com/reference/sdk/compute-config"
  flags?: Record<unknown>;
}

/**
 * Logical resources for a node type used during Ray scheduling.
 */
model LogicalResources {
  /** Number of CPUs in this node type. */
  cpu?: int64;

  /** Number of GPUs in this node type. */
  gpu?: int64;

  /** Amount of memory to allocate to the Python worker. */
  memory?: int64;

  /** The amount of memory in bytes allocated for the Ray object store on this node. */
  objectStoreMemory?: int64;

  /** Custom resource names and their quantities for this node to be used by Ray autoscaler. Quantities can be fractional. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Custom resource names are user-defined with fractional numeric quantities (Dict[str, float]): https://docs.anyscale.com/reference/sdk/compute-config"
  customResources?: Record<float64>;
}

/** CPU architecture type. */
union CpuArchitecture {
  /** x86 64-bit architecture. */
  X86_64: "x86_64",

  /** ARM 64-bit architecture. */
  Arm64: "arm64",

  string,
}

/**
 * Physical resources for the underlying node type.
 */
model PhysicalResources {
  /** Number of CPUs to allocate. */
  cpu?: int64;

  /** Number of GPUs to allocate. */
  gpu?: int64;

  /** Amount of memory in bytes to allocate. */
  memory?: int64;

  /** Number of TPUs to allocate. */
  tpu?: int64;

  /** Type of accelerator (e.g., 'T4', 'L4', 'H100'). */
  accelerator?: string;

  /** CPU architecture type. */
  cpuArchitecture?: CpuArchitecture;
}

/** Configuration of a node group. */
model NodeType {
  /** Unique name of this node group. */
  name: string;

  /** The cloud provider instance type to use for this node. Optional when using requiredResources. */
  instanceType?: string;

  /** Declaration of logical node resources for Ray. */
  resources?: LogicalResources;

  /** Required resources for compute node type which specifies the actual CPU, memory, and GPU resources that should be allocated for this node type. */
  requiredResources?: PhysicalResources;

  /** Labels to associate the node with for Ray scheduling purposes. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Node label names are dynamic with string values (Dict[str, str]): https://docs.anyscale.com/reference/sdk/compute-config"
  labels?: Record<string>;

  /** Required labels that must be present on the node for node (pod) scheduling purposes. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Required node label names are dynamic with string values (Dict[str, str]): https://docs.anyscale.com/reference/sdk/compute-config"
  requiredLabels?: Record<string>;

  /** Advanced configurations for this compute node type to pass to the cloud provider when launching this instance. */
  advancedInstanceConfig?: string;

  /** A set of advanced node-level flags that can be used to configure a particular workload. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Node flags have dynamic keys and mixed values (Dict[str, Any]); preserve the Anyscale contract: https://docs.anyscale.com/reference/sdk/compute-config"
  flags?: Record<unknown>;
}

/** Market type of instances to use (on-demand vs spot). */
union MarketType {
  /** Use on-demand instances only. */
  OnDemand: "ON_DEMAND",

  /** Use spot instances only. */
  Spot: "SPOT",

  /** Prefer to use spot instances but fall back to on-demand if necessary. */
  PreferSpot: "PREFER_SPOT",

  string,
}

/** Configuration for a worker node group. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "WorkerNode intentionally inherits NodeType to share the common node configuration contract while adding worker-specific scaling and market settings."
model WorkerNode extends NodeType {
  /** Minimum number of nodes of this type that will be kept running in the cluster. */
  minNodes?: int32;

  /** Maximum number of nodes of this type that can be running in the cluster. */
  maxNodes?: int32;

  /** Market type of the instances. */
  marketType?: MarketType;
}

@armResourceOperations
interface ComputeConfigs {
  /** Gets a compute config. */
  get is ArmResourceRead<ComputeConfig>;
  /** Creates or updates a compute config. */
  createOrUpdate is ArmResourceCreateOrReplaceAsync<ComputeConfig>;
  /** Updates a compute config. */
  update is ArmCustomPatchSync<
    ComputeConfig,
    Azure.ResourceManager.Foundations.ResourceUpdateModel<
      ComputeConfig,
      ComputeConfigProperties
    >
  >;
  /** Deletes a compute config. */
  delete is ArmResourceDeleteWithoutOkAsync<
    ComputeConfig,
    LroHeaders = ArmCombinedLroHeaders & Azure.Core.Foundations.RetryAfterHeader
  >;
  /** Lists compute configs in a cloud. */
  listByResourceGroup is ArmResourceListByParent<ComputeConfig>;
}
