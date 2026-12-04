import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Common;

namespace ComputeDisk;
/**
 * Properties of disk restore point
 */
model DiskRestorePoint
  is Azure.ResourceManager.ProxyResource<DiskRestorePointProperties> {
  ...ResourceNameParameter<
    Resource = DiskRestorePoint,
    KeyName = "diskRestorePointName",
    SegmentName = "diskRestorePoints",
    NamePattern = ""
  >;
}

alias VMRestorePointPath = {
  ...ApiVersionParameter;
  ...SubscriptionIdParameter;
  ...ResourceGroupParameter;
  ...Azure.ResourceManager.Legacy.Provider;

  /**
   * The name of the restore point collection that the disk restore point belongs.
   */
  @path
  @segment("restorePointCollections")
  restorePointCollectionName: string;

  /**
   * The name of the vm restore point that the disk disk restore point belongs.
   */
  @path
  @segment("restorePoints")
  vmRestorePointName: string;
};

@armResourceOperations
interface DiskRestorePointsOps
  extends Azure.ResourceManager.Legacy.LegacyOperations<
      VMRestorePointPath,
      KeysOf<{
        ...ResourceNameParameter<
          DiskRestorePoint,
          SegmentName = "diskRestorePoints",
          KeyName = "diskRestorePointName",
          NamePattern = ""
        >,
      }>,
      CloudError
    > {}

@armResourceOperations(#{ omitTags: true })
interface DiskRestorePoints {
  /**
   * Get disk restorePoint resource
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  @tag("IncrementalRestorePoints")
  @operationId("DiskRestorePoint_Get")
  get is DiskRestorePointsOps.Read<DiskRestorePoint>;

  /**
   * Lists diskRestorePoints under a vmRestorePoint.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  @tag("IncrementalRestorePoints")
  @operationId("DiskRestorePoint_ListByRestorePoint")
  @list
  listByRestorePoint is DiskRestorePointsOps.List<
    DiskRestorePoint,
    Response = ArmResponse<DiskRestorePointList>
  >;

  /** Grants access to a diskRestorePoint. */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  @tag("IncrementalRestorePoints")
  @operationId("DiskRestorePoint_GrantAccess")
  @action("beginGetAccess")
  grantAccess is DiskRestorePointsOps.ActionAsync<
    DiskRestorePoint,
    GrantAccessData,
    AccessUri
  >;

  /**
   * Revokes access to a diskRestorePoint.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "non-standard operations"
  @tag("IncrementalRestorePoints")
  @operationId("DiskRestorePoint_RevokeAccess")
  @action("endGetAccess")
  revokeAccess is DiskRestorePointsOps.ActionAsync<
    DiskRestorePoint,
    void,
    OkResponse,
    LroHeaders = ArmLroLocationHeader & Azure.Core.Foundations.RetryAfterHeader
  >;
}

@@doc(DiskRestorePoint.name, "The name of the disk restore point created.");
@@doc(
  DiskRestorePoint.properties,
  "Properties of an incremental disk restore point"
);
@@doc(
  DiskRestorePoints.grantAccess::parameters.body,
  "Access data object supplied in the body of the get disk access operation."
);
