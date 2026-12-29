import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.Network;
/**
 * ExpressRouteCircuit resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-envelope-schema" "Back compat: Published Microsoft.Network resource schema defines 'id' as mutable."
@featureFile(Features.expressRoute)
model ExpressRouteCircuit
  is ResourceInstance<ExpressRouteCircuitPropertiesFormat> {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("circuitName")
  @segment("expressRouteCircuits")
  name: string;

  /**
   * A unique read-only string that changes whenever the resource is updated.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "The generic resource marker exposes this legacy resource envelope property."
  @visibility(Lifecycle.Read)
  etag?: string;

  /**
   * The SKU.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  sku?: ExpressRouteCircuitSku;
}

@featureFile(Features.expressRoute)
@armResourceOperations(#{ omitTags: true })
interface ExpressRouteCircuits {
  /**
   * Gets information about the specified express route circuit.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteCircuits")
  get is ArmResourceRead<ExpressRouteCircuit, Error = CloudError>;

  /**
   * Creates or updates an express route circuit.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteCircuits")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    ExpressRouteCircuit,
    Error = CloudError
  >;

  /**
   * Updates an express route circuit tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteCircuits")
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchSync<
    ExpressRouteCircuit,
    PatchModel = TagsObject,
    Error = CloudError
  >;

  /**
   * Deletes the specified express route circuit.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ExpressRouteCircuits")
  delete is ArmResourceDeleteWithoutOkAsync<
    ExpressRouteCircuit,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Gets all the express route circuits in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteCircuits")
  list is ArmResourceListByParent<ExpressRouteCircuit, Error = CloudError>;

  /**
   * Gets all the express route circuits in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteCircuits")
  listAll is ArmListBySubscriptionWithResourceName<
    ExpressRouteCircuit,
    OverrideResourceName = "ExpressRouteCircuit",
    Error = CloudError
  >;

  /**
   * Gets all the stats from an express route circuit in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteCircuitStats")
  @get
  @action("stats")
  getStats is ArmResourceActionSync<
    ExpressRouteCircuit,
    void,
    ArmResponse<ExpressRouteCircuitStats>,
    Error = CloudError
  >;

  /**
   * Retrieves the details of all the link failover tests performed on the express route circuit.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteCircuits")
  @action("getCircuitLinkFailoverAllTestsDetails")
  @added(Versions.v2025_07_01)
  getCircuitLinkFailoverAllTestsDetails is ArmResourceActionAsync<
    ExpressRouteCircuit,
    void,
    Response = {
      #suppress "@azure-tools/typespec-azure-resource-manager/missing-x-ms-identifiers" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @body body: ExpressRouteLinkFailoverAllTestsDetailsList;
    },
    Parameters = {
      /**
       * The type of failover test.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getCircuitLinkFailoverAllTestsDetails POST contract uses failoverTestType in the query; preserve wire compatibility."
      @query("failoverTestType")
      failoverTestType?: string;

      /**
       * Fetch only the latest tests.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getCircuitLinkFailoverAllTestsDetails POST contract uses fetchLatest in the query; preserve wire compatibility."
      @query("fetchLatest")
      fetchLatest?: boolean;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = ExpressRouteLinkFailoverAllTestsDetailsList> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Retrieves the details of a particular link failover test performed on the express route circuit.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteCircuits")
  @action("getCircuitLinkFailoverSingleTestDetails")
  @added(Versions.v2025_07_01)
  getCircuitLinkFailoverSingleTestDetails is ArmResourceActionAsync<
    ExpressRouteCircuit,
    void,
    Response = {
      #suppress "@azure-tools/typespec-azure-resource-manager/missing-x-ms-identifiers" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @body body: ExpressRouteLinkFailoverSingleTestDetailsList;
    },
    Parameters = {
      /**
       * The link type.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getCircuitLinkFailoverSingleTestDetails POST contract uses linkType in the query; preserve wire compatibility."
      @query("linkType")
      linkType: string;

      /**
       * The circuit test category.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getCircuitLinkFailoverSingleTestDetails POST contract uses circuitTestCategory in the query; preserve wire compatibility."
      @query("circuitTestCategory")
      circuitTestCategory: string;

      /**
       * The unique Guid value which identifies the test.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing getCircuitLinkFailoverSingleTestDetails POST contract uses failoverTestId in the query; preserve wire compatibility."
      @query("failoverTestId")
      failoverTestId: string;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = ExpressRouteLinkFailoverSingleTestDetailsList> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Starts link failover simulation on the express route circuit for the specified link type and test category.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteCircuits")
  @action("startCircuitLinkFailoverTest")
  @added(Versions.v2025_07_01)
  startCircuitLinkFailoverTest is ArmResourceActionAsync<
    ExpressRouteCircuit,
    void,
    {
      /** The result of the start circuit link failover test operation. */
      @body body: stringApplicationJson;
    },
    Parameters = {
      /**
       * The link type.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing startCircuitLinkFailoverTest POST contract uses linkType in the query; preserve wire compatibility."
      @query("linkType")
      linkType: string;

      /**
       * The circuit test category.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-post" "Back compat: Existing startCircuitLinkFailoverTest POST contract uses circuitTestCategory in the query; preserve wire compatibility."
      @query("circuitTestCategory")
      circuitTestCategory: string;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = stringApplicationJson> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Stops link failover simulation on the express route circuit.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteCircuits")
  @action("stopCircuitLinkFailoverTest")
  @added(Versions.v2025_07_01)
  stopCircuitLinkFailoverTest is ArmResourceActionAsync<
    ExpressRouteCircuit,
    {
      /** Parameters supplied to stop the link failover simulation on the express route circuit. */
      @bodyRoot stopParameters: ExpressRouteLinkFailoverStopApiParameters;
    },
    {
      /** The result of the stop circuit link failover test operation. */
      @body body: stringApplicationJson;
    },
    LroHeaders = ArmLroLocationHeader<FinalResult = stringApplicationJson> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;
}

@@doc(ExpressRouteCircuit.name, "The name of express route circuit.");
@@doc(
  ExpressRouteCircuit.properties,
  "Properties of the express route circuit."
);
@@doc(
  ExpressRouteCircuits.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update express route circuit operation."
);
@@doc(
  ExpressRouteCircuits.updateTags::parameters.properties,
  "Parameters supplied to update express route circuit tags."
);
