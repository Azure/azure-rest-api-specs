/*
  Definitions of elements defined for Batch processor.
*/

using TypeSpec.Versioning;

namespace Microsoft.Monitor;

@doc("Batch processor.")
model BatchProcessor {
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  @doc("Size of the batch.")
  @minValue(10)
  @maxValue(100000)
  batchSize?: int32 = 8192;

  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  @doc("Timeout in milliseconds.")
  @minValue(10)
  @maxValue(60000)
  @renamedFrom(Microsoft.Monitor.Versions.v2025_03_01_preview, "timeout")
  @removed(Microsoft.Monitor.Versions.v2025_03_01_preview)
  timeoutv20241001preview?: int32 = 200;

  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "Back compat: Published ARM PATCH body schema includes legacy non-patchable properties."
  @doc("Timeout in milliseconds.")
  @minValue(10)
  @maxValue(300000)
  @added(Microsoft.Monitor.Versions.v2025_03_01_preview)
  timeout?: int32 = 200;
}
