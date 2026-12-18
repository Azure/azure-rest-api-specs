import "./inma.tsp";
import "./models.common.versions.tsp";

using TypeSpec.Versioning;
using TypeSpec.OpenAPI;

namespace Microsoft.PlanetaryComputer;

/** Collection asset identifier. */
@added(Versions.v2027_03_24_preview)
@minLength(1)
@maxLength(128)
@pattern("^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$")
scalar DatacubeAssetId extends string;

/** Exact relative group path, preserving Unicode, spaces, and case. */
@added(Versions.v2027_03_24_preview)
@minLength(1)
@pattern("^(?!(?:[^/]+/)*(?:\\.|\\.\\.|_array_wizard)(?:/|$))[^/\\\\]+(?:/[^/\\\\]+)*$")
scalar DatacubeGroupPath extends string;

/** Source identifier or property name containing at least one non-whitespace character. */
@added(Versions.v2027_03_24_preview)
@minLength(1)
@pattern("[^\\u0009-\\u000D\\u0020\\u0085\\u00A0\\u1680\\u2000-\\u200A\\u2028\\u2029\\u202F\\u205F\\u3000]")
scalar DatacubeSourceName extends string;

/** Source item identifier. The service limits it to 1024 UTF-16 code units. */
@added(Versions.v2027_03_24_preview)
@maxLength(1024)
scalar DatacubeItemId extends DatacubeSourceName;

/** The selection of item assets to include in a datacube. */
@added(Versions.v2027_03_24_preview)
@extension("additionalProperties", false)
model DatacubeSource {
  /** Source collection in this catalog. Defaults to the route's collection. */
  collectionId?: DatacubeSourceName;

  /** Exact native dataset group. Immutable once the asset is published. */
  group?: DatacubeGroupPath;

  /** Asset keys to read from each item. Empty selects all item assets. */
  assetKeys?: DatacubeSourceName[] = #[];

  /** CQL2 JSON filter. A definition can be saved even if the selection matches no source assets. */
  #suppress "@azure-tools/typespec-azure-core/bad-record-type" "CQL2 JSON contains nested expressions and values of different types."
  filter?: Record<unknown>;

  /** Item properties to sort by, ascending. Empty orders by item ID. */
  sortBy?: DatacubeSourceName[] = #[];

  /** Skip missing selected asset keys, not authentication, transport, or parsing failures. */
  skipMissingAssets?: boolean = false;
}

/** Coordinate source for the concatenation axis. */
#suppress "@azure-tools/typespec-azure-core/no-closed-literal-union" "INMA validates this closed set of coordinate sources."
@added(Versions.v2027_03_24_preview)
union DatacubeConcatDimensionSource {
  /** Use the source file's coordinate. */
  Asset: "asset",

  /** Use the STAC item timestamp. */
  Stac: "stac",
}

/**
 * Datacube storage format. icechunk supports create, update and reconcile.
 * zarr_v3 supports create only; update and reconcile return 409.
 */
@added(Versions.v2027_03_24_preview)
union DatacubeFormat {
  string,
  DatacubeWriteFormat,
}

/** Datacube storage formats accepted in definition writes. */
#suppress "@azure-tools/typespec-azure-core/no-closed-literal-union" "INMA validates this closed set of storage formats on writes."
@added(Versions.v2027_03_24_preview)
union DatacubeWriteFormat {
  /** Virtual Icechunk store that references the source bytes in place. */
  Icechunk: "icechunk",

  /**
   * Materialized Zarr v3 store that decodes the source bytes into a store
   * that stands on its own. Supports create only; update and reconcile
   * return 409.
   */
  ZarrV3: "zarr_v3",
}

/** Zarr v3 codec name. */
@added(Versions.v2027_03_24_preview)
union DatacubeCodecName {
  string,
  DatacubeWriteCodecName,
}

/** Zarr v3 codec names accepted in definition writes. */
#suppress "@azure-tools/typespec-azure-core/no-closed-literal-union" "INMA validates this closed set of codec names on writes."
@added(Versions.v2027_03_24_preview)
union DatacubeWriteCodecName {
  /** Zstandard compression. */
  Zstd: "zstd",

  /** Gzip compression. */
  Gzip: "gzip",

  /** Blosc compression. */
  Blosc: "blosc",

  /** CRC32C checksum. */
  Crc32c: "crc32c",
}

/** One codec in a materialized Zarr v3 compression pipeline. */
@added(Versions.v2027_03_24_preview)
@extension("additionalProperties", false)
model DatacubeCodec {
  /** Codec name. Supported values are zstd, gzip, blosc and crc32c. */
  name: DatacubeCodecName;

  /** Codec configuration, passed to the Zarr v3 codec. */
  #suppress "@azure-tools/typespec-azure-core/bad-record-type" "Zarr v3 codec configuration is codec-specific and contains values of different types."
  configuration?: Record<unknown>;
}

/** Chunk length along one dimension. A chunk spans at least one element. */
@added(Versions.v2027_03_24_preview)
@minValue(1)
scalar DatacubeChunkLength extends int32;

/**
 * Storage layout of a materialized cube. Only valid when format is zarr_v3;
 * an Icechunk store references its sources' own chunks and codecs, so the
 * service rejects encoding for icechunk with 400.
 */
@added(Versions.v2027_03_24_preview)
@extension("additionalProperties", false)
model DatacubeEncoding {
  /** Chunk length per dimension name. Dimensions left out keep the length the sources suggest. */
  chunks?: Record<DatacubeChunkLength>;

  /** Compression pipeline. Omit to keep the sources' encoding; send an empty list to store uncompressed. */
  codecs?: DatacubeCodec[];
}

/** Saved source selection and layout for a datacube. */
#suppress "@azure-tools/typespec-azure-core/no-nullable" "INMA accepts explicit null for these optional definition fields."
@added(Versions.v2027_03_24_preview)
@extension("additionalProperties", false)
model DatacubeDefinition {
  /** Display title. */
  @maxLength(1024)
  title?: string | null;

  /** Human-readable description. */
  @maxLength(8192)
  description?: string | null;

  /** Omit to select all item assets in the route's collection. */
  source?: DatacubeSource | null;

  /** Explicit dimension along which to concatenate the source data. */
  concatDimension: DatacubeSourceName;

  /**
   * "asset" uses the source coordinate. "stac" creates a new axis from each
   * item's timezone-aware properties.datetime, converted to UTC. The build
   * fails if a timestamp is missing or invalid, or the axis already exists.
   */
  concatDimensionSource?: DatacubeConcatDimensionSource = "asset";

  /** Source variables to include. Omit to include every variable. */
  variables?: string[];

  /**
   * Output store format. icechunk references the source bytes in place and
   * supports create, update and reconcile. zarr_v3 materializes a standalone
   * store and supports create only.
   */
  format?: DatacubeFormat = "icechunk";

  /**
   * Ordered, unique STAC property names for independent output groups. Omit
   * for a flat cube. Grouped cubes support only icechunk; the service rejects
   * groupBy for zarr_v3 with 400.
   */
  @minItems(1)
  @extension("uniqueItems", true)
  groupBy?: DatacubeSourceName[];

  /** Output encoding applied to every variable. Only valid when format is zarr_v3. */
  encoding?: DatacubeEncoding;

  /** Per-variable encoding overrides, keyed by variable name. Only valid when format is zarr_v3. */
  variableEncoding?: Record<DatacubeEncoding>;
}

/** Definition to save without building a datacube. */
@added(Versions.v2027_03_24_preview)
@extension("additionalProperties", false)
model DatacubeDefinitionContent {
  ...OmitProperties<
    DatacubeDefinition,
    "format" | "encoding" | "variableEncoding"
  >;

  /** Output store format. Defaults to icechunk. */
  format?: DatacubeWriteFormat = "icechunk";

  /** Output encoding applied to every variable. Only valid when format is zarr_v3. */
  encoding?: DatacubeEncodingContent;

  /** Per-variable encoding overrides, keyed by variable name. Only valid when format is zarr_v3. */
  variableEncoding?: Record<DatacubeEncodingContent>;
}

/** Storage layout for a materialized Zarr v3 cube. */
@added(Versions.v2027_03_24_preview)
@extension("additionalProperties", false)
model DatacubeEncodingContent {
  ...OmitProperties<DatacubeEncoding, "codecs">;

  /** Compression pipeline. Omit to keep the sources' encoding; send an empty list to store uncompressed. */
  codecs?: DatacubeCodecContent[];
}

/** One codec to write in a materialized Zarr v3 compression pipeline. */
@added(Versions.v2027_03_24_preview)
@extension("additionalProperties", false)
model DatacubeCodecContent {
  ...OmitProperties<DatacubeCodec, "name">;

  /** Codec name. Supported values are zstd, gzip, blosc and crc32c. */
  name: DatacubeWriteCodecName;
}

/** Changes to apply to an existing source selection. Null removes a property. */
#suppress "@azure-tools/typespec-azure-core/no-nullable" "JSON Merge Patch distinguishes null (remove) from omission (unchanged)."
@added(Versions.v2027_03_24_preview)
@extension("additionalProperties", false)
model DatacubeSourcePatch {
  /** Change the source collection. */
  collectionId?: DatacubeSource.collectionId | null;

  /** Change the selected native dataset group. */
  group?: DatacubeSource.group | null;

  /** Replace the selected asset keys. */
  assetKeys?: DatacubeSource.assetKeys | null;

  /** Update the CQL2 JSON filter. */
  filter?: DatacubeSource.filter | null;

  /** Replace the sort properties. */
  sortBy?: DatacubeSource.sortBy | null;

  /** Change whether to skip missing selected asset keys. */
  skipMissingAssets?: DatacubeSource.skipMissingAssets | null;
}

/** Changes to apply to an existing datacube definition. Null removes a property before validation. */
#suppress "@azure-tools/typespec-azure-core/no-nullable" "JSON Merge Patch distinguishes null (remove) from omission (unchanged)."
@added(Versions.v2027_03_24_preview)
@extension("additionalProperties", false)
model DatacubeDefinitionPatch {
  ...OmitProperties<
    OptionalProperties<DatacubeDefinition>,
    | "source"
    | "concatDimensionSource"
    | "variables"
    | "format"
    | "groupBy"
    | "encoding"
    | "variableEncoding"
  >;

  /** Update or remove the source selection. */
  source?: DatacubeSourcePatch | null;

  /** Change the coordinate source or restore the default. */
  #suppress "@azure-tools/typespec-azure-core/no-closed-literal-union" "Only the runtime's coordinate sources and merge-patch null are valid."
  concatDimensionSource?: DatacubeConcatDimensionSource | null;

  /** Replace the selected source variables. */
  variables?: DatacubeDefinition.variables | null;

  /** Change the output store format or restore the default icechunk. */
  #suppress "@azure-tools/typespec-azure-core/no-closed-literal-union" "Only supported write formats and merge-patch null are valid."
  format?: DatacubeWriteFormat | null;

  /** Replace the ordered STAC properties that define the output groups. */
  @minItems(1)
  @extension("uniqueItems", true)
  groupBy?: DatacubeSourceName[] | null;

  /** Update or remove the output encoding. Only valid when the resulting format is zarr_v3. */
  encoding?: DatacubeEncodingPatch | null;

  /**
   * Update or remove the per-variable encoding overrides. Set a named entry
   * to null to remove that variable's override; omitted entries are unchanged.
   * Only valid when the resulting format is zarr_v3.
   */
  variableEncoding?: Record<DatacubeEncodingPatch | null> | null;
}

/** Changes to apply to a materialized Zarr v3 encoding. Null removes a property. */
#suppress "@azure-tools/typespec-azure-core/no-nullable" "JSON Merge Patch distinguishes null (remove) from omission (unchanged)."
@added(Versions.v2027_03_24_preview)
@extension("additionalProperties", false)
model DatacubeEncodingPatch {
  /**
   * Update or remove chunk lengths per dimension name. Set a named entry to
   * null to remove its override; omitted entries are unchanged.
   */
  chunks?: Record<DatacubeChunkLength | null> | null;

  /** Replace or remove the compression pipeline. */
  codecs?: DatacubeEncodingContent.codecs | null;
}

/** A saved definition and the current state of its independently published asset. */
@added(Versions.v2027_03_24_preview)
model Datacube {
  /** Identifier of the definition and its published collection asset. */
  id: DatacubeAssetId;

  /** Saved source selection and layout. */
  definition: DatacubeDefinition;

  /** Revision of the saved selection and layout. Not the HTTP ETag. */
  revision: Azure.Core.uuid;

  /** Whether the output asset exists. */
  assetExists: boolean;

  /** Whether the saved selection must be reconciled before an incremental update. */
  requiresReconciliation: boolean;

  /** Active maintenance operation, if any. */
  activeOperationId?: Azure.Core.uuid;
}

/** An exact STAC item identity, including an item that has been deleted. */
@added(Versions.v2027_03_24_preview)
@extension("additionalProperties", false)
model DatacubeItem {
  /** Defaults to the definition's source collection, not the route's collection. */
  collectionId?: DatacubeSourceName;

  /** Item identifier in the source collection. */
  itemId: DatacubeItemId;
}

/** Start a build using the saved definition without overrides. */
@added(Versions.v2027_03_24_preview)
@extension("additionalProperties", false)
model DatacubeCreateContent {}

/** Re-evaluate only the named items against the saved definition. */
@added(Versions.v2027_03_24_preview)
@extension("additionalProperties", false)
model DatacubeUpdateContent {
  /** Required for a grouped cube; omit for a flat cube. Only this output group is affected. */
  group?: DatacubeGroupPath;

  /** Unique items in the definition's source collection. Contributions outside this list are preserved. */
  @minItems(1)
  @maxItems(128)
  @extension("uniqueItems", true)
  items: DatacubeItem[];
}

/** Reconcile the complete saved selection for a flat cube or a single grouped output. */
@added(Versions.v2027_03_24_preview)
@extension("additionalProperties", false)
model DatacubeReconcileContent {
  /** Required for a grouped cube; omit for a flat cube. Can name a new group matching groupBy. */
  group?: DatacubeGroupPath;
}
