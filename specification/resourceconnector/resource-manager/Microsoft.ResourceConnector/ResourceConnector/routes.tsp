// FIXME: Operations in this file are not detected as a resource operation, please confirm the conversion result manually

import "@azure-tools/typespec-azure-core";
import "@typespec/rest";
import "./models.tsp";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;

namespace Microsoft.ResourceConnector;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface AppliancesOperationGroup {
  /**
   * Gets the telemetry config.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  @summary("Gets the telemetry config.")
  @autoRoute
  @get
  @action("telemetryconfig")
  getTelemetryConfig is ArmProviderActionSync<
    Response = ApplianceGetTelemetryConfigResult,
    Scope = SubscriptionActionScope
  >;
}
