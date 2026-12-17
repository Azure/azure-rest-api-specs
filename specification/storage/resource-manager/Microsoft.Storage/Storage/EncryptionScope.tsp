import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./StorageAccount.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Storage;
/**
 * The Encryption Scope resource.
 */
@parentResource(StorageAccount)
model EncryptionScope
  is Azure.ResourceManager.ProxyResource<EncryptionScopeProperties> {
  ...ResourceNameParameter<
    Resource = EncryptionScope,
    KeyName = "encryptionScopeName",
    SegmentName = "encryptionScopes",
    NamePattern = ""
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations
interface EncryptionScopes {
  /**
   * Returns the properties for the specified encryption scope.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  get is ArmResourceRead<EncryptionScope, Error = ErrorResponse>;

  /**
   * Synchronously creates or updates an encryption scope under the specified storage account. If an encryption scope is already created and a subsequent request is issued with different properties, the encryption scope properties will be updated per the specified request.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  put is ArmResourceCreateOrReplaceSync<EncryptionScope, Error = ErrorResponse>;

  /**
   * Update encryption scope properties as specified in the request body. Update fails if the specified encryption scope does not already exist.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @patch(#{ implicitOptionality: false })
  patch is ArmCustomPatchSync<
    EncryptionScope,
    PatchModel = EncryptionScope,
    Error = ErrorResponse
  >;

  /**
   * Lists all the encryption scopes available under the specified storage account.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  list is ArmResourceListByParent<
    EncryptionScope,
    Parameters = {
      /**
       * Optional, specifies the maximum number of encryption scopes that will be included in the list response.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $maxpagesize query parameter in the operation contract."
      @maxValue(5000)
      @minValue(1)
      @query("$maxpagesize")
      $maxpagesize?: int32;

      /**
       * Optional. When specified, only encryption scope names starting with the filter will be listed.
       */
      @query("$filter")
      $filter?: string;

      /**
       * Optional, when specified, will list encryption scopes with the specific state. Defaults to All
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing $include query parameter in the operation contract."
      @query("$include")
      $include?: ListEncryptionScopesInclude;
    },
    Error = ErrorResponse
  >;
}

@@maxLength(EncryptionScope.name, 63);
@@minLength(EncryptionScope.name, 3);
@@doc(
  EncryptionScope.name,
  "The name of the encryption scope within the specified storage account. Encryption scope names must be between 3 and 63 characters in length and use numbers, lower-case letters and dash (-) only. Every dash (-) character must be immediately preceded and followed by a letter or number."
);
@@doc(EncryptionScope.properties, "Properties of the encryption scope.");
@@doc(
  EncryptionScopes.put::parameters.resource,
  "Encryption scope properties to be used for the create or update."
);
@@doc(
  EncryptionScopes.patch::parameters.properties,
  "Encryption scope properties to be used for the update."
);
