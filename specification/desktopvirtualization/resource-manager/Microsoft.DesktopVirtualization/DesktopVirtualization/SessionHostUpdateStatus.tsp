import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./SessionHostManagement.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.Versioning;

namespace Microsoft.DesktopVirtualization;

/**
 * Schema for SessionHostManagementUpdateStatus properties.
 * @Introduced in 2024-04-08-preview
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "Composition over inheritance"
@parentResource(SessionHostManagement)
@singleton("default")
@added(Versions.vLatestPreview)
model SessionHostManagementUpdateStatus {
  /** Fully qualified ID for the async operation. */
  id?: Azure.Core.armResourceIdentifier;

  /** Name of the async operation. */
  name?: string;

  /** Percent of the operation that is complete. */
  @minValue(0)
  @maxValue(100)
  percentComplete?: float64;

  /** The start time of the operation. */
  startTime?: utcDateTime;

  /** The end time of the operation. */
  endTime?: utcDateTime;

  /** If present, details of the operation error. */
  error?: Azure.ResourceManager.CommonTypes.ErrorDetail;

  ...StatusProperty;
  ...UpdateStatusProperty;
}
/**
 * @Introduced in 2023-11-01-preview
 */
@added(Versions.vLatestPreview)
@armResourceOperations
interface SessionHostManagementUpdateStatuses {
  /**
   * Get a SessionHostManagementUpdateStatus.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "casing issue"
  @OpenAPI.operationId("SessionHostManagementsUpdateStatus_Get")
  @get
  @action("sessionHostUpdateStatuses/default")
  get is ArmResourceRead<SessionHostManagementUpdateStatus>;
}
