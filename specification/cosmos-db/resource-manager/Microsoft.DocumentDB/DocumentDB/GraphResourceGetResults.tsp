import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./DatabaseAccountGetResults.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.DocumentDB;
/**
 * An Azure Cosmos DB Graph resource.
 */
@added(Versions.v2026_09_01_preview)
@removed(Versions.v2026_07_15)
@parentResource(DatabaseAccountGetResults)
@added(Versions.v2026_04_01_preview)
model GraphResourceGetResults
  is Azure.ResourceManager.ProxyResource<GraphResourceGetProperties> {
  ...ResourceNameParameter<
    Resource = GraphResourceGetResults,
    KeyName = "graphName",
    SegmentName = "graphs",
    NamePattern = ""
  >;

  /** The location of the resource group to which the resource belongs. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  location?: string;

  /** Tags are a list of key-value pairs that describe the resource. These tags can be used in viewing and grouping this resource (across resource groups). A maximum of 15 tags can be provided for a resource. Each tag must have a key no greater than 128 characters and value no greater than 256 characters. For example, the default experience for a template type is set with \"defaultExperience\": \"Cassandra\". Current \"defaultExperience\" values also include \"Table\", \"Graph\", \"DocumentDB\", and \"MongoDB\". */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  tags?: Record<string>;

  /**
   * Identity for the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  identity?: ManagedServiceIdentity;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published GraphResourceGetResults tracked resource does not expose a PATCH operation."
@added(Versions.v2026_09_01_preview)
@removed(Versions.v2026_07_15)
@added(Versions.v2026_04_01_preview)
@armResourceOperations
interface GraphResources {
  /**
   * Gets the Graph resource under an existing Azure Cosmos DB database account with the provided name.
   */
  getGraph is ArmResourceRead<GraphResourceGetResults>;

  /**
   * Create or update an Azure Cosmos DB Graph.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing PUT request payload for backward compatibility."
  createUpdateGraph is Azure.ResourceManager.Legacy.CreateOrUpdateAsync<
    GraphResourceGetResults,
    Request = GraphResourceCreateUpdateParameters,
    Response =
      | ArmResourceUpdatedResponse<GraphResourceGetResults>
      | ArmAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders<FinalResult = GraphResourceGetResults> &
          Azure.Core.Foundations.RetryAfterHeader>
  >;

  /**
   * Deletes an existing Azure Cosmos DB Graph Resource.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method GraphResources.deleteGraphResource; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  deleteGraphResource is ArmResourceDeleteWithoutOkAsync<
    GraphResourceGetResults,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders>
      | ArmDeletedNoContentResponse
  >;

  /**
   * Lists the graphs under an existing Azure Cosmos DB database account.
   */
  listGraphs is ArmResourceListByParent<
    GraphResourceGetResults,
    Response = ArmResponse<GraphResourcesListResult>
  >;
}

@@doc(GraphResourceGetResults.name, "Cosmos DB graph resource name.");
@@doc(
  GraphResourceGetResults.properties,
  "The properties of an Azure Cosmos DB Graph resource."
);
@@doc(
  GraphResources.createUpdateGraph::parameters.resource,
  "The parameters to provide for the current graph."
);
@@visibility(
  GraphResourceGetResults.location,
  Lifecycle.Read,
  Lifecycle.Create,
  Lifecycle.Update
);
