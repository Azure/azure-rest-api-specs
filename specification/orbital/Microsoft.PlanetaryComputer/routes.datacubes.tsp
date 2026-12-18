import "./models.datacubes.tsp";

using TypeSpec.Http;
using TypeSpec.Versioning;
using Azure.Core;
using Azure.Core.Foundations;

namespace Microsoft.PlanetaryComputer;

/** Parameters that identify a definition in a collection. */
@added(Versions.v2027_03_24_preview)
model DatacubeParameters {
  ...CollectionParameters;

  /** Identifier of the definition and its published collection asset. */
  @path cubeId: DatacubeAssetId;
}

/** Condition on the current definition. */
@added(Versions.v2027_03_24_preview)
model DatacubeConditionalParameters {
  /** Require a matching ETag, or use "*" to require that the definition exists. */
  @header("If-Match") ifMatch?: string;
}

/** Parameters common to asynchronous maintenance actions. */
@added(Versions.v2027_03_24_preview)
model DatacubeActionParameters {
  ...DatacubeParameters;
  ...DatacubeConditionalParameters;

  /** Identical retries return the same operation. Using the same ID for another request returns 409. */
  @header("operation-id") operationId?: uuid;
}

/** The current saved definition and its ETag. */
@added(Versions.v2027_03_24_preview)
model DatacubeResult {
  /** The definition was returned or updated. */
  @statusCode statusCode: 200;

  /** Current definition ETag. */
  @header("ETag") etag: string;

  /** Saved definition and observed asset state. */
  @body body: Datacube;
}

/** The newly saved definition and where to retrieve it. */
@added(Versions.v2027_03_24_preview)
model DatacubeCreatedResult {
  /** A definition was created. */
  @statusCode statusCode: 201;

  /** New definition ETag. */
  @header("ETag") etag: string;

  /** URL of the saved definition. */
  @header location: url;

  /** New definition and observed asset state. */
  @body body: Datacube;
}

/** An accepted maintenance request and its existing INMA operation monitor. */
@added(Versions.v2027_03_24_preview)
model DatacubeAcceptedResult {
  /** Maintenance was accepted for asynchronous processing. */
  @statusCode statusCode: 202;

  /** URL of the operation monitor. */
  @header location: url;

  /** URL to poll for operation status. Follow it unchanged, including api-version. */
  @pollingLocation
  @header("operation-location")
  operationLocation: url;

  /** Identifier of the accepted operation. */
  @header("operation-id") operationId: uuid;

  /** Number of seconds to wait before polling again. */
  @header("retry-after") retryAfter: int32;

  /** The accepted BuildDatacube operation. */
  @body body: Operation;
}

/**
 * The collection, definition, or required asset was not found. A missing
 * collection may return the string "Collection not found"; a missing
 * definition or asset returns an empty response.
 */
@added(Versions.v2027_03_24_preview)
@error
model DatacubeNotFound {
  /** The resource was not found. */
  @statusCode statusCode: 404;
}

/** An INMA error envelope for a Datacube request. */
@added(Versions.v2027_03_24_preview)
@error
model DatacubeError is ErrorInfo;

/** The request conflicts with the saved definition, published layout, or another operation. */
@added(Versions.v2027_03_24_preview)
@error
model DatacubeConflict {
  /** The request conflicts with current state. */
  @statusCode statusCode: 409;

  /** Stable error code. */
  @header("x-ms-error-code") errorCode: string;

  /** Error details. */
  @body body: DatacubeError;
}

/** The supplied If-Match or If-None-Match condition did not hold. */
@added(Versions.v2027_03_24_preview)
@error
model DatacubePreconditionFailed {
  /** The supplied condition did not hold. */
  @statusCode statusCode: 412;

  /** Stable error code. */
  @header("x-ms-error-code") errorCode: string;

  /** Error details. */
  @body body: DatacubeError;
}

/** Repeatability headers are not supported. Use operation-id for action retries. */
@added(Versions.v2027_03_24_preview)
@error
model DatacubeRepeatabilityNotSupported {
  /** The action does not support repeatability headers. */
  @statusCode statusCode: 501;
}

/** Get the status of an operation started by a Datacube action. Use the URL in Operation-Location unchanged. */
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Reuses the existing INMA operation monitor response."
@tag("Datacubes")
@added(Versions.v2027_03_24_preview)
@route("/operations/{operationId}")
@get
op getDatacubeOperationStatus(
  ...ApiVersionParameter,

  /** Identifier of the accepted operation. */
  @path operationId: uuid,
): Operation | NotFoundResponse | ErrorResponse;

const datacubeCollectionRoute = "/stac/collections/{collectionId}/datacubes";

/** Manage collection datacube definitions and build or maintain their output assets. */
@tag("Datacubes")
@route(datacubeCollectionRoute)
@added(Versions.v2027_03_24_preview)
interface Datacubes {
  /**
   * List saved definitions and their observed asset state. Requires catalog
   * reader permission. A page may be empty even when nextLink is present.
   */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Matches the existing INMA definition paging protocol."
  @added(Versions.v2027_03_24_preview)
  @get
  @list
  list(
    ...CollectionParameters,

    /** Maximum storage page size. Dollar-prefixed paging parameters are not supported. */
    @minValue(1)
    @maxValue(100)
    @query
    top?: int32 = 50,

    /** Opaque continuation token from nextLink. Follow nextLink unchanged. */
    @minLength(1)
    @maxLength(16384)
    @query
    skipToken?: string,
  ): Page<Datacube> | DatacubeNotFound | ErrorResponse;

  /** Get a saved definition and its observed asset state. Requires catalog reader permission. */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Matches the existing INMA definition and ETag response."
  @added(Versions.v2027_03_24_preview)
  @get
  @route("{cubeId}")
  get(...DatacubeParameters): DatacubeResult | DatacubeNotFound | ErrorResponse;

  /**
   * Save a definition without building it. Requires catalog contributor
   * permission. An active operation or a change to a published layout conflicts.
   */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Matches the existing INMA synchronous replacement and ETag protocol."
  @added(Versions.v2027_03_24_preview)
  @put
  @route("{cubeId}")
  createOrReplace(
    ...DatacubeParameters,
    ...DatacubeConditionalParameters,

    /** Use "*" to require that no definition exists. Do not combine with If-Match. */
    @header("If-None-Match") ifNoneMatch?: "*",

    /** Definition to save. */
    @body body: DatacubeDefinitionContent,
  ):
    | DatacubeResult
    | DatacubeCreatedResult
    | DatacubeNotFound
    | DatacubeConflict
    | DatacubePreconditionFailed
    | ErrorResponse;

  /**
   * Apply a JSON Merge Patch to an existing definition. Requires catalog
   * contributor permission. The service validates the result and rejects unknown fields.
   */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Matches the existing INMA synchronous JSON Merge Patch and ETag protocol."
  @added(Versions.v2027_03_24_preview)
  @patch
  @route("{cubeId}")
  update(
    ...DatacubeParameters,
    ...DatacubeConditionalParameters,

    /** JSON Merge Patch media type. */
    @header contentType: "application/merge-patch+json",

    /** Changes to apply. */
    @body body: DatacubeDefinitionPatch,
  ):
    | DatacubeResult
    | DatacubeNotFound
    | DatacubeConflict
    | DatacubePreconditionFailed
    | ErrorResponse;

  /**
   * Delete only the saved definition, not the published collection asset.
   * Requires catalog contributor permission. Without If-Match, a missing
   * definition is also a success.
   */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Matches the existing INMA conditional delete protocol."
  @added(Versions.v2027_03_24_preview)
  @delete
  @route("{cubeId}")
  delete(...DatacubeParameters, ...DatacubeConditionalParameters):
    | NoContentResponse
    | DatacubeNotFound
    | DatacubeConflict
    | DatacubePreconditionFailed
    | ErrorResponse;

  /**
   * Build the saved selection as a new collection asset with the same ID.
   * Requires catalog contributor permission. An existing asset or active
   * operation conflicts. The service pins the admitted definition revision.
   * Both icechunk and zarr_v3 definitions can be created. If the admitted
   * selection resolves to no source assets, the build fails asynchronously;
   * the operation monitor reports Failed.
   */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Reuses the existing INMA operation monitor and action headers."
  @added(Versions.v2027_03_24_preview)
  @post
  @route("{cubeId}:create")
  @pollingOperation(getDatacubeOperationStatus)
  @useFinalStateVia("operation-location")
  create(
    ...DatacubeActionParameters,

    /** Empty or omitted. Build options come from the saved definition. */
    @body body?: DatacubeCreateContent,
  ):
    | DatacubeAcceptedResult
    | DatacubeNotFound
    | DatacubeConflict
    | DatacubePreconditionFailed
    | DatacubeRepeatabilityNotSupported
    | ErrorResponse;

  /**
   * Re-evaluate the named items in an existing Icechunk asset. Requires catalog
   * contributor permission. Use reconcile instead when membership changes are
   * unknown or the source policy changed. Requires a definition-managed
   * Icechunk asset with the saved layout; zarr_v3 cubes support create only,
   * so this action returns 409 for them.
   */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Reuses the existing INMA operation monitor and action headers."
  @added(Versions.v2027_03_24_preview)
  @post
  @route("{cubeId}:update")
  @pollingOperation(getDatacubeOperationStatus)
  @useFinalStateVia("operation-location")
  updateItems(
    ...DatacubeActionParameters,

    /** Item identities and, for grouped outputs, an existing group. */
    @body body: DatacubeUpdateContent,
  ):
    | DatacubeAcceptedResult
    | DatacubeNotFound
    | DatacubeConflict
    | DatacubePreconditionFailed
    | DatacubeRepeatabilityNotSupported
    | ErrorResponse;

  /**
   * Reconcile against the complete saved selection, including unknown
   * deletions. Requires catalog contributor permission. For a grouped
   * datacube, reconcile one group at a time; a new group must match groupBy.
   * Requires a definition-managed Icechunk asset with the saved layout;
   * zarr_v3 cubes support create only, so this action returns 409 for them.
   */
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Reuses the existing INMA operation monitor and action headers."
  @added(Versions.v2027_03_24_preview)
  @post
  @route("{cubeId}:reconcile")
  @pollingOperation(getDatacubeOperationStatus)
  @useFinalStateVia("operation-location")
  reconcile(
    ...DatacubeActionParameters,

    /** Output group to reconcile. Omit the body for a flat cube. */
    @body body?: DatacubeReconcileContent,
  ):
    | DatacubeAcceptedResult
    | DatacubeNotFound
    | DatacubeConflict
    | DatacubePreconditionFailed
    | DatacubeRepeatabilityNotSupported
    | ErrorResponse;
}
