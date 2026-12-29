import "@typespec/rest";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;

namespace Microsoft.HorizonDb;

@doc("The name of the PostgreSQL username-and-password authentication method.")
union PasswordAuthenticationName {
  string,

  @doc("PostgreSQL username-and-password authentication.")
  PasswordMethod: "passwordMethod",
}

#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published PasswordAuthentication resource does not expose the standard ARM LIST operation."
@doc("The service-created PostgreSQL username-and-password authentication method for a HorizonDB cluster. This resource configures the authentication mechanism, including its enabled state and administrator login credentials; it is not a password-only resource.")
@singleton("passwordMethod")
@parentResource(Cluster)
model PasswordAuthentication
  is Azure.ResourceManager.ProxyResource<PasswordAuthenticationProperties> {
  ...ResourceNameParameter<
    Resource = PasswordAuthentication,
    KeyName = "authenticationName",
    SegmentName = "authentications",
    Type = PasswordAuthenticationName
  >;
}

@doc("Properties of the service-created PostgreSQL username-and-password authentication method.")
model PasswordAuthenticationProperties {
  @doc("The state of PostgreSQL username-and-password authentication.")
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  state: AuthenticationState;

  @doc("The PostgreSQL administrator login name. This value is returned in responses after it is set. After it is set, renaming is not supported. Setting the login requires password authentication state to be Enabled in the same request.")
  @minLength(1)
  @maxLength(63)
  @visibility(Lifecycle.Create, Lifecycle.Read)
  administratorLogin?: string;

  @doc("The PostgreSQL administrator password. Setting the password requires password authentication state to be Enabled in the same request.")
  @secret
  @minLength(8)
  @maxLength(128)
  @visibility(Lifecycle.Create, Lifecycle.Update)
  administratorLoginPassword?: string;

  @doc("The provisioning state of the PostgreSQL username-and-password authentication method.")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

@doc("Properties for updating PostgreSQL username-and-password authentication. Omitted properties preserve their current values. This API version supports enabling or disabling the authentication method, and resetting its password. Supported changes can be combined.")
model PasswordAuthenticationPropertiesForPatchUpdate {
  @doc("The target password-authentication state. Enabled can be combined with administratorLoginPassword to re-enable password authentication and reset the password for a cluster that already has an administrator. Disabling password authentication does not remove or modify existing database users or roles. Disabled cannot be combined with administratorLoginPassword.")
  @visibility(Lifecycle.Update)
  state?: AuthenticationState;

  @doc("The PostgreSQL administrator password. Supplying this property resets the configured administrator's password. When password authentication is currently disabled for a cluster that already has an administrator, this property can be combined with state Enabled to re-enable password authentication and reset the password.")
  @secret
  @minLength(8)
  @maxLength(128)
  @visibility(Lifecycle.Update)
  administratorLoginPassword?: string;
}

@doc("A sparse update request for PostgreSQL username-and-password authentication.")
model PasswordAuthenticationForPatchUpdate {
  @doc("The PostgreSQL username-and-password authentication properties to update.")
  properties?: PasswordAuthenticationPropertiesForPatchUpdate;
}

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "Authentication method instances are service-created with the cluster and cannot be deleted independently."
@doc("Operations for the service-created PostgreSQL username-and-password authentication method of a HorizonDB cluster.")
@armResourceOperations
interface PasswordAuthentications {
  @doc("Gets the service-created PostgreSQL username-and-password authentication method.")
  @autoRoute
  @get
  get is ArmResourceRead<PasswordAuthentication>;

  #suppress "@azure-tools/typespec-azure-resource-manager/use-resource-path-for-put" "Back compat: Preserve the existing authentications/passwordMethod singleton PUT path; changing the fixed resource name to default would change the authentication resource identity."
  @doc("Creates or replaces the service-created PostgreSQL username-and-password authentication method.")
  @Azure.Core.useFinalStateVia("azure-async-operation")
  createOrReplace is ArmResourceCreateOrReplaceAsync<
    PasswordAuthentication,
    LroHeaders = HorizonDbResourceLroHeaders<PasswordAuthentication>,
    Response =
      | HorizonDbResourceUpdatedLroResponse<PasswordAuthentication>
      | ArmResourceCreatedResponse<
          PasswordAuthentication,
          HorizonDbResourceLroHeaders<PasswordAuthentication>
        >
  >;

  @doc("Updates the service-created PostgreSQL username-and-password authentication method. The request is sparse and omitted properties preserve their current values. This API version supports enabling the method, disabling the method, and resetting its password. For a cluster that already has an administrator but currently has password authentication disabled, state Enabled and administratorLoginPassword can be supplied together to re-enable password authentication and reset the password. Disabling cannot include credentials and does not remove or modify existing database users or roles. Administrator rename is not supported in this API version.")
  @autoRoute
  @Azure.Core.useFinalStateVia("azure-async-operation")
  update is ArmCustomPatchAsync<
    PasswordAuthentication,
    PasswordAuthenticationForPatchUpdate,
    LroHeaders = ArmCombinedLroHeaders<FinalResult = PasswordAuthentication> &
      Azure.Core.Foundations.RetryAfterHeader
  >;
}
