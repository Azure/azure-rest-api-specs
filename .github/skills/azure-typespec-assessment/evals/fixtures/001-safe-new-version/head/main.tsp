import "@typespec/http";
import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@azure-tools/typespec-client-generator-core";

using TypeSpec.Versioning;
using Azure.Core;
using Azure.ResourceManager;

/** Microsoft.Widget resource provider management API. */
@armProviderNamespace
@service(#{ title: "Widget" })
@versioned(Versions)
namespace Microsoft.Widget;

/** Supported API versions. */
enum Versions {
  /** 2025-01-01. */
  @armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v5)
  v2025_01_01: "2025-01-01",

  /** 2026-05-01-preview. */
  @armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v5)
  @Azure.Core.previewVersion
  v2026_05_01_preview: "2026-05-01-preview",
}

/** A widget resource. */
model Widget is TrackedResource<WidgetProperties> {
  ...ResourceNameParameter<Widget>;
}

/** Widget properties. */
model WidgetProperties {
  /** Widget capacity. */
  capacity?: int32;

  /** Optional widget label. */
  @added(Versions.v2026_05_01_preview)
  label?: string;

  /** Resource provisioning state. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

/** Resource provisioning state. */
@lroStatus
union ProvisioningState {
  ResourceProvisioningState,
  string,
}

@armResourceOperations
interface Widgets {
  get is ArmResourceRead<Widget>;
}

interface Operations extends Azure.ResourceManager.Operations {}
