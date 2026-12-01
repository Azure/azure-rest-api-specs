import { REVIEW_REQUIRED_LABELS } from "../../../shared/src/breaking-change.ts";
import { TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL } from "../label.ts";
import { TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER } from "../typespec-suppressions/suppressions-comment.ts";
import type { PrFeedbackDocument } from "./schema.ts";

export const TYPESPEC_SUPPRESSIONS_WORKFLOW_PATH =
  ".github/workflows/typespec-suppressions-code.yaml" as const;
export const SWAGGER_BREAKING_CHANGE_WORKFLOW_PATH =
  ".github/workflows/breaking-change-code.yaml" as const;
export const CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_PATH =
  ".github/workflows/breaking-change-cross-version-code.yaml" as const;

export type PrFeedbackWorkflowMode =
  | "declarative"
  | "breaking-change-pair"
  | "typespec-suppressions";

/**
 * Base-branch per-workflow allowlist policy keyed strictly by `workflow_run.path`.
 *
 * Label allowlists are asymmetric (`allowedLabelsToAdd` vs `allowedLabelsToRemove`):
 * untrusted `pull_request` analyzers may never add protected or approval labels.
 */
export type PrFeedbackWorkflowPolicy = {
  readonly workflowPath: string;
  readonly mode: PrFeedbackWorkflowMode;
  readonly allowedCommentMarkers: readonly string[];
  readonly allowedLabelsToAdd: readonly string[];
  readonly allowedLabelsToRemove: readonly string[];
};

const BREAKING_CHANGE_REVIEW_LABELS = [
  REVIEW_REQUIRED_LABELS.BREAKING_CHANGE,
  REVIEW_REQUIRED_LABELS.VERSIONING,
] as const;

export const PR_FEEDBACK_WORKFLOW_POLICIES: readonly PrFeedbackWorkflowPolicy[] = [
  {
    workflowPath: TYPESPEC_SUPPRESSIONS_WORKFLOW_PATH,
    mode: "typespec-suppressions",
    allowedCommentMarkers: [TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER],
    // Never allow untrusted feedback to add or remove `typespec-suppressions-approved`;
    // stale-approval invalidation is owned exclusively by trusted code.
    allowedLabelsToAdd: [TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL],
    allowedLabelsToRemove: [TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL],
  },
  {
    workflowPath: SWAGGER_BREAKING_CHANGE_WORKFLOW_PATH,
    mode: "breaking-change-pair",
    allowedCommentMarkers: [],
    allowedLabelsToAdd: BREAKING_CHANGE_REVIEW_LABELS,
    allowedLabelsToRemove: BREAKING_CHANGE_REVIEW_LABELS,
  },
  {
    workflowPath: CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_PATH,
    mode: "breaking-change-pair",
    allowedCommentMarkers: [],
    allowedLabelsToAdd: BREAKING_CHANGE_REVIEW_LABELS,
    allowedLabelsToRemove: BREAKING_CHANGE_REVIEW_LABELS,
  },
];

export function getPrFeedbackPolicy(
  workflowPath: string | null | undefined,
  policies: readonly PrFeedbackWorkflowPolicy[] = PR_FEEDBACK_WORKFLOW_POLICIES,
): PrFeedbackWorkflowPolicy | undefined {
  if (!workflowPath) {
    return undefined;
  }
  return policies.find((policy) => policy.workflowPath === workflowPath);
}

/**
 * Enforces a base-branch per-workflow allowlist against a parsed `pr-feedback.json` document.
 * Rejects any disallowed comment marker or disallowed label addition/removal.
 */
export function enforcePrFeedbackPolicy(
  document: PrFeedbackDocument,
  policy: PrFeedbackWorkflowPolicy,
): PrFeedbackDocument {
  const allowedMarkers = new Set(policy.allowedCommentMarkers);
  for (const comment of document.comments) {
    if (!allowedMarkers.has(comment.marker)) {
      throw new Error(
        `Workflow '${policy.workflowPath}' is not allowed to manage comment marker '${comment.marker}'`,
      );
    }
  }

  const allowedAdd = new Set(policy.allowedLabelsToAdd);
  for (const label of document.labels.add) {
    if (!allowedAdd.has(label)) {
      throw new Error(`Workflow '${policy.workflowPath}' is not allowed to add label '${label}'`);
    }
  }

  const allowedRemove = new Set(policy.allowedLabelsToRemove);
  for (const label of document.labels.remove) {
    if (!allowedRemove.has(label)) {
      throw new Error(
        `Workflow '${policy.workflowPath}' is not allowed to remove label '${label}'`,
      );
    }
  }

  return document;
}

export function getPolicyAllowedAddLabels(
  policies: readonly PrFeedbackWorkflowPolicy[] = PR_FEEDBACK_WORKFLOW_POLICIES,
): string[] {
  return [...new Set(policies.flatMap((policy) => policy.allowedLabelsToAdd))];
}
