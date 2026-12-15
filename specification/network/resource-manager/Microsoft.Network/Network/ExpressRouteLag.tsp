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
using TypeSpec.Versioning;

namespace Microsoft.Network;
/**
 * ExpressRouteLag resource definition.
 */
@summary("ExpressRoute LAG")
@featureFile(Features.expressRoute)
@added(Versions.v2025_09_01)
model ExpressRouteLag is ResourceInstance<ExpressRouteLagPropertiesFormat> {
  /** The unique identifier of the resource. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "The generic resource marker exposes this legacy resource envelope property."
  @visibility(Lifecycle.Read)
  id?: string;

  /** The type of the resource. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "The generic resource marker exposes this legacy resource envelope property."
  @visibility(Lifecycle.Read)
  type?: string;

  /** The name of the resource. */
  @visibility(Lifecycle.Read)
  @path
  @key("expressRouteLagName")
  @minLength(1)
  @maxLength(80)
  @pattern("^[a-zA-Z0-9][a-zA-Z0-9._-]*$")
  @segment("expressRouteLags")
  name: string;

  /** A unique read-only string that changes whenever the resource is updated. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "etag is intentionally modeled as a read-only envelope field to match existing ExpressRoute resource contracts in Network RP."
  @visibility(Lifecycle.Read)
  etag?: string;

  /**
   * The identity of ExpressRouteLag, if configured.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "identity is intentionally exposed at the resource envelope level to align with managed identity behavior of peer ExpressRoute resources."
  identity?: ManagedServiceIdentity;
}

alias ExpressRouteLagLinkOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    /** The name of the express route LAG. */
    @path
    @segment("expressRouteLags")
    @key
    @minLength(1)
    @maxLength(80)
    @pattern("^[a-zA-Z0-9][a-zA-Z0-9._-]*$")
    expressRouteLagName: string;
  },
  {
    /** The name of the express route LAG link. */
    @path
    @segment("links")
    @key
    @minLength(1)
    @maxLength(80)
    @pattern("^[a-zA-Z0-9][a-zA-Z0-9._-]*$")
    linkName: string;
  },
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}",
  }
>;

alias ExpressRouteLagMemberOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    /** The name of the express route LAG. */
    @path
    @segment("expressRouteLags")
    @key
    @minLength(1)
    @maxLength(80)
    @pattern("^[a-zA-Z0-9][a-zA-Z0-9._-]*$")
    expressRouteLagName: string;

    /** The name of the express route LAG link. */
    @path
    @segment("links")
    @key
    @minLength(1)
    @maxLength(80)
    @pattern("^[a-zA-Z0-9][a-zA-Z0-9._-]*$")
    linkName: string;
  },
  {
    /** The name of the express route LAG member. */
    @path
    @segment("members")
    @key
    @minLength(1)
    @maxLength(80)
    @pattern("^[a-zA-Z0-9][a-zA-Z0-9._-]*$")
    memberName: string;
  },
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}/members/{memberName}",
  }
>;

@featureFile(Features.expressRoute)
@armResourceOperations(#{ allowStaticRoutes: true, omitTags: true })
@added(Versions.v2025_09_01)
interface ExpressRouteLags {
  /**
   * Retrieves the requested ExpressRouteLag resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteLags")
  @autoRoute
  get is ArmResourceRead<ExpressRouteLag, Error = CloudError>;

  /**
   * Creates or updates the specified ExpressRouteLag resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteLags")
  @autoRoute
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    ExpressRouteLag,
    Error = CloudError
  >;

  /**
   * Update ExpressRouteLag tags or identity.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteLags")
  @autoRoute
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchSync<
    ExpressRouteLag,
    PatchModel = ExpressRouteLagUpdateTagsOrIdentityRequest,
    Error = CloudError
  >;

  /**
   * Deletes the specified ExpressRouteLag resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteLags")
  @autoRoute
  delete is ArmResourceDeleteWithoutOkAsync<
    ExpressRouteLag,
    Response =
      | ArmDeleteAcceptedLroResponse<ArmCombinedLroHeaders &
          Azure.Core.Foundations.RetryAfterHeader>
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * List all the ExpressRouteLag resources in the specified resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteLags")
  @autoRoute
  listByResourceGroup is ArmResourceListByParent<
    ExpressRouteLag,
    Response = ExpressRouteLagListResult,
    Error = CloudError
  >;

  /**
   * List all the ExpressRouteLag resources in the specified subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteLags")
  @autoRoute
  list is ArmListBySubscriptionWithResourceName<
    ExpressRouteLag,
    OverrideResourceName = "ExpressRouteLag",
    Response = ExpressRouteLagListResult,
    Error = CloudError
  >;

  /**
   * Generate a letter of authorization for the requested ExpressRouteLag resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteLags")
  @action("generateLoa")
  @autoRoute
  generateLoa is ArmResourceActionSync<
    ExpressRouteLag,
    GenerateExpressRouteLagsLOARequest,
    ArmResponse<GenerateExpressRouteLagsLOAResult>,
    Error = CloudError
  >;

  /**
   * Retrieves the specified ExpressRouteLagLink resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.ExpressRouteLags.linksGet and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteLagLinks")
  @get
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}")
  linksGet is ExpressRouteLagLinkOps.ActionSync<
    ExpressRouteLag,
    void,
    Response = ArmResponse<ExpressRouteLagLink>,
    OverrideErrorType = CloudError
  >;

  /**
   * Retrieve the ExpressRouteLagLink sub-resources of the specified ExpressRouteLag resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.ExpressRouteLags.linksList and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteLagLinks")
  @list
  @get
  @action("links")
  @autoRoute
  linksList is ArmResourceActionSync<
    ExpressRouteLag,
    void,
    ArmResponse<ExpressRouteLagLinkListResult>,
    Error = CloudError
  >;

  /**
   * Retrieves the specified ExpressRouteLagMember resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.ExpressRouteLags.membersGet and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteLagMembers")
  @get
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}/members/{memberName}")
  membersGet is ExpressRouteLagMemberOps.ActionSync<
    ExpressRouteLag,
    void,
    Response = ArmResponse<ExpressRouteLagMember>,
    OverrideErrorType = CloudError
  >;

  /**
   * Retrieve the ExpressRouteLagMember sub-resources of the specified ExpressRouteLagLink resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Network.ExpressRouteLags.membersList and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ExpressRouteLagMembers")
  @list
  @get
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Network/expressRouteLags/{expressRouteLagName}/links/{linkName}/members")
  membersList(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...ResourceGroupParameter,

    /** The name of the express route LAG. */
    @path
    @minLength(1)
    @maxLength(80)
    @pattern("^[a-zA-Z0-9][a-zA-Z0-9._-]*$")
    expressRouteLagName: string,

    /** The name of the express route LAG link. */
    @path
    @minLength(1)
    @maxLength(80)
    @pattern("^[a-zA-Z0-9][a-zA-Z0-9._-]*$")
    linkName: string,
  ): ArmResponse<ExpressRouteLagMemberListResult> | CloudError;
}

@@doc(ExpressRouteLag.name, "The name of ExpressRouteLag.");
@@doc(ExpressRouteLag.properties, "ExpressRouteLag properties.");
@@doc(
  ExpressRouteLags.createOrUpdate::parameters.resource,
  "Parameters supplied to the create ExpressRouteLag operation."
);
@@doc(
  ExpressRouteLags.update::parameters.properties,
  "Parameters supplied to update ExpressRouteLag resource tags or identity."
);
@@doc(
  ExpressRouteLags.generateLoa::parameters.body,
  "Request parameters supplied to generate a letter of authorization."
);

#suppress "@azure-tools/typespec-azure-core/no-openapi" "x-ms-pageable extension is required for this manually-routed list operation; ArmResourceListByParent is not used here"
#suppress "@azure-tools/typespec-azure-core/no-openapi-client-extensions" "x-ms-pageable extension is required for this manually-routed list operation; ArmResourceListByParent is not used here"
@@extension(
  ExpressRouteLags.membersList,
  "x-ms-pageable",
  #{ nextLinkName: "nextLink" }
);
