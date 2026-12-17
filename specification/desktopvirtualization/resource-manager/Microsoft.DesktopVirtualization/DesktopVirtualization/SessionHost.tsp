import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@azure-tools/typespec-client-generator-core";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./HostPool.tsp";

using TypeSpec.Rest;
using Azure.ClientGenerator.Core;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.Versioning;
using TypeSpec.OpenAPI;

namespace Microsoft.DesktopVirtualization;
/**
 * Represents a SessionHost definition.
 */
@parentResource(HostPool)
model SessionHost
  is Azure.ResourceManager.ProxyResource<SessionHostProperties> {
  ...ResourceNameParameter<
    Resource = SessionHost,
    KeyName = "sessionHostName",
    SegmentName = "sessionHosts",
    NamePattern = "^[A-Za-z0-9@.\\-_ ]*$"
  >;
}

@armResourceOperations
interface SessionHosts {
  /**
   * Get a session host.
   */
  get is ArmResourceRead<SessionHost>;

  /**
   * Update a session host.
   */
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchSyncWithOptionalBody<
    SessionHost,
    SessionHostPatch,
    Parameters = {
      /**
       * Force flag to update assign, unassign or reassign personal desktop.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing SessionHosts.update.force retains the force query parameter for PATCH operations; preserve wire compatibility."
      @query("force")
      force?: boolean;
    }
  >;

  /**
   * Remove a SessionHost.
   */
  delete is ArmResourceDeleteSync<
    SessionHost,
    Parameters = {
      /**
       * Force flag to force sessionHost deletion even when userSession exists.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing SessionHosts.delete.force retains the force query parameter for DELETE operations; preserve wire compatibility."
      @query("force")
      force?: boolean;
    }
  >;

  /**
   * List sessionHosts.
   */
  list is ArmResourceListByParent<
    SessionHost,
    Parameters = {
      /**
       * Number of items per page.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing pageSize query parameter in the operation contract."
      @query("pageSize")
      pageSize?: int32;

      /**
       * Indicates whether the collection is descending.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing isDescending query parameter in the operation contract."
      @query("isDescending")
      isDescending?: boolean;

      /**
       * Initial number of items to skip.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing initialSkip query parameter in the operation contract."
      @query("initialSkip")
      initialSkip?: int32;

      /**
       * The path to the VM.
       * @Introduced in 2026-01-01-preview
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-collection" "Back compat: Preserve the existing vmPath query parameter in the operation contract."
      @added(Versions.vLatestPreview)
      @query("vmPath")
      @maxLength(1092)
      @minLength(3)
      vmPath?: Azure.Core.armResourceIdentifier<[
        {
          type: "Microsoft.Compute/virtualMachines";
        }
      ]>;
    },
    Response = SessionHostList
  >;

  /**
   * create or update a sessionHost.
   * @Introduced in 2026-01-01-preview
   */
  @added(Versions.vLatestPreview)
  create is ArmResourceCreateOrReplaceSync<SessionHost>;

  /**
   * Retry provisioning on a SessionHost.
   * @Introduced in version 2023-11-01-preview
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published SessionHosts_RetryProvisioning POST response is HTTP 200 without a body."
  @added(Versions.vLatestPreview)
  retryProvisioning is ArmResourceActionSync<SessionHost, void, OkResponse>;

  /**
   * Operation to list the scoped RegistrationTokens associated with the SessionHost.
   * @Introduced in 2026-01-01-preview
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method SessionHosts.listSingleSessionHostRegistrationTokens; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  @operationId("SessionHosts_ListSingleRegistrationTokens")
  @added(Versions.vLatestPreview)
  @list
  listSingleSessionHostRegistrationTokens is ArmResourceActionSync<
    SessionHost,
    ScopedRegistrationTokenProperties,
    RegistrationTokenList
  >;
}

@@maxLength(SessionHost.name, 48);
@@minLength(SessionHost.name, 3);
@@doc(
  SessionHost.name,
  "The name of the session host within the specified host pool"
);
@@doc(SessionHost.properties, "Detailed properties for SessionHost");
@@clientName(SessionHosts.update::parameters.body, "sessionHost");
