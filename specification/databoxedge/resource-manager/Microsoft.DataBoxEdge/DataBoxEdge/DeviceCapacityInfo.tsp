import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./DataBoxEdgeDevice.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.DataBoxEdge;
/**
 * Object for Capturing DeviceCapacityInfo
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published DeviceCapacityInfo resource does not expose the standard ARM LIST operation."
@singleton("default")
@parentResource(DataBoxEdgeDevice)
model DeviceCapacityInfo
  is Azure.ResourceManager.ProxyResource<DeviceCapacityInfoProperties> {
  ...ResourceNameParameter<
    Resource = DeviceCapacityInfo,
    KeyName = "deviceCapacityInfo",
    SegmentName = "deviceCapacityInfo",
    NamePattern = ""
  >;
}

@armResourceOperations
interface DeviceCapacityInfos {
  /**
   * Gets the properties of the specified device capacity info.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method DeviceCapacityInfo.getDeviceCapacityInfo; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  getDeviceCapacityInfo is ArmResourceRead<
    DeviceCapacityInfo,
    Error = CloudError
  >;
}

@@doc(DeviceCapacityInfo.name, "");
@@doc(DeviceCapacityInfo.properties, "The device capacity properties.");
