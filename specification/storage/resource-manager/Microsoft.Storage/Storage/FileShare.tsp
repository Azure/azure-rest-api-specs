import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./FileServiceProperties.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Storage;
/**
 * Properties of the file share, including Id, resource name, resource type, Etag.
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published FileShare resource does not expose the standard ARM LIST operation."
@parentResource(FileServiceProperties)
model FileShare is Azure.ResourceManager.ProxyResource<FileShareProperties> {
  ...ResourceNameParameter<
    Resource = FileShare,
    KeyName = "shareName",
    SegmentName = "shares",
    NamePattern = ""
  >;

  /**
   * Resource Etag.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  etag?: string;
}

@armResourceOperations
interface FileShares {
  /**
   * Gets properties of a specified share.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<
    FileShare,
    Parameters = {
      /**
       * Optional, used to expand the properties within share's properties. Valid values are: stats. Should be passed as a string with delimiter ','.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing FileShares.get.$expand retains the $expand query parameter for GET operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;

      /**
       * Optional, used to retrieve properties of a snapshot.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header
      `x-ms-snapshot`?: string;
    },
    Error = CloudError
  >;

  /**
   * Creates a new share under the specified account as described by request body. The share resource includes metadata and properties for that share. It does not include a list of the files contained by the share.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  create is ArmResourceCreateOrReplaceSync<
    FileShare,
    Parameters = {
      /**
       * Optional, used to expand the properties within share's properties. Valid values are: snapshots. Should be passed as a string with delimiter ','
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing FileShares.create.$expand retains the $expand query parameter for PUT operations; preserve wire compatibility."
      @query("$expand")
      $expand?: string;
    },
    Error = CloudError
  >;

  /**
   * Updates share properties as specified in request body. Properties not mentioned in the request will not be changed. Update fails if the specified share does not already exist.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchSync<
    FileShare,
    PatchModel = FileShare,
    Error = CloudError
  >;

  /**
   * Deletes specified share under its account.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  delete is ArmResourceDeleteSync<
    FileShare,
    Parameters = {
      /**
       * Optional, used to delete a snapshot.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header
      `x-ms-snapshot`?: string;

      /**
       * Optional. Valid values are: snapshots, leased-snapshots, none. The default value is snapshots. For 'snapshots', the file share is deleted including all of its file share snapshots. If the file share contains leased-snapshots, the deletion fails. For 'leased-snapshots', the file share is deleted included all of its file share snapshots (leased/unleased). For 'none', the file share is deleted if it has no share snapshots. If the file share contains any snapshots (leased or unleased), the deletion fails.
       */
      #suppress "@azure-tools/typespec-azure-resource-manager/no-query-in-point-op" "Back compat: Existing FileShares.delete.$include retains the $include query parameter for DELETE operations; preserve wire compatibility."
      @query("$include")
      $include?: string;
    },
    Error = CloudError
  >;

  /**
   * Restore a file share within a valid retention days if share soft delete is enabled
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-empty-post-response" "Back compat: A published FileShares_Restore POST response is HTTP 200 without a body."
  restore is ArmResourceActionSync<
    FileShare,
    DeletedShare,
    OkResponse,
    Error = CloudError
  >;

  /**
   * The Lease Share operation establishes and manages a lock on a share for delete operations. The lock duration can be 15 to 60 seconds, or can be infinite.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  lease is ArmResourceActionSync<
    FileShare,
    LeaseShareRequest,
    Parameters = {
      /**
       * Optional. Specify the snapshot time to lease a snapshot.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
      @header
      `x-ms-snapshot`?: string;
    },
    Error = CloudError,
    Response = ArmResponse<LeaseShareResponse> & ETagHeader,
    OptionalRequestBody = true
  >;
}

@@maxLength(FileShare.name, 63);
@@minLength(FileShare.name, 3);
@@doc(
  FileShare.name,
  "The name of the file share within the specified storage account. File share names must be between 3 and 63 characters in length and use numbers, lower-case letters and dash (-) only. Every dash (-) character must be immediately preceded and followed by a letter or number."
);
@@doc(FileShare.properties, "Properties of the file share.");
@@doc(
  FileShares.create::parameters.resource,
  "Properties of the file share to create."
);
@@doc(
  FileShares.update::parameters.properties,
  "Properties to update for the file share."
);
@@doc(FileShares.restore::parameters.body, "");
