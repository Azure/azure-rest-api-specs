import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.Core;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.KubernetesConfiguration;
/**
 * The Extension object.
 */
model Extension is Azure.ResourceManager.ProxyResource<ExtensionProperties> {
  ...ResourceNameParameter<
    Resource = Extension,
    KeyName = "extensionName",
    SegmentName = "extensions",
    NamePattern = ""
  >;

  /**
   * Identity of the Extension resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  identity?: Azure.ResourceManager.CommonTypes.Identity;

  /**
   * The fully qualified resource ID of the resource that manages this resource. Indicates if this resource is managed by another Azure resource. If this is present, complete mode deployment will not delete the resource if it is removed from the template since it is managed by another resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "This field is allowed at the top-level as per the ARM resource specification."
  @visibility(Lifecycle.Read, Lifecycle.Create)
  @added(Versions.v2025_03_01)
  managedBy?: armResourceIdentifier;

  ...Azure.ResourceManager.ResourcePlanProperty;
}

alias ExtensionOps = Azure.ResourceManager.Legacy.ExtensionOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    /**
     * The Kubernetes cluster RP - i.e. Microsoft.ContainerService, Microsoft.Kubernetes, Microsoft.HybridContainerService.
     */
    @path
    @segment("providers")
    @key
    clusterRp: string;

    /**
     * The Kubernetes cluster resource name - i.e. managedClusters, connectedClusters, provisionedClusters, appliances.
     */
    @key
    @path
    @pattern("^[a-zA-Z]*$")
    clusterResourceName: string;

    /**
     * The name of the kubernetes cluster.
     */
    @key
    @path
    @pattern("^.*")
    clusterName: string;
  },
  {
    ...Azure.ResourceManager.Extension.ExtensionProviderNamespace<Extension>;
    ...ParentKeysOf<Extension>;
  },
  {
    ...Azure.ResourceManager.Extension.ExtensionProviderNamespace<Extension>;
    ...KeysOf<Extension>;
  }
>;

alias ExtensionBuildingOps = Azure.ResourceManager.Legacy.RoutedOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;

    /**
     * The Kubernetes cluster RP - i.e. Microsoft.ContainerService, Microsoft.Kubernetes, Microsoft.HybridContainerService.
     */
    @path
    @segment("providers")
    @key
    clusterRp: string;

    /**
     * The Kubernetes cluster resource name - i.e. managedClusters, connectedClusters, provisionedClusters, appliances.
     */
    @key
    @path
    @pattern("^[a-zA-Z]*$")
    clusterResourceName: string;

    /**
     * The name of the kubernetes cluster.
     */
    @pattern("^.*")
    @key
    @path
    clusterName: string;

    ...KeysOf<Extension>;
  },
  {
    #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
    @path
    @segment("operations")
    @key
    operationId: string;
  },
  ResourceRoute = #{
    route: "/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/{clusterRp}/{clusterResourceName}/{clusterName}/providers/Microsoft.KubernetesConfiguration/extensions",
  }
>;

@armResourceOperations(#{ allowStaticRoutes: true, omitTags: true })
interface Extensions {
  /**
   * Gets Kubernetes Cluster Extension.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/{clusterRp}/{clusterResourceName}/{clusterName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Extensions")
  @tag("ClusterExtensions")
  get is ExtensionOps.Read<Extension>;

  /**
   * Create a new Kubernetes Cluster Extension.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing PUT operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/{clusterRp}/{clusterResourceName}/{clusterName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Extensions")
  @tag("ClusterExtensions")
  create is ExtensionOps.CreateOrUpdateAsync<Extension>;

  /**
   * Patch an existing Kubernetes Cluster Extension.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing PATCH operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/{clusterRp}/{clusterResourceName}/{clusterName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/no-response-body" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Extensions")
  @tag("ClusterExtensions")
  @patch(#{ implicitOptionality: false })
  update is ExtensionOps.CustomPatchAsync<
    Extension,
    PatchModel = PatchExtension,
    Parameters = {},
    Response =
      | ArmResponse<Extension>
      | (ArmAcceptedLroResponse<LroHeaders = ArmAsyncOperationHeader<FinalResult = Extension> &
          Azure.Core.Foundations.RetryAfterHeader> & {
          @bodyRoot
          _: Extension;
        })
  >;

  /**
   * Delete a Kubernetes Cluster Extension. This will cause the Agent to Uninstall the extension from the cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing DELETE operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/{clusterRp}/{clusterResourceName}/{clusterName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  #suppress "@azure-tools/typespec-azure-resource-manager/lro-location-header" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("Extensions")
  @tag("ClusterExtensions")
  delete is ExtensionOps.DeleteWithoutOkAsync<
    Extension,
    Parameters = {
      /**
       * Delete the extension resource in Azure - not the normal asynchronous delete.
       */
      @query("forceDelete")
      forceDelete?: boolean;
    },
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse<ArmAsyncOperationHeader &
          Azure.Core.Foundations.RetryAfterHeader>
      | ArmDeletedNoContentResponse
  >;

  /**
   * List all Extensions in the cluster.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/{clusterRp}/{clusterResourceName}/{clusterName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Extensions")
  @tag("ClusterExtensions")
  list is ExtensionOps.List<Extension, Response = ArmResponse<ExtensionsList>>;

  /**
   * Get Async Operation status
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-scope-for-extension-routing" "Back compat: This existing GET operation uses /subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/{clusterRp}/{clusterResourceName}/{clusterName} as its parent scope; preserve the existing route and SDK parameters instead of replacing them with a generic scope."
  @tag("Extension Operation Status")
  @get
  @route("/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/{clusterRp}/{clusterResourceName}/{clusterName}/providers/Microsoft.KubernetesConfiguration/extensions/{extensionName}/operations/{operationId}")
  operationStatusGet is ExtensionBuildingOps.ActionSync<
    Extension,
    void,
    ArmResponse<OperationStatusResult>
  >;
}

@@doc(Extension.name, "Name of the Extension.");
@@doc(Extension.properties, "Properties of an Extension resource");
@@doc(
  Extensions.create::parameters.resource,
  "Properties necessary to Create an Extension."
);
@@doc(
  Extensions.update::parameters.properties,
  "Properties to Patch in an existing Extension."
);
