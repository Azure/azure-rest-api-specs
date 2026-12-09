using TypeSpec.Http;

namespace Microsoft.Foundry.Core;

/**
 * Defines the request parameters for the createOrUpdateVersion operations.
 * @template TEntityType The resource version to create or update.
 * @template TBodyParameters The body parameter, including service-specific SDK naming.
 */
model InputParameters<
  TEntityType extends Reflection.Model,
  TBodyParameters extends Reflection.Model = {
    @doc("The {name} to create or update.", TEntityType)
    @bodyRoot
    body: TEntityType;
  }
> {
  ...TBodyParameters;

  @doc("Content type for patch")
  @header("Content-Type")
  contentType: "application/merge-patch+json";

  @doc(
    "The specific version id of the {name} to create or update.",
    TEntityType
  )
  @TypeSpec.Rest.segment("versions")
  @path
  version: string;
}

namespace StandardOperations {
  /**
   * Operations for creating, listing, retrieving, and deleting resource versions.
   * @template TEntityType The versioned resource type.
   * @template TInputParameters The create or update request parameters.
   * @template TListLatestParameters Additional latest-version list parameters.
   * @template TListVersionsParameters Additional version list parameters.
   * @template TErrorResponse The error response shape.
   */
  @TypeSpec.Rest.autoRoute
  interface VersionedOperations<
    TEntityType extends Reflection.Model,
    TInputParameters extends Reflection.Model,
    TListLatestParameters extends Reflection.Model = {},
    TListVersionsParameters extends Reflection.Model = {},
    TErrorResponse = AzureRangeErrorResponse
  > {
    @summary("List versions")
    @doc("List all versions of the given {name}", TEntityType)
    @TypeSpec.Rest.action("versions")
    @TypeSpec.Rest.actionSeparator("/")
    @get
    @list
    listVersions is Foundations.ResourceOperation<
      TEntityType,
      TListVersionsParameters,
      Azure.Core.Page<TEntityType>,
      Azure.Core.Traits.NoConditionalRequests &
        Azure.Core.Traits.NoRepeatableRequests &
        Azure.Core.Traits.NoClientRequestId,
      TErrorResponse
    >;

    @summary("List latest versions")
    @doc("List the latest version of each {name}", TEntityType)
    @TypeSpec.Rest.listsResource(TEntityType)
    listLatest is Foundations.ResourceList<
      TEntityType,
      TListLatestParameters,
      Azure.Core.Page<TEntityType>,
      {},
      TErrorResponse
    >;

    @summary("Get a version")
    @doc(
      "Get the specific version of the {name}. The service returns 404 Not Found error if the {name} does not exist.",
      TEntityType
    )
    getVersion is Foundations.ResourceOperation<
      TEntityType,
      {
        @doc("The specific version id of the {name} to retrieve.", TEntityType)
        @TypeSpec.Rest.segment("versions")
        @path
        version: string;
      },
      Azure.Core.Foundations.ResourceOkResponse<TEntityType>,
      {},
      TErrorResponse
    >;

    @summary("Delete a version")
    @doc(
      "Delete the specific version of the {name}. The service returns 204 No Content if the {name} was deleted successfully or if the {name} does not exist.",
      TEntityType
    )
    @delete
    deleteVersion is Foundations.ResourceOperation<
      TEntityType,
      {
        @doc("The version of the {name} to delete.", TEntityType)
        @TypeSpec.Rest.segment("versions")
        @path
        version: string;
      },
      NoContentResponse,
      {},
      TErrorResponse
    >;

    @summary("Create or update a version")
    @doc(
      "Create a new or update an existing {name} with the given version id",
      TEntityType
    )
    @patch
    createOrUpdateVersion is Foundations.ResourceOperation<
      TEntityType,
      TInputParameters,
      Azure.Core.Foundations.ResourceCreatedOrOkResponse<TEntityType>,
      {},
      TErrorResponse
    >;
  }
}
