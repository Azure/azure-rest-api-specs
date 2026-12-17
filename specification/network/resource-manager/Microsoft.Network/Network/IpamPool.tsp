import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./NetworkManager.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Network;
/**
 * Instance of Pool resource.
 */
@featureFile(Features.virtualNetwork)
@parentResource(NetworkManager)
model IpamPool is CommonTrackedResourceInstance<IpamPoolProperties, false> {
  /** A unique read-only string that changes whenever the resource is updated. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "The generic resource marker exposes this legacy resource envelope property."
  @visibility(Lifecycle.Read)
  etag?: string;

  /**
   * The name of the resource.
   */
  @visibility(Lifecycle.Read)
  @path
  @key("poolName")
  @segment("ipamPools")
  @pattern("^[0-9a-zA-Z]([0-9a-zA-Z_.-]{0,62}[0-9a-zA-Z_])?$")
  name: string;
}

@featureFile(Features.virtualNetwork)
@armResourceOperations
interface IpamPools {
  /**
   * Gets the specific Pool resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Gets the specific Pool resource.")
  get is ArmResourceRead<IpamPool, Error = CommonErrorResponse>;

  /**
   * Creates/Updates the Pool resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Creates/Updates the Pool resource.")
  create is ArmResourceCreateOrReplaceAsync<
    IpamPool,
    Parameters = {
      /**
       * The entity state (ETag) version of the pool to update. This value can be omitted or set to "*" to apply the operation unconditionally.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header("If-Match")
      `If-Match`?: string;
    },
    Error = CommonErrorResponse
  >;

  /**
   * Updates the specific Pool resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Updates the specific Pool resource.")
  @patch(#{ implicitOptionality: false })
  update is Azure.ResourceManager.Legacy.CustomPatchSync<
    IpamPool,
    PatchModel = IpamPoolUpdate,
    Parameters = {
      /**
       * The entity state (ETag) version of the pool to update. This value can be omitted or set to "*" to apply the operation unconditionally.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header("If-Match")
      `If-Match`?: string;
    },
    OptionalRequestBody = true,
    Error = CommonErrorResponse
  >;

  /**
   * Delete the Pool resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Delete the Pool resource.")
  delete is ArmResourceDeleteWithoutOkAsync<
    IpamPool,
    Parameters = {
      /**
       * The entity state (ETag) version of the pool to update. This value can be omitted or set to "*" to apply the operation unconditionally.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header("If-Match")
      `If-Match`?: string;
    },
    Error = CommonErrorResponse
  >;

  /**
   * Gets list of Pool resources at Network Manager level.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Gets list of Pool resources at Network Manager level.")
  list is ArmResourceListByParent<
    IpamPool,
    Parameters = IpamPoolsListParameters,
    Response = ArmResponse<IpamPoolList>,
    Error = CommonErrorResponse
  >;

  /**
   * Get the Pool Usage.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("Get the Pool Usage.")
  getPoolUsage is ArmResourceActionSync<
    IpamPool,
    void,
    ArmResponse<PoolUsage>,
    Error = CommonErrorResponse
  >;

  /**
   * List Associated Resource in the Pool.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CommonErrorResponse for its error response."
  @summary("List Associated Resource in the Pool.")
  @list
  listAssociatedResources is ArmResourceActionSync<
    IpamPool,
    void,
    ArmResponse<PoolAssociationList>,
    Error = CommonErrorResponse
  >;
}

alias IpamPoolsListParameters = {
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

@@doc(IpamPool.name, "Pool resource name.");
@@doc(
  IpamPool.properties,
  "Properties of IpamPool resource properties which are specific to the Pool resource."
);
@@doc(
  IpamPools.create::parameters.resource,
  "Pool resource object to create/update."
);
@@doc(
  IpamPools.update::parameters.properties,
  "Pool resource object to update partially."
);
