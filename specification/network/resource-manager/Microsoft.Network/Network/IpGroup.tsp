import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * The IpGroups resource information.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
@featureFile(Features.virtualNetwork)
model IpGroup is ResourceInstance<IpGroupPropertiesFormat> {
  #suppress "@azure-tools/typespec-client-generator-core/csharp-use-standard-acronyms" "Name kept for backward compatibility"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("ipGroupsName")
  @segment("ipGroups")
  name: string;

  /** A unique read-only string that changes whenever the resource is updated. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;
}

@featureFile(Features.virtualNetwork)
@armResourceOperations
interface IpGroups {
  /**
   * Gets the specified ipGroups.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses Error for its error response."
  get is ArmResourceRead<
    IpGroup,
    Parameters = {
      /**
       * Expands resourceIds (of Firewalls/Network Security Groups etc.) back referenced by the IpGroups resource.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing IpGroups.get.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    },
    Error = Error
  >;

  /**
   * Creates or updates an ipGroups in a specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses Error for its error response."
  createOrUpdate is ArmResourceCreateOrReplaceAsync<IpGroup, Error = Error>;

  /**
   * Updates tags of an IpGroups resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses Error for its error response."
  @patch(#{ implicitOptionality: false })
  updateGroups is ArmCustomPatchSync<
    IpGroup,
    PatchModel = TagsObject,
    Error = Error
  >;

  /**
   * Deletes the specified ipGroups.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses Error for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteWithoutOkAsync<
    IpGroup,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = Error
  >;

  /**
   * Gets all IpGroups in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses Error for its error response."
  listByResourceGroup is ArmResourceListByParent<IpGroup, Error = Error>;

  /**
   * Gets all IpGroups in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses Error for its error response."
  list is ArmListBySubscriptionWithResourceName<
    IpGroup,
    OverrideResourceName = "IpGroup",
    Error = Error
  >;
}

@@doc(IpGroup.name, "The name of the ipGroups.");
@@doc(IpGroup.properties, "Properties of the IpGroups.");
@@doc(
  IpGroups.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update IpGroups operation."
);
@@doc(
  IpGroups.updateGroups::parameters.properties,
  "Parameters supplied to the update ipGroups operation."
);
