import type { Core, GitHub, WorkflowRuns } from "@azure-tools/github-core/github";
import { removeLabelIfPresent } from "@azure-tools/github-core/label";
import { REVIEW_REQUIRED_LABELS } from "../../../shared/src/breaking-change.ts";
import { CheckConclusion, CheckStatus } from "../../../shared/src/github.ts";
import { findLatestWorkflowRun } from "../set-status.ts";

export const SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME = "Swagger BreakingChange - Analyze Code";
export const CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME =
  "Breaking Change(Cross-Version) - Analyze Code";

export type RunArtifactMetadata = {
  id?: number;
  name: string;
  size_in_bytes?: number;
  created_at?: string | null;
  updated_at?: string | null;
  expired?: boolean;
};

type LabelDecision = boolean | undefined;

function isCompletedDecisionRun(
  run: WorkflowRuns[number] | undefined,
): run is WorkflowRuns[number] {
  return Boolean(
    run &&
    run.status === CheckStatus.COMPLETED &&
    run.conclusion !== CheckConclusion.SKIPPED &&
    run.conclusion !== CheckConclusion.CANCELLED,
  );
}

function readExplicitLabelDecision(
  artifactNames: ReadonlySet<string>,
  labelName: string,
  runConclusion: string | null | undefined,
): LabelDecision {
  if (artifactNames.has(`${labelName}=true`)) {
    return true;
  }
  if (artifactNames.has(`${labelName}=false`)) {
    return false;
  }
  // When a PR targets a non-production branch, openapi-diff-runner intentionally omits label
  // variables while succeeding (eng/tools/openapi-diff-runner/src/commands.ts). Treat a
  // successful run without label artifacts as negative so stale labels from a prior production
  // target are cleared, while crashed/failed runs without label artifacts remain inconclusive.
  if (runConclusion === CheckConclusion.SUCCESS) {
    return false;
  }
  return undefined;
}

/**
 * Reconciles `BreakingChangeReviewRequired` and `VersioningReviewRequired` labels directly from
 * the existing empty-artifact outputs of both breaking-change analyzers (replacing the separate
 * `breaking-change-add-label-artifacts` -> `update-labels` hop).
 *
 * Selects the latest run overall per workflow first so an older completed run cannot override an
 * in-progress rerun, applies `BreakingChangeReviewRequired` > `VersioningReviewRequired`
 * precedence, and only clears an existing review-required label when both current runs produced
 * negative decisions (explicit `=false` artifacts, or `success` with no label artifacts for
 * non-production target branches; failed/crashed `job-summary`-only runs preserve labels).
 */
export async function reconcileBreakingChangeLabels({
  github,
  core,
  owner,
  repo,
  issueNumber,
  workflowRuns,
  currentLabels,
  listRunArtifacts,
}: {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  issueNumber: number;
  workflowRuns: WorkflowRuns;
  currentLabels: readonly string[];
  listRunArtifacts: (runId: number) => Promise<ReadonlyArray<RunArtifactMetadata>>;
}): Promise<{ labels: string[]; errors: Error[] }> {
  const labels = [...currentLabels];
  const errors: Error[] = [];

  const sameVersionRun = findLatestWorkflowRun(workflowRuns, SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME);
  const crossVersionRun = findLatestWorkflowRun(
    workflowRuns,
    CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME,
  );

  if (!isCompletedDecisionRun(sameVersionRun) || !isCompletedDecisionRun(crossVersionRun)) {
    core.info(
      "Waiting for latest breaking-change and cross-version runs to complete before reconciling review labels.",
    );
    return { labels, errors };
  }

  let sameVersionArtifacts: ReadonlyArray<RunArtifactMetadata>;
  let crossVersionArtifacts: ReadonlyArray<RunArtifactMetadata>;
  try {
    [sameVersionArtifacts, crossVersionArtifacts] = await Promise.all([
      listRunArtifacts(sameVersionRun.id),
      listRunArtifacts(crossVersionRun.id),
    ]);
  } catch (error) {
    const err = error instanceof Error ? error : new Error(String(error));
    core.error(`Failed to list breaking-change artifacts: ${err.message}`);
    errors.push(err);
    return { labels, errors };
  }

  const sameVersionNames = new Set(
    sameVersionArtifacts.filter((a) => !a.expired).map((a) => a.name),
  );
  const crossVersionNames = new Set(
    crossVersionArtifacts.filter((a) => !a.expired).map((a) => a.name),
  );

  const sameBc = readExplicitLabelDecision(
    sameVersionNames,
    REVIEW_REQUIRED_LABELS.BREAKING_CHANGE,
    sameVersionRun.conclusion,
  );
  const crossBc = readExplicitLabelDecision(
    crossVersionNames,
    REVIEW_REQUIRED_LABELS.BREAKING_CHANGE,
    crossVersionRun.conclusion,
  );
  const sameVer = readExplicitLabelDecision(
    sameVersionNames,
    REVIEW_REQUIRED_LABELS.VERSIONING,
    sameVersionRun.conclusion,
  );
  const crossVer = readExplicitLabelDecision(
    crossVersionNames,
    REVIEW_REQUIRED_LABELS.VERSIONING,
    crossVersionRun.conclusion,
  );

  const hasBreakingChange = labels.includes(REVIEW_REQUIRED_LABELS.BREAKING_CHANGE);
  const addBreakingChange = sameBc === true || crossBc === true;
  const removeBreakingChange = sameBc === false && crossBc === false;
  // Precedence: BreakingChangeReviewRequired supersedes VersioningReviewRequired, including when
  // an existing breaking-change label cannot yet be conclusively cleared.
  const breakingChangeActive = addBreakingChange || (hasBreakingChange && !removeBreakingChange);
  const addVersioning = !breakingChangeActive && (sameVer === true || crossVer === true);
  const removeVersioning = breakingChangeActive || (sameVer === false && crossVer === false);

  const toRemove: string[] = [];
  if (removeBreakingChange && hasBreakingChange) {
    toRemove.push(REVIEW_REQUIRED_LABELS.BREAKING_CHANGE);
  }
  if (removeVersioning && labels.includes(REVIEW_REQUIRED_LABELS.VERSIONING)) {
    toRemove.push(REVIEW_REQUIRED_LABELS.VERSIONING);
  }

  const toAdd: string[] = [];
  if (addBreakingChange && !hasBreakingChange) {
    toAdd.push(REVIEW_REQUIRED_LABELS.BREAKING_CHANGE);
  }
  if (addVersioning && !labels.includes(REVIEW_REQUIRED_LABELS.VERSIONING)) {
    toAdd.push(REVIEW_REQUIRED_LABELS.VERSIONING);
  }

  // Add replacement labels before removing superseded ones so an addLabels failure never drops
  // both review requirements.
  let addFailed = false;
  if (toAdd.length > 0) {
    try {
      core.info(`Adding labels [${toAdd.join(", ")}] to ${owner}/${repo}#${issueNumber}.`);
      await github.rest.issues.addLabels({
        owner,
        repo,
        issue_number: issueNumber,
        labels: toAdd,
      });
      for (const label of toAdd) {
        if (!labels.includes(label)) {
          labels.push(label);
        }
      }
    } catch (error) {
      addFailed = true;
      const err = error instanceof Error ? error : new Error(String(error));
      core.error(`Failed to add labels [${toAdd.join(", ")}]: ${err.message}`);
      errors.push(err);
    }
  }

  if (!addFailed) {
    for (const label of toRemove) {
      try {
        core.info(`Removing label '${label}' from ${owner}/${repo}#${issueNumber}.`);
        await removeLabelIfPresent(github, owner, repo, issueNumber, label);
        const idx = labels.indexOf(label);
        if (idx !== -1) {
          labels.splice(idx, 1);
        }
      } catch (error) {
        const err = error instanceof Error ? error : new Error(String(error));
        core.error(`Failed to remove label '${label}': ${err.message}`);
        errors.push(err);
      }
    }
  }

  return { labels, errors };
}
