import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./ClusterVolume.tsp";

using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.ResourceManager;

namespace Microsoft.AzureStackHCI;

/** Job for a cluster volume. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
@parentResource(ClusterVolume)
model ClusterVolumeJob is ProxyResource<ClusterVolumeJobProperties> {
  ...ResourceNameParameter<
    Resource = ClusterVolumeJob,
    KeyName = "jobName",
    SegmentName = "jobs",
    NamePattern = "^[a-zA-Z0-9_-]{3,63}$"
  >;
}

/** Operations for cluster volume jobs. */
@added(Versions.v2026_11_01_preview)
@removed(Versions.v2027_01_01)
@armResourceOperations
interface ClusterVolumeJobs {
  /** Get a specific cluster volume job. */
  get is ArmResourceRead<ClusterVolumeJob>;

  /** List all jobs for a cluster volume. */
  list is ArmResourceListByParent<ClusterVolumeJob>;

  /** Create or update a cluster volume job. */
  createOrUpdate is ArmResourceCreateOrUpdateAsync<ClusterVolumeJob>;

  /** Delete a cluster volume job. */
  delete is ArmResourceDeleteWithoutOkAsync<ClusterVolumeJob>;
}
