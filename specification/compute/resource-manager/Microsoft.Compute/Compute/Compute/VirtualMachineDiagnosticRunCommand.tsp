import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@azure-tools/typespec-client-generator-core";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./VirtualMachine.tsp";
import "./VirtualMachineRunCommand.tsp";

using TypeSpec.Rest;
using Azure.ClientGenerator.Core;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Compute;
/**
 * Describes a Virtual Machine diagnostic run command.
 */
@added(Versions.v2026_04_01)
@parentResource(VirtualMachine)
model VirtualMachineDiagnosticRunCommand
  is Azure.ResourceManager.TrackedResource<VirtualMachineRunCommandProperties> {
  ...ResourceNameParameter<
    Resource = VirtualMachineRunCommand,
    KeyName = "runCommandName",
    SegmentName = "diagnosticRunCommands",
    NamePattern = ""
  >;
}

@armResourceOperations
interface VirtualMachineDiagnosticRunCommandOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      VirtualMachinePath,
      KeysOf<{
        ...ResourceNameParameter<
          VirtualMachineDiagnosticRunCommand,
          SegmentName = "diagnosticRunCommands",
          KeyName = "runCommandName",
          NamePattern = ""
        >,
      }>
    > {}

@armResourceOperations
interface VirtualMachineDiagnosticRunCommands {
  /**
   * The operation to get the diagnostic run command.
   */
  @added(Versions.v2026_04_01)
  getByVirtualMachine is VirtualMachineDiagnosticRunCommandOps.Read<
    VirtualMachineDiagnosticRunCommand,
    Parameters = {
      /**
       * The expand expression to apply on the operation.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing VirtualMachineDiagnosticRunCommands.getByVirtualMachine.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    }
  >;

  /**
   * The operation to create or update the diagnostic run command.
   */
  @added(Versions.v2026_04_01)
  createOrUpdate is VirtualMachineDiagnosticRunCommandOps.CreateOrUpdateAsync<
    VirtualMachineDiagnosticRunCommand,
    LroHeaders = ArmLroLocationHeader & Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * The operation to update the diagnostic run command.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  @added(Versions.v2026_04_01)
  @patch(#{ implicitOptionality: false })
  update is VirtualMachineDiagnosticRunCommandOps.CustomPatchAsync<
    VirtualMachineDiagnosticRunCommand,
    VirtualMachineRunCommandUpdate,
    Response = ArmResponse<VirtualMachineDiagnosticRunCommand> &
      ArmLroLocationHeader &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * The operation to delete the diagnostic run command.
   */
  #suppress "deprecated" "For backward compatibility"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "Preserve ARM response-code contract for run command delete operations"
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "For backward compatibility"
  @added(Versions.v2026_04_01)
  delete is VirtualMachineDiagnosticRunCommandOps.DeleteWithoutOkAsync<
    VirtualMachineDiagnosticRunCommand,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse
  >;

  /**
   * The operation to get all diagnostic run commands of a Virtual Machine.
   */
  @list
  @added(Versions.v2026_04_01)
  diagnosticListByVirtualMachine is VirtualMachineDiagnosticRunCommandOps.List<
    VirtualMachineDiagnosticRunCommand,
    Parameters = {
      /**
       * The expand expression to apply on the operation.
       */
      @query("$expand")
      $expand?: string;
    },
    Response = VirtualMachineDiagnosticRunCommandsListResult
  >;
}

@armResourceOperations
interface VirtualMachineScaleSetVMDiagnosticRunCommandOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      VirtualMachineScaleSetVMPath,
      KeysOf<{
        ...ResourceNameParameter<
          VirtualMachineDiagnosticRunCommand,
          SegmentName = "diagnosticRunCommands",
          KeyName = "runCommandName",
          NamePattern = ""
        >,
      }>
    > {}

@armResourceOperations
interface VirtualMachineScaleSetVMDiagnosticRunCommands {
  /**
   * The operation to get the VMSS VM diagnostic run command.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-resource-name-conflict" "Back compat: Preserve the existing logical resource name to avoid changing generated SDK resource and collection names."
  @added(Versions.v2026_04_01)
  @operationId("VirtualMachineScaleSetVMDiagnosticRunCommands_Get")
  get is VirtualMachineScaleSetVMDiagnosticRunCommandOps.Read<
    VirtualMachineDiagnosticRunCommand,
    Parameters = {
      /**
       * The expand expression to apply on the operation.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing VirtualMachineScaleSetVMDiagnosticRunCommands.get.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    }
  >;

  /**
   * The operation to create or update the VMSS VM diagnostic run command.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  @added(Versions.v2026_04_01)
  @operationId("VirtualMachineScaleSetVMDiagnosticRunCommands_CreateOrUpdate")
  createOrUpdate is VirtualMachineScaleSetVMDiagnosticRunCommandOps.CreateOrUpdateAsync<
    VirtualMachineDiagnosticRunCommand,
    LroHeaders = ArmLroLocationHeader & Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * The operation to update the VMSS VM diagnostic run command.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-response-codes" "Back compat: Published ARM operation uses legacy response status codes."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  #suppress "@typespec/http/patch-implicit-optional" "non-standard operations"
  @added(Versions.v2026_04_01)
  @operationId("VirtualMachineScaleSetVMDiagnosticRunCommands_Update")
  update is VirtualMachineScaleSetVMDiagnosticRunCommandOps.CustomPatchAsync<
    VirtualMachineDiagnosticRunCommand,
    VirtualMachineRunCommandUpdate,
    Response = ArmResponse<VirtualMachineDiagnosticRunCommand> &
      ArmLroLocationHeader &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * The operation to delete the VMSS VM diagnostic run command.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "Preserve ARM response-code contract for run command delete operations"
  @added(Versions.v2026_04_01)
  @operationId("VirtualMachineScaleSetVMDiagnosticRunCommands_Delete")
  delete is VirtualMachineScaleSetVMDiagnosticRunCommandOps.DeleteWithoutOkAsync<
    VirtualMachineDiagnosticRunCommand,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse
  >;

  /**
   * The operation to get all diagnostic run commands of an instance in Virtual Machine Scaleset.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  @added(Versions.v2026_04_01)
  @operationId("VirtualMachineScaleSetVMDiagnosticRunCommands_List")
  @list
  diagnosticList is VirtualMachineScaleSetVMDiagnosticRunCommandOps.List<
    VirtualMachineDiagnosticRunCommand,
    Parameters = {
      /**
       * The expand expression to apply on the operation.
       */
      @query("$expand")
      $expand?: string;
    },
    Response = VirtualMachineDiagnosticRunCommandsListResult
  >;
}

@@clientName(
  VirtualMachineDiagnosticRunCommands.createOrUpdate::parameters.resource,
  "runCommand"
);

@@clientName(
  VirtualMachineDiagnosticRunCommands.update::parameters.properties,
  "runCommand"
);

@@clientName(
  VirtualMachineScaleSetVMDiagnosticRunCommands.createOrUpdate::parameters.resource,
  "runCommand"
);

@@clientName(
  VirtualMachineScaleSetVMDiagnosticRunCommands.update::parameters.properties,
  "runCommand"
);

@@doc(
  VirtualMachineDiagnosticRunCommand.name,
  "The name of the virtual machine diagnostic run command."
);
@@doc(
  VirtualMachineDiagnosticRunCommand.properties,
  "Describes the properties of a Virtual Machine diagnostic run command."
);
@@doc(
  VirtualMachineDiagnosticRunCommands.createOrUpdate::parameters.resource,
  "Parameters supplied to the Create Virtual Machine Diagnostic RunCommand operation."
);
@@doc(
  VirtualMachineDiagnosticRunCommands.update::parameters.properties,
  "Parameters supplied to the Update Virtual Machine Diagnostic RunCommand operation."
);
@@doc(
  VirtualMachineScaleSetVMDiagnosticRunCommands.createOrUpdate::parameters.resource,
  "Parameters supplied to the Create Virtual Machine Diagnostic RunCommand operation."
);
