import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@azure-tools/typespec-client-generator-core";
import "@typespec/openapi";
import "@typespec/rest";

using Azure.ClientGenerator.Core;
using Azure.ResourceManager;

namespace Microsoft.ManagedIdentity;
/**
 * Describes an identity resource.
 */
model Identity
  is Azure.ResourceManager.TrackedResource<UserAssignedIdentityProperties> {
  ...ResourceNameParameter<
    Resource = Identity,
    KeyName = "resourceName",
    SegmentName = "userAssignedIdentities",
    NamePattern = ""
  >;
}

@armResourceOperations
interface Identities {
  /**
   * Gets the identity.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<Identity, Error = CloudError>;

  /**
   * Create or update an identity in the specified subscription and resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    Identity,
    Error = CloudError
  >;

  /**
   * Update an identity in the specified subscription and resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  update is ArmCustomPatchSync<Identity, IdentityUpdate, Error = CloudError>;

  /**
   * Deletes the identity.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  delete is ArmResourceDeleteSync<Identity, Error = CloudError>;

  /**
   * Lists all the userAssignedIdentities available under the specified ResourceGroup.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByResourceGroup is ArmResourceListByParent<
    Identity,
    Response = UserAssignedIdentitiesListResult,
    Error = CloudError
  >;

  /**
   * Lists all the userAssignedIdentities available under the specified subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listBySubscription is ArmListBySubscription<
    Identity,
    Response = UserAssignedIdentitiesListResult,
    Error = CloudError
  >;
}

@@clientName(Identities.createOrUpdate::parameters.resource, "parameters");
@@clientName(Identities.update::parameters.properties, "parameters");

@@doc(Identity.name, "The name of the identity resource.");
@@doc(Identity.properties, "The properties associated with the identity.");
@@doc(
  Identities.createOrUpdate::parameters.resource,
  "Parameters to create or update the identity"
);
@@doc(
  Identities.update::parameters.properties,
  "Parameters to update the identity"
);
