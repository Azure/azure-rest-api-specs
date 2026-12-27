import { readFile } from "node:fs/promises";
import { CommitStatusState, PER_PAGE_MAX } from "../../../shared/src/github.ts";
import { getWorkflowRunArtifactInputs } from "../../../packages/github-core/src/context.ts";
import { getLatestCommitStatuses } from "../../../packages/github-core/src/commit-statuses.ts";
import type { GitHubScriptArgs } from "../../../packages/github-core/src/github.ts";
import { retry } from "../../../packages/github-core/src/retries.ts";
import { ARM_HUMAN_REVIEW_REQUIRED } from "./arm-auto-signoff-labels.ts";
import { verifyFinalCriticVerdict } from "./arm-critic-verification.ts";
import {
  addSpecificationChanges,
  ARM_SEMANTIC_REVIEW_STATUS,
  checkPullRequestSize,
  evaluateSemanticReview,
  getLatestSemanticReviewStatus,
  isSuccessfulCriticVerdict,
  MANUAL_REVIEW_DESCRIPTION_PREFIX,
  parseSemanticReviewResult,
  REVIEW_INCOMPLETE_DESCRIPTION_PREFIX,
  SemanticReviewCompletion,
  SemanticReviewScope,
  SPECIFICATION_OVER_LIMITS_REASON,
  type PullRequestCounts,
  type SpecificationTotals,
  type EvaluatedSemanticReview,
} from "./arm-semantic-review.ts";

/*
 * I/O for the `ARM Semantic Review` commit status. These functions run in trusted reviewer jobs
 * (`record_arm_semantic_review` and the `conclusion` job) and treat the model's output as
 * untrusted data. The PR number, head SHA, and run attempt always come from the run's own
 * artifacts and environment, never from the model.
 *
 * GitHub caps commit status descriptions at 140 characters. Every description published here is a
 * short fixed string, so none can exceed it.
 */

/** Returned when the run has no trusted PR/SHA correlation and no status was published. */
const EMPTY_RESULT = {
  headSha: "",
  issueNumber: 0,
  statusPublished: false,
};

/**
 * Builds the `target_url` of this run and attempt. It is published on every status this run
 * writes and is how a later reader tells whether a status belongs to this exact run, which is what
 * lets the finalizer avoid overwriting a newer run.
 *
 * Reads the attempt from `GITHUB_RUN_ATTEMPT`, which GitHub Actions always sets.
 */
function getRunStatusUrl(
  { serverUrl, runId }: GitHubScriptArgs["context"],
  owner: string,
  repo: string,
) {
  return `${serverUrl}/${owner}/${repo}/actions/runs/${runId}/attempts/${process.env.GITHUB_RUN_ATTEMPT}`;
}

/**
 * Independently verifies that the PR is small enough for the reviewer to have covered all of it,
 * because the model's own `scope` is untrusted. The rules live in `arm-semantic-review.ts`.
 * Reuse the PR snapshot checked for escalation. Only when the
 * PR's totals are over the limits does it list the files, page by page, and it stops as soon as
 * the `specification/` changes are over the limits.
 *
 * @returns A short fixed reason when a human must review, or `undefined` when the PR is within
 *   the limits. The reason is published in the status, so it must never include model output.
 */
async function getOversizeReason(
  github: GitHubScriptArgs["github"],
  core: GitHubScriptArgs["core"],
  owner: string,
  repo: string,
  issueNumber: number,
  pullRequest: PullRequestCounts,
): Promise<string | undefined> {
  core.info(
    `PR #${issueNumber} size: ${pullRequest.changed_files} files, ` +
      `+${pullRequest.additions} -${pullRequest.deletions} lines`,
  );

  const size = checkPullRequestSize(pullRequest);
  if (size.outcome === "manual-review") {
    core.info(`Cannot be proven within the limits: ${size.reason}`);
    return size.reason;
  }
  if (size.outcome === "within") {
    core.info(
      "Within the limits overall, so the specification/ subset is too: no file list needed",
    );
    return undefined;
  }

  core.info("Over the limits overall: counting only the specification/ changes");
  const totals: SpecificationTotals = { files: 0, lines: 0 };
  let pages = 0;
  let overLimit = false;
  await github.paginate(
    github.rest.pulls.listFiles,
    { owner, repo, pull_number: issueNumber, per_page: PER_PAGE_MAX },
    (response, done) => {
      pages++;
      overLimit = addSpecificationChanges(totals, response.data);
      core.info(
        `  page ${pages}: ${totals.files} specification/ files, ${totals.lines} lines so far`,
      );
      if (overLimit) {
        core.info("  already over the limits, so the remaining pages are not needed");
        done();
      }
      return [];
    },
  );

  if (overLimit) {
    return SPECIFICATION_OVER_LIMITS_REASON;
  }
  core.info(
    `specification/ changes are within the limits: ${totals.files} files, ${totals.lines} lines`,
  );
  return undefined;
}
/**
 * Writes one `ARM Semantic Review` commit status on the reviewed SHA.
 *
 * @param targetUrl The `target_url` identifying this run and attempt.
 * @param status The state and description to publish.
 */
async function publishStatus(
  { github, core }: Pick<GitHubScriptArgs, "github" | "core">,
  owner: string,
  repo: string,
  headSha: string,
  targetUrl: string,
  status: EvaluatedSemanticReview,
): Promise<void> {
  core.info(`${ARM_SEMANTIC_REVIEW_STATUS}: ${status.state} - ${status.description}`);
  await github.rest.repos.createCommitStatus({
    owner,
    repo,
    sha: headSha,
    state: status.state,
    context: ARM_SEMANTIC_REVIEW_STATUS,
    description: status.description,
    target_url: targetUrl,
  });
}

/** A missing hold on a retry may be a human resolution, not a failed write. */
async function holdRemovedSince(
  github: GitHubScriptArgs["github"],
  owner: string,
  repo: string,
  issueNumber: number,
  publishedAt: string,
): Promise<boolean> {
  const removals = await github.paginate(
    github.rest.issues.listEvents,
    { owner, repo, issue_number: issueNumber, per_page: PER_PAGE_MAX },
    (response, done) => {
      const removed = response.data.some(
        (event) =>
          event.event === "unlabeled" &&
          "label" in event &&
          event.label?.name === ARM_HUMAN_REVIEW_REQUIRED &&
          event.created_at >= publishedAt,
      );
      if (removed) done();
      return removed ? [true] : [];
    },
  );
  return removals.length > 0;
}

/**
 * Validates one trusted ARM reviewer safe output and publishes its head-bound status.
 * This runs inside the reviewer workflow, before workflow_run consumers are triggered.
 *
 * Steps: read the trusted `head-sha` and `issue-number` artifacts; parse and validate the model's
 * result; verify the final Critic against GitHub-hosted runtime logs for this attempt; independently
 * check the PR's size; map the evidence to a status; publish it. Any failure
 * while validating or reading the PR is published as `Review incomplete` with a fixed description,
 * and the details go to the run log.
 *
 * The status is bound to the reviewed SHA, so a result for a commit that is no longer the PR head
 * is harmless: Universal Auto-Signoff reads only the current head's statuses.
 *
 * Requires `GH_AW_AGENT_OUTPUT` (the path to `agent_output.json`) in the environment.
 *
 * @returns The correlation used and whether a status was published. Nothing is published when the
 *   run has no trusted PR/SHA correlation.
 * @throws If the trusted artifacts conflict with each other.
 */
export default async function publishArmSemanticReviewStatus({
  github,
  context,
  core,
}: GitHubScriptArgs): Promise<{
  headSha: string;
  issueNumber: number;
  statusPublished: boolean;
}> {
  const { owner, repo } = context.repo;
  const { headSha, issueNumber } = await getWorkflowRunArtifactInputs({
    github,
    core,
    owner,
    repo,
    runId: context.runId,
  });
  if (!headSha || !(issueNumber > 0)) {
    core.info("The reviewer run has no trusted PR/SHA correlation; status is unchanged");
    return EMPTY_RESULT;
  }
  core.info(`Publishing for PR #${issueNumber} at ${headSha}`);

  let status: EvaluatedSemanticReview;
  let escalate = false;
  try {
    const agentOutput = JSON.parse(
      await readFile(process.env.GH_AW_AGENT_OUTPUT ?? "", "utf8"),
    ) as unknown;
    const result = parseSemanticReviewResult(agentOutput);
    core.info(
      `Reviewer reported: scope=${result.reviewScope}, completeness=${result.completion}, ` +
        `incomplete reason=${result.incompleteReason}, Blocking findings=${result.blockingCount}, ` +
        `NEW Blocking findings=${result.newBlockingCount}`,
    );

    status = evaluateSemanticReview(result);
    const claimsVerifiedCompletion =
      result.completion === SemanticReviewCompletion.Complete &&
      isSuccessfulCriticVerdict(result.criticVerdict);
    if (claimsVerifiedCompletion) {
      const attempt = process.env.GITHUB_RUN_ATTEMPT ?? "";
      if (!/^[1-9]\d*$/.test(attempt) || !Number.isSafeInteger(Number(attempt))) {
        throw new Error("Missing or invalid workflow run attempt");
      }
      const jobs = await github.paginate(github.rest.actions.listJobsForWorkflowRunAttempt, {
        owner,
        repo,
        run_id: context.runId,
        attempt_number: Number(attempt),
        per_page: PER_PAGE_MAX,
      });
      const agents = jobs.filter((job) => job.name === "agent");
      if (agents.length !== 1 || agents[0].conclusion !== "success") {
        throw new Error("Missing or unsuccessful ARM reviewer agent job");
      }
      const { data: jobLog } = await github.rest.actions.downloadJobLogsForWorkflowRun({
        owner,
        repo,
        job_id: agents[0].id,
      });
      if (typeof jobLog !== "string") throw new Error("ARM reviewer job log is unavailable");
      verifyFinalCriticVerdict(jobLog, result, `${owner}/${repo}#${issueNumber}`, headSha);
      core.info("Final Critic verdict matches this attempt's runtime invocation and response");
    }
    if (claimsVerifiedCompletion && result.reviewScope === SemanticReviewScope.Full) {
      // Only a claim of a full, complete review can authorize signoff, so only that claim needs
      // verifying. A scoped or incomplete review (the oversized PRs, where the check is the most
      // expensive) is already withheld.
      const { data: pr } = await github.rest.pulls.get({ owner, repo, pull_number: issueNumber });
      const reason = await getOversizeReason(github, core, owner, repo, issueNumber, pr);
      if (reason) {
        core.info(`The reviewer claimed a full review, but ${reason}: manual review required`);
        status = {
          state: CommitStatusState.ERROR,
          description: `${MANUAL_REVIEW_DESCRIPTION_PREFIX}${reason}`,
        };
      } else if (result.newBlockingCount > 0) {
        // Unlike a commit status, a label is not scoped to the reviewed SHA.
        escalate =
          pr.state === "open" &&
          pr.head.sha === headSha &&
          !pr.labels.some((label) => label.name === ARM_HUMAN_REVIEW_REQUIRED);
      }
    } else {
      core.info("Review is not verified, full, and complete: skipping the size check");
    }
  } catch (error) {
    // Any failure here, including a transient GitHub API error, is reported as incomplete rather
    // than as a manual-review hold, so a re-run can still produce a passing result. The details go
    // to the run log: raw error text can include runner paths and must not reach a public status.
    core.warning(error instanceof Error ? error.message : String(error));
    status = {
      state: CommitStatusState.ERROR,
      description: `${REVIEW_INCOMPLETE_DESCRIPTION_PREFIX}result could not be validated`,
    };
  }

  const targetUrl = getRunStatusUrl(context, owner, repo);
  let statusPublished = false;
  await retry(
    async () => {
      const latest = getLatestSemanticReviewStatus(
        await getLatestCommitStatuses(github, owner, repo, headSha),
      );
      if (latest?.target_url !== targetUrl) {
        core.info("This reviewer attempt no longer owns the status; result is unchanged");
        return;
      }
      if (!statusPublished && latest.state === CommitStatusState.PENDING) {
        await publishStatus({ github, core }, owner, repo, headSha, targetUrl, status);
        statusPublished = true;
      } else if (
        !escalate ||
        latest.state !== CommitStatusState.FAILURE ||
        latest.description !== status.description ||
        (await holdRemovedSince(github, owner, repo, issueNumber, latest.updated_at))
      ) {
        core.info("No outstanding escalation for this attempt; result is unchanged");
        return;
      }
      if (!escalate) return;

      // Status publication can race a push or closure. Check again immediately before
      // every PR-wide write, including a retry after a partial publication.
      const { data: pr } = await github.rest.pulls.get({ owner, repo, pull_number: issueNumber });
      if (
        pr.state !== "open" ||
        pr.head.sha !== headSha ||
        pr.labels.some((label) => label.name === ARM_HUMAN_REVIEW_REQUIRED)
      ) {
        core.info("Skipping stale or duplicate ARM reviewer escalation");
        return;
      }
      await github.rest.issues.addLabels({
        owner,
        repo,
        issue_number: issueNumber,
        labels: [ARM_HUMAN_REVIEW_REQUIRED],
        // Retry the guarded operation, not a bare label POST against a potentially new head.
        request: { retries: 0 },
      });
      core.info(
        `ARM reviewer escalation: ${ARM_HUMAN_REVIEW_REQUIRED} on #${issueNumber} at ${headSha} (${targetUrl})`,
      );
    },
    { maxRetries: escalate ? 1 : 0, logger: core.warning },
  );
  return { headSha, issueNumber, statusPublished };
}

/**
 * Resolves this run's Pending status when the record job never published a result: the agent
 * failed, took a noop path, was cancelled, or threat detection did not pass. It reads no agent
 * output and only acts when this exact run and attempt still owns the newest status, so a newer
 * run's status is never overwritten. The resulting status is Review incomplete, never a
 * manual-review hold, because these outcomes are not a property of the PR.
 *
 * @returns Whether a status was published.
 * @throws If the trusted artifacts conflict with each other.
 */
export async function finalizeUnpublishedArmSemanticReview({
  github,
  context,
  core,
}: GitHubScriptArgs): Promise<{ statusPublished: boolean }> {
  const { owner, repo } = context.repo;
  const { headSha } = await getWorkflowRunArtifactInputs({
    github,
    core,
    owner,
    repo,
    runId: context.runId,
  });
  if (!headSha) {
    core.info("The reviewer run has no trusted head SHA; status is unchanged");
    return { statusPublished: false };
  }

  const targetUrl = getRunStatusUrl(context, owner, repo);
  core.info(`Checking whether ${targetUrl} left a Pending status on ${headSha}`);
  const statuses = await getLatestCommitStatuses(github, owner, repo, headSha);
  const latestStatus = getLatestSemanticReviewStatus(statuses);
  core.info(
    `Latest ${ARM_SEMANTIC_REVIEW_STATUS}: ${latestStatus?.state ?? "none"} ` +
      `(${latestStatus?.target_url ?? "no url"})`,
  );
  if (latestStatus?.state !== CommitStatusState.PENDING || latestStatus.target_url !== targetUrl) {
    core.info("This run does not own a Pending status; status is unchanged");
    return { statusPublished: false };
  }

  await publishStatus({ github, core }, owner, repo, headSha, targetUrl, {
    state: CommitStatusState.ERROR,
    description: `${REVIEW_INCOMPLETE_DESCRIPTION_PREFIX}reviewer did not publish a result`,
  });
  return { statusPublished: true };
}
