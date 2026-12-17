import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./VaultModel.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.DataReplication;
/**
 * Protected item model.
 */
@parentResource(VaultModel)
model ProtectedItemModel
  is Azure.ResourceManager.ProxyResource<ProtectedItemModelProperties> {
  ...ResourceNameParameter<
    Resource = ProtectedItemModel,
    KeyName = "protectedItemName",
    SegmentName = "protectedItems",
    NamePattern = "^[a-zA-Z0-9]*$"
  >;
}

@armResourceOperations
interface ProtectedItem {
  /**
   * Gets the details of the protected item.
   */
  get is ArmResourceRead<ProtectedItemModel>;

  /**
   * Creates the protected item.
   */
  create is ArmResourceCreateOrReplaceAsync<ProtectedItemModel>;

  /**
   * Performs update on the protected item.
   */
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchAsync<ProtectedItemModel, ProtectedItemModelUpdate>;

  /**
   * Removes the protected item.
   */
  delete is ArmResourceDeleteWithoutOkAsync<
    ProtectedItemModel,
    {
      ...Azure.ResourceManager.Foundations.BaseParameters<ProtectedItemModel>;

      /**
       * A flag indicating whether to do force delete or not.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing ProtectedItem.delete.forceDelete retains the forceDelete query parameter for DELETE operations; preserve wire compatibility."
      @query("forceDelete")
      forceDelete?: boolean;
    }
  >;

  /**
   * Gets the list of protected items in the given vault.
   */
  list is ArmResourceListByParent<
    ProtectedItemModel,
    {
      ...Azure.ResourceManager.Foundations.BaseParameters<ProtectedItemModel>;

      /**
       * OData options.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing odataOptions query parameter in the operation contract."
      @query("odataOptions")
      odataOptions?: string;

      /**
       * Continuation token.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing continuationToken query parameter in the operation contract."
      @query("continuationToken")
      continuationToken?: string;

      /**
       * Page size.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing pageSize query parameter in the operation contract."
      @query("pageSize")
      pageSize?: int32;
    }
  >;

  /**
   * Performs the planned failover on the protected item.
   */
  plannedFailover is ArmResourceActionAsync<
    ProtectedItemModel,
    PlannedFailoverModel,
    PlannedFailoverModel
  >;
}

@@doc(ProtectedItemModel.name, "The protected item name.");
@@doc(ProtectedItem.create::parameters.resource, "Protected item model.");
@@doc(ProtectedItem.update::parameters.properties, "Protected item model.");
@@doc(
  ProtectedItem.plannedFailover::parameters.body,
  "Planned failover model."
);
