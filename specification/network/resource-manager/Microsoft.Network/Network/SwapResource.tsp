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
 * SwapResource to represent slot type on the specified cloud service.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published SwapResource resource does not expose the standard ARM LIST operation."
@featureFile(Features.virtualNetwork)
model SwapResource
  is ProxyResourceWithReadOnlyIDInstance<SwapResourceProperties> {
  /**
   * The name of the resource.
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-name-pattern" "The generic resource marker exposes this legacy resource name without a pattern."
  @visibility(Lifecycle.Read)
  @path
  @key("singletonResource")
  @segment("cloudServiceSlots")
  name: string;
}

@@doc(SwapResource.name, "Resource name.");

alias SingletonResourceAlias = {
  /**
   * The name of the singleton resource.
   */
  @path
  @segment("cloudServiceSlots")
  @key
  singletonResource: SingletonResource;
};

alias CloudServiceOps = Legacy.ExtensionOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;

    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    @path
    @segment("resourceGroups")
    groupName: string;

    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    @path
    @segment("providers")
    providerName: "microsoft.Compute";

    /** The name of the cloud service. */
    @path
    @segment("cloudServices")
    @key
    resourceName: string;
  },
  {
    ...Extension.ExtensionProviderNamespace<SwapResource>;
    ...ParentKeysOf<SwapResource>;
  },
  {
    ...Extension.ExtensionProviderNamespace<SwapResource>;
    ...SingletonResourceAlias;
  }
>;

alias SwapResourceListOps = Legacy.ExtensionOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;

    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    @path
    @segment("resourceGroups")
    groupName: string;

    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    @path
    @segment("providers")
    providerName: "microsoft.Compute";

    /** The name of the cloud service. */
    @path
    @segment("cloudServices")
    @key
    resourceName: string;
  },
  {
    ...Extension.ExtensionProviderNamespace<SwapResource>;
  },
  {
    ...Extension.ExtensionProviderNamespace<SwapResource>;
  }
>;

@featureFile(Features.virtualNetwork)
@armResourceOperations(#{ omitTags: true })
interface SwapResources {
  /**
   * Gets the SwapResource which identifies the slot type for the specified cloud service. The slot type on a cloud service can either be Staging or Production
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-path-standard-name" "Back compat: The published VipSwap_Get path uses the resource-group parameter {groupName}."
  @tag("VipSwap")
  get is CloudServiceOps.Read<SwapResource, ErrorType = CloudError>;

  /**
   * Performs vip swap operation on swappable cloud services.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-path-standard-name" "Back compat: The published VipSwap_Create path uses the resource-group parameter {groupName}."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("VipSwap")
  create is CloudServiceOps.CreateOrUpdateAsync<
    SwapResource,
    Response =
      | {
          @body body: void;
        }
      | ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = void> &
          Azure.Core.Foundations.RetryAfterHeader>,
    ErrorType = CloudError
  >;

  /**
   * Gets the list of SwapResource which identifies the slot type for the specified cloud service. The slot type on a cloud service can either be Staging or Production
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-resource-path" "Back compat: Published ARM operation path predates standard resource path rules."
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-path-standard-name" "Back compat: The published VipSwap_List path uses the resource-group parameter {groupName}."
  @tag("VipSwap")
  @action("cloudServiceSlots")
  @get
  list is SwapResourceListOps.ActionSync<
    SwapResource,
    void,
    ArmResponse<SwapResourceListResult>,
    ErrorType = CloudError
  >;
}

@@doc(SwapResource.name, "");
@@doc(SwapResource.properties, "Swap resource properties");
@@doc(
  SwapResources.create::parameters.resource,
  "SwapResource object where slot type should be the target slot after vip swap for the specified cloud service."
);
