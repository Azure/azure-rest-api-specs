import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./shared-models.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;
using Azure.ClientGenerator.Core;

namespace Microsoft.Network;
/**
 * ServiceGateway resource.
 */
@featureFile(Features.serviceGateway)
model ServiceGateway
  is SecurityPerimeterTrackedResourceInstance<ServiceGatewayPropertiesFormat> {
  /**
   * The name of the resource.
   */
  @visibility(Lifecycle.Read)
  @path
  @key("serviceGatewayName")
  @segment("serviceGateways")
  @pattern("^[a-zA-Z0-9-]*$")
  name: string;

  /** A unique read-only string that changes whenever the resource is updated. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "The generic resource marker exposes this legacy resource envelope property."
  @visibility(Lifecycle.Read)
  etag?: string;

  /**
   * The service gateway SKU.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "For backward compatibility"
  sku?: ServiceGatewaySku;

  /** A list of availability zones denoting the zone in which service gateway should be deployed.
   *
   * - The zone values must be provided as strings representing numeric identifiers like "1", "2", "3" etc. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "The zones property is a top-level envelope field required for availability zone deployment configuration. It is consistent with the existing pattern used by other zonal resources in this namespace (e.g. NatGateway, PublicIPAddress) and must remain in the envelope for backward compatibility."
  zones?: string[];
}

@doc("Empty success response.")
model ServiceGatewayActionOkResponseBody {
  /** The status of the operation. */
  @visibility(Lifecycle.Read)
  status?: string;
}

/** Status-only success response for synchronous service gateway update actions. */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Preserve existing C# model name for backward compatibility."
model ServiceGatewayActionOkResponse {
  /** HTTP status code for successful request processing. */
  @statusCode
  statusCode: 200;

  /** Empty response body for successful synchronous service gateway update actions. */
  @body
  body: ServiceGatewayActionOkResponseBody;
}

@featureFile(Features.serviceGateway)
@armResourceOperations
interface ServiceGateways {
  /**
   * Gets the specified service gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<ServiceGateway, Error = CloudError>;

  /**
   * Creates or updates a service gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    ServiceGateway,
    Error = CloudError
  >;

  /**
   * Updates a service gateway tags.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @patch(#{ implicitOptionality: false })
  updateTags is ArmCustomPatchSync<
    ServiceGateway,
    PatchModel = TagsObject,
    Error = CloudError
  >;

  /**
   * Deletes the specified service gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  delete is ArmResourceDeleteWithoutOkAsync<ServiceGateway, Error = CloudError>;

  /**
   * Gets all the service gateways in a resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  list is ArmResourceListByParent<ServiceGateway, Error = CloudError>;

  /**
   * Gets all the service gateways in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listAll is ArmListBySubscriptionWithResourceName<
    ServiceGateway,
    OverrideResourceName = "ServiceGateway",
    Error = CloudError
  >;

  /**
   * Creates or updates address locations within the service gateway.
   *
   * The request supports both full and partial update modes at two levels: location and address.
   *
   * Full update replaces all existing data.
   *
   * Partial update modifies only the specified entries:
   *
   * For location-level partial updates, if no address is provided, the existing address will be deleted.
   *
   * For address-level partial updates, if no services are provided, the existing services will be considered for deletion.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "The generic resource marker exposes this legacy action response shape."
  @removed(Versions.v2025_09_01)
  @action("updateAddressLocations")
  @sharedRoute
  updateAddressLocationsLro is ArmResourceActionAsync<
    ServiceGateway,
    ServiceGatewayUpdateAddressLocationsRequest,
    NoContentResponse,
    LroHeaders = ArmLroLocationHeader<FinalResult = void> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Creates or updates address locations within the service gateway.
   *
   * The request supports both full and partial update modes at two levels: location and address.
   *
   * Full update replaces all existing data.
   *
   * Partial update modifies only the specified entries:
   *
   * For location-level partial updates, if no address is provided, the existing address will be deleted.
   *
   * For address-level partial updates, if no services are provided, the existing services will be considered for deletion.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @added(Versions.v2025_09_01)
  @sharedRoute
  updateAddressLocations is ArmResourceActionSync<
    ServiceGateway,
    ServiceGatewayUpdateAddressLocationsRequest,
    ServiceGatewayActionOkResponse,
    Error = CloudError
  >;

  /**
   * Creates, updates, or deletes services within the service gateway.
   * The request supports both full and partial update modes at the service level.
   *
   * Full update replaces all existing services with the new list provided in the request.
   * Partial update modifies only the specified services.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-post-operation-response-codes" "The generic resource marker exposes this legacy action response shape."
  @removed(Versions.v2025_09_01)
  @action("updateServices")
  @sharedRoute
  updateServicesLro is ArmResourceActionAsync<
    ServiceGateway,
    ServiceGatewayUpdateServicesRequest,
    NoContentResponse,
    LroHeaders = ArmLroLocationHeader<FinalResult = void> &
      Azure.Core.Foundations.RetryAfterHeader,
    Error = CloudError
  >;

  /**
   * Creates, updates, or deletes services within the service gateway.
   * The request supports both full and partial update modes at the service level.
   *
   * Full update replaces all existing services with the new list provided in the request.
   * Partial update modifies only the specified services.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @added(Versions.v2025_09_01)
  @sharedRoute
  updateServices is ArmResourceActionSync<
    ServiceGateway,
    ServiceGatewayUpdateServicesRequest,
    ServiceGatewayActionOkResponse,
    Error = CloudError
  >;

  /**
   * Get address locations in service gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @list
  @get
  @action("addressLocations")
  getAddressLocations is ArmResourceActionSync<
    ServiceGateway,
    void,
    ArmResponse<GetServiceGatewayAddressLocationsResult>,
    Error = CloudError
  >;

  /**
   * Get Services in service gateway.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @list
  @get
  @action("services")
  getServices is ArmResourceActionSync<
    ServiceGateway,
    void,
    ArmResponse<GetServiceGatewayServicesResult>,
    Error = CloudError
  >;
}

@@doc(ServiceGateway.name, "The name of the service gateway.");
@@doc(ServiceGateway.properties, "Properties of service gateway.");
@@doc(
  ServiceGateways.createOrUpdate::parameters.resource,
  "Parameters supplied to the create or update service gateway operation."
);
@@doc(
  ServiceGateways.updateTags::parameters.properties,
  "Parameters supplied to update service gateway tags."
);
#suppress "@azure-tools/typespec-azure-core/no-openapi" "The LRO variant uses a different TypeSpec member name to enable versioning, but must preserve the original operationId for wire backward compatibility with 2025-05-01 and 2025-07-01."
@@operationId(
  ServiceGateways.updateAddressLocationsLro,
  "ServiceGateways_UpdateAddressLocations"
);
#suppress "@azure-tools/typespec-azure-core/no-openapi" "The LRO variant uses a different TypeSpec member name to enable versioning, but must preserve the original operationId for wire backward compatibility with 2025-05-01 and 2025-07-01."
@@operationId(
  ServiceGateways.updateServicesLro,
  "ServiceGateways_UpdateServices"
);
@@doc(
  ServiceGateways.updateAddressLocationsLro::parameters.body,
  "Parameters supplied to create or update address locations in service gateway operation."
);
@@doc(
  ServiceGateways.updateAddressLocations::parameters.body,
  "Parameters supplied to create or update address locations in service gateway operation."
);
@@doc(
  ServiceGateways.updateServicesLro::parameters.body,
  "Parameters supplied to create or update services in service gateway operation."
);
@@doc(
  ServiceGateways.updateServices::parameters.body,
  "Parameters supplied to create or update services in service gateway operation."
);
@@clientName(ServiceGateways.createOrUpdate::parameters.resource, "parameters");
@@clientName(ServiceGateways.updateTags::parameters.properties, "parameters");
@@clientName(
  ServiceGateways.updateAddressLocationsLro::parameters.body,
  "parameters"
);
@@clientName(
  ServiceGateways.updateAddressLocations::parameters.body,
  "parameters"
);
@@clientName(ServiceGateways.updateServicesLro::parameters.body, "parameters");
@@clientName(ServiceGateways.updateServices::parameters.body, "parameters");
