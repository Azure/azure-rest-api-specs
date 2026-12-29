import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using Azure.ResourceManager;
using TypeSpec.Http;

namespace Microsoft.Widget;

/** Employee resource. */
model Employee is ProxyResource<EmployeeProperties> {
  ...ResourceNameParameter<Employee>;
}

/** Properties of an employee. */
model EmployeeProperties {
  /** Age of the employee. */
  age?: int32;
}

/** Configuration to validate. */
model ValidateConfigurationRequest {
  /** Configuration value to check. */
  configuration: string;
}

/** Result of configuration validation. */
model ValidateConfigurationResult {
  /** Whether the configuration is valid. */
  valid: boolean;
}

@armResourceOperations(#{ allowStaticRoutes: true })
interface Employees {
  get is ArmResourceRead<Employee>;
  create is ArmResourceCreateOrReplaceSync<Employee>;
  update is ArmCustomPatchSync<Employee, PatchModel = Employee>;
  delete is ArmResourceDeleteSync<Employee>;
  listByResourceGroup is ArmResourceListByParent<Employee>;

  /** Validates a proposed configuration for the employee. */
  @post
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Widget/employees/{employeeName}/checkConfiguration")
  validateConfiguration(
    ...ResourceInstanceParameters<Employee, Provider = {}>,
    @doc("The content of the action request")
    @bodyRoot body: ValidateConfigurationRequest
  ): ArmResponse<ValidateConfigurationResult> | Azure.ResourceManager.CommonTypes.ErrorResponse;
}
