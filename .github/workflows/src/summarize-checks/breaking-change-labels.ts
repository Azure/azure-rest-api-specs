import type { RunArtifactMetadata } from "@azure-tools/github-core/artifacts";
import type { Core, GitHub, WorkflowRuns } from "@azure-tools/github-core/github";
import { removeLabelIfPresent } from "@azure-tools/github-core/label";
import { REVIEW_REQUIRED_LABELS } from "../../../shared/src/breaking-change.ts";
import { CheckConclusion, CheckStatus } from "../../../shared/src/github.ts";
import { findLatestWorkflowRun } from "../set-status.ts";

export const SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME = "Swagger BreakingChange - Analyze Code";
export const CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME =
  "Breaking Change(Cross-Version) - Analyze Code";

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

function getArtifactTimestampMs(artifact: RunArtifactMetadata): number {
  const raw = artifact.updated_at ?? artifact.created_at;
  const parsed = raw ? Date.parse(raw) : Number.NaN;
  return Number.isNaN(parsed) ? -1 : parsed;
}

function isNewerArtifact(candidate: RunArtifactMetadata, current: RunArtifactMetadata): boolean {
  const timeDiff = getArtifactTimestampMs(candidate) - getArtifactTimestampMs(current);
  if (timeDiff !== 0) {
    return timeDiff > 0;
  }
  const idDiff = (candidate.id ?? -1) - (current.id ?? -1);
  if (idDiff !== 0) {
    return idDiff > 0;
  }
  return candidate.name.endsWith("=true") && !current.name.endsWith("=true");
}

function readLabelDecision(
  artifacts: ReadonlyArray<RunArtifactMetadata> | undefined,
  labelName: string,
  runConclusion: string | null | undefined,
): boolean | undefined {
  if (!artifacts) {
    return undefined;
  }
  const trueName = `${labelName}=true`;
  const falseName = `${labelName}=false`;

  // Reruns on the same run_id keep prior-attempt artifacts when a label flips between `=true`
  // and `=false`, so pick the newest non-expired decision artifact.
  let latest: RunArtifactMetadata | undefined;
  for (const artifact of artifacts) {
    if (artifact.expired || (artifact.name !== trueName && artifact.name !== falseName)) {
      continue;
    }
    if (!latest || isNewerArtifact(artifact, latest)) {
      latest = artifact;
    }
  }

  if (latest) {
    return latest.name === trueName;
  }
  // Successful runs targeting non-production branches intentionally omit label artifacts;
  // crashed/failed runs without them stay inconclusive so existing review labels are preserved.
  return runConclusion === CheckConclusion.SUCCESS ? false : undefined;
}

/**
 * Reconciles `BreakingChangeReviewRequired` and `VersioningReviewRequired` directly from the
 * empty-artifact outputs of both breaking-change analyzers (replacing
 * `breaking-change-add-label-artifacts` -> `update-labels`).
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
  const sameCompleted = isCompletedDecisionRun(sameVersionRun);
  const crossCompleted = isCompletedDecisionRun(crossVersionRun);

  if (!sameCompleted && !crossCompleted) {
    core.info(
      "Waiting for at least one latest breaking-change or cross-version run to complete before reconciling review labels.",
    );
    return { labels, errors };
  }

  let sameArtifacts: ReadonlyArray<RunArtifactMetadata> | undefined;
  let crossArtifacts: ReadonlyArray<RunArtifactMetadata> | undefined;
  try {
    [sameArtifacts, crossArtifacts] = await Promise.all([
      sameCompleted ? listRunArtifacts(sameVersionRun.id) : undefined,
      crossCompleted ? listRunArtifacts(crossVersionRun.id) : undefined,
    ]);
  } catch (error) {
    const err = error instanceof Error ? error : new Error(String(error));
    core.error(`Failed to list breaking-change artifacts: ${err.message}`);
    errors.push(err);
    return { labels, errors };
  }

  const { BREAKING_CHANGE, VERSIONING } = REVIEW_REQUIRED_LABELS;
  const sameBc = readLabelDecision(sameArtifacts, BREAKING_CHANGE, sameVersionRun?.conclusion);
  const crossBc = readLabelDecision(crossArtifacts, BREAKING_CHANGE, crossVersionRun?.conclusion);
  const sameVer = readLabelDecision(sameArtifacts, VERSIONING, sameVersionRun?.conclusion);
  const crossVer = readLabelDecision(crossArtifacts, VERSIONING, crossVersionRun?.conclusion);

  const hasBc = labels.includes(BREAKING_CHANGE);
  const hasVer = labels.includes(VERSIONING);
  const addBc = sameBc === true || crossBc === true;
  const removeBc = sameBc === false && crossBc === false;
  const bcActive = addBc || (hasBc && !removeBc);
  const addVer = !bcActive && (sameVer === true || crossVer === true);
  const removeVer = bcActive || (sameVer === false && crossVer === false);

  const toAdd: string[] = [];
  if (addBc && !hasBc) toAdd.push(BREAKING_CHANGE);
  if (addVer && !hasVer) toAdd.push(VERSIONING);

  const toRemove: string[] = [];
  if (removeBc && hasBc) toRemove.push(BREAKING_CHANGE);
  if (removeVer && hasVer) toRemove.push(VERSIONING);

  // Add replacement labels before removing superseded ones so an add failure keeps existing review labels.
  if (toAdd.length > 0) {
    try {
      core.info(`Adding labels [${toAdd.join(", ")}] to ${owner}/${repo}#${issueNumber}.`);
      await github.rest.issues.addLabels({ owner, repo, issue_number: issueNumber, labels: toAdd });
      labels.push(...toAdd);
    } catch (error) {
      const err = error instanceof Error ? error : new Error(String(error));
      core.error(`Failed to add labels [${toAdd.join(", ")}]: ${err.message}`);
      errors.push(err);
      return { labels, errors };
    }
  }

  for (const label of toRemove) {
    try {
      core.info(`Removing label '${label}' from ${owner}/${repo}#${issueNumber}.`);
      await removeLabelIfPresent(github, owner, repo, issueNumber, label);
      labels.splice(labels.indexOf(label), 1);
    } catch (error) {
      const err = error instanceof Error ? error : new Error(String(error));
      core.error(`Failed to remove label '${label}': ${err.message}`);
      errors.push(err);
    }
  }

  return { labels, errors };
}
