import type { Context, Core, GitHub } from "@azure-tools/github-core/github";
import { PER_PAGE_MAX } from "../../../shared/src/github.ts";
import { createApproversConfig } from "./approvers.ts";
import {
  ALLOWED_BOT_LOGINS,
  evaluatePackageNameAuthorization,
  loadPackageNamePolicy,
  type PackageNamePolicy,
} from "./policy.ts";
import { setPackageNameStatus } from "./status-check.ts";
import { getAllApprovers, validateLabelChange } from "./validate-approval.ts";

const PREFIX = "package-name-";

type LabelChange = { action: "labeled" | "unlabeled"; actor: string | undefined };

/**
 * Whether the triggering event can change package-name labels on a PR that may no longer carry
 * any, so reconciliation must read the label history even without a package-name label present.
 */
export function isPackageNameLabelTrigger(context: Context): boolean {
  if (context.eventName !== "pull_request_target") return false;
  const { action, label } = context.payload as { action?: string; label?: { name?: string } };
  if (action === "reopened") return true;
  return (
    (action === "labeled" || action === "unlabeled") && (label?.name?.startsWith(PREFIX) ?? false)
  );
}

function isPending(label: string): boolean {
  return label.startsWith(PREFIX) && label.endsWith("-pending");
}

function hasApprovalWork(label: string, labels: string[]): boolean {
  const anyPending = labels.some(isPending);
  const reviewRequired = labels.includes("package-name-review-required");
  if (label === "package-name-approved-all") return anyPending || reviewRequired;
  const lang = /^package-name-(\w+)-approved$/.exec(label)?.[1];
  if (!lang) return false;
  return labels.includes(`package-name-${lang}-pending`) || (!anyPending && reviewRequired);
}

async function listLabels(github: GitHub, owner: string, repo: string, issueNumber: number) {
  const labels = await github.paginate(github.rest.issues.listLabelsOnIssue, {
    owner,
    repo,
    issue_number: issueNumber,
    per_page: PER_PAGE_MAX,
  });
  return labels.map((label) => label.name);
}

function partitionLabelChanges(latest: Map<string, LabelChange>, currentLabels: string[]) {
  const inconsistent: string[] = [];
  const unattributed: string[] = [];
  const removals: [string, LabelChange][] = [];
  const additions: [string, LabelChange][] = [];

  for (const [label, change] of latest) {
    if ((change.action === "labeled") !== currentLabels.includes(label)) {
      inconsistent.push(label);
      continue;
    }
    if (!change.actor) {
      unattributed.push(label);
      continue;
    }
    if (ALLOWED_BOT_LOGINS.includes(change.actor)) continue;
    (change.action === "unlabeled" ? removals : additions).push([label, change]);
  }

  return { inconsistent, unattributed, removals, additions };
}

async function restoreUnauthorizedRemovals({
  github,
  core,
  owner,
  repo,
  issueNumber,
  currentLabels,
  removals,
  packageNamePolicy,
}: {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  issueNumber: number;
  currentLabels: string[];
  removals: [string, LabelChange][];
  packageNamePolicy: PackageNamePolicy;
}): Promise<{ labels: string[]; changed: boolean }> {
  const approvers = new Set(
    getAllApprovers(createApproversConfig(packageNamePolicy)).map((user) => user.toLowerCase()),
  );
  let labels = currentLabels;
  let changed = false;

  for (const [targetLabel, change] of removals) {
    const { actor } = change;
    if (!actor) continue;
    if (targetLabel !== "package-name-review-required" && !isPending(targetLabel)) continue;
    if (approvers.has(actor.toLowerCase())) continue;

    await validateLabelChange({
      github,
      core,
      owner,
      repo,
      prNumber: issueNumber,
      action: "unlabeled",
      targetLabel,
      actor,
      labels,
      packageNamePolicy,
    });
    changed = true;
  }

  if (changed) {
    labels = await listLabels(github, owner, repo, issueNumber);
  }
  return { labels, changed };
}

async function validateApprovalAdditions({
  github,
  core,
  owner,
  repo,
  issueNumber,
  currentLabels,
  additions,
  packageNamePolicy,
}: {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  issueNumber: number;
  currentLabels: string[];
  additions: [string, LabelChange][];
  packageNamePolicy: PackageNamePolicy;
}): Promise<{ labels: string[]; changed: boolean }> {
  let labels = currentLabels;
  let changed = false;

  for (const [targetLabel, change] of additions) {
    const { actor } = change;
    if (!actor) continue;
    const isMgmt = labels.includes("resource-manager");
    // validateLabelChange skips approvals until review is required and the plane is known.
    if (
      !labels.includes(targetLabel) ||
      !labels.includes("package-name-review-required") ||
      (!isMgmt && !labels.includes("data-plane"))
    ) {
      continue;
    }

    const authorization = evaluatePackageNameAuthorization({
      policy: packageNamePolicy,
      labelName: targetLabel,
      actor,
      plane: isMgmt ? "management-plane" : "data-plane",
    });
    const authorized =
      authorization.status === "authorized" || authorization.status === "plane-unprotected";
    if (authorized && !hasApprovalWork(targetLabel, labels)) continue;

    await validateLabelChange({
      github,
      core,
      owner,
      repo,
      prNumber: issueNumber,
      action: "labeled",
      targetLabel,
      actor,
      labels,
      packageNamePolicy,
    });
    labels = await listLabels(github, owner, repo, issueNumber);
    changed = true;
  }

  return { labels, changed };
}

/**
 * Enforces package-name approval policy from the PR's authoritative label history instead of
 * the triggering payload, so it holds for any trigger, for runs replaced under the per-PR
 * concurrency group, and for changes made while the PR was closed.
 *
 * For each package-name label, the latest labeled/unlabeled issue event decides: changes by a
 * trusted bot stand, and others are validated against the approver policy. Removals are
 * restored before approvals are evaluated, so an unauthorized pending-label removal cannot be
 * consumed by an approval. If the event history disagrees with the current labels, no status
 * is published and an error is returned so the run can be retried.
 */
export async function reconcilePackageNameLabels({
  github,
  core,
  owner,
  repo,
  issueNumber,
  headSha,
  currentLabels,
  triggeredByLabelEvent,
  publishStatus = true,
}: {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  issueNumber: number;
  headSha: string;
  currentLabels: string[];
  triggeredByLabelEvent: boolean;
  publishStatus?: boolean;
}): Promise<{ labels: string[]; errors: Error[] }> {
  const events = await github.paginate(github.rest.issues.listEvents, {
    owner,
    repo,
    issue_number: issueNumber,
    per_page: PER_PAGE_MAX,
  });

  // Events are chronological, so later changes overwrite earlier ones.
  const latest = new Map<string, LabelChange>();
  for (const event of events) {
    if (event.event !== "labeled" && event.event !== "unlabeled") continue;
    const label = "label" in event ? event.label?.name : undefined;
    if (label?.startsWith(PREFIX)) {
      latest.set(label, { action: event.event, actor: event.actor?.login });
    }
  }

  if (
    !triggeredByLabelEvent &&
    latest.size === 0 &&
    !currentLabels.some((label) => label.startsWith(PREFIX))
  ) {
    return { labels: currentLabels, errors: [] };
  }

  const { inconsistent, unattributed, removals, additions } = partitionLabelChanges(
    latest,
    currentLabels,
  );
  if (inconsistent.length > 0 || unattributed.length > 0) {
    const problems = [
      inconsistent.length > 0
        ? `label history does not match current labels for ${inconsistent.join(", ")}`
        : undefined,
      unattributed.length > 0 ? `actor is unavailable for ${unattributed.join(", ")}` : undefined,
    ].filter((problem) => problem !== undefined);
    return {
      labels: currentLabels,
      errors: [
        new Error(
          `Package-name reconciliation failed on PR #${issueNumber}: ${problems.join("; ")}.`,
        ),
      ],
    };
  }

  const packageNamePolicy = await loadPackageNamePolicy();
  let labels = currentLabels;
  let changed = false;
  const removalResult = await restoreUnauthorizedRemovals({
    github,
    core,
    owner,
    repo,
    issueNumber,
    currentLabels: labels,
    removals,
    packageNamePolicy,
  });
  labels = removalResult.labels;
  changed ||= removalResult.changed;

  const additionResult = await validateApprovalAdditions({
    github,
    core,
    owner,
    repo,
    issueNumber,
    currentLabels: labels,
    additions,
    packageNamePolicy,
  });
  labels = additionResult.labels;
  changed ||= additionResult.changed;

  if (publishStatus && (changed || triggeredByLabelEvent || removals.length > 0)) {
    await setPackageNameStatus({ github, core, owner, repo, issueNumber, headSha, labels });
  }
  return { labels, errors: [] };
}
