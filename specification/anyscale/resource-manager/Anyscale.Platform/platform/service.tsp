import "@typespec/rest";
import "@typespec/http";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "./versions.tsp";
import "./project.tsp";
import "./computeConfig.tsp";

using Rest;
using Http;
using Azure.ResourceManager;
using TypeSpec.Versioning;

namespace Anyscale.Platform;

/** An Anyscale service that serves Ray Serve applications. */
@parentResource(Project)
@resource("services")
model Service is ProxyResource<ServiceProperties> {
  /** The name of the Anyscale service. */
  @pattern("^[a-zA-Z0-9_-]+$")
  @maxLength(256)
  @key("serviceName")
  @path
  @segment("services")
  name: string;
}

/** The properties of the Anyscale service. */
model ServiceProperties {
  /** Deployment config of the Anyscale service. */
  deploymentConfig?: ServiceDeploymentConfig;

  /** The current running state of the service. */
  @visibility(Lifecycle.Read)
  currentState?: ServiceCurrentState;

  /** The hostname of the service endpoint. */
  @visibility(Lifecycle.Read)
  hostname?: string;

  /** The base URL of the service endpoint. */
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Name kept for backward compatibility"
  @visibility(Lifecycle.Read)
  baseUrl?: url;

  /** Whether the service has auto-rollout enabled. */
  @visibility(Lifecycle.Read)
  autoRolloutEnabled?: boolean;

  /** The primary (stable) version of the service. If the service is terminated, this refers to the most recently active version. */
  @visibility(Lifecycle.Read)
  primaryVersion?: ServiceVersionDetail;

  /** The canary version of the service. Present only during a rolling out state. */
  @visibility(Lifecycle.Read)
  canaryVersion?: ServiceVersionDetail;

  /** The URL link to the service in the Anyscale console. */
  @visibility(Lifecycle.Read)
  url?: url;

  /** The provisioning state of the Anyscale service. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/** Configurable deployment properties for a service. These fields are user-writable on create and update. */
model ServiceDeploymentConfig {
  /** Optional description of the service. */
  description?: string;

  /** The compute config to use for the service. */
  computeConfig?: ComputeConfigSpecOrReference;

  /** The container image reference to use for the service, such as registry/repository:tag or registry/repository\@sha256:digest. */
  imageUri?: string;

  /** List of Ray Serve applications to run. At least one application must be specified. Each application must include an 'import_path'. Application fields use the Ray Serve config format as-is (snake_case). See https://docs.ray.io/en/latest/serve/production-guide/config.html for the Ray Serve config format. */
  @identifiers(#[])
  applications?: RayServeApplication[];

  /** The deployment rollout strategy. Defaults to Rollout. */
  rolloutStrategy?: RolloutStrategy;

  /** The version identifier for this deployment. Auto-generated if not provided. */
  version?: string;

  /** The percentage of traffic to route to the canary version during rollout (0-100). If not set, the service will automatically roll out. */
  @minValue(0)
  @maxValue(100)
  canaryPercent?: int32;

  /** The maximum percentage of excess capacity allowed during rollout (0-100). */
  @minValue(0)
  @maxValue(100)
  maxSurgePercent?: int32;

  /** Whether to automatically complete the rollout when the canary version reaches 100% traffic. Defaults to true. */
  autoCompleteRollout?: boolean;

  /** The traffic percentage for this version in a multi-version deployment (0-100). All version weights must sum to 100. */
  @minValue(0)
  @maxValue(100)
  trafficPercent?: int32;

  /** HTTP protocol configuration. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "HTTP options pass through Ray configuration (Dict[str, Any]); keep values open without inventing ARM inner-key translations: https://docs.anyscale.com/reference/sdk/service"
  httpConfig?: Record<unknown>;

  /** gRPC protocol configuration. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "gRPC options pass through Ray configuration (Dict[str, Any]); keep values open without inventing ARM inner-key translations: https://docs.anyscale.com/reference/sdk/service"
  grpcConfig?: Record<unknown>;

  /** Auto-termination timeout in seconds. The service will be unconditionally terminated after this period. Setting to 0 disables auto-termination (default). */
  @minValue(0)
  maxUptimeTimeoutSec?: int32;

  /** Environment variables to set on the service cluster. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Service environment variable names are user-defined with string values (Dict[str, str]): https://docs.anyscale.com/reference/sdk/service"
  envVars?: Record<string>;

  /** Tracing configuration for distributed tracing. */
  tracingConfig?: TracingConfig;

  /** External storage configuration for Ray GCS head node fault tolerance. If populated, head node fault tolerance will be enabled. */
  rayGcsExternalStorageConfig?: RayGcsExternalStorageConfig;

  /** List of connection IDs to associate with the service for third-party integrations. */
  connectionIds?: string[];
}

/** The deployment rollout strategy for a service. */
union RolloutStrategy {
  /** Deploy to a new cluster and gradually shift traffic via canary deployment. */
  Rollout: "Rollout",

  /** Update the existing cluster in-place via Ray Serve. Only ray_serve_config changes are allowed. */
  InPlace: "InPlace",

  /** Deploy multiple versions simultaneously with explicit traffic allocation. */
  MultiVersion: "MultiVersion",

  string,
}

/** The current running state of a service. */
union ServiceCurrentState {
  /** The service is initializing. */
  Starting: "Starting",

  /** The service is healthy and running. */
  Running: "Running",

  /** The service has errors but is still running. */
  Unhealthy: "Unhealthy",

  /** Infrastructure or system error. */
  SystemFailure: "SystemFailure",

  /** User configuration error. */
  UserErrorFailure: "UserErrorFailure",

  /** The service configuration is updating. */
  Updating: "Updating",

  /** The service is in the process of rolling out a new version. */
  RollingOut: "RollingOut",

  /** The service is rolling back to a previous version. */
  RollingBack: "RollingBack",

  /** The service is shutting down. */
  Terminating: "Terminating",

  /** The service is fully stopped. */
  Terminated: "Terminated",

  string,
}

/** The state of an individual service version. */
union ServiceVersionState {
  /** The version state is unknown. */
  Unknown: "Unknown",

  /** The version is initializing. */
  Starting: "Starting",

  /** The version is updating. */
  Updating: "Updating",

  /** The version is running. */
  Running: "Running",

  /** The version has issues. */
  Unhealthy: "Unhealthy",

  /** System failure. */
  SystemFailure: "SystemFailure",

  /** The version is shutting down. */
  Terminating: "Terminating",

  /** The version is stopped. */
  Terminated: "Terminated",

  string,
}

// ==================== Supporting Models ====================

/** A Ray Serve application configuration. Additional options, including nullable route_prefix, use the Ray Serve config format supported by the cluster's Ray version. */
model RayServeApplication {
  /** Import path of the application, such as 'serve_app:app'. Ray Serve requires this field when deploying an application. */
  @encodedName("application/json", "import_path")
  importPath?: string;

  /** Application name, unique within the Ray Serve instance. */
  name?: string;

  ...Record<unknown>;
}

/** Inline summary of a service version, returned as part of the service response. */
model ServiceVersionDetail {
  /** The version string identifier. */
  version: string;

  /** The target percentage of traffic sent to this version (0-100). */
  @minValue(0)
  @maxValue(100)
  weight: int32;

  /** The current percentage of traffic sent to this version (0-100). */
  @minValue(0)
  @maxValue(100)
  currentWeight?: int32;

  /** The current state of this version. */
  currentState: ServiceVersionState;

  /** The container image reference used by this version, such as registry/repository:tag or registry/repository\@sha256:digest. */
  imageUri: string;

  /** The ID of the compute configuration used by this version. */
  computeConfig: ComputeConfigSpecOrReference;

  /** List of Ray Serve applications for this version. */
  @identifiers(#[])
  applications?: RayServeApplication[];

  /** External storage configuration for Ray GCS head node fault tolerance. If populated, head node fault tolerance will be enabled. */
  rayGcsExternalStorageConfig?: RayGcsExternalStorageConfig;

  /** Tracing configuration for distributed tracing. */
  tracingConfig?: TracingConfig;

  /** The time this version was created. */
  createdAt?: utcDateTime;
}

/** Tracing configuration for distributed tracing. */
model TracingConfig {
  /** Whether tracing is enabled. If enabled and no exporterImportPath is defined, the default tracing exporter will be used. Defaults to true. */
  enabled?: boolean;

  /** Custom tracing exporter import path. Should be of the form 'module.submodule.export_tracing'. */
  exporterImportPath?: string;

  /** The sampling ratio for tracing (0.0 to 1.0). Reducing the ratio minimizes serving latency and storage overhead. Defaults to 1.0. */
  @minValue(0)
  @maxValue(1)
  samplingRatio?: float64;
}

/** External storage configuration for Ray GCS fault tolerance. */
model RayGcsExternalStorageConfig {
  /** Address of the external storage (e.g., Redis). Must be accessible from instances in the cloud. */
  address?: string;

  /** Path to the TLS certificate file to use for authentication when using secure connections. Defaults to the cloud-wide configuration. */
  certificatePath?: string;
}

// ==================== Operations ====================

@armResourceOperations
interface Services {
  /** Gets a service. */
  get is ArmResourceRead<Service>;
  /** Creates or updates a service. */
  createOrUpdate is ArmResourceCreateOrReplaceAsync<Service>;
  /** Updates a service. */
  update is ArmCustomPatchSync<
    Service,
    Azure.ResourceManager.Foundations.ResourceUpdateModel<
      Service,
      ServiceProperties
    >
  >;
  /** Deletes a service. */
  delete is ArmResourceDeleteWithoutOkAsync<
    Service,
    LroHeaders = ArmCombinedLroHeaders & Azure.Core.Foundations.RetryAfterHeader
  >;
  /** Lists services in a project. */
  listByResourceGroup is ArmResourceListByParent<Service>;
}
