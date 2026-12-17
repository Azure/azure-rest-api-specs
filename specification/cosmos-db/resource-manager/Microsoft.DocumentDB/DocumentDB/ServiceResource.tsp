import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./DatabaseAccountGetResults.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.DocumentDB;
/**
 * Properties for the database account.
 */
@parentResource(DatabaseAccountGetResults)
model ServiceResource
  is Azure.ResourceManager.ProxyResource<ServiceResourceProperties> {
  ...ResourceNameParameter<
    Resource = ServiceResource,
    KeyName = "serviceName",
    SegmentName = "services",
    NamePattern = ""
  >;
}

@armResourceOperations(#{ omitTags: true })
interface ServiceResources {
  /**
   * Gets the status of service.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("DataTransfer")
  get is ArmResourceRead<ServiceResource, Error = CloudError>;

  /**
   * Creates a service.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-put-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing PUT request payload for backward compatibility."
  @tag("DataTransfer")
  create is Azure.ResourceManager.Legacy.CreateOrUpdateAsync<
    ServiceResource,
    Request = ServiceResourceCreateUpdateParameters,
    Response =
      | ArmResourceUpdatedResponse<ServiceResource>
      | ArmAcceptedLroResponse<LroHeaders = ArmLroLocationHeader<FinalResult = ServiceResource> &
          Azure.Core.Foundations.RetryAfterHeader>,
    Error = CloudError
  >;

  /**
   * Deletes service with the given serviceName.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("DataTransfer")
  delete is ArmResourceDeleteWithoutOkAsync<
    ServiceResource,
    Response =
      | ArmDeletedResponse
      | ArmDeleteAcceptedLroResponse<LroHeaders = ArmCombinedLroHeaders>
      | ArmDeletedNoContentResponse,
    Error = CloudError
  >;

  /**
   * Gets the status of service.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("ServiceResources")
  list is ArmResourceListByParent<
    ServiceResource,
    Response = ArmResponse<ServiceResourceListResult>,
    Error = CloudError
  >;
}

@@maxLength(ServiceResource.name, 50);
@@minLength(ServiceResource.name, 3);
@@doc(ServiceResource.name, "Cosmos DB service name.");
@@doc(ServiceResource.properties, "Services response resource.");
@@doc(
  ServiceResources.create::parameters.resource,
  "The Service resource parameters."
);
