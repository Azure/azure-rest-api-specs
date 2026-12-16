import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using Http;
using Rest;
using Azure.ResourceManager;
using Azure.ResourceManager.Private;

/**
 * A resource read operation with an explicit logical resource name.
 * @template Resource The resource model used to build the route.
 * @template ResourceName The logical name of the resource occurrence.
 * @template BaseParameters Optional. Allows overriding the operation parameters.
 * @template Parameters Optional. Additional parameters after the path parameters.
 * @template Response Optional. The success response for the read operation.
 * @template Error Optional. The error response, if non-standard.
 * @template Provider Optional. The provider namespace model for the resource.
 */
@autoRoute
@get
@armResourceRead(Resource, ResourceName)
op ArmResourceReadWithResourceName<
  Resource extends {},
  ResourceName extends valueof string,
  BaseParameters = Foundations.DefaultBaseParameters<Resource>,
  Parameters extends {} = {},
  Response extends {} = ArmResponse<Resource>,
  Error extends {} = ErrorResponse,
  Provider extends {} = ProviderNamespace<Resource>
> is Foundations.ArmReadOperation<
  ResourceInstanceParameters<Resource, BaseParameters, Provider> & Parameters,
  Response,
  Error
>;

/**
 * A long-running resource action.
 * @template Resource The resource being acted upon
 * @template Request The request model for the action
 * @template Response The response type for the action
 * @template BaseParameters Optional. Allows overriding the parameters for the operation
 * @template Parameters Optional. Additional parameters after the path parameters
 * @template Error Optional. The error response, if non-standard.
 * @template OptionalRequestBody Optional. Indicates whether the request body is optional.
 */
#suppress "@azure-tools/typespec-azure-core/no-private-usage"
@autoRoute
@armResourceAction(Resource)
@Azure.ResourceManager.Private.enforceConstraint(Resource, Foundations.Resource)
@post
op ArmResourceActionAsyncCustom<
  Resource extends Foundations.SimpleResource,
  Request,
  Response extends TypeSpec.Reflection.Model | unknown | void,
  BaseParameters extends TypeSpec.Reflection.Model = Foundations.DefaultBaseParameters<Resource>,
  Parameters extends {} = {},
  Error extends {} = ErrorResponse
>(
  ...ResourceInstanceParameters<Resource, BaseParameters>,
  ...Parameters,
  ...Request,
): Response | Error;
