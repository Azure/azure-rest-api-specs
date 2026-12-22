// --------------------------------------------------------------------------------------------
// Copyright (c) Microsoft Corporation. All rights reserved.
// Licensed under the MIT License. See License.txt in the project root for license information.
// --------------------------------------------------------------------------------------------

import "./models-jobs.tsp";

using TypeSpec.Http;
using TypeSpec.Versioning;

namespace Quantum.Workspace;

/** The existing job creation properties, without client-supplied storage locations. */
#suppress "@azure-tools/typespec-autorest/unsupported-multipart-type" "Swagger 2 cannot represent a structured JSON multipart part; it emits properties as a string. Keep the typed JSON model for direct TypeSpec SDK generation."
@added(QuantumWorkspaceAPIVersion.v2026_11_01_preview)
model JobCreateProperties {
  ...Create<{
    ...JobDetails;
  }>;
}

/** A job submission. Input is streamed as bytes rather than base64. */
@added(QuantumWorkspaceAPIVersion.v2026_11_01_preview)
model JobSubmission {
  /** The JSON job properties, sent with Content-Type application/json. */
  properties: HttpPart<JobCreateProperties>;

  /** The binary input. */
  input: HttpPart<TypeSpec.Http.File<"application/octet-stream">>;
}

/** A single-file artifact upload. */
@added(QuantumWorkspaceAPIVersion.v2026_11_01_preview)
model JobArtifactUpload {
  /**
   * Up to 4 MiB, stored unchanged. A nonblank filename is required but ignored for storage.
   * Circuit visualization expects UTF-8 QDK JSON.
   */
  artifact: HttpPart<TypeSpec.Http.File>;
}

/** A reference to a customer-readable job artifact. */
@added(QuantumWorkspaceAPIVersion.v2026_11_01_preview)
model JobArtifact {
  /**
   * The hierarchical artifact-relative path.
   * Use this value as the path parameter when retrieving the artifact.
   */
  id: string;

  /** An opaque entity tag that changes when the artifact's content changes. */
  etag?: Azure.Core.eTag;

  /** The artifact size in bytes. */
  contentLength?: int64;

  /** The time when the artifact was last modified. */
  lastModifiedTime?: utcDateTime;
}

/** A page of customer-readable artifact references. */
@added(QuantumWorkspaceAPIVersion.v2026_11_01_preview)
model ArtifactListResult {
  /** The artifact references on this page. */
  @pageItems
  value: JobArtifact[];

  /** The opaque link to the next page, omitted on the final page. */
  @nextLink
  nextLink?: url;
}

/** Raw file bytes and representation headers, streamed through the service. */
@added(QuantumWorkspaceAPIVersion.v2026_11_01_preview)
model JobArtifactContentResult {
  /** The file was read successfully. */
  @statusCode
  statusCode: 200;

  /** The raw file payload with its actual media type. */
  @bodyRoot
  file: TypeSpec.Http.File;

  /** The length of the returned file contents in bytes. */
  @header("Content-Length")
  contentLength?: int64;

  /** An opaque entity tag for the returned content. */
  @header("ETag")
  eTag?: Azure.Core.eTag;

  /** The time when the artifact was last modified. */
  @encode("rfc7231")
  @header("Last-Modified")
  lastModified?: utcDateTime;

  /** The content encoding, when the stored file is encoded. */
  @header("Content-Encoding")
  contentEncoding?: string;
}
