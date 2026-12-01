import * as z from "zod";

export const PR_FEEDBACK_SCHEMA_VERSION = 1 as const;
export const PR_FEEDBACK_ARTIFACT_NAME = "pr-feedback" as const;
export const PR_FEEDBACK_FILE_NAME = "pr-feedback.json" as const;

export const MAX_PR_FEEDBACK_ARCHIVE_BYTES = 512 * 1024;
export const MAX_PR_FEEDBACK_JSON_BYTES = 256 * 1024;
export const MAX_PR_FEEDBACK_COMMENT_BODY_CHARS = 65_000;

const COMMENT_MARKER_PATTERN = /^[A-Za-z0-9][A-Za-z0-9._:-]{0,127}$/;

const CommentMarkerSchema = z
  .string()
  .regex(
    COMMENT_MARKER_PATTERN,
    "Comment marker must start with an alphanumeric character and contain only [A-Za-z0-9._:-] (max 128 chars)",
  );

const CommentBodySchema = z
  .string()
  .min(1, "Comment body must not be empty")
  .max(
    MAX_PR_FEEDBACK_COMMENT_BODY_CHARS,
    `Comment body must not exceed ${MAX_PR_FEEDBACK_COMMENT_BODY_CHARS} characters`,
  )
  .refine(
    (body) => !body.includes("<!--"),
    "Untrusted PR feedback comment bodies must not contain HTML comments ('<!--')",
  );

const LabelNameSchema = z
  .string()
  .min(1, "Label name must not be empty")
  .max(100, "Label name must not exceed 100 characters")
  .refine((name) => name.trim() === name, "Label name must not have leading or trailing spaces");

export const PrFeedbackCommentActionSchema = z.discriminatedUnion("action", [
  z
    .object({
      marker: CommentMarkerSchema,
      action: z.literal("upsert"),
      body: CommentBodySchema,
    })
    .strict(),
  z
    .object({
      marker: CommentMarkerSchema,
      action: z.literal("resolve"),
      body: CommentBodySchema,
    })
    .strict(),
  z
    .object({
      marker: CommentMarkerSchema,
      action: z.literal("delete"),
    })
    .strict(),
]);

export const PrFeedbackLabelsSchema = z
  .object({
    add: z.array(LabelNameSchema).max(50).optional().default([]),
    remove: z.array(LabelNameSchema).max(50).optional().default([]),
  })
  .strict();

export const PrFeedbackSchema = z
  .object({
    schemaVersion: z.literal(PR_FEEDBACK_SCHEMA_VERSION),
    comments: z.array(PrFeedbackCommentActionSchema).max(10).optional().default([]),
    labels: PrFeedbackLabelsSchema.optional().default({ add: [], remove: [] }),
  })
  .strict();

export type PrFeedbackCommentAction = z.infer<typeof PrFeedbackCommentActionSchema>;
export type PrFeedbackLabels = z.infer<typeof PrFeedbackLabelsSchema>;
export type PrFeedbackDocument = z.infer<typeof PrFeedbackSchema>;

/**
 * Pure parser and structural validator for a `pr-feedback.json` artifact payload.
 * Rejects unknown properties (including any PR identity fields), invalid markers,
 * embedded HTML comments, duplicate comment markers, and conflicting add/remove labels.
 */
export function parsePrFeedbackArtifact(rawJson: string): PrFeedbackDocument {
  if (Buffer.byteLength(rawJson, "utf8") > MAX_PR_FEEDBACK_JSON_BYTES) {
    throw new Error(`pr-feedback.json exceeds maximum size of ${MAX_PR_FEEDBACK_JSON_BYTES} bytes`);
  }

  let parsedJson: unknown;
  try {
    parsedJson = JSON.parse(rawJson);
  } catch (error) {
    throw new Error("pr-feedback.json is not valid JSON", { cause: error });
  }

  const parsed = PrFeedbackSchema.parse(parsedJson);

  const seenMarkers = new Set<string>();
  for (const comment of parsed.comments) {
    if (seenMarkers.has(comment.marker)) {
      throw new Error(`Duplicate comment marker '${comment.marker}' in pr-feedback.json`);
    }
    seenMarkers.add(comment.marker);
  }

  const dedupedAdd = [...new Set(parsed.labels.add)];
  const dedupedRemove = [...new Set(parsed.labels.remove)];
  const addSet = new Set(dedupedAdd);
  const overlapping = dedupedRemove.filter((label) => addSet.has(label));
  if (overlapping.length > 0) {
    throw new Error(
      `Labels cannot appear in both add and remove in pr-feedback.json: ${overlapping.join(", ")}`,
    );
  }

  return {
    schemaVersion: parsed.schemaVersion,
    comments: parsed.comments,
    labels: {
      add: dedupedAdd,
      remove: dedupedRemove,
    },
  };
}
