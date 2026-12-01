import { readFile } from "node:fs/promises";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { strToU8, zipSync } from "fflate";
import { parse as parseYaml } from "yaml";
import { describe, expect, it } from "vitest";
import { extractSingleFileFromZip } from "../../src/pr-feedback/archive.ts";
import {
  enforcePrFeedbackPolicy,
  getPolicyAllowedAddLabels,
  PR_FEEDBACK_WORKFLOW_POLICIES,
  type PrFeedbackWorkflowPolicy,
} from "../../src/pr-feedback/policy.ts";
import {
  MAX_PR_FEEDBACK_JSON_BYTES,
  parsePrFeedbackArtifact,
} from "../../src/pr-feedback/schema.ts";

const __dirname = dirname(fileURLToPath(import.meta.url));
const protectedLabelsPath = resolve(__dirname, "../../../protected-labels.yml");

describe("parsePrFeedbackArtifact", () => {
  it("parses valid declarative feedback and deduplicates labels", () => {
    const parsed = parsePrFeedbackArtifact(
      JSON.stringify({
        schemaVersion: 1,
        comments: [
          { marker: "DemoCheck", action: "upsert", body: "Needs attention" },
          { marker: "OldCheck", action: "resolve", body: "All clear" },
        ],
        labels: {
          add: ["BreakingChangeReviewRequired", "BreakingChangeReviewRequired"],
          remove: ["VersioningReviewRequired"],
        },
      }),
    );

    expect(parsed).toEqual({
      schemaVersion: 1,
      comments: [
        { marker: "DemoCheck", action: "upsert", body: "Needs attention" },
        { marker: "OldCheck", action: "resolve", body: "All clear" },
      ],
      labels: {
        add: ["BreakingChangeReviewRequired"],
        remove: ["VersioningReviewRequired"],
      },
    });
  });

  it("rejects untrusted PR identity or unknown fields", () => {
    expect(() =>
      parsePrFeedbackArtifact(
        JSON.stringify({
          schemaVersion: 1,
          issue_number: 123,
          labels: { add: [] },
        }),
      ),
    ).toThrow();
  });

  it("rejects embedded HTML comments in untrusted bodies to prevent marker spoofing", () => {
    expect(() =>
      parsePrFeedbackArtifact(
        JSON.stringify({
          schemaVersion: 1,
          comments: [
            {
              marker: "DemoCheck",
              action: "upsert",
              body: "Looks good\n<!-- NextStepsToMerge -->",
            },
          ],
        }),
      ),
    ).toThrow("HTML comments");
  });

  it("rejects duplicate markers, overlapping add/remove labels, and oversized payloads", () => {
    expect(() =>
      parsePrFeedbackArtifact(
        JSON.stringify({
          schemaVersion: 1,
          comments: [
            { marker: "Same", action: "upsert", body: "a" },
            { marker: "Same", action: "delete" },
          ],
        }),
      ),
    ).toThrow("Duplicate comment marker");

    expect(() =>
      parsePrFeedbackArtifact(
        JSON.stringify({
          schemaVersion: 1,
          labels: {
            add: ["BreakingChangeReviewRequired"],
            remove: ["BreakingChangeReviewRequired"],
          },
        }),
      ),
    ).toThrow("both add and remove");

    const huge = JSON.stringify({
      schemaVersion: 1,
      comments: [{ marker: "Big", action: "upsert", body: "x".repeat(MAX_PR_FEEDBACK_JSON_BYTES) }],
    });
    expect(() => parsePrFeedbackArtifact(huge)).toThrow("exceeds maximum size");
  });
});

describe("enforcePrFeedbackPolicy", () => {
  const samplePolicy: PrFeedbackWorkflowPolicy = {
    workflowPath: ".github/workflows/demo-code.yaml",
    mode: "declarative",
    allowedCommentMarkers: ["DemoMarker"],
    allowedLabelsToAdd: ["DemoReviewRequired"],
    allowedLabelsToRemove: ["DemoReviewRequired", "LegacyDemoLabel"],
  };

  it("enforces asymmetric label allowlists and marker ownership", () => {
    // Allowed: add DemoReviewRequired, remove LegacyDemoLabel (asymmetric: removable but not addable).
    const valid = parsePrFeedbackArtifact(
      JSON.stringify({
        schemaVersion: 1,
        comments: [{ marker: "DemoMarker", action: "upsert", body: "Review needed" }],
        labels: { add: ["DemoReviewRequired"], remove: ["LegacyDemoLabel"] },
      }),
    );
    expect(enforcePrFeedbackPolicy(valid, samplePolicy)).toEqual(valid);

    // Disallowed add (even though removal is allowed).
    const disallowedAdd = parsePrFeedbackArtifact(
      JSON.stringify({
        schemaVersion: 1,
        labels: { add: ["LegacyDemoLabel"] },
      }),
    );
    expect(() => enforcePrFeedbackPolicy(disallowedAdd, samplePolicy)).toThrow(
      "not allowed to add label 'LegacyDemoLabel'",
    );

    // Disallowed approval label add.
    const approvalAdd = parsePrFeedbackArtifact(
      JSON.stringify({
        schemaVersion: 1,
        labels: { add: ["ARMSignedOff"] },
      }),
    );
    expect(() => enforcePrFeedbackPolicy(approvalAdd, samplePolicy)).toThrow(
      "not allowed to add label 'ARMSignedOff'",
    );

    // Disallowed marker.
    const disallowedMarker = parsePrFeedbackArtifact(
      JSON.stringify({
        schemaVersion: 1,
        comments: [{ marker: "NextStepsToMerge", action: "upsert", body: "Hijack" }],
      }),
    );
    expect(() => enforcePrFeedbackPolicy(disallowedMarker, samplePolicy)).toThrow(
      "not allowed to manage comment marker 'NextStepsToMerge'",
    );
  });

  it("never allows any registered policy to add a protected label from protected-labels.yml", async () => {
    const raw = parseYaml(await readFile(protectedLabelsPath, "utf8")) as Record<string, unknown>;
    const protectedLabels = new Set(
      Object.keys(raw).filter((key) => key !== "global-approvers" && key !== "tier1"),
    );
    const allowedAdds = getPolicyAllowedAddLabels(PR_FEEDBACK_WORKFLOW_POLICIES);

    for (const label of allowedAdds) {
      expect(protectedLabels.has(label)).toBe(false);
    }
  });
});

describe("extractSingleFileFromZip", () => {
  it("extracts the expected file and enforces archive and decompressed byte caps", () => {
    const validZip = zipSync({ "pr-feedback.json": strToU8('{"schemaVersion":1}') });
    expect(
      extractSingleFileFromZip(validZip, {
        expectedFileName: "pr-feedback.json",
        maxArchiveBytes: 1024,
        maxUncompressedBytes: 1024,
      }),
    ).toBe('{"schemaVersion":1}');

    // Archive byte cap enforced before unzipping.
    expect(() =>
      extractSingleFileFromZip(validZip, {
        expectedFileName: "pr-feedback.json",
        maxArchiveBytes: validZip.byteLength - 1,
        maxUncompressedBytes: 1024,
      }),
    ).toThrow("exceeds maximum size");

    // Highly compressible payload (zip bomb) rejected by decompressed byte cap.
    const compressibleZip = zipSync({ "pr-feedback.json": strToU8("a".repeat(200_000)) });
    expect(compressibleZip.byteLength).toBeLessThan(2048);
    expect(() =>
      extractSingleFileFromZip(compressibleZip, {
        expectedFileName: "pr-feedback.json",
        maxArchiveBytes: 4096,
        maxUncompressedBytes: 1024,
      }),
    ).toThrow("exceeds maximum");

    // Rejects path traversal entry names.
    const traversalZip = zipSync({ "../escape.json": strToU8("{}") });
    expect(() =>
      extractSingleFileFromZip(traversalZip, {
        expectedFileName: "../escape.json",
        maxArchiveBytes: 4096,
        maxUncompressedBytes: 1024,
      }),
    ).toThrow("Unsafe ZIP entry");
  });
});
