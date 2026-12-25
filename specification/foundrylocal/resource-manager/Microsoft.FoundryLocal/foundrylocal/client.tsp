import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.FoundryLocal;

@@clientName(Microsoft.FoundryLocal, "FoundryLocalMgmtClient", "python");

@@clientName(ModelDeployment, "FoundryLocalModelDeployment", "csharp");
@@clientName(
  ModelDeploymentProperties,
  "FoundryLocalModelDeploymentProperties",
  "csharp"
);
@@clientName(
  ModelDeploymentStatus,
  "FoundryLocalModelDeploymentStatus",
  "csharp"
);
@@clientName(ProvisioningState, "FoundryLocalProvisioningState", "csharp");

@@clientName(
  ResourceRequests,
  "ModelDeploymentResourceRequestsContent",
  "csharp"
);
@@clientName(ResourceLimits, "ModelDeploymentResourceLimits", "csharp");
@@clientName(
  ResourceRequirements,
  "ModelDeploymentResourceRequirements",
  "csharp"
);

@@clientName(ComputeType, "ModelDeploymentComputeType", "csharp");
@@clientName(WorkloadType, "ModelDeploymentWorkloadType", "csharp");
@@clientName(RuntimeType, "ModelDeploymentRuntimeType", "csharp");
@@clientName(RuntimeType.OnnxGenai, "OnnxGenAI", "csharp");

@@clientName(MaasModel.backendRef, "backendName", "csharp");
@@clientName(AzureMlCustomModelSource, "AzureMLCustomModelSource", "csharp");
@@clientName(AzureMlCustomModelSource.`model`, "modelName", "csharp");
@@clientName(AzureMlCustomModelSource.tag, "modelVersion", "csharp");

@@clientName(VllmConfig, "VllmConfiguration", "csharp");
@@clientName(
  ModelDeploymentProperties.vllmConfig,
  "vllmConfiguration",
  "csharp"
);
@@clientName(
  ModelDeploymentUpdateProperties.vllmConfig,
  "vllmConfiguration",
  "csharp"
);
@@clientName(EndpointConfig, "EndpointConfiguration", "csharp");
@@clientName(EndpointConfigUpdate, "EndpointConfigurationUpdate", "csharp");
@@clientName(
  VllmConfig.modelCacheStorageGi,
  "modelCacheStorageInGiB",
  "csharp"
);
@@clientName(EppConfig.enabled, "isEppEnabled", "csharp");
@@clientName(ModelDeploymentStatus.endpointUrl, "endpointUri", "csharp");

@@clientName(ComputeType.Gpu, "GPU", "go");
@@clientName(RuntimeType.OnnxGenai, "ONNXGenAI", "go");
@@clientName(RuntimeType.Vllm, "VLLM", "go");
@@clientName(AzureMlCustomModelSource, "AzureMLCustomModelSource", "go");
@@clientName(ResourceLimits.gpu, "GPU", "go");
@@clientName(VllmConfig, "VLLMConfig", "go");
@@clientName(ModelDeploymentProperties.vllmConfig, "VLLMConfig", "go");
@@clientName(
  ModelDeploymentUpdateProperties.vllmConfig,
  "VLLMConfig",
  "go"
);
@@clientName(MaasModel, "MAASModel", "go");
@@clientName(MaasSku, "MAASSKU", "go");
@@clientName(MaasFormat, "MAASFormat", "go");
@@clientName(ModelKind.Maas, "MAAS", "go");
@@clientName(RuntimeType.Maas, "MAAS", "go");
@@clientName(MaasModel.maasDeploymentName, "MAASDeploymentName", "go");
@@clientName(MaasModel.sku, "SKU", "go");
