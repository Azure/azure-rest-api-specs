import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "../../Common/Enums/Enums.tsp";
import "../../Common/ArmModels/ValidationErrorFile.tsp";

using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

namespace Microsoft.Migrate;

@doc("Response payload for the exportWorkloadConfiguration action.")
@added(ApiVersions.v2026_09_01_preview)
model ExportWorkloadConfigurationResponse {
  @doc("The Azure Resource Manager resource ID of the committed workload configuration export artifact.")
  @visibility(Lifecycle.Read)
  artifactId?: armResourceIdentifier;
}

@doc("Response payload for the validateWorkloadConfiguration action.")
@added(ApiVersions.v2026_09_01_preview)
model ValidateWorkloadConfigurationResponse {
  @doc("The terminal validation status.")
  @visibility(Lifecycle.Read)
  status: ValidationStatus;

  @doc("Download access to the error CSV describing the validation findings. Present only when findings were produced.")
  @visibility(Lifecycle.Read)
  validationErrorFile?: ValidationErrorFile;
}
