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
}

/** A widget resource. */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-patch" ""
model Widget is TrackedResource<WidgetProperties> {
  ...ResourceNameParameter<Widget>;
}

/** Widget properties. */
model WidgetProperties {
  /** Widget capacity. */
  capacity: string;

  /** Resource provisioning state. */
  @visibility(Lifecycle.Read)
  provisioningState?: ProvisioningState;
}

model WidgetAuditEntry {
  code?: string;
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
