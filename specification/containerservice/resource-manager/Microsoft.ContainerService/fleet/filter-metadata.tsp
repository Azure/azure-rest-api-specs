import "./filter-metadata.mjs";

using TypeSpec.Reflection;

namespace Microsoft.ContainerService;

@doc("Describes the fields and operator used to construct a list filter. The query parameter remains a string.")
extern dec fleetFilter(target: ModelProperty, keys: Enum, fields: Model, operator: EnumMember);

@doc("Operators supported in Fleet list filters.")
#suppress "@azure-tools/typespec-azure-core/no-enum" "The operator is metadata used to construct a string expression, not a wire enum."
enum FleetFilterOperator {
  @doc("Equality.")
  Equal: "eq",
}
