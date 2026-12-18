import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * Bastion Host resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
@featureFile(Features.virtualNetwork)
model BastionHost is ResourceInstance<BastionHostPropertiesFormat> {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("bastionHostName")
  @segment("bastionHosts")
  name: string;

  /** A list of availability zones denoting where the resource needs to come from. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  zones?: string[];

  /** A unique read-only string that changes whenever the resource is updated. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;

  /**
   * The sku of this Bastion Host.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  sku?: Sku;

  /**
   * The identity assigned to the Bastion Host resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "The generic resource marker exposes this legacy resource envelope property."
  @added(Versions.v2026_01_01)
  identity?: ManagedServiceIdentity;
}

@featureFile(Features.virtualNetwork)
@armResourceOperations
interface BastionHosts {
  /**
   * Gets the specified Bastion Host.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<BastionHost, Error = CloudError>;

  /**
   * Creates or updates the specified Bastion Host.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    BastionHost,
    Error = CloudError
  >;

  /**
   * Updates Tags or identity for BastionHost resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "Rename of previous updateTags operation which uses a legacy async polling pattern"
  @added(Versions.v2026_01_01)
  @sharedRoute
  @patch(#{ implicitOptionality: false })
  @renamedFrom(Versions.v2026_01_01, "updateTags")
  update is ArmCustomPatchAsync<
    BastionHost,
    PatchModel = BastionHostUpdate,
    LroHeaders = ArmAsyncOperationHeader<FinalResult = BastionHost> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Updates Tags for BastionHost resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @removed(Versions.v2026_01_01)
  @sharedRoute
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchAsync<
    BastionHost,
    PatchModel = TagsObject,
    LroHeaders = ArmAsyncOperationHeader<FinalResult = BastionHost> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Deletes the specified Bastion Host.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteWithoutOkAsync<
    BastionHost,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Lists all Bastion Hosts in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByResourceGroup is ArmResourceListByParent<
    BastionHost,
    Error = CloudError
  >;

  /**
   * Lists all Bastion Hosts in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is ArmListBySubscriptionWithResourceName<
    BastionHost,
    OverrideResourceName = "BastionHost",
    Error = CloudError
  >;

  /**
   * Creates a Bastion Shareable Links for all the VMs specified in the request.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @operationId("PutBastionShareableLink")
  @tag("BastionHosts")
  @tag("BastionShareableLink")
  @list
  @action("createShareableLinks")
  putBastionShareableLink is ArmResourceActionAsync<
    BastionHost,
    BastionShareableLinkListRequest,
    BastionShareableLinkListResult,
    Error = CloudError
  >;

  /**
   * Deletes the Bastion Shareable Links for all the VMs specified in the request.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @operationId("DeleteBastionShareableLink")
  @tag("BastionHosts")
  @tag("BastionShareableLink")
  @action("deleteShareableLinks")
  deleteBastionShareableLink is ArmResourceActionAsync<
    BastionHost,
    BastionShareableLinkListRequest,
    Response = {
      @body body: void;
    },
    Error = CloudError,
    LroHeaders = Azure.Core.Foundations.RetryAfterHeader &
      ArmLroLocationHeader<FinalResult = void>
  >;

  /**
   * Deletes the Bastion Shareable Links for all the tokens specified in the request.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @operationId("DeleteBastionShareableLinkByToken")
  @tag("BastionHosts")
  @tag("BastionShareableLink")
  @action("deleteShareableLinksByToken")
  deleteBastionShareableLinkByToken is ArmResourceActionAsyncBase<
    BastionHost,
    Request = BastionShareableLinkTokenListRequest,
    Response = ArmAcceptedLroResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<BastionHost>,
    Error = CloudError
  >;

  /**
   * Return the Bastion Shareable Links for all the VMs specified in the request.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @operationId("GetBastionShareableLink")
  @tag("BastionHosts")
  @tag("BastionShareableLink")
  @list
  @action("getShareableLinks")
  getBastionShareableLink is ArmResourceActionSync<
    BastionHost,
    BastionShareableLinkListRequest,
    BastionShareableLinkListResult,
    Error = CloudError
  >;

  /**
   * Returns the list of currently active sessions on the Bastion.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @operationId("GetActiveSessions")
  @list
  getActiveSessions is ArmResourceActionAsync<
    BastionHost,
    void,
    BastionActiveSessionListResult,
    Error = CloudError
  >;

  /**
   * Returns the list of currently active sessions on the Bastion.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @operationId("DisconnectActiveSessions")
  @list
  disconnectActiveSessions is ArmResourceActionSync<
    BastionHost,
    SessionIds,
    ArmResponse<BastionSessionDeleteResult>,
    Error = CloudError
  >;
}

@@doc(BastionHost.name, "The name of the Bastion Host.");
@@doc(BastionHost.properties, "Represents the bastion host resource.");
@@doc(
  BastionHosts.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update Bastion Host operation."
);
@@doc(
  BastionHosts.updateTags::parameters.properties,
  "Parameters supplied to update BastionHost tags."
);
@@doc(
  BastionHosts.update::parameters.properties,
  "Parameters supplied to update BastionHost tags or identity."
);
@@doc(
  BastionHosts.putBastionShareableLink::parameters.body,
  "Post request for Create/Delete/Get Bastion Shareable Link endpoints."
);
@@doc(
  BastionHosts.deleteBastionShareableLink::parameters.body,
  "Post request for Create/Delete/Get Bastion Shareable Link endpoints."
);
@@doc(
  BastionHosts.deleteBastionShareableLinkByToken::parameters.body,
  "Post request for Delete Bastion Shareable Link By Token endpoint."
);
@@doc(
  BastionHosts.getBastionShareableLink::parameters.body,
  "Post request for Create/Delete/Get Bastion Shareable Link endpoints."
);
@@doc(
  BastionHosts.disconnectActiveSessions::parameters.body,
  "The list of sessionids to disconnect."
);
