import "@azure-tools/typespec-azure-core";

using TypeSpec.Versioning;

namespace Microsoft.PlanetaryComputer;

#suppress "@azure-tools/typespec-azure-core/no-enum" "Version information"
@doc("Represents version information.")
enum Versions {
  @doc("Represents the 2026-04-15 stable version.")
  v2026_04_15: "2026-04-15",

  @doc("Represents the 2027-03-24-preview version.")
  @Azure.Core.previewVersion
  v2027_03_24_preview: "2027-03-24-preview",
}
