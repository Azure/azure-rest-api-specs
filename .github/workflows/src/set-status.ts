import { inspect } from "node:util";
import { isFullGitSha } from "../../shared/src/git.ts";
import {
  CheckConclusion,
  CheckStatus,
  CommitStatusState,
  PER_PAGE_MAX,
} from "../../shared/src/github.ts";
import { byDate, invert } from "../../shared/src/sort.ts";
import {
  getLatestCommitStatuses,
  type LatestCommitStatus,
} from "../../packages/github-core/src/commit-statuses.ts";
import { extractInputs } from "../../packages/github-core/src/context.ts";
import type {
  Context,
  Core,
  GitHub,
  GitHubScriptArgs,
  WebhookEvent,
  WorkflowRuns,
} from "../../packages/github-core/src/github.ts";
import { TYPESPEC_SUPPRESSIONS_APPROVED_LABEL } from "./label.ts";

export type MonitoredStatusCheck = {
  monitoredWorkflowName: string;
  requiredStatusName: string;
  overridingLabels: readonly string[];
};

const BREAKING_CHANGE_OVERRIDING_LABELS = [
  "BreakingChange-Approved-Benign",
  "BreakingChange-Approved-BugFix",
  "BreakingChange-Approved-UserImpact",
  "BreakingChange-Approved-BranchPolicyException",
  "BreakingChange-Approved-Previously",
  "BreakingChange-Approved-Security",
  "BreakingChange-Approved-Retired",
  "Versioning-Approved-Benign",
  "Versioning-Approved-BugFix",
  "Versioning-Approved-PrivatePreview",
  "Versioning-Approved-BranchPolicyException",
  "Versioning-Approved-Previously",
  "Versioning-Approved-Retired",
  "Versioning-Approved-NotReleased",
] as const;

/**
 * Bypassable validation checks whose commit statuses are managed centrally by Summarize Checks.
 * Replaces the individual `*-status.yaml` `pull_request_target` workflows.
 */
export const MONITORED_STATUS_CHECKS: readonly MonitoredStatusCheck[] = [
  {
    monitoredWorkflowName: "Swagger Avocado - Analyze Code",
    requiredStatusName: "Swagger Avocado",
    overridingLabels: ["Approved-Avocado"],
  },
  {
    monitoredWorkflowName: "Swagger BreakingChange - Analyze Code",
    requiredStatusName: "Swagger BreakingChange",
    overridingLabels: BREAKING_CHANGE_OVERRIDING_LABELS,
  },
  {
    monitoredWorkflowName: "Breaking Change(Cross-Version) - Analyze Code",
    requiredStatusName: "Breaking Change(Cross-Version)",
    overridingLabels: BREAKING_CHANGE_OVERRIDING_LABELS,
  },
  {
    monitoredWorkflowName: "Swagger LintDiff - Analyze Code",
    requiredStatusName: "Swagger LintDiff",
    overridingLabels: ["Approved-LintDiff"],
  },
  {
    monitoredWorkflowName: "Swagger ModelValidation - Analyze Code",
    requiredStatusName: "Swagger ModelValidation",
    overridingLabels: ["Approved-ModelValidation"],
  },
  {
    monitoredWorkflowName: "Swagger SemanticValidation - Analyze Code",
    requiredStatusName: "Swagger SemanticValidation",
    overridingLabels: ["Approved-SemanticValidation"],
  },
  {
    monitoredWorkflowName: "TypeSpec Suppressions - Analyze Code",
    requiredStatusName: "TypeSpec Suppressions",
    overridingLabels: [TYPESPEC_SUPPRESSIONS_APPROVED_LABEL],
  },
];

/** Commit statuses whose updates require re-evaluating ARM Universal Auto SignOff. */
export const ARM_SIGNOFF_STATUS_CONTEXTS = new Set(["Swagger Avocado", "Swagger LintDiff"]);
const PR_FULL_SYNC_ACTIONS = new Set(["opened", "synchronize", "reopened"]);

function matchesMonitoredWorkflow(
  workflowName: string | null | undefined,
  expected: string,
): boolean {
  return workflowName === expected || workflowName === `[TEST-IGNORE] ${expected}`;
}

/**
 * Determines whether the incoming event should reconcile all monitored check statuses.
 * Because `run-summarize-checks` is serialized per PR, reconciling all monitored checks
 * (including on `workflow_dispatch`) ensures a surviving run catches updates from any
 * pending run evicted by concurrency without looping ARM signoff.
 */
export function shouldSyncStatusesForEvent(
  context: Pick<Context, "eventName" | "payload">,
): boolean {
  if (context.eventName === "workflow_dispatch") {
    return true;
  }

  if (context.eventName === "workflow_run") {
    const workflowRun = (context.payload as WebhookEvent<"workflow-run">).workflow_run;
    return Boolean(workflowRun && workflowRun.conclusion !== CheckConclusion.SKIPPED);
  }

  if (context.eventName === "pull_request_target") {
    const payload = context.payload as WebhookEvent<"pull-request">;
    return payload.pull_request?.state === "open";
  }

  return false;
}

/**
 * Selects the monitored checks directly targeted by the triggering event (used to determine
 * retry-safe ARM signoff eligibility without creating dispatch cycles).
 */
export function selectChecksForEvent(
  context: Pick<Context, "eventName" | "payload">,
  checks: readonly MonitoredStatusCheck[] = MONITORED_STATUS_CHECKS,
): MonitoredStatusCheck[] {
  if (context.eventName === "workflow_run") {
    const workflowRun = (context.payload as WebhookEvent<"workflow-run">).workflow_run;
    if (!workflowRun || workflowRun.conclusion === CheckConclusion.SKIPPED) {
      return [];
    }
    return checks.filter((check) =>
      matchesMonitoredWorkflow(workflowRun.name, check.monitoredWorkflowName),
    );
  }

  if (context.eventName === "pull_request_target") {
    const payload = context.payload as WebhookEvent<"pull-request">;
    if (payload.pull_request?.state !== "open") {
      return [];
    }
    if (PR_FULL_SYNC_ACTIONS.has(payload.action)) {
      return [...checks];
    }
    if (payload.action === "labeled" || payload.action === "unlabeled") {
      const labelName = (payload as WebhookEvent<"pull-request", "labeled">).label?.name;
      if (!labelName) {
        return [];
      }
      return checks.filter((check) => check.overridingLabels.includes(labelName));
    }
  }

  return [];
}

/* v8 ignore start */

/**
 * Standalone entry point for updating monitored check statuses with zero npm runtime dependencies.
 * Summarize Checks invokes `syncMonitoredStatusesImpl` directly so PR labels, workflow runs, and
 * artifact inventories are shared with PR feedback reconciliation and summary generation.
 */
export async function syncMonitoredStatuses({
  github,
  context,
  core,
}: GitHubScriptArgs): Promise<void> {
  if (!shouldSyncStatusesForEvent(context)) {
    core.info(
      `No monitored check statuses apply to event '${context.eventName}:${context.payload.action ?? ""}'.`,
    );
    core.setOutput("arm_signoff_recheck_needed", "false");
    return;
  }

  const { owner, repo, head_sha, issue_number } = await extractInputs(github, context, core);
  if (!issue_number || !head_sha) {
    core.warning(
      `No PR correlation found for event '${context.eventName}:${context.payload.action ?? ""}' ` +
        `(issue_number=${issue_number ?? "missing"}, head_sha=${head_sha || "missing"}); ` +
        `skipping monitored check status sync.`,
    );
    core.setOutput("arm_signoff_recheck_needed", "false");
    return;
  }

  const target_url =
    `https://github.com/${context.repo.owner}/${context.repo.repo}` +
    `/actions/runs/${context.runId}`;

  const eventTargetedContexts = new Set(
    selectChecksForEvent(context).map((check) => check.requiredStatusName),
  );

  await syncMonitoredStatusesImpl({
    owner,
    repo,
    head_sha,
    issue_number,
    target_url,
    github,
    core,
    checks: MONITORED_STATUS_CHECKS,
    eventTargetedContexts,
  });
}
/* v8 ignore stop */

type DesiredCommitStatus = {
  state:
    | typeof CommitStatusState.SUCCESS
    | typeof CommitStatusState.FAILURE
    | typeof CommitStatusState.PENDING;
  description?: string;
  target_url: string;
  hasAnalyzerRun: boolean;
};

function isSameFailedRunTarget(
  existing: LatestCommitStatus | undefined,
  runHtmlUrl: string,
  expectedState: string,
  expectedDescription: string | undefined,
): boolean {
  if (!existing || existing.state !== expectedState) {
    return false;
  }
  if ((existing.description ?? "") !== (expectedDescription ?? "")) {
    return false;
  }
  const url = existing.target_url ?? "";
  return url === runHtmlUrl || url.startsWith(`${runHtmlUrl}/job/`);
}

async function resolveDesiredStatus({
  owner,
  repo,
  issue_number,
  defaultTargetUrl,
  github,
  core,
  prLabels,
  workflowRuns,
  check,
  existing,
  ignoreOverrides,
  listRunArtifacts,
}: {
  owner: string;
  repo: string;
  issue_number: number;
  defaultTargetUrl: string;
  github: GitHub;
  core: Core;
  prLabels: readonly string[];
  workflowRuns: WorkflowRuns;
  check: MonitoredStatusCheck;
  existing?: LatestCommitStatus;
  ignoreOverrides: boolean;
  listRunArtifacts?: (runId: number) => Promise<ReadonlyArray<{ name: string }>>;
}): Promise<DesiredCommitStatus> {
  const { monitoredWorkflowName, overridingLabels } = check;
  let target_url = defaultTargetUrl;

  const run = workflowRuns
    .filter((wf) => matchesMonitoredWorkflow(wf.name, monitoredWorkflowName))
    .sort(invert(byDate((r) => r.updated_at)))[0];

  const foundOverridingLabel = ignoreOverrides
    ? undefined
    : overridingLabels.find((label) => prLabels.includes(label));
  const expectedState = foundOverridingLabel
    ? CommitStatusState.SUCCESS
    : run?.status === CheckStatus.COMPLETED
      ? run.conclusion === CheckConclusion.SUCCESS
        ? CommitStatusState.SUCCESS
        : CommitStatusState.FAILURE
      : CommitStatusState.PENDING;
  const expectedDescription = foundOverridingLabel
    ? `Found label '${foundOverridingLabel}'`
    : undefined;

  if (!run) {
    core.info(
      `No workflow runs found for '${monitoredWorkflowName}' or '[TEST-IGNORE] ${monitoredWorkflowName}'.`,
    );
  } else {
    target_url = run.html_url;

    if (run.conclusion === CheckConclusion.FAILURE) {
      if (isSameFailedRunTarget(existing, run.html_url, expectedState, expectedDescription)) {
        target_url = existing?.target_url ?? run.html_url;
      } else {
        const hasJobSummary = listRunArtifacts
          ? (await listRunArtifacts(run.id)).some((artifact) => artifact.name === "job-summary")
          : (
              await github.paginate(github.rest.actions.listWorkflowRunArtifacts, {
                owner,
                repo,
                run_id: run.id,
                name: "job-summary",
                per_page: PER_PAGE_MAX,
              })
            ).length > 0;

        if (!hasJobSummary) {
          const jobs = await github.paginate(github.rest.actions.listJobsForWorkflowRun, {
            owner,
            repo,
            run_id: run.id,
            per_page: PER_PAGE_MAX,
          });
          const failedJob = jobs.find((job) => job.conclusion === CheckConclusion.FAILURE);
          if (failedJob?.html_url) {
            target_url = `${failedJob.html_url}?pr=${issue_number}`;
          }
        }
      }
    }
  }

  // Check overriding labels after resolving the analyzer run so approved statuses still link to its report.
  if (foundOverridingLabel) {
    const description = `Found label '${foundOverridingLabel}'`;
    core.info(description);
    return {
      state: CommitStatusState.SUCCESS,
      description,
      target_url,
      hasAnalyzerRun: Boolean(run),
    };
  }

  if (run?.status === CheckStatus.COMPLETED) {
    return {
      state:
        run.conclusion === CheckConclusion.SUCCESS
          ? CommitStatusState.SUCCESS
          : CommitStatusState.FAILURE,
      target_url,
      hasAnalyzerRun: true,
    };
  }

  return {
    state: CommitStatusState.PENDING,
    target_url,
    hasAnalyzerRun: Boolean(run),
  };
}

function isStatusUnchanged(
  existing: LatestCommitStatus | undefined,
  desired: DesiredCommitStatus,
): boolean {
  if (
    !existing ||
    existing.state !== desired.state ||
    (existing.description ?? "") !== (desired.description ?? "")
  ) {
    return false;
  }
  // Avoid rewriting a pending fallback status solely because this run has a newer run ID.
  if (!desired.hasAnalyzerRun && desired.state === CommitStatusState.PENDING) {
    return true;
  }
  return (existing.target_url ?? "") === desired.target_url;
}

export async function syncMonitoredStatusesImpl({
  owner,
  repo,
  head_sha,
  issue_number,
  target_url,
  github,
  core,
  checks,
  eventTargetedContexts,
  armSignoffEligible = true,
  unverifiedOverrideContexts,
  prLabels: prefetchedLabels,
  workflowRuns: prefetchedWorkflowRuns,
  listRunArtifacts,
}: {
  owner: string;
  repo: string;
  head_sha: string;
  issue_number: number;
  target_url: string;
  github: GitHub;
  core: Core;
  checks: readonly MonitoredStatusCheck[];
  eventTargetedContexts?: ReadonlySet<string>;
  armSignoffEligible?: boolean;
  unverifiedOverrideContexts?: ReadonlySet<string>;
  prLabels?: readonly string[];
  workflowRuns?: WorkflowRuns;
  listRunArtifacts?: (runId: number) => Promise<ReadonlyArray<{ name: string }>>;
}): Promise<{ changedContexts: string[]; armSignoffRecheckNeeded: boolean }> {
  if (!isFullGitSha(head_sha)) {
    throw new Error(`head_sha is not a valid full git SHA: '${head_sha}'`);
  }
  core.setOutput("head_sha", head_sha);

  if (!Number.isInteger(issue_number) || issue_number <= 0) {
    throw new Error(`issue_number must be a positive integer: ${issue_number}`);
  }
  core.setOutput("issue_number", issue_number);

  if (checks.length === 0) {
    core.setOutput("arm_signoff_recheck_needed", "false");
    return { changedContexts: [], armSignoffRecheckNeeded: false };
  }

  const [prLabels, workflowRuns, latestStatuses] = await Promise.all([
    prefetchedLabels
      ? Promise.resolve(prefetchedLabels)
      : github
          .paginate(github.rest.issues.listLabelsOnIssue, {
            owner,
            repo,
            issue_number,
            per_page: PER_PAGE_MAX,
          })
          .then((labels) => labels.map((label) => label.name)),
    prefetchedWorkflowRuns
      ? Promise.resolve(prefetchedWorkflowRuns)
      : github.paginate(github.rest.actions.listWorkflowRunsForRepo, {
          owner,
          repo,
          event: "pull_request",
          head_sha,
          per_page: PER_PAGE_MAX,
        }),
    getLatestCommitStatuses(github, owner, repo, head_sha),
  ]);

  core.info(`Labels: ${inspect(prLabels)}`);

  const existingByContext = new Map(latestStatuses.map((status) => [status.context, status]));
  const changedContexts: string[] = [];
  let armSignoffRecheckEmitted = false;
  const failures: string[] = [];

  for (const check of checks) {
    try {
      const existing = existingByContext.get(check.requiredStatusName);
      const desired = await resolveDesiredStatus({
        owner,
        repo,
        issue_number,
        defaultTargetUrl: target_url,
        github,
        core,
        prLabels,
        workflowRuns,
        check,
        existing,
        ignoreOverrides: Boolean(unverifiedOverrideContexts?.has(check.requiredStatusName)),
        listRunArtifacts,
      });

      let statusChanged = false;
      if (isStatusUnchanged(existing, desired)) {
        core.info(
          `Status for '${check.requiredStatusName}' is already '${desired.state}'; skipping redundant write.`,
        );
      } else {
        core.info(`Setting status to '${desired.state}' for '${check.requiredStatusName}'`);
        await github.rest.repos.createCommitStatus({
          owner,
          repo,
          sha: head_sha,
          state: desired.state,
          context: check.requiredStatusName,
          ...(desired.description !== undefined ? { description: desired.description } : {}),
          target_url: desired.target_url,
        });
        statusChanged = true;
        changedContexts.push(check.requiredStatusName);
      }

      // Publish immediately so a later check error in the same loop cannot suppress ARM recheck.
      // Trigger on actual ARM status transitions or when the triggering event directly targeted
      // an ARM status check (retry safety), avoiding dispatch loops on unchanged workflow_dispatch.
      if (
        !armSignoffRecheckEmitted &&
        armSignoffEligible &&
        ARM_SIGNOFF_STATUS_CONTEXTS.has(check.requiredStatusName) &&
        (statusChanged || Boolean(eventTargetedContexts?.has(check.requiredStatusName)))
      ) {
        armSignoffRecheckEmitted = true;
        core.setOutput("arm_signoff_recheck_needed", "true");
      }
    } catch (error) {
      const message = error instanceof Error ? error.message : String(error);
      core.error(`Failed to sync status '${check.requiredStatusName}': ${message}`);
      failures.push(`${check.requiredStatusName}: ${message}`);
    }
  }

  if (!armSignoffRecheckEmitted) {
    core.setOutput("arm_signoff_recheck_needed", "false");
  }

  if (failures.length > 0) {
    throw new Error(`Failed to sync ${failures.length} check status(es): ${failures.join("; ")}`);
  }

  return { changedContexts, armSignoffRecheckNeeded: armSignoffRecheckEmitted };
}
