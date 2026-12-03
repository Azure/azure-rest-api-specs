import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using TypeSpec.Rest;
using TypeSpec.Http;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

namespace Microsoft.HorizonDb;

@doc("A default parameter group available in a specific region. It contains engine-defined parameters and excludes service and other non-engine entries. For each PostgreSQL version, the DefaultParameterGroups APIs return at most one default parameter group in a location.")
@parentResource(SubscriptionLocationResource)
model DefaultParameterGroup is ProxyResource<DefaultParameterGroupProperties> {
  ...ResourceNameParameter<
    Resource = DefaultParameterGroup,
    KeyName = "name",
    SegmentName = "parameterGroups",
    NamePattern = "^[a-zA-Z0-9]$|^[a-zA-Z0-9][-_a-zA-Z0-9]{0,61}[a-zA-Z0-9]$"
  >;
}

@doc("Properties of a default parameter group.")
model DefaultParameterGroupProperties {
  @doc("The provisioning state of the default parameter group.")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;

  @doc("Engine-defined parameters in the default parameter group. Service and other non-engine entries are excluded.")
  @identifiers(#["name"])
  parameters: ParameterProperties[];

  @doc("Description of the default parameter group.")
  description?: string;

  @doc("PostgreSQL version for which this default parameter group is valid.")
  postgreSqlVersion: PostgreSqlVersion;
}

@armResourceOperations
interface DefaultParameterGroups {
  @doc("Lists default parameter groups available for a subscription in a specific region. The response contains at most one default parameter group for each PostgreSQL version.")
  listBySubscriptionAndRegion is ArmResourceListByParent<DefaultParameterGroup>;

  @doc("Gets a default parameter group available for a subscription in a specific region. Each PostgreSQL version has at most one default parameter group in a location.")
  get is ArmResourceRead<DefaultParameterGroup>;
}
