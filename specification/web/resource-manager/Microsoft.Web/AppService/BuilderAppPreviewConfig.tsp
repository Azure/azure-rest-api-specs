import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "./BuilderApp.tsp";
import "./BuilderAppAuthConfig.tsp";

using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;

namespace Microsoft.Web;

/** Fixed default configuration shared by all previews of a builder app: preview settings, shared variable overrides, and user-assigned identities. Only UserAssigned and None identities are supported; omitting identity on PUT clears it and on PATCH preserves it. Previews receive identity changes on their next deployment. DELETE is not supported. */
@added(Versions.v2026_12_01_preview)
@parentResource(BuilderApp)
@singleton("default")
model BuilderAppPreviewConfig
  is ProxyResource<BuilderAppPreviewConfigProperties> {
  ...ResourceNameParameter<
    Resource = BuilderAppPreviewConfig,
    KeyName = "previewConfigName",
    SegmentName = "previewConfigs"
  >;
  ...PickProperties<CommonTypes.AzureEntityResource, "etag">;
  ...ManagedServiceIdentityProperty;
}

/** Shared preview configuration. */
@added(Versions.v2026_12_01_preview)
model BuilderAppPreviewConfigProperties {
  /** Resource operation state. */
  @visibility(Lifecycle.Read)
  provisioningState?: BuilderAppProvisioningState;

  /** Progress of the latest preview identity save. */
  @visibility(Lifecycle.Read)
  identityUpdate?: BuilderAppIdentityUpdate;

  /** Preview creation and lifetime policy. Omission on PUT resets it to defaults; omission on PATCH preserves it. */
  settings?: BuilderAppPreviewSettings;

  /** Variable overrides applied over the app's variables when a preview is created. Omission on PUT clears them; omission on PATCH preserves them. */
  versionConfiguration?: BuilderAppPreviewVersionConfiguration;
}

/** Preview configuration response with cache protection and ETag. */
@added(Versions.v2026_12_01_preview)
model BuilderAppPreviewConfigResult {
  ...ArmResponse<BuilderAppPreviewConfig>;
  ...PickProperties<BuilderAppAuthResponse, "etag" | "cacheControl">;
}

/** Pending preview identity update with operation polling links. */
@added(Versions.v2026_12_01_preview)
model BuilderAppPreviewConfigAccepted {
  ...ArmAcceptedLroResponse<
    "Identity update accepted.",
    ArmCombinedLroHeaders<ArmOperationStatus, BuilderAppPreviewConfig> &
      Azure.Core.Foundations.RetryAfterHeader
  >;
}

/** Preview configuration singleton collection with cache protection. */
@added(Versions.v2026_12_01_preview)
model BuilderAppPreviewConfigListResult {
  ...ArmResponse<ResourceListResult<BuilderAppPreviewConfig>>;
  ...PickProperties<BuilderAppAuthResponse, "cacheControl">;
}

/** Shared preview configuration operations. */
#suppress "@azure-tools/typespec-azure-resource-manager/no-resource-delete-operation" "The default preview configuration always exists; PUT resets it rather than deleting it."
@added(Versions.v2026_12_01_preview)
@armResourceOperations
interface BuilderAppPreviewConfigs {
  /** List the always-present default preview configuration. */
  listByBuilderApp is ArmResourceListByParent<
    BuilderAppPreviewConfig,
    Response = BuilderAppPreviewConfigListResult
  >;

  get is ArmResourceRead<
    BuilderAppPreviewConfig,
    Response = BuilderAppPreviewConfigResult
  >;

  /** Replace the shared preview configuration. Omitted settings, variables, and identities are reset. Identity changes return 202 while they are saved. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "The singleton always exists, so PUT returns 200, or 202 while an identity change is saved; it never returns 201."
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    BuilderAppPreviewConfig,
    Parameters = BuilderAppAuthConditions,
    Response = BuilderAppPreviewConfigResult | BuilderAppPreviewConfigAccepted
  >;

  /** Update the shared preview configuration. Omitted members are preserved. Identity changes return 202 while they are saved. */
  update is ArmCustomPatchAsync<
    BuilderAppPreviewConfig,
    BuilderAppPreviewConfigPatch,
    Parameters = BuilderAppAuthConditions,
    Response = BuilderAppPreviewConfigResult | BuilderAppPreviewConfigAccepted
  >;

  /** Get sensitive current shared preview variable values. The response is private and must not be cached. */
  listVariables is ArmResourceActionSync<
    BuilderAppPreviewConfig,
    void,
    ArmResponse<BuilderAppVariableValues> & {
      /** Prevent storage of sensitive variable values. */
      @header("Cache-Control")
      cacheControl: "private, no-store";
    }
  >;
}

/** PATCH input for the shared preview configuration. Only supplied members change. */
@added(Versions.v2026_12_01_preview)
model BuilderAppPreviewConfigPatch {
  /** User-assigned identity changes. Only UserAssigned and None are supported. Null dictionary entries remove assignments. */
  identity?: CommonTypes.ManagedServiceIdentity;

  /** Supported configuration changes. */
  properties?: BuilderAppPreviewConfigPatchProperties;
}

/** Mutable shared preview properties accepted by PATCH. */
@added(Versions.v2026_12_01_preview)
model BuilderAppPreviewConfigPatchProperties {
  /** Replaces the preview creation and lifetime policy. */
  settings?: BuilderAppPreviewSettings;

  /** Replaces the shared variable overrides. */
  versionConfiguration?: BuilderAppPreviewVersionConfiguration;
}
