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

export type StatusWorkflowRun = Pick<
  WorkflowRuns[number],
  "id" | "name" | "status" | "conclusion" | "updated_at" | "html_url" | "run_attempt"
>;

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

const ARM_SIGNOFF_STATUS_CONTEXTS = new Set(["Swagger Avocado", "Swagger LintDiff"]);
const PR_FULL_SYNC_ACTIONS = new Set(["opened", "synchronize", "reopened"]);

function matchesMonitoredWorkflow(
  workflowName: string | null | undefined,
  expected: string,
): boolean {
  return workflowName === expected || workflowName === `[TEST-IGNORE] ${expected}`;
}

/**
 * Selects only the monitored checks affected by the incoming GitHub event so unrelated triggers
 * (other workflows, non-override labels, or `workflow_dispatch`) exit without API calls.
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
 * Entry point called from Summarize Checks before dependency installation so required check
 * statuses update quickly with zero npm runtime dependencies.
 */
export async function syncMonitoredStatuses({
  github,
  context,
  core,
}: GitHubScriptArgs): Promise<void> {
  const checks = selectChecksForEvent(context);
  if (checks.length === 0) {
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

  const triggeringWorkflowRun =
    context.eventName === "workflow_run" && context.payload.action === "completed"
      ? (context.payload as WebhookEvent<"workflow-run", "completed">).workflow_run
      : undefined;

  await syncMonitoredStatusesImpl({
    owner,
    repo,
    head_sha,
    issue_number,
    target_url,
    github,
    core,
    checks,
    triggeringRun:
      triggeringWorkflowRun?.event === "pull_request" && triggeringWorkflowRun.head_sha === head_sha
        ? triggeringWorkflowRun
        : undefined,
  });
}
/* v8 ignore stop */

function mergeTriggeringRun(
  workflowRuns: readonly StatusWorkflowRun[],
  triggeringRun: StatusWorkflowRun | undefined,
  core: Core,
): StatusWorkflowRun[] {
  const merged = [...workflowRuns];
  if (!triggeringRun) {
    return merged;
  }

  // The list API can omit the triggering run or return it before completion.
  // Keep any listed version that represents a newer attempt of the same run.
  const index = merged.findIndex((run) => run.id === triggeringRun.id);
  if (index === -1) {
    core.info(
      `Using triggering workflow run ${triggeringRun.id} (attempt ${triggeringRun.run_attempt ?? "unknown"}) because it was omitted from the runs list.`,
    );
    merged.push(triggeringRun);
  } else if (
    triggeringRun.run_attempt !== undefined &&
    merged[index].run_attempt !== undefined &&
    (triggeringRun.run_attempt > merged[index].run_attempt ||
      (triggeringRun.run_attempt === merged[index].run_attempt &&
        merged[index].status !== CheckStatus.COMPLETED))
  ) {
    core.info(
      `Using triggering workflow run ${triggeringRun.id} (attempt ${triggeringRun.run_attempt}) because the listed run was stale.`,
    );
    merged[index] = triggeringRun;
  }

  return merged;
}

type DesiredCommitStatus = {
  state:
    | typeof CommitStatusState.SUCCESS
    | typeof CommitStatusState.FAILURE
    | typeof CommitStatusState.PENDING;
  description?: string;
  target_url: string;
  hasAnalyzerRun: boolean;
};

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
}: {
  owner: string;
  repo: string;
  issue_number: number;
  defaultTargetUrl: string;
  github: GitHub;
  core: Core;
  prLabels: readonly string[];
  workflowRuns: readonly StatusWorkflowRun[];
  check: MonitoredStatusCheck;
}): Promise<DesiredCommitStatus> {
  const { monitoredWorkflowName, overridingLabels } = check;
  let target_url = defaultTargetUrl;

  const run = workflowRuns
    .filter((wf) => matchesMonitoredWorkflow(wf.name, monitoredWorkflowName))
    .sort(invert(byDate((r) => r.updated_at)))[0];

  if (!run) {
    core.info(
      `No workflow runs found for '${monitoredWorkflowName}' or '[TEST-IGNORE] ${monitoredWorkflowName}'.`,
    );
  } else {
    target_url = run.html_url;

    if (run.conclusion === CheckConclusion.FAILURE) {
      const jobSummaryArtifacts = await github.paginate(
        github.rest.actions.listWorkflowRunArtifacts,
        {
          owner,
          repo,
          run_id: run.id,
          name: "job-summary",
          per_page: PER_PAGE_MAX,
        },
      );

      if (jobSummaryArtifacts.length === 0) {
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

  // Check overriding labels after resolving the analyzer run so approved statuses still link to its report.
  const foundOverridingLabel = overridingLabels.find((label) => prLabels.includes(label));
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
  triggeringRun,
}: {
  owner: string;
  repo: string;
  head_sha: string;
  issue_number: number;
  target_url: string;
  github: GitHub;
  core: Core;
  checks: readonly MonitoredStatusCheck[];
  triggeringRun?: StatusWorkflowRun;
}): Promise<void> {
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
    return;
  }

  const [labels, listedWorkflowRuns, latestStatuses] = await Promise.all([
    github.paginate(github.rest.issues.listLabelsOnIssue, {
      owner,
      repo,
      issue_number,
      per_page: PER_PAGE_MAX,
    }),
    github.paginate(github.rest.actions.listWorkflowRunsForRepo, {
      owner,
      repo,
      event: "pull_request",
      head_sha,
      per_page: PER_PAGE_MAX,
    }),
    getLatestCommitStatuses(github, owner, repo, head_sha),
  ]);

  const workflowRuns = mergeTriggeringRun(listedWorkflowRuns, triggeringRun, core);

  const prLabels = labels.map((label) => label.name);
  core.info(`Labels: ${inspect(prLabels)}`);

  const existingByContext = new Map(latestStatuses.map((status) => [status.context, status]));
  let armSignoffRecheckEmitted = false;
  const failures: string[] = [];

  for (const check of checks) {
    try {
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
      });

      if (isStatusUnchanged(existingByContext.get(check.requiredStatusName), desired)) {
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
      }

      // Publish immediately so a later check error in the same loop cannot suppress ARM recheck.
      if (!armSignoffRecheckEmitted && ARM_SIGNOFF_STATUS_CONTEXTS.has(check.requiredStatusName)) {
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
}
