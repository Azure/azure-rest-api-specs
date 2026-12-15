import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./ServicesDescription.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.HealthcareApis;
// FIXME: PrivateEndpointConnectionDescription has no properties property
/**
 * The Private Endpoint Connection resource.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-resource-manager/no-empty-model" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@parentResource(ServicesDescription)
model PrivateEndpointConnectionDescription
  is Azure.ResourceManager.ProxyResource<PrivateEndpointConnectionProperties> {
  ...ResourceNameParameter<
    Resource = PrivateEndpointConnectionDescription,
    KeyName = "privateEndpointConnectionName",
    SegmentName = "privateEndpointConnections",
    NamePattern = ""
  >;
}

alias PrivateEndpointConnectionDescriptionOps = Azure.ResourceManager.Legacy.LegacyOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;
    ...Azure.ResourceManager.Legacy.Provider;

    /** The name of the service instance. */
    @path
    @segment("services")
    @key
    @minLength(3)
    @maxLength(24)
    resourceName: string;
  },
  {
    /** The name of the private endpoint connection associated with the Azure resource */
    @path
    @segment("privateEndpointConnections")
    @key
    privateEndpointConnectionName: string;
  },
  ErrorDetails
>;

@armResourceOperations(#{ omitTags: true })
interface PrivateEndpointConnectionDescriptions {
  /**
   * Gets the specified private endpoint connection associated with the service.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorDetails for its error response."
  @tag("PrivateEndpointConnections")
  get is PrivateEndpointConnectionDescriptionOps.Read<PrivateEndpointConnectionDescription>;

  /**
   * Update the state of the specified private endpoint connection associated with the service.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorDetails for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing PUT request payload for backward compatibility."
  @tag("PrivateEndpointConnections")
  createOrUpdate is PrivateEndpointConnectionDescriptionOps.CreateOrUpdateAsync<
    PrivateEndpointConnectionDescription,
    Request = PrivateEndpointConnection,
    Response = ArmResourceUpdatedResponse<PrivateEndpointConnectionDescription> &
      ArmLroLocationHeader<FinalResult = PrivateEndpointConnectionDescription> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * Deletes a private endpoint connection.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorDetails for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("PrivateEndpointConnections")
  delete is PrivateEndpointConnectionDescriptionOps.DeleteWithoutOkAsync<
    PrivateEndpointConnectionDescription,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse
  >;

  /**
   * Lists all private endpoint connections for a service.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorDetails for its error response."
  @list
  @tag("PrivateEndpointConnections")
  listByService is PrivateEndpointConnectionDescriptionOps.List<
    PrivateEndpointConnectionDescription,
    Response = ArmResponse<PrivateEndpointConnectionListResultDescription>
  >;
}
alias WorkspacePrivateEndpointConnectionOps = Azure.ResourceManager.Legacy.LegacyOperations<
  {
    ...ApiVersionParameter;
    ...SubscriptionIdParameter;
    ...ResourceGroupParameter;
    ...Azure.ResourceManager.Legacy.Provider;

    /** The name of workspace resource. */
    @path
    @segment("workspaces")
    @key
    @minLength(3)
    @maxLength(24)
    workspaceName: string;
  },
  {
    /** The name of the private endpoint connection associated with the Azure resource */
    @path
    @segment("privateEndpointConnections")
    @key
    privateEndpointConnectionName: string;
  },
  ErrorDetails
>;

@armResourceOperations
interface WorkspacePrivateEndpointConnections {
  /**
   * Gets the specified private endpoint connection associated with the workspace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorDetails for its error response."
  get is WorkspacePrivateEndpointConnectionOps.Read<PrivateEndpointConnectionDescription>;

  /**
   * Update the state of the specified private endpoint connection associated with the workspace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorDetails for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  createOrUpdate is WorkspacePrivateEndpointConnectionOps.CreateOrUpdateAsync<
    PrivateEndpointConnectionDescription,
    Response = ArmResourceUpdatedResponse<PrivateEndpointConnectionDescription> &
      ArmLroLocationHeader<FinalResult = PrivateEndpointConnectionDescription> &
      Azure.Core.Foundations.RetryAfterHeader
  >;

  /**
   * Deletes a private endpoint connection.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorDetails for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  delete is WorkspacePrivateEndpointConnectionOps.DeleteWithoutOkAsync<
    PrivateEndpointConnectionDescription,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse
      | ArmDeletedNoContentResponse
  >;

  /**
   * Lists all private endpoint connections for a workspace.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorDetails for its error response."
  listByWorkspace is WorkspacePrivateEndpointConnectionOps.List<
    PrivateEndpointConnectionDescription,
    Response = ArmResponse<PrivateEndpointConnectionListResultDescription>
  >;
}

@@doc(
  PrivateEndpointConnectionDescription.name,
  "The name of the private endpoint connection associated with the Azure resource"
);
@@doc(
  PrivateEndpointConnectionDescriptions.createOrUpdate::parameters.resource,
  "The private endpoint connection properties."
);
@@doc(
  WorkspacePrivateEndpointConnections.createOrUpdate::parameters.resource,
  "The private endpoint connection properties."
);
