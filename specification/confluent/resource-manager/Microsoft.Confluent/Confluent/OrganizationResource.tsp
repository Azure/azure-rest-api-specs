import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.Confluent;
/**
 * Organization resource.
 */
model OrganizationResource is Azure.ResourceManager.TrackedResource<
  OrganizationResourceProperties,
  false
> {
  ...ResourceNameParameter<
    Resource = OrganizationResource,
    KeyName = "organizationName",
    SegmentName = "organizations",
    NamePattern = ""
  >;
}

alias OrganizationAPIKeyOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    /**
     * Organization resource name
     */
    @path
    @segment("organizations")
    @key
    organizationName: string;
  },
  {
    /**
     * Confluent API Key id
     */
    @path
    @segment("apiKeys")
    apiKeyId: string;
  },
  ErrorType = ResourceProviderDefaultErrorResponse,
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Confluent/organizations/{organizationName}",
  }
>;

#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations(#{ allowStaticRoutes: true, omitTags: true })
interface OrganizationResourceAPIKeyActions {
  /**
   * Get API key details of a kafka or schema registry cluster
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @get
  @operationId("Organization_GetClusterAPIKey")
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Confluent/organizations/{organizationName}/apiKeys/{apiKeyId}")
  getClusterAPIKey is OrganizationAPIKeyOps.ActionSync<
    OrganizationResource,
    void,
    ArmResponse<APIKeyRecord>
  >;

  /**
   * Deletes API key of a kafka or schema registry cluster
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @delete
  @operationId("Organization_DeleteClusterAPIKey")
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Confluent/organizations/{organizationName}/apiKeys/{apiKeyId}")
  deleteClusterAPIKey is OrganizationAPIKeyOps.DeleteSync<
    OrganizationResource,
    Response = OkResponse | NoContentResponse
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface OrganizationResourceRoleBindingIdOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,
        ...Azure.ResourceManager.Legacy.Provider,

        /**
         * Organization resource name
         */
        @path
        @segment("organizations")
        organizationName: string,
      },
      {
        #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
        @path
        access: "access",

        #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
        @path
        default: "default",

        /**
         * Confluent Role binding id
         */
        @path
        @segment("deleteRoleBinding")
        roleBindingId: string,
      },
      ResourceProviderDefaultErrorResponse
    > {}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface OrganizationResourceRoleBindingIdActions {
  /**
   * Organization role bindings
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @delete
  deleteRoleBinding is OrganizationResourceRoleBindingIdOps.DeleteSync<
    OrganizationResource,
    {},
    OkResponse | NoContentResponse
  >;
}

@armResourceOperations
interface OrganizationResources {
  /**
   * Get the properties of a specific Organization resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  get is ArmResourceRead<
    OrganizationResource,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Create Organization resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  create is Azure.ResourceManager.Legacy.CreateOrReplaceAsync<
    OrganizationResource,
    Error = ResourceProviderDefaultErrorResponse,
    OptionalRequestBody = true
  >;

  /**
   * Update Organization resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @patch(#{ implicitOptionality: false })
  update is Azure.ResourceManager.Legacy.CustomPatchSync<
    OrganizationResource,
    PatchModel = OrganizationResourceUpdate,
    Error = ResourceProviderDefaultErrorResponse,
    OptionalRequestBody = true
  >;

  /**
   * Delete Organization resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is ArmResourceDeleteWithoutOkAsync<
    OrganizationResource,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * List all Organizations under the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  listByResourceGroup is ArmResourceListByParent<
    OrganizationResource,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * List all organizations under the specified subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  listBySubscription is ArmListBySubscription<
    OrganizationResource,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * cloud provider regions available for creating Schema Registry clusters.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  listRegions is ArmResourceActionSync<
    OrganizationResource,
    ListAccessRequestModel,
    ArmResponse<ListRegionsSuccessResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Organization users details
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("access/default/listUsers")
  listUsers is ArmResourceActionSync<
    OrganizationResource,
    ListAccessRequestModel,
    ArmResponse<AccessListUsersSuccessResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Organization service accounts details
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("access/default/listServiceAccounts")
  listServiceAccounts is ArmResourceActionSync<
    OrganizationResource,
    ListAccessRequestModel,
    ArmResponse<AccessListServiceAccountsSuccessResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Organization accounts invitation details
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("access/default/listInvitations")
  listInvitations is ArmResourceActionSync<
    OrganizationResource,
    ListAccessRequestModel,
    ArmResponse<AccessListInvitationsSuccessResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Invite user to the organization
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("access/default/createInvitation")
  inviteUser is ArmResourceActionSync<
    OrganizationResource,
    AccessInviteUserAccountModel,
    ArmResponse<InvitationRecord>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Environment list of an organization
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("access/default/listEnvironments")
  listEnvironments is ArmResourceActionSync<
    OrganizationResource,
    ListAccessRequestModel,
    ArmResponse<AccessListEnvironmentsSuccessResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Cluster details
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("access/default/listClusters")
  listClusters is ArmResourceActionSync<
    OrganizationResource,
    ListAccessRequestModel,
    ArmResponse<AccessListClusterSuccessResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Organization role bindings
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("access/default/listRoleBindings")
  listRoleBindings is ArmResourceActionSync<
    OrganizationResource,
    ListAccessRequestModel,
    ArmResponse<AccessListRoleBindingsSuccessResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Organization role bindings
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("access/default/createRoleBinding")
  createRoleBinding is ArmResourceActionSync<
    OrganizationResource,
    AccessCreateRoleBindingRequestModel,
    ArmResponse<RoleBindingRecord>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Organization role bindings
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ResourceProviderDefaultErrorResponse for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @action("access/default/listRoleBindingNameList")
  listRoleBindingNameList is ArmResourceActionSync<
    OrganizationResource,
    ListAccessRequestModel,
    ArmResponse<AccessRoleBindingNameListSuccessResponse>,
    Error = ResourceProviderDefaultErrorResponse
  >;

  /**
   * Links a new SaaS to the Confluent organization of the underlying resource.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "Using @summary from @typespec/openapi to provide a concise operation summary for the linkSaaS action endpoint"
  @added(Microsoft.Confluent.Versions.v2026_06_02_preview)
  @summary("Links a new SaaS to the Confluent organization of the underlying resource.")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  linkSaaS is ArmResourceActionAsync<
    OrganizationResource,
    SaaSData,
    ArmResponse<OrganizationResource>,
    LroHeaders = ArmCombinedLroHeaders<FinalResult = OrganizationResource> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * Returns the latest SaaS linked to the Confluent organization of the underlying resource.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "OpenAPI module is imported and in scope for this interface; suppression prevents false positive from the no-openapi lint rule"
  @added(Microsoft.Confluent.Versions.v2026_06_02_preview)
  latestLinkedSaaS is ArmResourceActionSync<
    OrganizationResource,
    void,
    ArmResponse<LatestLinkedSaaSResponse>
  >;
}

@@doc(OrganizationResource.name, "Organization resource name");
@@doc(OrganizationResource.properties, "Organization resource properties");
@@doc(
  OrganizationResources.create::parameters.resource,
  "Organization resource model"
);
@@doc(
  OrganizationResources.update::parameters.properties,
  "Updated Organization resource"
);
@@doc(
  OrganizationResources.listRegions::parameters.body,
  "List Access Request Model"
);
@@doc(
  OrganizationResources.listUsers::parameters.body,
  "List Access Request Model"
);
@@doc(
  OrganizationResources.listServiceAccounts::parameters.body,
  "List Access Request Model"
);
@@doc(
  OrganizationResources.listInvitations::parameters.body,
  "List Access Request Model"
);
@@doc(
  OrganizationResources.inviteUser::parameters.body,
  "Invite user account model"
);
@@doc(
  OrganizationResources.listEnvironments::parameters.body,
  "List Access Request Model"
);
@@doc(
  OrganizationResources.listClusters::parameters.body,
  "List Access Request Model"
);
@@doc(
  OrganizationResources.listRoleBindings::parameters.body,
  "List Access Request Model"
);
@@doc(
  OrganizationResources.createRoleBinding::parameters.body,
  "Create role binding Request Model"
);
@@doc(
  OrganizationResources.listRoleBindingNameList::parameters.body,
  "List Access Request Model"
);
@@doc(OrganizationResources.linkSaaS::parameters.body, "SaaS data for linking");

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "SaaS activation is a subscription-level action"
#suppress "@azure-tools/typespec-azure-core/casing-style" "SaaS is an established abbreviation"
@added(Microsoft.Confluent.Versions.v2026_06_02_preview)
interface SaaSOperationGroup {
  /**
   * Resolve the token to get the SaaS resource ID and activate the SaaS resource
   */
  @autoRoute
  @action("activateSaaS")
  activateResource is ArmProviderActionAsync<
    Request = ActivateSaaSParameterRequest,
    Response = SaaSResourceDetailsResponse,
    Scope = SubscriptionActionScope,
    Parameters = {}
  >;
}
