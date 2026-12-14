import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./BatchAccount.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Batch;
/**
 * Network security perimeter (NSP) configuration resource
 */
@parentResource(BatchAccount)
model NetworkSecurityPerimeterConfiguration
  is Azure.ResourceManager.NspConfiguration;

alias NspConfigurationOperations = Azure.ResourceManager.NspConfigurations<NetworkSecurityPerimeterConfiguration>;

@armResourceOperations
@tag("NetworkSecurityPerimeter")
interface NetworkSecurityPerimeterConfigurations {
  /**
   * Gets information about the specified NSP configuration.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  getConfiguration is NspConfigurationOperations.Read<
    ParentResource = BatchAccount,
    Resource = NetworkSecurityPerimeterConfiguration,
    Error = CloudError
  >;

  /**
   * Lists all of the NSP configurations in the specified account.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @list
  listConfigurations is NspConfigurationOperations.ListByParent<
    ParentResource = BatchAccount,
    Resource = NetworkSecurityPerimeterConfiguration,
    Error = CloudError
  >;

  /**
   * Reconciles the specified NSP configuration.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-operation-decorator" "Back compat: Preserve the published POST operation Microsoft.Batch.NetworkSecurityPerimeterConfigurations.reconcileConfiguration and its existing wire contract while ARM operation registration is migrated."
  @post
  @action("reconcile")
  reconcileConfiguration is NspConfigurationOperations.Read<
    ParentResource = BatchAccount,
    Resource = NetworkSecurityPerimeterConfiguration,
    Response = ArmAcceptedLroResponse
  >;
}

@@doc(
  NetworkSecurityPerimeterConfiguration.properties,
  "Network security configuration properties."
);
