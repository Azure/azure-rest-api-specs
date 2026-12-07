import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./VirtualResource.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.Versioning;

namespace Microsoft.SecurityInsights;
/**
 * Represents an incident in Azure Security Insights.
 */
model Incident is Azure.ResourceManager.ProxyResource<IncidentProperties> {
  ...ResourceNameParameter<
    Resource = Incident,
    KeyName = "incidentId",
    SegmentName = "incidents",
    NamePattern = ""
  >;

  /**
   * Etag of the azure resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  etag?: string;
}

// Added manually only to fix KeyName difference from Incident resource, A.K.A. incidentId vs incidentIdentifier
alias IncidentOps = Azure.ResourceManager.Legacy.ExtensionOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    /** the provider namespace */
    @path
    @segment("providers")
    @key
    providerNamespace: "Microsoft.OperationalInsights";

    /**
     * The name of the workspace.
     */
    @segment("workspaces")
    @key
    @path
    @minLength(1)
    @maxLength(90)
    @pattern("^[A-Za-z0-9][A-Za-z0-9-]+[A-Za-z0-9]$")
    workspaceName: string;
  },
  {
    ...Extension.ExtensionProviderNamespace<Incident>;
  },
  {
    ...Extension.ExtensionProviderNamespace<Incident>;

    /**
     * The incident identifier.
     */
    @path
    @key
    @segment("incidents")
    incidentIdentifier: string;
  }
>;

@armResourceOperations(#{ omitTags: true })
interface Incidents {
  /**
   * Gets a given incident.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Incidents")
  get is Extension.Read<OperationalInsights, Incident, Error = CloudError>;

  /**
   * Creates or updates an incident.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published PUT operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Incidents")
  createOrUpdate is Extension.CreateOrReplaceSync<
    OperationalInsights,
    Incident,
    Error = CloudError
  >;

  /**
   * Deletes a given incident.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published DELETE operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Incidents")
  delete is Extension.DeleteSync<
    OperationalInsights,
    Incident,
    Error = CloudError
  >;

  /**
   * Gets all incidents.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Incidents")
  list is Extension.ListByTarget<
    OperationalInsights,
    Incident,
    Parameters = {
      /**
       * Filters the results, based on a Boolean condition. Optional.
       */
      @query("$filter")
      $filter?: string;

      /**
       * Sorts the results. Optional.
       */
      @query("$orderby")
      $orderby?: string;

      /**
       * Returns only the first n results. Optional.
       */
      @maxValue(1000)
      @query("$top")
      $top?: int32;

      /**
       * Skiptoken is only used if a previous operation returned a partial result. If a previous response contains a nextLink element, the value of the nextLink element will include a skiptoken parameter that specifies a starting point to use for subsequent calls. Optional.
       */
      @query("$skipToken")
      $skipToken?: string;
    },
    Response = ArmResponse<IncidentList>,
    Error = CloudError
  >;

  /**
   * Triggers playbook on a specific incident
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published POST operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("manualTrigger")
  runPlaybook is IncidentOps.ActionSync<
    Incident,
    Request = ManualTriggerRequestBody,
    Response = NoContentResponse & {
      #suppress "@azure-tools/typespec-azure-core/no-unknown" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @added(Versions.v2025_10_01_preview)
      @body
      body: unknown;
    },
    ErrorType = CloudError,
    OptionalRequestBody = true
  >;

  /**
   * Gets all alerts for an incident.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published POST operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @action("alerts")
  @tag("IncidentAlerts")
  listAlerts is Extension.ActionSync<
    OperationalInsights,
    Incident,
    void,
    ArmResponse<IncidentAlertList>,
    Error = CloudError
  >;

  /**
   * Gets all bookmarks for an incident.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published POST operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @action("bookmarks")
  @tag("IncidentBookmarks")
  listBookmarks is Extension.ActionSync<
    OperationalInsights,
    Incident,
    void,
    ArmResponse<IncidentBookmarkList>,
    Error = CloudError
  >;

  /**
   * Gets all entities for an incident.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published POST operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @action("entities")
  @tag("IncidentEntities")
  listEntities is Extension.ActionSync<
    OperationalInsights,
    Incident,
    void,
    ArmResponse<IncidentEntitiesResponse>,
    Error = CloudError
  >;
}

@@doc(Incident.name, "Incident ID");
@@doc(Incident.properties, "Incident properties");
@@doc(Incidents.createOrUpdate::parameters.resource, "The incident");
@@doc(
  Incidents.runPlaybook::parameters.body,
  "Describes the request body for triggering a playbook on an incident."
);
