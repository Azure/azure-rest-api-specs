import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;
using Microsoft.FoundryLocal;

// Keep this C#-only scalar outside the service namespace so AutoRest does not
// add an unused duration schema to the REST API's generated OpenAPI document.
namespace FoundryLocalCustomization {
  // Kubernetes tolerationSeconds uses whole integer seconds, not an ISO duration.
  // This C# alternate preserves that int32 wire encoding while exposing TimeSpan
  // so callers do not have to infer the unit from a raw integer property.
  @encode(DurationKnownEncoding.seconds, int32)
  scalar TolerationDuration extends duration;
}

@@clientName(Microsoft.FoundryLocal, "FoundryLocalMgmtClient", "python");

// The service's generic ModelsService name otherwise creates ambiguous extension
// methods on shared ARM resources; the product prefix identifies their provider.
@@clientName(ModelsService, "FoundryLocalModelsService", "csharp");
// Match the resource's product prefix so its configuration does not expose a
// generic ModelsServiceProperties type alongside the prefixed deployment models.
@@clientName(
  ModelsServiceProperties,
  "FoundryLocalModelsServiceProperties",
  "csharp"
);
// Safe flattening derives this single-property patch member from the wrapper's
// client name. Name the internal wrapper after its only field so the public member
// is DisplayName, matching create/update models, rather than ModelsServiceUpdateDisplayName.
@@clientName(ModelsServiceUpdateProperties, "DisplayNameProperties", "csharp");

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

// ResourceRequests describes replica CPU/memory requirements in both requests
// and responses, not a transport payload. Requests is a reserved SDK suffix;
// a domain noun avoids the misleading Content name without changing the wire model.
@@clientName(ResourceRequests, "ModelDeploymentRequestedResources", "csharp");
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

// The service's numeric seconds schema otherwise generates int? instead of a
// semantic duration; only C# uses this alternate, leaving the REST API unchanged.
@@alternateType(
  Toleration.tolerationSeconds,
  FoundryLocalCustomization.TolerationDuration,
  "csharp"
);
// Remove the integer unit suffix because the C# TimeSpan already carries its unit.
@@clientName(Toleration.tolerationSeconds, "tolerationDuration", "csharp");
