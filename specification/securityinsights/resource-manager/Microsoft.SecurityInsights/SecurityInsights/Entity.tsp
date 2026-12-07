import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.SecurityInsights;
// FIXME: Entity has no properties property
/**
 * Specific entity.
 */
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@discriminator("kind")
model Entity
  is Azure.ResourceManager.Legacy.DiscriminatedProxyResource<EntityKindEnum> {
  ...ResourceNameParameter<
    Resource = Entity,
    KeyName = "entityId",
    SegmentName = "entities",
    NamePattern = ""
  >;
}

@armResourceOperations(#{ omitTags: true })
interface Entities {
  /**
   * Gets an entity.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Entities")
  @added(Versions.v2025_10_01_preview)
  get is Extension.Read<workspaceExternalResource, Entity, Error = CloudError>;

  /**
   * Gets all entities.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Entities")
  @added(Versions.v2025_10_01_preview)
  list is Extension.ListByTarget<
    workspaceExternalResource,
    Entity,
    Response = ArmResponse<EntityList>,
    Error = CloudError
  >;

  /**
   * Triggers playbook on a specific entity.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published POST operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  #suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @Azure.ResourceManager.Legacy.renamePathParameter(
    "entityId",
    "entityIdentifier"
  )
  @tag("manualTrigger")
  runPlaybook is Extension.ActionSync<
    workspaceExternalResource,
    Entity,
    EntityManualTriggerRequestBody,
    NoContentResponse,
    OptionalRequestBody = true,
    Error = CloudError
  >;

  /**
   * Expands an entity.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published POST operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Entities")
  @added(Versions.v2025_10_01_preview)
  expand is Extension.ActionSync<
    workspaceExternalResource,
    Entity,
    EntityExpandParameters,
    ArmResponse<EntityExpandResponse>,
    Error = CloudError
  >;

  /**
   * Get Insights and Activities for an entity.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @get
  @list
  @tag("Entities")
  @added(Versions.v2025_10_01_preview)
  queries is Extension.ActionSync<
    workspaceExternalResource,
    Entity,
    void,
    ArmResponse<GetQueriesResponse>,
    Parameters = {
      /**
       * The Kind parameter for queries
       */
      @query("kind")
      kind: EntityItemQueryKind;
    },
    Error = CloudError
  >;

  /**
   * Execute Insights for an entity.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published POST operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Entities")
  @added(Versions.v2025_10_01_preview)
  getInsights is Extension.ActionSync<
    workspaceExternalResource,
    Entity,
    EntityGetInsightsParameters,
    ArmResponse<EntityGetInsightsResponse>,
    Error = CloudError
  >;

  /**
   * Timeline for an entity.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published POST operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @operationId("EntitiesGetTimeline_list")
  @action("getTimeline")
  @tag("Entities")
  @added(Versions.v2025_10_01_preview)
  entitiesGetTimelineList is Extension.ActionSync<
    workspaceExternalResource,
    Entity,
    EntityTimelineParameters,
    ArmResponse<EntityTimelineResponse>,
    Error = CloudError
  >;
}

@@doc(Entity.name, "entity ID");
@@doc(
  Entities.runPlaybook::parameters.body,
  "Describes the request body for triggering a playbook on an entity."
);
@@doc(
  Entities.expand::parameters.body,
  "The parameters required to execute an expand operation on the given entity."
);
@@doc(
  Entities.getInsights::parameters.body,
  "The parameters required to execute insights on the given entity."
);
@@doc(
  Entities.entitiesGetTimelineList::parameters.body,
  "The parameters required to execute an timeline operation on the given entity."
);
