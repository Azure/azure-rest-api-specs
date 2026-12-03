import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using TypeSpec.Rest;
using TypeSpec.Http;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

namespace Microsoft.HorizonDb;

@doc("A service-created authentication configuration returned by the authentications collection. The resource name is passwordMethod or microsoftEntra.")
@parentResource(Cluster)
model Authentication
  is Azure.ResourceManager.ProxyResource<AuthenticationProperties> {
  ...ResourceNameParameter<
    Resource = Authentication,
    KeyName = "authenticationName",
    SegmentName = "authentications",
    Type = AuthenticationName
  >;
}

@doc("The name of a service-created authentication configuration.")
union AuthenticationName {
  string,

  @doc("PostgreSQL username-and-password authentication.")
  PasswordMethod: "passwordMethod",

  @doc("Microsoft Entra authentication.")
  MicrosoftEntra: "microsoftEntra",
}

@doc("Common read-only properties of a service-created authentication configuration.")
model AuthenticationProperties {
  @doc("The state of the authentication configuration.")
  @visibility(Lifecycle.Read)
  state: AuthenticationState;

  @doc("The provisioning state of the authentication configuration.")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

@doc("Indicates if authentication state is enabled or not.")
union AuthenticationState {
  string,

  @doc("Is enabled")
  Enabled: "Enabled",

  @doc("Is disabled")
  Disabled: "Disabled",
}

@doc("Operations for the service-created authentication methods of a HorizonDB cluster.")
@armResourceOperations
interface Authentications {
  @doc("Lists the two service-created authentication configurations for the cluster: passwordMethod and microsoftEntra.")
  list is ArmResourceListByParent<Authentication>;
}
