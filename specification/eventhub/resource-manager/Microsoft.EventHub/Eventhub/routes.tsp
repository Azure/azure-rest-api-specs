// Operations in this file are non-standard resource operations confirmed from the original OpenAPI specification.

import "@azure-tools/typespec-azure-core";
import "@typespec/rest";
import "./models.tsp";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using TypeSpec.OpenAPI;

namespace Microsoft.EventHub;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "This interface contains non-standard operations that are not detected as resource operations from the original OpenAPI specification."
@tag("Event Hubs Clusters AvailableClusterRegions")
interface ClustersOperationGroup {
  /**
   * List the quantity of available pre-provisioned Event Hubs Clusters, indexed by Azure region.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Clusters.listAvailableClusterRegion; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @autoRoute
  @get
  @action("availableClusterRegions")
  listAvailableClusterRegion is ArmProviderActionSync<
    Response = AvailableClustersList,
    Scope = SubscriptionActionScope,
    Error = ErrorResponse
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "This interface contains non-standard operations that are not detected as resource operations from the original OpenAPI specification."
@tag("CheckNameAvailability Namespaces")
interface NamespacesOperationGroup {
  /**
   * Check the give Namespace name availability.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses ErrorResponse for its error response."
  @autoRoute
  checkNameAvailability is ArmProviderActionSync<
    Request = CheckNameAvailabilityParameter,
    Response = CheckNameAvailabilityResult,
    Scope = SubscriptionActionScope,
    Error = ErrorResponse
  >;
}
