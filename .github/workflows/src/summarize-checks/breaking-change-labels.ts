import type { Core, GitHub, WorkflowRuns } from "@azure-tools/github-core/github";
import { removeLabelIfPresent } from "@azure-tools/github-core/label";
import { REVIEW_REQUIRED_LABELS } from "../../../shared/src/breaking-change.ts";
import { CheckConclusion, CheckStatus } from "../../../shared/src/github.ts";
import { byDate, invert } from "../../../shared/src/sort.ts";

export const SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME = "Swagger BreakingChange - Analyze Code";
export const CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME =
  "Breaking Change(Cross-Version) - Analyze Code";

export type RunArtifactMetadata = {
  id?: number;
  name: string;
  size_in_bytes?: number;
  updated_at?: string | null;
  expired?: boolean;
};

type LabelDecision = boolean | undefined;

function matchesWorkflow(workflowName: string | null | undefined, expected: string): boolean {
  return workflowName === expected || workflowName === `[TEST-IGNORE] ${expected}`;
}

function getLatestRunForWorkflow(workflowRuns: WorkflowRuns, workflowName: string) {
  return workflowRuns
    .filter((run) => matchesWorkflow(run.name, workflowName))
    .sort(invert(byDate((run) => run.updated_at || "1970")))[0];
}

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
): LabelDecision {
  if (artifactNames.has(`${labelName}=true`)) {
    return true;
  }
  if (artifactNames.has(`${labelName}=false`)) {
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
 * precedence, and only clears an existing review-required label when both current runs emitted
 * explicit negative decisions (ignoring `job-summary`-only crashed runs).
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

  const sameVersionRun = getLatestRunForWorkflow(
    workflowRuns,
    SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME,
  );
  const crossVersionRun = getLatestRunForWorkflow(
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
  );
  const crossBc = readExplicitLabelDecision(
    crossVersionNames,
    REVIEW_REQUIRED_LABELS.BREAKING_CHANGE,
  );
  const sameVer = readExplicitLabelDecision(sameVersionNames, REVIEW_REQUIRED_LABELS.VERSIONING);
  const crossVer = readExplicitLabelDecision(crossVersionNames, REVIEW_REQUIRED_LABELS.VERSIONING);

  const addBreakingChange = sameBc === true || crossBc === true;
  const removeBreakingChange = sameBc === false && crossBc === false;
  // Precedence: BreakingChangeReviewRequired supersedes VersioningReviewRequired.
  const addVersioning = !addBreakingChange && (sameVer === true || crossVer === true);
  const removeVersioning = addBreakingChange || (sameVer === false && crossVer === false);

  const toRemove: string[] = [];
  if (removeBreakingChange && labels.includes(REVIEW_REQUIRED_LABELS.BREAKING_CHANGE)) {
    toRemove.push(REVIEW_REQUIRED_LABELS.BREAKING_CHANGE);
  }
  if (removeVersioning && labels.includes(REVIEW_REQUIRED_LABELS.VERSIONING)) {
    toRemove.push(REVIEW_REQUIRED_LABELS.VERSIONING);
  }

  const toAdd: string[] = [];
  if (addBreakingChange && !labels.includes(REVIEW_REQUIRED_LABELS.BREAKING_CHANGE)) {
    toAdd.push(REVIEW_REQUIRED_LABELS.BREAKING_CHANGE);
  }
  if (addVersioning && !labels.includes(REVIEW_REQUIRED_LABELS.VERSIONING)) {
    toAdd.push(REVIEW_REQUIRED_LABELS.VERSIONING);
  }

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
      const err = error instanceof Error ? error : new Error(String(error));
      core.error(`Failed to add labels [${toAdd.join(", ")}]: ${err.message}`);
      errors.push(err);
    }
  }

  return { labels, errors };
}
