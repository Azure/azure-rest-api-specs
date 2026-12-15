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
 * ExpressRoutePort resource definition.
 */
@summary("ExpressRoute Port")
@featureFile(Features.expressRoute)
model ExpressRoutePort is ResourceInstance<ExpressRoutePortPropertiesFormat> {
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("expressRoutePortName")
  @segment("ExpressRoutePorts")
  name: string;

  /** A unique read-only string that changes whenever the resource is updated. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;

  /**
   * The identity of ExpressRoutePort, if configured.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  identity?: ManagedServiceIdentity;
}

alias ExpressRouteLinkOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    /** The name of the express route port. */
    @path
    @segment("ExpressRoutePorts")
    @key
    expressRoutePortName: string;
  },
  {
    /** The name of the express route link. */
    @path
    @segment("links")
    @key
    linkName: string;
  },
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRoutePorts/{expressRoutePortName}/links/{linkName}",
  }
>;

@featureFile(Features.expressRoute)
@armResourceOperations(#{ allowStaticRoutes: true, omitTags: true })
interface ExpressRoutePorts {
  /**
   * Retrieves the requested ExpressRoutePort resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRoutePorts")
  @autoRoute
  get is ArmResourceRead<ExpressRoutePort, Error = CloudError>;

  /**
   * Creates or updates the specified ExpressRoutePort resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRoutePorts")
  @autoRoute
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    ExpressRoutePort,
    Error = CloudError
  >;

  /**
   * Update ExpressRoutePort tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRoutePorts")
  @autoRoute
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchSync<
    ExpressRoutePort,
    PatchModel = TagsObject,
    Error = CloudError
  >;

  /**
   * Deletes the specified ExpressRoutePort resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ExpressRoutePorts")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  @autoRoute
  delete is ArmResourceDeleteWithoutOkAsync<
    ExpressRoutePort,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse<ArmCombinedLroHeaders &
          Azure.Core.Foundations.RetryAfterHeader>
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * List all the ExpressRoutePort resources in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRoutePorts")
  @autoRoute
  listByResourceGroup is ArmResourceListByParent<
    ExpressRoutePort,
    Response = ExpressRoutePortListResult,
    Error = CloudError
  >;

  /**
   * List all the ExpressRoutePort resources in the specified subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRoutePorts")
  @autoRoute
  list is ArmListBySubscriptionWithResourceName<
    ExpressRoutePort,
    OverrideResourceName = "ExpressRoutePort",
    Response = ExpressRoutePortListResult,
    Error = CloudError
  >;

  /**
   * Generate a letter of authorization for the requested ExpressRoutePort resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("ExpressRoutePorts")
  @action("generateLoa")
  @autoRoute
  generateLOA is ArmResourceActionSync<
    ExpressRoutePort,
    GenerateExpressRoutePortsLOARequest,
    ArmResponse<GenerateExpressRoutePortsLOAResult>,
    Error = CloudError
  >;

  /**
   * Retrieves the specified ExpressRouteLink resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteLinks")
  @get
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/ExpressRoutePorts/{expressRoutePortName}/links/{linkName}")
  expressRouteLinksGet is ExpressRouteLinkOps.ActionSync<
    ExpressRoutePort,
    void,
    Response = ArmResponse<ExpressRouteLink>,
    OverrideErrorType = CloudError
  >;

  /**
   * Retrieve the ExpressRouteLink sub-resources of the specified ExpressRoutePort resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.ExpressRoutePorts.expressRouteLinksList and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteLinks")
  @list
  @get
  @action("links")
  @autoRoute
  expressRouteLinksList is ArmResourceActionSync<
    ExpressRoutePort,
    void,
    ArmResponse<ExpressRouteLinkListResult>,
    Error = CloudError
  >;
}

@@doc(ExpressRoutePort.name, "The name of ExpressRoutePort.");
@@doc(ExpressRoutePort.properties, "ExpressRoutePort properties.");
@@doc(
  ExpressRoutePorts.createOrUpdate::parameters.resource,
  "Parameters supplied to the create ExpressRoutePort operation."
);
@@doc(
  ExpressRoutePorts.updateTags::parameters.properties,
  "Parameters supplied to update ExpressRoutePort resource tags."
);
@@doc(
  ExpressRoutePorts.generateLOA::parameters.body,
  "Request parameters supplied to generate a letter of authorization."
);
