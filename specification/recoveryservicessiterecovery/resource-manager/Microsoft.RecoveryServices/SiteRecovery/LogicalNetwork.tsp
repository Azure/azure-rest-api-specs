import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Fabric.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.RecoveryServices;
/**
 * Logical network data model.
 */
@parentResource(Fabric)
model LogicalNetwork
  is Azure.ResourceManager.ProxyResource<LogicalNetworkProperties> {
  ...ResourceNameParameter<
    Resource = LogicalNetwork,
    KeyName = "logicalNetworkName",
    SegmentName = "replicationLogicalNetworks",
    NamePattern = ""
  >;

  /**
   * Resource Location
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  location?: string;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published LogicalNetwork tracked resource does not expose a PATCH/PUT operation."
@armResourceOperations
@tag("ReplicationLogicalNetworks")
interface LogicalNetworks {
  /**
   * Gets the details of a logical network.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation does not define an error response."
  @summary("Gets a logical network with specified server id and logical network name.")
  get is ArmResourceRead<LogicalNetwork, Error = never>;

  /**
   * Lists all the logical networks of the Azure Site Recovery fabric.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/missing-error-response" "Back compat: Published ARM operation omits a default error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation does not define an error response."
  @summary("Gets the list of logical networks under a fabric.")
  listByReplicationFabrics is ArmResourceListByParent<
    LogicalNetwork,
    Response = ArmResponse<LogicalNetworkCollection>,
    Error = never
  >;
}

@@doc(LogicalNetwork.name, "Logical network name.");
@@doc(LogicalNetwork.properties, "The Logical Network Properties.");
