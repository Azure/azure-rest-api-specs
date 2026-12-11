import "@azure-tools/typespec-azure-core";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";

using TypeSpec.Rest;
using TypeSpec.Versioning;
using TypeSpec.Http;
using Azure.ResourceManager;
using TypeSpec.OpenAPI;

namespace Microsoft.Authorization;

alias PolicyDefinitionListOps = Azure.ResourceManager.Legacy.ExtensionOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;

    /** the provider namespace */
    @path
    @segment("providers")
    @key
    providerNamespace: "Microsoft.Authorization";
  },
  {},
  {}
>;

alias PolicyDefinitionTenantListOps = Azure.ResourceManager.Legacy.ExtensionOperations<
  {
    ...ApiVersionParameter;

    /** the provider namespace */
    @path
    @segment("providers")
    @key
    providerNamespace: "Microsoft.Authorization";
  },
  {},
  {}
>;

alias PolicyDefinitionManagementGroupListOps = Azure.ResourceManager.Legacy.ExtensionOperations<
  {
    /** the provider namespace */
    @path
    @segment("providers")
    @key
    providerNamespace: "Microsoft.Management";

    ...CommonTypes.ManagementGroupNameParameter;
    ...ApiVersionParameter;
  },
  {
    ...Extension.ExtensionProviderNamespace<PolicySetDefinitionVersion>;
  },
  {
    ...Extension.ExtensionProviderNamespace<PolicySetDefinitionVersion>;
  }
>;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "For backward compatibility"
interface PolicyDefinitionVersionsOperationGroup {
  /**
   * This operation lists all the built-in policy definition versions for all built-in policy definitions.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published POST operation Microsoft.Authorization.PolicyDefinitionVersionsOperationGroup.listAllBuiltins and its existing wire contract while ARM operation registration is migrated."
  @summary("Lists all built-in policy definition versions.")
  @post
  @segment("listPolicyDefinitionVersions")
  listAllBuiltins is PolicyDefinitionTenantListOps.ListSinglePage<PolicyDefinitionVersion>;

  /**
   * This operation lists all the policy definition versions for all policy definitions at the management group scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published POST operation Microsoft.Authorization.PolicyDefinitionVersionsOperationGroup.listAllAtManagementGroup and its existing wire contract while ARM operation registration is migrated."
  @summary("Lists all policy definition versions at management group scope.")
  @post
  @segment("listPolicyDefinitionVersions")
  listAllAtManagementGroup is PolicyDefinitionManagementGroupListOps.ListSinglePage<PolicyDefinitionVersion>;

  /**
   * This operation lists all the policy definition versions for all policy definitions within a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published POST operation Microsoft.Authorization.PolicyDefinitionVersionsOperationGroup.listAll and its existing wire contract while ARM operation registration is migrated."
  @summary("Lists all policy definition versions within a subscription.")
  @post
  @segment("listPolicyDefinitionVersions")
  listAll is PolicyDefinitionListOps.ListSinglePage<PolicyDefinitionVersion>;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "For backward compatibility"
interface PolicySetDefinitionVersionsOperationGroup {
  /**
   * This operation lists all the built-in policy set definition versions for all built-in policy set definitions.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published POST operation Microsoft.Authorization.PolicySetDefinitionVersionsOperationGroup.listAllBuiltins and its existing wire contract while ARM operation registration is migrated."
  @summary("Lists all built-in policy set definition versions.")
  @post
  @segment("listPolicySetDefinitionVersions")
  listAllBuiltins is PolicyDefinitionTenantListOps.ListSinglePage<PolicySetDefinitionVersion>;

  /**
   * This operation lists all the policy set definition versions for all policy set definitions at the management group scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published POST operation Microsoft.Authorization.PolicySetDefinitionVersionsOperationGroup.listAllAtManagementGroup and its existing wire contract while ARM operation registration is migrated."
  @summary("Lists all policy set definition versions at management group scope.")
  @post
  @segment("listPolicySetDefinitionVersions")
  listAllAtManagementGroup is PolicyDefinitionManagementGroupListOps.ListSinglePage<PolicySetDefinitionVersion>;

  /**
   * This operation lists all the policy set definition versions for all policy set definitions within a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published POST operation Microsoft.Authorization.PolicySetDefinitionVersionsOperationGroup.listAll and its existing wire contract while ARM operation registration is migrated."
  @summary("Lists all policy set definition versions within a subscription.")
  @post
  @segment("listPolicySetDefinitionVersions")
  listAll is PolicyDefinitionListOps.ListSinglePage<PolicySetDefinitionVersion>;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "For backward compatibility"
interface PolicyTokensOperationGroup {
  /**
   * This operation acquires a policy token in the given subscription for the given request body.
   */
  @summary("Acquires a policy token.")
  @autoRoute
  @action("acquirePolicyToken")
  acquire is ArmProviderActionSync<
    Request = PolicyTokenRequest,
    Response = PolicyTokenResponse,
    Scope = SubscriptionActionScope
  >;

  /**
   * This operation acquires a policy token in the given management group for the given request body.
   */
  @summary("Acquires a policy token at management group level.")
  @autoRoute
  @post
  @action("acquirePolicyToken")
  @armResourceCollectionAction
  acquireAtManagementGroup(
    /** the provider namespace */
    @path
    @segment("providers")
    @key
    providerNamespace: "Microsoft.Management",

    ...CommonTypes.ManagementGroupNameParameter,
    ...ProviderNamespace<PolicyTokenRequest>,
    ...ApiVersionParameter,

    /** The policy token properties. */
    @body parameters: PolicyTokenRequest,
  ): PolicyTokenResponse | ErrorResponse;

  /**
   * This operation acquires a policy token in the given resource group for the given request body.
   */
  @added(Versions.v2026_07_01)
  @summary("Acquires a policy token at resource group level.")
  @autoRoute
  @post
  @action("acquirePolicyToken")
  @armResourceCollectionAction
  acquireAtResourceGroup(
    ...ApiVersionParameter,
    ...SubscriptionIdParameter,
    ...CommonTypes.ResourceGroupNameParameter,
    ...ProviderNamespace<PolicyTokenRequest>,

    /** The policy token properties. */
    @body parameters: PolicyTokenRequest,
  ): PolicyTokenResponse | ErrorResponse;
}
