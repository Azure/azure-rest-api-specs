import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace ServiceDiagnosticsSettingsApi;
/**
 * Description of a service diagnostic setting
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published ServiceDiagnosticSettingsResource resource does not expose the standard ARM LIST operation."
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-duplicate-base-parameter" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@singleton("service")
@extensionResource
model ServiceDiagnosticSettingsResource
  is Azure.ResourceManager.ExtensionResource<ServiceDiagnosticSettings> {
  ...ResourceNameParameter<
    Resource = ServiceDiagnosticSettingsResource,
    KeyName = "diagnosticSetting",
    SegmentName = "diagnosticSettings",
    NamePattern = ""
  >;

  /**
   * Resource location
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "For backward compatibility"
  @visibility(Lifecycle.Read, Lifecycle.Create)
  location: string;

  /**
   * Resource tags
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  tags?: Record<string>;
}

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations(#{ omitTags: true })
interface ServiceDiagnosticSettingsResources {
  /**
   * Gets the active diagnostic settings for the specified resource. **WARNING**: This method will be deprecated in future releases.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @tag("ServiceDiagnosticSettings")
  get is Extension.Read<
    Extension.ScopeParameter,
    ServiceDiagnosticSettingsResource,
    Error = Microsoft.Common.ErrorResponse
  >;

  /**
   * Create or update new diagnostic settings for the specified resource. **WARNING**: This method will be deprecated in future releases.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: service diagnostic settings use the existing diagnosticSettings/service singleton PUT path."
  @tag("ServiceDiagnosticSettings")
  createOrUpdate is Extension.CreateOrReplaceSync<
    Extension.ScopeParameter,
    ServiceDiagnosticSettingsResource,
    Response = ArmResourceUpdatedResponse<ServiceDiagnosticSettingsResource>,
    Error = Microsoft.Common.ErrorResponse
  >;

  /**
   * Updates an existing ServiceDiagnosticSettingsResource. To update other fields use the CreateOrUpdate method. **WARNING**: This method will be deprecated in future releases.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @patch(#{ implicitOptionality: false })
  update is Extension.CustomPatchSync<
    Extension.ScopeParameter,
    ServiceDiagnosticSettingsResource,
    PatchModel = ServiceDiagnosticSettingsResourcePatch,
    Error = Microsoft.Common.ErrorResponse
  >;
}

@@doc(ServiceDiagnosticSettingsResource.name, "");
@@doc(
  ServiceDiagnosticSettingsResource.properties,
  "The service diagnostics settings of the resource."
);
@@doc(
  ServiceDiagnosticSettingsResources.createOrUpdate::parameters.resource,
  "Parameters supplied to the operation."
);
@@doc(
  ServiceDiagnosticSettingsResources.update::parameters.properties,
  "Parameters supplied to the operation."
);
@@key(Extension.ScopeParameter.scope, "resourceUri");
