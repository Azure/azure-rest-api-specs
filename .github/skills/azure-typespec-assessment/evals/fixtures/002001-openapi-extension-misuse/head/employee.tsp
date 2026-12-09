import "@typespec/openapi";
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
  @OpenAPI.extension("x-ms-client-name", "employeeAge")
  age?: int32;
}

@armResourceOperations
interface Employees {
  get is ArmResourceRead<Employee>;
  create is ArmResourceCreateOrReplaceSync<Employee>;
  update is ArmCustomPatchSync<Employee, PatchModel = Employee>;
  delete is ArmResourceDeleteSync<Employee>;
  listByResourceGroup is ArmResourceListByParent<Employee>;
}
