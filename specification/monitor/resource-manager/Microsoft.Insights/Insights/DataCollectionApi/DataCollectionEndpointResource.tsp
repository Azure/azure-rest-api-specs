import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace DataCollectionApi;
/**
 * Definition of ARM tracked top level resource.
 */
model DataCollectionEndpointResource
  is Azure.ResourceManager.TrackedResource<DataCollectionEndpointResourceProperties> {
  ...ResourceNameParameter<
    Resource = DataCollectionEndpointResource,
    KeyName = "dataCollectionEndpointName",
    SegmentName = "dataCollectionEndpoints",
    NamePattern = ""
  >;

  /**
   * The kind of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  kind?: KnownDataCollectionEndpointResourceKind;

  /**
   * The SKU of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  sku?: DataCollectionEndpointResourceSku;

  /**
   * Managed service identity of the resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  identity?: DataCollectionEndpointResourceIdentity;

  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  ...Azure.ResourceManager.Legacy.EntityTagProperty;
}

@armResourceOperations(#{ omitTags: true })
interface DataCollectionEndpointResources {
  /**
   * Returns the specified data collection endpoint.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponseCommonV2 for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  @tag("DataCollectionEndpoints")
  @summary("Returns the specified data collection endpoint.")
  get is ArmResourceRead<
    DataCollectionEndpointResource,
    Error = ErrorResponseCommonV2
  >;

  /**
   * Creates or updates a data collection endpoint.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponseCommonV2 for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  @tag("DataCollectionEndpoints")
  @summary("Creates or updates a data collection endpoint.")
  create is Azure.ResourceManager.Legacy.CreateOrUpdateSync<
    DataCollectionEndpointResource,
    OptionalRequestBody = true,
    Error = ErrorResponseCommonV2
  >;

  /**
   * Updates part of a data collection endpoint.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponseCommonV2 for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  @patch(#{ implicitOptionality: false })
  @tag("DataCollectionEndpoints")
  @summary("Updates part of a data collection endpoint.")
  update is Azure.ResourceManager.Legacy.CustomPatchSync<
    DataCollectionEndpointResource,
    PatchModel = ResourceForUpdate,
    OptionalRequestBody = true,
    Error = ErrorResponseCommonV2
  >;

  /**
   * Deletes a data collection endpoint.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponseCommonV2 for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  @tag("DataCollectionEndpoints")
  @summary("Deletes a data collection endpoint.")
  delete is ArmResourceDeleteSync<
    DataCollectionEndpointResource,
    Error = ErrorResponseCommonV2
  >;

  /**
   * Lists all data collection endpoints in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponseCommonV2 for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  @tag("DataCollectionEndpoints")
  @summary("Lists all data collection endpoints in the specified resource group.")
  listByResourceGroup is ArmResourceListByParent<
    DataCollectionEndpointResource,
    Error = ErrorResponseCommonV2
  >;

  /**
   * Lists all data collection endpoints in the specified subscription
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponseCommonV2 for its error response."
  @tag("DataCollectionEndpoints")
  @summary("Lists all data collection endpoints in the specified subscription")
  listBySubscription is ArmListBySubscription<
    DataCollectionEndpointResource,
    Error = ErrorResponseCommonV2
  >;

  /**
   * Lists associations for the specified data collection endpoint.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation DataCollectionApi.DataCollectionEndpointResources.listByDataCollectionEndpoint and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponseCommonV2 for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/scope-path-segment-casing" "Back compat: the combined Monitor client inherits resourcegroups from the existing AlertRulesIncidents scope override."
  @list
  @get
  @action("associations")
  @tag("DataCollectionRuleAssociations")
  @summary("Lists associations for the specified data collection endpoint.")
  listByDataCollectionEndpoint is ArmResourceActionSync<
    DataCollectionEndpointResource,
    void,
    ArmResponse<ResourceListResult<DataCollectionRuleAssociationProxyOnlyResource>>,
    Error = ErrorResponseCommonV2
  >;
}

@@doc(
  DataCollectionEndpointResource.name,
  "The name of the data collection endpoint. The name is case insensitive."
);
@@doc(DataCollectionEndpointResource.properties, "");
@@doc(
  DataCollectionEndpointResources.create::parameters.resource,
  "The payload"
);
@@doc(
  DataCollectionEndpointResources.update::parameters.properties,
  "The payload"
);
