import {
  deleteStickyComment,
  findCommentByMarker,
  GITHUB_ACTIONS_BOT_LOGIN,
  resolveStickyComment,
  upsertStickyComment,
  type IssueCommentsCache,
} from "@azure-tools/github-core/comment";
import type {
  Context,
  Core,
  GitHub,
  WebhookEvent,
  WorkflowRuns,
} from "@azure-tools/github-core/github";
import { REVIEW_REQUIRED_LABELS } from "../../../shared/src/breaking-change.ts";
import { CheckConclusion, CheckStatus } from "../../../shared/src/github.ts";
import { byDate, invert } from "../../../shared/src/sort.ts";
import {
  TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
  TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
} from "../label.ts";
import { removeLabelIfPresent } from "../package-name-approval/labels.ts";
import {
  formatSuppressionsStateMetadata,
  getSuppressionApprovalDigest,
  MAX_SUPPRESSIONS_REPORT_ARCHIVE_BYTES,
  MAX_SUPPRESSIONS_REPORT_JSON_BYTES,
  parseSuppressionsStateMetadata,
  renderSuppressionsCommentBody,
  shouldInvalidateSuppressionApproval,
  TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER,
  TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME,
  TYPESPEC_SUPPRESSIONS_REPORT_FILE_NAME,
  TYPESPEC_SUPPRESSIONS_RESOLVED_COMMENT_BODY,
  type TypeSpecSuppressionsReport,
} from "../typespec-suppressions/suppressions-comment.ts";
import { downloadBoundedArtifactText, type WorkflowRunArtifactsCache } from "./archive.ts";
import {
  CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_PATH,
  enforcePrFeedbackPolicy,
  PR_FEEDBACK_WORKFLOW_POLICIES,
  SWAGGER_BREAKING_CHANGE_WORKFLOW_PATH,
  TYPESPEC_SUPPRESSIONS_WORKFLOW_PATH,
  type PrFeedbackWorkflowPolicy,
} from "./policy.ts";
import {
  MAX_PR_FEEDBACK_ARCHIVE_BYTES,
  MAX_PR_FEEDBACK_JSON_BYTES,
  parsePrFeedbackArtifact,
  PR_FEEDBACK_ARTIFACT_NAME,
  PR_FEEDBACK_FILE_NAME,
} from "./schema.ts";

const TYPESPEC_SUPPRESSIONS_STATUS_CONTEXT = "TypeSpec Suppressions";

type WorkflowRunItem = WorkflowRuns[number];

type QueuedCommentOperation =
  | {
      workflowPath: string;
      marker: string;
      action: "upsert" | "resolve";
      body: string;
    }
  | {
      workflowPath: string;
      marker: string;
      action: "delete";
    };

export type ReconcilePrFeedbackError = {
  workflowPath: string;
  error: string;
};

export type ReconcilePrFeedbackResult = {
  skippedReason?: "stale-head" | "pr-closed";
  updatedLabels: string[];
  labelsAdded: string[];
  labelsRemoved: string[];
  unverifiedOverrideContexts: Set<string>;
  errors: ReconcilePrFeedbackError[];
};

export type ReconcilePrFeedbackOptions = {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  issueNumber: number;
  headSha: string;
  pr: {
    state?: string;
    head: { sha: string };
    labels: ReadonlyArray<string | { name?: string }>;
  };
  workflowRuns: WorkflowRuns;
  commentsCache: IssueCommentsCache;
  artifactsCache: WorkflowRunArtifactsCache;
  context?: Pick<Context, "eventName" | "payload">;
  policies?: readonly PrFeedbackWorkflowPolicy[];
};

/**
 * Determines whether PR feedback should be reconciled for the incoming event.
 * Runs for completed non-skipped/non-cancelled `workflow_run` events, open
 * `pull_request_target` events, and `workflow_dispatch` (cutover backfill / recovery).
 */
export function shouldReconcilePrFeedbackForEvent(
  context: Pick<Context, "eventName" | "payload">,
): boolean {
  if (context.eventName === "workflow_dispatch") {
    return true;
  }

  if (context.eventName === "workflow_run") {
    const workflowRun = (context.payload as WebhookEvent<"workflow-run">).workflow_run;
    return Boolean(
      workflowRun &&
      workflowRun.conclusion !== CheckConclusion.SKIPPED &&
      workflowRun.conclusion !== CheckConclusion.CANCELLED,
    );
  }

  if (context.eventName === "pull_request_target") {
    const payload = context.payload as WebhookEvent<"pull-request">;
    return payload.pull_request?.state === "open";
  }

  return false;
}

function getTriggeringWorkflowPath(
  context: Pick<Context, "eventName" | "payload"> | undefined,
): string | undefined {
  if (context?.eventName !== "workflow_run") {
    return undefined;
  }
  return (context.payload as WebhookEvent<"workflow-run">).workflow_run?.path;
}

function isExplicitSuppressionsApprovalLabelEvent(
  context: Pick<Context, "eventName" | "payload"> | undefined,
): boolean {
  if (context?.eventName !== "pull_request_target") {
    return false;
  }
  const payload = context.payload as WebhookEvent<"pull-request", "labeled">;
  return (
    (payload.action === "labeled" || payload.action === "unlabeled") &&
    payload.label?.name === TYPESPEC_SUPPRESSIONS_APPROVED_LABEL
  );
}

function extractLabelNames(labels: ReadonlyArray<string | { name?: string }>): string[] {
  const result: string[] = [];
  for (const label of labels) {
    const name = typeof label === "string" ? label : label.name;
    if (name && !result.includes(name)) {
      result.push(name);
    }
  }
  return result;
}

function indexLatestCompletedRunsByPath(workflowRuns: WorkflowRuns): Map<string, WorkflowRunItem> {
  const sorted = workflowRuns
    .filter(
      (run) =>
        Boolean(run.path) &&
        (!run.event || run.event === "pull_request") &&
        run.status === CheckStatus.COMPLETED &&
        run.conclusion !== CheckConclusion.SKIPPED &&
        run.conclusion !== CheckConclusion.CANCELLED,
    )
    .sort(invert(byDate((run) => run.updated_at || "1970")));

  const latestByPath = new Map<string, WorkflowRunItem>();
  for (const run of sorted) {
    if (run.path && !latestByPath.has(run.path)) {
      latestByPath.set(run.path, run);
    }
  }
  return latestByPath;
}

async function readBreakingChangeRunDecision({
  github,
  core,
  owner,
  repo,
  run,
  policy,
  artifactsCache,
}: {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  run: WorkflowRunItem;
  policy: PrFeedbackWorkflowPolicy;
  artifactsCache: WorkflowRunArtifactsCache;
}): Promise<{
  hasAnyArtifact: boolean;
  hasBreakingChange: boolean;
  hasVersioning: boolean;
}> {
  const artifacts = await artifactsCache.get(run.id);
  const hasPrFeedbackArtifact = artifacts.some(
    (artifact) => artifact.name === PR_FEEDBACK_ARTIFACT_NAME && !artifact.expired,
  );

  if (hasPrFeedbackArtifact) {
    const rawJson = await downloadBoundedArtifactText({
      github,
      core,
      owner,
      repo,
      runId: run.id,
      artifactName: PR_FEEDBACK_ARTIFACT_NAME,
      expectedFileName: PR_FEEDBACK_FILE_NAME,
      maxArchiveBytes: MAX_PR_FEEDBACK_ARCHIVE_BYTES,
      maxUncompressedBytes: MAX_PR_FEEDBACK_JSON_BYTES,
      artifactsCache,
    });
    if (rawJson === undefined) {
      return { hasAnyArtifact: false, hasBreakingChange: false, hasVersioning: false };
    }
    const document = enforcePrFeedbackPolicy(parsePrFeedbackArtifact(rawJson), policy);
    return {
      hasAnyArtifact: true,
      hasBreakingChange: document.labels.add.includes(REVIEW_REQUIRED_LABELS.BREAKING_CHANGE),
      hasVersioning: document.labels.add.includes(REVIEW_REQUIRED_LABELS.VERSIONING),
    };
  }

  // Legacy empty-artifact fallback for in-flight PR branches created before pr-feedback.json.
  const artifactNames = artifacts.map((artifact) => artifact.name);
  return {
    hasAnyArtifact: artifactNames.length > 0,
    hasBreakingChange: artifactNames.includes(`${REVIEW_REQUIRED_LABELS.BREAKING_CHANGE}=true`),
    hasVersioning: artifactNames.includes(`${REVIEW_REQUIRED_LABELS.VERSIONING}=true`),
  };
}

function queueCommentOperation(
  operationsByMarker: Map<string, QueuedCommentOperation>,
  operation: QueuedCommentOperation,
): void {
  const existing = operationsByMarker.get(operation.marker);
  if (existing) {
    throw new Error(
      `Conflicting comment marker '${operation.marker}' from '${operation.workflowPath}' (already owned by '${existing.workflowPath}')`,
    );
  }
  operationsByMarker.set(operation.marker, operation);
}

function formatError(error: unknown): string {
  return error instanceof Error ? error.message : String(error);
}

/**
 * Reconciles PR-scoped feedback (bot-owned sticky comments and allowlisted non-approval labels)
 * across all completed policy-registered `pull_request` workflow runs for `headSha`.
 *
 * Designed for level-triggered reconciliation under concurrency:
 * - No-ops PR-scoped writes when `pr.head.sha !== headSha` or the PR is closed.
 * - Shares one PR snapshot, one paginated `listComments` cache, one `listWorkflowRunsForRepo`
 *   snapshot, and one per-run `listWorkflowRunArtifacts` cache.
 * - Isolates per-analyzer artifact/schema/policy errors so one bad artifact never blocks other
 *   analyzers, status sync, or Next Steps to Merge.
 * - Keeps TypeSpec suppressions stale-approval invalidation strictly in trusted code (fail-closed).
 */
export async function reconcilePrFeedback({
  github,
  core,
  owner,
  repo,
  issueNumber,
  headSha,
  pr,
  workflowRuns,
  commentsCache,
  artifactsCache,
  context,
  policies = PR_FEEDBACK_WORKFLOW_POLICIES,
}: ReconcilePrFeedbackOptions): Promise<ReconcilePrFeedbackResult> {
  const currentLabels = extractLabelNames(pr.labels);
  const unverifiedOverrideContexts = new Set<string>();
  const errors: ReconcilePrFeedbackError[] = [];
  const triggeringWorkflowPath = getTriggeringWorkflowPath(context);

  if (pr.state !== undefined && pr.state !== "open") {
    core.info(`Skipping PR feedback reconciliation for closed PR #${issueNumber} (${pr.state}).`);
    return {
      skippedReason: "pr-closed",
      updatedLabels: currentLabels,
      labelsAdded: [],
      labelsRemoved: [],
      unverifiedOverrideContexts,
      errors,
    };
  }

  if (pr.head.sha !== headSha) {
    core.info(
      `Skipping PR-scoped feedback writes for stale commit ${headSha}; PR #${issueNumber} head is now ${pr.head.sha}.`,
    );
    if (triggeringWorkflowPath === TYPESPEC_SUPPRESSIONS_WORKFLOW_PATH) {
      unverifiedOverrideContexts.add(TYPESPEC_SUPPRESSIONS_STATUS_CONTEXT);
    }
    return {
      skippedReason: "stale-head",
      updatedLabels: currentLabels,
      labelsAdded: [],
      labelsRemoved: [],
      unverifiedOverrideContexts,
      errors,
    };
  }

  const latestCompletedByPath = indexLatestCompletedRunsByPath(workflowRuns);
  const queuedLabelsToAdd = new Set<string>();
  const queuedLabelsToRemove = new Set<string>();
  const trustedLabelsToRemove = new Set<string>();
  const queuedCommentsByMarker = new Map<string, QueuedCommentOperation>();

  // 1. Generic declarative pr-feedback.json analyzers.
  for (const policy of policies) {
    if (policy.mode !== "declarative") {
      continue;
    }
    const run = latestCompletedByPath.get(policy.workflowPath);
    if (!run) {
      continue;
    }

    try {
      const rawJson = await downloadBoundedArtifactText({
        github,
        core,
        owner,
        repo,
        runId: run.id,
        artifactName: PR_FEEDBACK_ARTIFACT_NAME,
        expectedFileName: PR_FEEDBACK_FILE_NAME,
        maxArchiveBytes: MAX_PR_FEEDBACK_ARCHIVE_BYTES,
        maxUncompressedBytes: MAX_PR_FEEDBACK_JSON_BYTES,
        artifactsCache,
      });
      if (rawJson === undefined) {
        continue;
      }

      const document = enforcePrFeedbackPolicy(parsePrFeedbackArtifact(rawJson), policy);
      for (const label of document.labels.add) {
        queuedLabelsToAdd.add(label);
      }
      for (const label of document.labels.remove) {
        queuedLabelsToRemove.add(label);
      }
      for (const comment of document.comments) {
        const operation: QueuedCommentOperation =
          comment.action === "delete"
            ? { workflowPath: policy.workflowPath, marker: comment.marker, action: "delete" }
            : {
                workflowPath: policy.workflowPath,
                marker: comment.marker,
                action: comment.action,
                body: comment.body,
              };
        queueCommentOperation(queuedCommentsByMarker, operation);
      }
    } catch (error) {
      const message = formatError(error);
      core.error(`PR feedback failed for '${policy.workflowPath}' (run ${run.id}): ${message}`);
      errors.push({ workflowPath: policy.workflowPath, error: message });
    }
  }

  // 2. Paired Breaking Change + Cross-Version review-required label reconciliation.
  const sameVersionPolicy = policies.find(
    (policy) =>
      policy.mode === "breaking-change-pair" &&
      policy.workflowPath === SWAGGER_BREAKING_CHANGE_WORKFLOW_PATH,
  );
  const crossVersionPolicy = policies.find(
    (policy) =>
      policy.mode === "breaking-change-pair" &&
      policy.workflowPath === CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_PATH,
  );
  if (sameVersionPolicy && crossVersionPolicy) {
    const sameVersionRun = latestCompletedByPath.get(sameVersionPolicy.workflowPath);
    const crossVersionRun = latestCompletedByPath.get(crossVersionPolicy.workflowPath);

    if (sameVersionRun && crossVersionRun) {
      try {
        const [sameVersion, crossVersion] = await Promise.all([
          readBreakingChangeRunDecision({
            github,
            core,
            owner,
            repo,
            run: sameVersionRun,
            policy: sameVersionPolicy,
            artifactsCache,
          }),
          readBreakingChangeRunDecision({
            github,
            core,
            owner,
            repo,
            run: crossVersionRun,
            policy: crossVersionPolicy,
            artifactsCache,
          }),
        ]);

        if (sameVersion.hasAnyArtifact || crossVersion.hasAnyArtifact) {
          const wantBreakingChange =
            sameVersion.hasBreakingChange || crossVersion.hasBreakingChange;
          const wantVersioning =
            (sameVersion.hasVersioning || crossVersion.hasVersioning) && !wantBreakingChange;

          const add: string[] = [];
          const remove: string[] = [];
          if (wantBreakingChange) {
            add.push(REVIEW_REQUIRED_LABELS.BREAKING_CHANGE);
          } else {
            remove.push(REVIEW_REQUIRED_LABELS.BREAKING_CHANGE);
          }
          if (wantVersioning) {
            add.push(REVIEW_REQUIRED_LABELS.VERSIONING);
          } else {
            remove.push(REVIEW_REQUIRED_LABELS.VERSIONING);
          }

          const validated = enforcePrFeedbackPolicy(
            {
              schemaVersion: 1,
              comments: [],
              labels: { add, remove },
            },
            sameVersionPolicy,
          );
          for (const label of validated.labels.add) {
            queuedLabelsToAdd.add(label);
          }
          for (const label of validated.labels.remove) {
            queuedLabelsToRemove.add(label);
          }
        }
      } catch (error) {
        const message = formatError(error);
        core.error(`Breaking change PR feedback reconciliation failed: ${message}`);
        errors.push({ workflowPath: SWAGGER_BREAKING_CHANGE_WORKFLOW_PATH, error: message });
      }
    }
  }

  // 3. TypeSpec Suppressions trusted adapter (sticky comment + review-required label +
  // trusted digest-based fail-closed stale-approval invalidation).
  const suppressionsPolicy = policies.find(
    (policy) =>
      policy.mode === "typespec-suppressions" &&
      policy.workflowPath === TYPESPEC_SUPPRESSIONS_WORKFLOW_PATH,
  );
  if (suppressionsPolicy) {
    const suppressionsRun = latestCompletedByPath.get(suppressionsPolicy.workflowPath);
    if (!suppressionsRun) {
      if (
        triggeringWorkflowPath === suppressionsPolicy.workflowPath ||
        currentLabels.includes(TYPESPEC_SUPPRESSIONS_APPROVED_LABEL)
      ) {
        core.warning(
          `No completed TypeSpec Suppressions run was found for ${owner}/${repo}#${issueNumber}@${headSha}; failing closed on override approval.`,
        );
        unverifiedOverrideContexts.add(TYPESPEC_SUPPRESSIONS_STATUS_CONTEXT);
      }
    } else {
      try {
        const hasApprovedLabel = currentLabels.includes(TYPESPEC_SUPPRESSIONS_APPROVED_LABEL);
        const hasReviewRequiredLabel = currentLabels.includes(
          TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
        );

        const existingComments = await commentsCache.get();
        const existingBotComment = findCommentByMarker(
          existingComments,
          TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER,
          GITHUB_ACTIONS_BOT_LOGIN,
        );
        const priorState = parseSuppressionsStateMetadata(existingBotComment?.body);

        const alreadyUpToDate =
          priorState !== undefined &&
          priorState.runId === suppressionsRun.id &&
          (priorState.resolved
            ? !hasReviewRequiredLabel
            : priorState.approved === hasApprovedLabel && hasReviewRequiredLabel);

        if (alreadyUpToDate) {
          core.info(
            `TypeSpec suppressions feedback already reconciled for run ${suppressionsRun.id}; skipping artifact download.`,
          );
        } else {
          const rawReport = await downloadBoundedArtifactText({
            github,
            core,
            owner,
            repo,
            runId: suppressionsRun.id,
            artifactName: TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME,
            expectedFileName: TYPESPEC_SUPPRESSIONS_REPORT_FILE_NAME,
            maxArchiveBytes: MAX_SUPPRESSIONS_REPORT_ARCHIVE_BYTES,
            maxUncompressedBytes: MAX_SUPPRESSIONS_REPORT_JSON_BYTES,
            artifactsCache,
          });

          if (rawReport === undefined) {
            core.warning(
              `TypeSpec suppressions report artifact unavailable for run ${suppressionsRun.id}; failing closed on override approval.`,
            );
            unverifiedOverrideContexts.add(TYPESPEC_SUPPRESSIONS_STATUS_CONTEXT);
          } else {
            const parsed: unknown = JSON.parse(rawReport);
            if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) {
              throw new Error("TypeSpec suppressions report must be a JSON object");
            }
            const report = parsed as TypeSpecSuppressionsReport;
            const digest = getSuppressionApprovalDigest(report);
            const reported = report.checkedSuppressions ?? report;
            const requiresApproval = Boolean(reported.requiresApproval);

            let invalidateApproval = false;
            if (hasApprovedLabel) {
              if (priorState?.runId === suppressionsRun.id) {
                invalidateApproval = false;
              } else if (priorState?.digest) {
                invalidateApproval = priorState.digest !== digest;
                core.info(
                  `TypeSpec suppression approval digest ${invalidateApproval ? "changed" : "did not change"} from previous bot state for run ${suppressionsRun.id}.`,
                );
              } else if (isExplicitSuppressionsApprovalLabelEvent(context)) {
                invalidateApproval = false;
              } else {
                invalidateApproval = await shouldInvalidateSuppressionApproval(
                  github,
                  core,
                  owner,
                  repo,
                  issueNumber,
                  suppressionsRun,
                  report,
                );
              }
            }

            if (invalidateApproval) {
              core.info(
                `Removing ${TYPESPEC_SUPPRESSIONS_APPROVED_LABEL} label because the approval-relevant analysis changed on ${owner}/${repo}#${issueNumber}.`,
              );
              trustedLabelsToRemove.add(TYPESPEC_SUPPRESSIONS_APPROVED_LABEL);
            }

            const isApproved = hasApprovedLabel && !invalidateApproval;
            const labelDecision = enforcePrFeedbackPolicy(
              {
                schemaVersion: 1,
                comments: [],
                labels: requiresApproval
                  ? { add: [TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL], remove: [] }
                  : { add: [], remove: [TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL] },
              },
              suppressionsPolicy,
            );
            for (const label of labelDecision.labels.add) {
              queuedLabelsToAdd.add(label);
            }
            for (const label of labelDecision.labels.remove) {
              queuedLabelsToRemove.add(label);
            }

            const runUrl =
              suppressionsRun.html_url ??
              `https://github.com/${owner}/${repo}/actions/runs/${suppressionsRun.id}`;
            const stateMetadata = formatSuppressionsStateMetadata({
              runId: suppressionsRun.id,
              digest,
              approved: isApproved,
              resolved: !requiresApproval,
            });

            if (requiresApproval) {
              const renderedBody = renderSuppressionsCommentBody(report, {
                owner,
                repo,
                pullNumber: issueNumber,
                isApproved,
                runUrl,
              });
              if (renderedBody) {
                queueCommentOperation(queuedCommentsByMarker, {
                  workflowPath: suppressionsPolicy.workflowPath,
                  marker: TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER,
                  action: "upsert",
                  body: `${renderedBody}\n${stateMetadata}`,
                });
              }
            } else {
              queueCommentOperation(queuedCommentsByMarker, {
                workflowPath: suppressionsPolicy.workflowPath,
                marker: TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER,
                action: "resolve",
                body: `${TYPESPEC_SUPPRESSIONS_RESOLVED_COMMENT_BODY}\n${stateMetadata}`,
              });
            }
          }
        }
      } catch (error) {
        const message = formatError(error);
        core.error(
          `TypeSpec suppressions PR feedback failed (run ${suppressionsRun.id}): ${message}`,
        );
        unverifiedOverrideContexts.add(TYPESPEC_SUPPRESSIONS_STATUS_CONTEXT);
        errors.push({ workflowPath: suppressionsPolicy.workflowPath, error: message });
      }
    }
  }

  // 4. Apply batched label mutations (removals first so trusted invalidation takes effect first,
  //    then a single batched addLabels call for all additions).
  const labelSet = new Set(currentLabels);
  const allRemovals = new Set([...trustedLabelsToRemove, ...queuedLabelsToRemove]);
  const labelsRemoved: string[] = [];
  for (const label of allRemovals) {
    if (!labelSet.has(label)) {
      continue;
    }
    core.info(`Removing label '${label}' from ${owner}/${repo}#${issueNumber}.`);
    await removeLabelIfPresent(github, owner, repo, issueNumber, label);
    labelSet.delete(label);
    labelsRemoved.push(label);
  }

  const labelsAdded = [...queuedLabelsToAdd].filter(
    (label) => !labelSet.has(label) && !allRemovals.has(label),
  );
  if (labelsAdded.length > 0) {
    core.info(`Adding labels [${labelsAdded.join(", ")}] to ${owner}/${repo}#${issueNumber}.`);
    await github.rest.issues.addLabels({
      owner,
      repo,
      issue_number: issueNumber,
      labels: labelsAdded,
    });
    for (const label of labelsAdded) {
      labelSet.add(label);
    }
  }

  // 5. Apply bot-owned sticky comment operations via the shared comments cache.
  for (const operation of queuedCommentsByMarker.values()) {
    try {
      if (operation.action === "upsert") {
        await upsertStickyComment({
          github,
          core,
          owner,
          repo,
          issue_number: issueNumber,
          body: operation.body,
          marker: operation.marker,
          commentUser: GITHUB_ACTIONS_BOT_LOGIN,
          commentsCache,
        });
      } else if (operation.action === "resolve") {
        await resolveStickyComment({
          github,
          core,
          owner,
          repo,
          issue_number: issueNumber,
          body: operation.body,
          marker: operation.marker,
          commentUser: GITHUB_ACTIONS_BOT_LOGIN,
          commentsCache,
        });
      } else {
        await deleteStickyComment({
          github,
          core,
          owner,
          repo,
          issue_number: issueNumber,
          marker: operation.marker,
          commentUser: GITHUB_ACTIONS_BOT_LOGIN,
          commentsCache,
        });
      }
    } catch (error) {
      const message = formatError(error);
      core.error(
        `Failed to apply '${operation.action}' comment for marker '${operation.marker}' (${operation.workflowPath}): ${message}`,
      );
      errors.push({ workflowPath: operation.workflowPath, error: message });
    }
  }

  return {
    updatedLabels: [...labelSet],
    labelsAdded,
    labelsRemoved,
    unverifiedOverrideContexts,
    errors,
  };
}
