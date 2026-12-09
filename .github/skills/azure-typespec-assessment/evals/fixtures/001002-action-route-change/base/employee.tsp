import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using Azure.ResourceManager;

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

@armResourceOperations
interface Employees {
  get is ArmResourceRead<Employee>;
  create is ArmResourceCreateOrReplaceSync<Employee>;
  update is ArmCustomPatchSync<Employee, PatchModel = Employee>;
  delete is ArmResourceDeleteSync<Employee>;
  listByResourceGroup is ArmResourceListByParent<Employee>;

  /** Validates a proposed configuration for the employee. */
  validateConfiguration is ArmResourceActionSync<
    Employee,
    ValidateConfigurationRequest,
    ArmResponse<ValidateConfigurationResult>
  >;
}
