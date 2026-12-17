import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./IpamPool.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * Instance of StaticCidr resource.
 */
@featureFile(Features.virtualNetwork)
@parentResource(IpamPool)
model StaticCidr is CommonProxyResourceInstance<StaticCidrProperties> {
  /**
   * The name of the resource.
   */
  @visibility(Lifecycle.Read)
  @path
  @key("staticCidrName")
  @segment("staticCidrs")
  @pattern("^[0-9a-zA-Z]([0-9a-zA-Z_.-]{0,62}[0-9a-zA-Z_])?$")
  name: string;
}

@@doc(StaticCidr.name, "The name of the resource");

alias StaticCidrOps = Azure.ResourceManager.Legacy.LegacyOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;
    ...Azure.ResourceManager.Legacy.Provider;

    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    @path
    @segment("networkManagers")
    @key
    @pattern("^[0-9a-zA-Z]([0-9a-zA-Z_.-]{0,62}[0-9a-zA-Z_])?$")
    networkManagerName: string;

    /** The name of the IPAM pool. */
    @path
    @segment("ipamPools")
    @key
    @pattern("^[0-9a-zA-Z]([0-9a-zA-Z_.-]{0,62}[0-9a-zA-Z_])?$")
    poolName: string;
  },
  {
    /** Name for the static CIDR. */
    @path
    @segment("staticCidrs")
    @key
    @pattern("^[0-9a-zA-Z]([0-9a-zA-Z_.-]{0,62}[0-9a-zA-Z_])?$")
    staticCidrName: string;
  }
>;

@featureFile(Features.virtualNetwork)
@armResourceOperations
interface StaticCidrs {
  /**
   * Gets the specific Static CIDR resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Gets the specific Static CIDR resource.")
  get is ArmResourceRead<StaticCidr, Error = CommonErrorResponse>;

  /**
   * Creates/Updates the Static CIDR resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Creates/Updates the Static CIDR resource.")
  create is StaticCidrOps.CreateOrUpdateSync<
    StaticCidr,
    OptionalRequestBody = true,
    OverrideErrorType = CommonErrorResponse,
    OverrideResourceName = "StaticCidr"
  >;

  /**
   * Delete the Static CIDR resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Delete the Static CIDR resource.")
  delete is ArmResourceDeleteWithoutOkAsync<
    StaticCidr,
    Error = CommonErrorResponse
  >;

  /**
   * Gets list of Static CIDR resources at Network Manager level.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Gets list of Static CIDR resources at Network Manager level.")
  list is ArmResourceListByParent<
    StaticCidr,
    Parameters = StaticCidrsListParameters,
    Response = ArmResponse<StaticCidrList>,
    Error = CommonErrorResponse
  >;
}

alias StaticCidrsListParameters = {
  /**
   * Optional skip token.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing skipToken query parameter in the operation contract."
  @query("skipToken")
  skipToken?: string;

  /**
   * Optional num entries to skip.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing skip query parameter in the operation contract."
  @query("skip")
  skip?: int32 = 0;

  /**
   * Optional num entries to show.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing top query parameter in the operation contract."
  @query("top")
  top?: int32 = 50;

  /**
   * Optional key by which to sort.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing sortKey query parameter in the operation contract."
  @query("sortKey")
  sortKey?: string;

  /**
   * Optional sort value for pagination.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing sortValue query parameter in the operation contract."
  @query("sortValue")
  sortValue?: string;
};

@@doc(StaticCidr.name, "StaticCidr resource name to retrieve.");
@@doc(StaticCidr.properties, "Properties of static CIDR resource.");
@@doc(
  StaticCidrs.create::parameters.resource,
  "StaticCidr resource object to create/update."
);
