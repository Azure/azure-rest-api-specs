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
  /** Optional diagnostics settings for the employee. */
  diagnostics?: EmployeeDiagnostics;
}

model EmployeeDiagnostics {
  enabled?: boolean;
}

@armResourceOperations
interface Employees {
  get is ArmResourceRead<Employee>;
  create is ArmResourceCreateOrReplaceSync<Employee>;
  update is ArmCustomPatchSync<Employee, PatchModel = Employee>;
  delete is ArmResourceDeleteSync<Employee>;
  listByResourceGroup is ArmResourceListByParent<Employee>;
}
