import "@typespec/rest";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;

namespace Microsoft.HorizonDb;

@doc("The name of the Microsoft Entra authentication method.")
union MicrosoftEntraAuthenticationName {
  string,

  @doc("Microsoft Entra authentication.")
  MicrosoftEntra: "microsoftEntra",
}

#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published MicrosoftEntraAuthentication resource does not expose the standard ARM LIST operation."
@doc("The service-created Microsoft Entra authentication method for a HorizonDB cluster.")
@singleton("microsoftEntra")
@parentResource(Cluster)
model MicrosoftEntraAuthentication
  is Azure.ResourceManager.ProxyResource<MicrosoftEntraAuthenticationProperties> {
  ...ResourceNameParameter<
    Resource = MicrosoftEntraAuthentication,
    KeyName = "authenticationName",
    SegmentName = "authentications",
    Type = MicrosoftEntraAuthenticationName
  >;
}

@doc("Properties of the service-created Microsoft Entra authentication method.")
model MicrosoftEntraAuthenticationProperties {
  @doc("The state of Microsoft Entra authentication.")
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  state: AuthenticationState;

  @doc("The provisioning state of the Microsoft Entra authentication method.")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

@doc("Properties for updating Microsoft Entra authentication. State Enabled enables the feature and State Disabled disables it. Disabling Microsoft Entra authentication does not remove or modify database roles or users previously created through the MicrosoftEntraAdministrators control-plane API or directly through pgaadauth extension functions.")
model MicrosoftEntraAuthenticationPropertiesForPatchUpdate {
  @doc("The target Microsoft Entra authentication state. Omission preserves the current state.")
  @visibility(Lifecycle.Update)
  state?: AuthenticationState;
}

@doc("A sparse update request for Microsoft Entra authentication.")
model MicrosoftEntraAuthenticationForPatchUpdate {
  @doc("The Microsoft Entra authentication properties to update.")
  properties?: MicrosoftEntraAuthenticationPropertiesForPatchUpdate;
}

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "Authentication method instances are service-created with the cluster and cannot be deleted independently."
#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-list-operation" "The shared authentications collection list operation is defined by Authentications.list and returns both constrained resource instances."
@doc("Operations for the service-created Microsoft Entra authentication method of a HorizonDB cluster.")
@armResourceOperations
interface MicrosoftEntraAuthentications {
  @doc("Gets the service-created Microsoft Entra authentication method.")
  @autoRoute
  @get
  get is ArmResourceRead<MicrosoftEntraAuthentication>;

  #suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: Preserve the existing authentications/microsoftEntra singleton PUT path; changing the fixed resource name to default would change the authentication resource identity."
  @doc("Creates or replaces the service-created Microsoft Entra authentication method. State Enabled enables the feature and State Disabled disables it; no additional properties are required. Repeating the same request is idempotent. Disabling the feature does not remove or modify database roles or users previously created through the MicrosoftEntraAdministrators control-plane API or directly through pgaadauth extension functions.")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  createOrReplace is ArmResourceCreateOrReplaceAsync<
    MicrosoftEntraAuthentication,
    LroHeaders = HorizonDbResourceLroHeaders<MicrosoftEntraAuthentication>,
    Response =
      | HorizonDbResourceUpdatedLroResponse<MicrosoftEntraAuthentication>
      | ArmResourceCreatedResponse<
          MicrosoftEntraAuthentication,
          HorizonDbResourceLroHeaders<MicrosoftEntraAuthentication>
        >
  >;

  @doc("Updates the service-created Microsoft Entra authentication method. State Enabled enables the feature and State Disabled disables it; no additional properties are required. Disabling the feature does not remove or modify database roles or users previously created through the MicrosoftEntraAdministrators control-plane API or directly through pgaadauth extension functions.")
  @autoRoute
  @Azure.Core.useFinalStateVia("azure-async-operation")
  update is ArmCustomPatchAsync<
    MicrosoftEntraAuthentication,
    MicrosoftEntraAuthenticationForPatchUpdate,
    LroHeaders = ArmCombinedLroHeaders<FinalResult = MicrosoftEntraAuthentication> &
      Azure.Core.Foundations.RetryAfterHeader
  >;
}
