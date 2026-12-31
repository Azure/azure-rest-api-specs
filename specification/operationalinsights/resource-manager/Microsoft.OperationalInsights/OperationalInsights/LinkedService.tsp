import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Workspace.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.OperationalInsights;
/**
 * The top level Linked service resource container.
 */
@parentResource(Workspace)
model LinkedService is Azure.ResourceManager.ProxyResource<
  LinkedServiceProperties,
  false
> {
  ...ResourceNameParameter<
    Resource = LinkedService,
    KeyName = "linkedServiceName",
    SegmentName = "linkedServices",
    NamePattern = ""
  >;

  /**
   * Resource tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  tags?: Record<string>;
}

@armResourceOperations
interface LinkedServices {
  /**
   * Gets a linked service instance.
   */
  get is ArmResourceRead<LinkedService>;

  /**
   * Create or update a linked service.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    LinkedService,
    Response =
      | ArmResourceUpdatedResponse<LinkedService>
      | ArmResourceCreatedResponse<
          LinkedService,
          ArmLroLocationHeader<FinalResult = LinkedService> &
            Azure.Core.Foundations.RetryAfterHeader
        >
      | ArmAcceptedLroResponse
  >;

  /**
   * Deletes a linked service instance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-response-mismatch" "Back compat: Preserve the existing shipped LRO response and final-result contract; aligning them would change generated OpenAPI and SDKs."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "Existing DELETE 200 response body is retained for backward compatibility."
  delete is ArmResourceDeleteWithoutOkAsync<
    LinkedService,
    Response =
      | ArmResponse<LinkedService>
      | ArmDeleteAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = LinkedService> &
          Azure.Core.Foundations.RetryAfterHeader>
      | ArmDeletedNoContentResponse
  >;

  /**
   * Gets the linked services instances in a workspace.
   */
  listByWorkspace is ArmResourceListByParent<
    LinkedService,
    Response = ArmResponse<LinkedServiceListResult>
  >;
}

@@doc(LinkedService.name, "Name of the linked service.");
@@doc(LinkedService.properties, "The properties of the linked service.");
@@doc(
  LinkedServices.createOrUpdate::parameters.resource,
  "The parameters required to create or update a linked service."
);
