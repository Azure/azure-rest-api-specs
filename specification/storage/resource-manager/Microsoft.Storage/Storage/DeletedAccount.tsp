import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Storage;
/**
 * Deleted storage account
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published DeletedAccount resource does not expose the standard ARM LIST operation."
@subscriptionResource
@parentResource(SubscriptionLocationResource)
model DeletedAccount
  is Azure.ResourceManager.ProxyResource<DeletedAccountProperties> {
  ...ResourceNameParameter<
    Resource = DeletedAccount,
    KeyName = "deletedAccountName",
    SegmentName = "deletedAccounts",
    NamePattern = ""
  >;
}

@armResourceOperations
interface DeletedAccounts {
  /**
   * Get properties of specified deleted account resource.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  get is ArmResourceRead<
    DeletedAccount,
    BaseParameters = Azure.ResourceManager.Foundations.SubscriptionBaseParameters,
    Error = ErrorResponse
  >;
}

@@maxLength(DeletedAccount.name, 24);
@@minLength(DeletedAccount.name, 3);
@@doc(DeletedAccount.name, "Name of the deleted storage account.");
@@doc(DeletedAccount.properties, "Properties of the deleted account.");
