import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;

namespace ClientCustomizations;

@@clientName(Anyscale.Platform.CpuArchitecture.Arm64, "ARM64", "go");
@@clientName(Anyscale.Platform.Provider.Aws, "AWS", "go");
@@clientName(Anyscale.Platform.Provider.Gcp, "GCP", "go");

@@clientName(Anyscale.Platform, "AnyscaleMgmtClient", "python");

@@clientName(Anyscale.Platform, "AnyscaleManagementClient", "javascript");

// ==================== C# Customizations ====================

// Hide internal LRO polling endpoint from C# public surface to avoid colliding with other RPs on SubscriptionResource.
@@scope(Anyscale.Platform.OperationStatuses.get, "!csharp");

// Resource families and supporting models/enums: scope generic names to Anyscale and expand Config/Spec abbreviations.
@@clientName(Anyscale.Platform.Agreement, "AnyscaleAgreement", "csharp");
@@clientName(
  Anyscale.Platform.AgreementProperties,
  "AnyscaleAgreementProperties",
  "csharp"
);
@@clientName(
  Anyscale.Platform.AgreementStatus,
  "AnyscaleAgreementStatus",
  "csharp"
);

@@clientName(Anyscale.Platform.Cloud, "AnyscaleCloud", "csharp");
@@clientName(
  Anyscale.Platform.CloudProperties,
  "AnyscaleCloudProperties",
  "csharp"
);

@@clientName(
  Anyscale.Platform.CloudResource,
  "AnyscaleComputeResource",
  "csharp"
);
@@clientName(
  Anyscale.Platform.CloudResourceProperties,
  "AnyscaleComputeResourceProperties",
  "csharp"
);
@@clientName(Anyscale.Platform.Provider, "AnyscaleCloudProvider", "csharp");
@@clientName(Anyscale.Platform.ComputeStack, "AnyscaleComputeStack", "csharp");
@@clientName(
  Anyscale.Platform.ProvisioningState,
  "AnyscaleProvisioningState",
  "csharp"
);

@@clientName(
  Anyscale.Platform.ComputeConfig,
  "AnyscaleComputeConfiguration",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ComputeConfigProperties,
  "AnyscaleComputeConfigurationProperties",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ComputeConfigSpec,
  "AnyscaleComputeConfigurationSpecification",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ComputeConfigSpecOption,
  "AnyscaleComputeConfigurationProfile",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ComputeConfigSpecOrReference,
  "AnyscaleComputeConfigurationSpecificationOrReference",
  "csharp"
);
@@clientName(
  Anyscale.Platform.LogicalResources,
  "AnyscaleLogicalResources",
  "csharp"
);
@@clientName(
  Anyscale.Platform.PhysicalResources,
  "AnyscalePhysicalResources",
  "csharp"
);
@@clientName(
  Anyscale.Platform.CpuArchitecture,
  "AnyscaleCpuArchitecture",
  "csharp"
);
@@clientName(Anyscale.Platform.CpuArchitecture.X86_64, "X64", "csharp");
@@clientName(Anyscale.Platform.NodeType, "AnyscaleNodeType", "csharp");
@@clientName(Anyscale.Platform.WorkerNode, "AnyscaleWorkerNode", "csharp");
@@clientName(Anyscale.Platform.MarketType, "AnyscaleNodeMarketType", "csharp");

@@clientName(
  Anyscale.Platform.ContainerImage,
  "AnyscaleContainerImage",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ContainerImageProperties,
  "AnyscaleContainerImageProperties",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ContainerImageBuildState,
  "AnyscaleContainerImageBuildState",
  "csharp"
);

@@clientName(Anyscale.Platform.Project, "AnyscaleProject", "csharp");
@@clientName(
  Anyscale.Platform.ProjectProperties,
  "AnyscaleProjectProperties",
  "csharp"
);

@@clientName(Anyscale.Platform.Job, "AnyscaleJob", "csharp");
@@clientName(
  Anyscale.Platform.JobProperties,
  "AnyscaleJobProperties",
  "csharp"
);
@@clientName(Anyscale.Platform.JobConfig, "AnyscaleJobConfiguration", "csharp");
@@clientName(Anyscale.Platform.JobState, "AnyscaleJobState", "csharp");

@@clientName(Anyscale.Platform.Service, "AnyscaleService", "csharp");
@@clientName(
  Anyscale.Platform.ServiceProperties,
  "AnyscaleServiceProperties",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ServiceDeploymentConfig,
  "AnyscaleServiceDeploymentConfiguration",
  "csharp"
);
@@clientName(
  Anyscale.Platform.RolloutStrategy,
  "AnyscaleServiceRolloutStrategy",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ServiceCurrentState,
  "AnyscaleServiceCurrentState",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ServiceVersionState,
  "AnyscaleServiceVersionState",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ServiceVersionDetail,
  "AnyscaleServiceVersionDetail",
  "csharp"
);
@@clientName(
  Anyscale.Platform.TracingConfig,
  "AnyscaleTracingConfiguration",
  "csharp"
);
@@clientName(
  Anyscale.Platform.RayGcsExternalStorageConfig,
  "RayGcsExternalStorageConfiguration",
  "csharp"
);

@@clientName(Anyscale.Platform.Workspace, "AnyscaleWorkspace", "csharp");
@@clientName(
  Anyscale.Platform.WorkspaceProperties,
  "AnyscaleWorkspaceProperties",
  "csharp"
);
@@clientName(
  Anyscale.Platform.WorkspaceState,
  "AnyscaleWorkspaceState",
  "csharp"
);

// Replace empty `{}` free-form object properties with usable records in C#.
@@alternateType(
  Anyscale.Platform.ComputeConfigSpecOption.flags,
  Record<unknown>,
  "csharp"
);
@@alternateType(Anyscale.Platform.JobConfig.envVars, Record<string>, "csharp");
@@alternateType(
  Anyscale.Platform.LogicalResources.customResources,
  Record<float64>,
  "csharp"
);
@@alternateType(Anyscale.Platform.NodeType.flags, Record<unknown>, "csharp");
@@alternateType(Anyscale.Platform.NodeType.labels, Record<string>, "csharp");
@@alternateType(
  Anyscale.Platform.NodeType.requiredLabels,
  Record<string>,
  "csharp"
);
@@alternateType(
  Anyscale.Platform.ServiceDeploymentConfig.applications,
  Record<unknown>[],
  "csharp"
);
@@alternateType(
  Anyscale.Platform.ServiceDeploymentConfig.envVars,
  Record<string>,
  "csharp"
);
@@alternateType(
  Anyscale.Platform.ServiceDeploymentConfig.grpcConfig,
  Record<unknown>,
  "csharp"
);
@@alternateType(
  Anyscale.Platform.ServiceDeploymentConfig.httpConfig,
  Record<unknown>,
  "csharp"
);
@@alternateType(
  Anyscale.Platform.ServiceVersionDetail.applications,
  Record<unknown>[],
  "csharp"
);

// Expose maxUptimeTimeoutSec as TimeSpan? encoded in integer seconds on the wire.
@encode(DurationKnownEncoding.seconds, int32)
scalar DurationInSeconds extends duration;

@@alternateType(
  Anyscale.Platform.ServiceDeploymentConfig.maxUptimeTimeoutSec,
  DurationInSeconds,
  "csharp"
);
@@clientName(
  Anyscale.Platform.ServiceDeploymentConfig.maxUptimeTimeoutSec,
  "MaxUptime",
  "csharp"
);

// Boolean property prefixes.
@@clientName(
  Anyscale.Platform.ServiceProperties.autoRolloutEnabled,
  "IsAutoRolloutEnabled",
  "csharp"
);
@@clientName(Anyscale.Platform.TracingConfig.enabled, "IsEnabled", "csharp");
@@clientName(
  Anyscale.Platform.ServiceDeploymentConfig.autoCompleteRollout,
  "IsAutoCompleteRolloutEnabled",
  "csharp"
);

// Rename string image references away from *Uri.
@@clientName(Anyscale.Platform.JobConfig.imageUri, "ImageReference", "csharp");
@@clientName(
  Anyscale.Platform.ServiceDeploymentConfig.imageUri,
  "ImageReference",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ServiceVersionDetail.imageUri,
  "ImageReference",
  "csharp"
);
@@clientName(
  Anyscale.Platform.WorkspaceProperties.imageUri,
  "ImageReference",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ContainerImageProperties.containerImageUri,
  "ContainerImageReference",
  "csharp"
);

// Expand property abbreviations.
@@clientName(
  Anyscale.Platform.JobConfig.workingDir,
  "WorkingDirectory",
  "csharp"
);
@@clientName(Anyscale.Platform.JobConfig.pyModules, "PythonModules", "csharp");
@@clientName(
  Anyscale.Platform.JobConfig.envVars,
  "EnvironmentVariables",
  "csharp"
);
@@clientName(
  Anyscale.Platform.JobConfig.computeConfig,
  "ComputeConfiguration",
  "csharp"
);
@@clientName(Anyscale.Platform.JobProperties.config, "Configuration", "csharp");
@@clientName(
  Anyscale.Platform.ServiceDeploymentConfig.envVars,
  "EnvironmentVariables",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ServiceDeploymentConfig.computeConfig,
  "ComputeConfiguration",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ServiceDeploymentConfig.httpConfig,
  "HttpConfiguration",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ServiceDeploymentConfig.grpcConfig,
  "GrpcConfiguration",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ServiceDeploymentConfig.tracingConfig,
  "TracingConfiguration",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ServiceDeploymentConfig.rayGcsExternalStorageConfig,
  "RayGcsExternalStorageConfiguration",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ServiceProperties.deploymentConfig,
  "DeploymentConfiguration",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ServiceVersionDetail.computeConfig,
  "ComputeConfiguration",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ServiceVersionDetail.tracingConfig,
  "TracingConfiguration",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ServiceVersionDetail.rayGcsExternalStorageConfig,
  "RayGcsExternalStorageConfiguration",
  "csharp"
);
@@clientName(
  Anyscale.Platform.WorkspaceProperties.computeConfig,
  "ComputeConfiguration",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ComputeConfigSpecOption.advancedInstanceConfig,
  "AdvancedInstanceConfiguration",
  "csharp"
);
@@clientName(
  Anyscale.Platform.NodeType.advancedInstanceConfig,
  "AdvancedInstanceConfiguration",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ComputeConfigProperties.spec,
  "Specification",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ComputeConfigSpecOrReference.spec,
  "Specification",
  "csharp"
);

// Align property names with actual ResourceIdentifier / Uri types.
@@clientName(
  Anyscale.Platform.ComputeConfigSpecOrReference.computeConfigName,
  "ComputeConfigurationId",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ComputeConfigSpecOption.cloudResourceNames,
  "ComputeResourceIds",
  "csharp"
);
@@clientName(
  Anyscale.Platform.CloudResourceProperties.cloudStorageBucketName,
  "CloudStorageBucketUri",
  "csharp"
);
@@clientDoc(
  Anyscale.Platform.JobConfig.computeConfig,
  "The compute configuration for the job, either the resource ID of a predefined compute configuration or an inline compute configuration specification.",
  DocumentationMode.replace,
  "csharp"
);
@@clientDoc(
  Anyscale.Platform.CloudResourceProperties.cloudStorageBucketName,
  "A fully qualified storage bucket URI for cloud storage, e.g. s3://bucket-name, gs://bucket-name, or abfss://bucket-name@account.dfs.core.windows.net.",
  DocumentationMode.replace,
  "csharp"
);

// Clarify Anyscale console links.
@@clientName(Anyscale.Platform.ServiceProperties.url, "ConsoleUri", "csharp");
@@clientName(
  Anyscale.Platform.ComputeConfigProperties.url,
  "ConsoleUri",
  "csharp"
);
@@clientName(
  Anyscale.Platform.ContainerImageProperties.url,
  "ConsoleUri",
  "csharp"
);
@@clientName(Anyscale.Platform.JobProperties.url, "ConsoleUri", "csharp");
@@clientName(Anyscale.Platform.ProjectProperties.url, "ConsoleUri", "csharp");

// Align resource key parameter names with the renamed C# resource types.
@@clientName(
  Anyscale.Platform.ComputeConfig.name,
  "computeConfigurationName",
  "csharp"
);
@@clientName(
  Anyscale.Platform.CloudResource.name,
  "computeResourceName",
  "csharp"
);
