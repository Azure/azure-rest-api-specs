import { Unzip, UnzipInflate, UnzipPassThrough } from "fflate";
import { PER_PAGE_MAX } from "../../../shared/src/github.ts";
import { byDate, invert } from "../../../shared/src/sort.ts";
import type { Core, GitHub } from "@azure-tools/github-core/github";

const ZIP_PUSH_CHUNK_BYTES = 16 * 1024;

export type WorkflowRunArtifactRecord = {
  id: number;
  name: string;
  size_in_bytes?: number;
  updated_at?: string | null;
  expired?: boolean;
};

export type WorkflowRunArtifactsCache = {
  get: (runId: number) => Promise<WorkflowRunArtifactRecord[]>;
};

/**
 * Caches `listWorkflowRunArtifacts` per `runId` across PR feedback reconciliation and status sync
 * so each workflow run's artifact inventory is fetched at most once.
 */
export function createWorkflowRunArtifactsCache(
  github: GitHub,
  owner: string,
  repo: string,
): WorkflowRunArtifactsCache {
  const byRunId = new Map<number, WorkflowRunArtifactRecord[]>();

  return {
    async get(runId: number): Promise<WorkflowRunArtifactRecord[]> {
      const existing = byRunId.get(runId);
      if (existing) {
        return existing;
      }
      const artifacts = (await github.paginate(github.rest.actions.listWorkflowRunArtifacts, {
        owner,
        repo,
        run_id: runId,
        per_page: PER_PAGE_MAX,
      })) as WorkflowRunArtifactRecord[];
      byRunId.set(runId, artifacts);
      return artifacts;
    },
  };
}

function validateZipEntryName(name: string): void {
  if (
    name.length === 0 ||
    name.startsWith("/") ||
    name.startsWith("\\") ||
    /^[A-Za-z]:/.test(name) ||
    name.includes("\\") ||
    name.split("/").some((segment) => segment === "." || segment === "..") ||
    [...name].some((character) => {
      const codePoint = character.codePointAt(0) ?? 0;
      return codePoint <= 0x1f || codePoint === 0x7f;
    })
  ) {
    throw new Error(`Unsafe ZIP entry name '${name}'`);
  }
}

/**
 * Pure, zip-bomb-safe extractor for a single UTF-8 file from a GitHub Actions ZIP artifact.
 *
 * Enforces `maxArchiveBytes` BEFORE inspecting or unzipping the archive, then streams
 * decompression in bounded slices so forged central-directory sizes cannot expand past
 * `maxUncompressedBytes`.
 */
export function extractSingleFileFromZip(
  zipBytes: Uint8Array,
  {
    expectedFileName,
    maxArchiveBytes,
    maxUncompressedBytes,
  }: {
    expectedFileName?: string;
    maxArchiveBytes: number;
    maxUncompressedBytes: number;
  },
): string {
  if (zipBytes.byteLength > maxArchiveBytes) {
    throw new Error(
      `Artifact ZIP archive (${zipBytes.byteLength} bytes) exceeds maximum size of ${maxArchiveBytes} bytes`,
    );
  }
  if (zipBytes.byteLength === 0) {
    throw new Error("Artifact ZIP archive is empty");
  }

  let matchedFileName: string | undefined;
  let matchedChunks: Uint8Array[] = [];
  let matchedBytes = 0;
  let fileEntryCount = 0;
  let streamError: Error | undefined;

  const unzip = new Unzip();
  unzip.register(UnzipPassThrough);
  unzip.register(UnzipInflate);

  unzip.onfile = (file) => {
    if (streamError) {
      return;
    }
    try {
      validateZipEntryName(file.name);
      if (file.name.endsWith("/")) {
        return;
      }

      fileEntryCount += 1;
      if (expectedFileName === undefined && fileEntryCount > 1) {
        throw new Error("Expected a single-file ZIP archive, but found multiple files");
      }

      const isTarget = expectedFileName === undefined || file.name === expectedFileName;
      if (!isTarget) {
        return;
      }
      if (matchedFileName !== undefined) {
        throw new Error(`Duplicate ZIP entry '${file.name}'`);
      }
      if (file.originalSize !== undefined && file.originalSize > maxUncompressedBytes) {
        throw new Error(
          `ZIP entry '${file.name}' declared size (${file.originalSize} bytes) exceeds maximum of ${maxUncompressedBytes} bytes`,
        );
      }

      matchedFileName = file.name;
      matchedChunks = [];
      matchedBytes = 0;

      file.ondata = (err, chunk) => {
        if (streamError) {
          return;
        }
        if (err) {
          streamError = new Error(`Failed to decompress ZIP entry '${file.name}'`, { cause: err });
          return;
        }
        matchedBytes += chunk.byteLength;
        if (matchedBytes > maxUncompressedBytes) {
          streamError = new Error(
            `Decompressed ZIP entry '${file.name}' exceeds maximum size of ${maxUncompressedBytes} bytes`,
          );
          return;
        }
        matchedChunks.push(chunk);
      };

      file.start();
    } catch (error) {
      streamError = error instanceof Error ? error : new Error(String(error));
    }
  };

  try {
    for (let offset = 0; offset < zipBytes.byteLength; offset += ZIP_PUSH_CHUNK_BYTES) {
      const end = Math.min(offset + ZIP_PUSH_CHUNK_BYTES, zipBytes.byteLength);
      unzip.push(zipBytes.subarray(offset, end), end === zipBytes.byteLength);
      if (streamError) {
        throw streamError;
      }
    }
  } catch (error) {
    if (streamError) {
      throw streamError;
    }
    throw new Error("Failed to read artifact ZIP archive", { cause: error });
  }

  if (streamError) {
    throw streamError;
  }

  if (matchedFileName === undefined) {
    throw new Error(
      expectedFileName
        ? `Expected file '${expectedFileName}' not found in artifact ZIP archive`
        : "No files found in artifact ZIP archive",
    );
  }

  const combined = new Uint8Array(matchedBytes);
  let writeOffset = 0;
  for (const chunk of matchedChunks) {
    combined.set(chunk, writeOffset);
    writeOffset += chunk.byteLength;
  }

  return new TextDecoder("utf-8", { fatal: true }).decode(combined);
}

async function readDownloadDataWithLimit(data: unknown, maxBytes: number): Promise<Uint8Array> {
  if (data instanceof Uint8Array) {
    if (data.byteLength > maxBytes) {
      throw new Error(
        `Downloaded artifact (${data.byteLength} bytes) exceeds maximum size of ${maxBytes} bytes`,
      );
    }
    return data;
  }

  if (data instanceof ArrayBuffer) {
    if (data.byteLength > maxBytes) {
      throw new Error(
        `Downloaded artifact (${data.byteLength} bytes) exceeds maximum size of ${maxBytes} bytes`,
      );
    }
    return new Uint8Array(data);
  }

  if (data instanceof ReadableStream) {
    const reader = data.getReader() as ReadableStreamDefaultReader<Uint8Array>;
    const chunks: Uint8Array[] = [];
    let totalBytes = 0;
    while (true) {
      const { done, value } = await reader.read();
      if (done) {
        break;
      }
      totalBytes += value.byteLength;
      if (totalBytes > maxBytes) {
        await reader.cancel();
        throw new Error(`Downloaded artifact exceeds maximum size of ${maxBytes} bytes`);
      }
      chunks.push(value);
    }
    const bytes = new Uint8Array(totalBytes);
    let offset = 0;
    for (const chunk of chunks) {
      bytes.set(chunk, offset);
      offset += chunk.byteLength;
    }
    return bytes;
  }

  throw new Error("Unexpected artifact download response payload");
}

/**
 * Downloads and extracts a single UTF-8 text file from a workflow run's named ZIP artifact,
 * enforcing strict archive and decompressed byte caps before unzipping.
 *
 * Returns `undefined` when no artifact with `artifactName` exists on the run.
 */
export async function downloadBoundedArtifactText({
  github,
  core,
  owner,
  repo,
  runId,
  artifactName,
  expectedFileName,
  maxArchiveBytes,
  maxUncompressedBytes,
  artifactsCache,
}: {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  runId: number;
  artifactName: string;
  expectedFileName?: string;
  maxArchiveBytes: number;
  maxUncompressedBytes: number;
  artifactsCache?: WorkflowRunArtifactsCache;
}): Promise<string | undefined> {
  const allArtifacts = artifactsCache
    ? await artifactsCache.get(runId)
    : ((await github.paginate(github.rest.actions.listWorkflowRunArtifacts, {
        owner,
        repo,
        run_id: runId,
        name: artifactName,
        per_page: PER_PAGE_MAX,
      })) as WorkflowRunArtifactRecord[]);

  const matching = allArtifacts
    .filter((item) => item.name === artifactName && !item.expired)
    .sort(invert(byDate((item) => item.updated_at || "1970")));

  const artifact = matching[0];
  if (!artifact) {
    return undefined;
  }

  if (typeof artifact.size_in_bytes === "number" && artifact.size_in_bytes > maxArchiveBytes) {
    throw new Error(
      `Artifact '${artifactName}' (ID ${artifact.id}, ${artifact.size_in_bytes} bytes) exceeds maximum size of ${maxArchiveBytes} bytes`,
    );
  }

  const download = await github.rest.actions.downloadArtifact({
    owner,
    repo,
    artifact_id: artifact.id,
    archive_format: "zip",
  });

  const zipBytes = await readDownloadDataWithLimit(download.data, maxArchiveBytes);
  core.info(
    `Downloaded ${artifactName} artifact ID: ${artifact.id} (${zipBytes.byteLength} bytes)`,
  );

  return extractSingleFileFromZip(zipBytes, {
    expectedFileName,
    maxArchiveBytes,
    maxUncompressedBytes,
  });
}
