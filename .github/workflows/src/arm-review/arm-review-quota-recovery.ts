import { getLatestCommitStatuses } from "../../../packages/github-core/src/commit-statuses.ts";
import type { GitHubScriptArgs } from "../../../packages/github-core/src/github.ts";
import { ARM_HUMAN_REVIEW_REQUIRED } from "../arm-auto-signoff/arm-auto-signoff-labels.ts";
import {
  ARM_SEMANTIC_REVIEW_STATUS,
  getLatestSemanticReviewStatus,
} from "../arm-auto-signoff/arm-semantic-review.ts";

export const ARM_QUOTA_RECOVERY_ARTIFACT = "arm-review-quota-recovery";
const REVIEW_WORKFLOW = "arm-api-review.lock.yml";
const DISCOVERY_PAGE_SIZE = 20;
const MAX_DISCOVERY_PAGES = 2;
const MIN_DISCOVERY_QUOTA = 100;

/** Trusted startup-quota evidence: attempt 0 permits one handoff; attempt 1 permits cleanup only. */
export type ArmQuotaRecoveryRecord = {
  version: 1;
  stage: "resolve-target";
  repository: string;
  pullNumber: number;
  headSha: string;
  reservationUrl: string;
  sourceRunId: number;
  sourceRunAttempt: number;
  recoveryAttempt: 0 | 1;
  observedAt: number;
  resetAt: number;
};

type RecoveryIdentity = Omit<
  ArmQuotaRecoveryRecord,
  "version" | "stage" | "observedAt" | "resetAt"
>;

type ReviewerRun = Awaited<
  ReturnType<GitHubScriptArgs["github"]["rest"]["actions"]["getWorkflowRun"]>
>["data"];

function isTrustedFailedReviewerRun(source: ReviewerRun, repository: string): boolean {
  return (
    source.path === `.github/workflows/${REVIEW_WORKFLOW}` &&
    source.event === "workflow_dispatch" &&
    source.status === "completed" &&
    source.conclusion === "failure" &&
    source.actor?.login === "github-actions[bot]" &&
    source.triggering_actor?.login === "github-actions[bot]" &&
    source.repository.full_name === repository &&
    source.head_repository?.full_name === repository
  );
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

function isPositiveInteger(value: unknown): value is number {
  return typeof value === "number" && Number.isSafeInteger(value) && value > 0;
}

/**
 * Validates startup evidence, including repository-bound reservation URLs and reset-time bounds.
 * @param value Untrusted artifact content to validate.
 * @returns The validated record; attempt 1 never authorizes another review dispatch.
 * @throws If the record is malformed, unsupported, or outside the reset-time bounds.
 */
export function parseArmQuotaRecoveryRecord(value: unknown): ArmQuotaRecoveryRecord {
  if (
    !isRecord(value) ||
    value.version !== 1 ||
    value.stage !== "resolve-target" ||
    typeof value.repository !== "string" ||
    !/^[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+$/.test(value.repository) ||
    !isPositiveInteger(value.pullNumber) ||
    typeof value.headSha !== "string" ||
    !/^[0-9a-f]{40}$/i.test(value.headSha) ||
    typeof value.reservationUrl !== "string" ||
    !isPositiveInteger(value.sourceRunId) ||
    !isPositiveInteger(value.sourceRunAttempt) ||
    (value.recoveryAttempt !== 0 && value.recoveryAttempt !== 1) ||
    !isPositiveInteger(value.observedAt) ||
    !isPositiveInteger(value.resetAt) ||
    value.resetAt <= value.observedAt ||
    value.resetAt - value.observedAt > 90 * 60_000
  ) {
    throw new Error("Invalid ARM quota recovery record");
  }
  const reservation = new URL(value.reservationUrl);
  const expectedPrefix = `/${value.repository}/actions/runs/`;
  if (
    reservation.origin !== "https://github.com" ||
    reservation.username ||
    reservation.password ||
    reservation.search ||
    reservation.hash ||
    !reservation.pathname.startsWith(expectedPrefix) ||
    !/^[1-9]\d*$/.test(reservation.pathname.slice(expectedPrefix.length))
  ) {
    throw new Error("Invalid ARM quota recovery reservation");
  }
  return value as ArmQuotaRecoveryRecord;
}

/**
 * Captures a proven primary-core quota denial from the initial PR lookup.
 * @param error GitHub API failure carrying structured quota headers.
 * @param identity Trusted dispatch correlation, including the recovery counter.
 * @param observedAt Observation time in epoch milliseconds.
 * @returns Validated evidence, or undefined for unrelated failures or invalid correlation.
 */
export function createArmQuotaRecoveryRecord(
  error: unknown,
  identity: RecoveryIdentity,
  observedAt = Date.now(),
): ArmQuotaRecoveryRecord | undefined {
  if (!isRecord(error) || !isRecord(error.response)) return undefined;
  const { status, headers } = error.response;
  if ((status !== 403 && status !== 429) || !isRecord(headers)) return undefined;
  const getHeader = (name: string) =>
    Object.entries(headers).find(([key]) => key.toLowerCase() === name)?.[1];
  if (getHeader("x-ratelimit-remaining") !== "0") return undefined;
  const resource = getHeader("x-ratelimit-resource");
  if (resource !== undefined && resource !== "core") return undefined;
  const reset = getHeader("x-ratelimit-reset");
  if (typeof reset !== "string" || !/^[1-9]\d*$/.test(reset)) return undefined;
  try {
    return parseArmQuotaRecoveryRecord({
      ...identity,
      version: 1,
      stage: "resolve-target",
      observedAt,
      resetAt: Number(reset) * 1000,
    });
  } catch {
    return undefined;
  }
}

/** Reports whether reset plus the safety margin has passed and the six-hour evidence window remains. */
export function isArmQuotaRecoveryDue(record: ArmQuotaRecoveryRecord, now = Date.now()) {
  return now >= record.resetAt + 60_000 && now <= record.observedAt + 6 * 60 * 60_000;
}

/**
 * Finds at most five trusted failures by scanning remaining quota artifacts, not run history.
 * @param now Current time in epoch milliseconds, used to restrict discovery to the last six hours.
 * @returns Failed reviewer run IDs whose evidence still requires validation by the consumer.
 * @throws If GitHub cannot supply quota, workflow-run, or artifact metadata.
 */
export async function findArmQuotaRecoveryRuns(
  { github, context, core }: GitHubScriptArgs,
  now = Date.now(),
): Promise<number[]> {
  const { data: quota } = await github.rest.rateLimit.get();
  if (quota.resources.core.remaining < MIN_DISCOVERY_QUOTA) {
    core.info("ARM quota recovery deferred: fewer than 100 core requests remain");
    return [];
  }
  const maxPages = Math.min(
    MAX_DISCOVERY_PAGES,
    Math.floor(quota.resources.core.remaining / MIN_DISCOVERY_QUOTA),
  );
  const candidates: number[] = [];
  const seen = new Set<number>();
  const repository = `${context.repo.owner}/${context.repo.repo}`;
  for (let page = 1; page <= maxPages; page++) {
    const { data } = await github.rest.actions.listArtifactsForRepo({
      ...context.repo,
      name: ARM_QUOTA_RECOVERY_ARTIFACT,
      per_page: DISCOVERY_PAGE_SIZE,
      page,
    });
    for (const artifact of data.artifacts) {
      const createdAt = Date.parse(artifact.created_at ?? "");
      const runId = artifact.workflow_run?.id;
      if (
        artifact.name !== ARM_QUOTA_RECOVERY_ARTIFACT ||
        artifact.expired ||
        !Number.isFinite(createdAt) ||
        createdAt > now ||
        now - createdAt > 6 * 60 * 60_000 ||
        !isPositiveInteger(runId) ||
        seen.has(runId)
      )
        continue;
      seen.add(runId);
      const { data: source } = await github.rest.actions.getWorkflowRun({
        ...context.repo,
        run_id: runId,
      });
      if (isTrustedFailedReviewerRun(source, repository)) candidates.push(runId);
      if (candidates.length === 5) return candidates;
    }
    if (data.artifacts.length < DISCOVERY_PAGE_SIZE) break;
  }
  return candidates;
}

/**
 * Validates source, current head, and reservation ownership; only dispatch requires readiness.
 * @param value Untrusted startup-quota evidence to validate.
 * @param sourceRunId Failed reviewer run from which the evidence was downloaded.
 * @param dryRun When true, perform eligibility reads without any writes or dispatches.
 * @param now Current time in epoch milliseconds, used for reset and expiry checks.
 * @returns True only after dispatching attempt 1; terminal cleanup and skipped work return false.
 * @throws For invalid evidence or failed GitHub operations; failed cleanup preserves both errors.
 */
export async function recoverArmQuotaReview(
  { github, context, core }: GitHubScriptArgs,
  value: unknown,
  sourceRunId: number,
  dryRun: boolean,
  now = Date.now(),
): Promise<boolean> {
  const record = parseArmQuotaRecoveryRecord(value);
  const { owner, repo } = context.repo;
  const repository = `${owner}/${repo}`;
  if (
    record.repository !== repository ||
    record.sourceRunId !== sourceRunId ||
    !isArmQuotaRecoveryDue(record, now)
  ) {
    core.info("ARM quota evidence is not current or does not match this recovery source");
    return false;
  }
  const { data: source } = await github.rest.actions.getWorkflowRun({
    owner,
    repo,
    run_id: sourceRunId,
  });
  if (
    !isTrustedFailedReviewerRun(source, repository) ||
    source.run_attempt !== record.sourceRunAttempt
  ) {
    core.info("ARM quota recovery source is not a trusted failed automatic startup");
    return false;
  }
  const finish = async (recovered: boolean) => {
    if (!dryRun) {
      const { data } = await github.rest.actions.listWorkflowRunArtifacts({
        owner,
        repo,
        run_id: sourceRunId,
        per_page: 100,
      });
      const artifacts = data.artifacts.filter(
        (artifact) => artifact.name === ARM_QUOTA_RECOVERY_ARTIFACT,
      );
      if (artifacts.length > 1) throw new Error("Conflicting ARM quota recovery artifacts");
      if (artifacts.length === 1) {
        core.info(`Retiring handled ARM quota recovery evidence: ${JSON.stringify(record)}`);
        await github.rest.actions.deleteArtifact({ owner, repo, artifact_id: artifacts[0].id });
      }
    }
    return recovered;
  };
  const getPull = () => github.rest.pulls.get({ owner, repo, pull_number: record.pullNumber });
  const isEligible = (pull: Awaited<ReturnType<typeof getPull>>["data"]) => {
    if (pull.head.sha !== record.headSha || source.head_branch !== pull.base.repo.default_branch)
      return false;
    if (record.recoveryAttempt === 1) return true;
    const labels = pull.labels.map((label) => label.name);
    return (
      pull.state === "open" &&
      !pull.draft &&
      ["ARMReview", "WaitForARMFeedback", "ARMInitialReviewRequested"].every((label) =>
        labels.includes(label),
      ) &&
      ![
        "NotReadyForARMReview",
        "ARMChangesRequested",
        ARM_HUMAN_REVIEW_REQUIRED,
        "ARMManualSignoffRequired",
        "ARMSignedOff",
        "skip-arm-review",
      ].some((label) => labels.includes(label))
    );
  };
  const ownsReservation = async () => {
    const status = getLatestSemanticReviewStatus(
      await getLatestCommitStatuses(github, owner, repo, record.headSha),
    );
    return status?.state === "pending" && status.target_url === record.reservationUrl;
  };
  const { data: pull } = await getPull();
  if (!isEligible(pull) || !(await ownsReservation())) return finish(false);
  if (dryRun) {
    core.info(`ARM quota recovery dry run: PR #${record.pullNumber} is eligible`);
    return false;
  }
  const { data: current } = await getPull();
  if (!isEligible(current) || !(await ownsReservation())) return finish(false);
  if (record.recoveryAttempt === 1) {
    await github.rest.repos.createCommitStatus({
      owner,
      repo,
      sha: record.headSha,
      context: ARM_SEMANTIC_REVIEW_STATUS,
      state: "error",
      description:
        "Review incomplete: automatic quota retry failed at startup; retry with /arm-review",
      target_url:
        `${context.serverUrl}/${repository}/actions/runs/${record.sourceRunId}` +
        `/attempts/${record.sourceRunAttempt}`,
    });
    return finish(false);
  }
  const sourceUrl = `${context.serverUrl}/${repository}/actions/runs/${context.runId}`;
  try {
    await github.rest.repos.createCommitStatus({
      owner,
      repo,
      sha: record.headSha,
      context: ARM_SEMANTIC_REVIEW_STATUS,
      state: "pending",
      description: "ARM API semantic review is queued after quota reset",
      target_url: sourceUrl,
    });
    await github.rest.actions.createWorkflowDispatch({
      owner,
      repo,
      workflow_id: REVIEW_WORKFLOW,
      ref: current.base.repo.default_branch,
      inputs: {
        pr_number: String(record.pullNumber),
        head_sha: record.headSha,
        reservation_url: sourceUrl,
        quota_recovery_attempt: "1",
      },
    });
  } catch (error) {
    try {
      const latest = getLatestSemanticReviewStatus(
        await getLatestCommitStatuses(github, owner, repo, record.headSha),
      );
      if (latest?.state === "pending" && latest.target_url === sourceUrl) {
        await github.rest.repos.createCommitStatus({
          owner,
          repo,
          sha: record.headSha,
          context: ARM_SEMANTIC_REVIEW_STATUS,
          state: "error",
          target_url: sourceUrl,
          description: "Review incomplete: quota recovery handoff failed; inspect run before retry",
        });
      }
    } catch (cleanupError) {
      throw new AggregateError(
        [error, cleanupError],
        "ARM quota recovery handoff and cleanup both failed",
        { cause: cleanupError },
      );
    }
    throw error;
  }
  core.info(`Dispatched one quota recovery for PR #${record.pullNumber} at ${record.headSha}`);
  return finish(true);
}
