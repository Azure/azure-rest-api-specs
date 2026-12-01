import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";
import "./FirewallResource.tsp";

using TypeSpec.Rest;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;
using Azure.ResourceManager;

namespace PaloAltoNetworks.Cloudngfw;

@doc("AI Gateway log settings on an AIRSM firewall (singleton — the name is always 'default'). The firewall must be in AIRSM mode and have a user-assigned managed identity. Sync child resource — callers poll GET to track the partner configuration status until Success or Failed.")
@singleton("default")
@parentResource(FirewallResource)
@added(Versions.v2026_11_27_preview)
model AiGatewayLogSettingsResource is Azure.ResourceManager.ProxyResource<
  AiGatewayLogSettingsProperties,
  false
> {
  ...ResourceNameParameter<
    Resource = AiGatewayLogSettingsResource,
    KeyName = "aiGatewayLogSettingsName",
    SegmentName = "aiGatewayLogSettings",
    NamePattern = ""
  >;
  ...EntityTagProperty;
}

@@encodedName(AiGatewayLogSettingsResource.eTag, "application/json", "etag");
@@doc(
  AiGatewayLogSettingsResource.eTag,
  "Entity tag returned by the partner. Required on update; ignored on create."
);
@@visibility(
  AiGatewayLogSettingsResource.eTag,
  Lifecycle.Create,
  Lifecycle.Update
);

@added(Versions.v2026_11_27_preview)
@armResourceOperations
interface AiGatewayLogSettingsResources {
  @doc("Get the AI Gateway log settings for a firewall. Returns 200 OK with the current partner configuration status, or 404 when no settings exist. Callers poll until properties.status is Success or Failed, using properties.nextCheckInSeconds as the polling interval while InProgress.")
  get is ArmResourceRead<AiGatewayLogSettingsResource>;

  @doc("Create or update the AI Gateway log settings for a firewall. SYNC — returns 201 on create or 200 on update with the current partner configuration status, which may be InProgress. Callers poll GET until properties.status is Success or Failed, using properties.nextCheckInSeconds as the polling interval.")
  createOrUpdate is ArmResourceCreateOrReplaceSync<AiGatewayLogSettingsResource>;

  @doc("Delete the AI Gateway log settings for a firewall. SYNC — returns 200 on success or 204 when nothing is configured.")
  delete is ArmResourceDeleteSync<AiGatewayLogSettingsResource>;

  @doc("List the AI Gateway log settings under a firewall. The resource is a singleton (name is fixed to 'default'), so the response contains at most one entry.")
  listByFirewall is ArmResourceListByParent<AiGatewayLogSettingsResource>;
}
