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
  /** 2026-07-03-preview. */
  @armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v5)
  v2026_07_03_preview: "2026-07-03-preview",

  /** 2026-08-01-preview. */
  @armCommonTypesVersion(Azure.ResourceManager.CommonTypes.Versions.v5)
  @useDependency(Azure.ResourceManager.CommonTypes.Versions.v5)
  @Azure.Core.previewVersion
  v2026_08_01_preview: "2026-08-01-preview",
}

/** A widget resource. */
model Widget is TrackedResource<WidgetProperties> {
  ...ResourceNameParameter<Widget>;
}

/** Widget properties. */
model WidgetProperties {
  /** Legacy integration code. */
  @removed(Versions.v2026_08_01_preview)
  legacyCode?: string;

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
