using TypeSpec.Versioning;

namespace Microsoft.Migrate;

@doc("Name-value pair used to format an error message.")
@added(ApiVersions.v2026_09_01_preview)
model OperationErrorMessageParameter {
  @doc("Parameter name.")
  name: string;

  @doc("Parameter value.")
  value: string;
}
