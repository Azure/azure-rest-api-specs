import type { RunArtifactMetadata } from "@azure-tools/github-core/artifacts";
import type { IssueCommentsCache } from "@azure-tools/github-core/comment";
import type { Core, GitHub, WorkflowRuns } from "@azure-tools/github-core/github";
import { PER_PAGE_MAX } from "../../../shared/src/github.ts";
import {
  ALLOWED_BOT_LOGINS,
  evaluatePackageNameAuthorization,
  loadPackageNamePolicy,
  type PackageNamePolicy,
} from "./policy.ts";
import { setPackageNameStatus } from "./status-check.ts";
import { reconcilePackageNameAnalysis, type PackageNameAnalysis } from "./post-results.ts";
import { validateLabelChange } from "./validate-approval.ts";
import { getReviewComment } from "./project-reviews.ts";

const PREFIX = "package-name-";

type LabelChange = { label: string; action: "labeled" | "unlabeled"; actor: string };

type PullRequestTarget = {
  github: GitHub;
  owner: string;
  repo: string;
  issueNumber: number;
};

async function listLabels({ github, owner, repo, issueNumber }: PullRequestTarget) {
  const labels = await github.paginate(github.rest.issues.listLabelsOnIssue, {
    owner,
    repo,
    issue_number: issueNumber,
    per_page: PER_PAGE_MAX,
  });
  return labels.map((label) => label.name);
}

/**
 * Returns the latest labeled/unlabeled event for each package-name label. Throws if that history
 * disagrees with the current labels or lacks an actor, so no decision is made on stale data.
 */
async function getLatestLabelChanges(
  { github, owner, repo, issueNumber }: PullRequestTarget,
  currentLabels: string[],
): Promise<LabelChange[]> {
  const events = await github.paginate(github.rest.issues.listEvents, {
    owner,
    repo,
    issue_number: issueNumber,
    per_page: PER_PAGE_MAX,
  });

  // Events are chronological, so later changes overwrite earlier ones.
  const latest = new Map<string, { action: LabelChange["action"]; actor?: string }>();
  for (const event of events) {
    if (event.event !== "labeled" && event.event !== "unlabeled") continue;
    const label = "label" in event ? event.label?.name : undefined;
    if (label?.startsWith(PREFIX)) {
      latest.set(label, { action: event.event, actor: event.actor?.login });
    }
  }

  const changes: LabelChange[] = [];
  const problems: string[] = [];
  for (const [label, { action, actor }] of latest) {
    if ((action === "labeled") !== currentLabels.includes(label)) {
      problems.push(`label history does not match current labels for ${label}`);
    } else if (!actor) {
      problems.push(`actor is unavailable for ${label}`);
    } else {
      changes.push({ label, action, actor });
    }
  }
  if (problems.length > 0) {
    throw new Error(
      `Package-name reconciliation failed on PR #${issueNumber}: ${problems.join("; ")}.`,
    );
  }
  return changes;
}

/** Whether an approval label still has pending work for its language, or for all languages. */
function hasApprovalWork(label: string, labels: string[]): boolean {
  const anyPending = labels.some((name) => name.startsWith(PREFIX) && name.endsWith("-pending"));
  const reviewRequired = labels.includes("package-name-review-required");
  if (label === "package-name-approved-all") return anyPending || reviewRequired;
  const lang = /^package-name-(\w+)-approved$/.exec(label)?.[1];
  if (!lang) return false;
  return labels.includes(`package-name-${lang}-pending`) || (!anyPending && reviewRequired);
}

/** An authorized approval that was already applied needs no further work on later runs. */
function isSettledApproval(
  policy: PackageNamePolicy,
  { label, actor }: LabelChange,
  labels: string[],
): boolean {
  const { status } = evaluatePackageNameAuthorization({
    policy,
    labelName: label,
    actor,
    plane: labels.includes("resource-manager") ? "management-plane" : "data-plane",
  });
  return (
    (status === "authorized" || status === "plane-unprotected") && !hasApprovalWork(label, labels)
  );
}

/**
 * Enforces package-name approval policy from the PR's label history instead of the triggering
 * event, so it holds for any trigger and for runs replaced under the per-PR concurrency group.
 *
 * For each package-name label, the latest labeled/unlabeled event decides: changes by a trusted
 * bot stand, and others are validated against the approver policy. Removals are handled before
 * approvals, so an unauthorized pending-label removal is restored before an approval can consume
 * it. Returns undefined when the PR has no package-name labels or persisted bot review.
 */
async function reconcilePackageNameLabels({
  github,
  core,
  owner,
  repo,
  issueNumber,
  currentLabels,
  commentsCache,
}: PullRequestTarget & {
  core: Core;
  currentLabels: string[];
  commentsCache: IssueCommentsCache;
}): Promise<string[] | undefined> {
  // Persisted review state still identifies a relevant PR after every label is removed,
  // even when a queued label event was replaced by a different trigger.
  if (
    !currentLabels.some((label) => label.startsWith(PREFIX)) &&
    getReviewComment(await commentsCache.get()).id === undefined
  ) {
    return undefined;
  }
  const target = { github, owner, repo, issueNumber };
  const history = await getLatestLabelChanges(target, currentLabels);
  const changes = history.filter(({ actor }) => !ALLOWED_BOT_LOGINS.includes(actor));
  const ordered = [
    ...changes.filter(({ action }) => action === "unlabeled"),
    ...changes.filter(({ action }) => action === "labeled"),
  ];

  const packageNamePolicy = await loadPackageNamePolicy();
  let labels = currentLabels;
  for (const change of ordered) {
    if (change.action === "labeled" && isSettledApproval(packageNamePolicy, change, labels)) {
      continue;
    }
    const changed = await validateLabelChange({
      github,
      core,
      owner,
      repo,
      prNumber: issueNumber,
      action: change.action,
      targetLabel: change.label,
      actor: change.actor,
      labels,
      packageNamePolicy,
      commentsCache,
    });
    if (changed) labels = await listLabels(target);
  }
  return labels;
}

/**
 * Reconciles package-name review for `headSha` inside Summarize Checks: applies the head's
 * analysis results, enforces approval policy on label changes, then publishes the
 * "Package Name Approval" status. Without `workflowRuns`, analysis is treated as unavailable.
 * Throws if the label history cannot be trusted, so no status is published from stale data.
 */
export async function reconcilePackageNameReview({
  github,
  core,
  owner,
  repo,
  issueNumber,
  headSha,
  baseRef,
  currentLabels,
  workflowRuns,
  commentsCache,
  listRunArtifacts,
}: PullRequestTarget & {
  core: Core;
  headSha: string;
  baseRef: string;
  currentLabels: string[];
  workflowRuns: WorkflowRuns | undefined;
  commentsCache: IssueCommentsCache;
  listRunArtifacts: (runId: number) => Promise<ReadonlyArray<RunArtifactMetadata>>;
}): Promise<string[]> {
  const target = { github, owner, repo, issueNumber };
  let analysis: PackageNameAnalysis = "unavailable";
  let labels = currentLabels;
  if (workflowRuns) {
    const result = await reconcilePackageNameAnalysis({
      ...target,
      core,
      baseRef,
      currentLabels,
      workflowRuns,
      commentsCache,
      listRunArtifacts,
    });
    analysis = result.analysis;
    if (result.changed) labels = await listLabels(target);
  }

  // Read history after analysis mutations: reusing a pre-reset snapshot could replay an
  // approval that analysis has just removed.
  const reconciled = await reconcilePackageNameLabels({
    ...target,
    core,
    currentLabels: labels,
    commentsCache,
  });
  if (!reconciled && analysis === "unavailable") return labels;
  labels = reconciled ?? labels;

  await setPackageNameStatus({ ...target, core, headSha, labels, analysis, commentsCache });
  return labels;
}
