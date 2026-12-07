import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./VirtualResource.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.SecurityInsights;
/**
 * Sentinel onboarding state
 */
model SentinelOnboardingState
  is Azure.ResourceManager.ProxyResource<SentinelOnboardingStateProperties> {
  ...ResourceNameParameter<
    Resource = SentinelOnboardingState,
    KeyName = "sentinelOnboardingStateName",
    SegmentName = "onboardingStates",
    NamePattern = ""
  >;

  /**
   * Etag of the azure resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  etag?: string;
}

@armResourceOperations
interface SentinelOnboardingStatesOps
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

        /**
         * The name of the workspace.
         */
        @segment("workspaces")
        @key
        @path
        @minLength(1)
        @maxLength(90)
        @pattern("^[A-Za-z0-9][A-Za-z0-9-]+[A-Za-z0-9]$")
        workspaceName: string,
      },
      {
        ...Extension.ExtensionProviderNamespace<SentinelOnboardingState>,
      },
      {
        ...Extension.ExtensionProviderNamespace<SentinelOnboardingState>,

        /**
         * The Sentinel onboarding state name. Supports - default
         */
        @path
        @key
        @segment("onboardingStates")
        sentinelOnboardingStateName: string,
      }
    > {}

@armResourceOperations
interface SentinelOnboardingStatesOperations
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      {
        ...ApiVersionParameter,
        ...SubscriptionIdParameter,
        ...ResourceGroupParameter,

        /** the provider namespace */
        @path
        @segment("providers")
        @key
        providerNamespace: "Microsoft.OperationalInsights",

        /**
         * The name of the workspace.
         */
        @segment("workspaces")
        @key
        @path
        @minLength(1)
        @maxLength(90)
        @pattern("^[A-Za-z0-9][A-Za-z0-9-]+[A-Za-z0-9]$")
        workspaceName: string,

        ...Azure.ResourceManager.Legacy.Provider,
      },
      {
        /**
         * The Sentinel onboarding state name. Supports - default
         */
        @path
        @key
        @segment("onboardingStates")
        sentinelOnboardingStateName: string,
      }
    > {}

@armResourceOperations
interface SentinelOnboardingStates {
  /**
   * Get Sentinel onboarding state
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  get is Extension.Read<
    OperationalInsights,
    SentinelOnboardingState,
    Error = CloudError
  >;

  /**
   * Create Sentinel onboarding state
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published PUT operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  create is SentinelOnboardingStatesOps.CreateOrUpdateSync<
    SentinelOnboardingState,
    ErrorType = CloudError,
    OptionalRequestBody = true,
    OverrideResourceName = "ExternalResourceSentinelOnboardingState"
  >;

  /**
   * Delete Sentinel onboarding state
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published DELETE operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  delete is Extension.DeleteSync<
    OperationalInsights,
    SentinelOnboardingState,
    Error = CloudError
  >;

  /**
   * Gets all Sentinel onboarding states
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This published GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.OperationalInsights/workspaces/{workspaceName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  list is SentinelOnboardingStatesOperations.ListSinglePage<
    SentinelOnboardingState,
    Response = ArmResponse<SentinelOnboardingStatesList>,
    OverrideErrorType = CloudError
  >;
}

@@doc(
  SentinelOnboardingState.name,
  "The Sentinel onboarding state name. Supports - default"
);
@@doc(
  SentinelOnboardingState.properties,
  "The Sentinel onboarding state object"
);
@@doc(
  SentinelOnboardingStates.create::parameters.resource,
  "The Sentinel onboarding state parameter"
);
