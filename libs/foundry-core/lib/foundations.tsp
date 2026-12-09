using TypeSpec.Http;

namespace Microsoft.Foundry.Core;

alias FoundryDataPlaneApiVersionParameter = {
  @doc("The API version to use for this operation.")
  @query("api-version")
  apiVersion: string;
};

alias WithRequiredFoundryPreviewHeader<TFeature> = {
  /**
   * A feature flag opt-in required when using preview operations or modifying persisted preview resources.
   */
  @header("Foundry-Features")
  foundry_features: TFeature;
};

alias WithConditionalFoundryPreviewHeader<TFeature> = {
  /**
   * A feature flag opt-in required when using preview operations or modifying persisted preview resources.
   */
  @header("Foundry-Features")
  foundry_features?: TFeature;
};

/** Azure traits shared by Foundry data-plane resource operations. */
alias FoundryDataPlaneAzureTraits = Azure.Core.Traits.SupportsClientRequestId &
  Azure.Core.Traits.NoRepeatableRequests &
  Azure.Core.Traits.NoConditionalRequests &
  FoundryDataPlaneApiVersionParameter;

/** Resource operations with Foundry API version and client request ID parameters. */
alias FoundryAzureOperations<
  ExtraTraits,
  TErrorResponse = AzureRangeErrorResponse
> = Azure.Core.ResourceOperations<
  ExtraTraits & FoundryDataPlaneAzureTraits,
  TErrorResponse
>;

/** Resource operations without conditional, repeatability, or client request ID headers. */
alias FoundryStandardResourceOperations<TErrorResponse = AzureRangeErrorResponse> = Azure.Core.ResourceOperations<
  Azure.Core.Traits.NoConditionalRequests &
    Azure.Core.Traits.NoRepeatableRequests &
    Azure.Core.Traits.NoClientRequestId,
  TErrorResponse
>;

/** Low-level signatures, not approved standard operation templates. */
namespace Foundations {
  /**
   * Compose an Azure operation with service-selected traits and error responses.
   * @template Params The operation's request parameters.
   * @template Response The success response shape.
   * @template Traits Additional Azure operation traits.
   * @template TErrorResponse The error response shape.
   */
  op AzureOperation<
    Params extends Reflection.Model,
    Response,
    Traits extends Reflection.Model = {},
    TErrorResponse = AzureRangeErrorResponse
  > is Azure.Core.Foundations.Operation<
    Params,
    Response,
    Traits,
    TErrorResponse
  >;

  /**
   * Compose an Azure resource operation with service-selected error responses.
   * @template Resource The resource type.
   * @template Params The operation's request parameters.
   * @template Response The success response shape.
   * @template Traits Additional Azure operation traits.
   * @template TErrorResponse The error response shape.
   */
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "The concrete resource operation supplies its response shape, which may be bodyless."
  op ResourceOperation<
    Resource extends Reflection.Model,
    Params extends Reflection.Model,
    Response,
    Traits extends Reflection.Model = {},
    TErrorResponse = AzureRangeErrorResponse
  > is Azure.Core.Foundations.ResourceOperation<
    Resource,
    Params,
    Response,
    Traits,
    TErrorResponse
  >;

  /**
   * Compose an Azure resource list operation with service-selected error responses.
   * @template Resource The resource type.
   * @template Params The operation's request parameters.
   * @template Response The paged response shape.
   * @template Traits Additional Azure operation traits.
   * @template TErrorResponse The error response shape.
   */
  op ResourceList<
    Resource extends Reflection.Model,
    Params extends Reflection.Model,
    Response extends Reflection.Model,
    Traits extends Reflection.Model = {},
    TErrorResponse = AzureRangeErrorResponse
  > is Azure.Core.Foundations.ResourceList<
    Resource,
    Params,
    Response,
    Traits,
    TErrorResponse
  >;

  /**
   * Compose a response with the service-selected REST or SDK error response.
   * @template Params The operation's request parameters.
   * @template Response The success response shape.
   * @template TErrorResponse The error response shape.
   */
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Polling metadata is supplied by the concrete service operation."
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "The response is supplied by the concrete service operation."
  op Operation<Params extends Reflection.Model, Response, TErrorResponse>(
    ...Params,
    ...FoundryDataPlaneApiVersionParameter,
  ): Response | TErrorResponse;

  /**
   * Compose service-owned preview parameters with a data-plane operation.
   * @template TPreviewParameters The preview feature opt-in parameters.
   * @template Params The operation's request parameters.
   * @template Response The success response shape.
   * @template TErrorResponse The error response shape.
   */
  #suppress "@azure-tools/typespec-azure-core/long-running-polling-operation-required" "Polling metadata is supplied by the concrete service operation."
  #suppress "@azure-tools/typespec-azure-core/no-response-body" "The response is supplied by the concrete service operation."
  op PreviewOperation<
    TPreviewParameters extends Reflection.Model,
    Params extends Reflection.Model,
    Response,
    TErrorResponse
  > is Operation<
    {
      ...TPreviewParameters;
      ...Params;
    },
    Response,
    TErrorResponse
  >;
}
