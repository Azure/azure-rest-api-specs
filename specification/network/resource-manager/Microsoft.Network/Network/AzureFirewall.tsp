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
 * Azure Firewall resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
@featureFile(Features.firewall)
model AzureFirewall is ResourceInstance<AzureFirewallPropertiesFormat> {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("azureFirewallName")
  @segment("azureFirewalls")
  name: string;

  /**
   * The extended location of type local virtual network gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  extendedLocation?: ExtendedLocation;

  /** A list of availability zones denoting where the resource needs to come from. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  zones?: string[];

  /** A unique read-only string that changes whenever the resource is updated. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;
}

@featureFile(Features.firewall)
@armResourceOperations(#{ omitTags: true })
interface AzureFirewalls {
  /**
   * Gets the specified Azure Firewall.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("AzureFirewalls")
  get is ArmResourceRead<AzureFirewall, Error = CloudError>;

  /**
   * Creates or updates the specified Azure Firewall.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("AzureFirewalls")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    AzureFirewall,
    Parameters = {
      /**
       * When set to true, creates an AFC control plane for the Azure Firewall.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing AzureFirewalls.createOrUpdate.createAfcControlPlane retains the createAfcControlPlane query parameter for PUT operations; preserve wire compatibility."
      @added(Versions.v2025_07_01)
      @query("createAfcControlPlane")
      createAfcControlPlane?: boolean;
    },
    Error = CloudError
  >;

  /**
   * Updates tags of an Azure Firewall resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("AzureFirewalls")
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchAsync<
    AzureFirewall,
    PatchModel = TagsObject,
    LroHeaders = ArmAsyncOperationHeader<FinalResult = AzureFirewall> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Deletes the specified Azure Firewall.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("AzureFirewalls")
  delete is ArmResourceDeleteWithoutOkAsync<
    AzureFirewall,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Lists all Azure Firewalls in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("AzureFirewalls")
  list is ArmResourceListByParent<AzureFirewall, Error = CloudError>;

  /**
   * Gets all the Azure Firewalls in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("AzureFirewalls")
  listAll is ArmListBySubscriptionWithResourceName<
    AzureFirewall,
    OverrideResourceName = "AzureFirewall",
    Error = CloudError
  >;

  /**
   * Retrieves a list of all IP prefixes that azure firewall has learned to not SNAT.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @action("learnedIPPrefixes")
  listLearnedPrefixes is ArmResourceActionAsync<
    AzureFirewall,
    void,
    IPPrefixesList,
    Error = CloudError
  >;

  /**
   * Runs a packet capture on AzureFirewall.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("AzureFirewalls")
  packetCapture is ArmResourceActionAsyncBase<
    AzureFirewall,
    Request = FirewallPacketCaptureParameters,
    Response = ArmAcceptedLroResponse,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<AzureFirewall>,
    Error = CloudError
  >;

  /**
   * Runs a packet capture operation on AzureFirewall.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("AzureFirewalls")
  packetCaptureOperation is ArmResourceActionAsync<
    AzureFirewall,
    FirewallPacketCaptureParameters,
    AzureFirewallPacketCaptureResponse,
    Error = CloudError
  >;
}

@@doc(AzureFirewall.name, "The name of the Azure Firewall.");
@@doc(AzureFirewall.properties, "Properties of the azure firewall.");
@@doc(
  AzureFirewalls.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update Azure Firewall operation."
);
@@doc(
  AzureFirewalls.updateTags::parameters.properties,
  "Parameters supplied to update azure firewall tags."
);
@@doc(
  AzureFirewalls.packetCapture::parameters.body,
  "Parameters supplied to run packet capture on azure firewall."
);
@@doc(
  AzureFirewalls.packetCaptureOperation::parameters.body,
  "Parameters supplied to run packet capture on azure firewall."
);
