import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Incident.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.SecurityInsights;
/**
 * Represents a relation between two resources
 */
@parentResource(Incident)
model Relation is Azure.ResourceManager.ProxyResource<RelationProperties> {
  ...ResourceNameParameter<
    Resource = Relation,
    KeyName = "relationName",
    SegmentName = "relations",
    NamePattern = "^[a-zA-Z0-9-]{3,63}$"
  >;

  /**
   * Etag of the azure resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  etag?: string;
}

@armResourceOperations(#{ omitTags: true })
interface Relations {
  /**
   * Gets a relation for a given incident.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("IncidentRelations")
  get is Extension.Read<
    OperationalInsights,
    Relation,
    Error = CloudError,
    OverrideResourceName = "SecurityInsightsIncidentRelation"
  >;

  /**
   * Creates or updates a relation for a given incident.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published PUT operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("IncidentRelations")
  createOrUpdate is Extension.CreateOrReplaceSync<
    OperationalInsights,
    Relation,
    Error = CloudError,
    OverrideResourceName = "SecurityInsightsIncidentRelation"
  >;

  /**
   * Deletes a relation for a given incident.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published DELETE operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("IncidentRelations")
  delete is Extension.DeleteSync<
    OperationalInsights,
    Relation,
    Error = CloudError,
    OverrideResourceName = "SecurityInsightsIncidentRelation"
  >;

  /**
   * Gets all relations for a given incident.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("IncidentRelations")
  list is Extension.ListByTarget<
    OperationalInsights,
    Relation,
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
      @query("$top")
      $top?: int32;

      /**
       * Skiptoken is only used if a previous operation returned a partial result. If a previous response contains a nextLink element, the value of the nextLink element will include a skiptoken parameter that specifies a starting point to use for subsequent calls. Optional.
       */
      @query("$skipToken")
      $skipToken?: string;
    },
    Response = ArmResponse<RelationList>,
    Error = CloudError,
    OverrideResourceName = "SecurityInsightsIncidentRelation"
  >;
}

@armResourceOperations
@added(Versions.v2025_10_01_preview)
interface BookmarkRelationsOps
  extends Azure.ResourceManager.Legacy.ExtensionOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,

        /** the provider namespace */
        @path
        @segment("providers")
        @key
        providerNamespace: "Microsoft.OperationalInsights",

        /** The name of the workspace. */
        @path
        @segment("workspaces")
        @key
        @pattern("^[A-Za-z0-9][A-Za-z0-9-]+[A-Za-z0-9]$")
        @minLength(1)
        @maxLength(90)
        workspaceName: string,
      },
      {
        ...Extension.ExtensionProviderNamespace<Relation>,

        /** Bookmark ID */
        @path
        @segment("bookmarks")
        @key
        bookmarkId: string,
      },
      {
        ...Extension.ExtensionProviderNamespace<Relation>,

        /** Bookmark ID */
        @path
        @segment("bookmarks")
        @key
        bookmarkId: string,

        /** Relation Name */
        @path
        @segment("relations")
        @key
        @pattern("^[a-zA-Z0-9-]{3,63}$")
        @minLength(3)
        @maxLength(63)
        relationName: string,
      },
      ResourceName = "SecurityInsightsBookmarkRelation"
    > {}

@armResourceOperations
@added(Versions.v2025_10_01_preview)
interface BookmarkRelations {
  /**
   * Gets a bookmark relation.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  get is BookmarkRelationsOps.Read<Relation, ErrorType = CloudError>;

  /**
   * Creates the bookmark relation.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published PUT operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  createOrUpdate is BookmarkRelationsOps.CreateOrUpdateSync<
    Relation,
    Request = Relation,
    ErrorType = CloudError
  >;

  /**
   * Delete the bookmark relation.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published DELETE operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  delete is BookmarkRelationsOps.DeleteSync<Relation, ErrorType = CloudError>;

  /**
   * Gets all bookmark relations.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  list is BookmarkRelationsOps.List<
    Relation,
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
      @query("$top")
      $top?: int32;

      /**
       * Skiptoken is only used if a previous operation returned a partial result. If a previous response contains a nextLink element, the value of the nextLink element will include a skiptoken parameter that specifies a starting point to use for subsequent calls. Optional.
       */
      @query("$skipToken")
      $skipToken?: string;
    },
    Response = ArmResponse<RelationList>,
    ErrorType = CloudError
  >;
}

@armResourceOperations
@added(Versions.v2025_10_01_preview)
interface EntityRelationOps
  extends Azure.ResourceManager.Legacy.ExtensionOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,

        /** the provider namespace */
        @path
        @segment("providers")
        @key
        providerNamespace: "Microsoft.OperationalInsights",

        /** The name of the workspace. */
        @path
        @segment("workspaces")
        @key
        @pattern("^[A-Za-z0-9][A-Za-z0-9-]+[A-Za-z0-9]$")
        workspaceName: string,
      },
      {
        ...Extension.ExtensionProviderNamespace<Relation>,

        /** entity ID */
        @path
        @segment("entities")
        @key
        entityId: string,
      },
      {
        ...Extension.ExtensionProviderNamespace<Relation>,

        /** entity ID */
        @path
        @segment("entities")
        @key
        entityId: string,

        /** Relation Name */
        @path
        @segment("relations")
        @key
        @pattern("^[a-zA-Z0-9-]{3,63}$")
        @minLength(3)
        @maxLength(63)
        relationName: string,
      },
      ResourceName = "SecurityInsightsEntityRelation"
    > {}

@armResourceOperations
@added(Versions.v2025_10_01_preview)
interface EntityRelations {
  /**
   * Gets an entity relation.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  getRelation is EntityRelationOps.Read<Relation, ErrorType = CloudError>;

  /**
   * Gets all relations of an entity.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  list is EntityRelationOps.List<
    Relation,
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
      @query("$top")
      $top?: int32;

      /**
       * Skiptoken is only used if a previous operation returned a partial result. If a previous response contains a nextLink element, the value of the nextLink element will include a skiptoken parameter that specifies a starting point to use for subsequent calls. Optional.
       */
      @query("$skipToken")
      $skipToken?: string;
    },
    Response = ArmResponse<RelationList>,
    ErrorType = CloudError
  >;
}

@@maxLength(Relation.name, 63);
@@minLength(Relation.name, 3);
@@doc(Relation.name, "Relation Name");
@@doc(Relation.properties, "Relation properties");
@@doc(Relations.createOrUpdate::parameters.resource, "The relation model");
