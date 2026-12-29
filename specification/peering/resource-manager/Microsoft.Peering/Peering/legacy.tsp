import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
namespace Microsoft.Peering;

#suppress "@azure-tools/typespec-azure-resource-manager/use-standard-operations-response" "Back compat: Published provider operations endpoint predates standard OperationListResult response rules."
interface Operations
  extends Azure.ResourceManager.Legacy.Operations<Response = ArmResponse<OperationListResult>> {}
