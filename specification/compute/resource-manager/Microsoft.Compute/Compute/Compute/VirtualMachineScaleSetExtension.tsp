import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./VirtualMachineScaleSet.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Common;

namespace Compute;
/**
 * Describes a Virtual Machine Scale Set Extension.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-custom-resource-usage-discourage" "For backward compatibility"
#suppress "@azure-tools/typespec-azure-core/no-private-usage" "For backward compatibility"
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "For backward compatibility"
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "For backward compatibility"
@parentResource(VirtualMachineScaleSet)
@Azure.ResourceManager.Legacy.customAzureResource
@Http.Private.includeInapplicableMetadataInPayload(false)
model VirtualMachineScaleSetExtension extends SubResourceReadOnly {
  /**
   * Resource name
   */
  name?: string;

  /**
   * Resource type
   */
  @visibility(Lifecycle.Read)
  type?: string;

  /**
   * Describes the properties of a Virtual Machine Scale Set Extension.
   */
  properties?: VirtualMachineScaleSetExtensionProperties;

  /**
   * The name of the VM scale set extension.
   */
  @path
  @visibility(Lifecycle.Read)
  @segment("extensions")
  @key("vmssExtensionName")
  vmssExtensionName: string;
}

@armResourceOperations
interface VirtualMachineScaleSetExtensions {
  /**
   * The operation to get the extension.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ComputeResourceRead<
    VirtualMachineScaleSetExtension,
    Parameters = {
      /**
       * The expand expression to apply on the operation.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing VirtualMachineScaleSetExtensions.get.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    }
  >;

  /**
   * The operation to create or update an extension.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createOrUpdate is ComputeResourceCreateOrReplaceAsync<
    VirtualMachineScaleSetExtension,
    LroHeaders = ArmLroLocationHeader<FinalResult = VirtualMachineScaleSetExtension> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * The operation to update an extension.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @patch(#{ implicitOptionality: false })
  update is ComputeCustomPatchAsync<
    VirtualMachineScaleSetExtension,
    VirtualMachineScaleSetExtensionUpdate,
    Response =
      | ArmResponse<VirtualMachineScaleSetExtension>
      | ArmResourceCreatedResponse<
          VirtualMachineScaleSetExtension,
          LroHeaders = ArmLroLocationHeader<FinalResult = VirtualMachineScaleSetExtension> &
            Azure.Core.Foundations.RetryAfterHeader
        >
  >;

  /**
   * The operation to delete the extension.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "deprecated" "For backward compatibility"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "For backward compatibility"
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "For backward compatibility"
  delete is ComputeResourceDeleteAsync<VirtualMachineScaleSetExtension>;

  /**
   * Gets a list of all extensions in a VM scale set.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is ComputeResourceListByParent<
    VirtualMachineScaleSetExtension,
    Response = VirtualMachineScaleSetExtensionListResult
  >;
}

@@doc(
  VirtualMachineScaleSetExtension.properties,
  "Describes the properties of a Virtual Machine Scale Set Extension."
);
@@doc(
  VirtualMachineScaleSetExtensions.createOrUpdate::parameters.resource,
  "Parameters supplied to the Create VM scale set Extension operation."
);
@@doc(
  VirtualMachineScaleSetExtensions.update::parameters.properties,
  "Parameters supplied to the Update VM scale set Extension operation."
);
