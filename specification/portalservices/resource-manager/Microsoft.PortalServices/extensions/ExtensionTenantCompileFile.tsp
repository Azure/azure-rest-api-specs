import "@azure-tools/typespec-client-generator-core";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using Azure.ClientGenerator.Core;

namespace Microsoft.PortalServices;

@armResourceOperations
interface PortalTenant {
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  @doc("Compiles a file using inline content.")
  @route("/providers/Microsoft.PortalServices/compilefile")
  compilefile(
    ...ApiVersionParameter,

    @doc("The parameters required to compile a file.")
    @body
    body: PortalTenantCompileFileProperties,
  ): ArmResponse<PortalTenantCompileFileResult> | ErrorResponse;
}

@@clientName(
  PortalTenant.compilefile::parameters.body,
  "portalTenantCompileFile"
);
#suppress "deprecated" "LEGACY - DO NOT COPY - FIX"
@@encodedName(
  PortalTenant.compilefile::parameters.body,
  "application/json",
  "portalTenantCompileFile"
);
