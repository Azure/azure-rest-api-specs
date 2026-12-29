import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using Azure.ResourceManager;

namespace Microsoft.Widget;

/** Widget resource. */
model Widget is TrackedResource<WidgetProperties> {
  ...ResourceNameParameter<Widget>;
}

/** Properties of a widget. */
model WidgetProperties {
  /** Description of the widget. */
  description?: string;
}

@armResourceOperations
interface Widgets {
  get is ArmResourceRead<Widget>;
  createOrUpdate is ArmResourceCreateOrReplaceSync<Widget>;
  update is ArmCustomPatchSync<
    Widget,
    Azure.ResourceManager.Foundations.ResourceUpdateModel<Widget, WidgetProperties>
  >;
  delete is ArmResourceDeleteSync<Widget>;
  listByResourceGroup is ArmResourceListByParent<Widget>;
  listBySubscription is ArmListBySubscription<Widget>;
}
