import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "./DynamicConfiguration.tsp";
import "./ProvisioningState.tsp";
import "./State.tsp";

using TypeSpec.OpenAPI;
using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

namespace Microsoft.Edge;

@doc("Dynamic Configuration Properties")
model DynamicConfigurationVersionProperties {
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Suppress no-unnamed-types since property represents a flexible configuration value"
  #suppress "@azure-tools/typespec-autorest/union-unsupported" "Union of string | Record<unknown> is required to support both legacy string-encoded JSON and structured object payloads during client migration from prior API versions"
  @doc("Values of configuration version")
  @typeChangedFrom(Versions.v2026_05_01_preview, string)
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "Preserve the existing values dictionary contract for backward compatibility."
  values: string | Record<unknown>;

  @doc("Schema Id for configuration")
  @visibility(Lifecycle.Read)
  schemaId?: string;

  @added(Versions.v2025_08_01)
  @doc("Dynamic schema version Id for configuration")
  @visibility(Lifecycle.Read)
  dynamicSchemaVersionId?: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Edge/Schemas/DynamicSchemas/Versions";
    }
  ]>;

  @added(Versions.v2025_08_01)
  @doc("Display state")
  @visibility(Lifecycle.Read)
  displayState?: string;

  @added(Versions.v2025_08_01)
  @doc("Configuration state")
  @visibility(Lifecycle.Read)
  state?: ConfigurationState;

  @doc("Provisioning state of resource")
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

@doc("Dynamic Configuration Resource")
@parentResource(DynamicConfiguration)
@resource("versions")
model DynamicConfigurationVersion
  is ProxyResource<DynamicConfigurationVersionProperties> {
  ...ResourceNameParameter<
    DynamicConfigurationVersion,
    NamePattern = "^[a-zA-Z0-9.-]{3,24}$"
  >;
}

@armResourceOperations
interface DynamicConfigurationVersions {
  @doc("Get a Dynamic Configuration Version Resource")
  get is ArmResourceRead<DynamicConfigurationVersion>;

  @doc("Create or update a Dynamic Configuration Version Resource")
  createOrUpdate is ArmResourceCreateOrReplaceAsync<DynamicConfigurationVersion>;

  @doc("update a Dynamic Configuration Version Resource")
  update is ArmResourcePatchSync<
    DynamicConfigurationVersion,
    DynamicConfigurationVersionProperties
  >;

  @doc("Delete a Dynamic Configuration Version Resource")
  delete is ArmResourceDeleteSync<DynamicConfigurationVersion>;

  @doc("List Dynamic Configuration Version Resource")
  listByDynamicConfiguration is ArmResourceListByParent<DynamicConfigurationVersion>;
}
