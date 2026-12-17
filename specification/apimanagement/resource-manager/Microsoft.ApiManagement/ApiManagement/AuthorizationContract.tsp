import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./AuthorizationProviderContract.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.ApiManagement;
/**
 * Authorization contract.
 */
@parentResource(AuthorizationProviderContract)
model AuthorizationContract
  is Azure.ResourceManager.ProxyResource<AuthorizationContractProperties> {
  ...ResourceNameParameter<
    Resource = AuthorizationContract,
    KeyName = "authorizationId",
    SegmentName = "authorizations",
    NamePattern = "^[^*#&+:<>?]+$"
  >;
}

@armResourceOperations
interface AuthorizationContracts {
  /**
   * Gets the details of the authorization specified by its identifier.
   */
  get is ArmResourceRead<
    AuthorizationContract,
    Response = ArmResponse<AuthorizationContract> & {
      /**
       * Current entity state version. Should be treated as opaque and used to make conditional HTTP requests.
       */
      @header("ETag")
      eTag: string;
    }
  >;

  /**
   * Creates or updates authorization.
   */
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    AuthorizationContract,
    Parameters = {
      /**
       * ETag of the Entity. Not required when creating an entity, but required when updating an entity.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header("If-Match")
      `If-Match`?: string;
    },
    Response =
      | (ArmResponse<AuthorizationContract> & {
          /**
           * Current entity state version. Should be treated as opaque and used to make conditional HTTP requests.
           */
          @header("ETag")
          eTag: string;
        })
      | (ArmResourceCreatedSyncResponse<AuthorizationContract> & {
          /**
           * Current entity state version. Should be treated as opaque and used to make conditional HTTP requests.
           */
          @header("ETag")
          eTag: string;
        })
  >;

  /**
   * Deletes specific Authorization from the Authorization provider.
   */
  delete is ArmResourceDeleteSync<
    AuthorizationContract,
    Parameters = {
      /**
       * ETag of the Entity. ETag should match the current entity state from the header response of the GET request or it should be * for unconditional update.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header("If-Match")
      `If-Match`: string;
    }
  >;

  /**
   * Lists a collection of authorization providers defined within a authorization provider.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Authorization.listByAuthorizationProvider; renaming it would change the client API."
  listByAuthorizationProvider is ArmResourceListByParent<
    AuthorizationContract,
    Parameters = {
      /**
       * |     Field     |     Usage     |     Supported operators     |     Supported functions     |</br>|-------------|-------------|-------------|-------------|</br>| name | filter | ge, le, eq, ne, gt, lt | substringof, contains, startswith, endswith |</br>| displayName | filter | ge, le, eq, ne, gt, lt | substringof, contains, startswith, endswith |</br>
       */
      @query("$filter")
      $filter?: string;

      /**
       * Number of records to return.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $top query parameter in the operation contract."
      @minValue(1)
      @query("$top")
      $top?: int32;

      /**
       * Number of records to skip.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $skip query parameter in the operation contract."
      @minValue(0)
      @query("$skip")
      $skip?: int32;
    },
    Response = ArmResponse<AuthorizationCollection>
  >;

  /**
   * Confirm valid consent code to suppress Authorizations anti-phishing page.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: The published confirmConsentCode operation returns HTTP 200 without a response body."
  confirmConsentCode is ArmResourceActionSync<
    AuthorizationContract,
    AuthorizationConfirmConsentCodeRequestContract,
    Response = OkResponse & {
      /**
       * Current entity state version. Should be treated as opaque and used to make conditional HTTP requests.
       */
      @header("ETag")
      eTag: string;
    }
  >;

  /**
   * Gets authorization login links.
   */
  @action("getLoginLinks")
  post is ArmResourceActionSync<
    AuthorizationContract,
    AuthorizationLoginRequestContract,
    Response = ArmResponse<AuthorizationLoginResponseContract> & {
      /**
       * Current entity state version. Should be treated as opaque and used to make conditional HTTP requests.
       */
      @header("ETag")
      eTag: string;
    }
  >;
}

@@maxLength(AuthorizationContract.name, 256);
@@minLength(AuthorizationContract.name, 1);
@@doc(AuthorizationContract.name, "Identifier of the authorization.");
@@doc(
  AuthorizationContract.properties,
  "Properties of the Authorization Contract."
);
@@doc(
  AuthorizationContracts.createOrUpdate::parameters.resource,
  "Create parameters."
);
@@doc(
  AuthorizationContracts.confirmConsentCode::parameters.body,
  "Create parameters."
);
@@doc(AuthorizationContracts.post::parameters.body, "Create parameters.");
