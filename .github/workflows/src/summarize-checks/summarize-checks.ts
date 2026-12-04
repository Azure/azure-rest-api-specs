import type {
  CheckRuns,
  CommitStatuses,
  Core,
  GitHub,
  GitHubScriptArgs,
  RestEndpointMethodTypes,
  WebhookEvent,
  WorkflowRuns,
} from "@azure-tools/github-core/github";
/*
  This file is a github script. It will be called directly from a github-script action. This code is a simplified
  amalgamation of logic that previously resided in the `PR Summary` check and various events within the `pipelinebot`.
  Both from openapi-alps repo.

  It will trigger on:

  - label addition / removal to a PR
  - when one of a set of required workflows configured in .github/workflows/summarize-checks.yaml completes

  While handling the incoming trigger, it will:

  - Sync monitored bypassable check commit statuses
  - Apply or remove labels from the PR based on the status of the checks and other labels
  - Create or update a comment that summarizes the user's "next steps to merge" on the PR.

  This script is a replacement for the old pipelinebot infrastructure from open-api-alps repository.
*/

// #region imports/constants
import { execFile } from "../../../shared/src/exec.ts";
import { isFullGitSha } from "../../../shared/src/git.ts";
import { CheckConclusion, CheckStatus, PER_PAGE_MAX } from "../../../shared/src/github.ts";
import {
  details,
  escapeMarkdown,
  inlineCode,
  link,
  paragraph,
  renderMarkdownDoc,
  section,
  table,
  type MarkdownDoc,
} from "../../../shared/src/markdown.ts";
import { intersect } from "../../../shared/src/set.ts";
import { byDate, invert } from "../../../shared/src/sort.ts";
import { parseSignoffDispatchInputs } from "../arm-auto-signoff/arm-signoff-dispatch.ts";
import { parseResolvedTargetFromEnv } from "./resolve-target.ts";
import {
  commentOrUpdate,
  createIssueCommentsCache,
  type IssueCommentsCache,
} from "@azure-tools/github-core/comment";
import {
  CONTRIBUTOR_ONBOARDING_URL,
  CONTRIBUTOR_READINESS_CHECK_NAME,
  CONTRIBUTOR_READINESS_COMMAND,
} from "../contributor-readiness.ts";
import { statusBadge, type CommentStatus } from "./comment-status.ts";
import { buildSdkBreakingChangesSummary, hasSdkBreakingChanges } from "./sdk-breaking-changes.ts";
import { extractInputs } from "@azure-tools/github-core/context";
import { removeLabelIfPresent } from "@azure-tools/github-core/label";
import { TYPESPEC_SUPPRESSIONS_APPROVED_LABEL } from "../label.ts";
import {
  findLatestWorkflowRun,
  MONITORED_STATUS_CHECKS,
  selectChecksForEvent,
  shouldSyncStatusesForEvent,
  syncMonitoredStatusesImpl,
} from "../set-status.ts";
import {
  downloadArtifactText,
  shouldInvalidateSuppressionApproval,
  TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME,
  TYPESPEC_SUPPRESSIONS_WORKFLOW_NAME,
  type TypeSpecSuppressionsReport,
} from "../typespec-suppressions/suppressions-comment.ts";
import {
  ImpactAssessmentSchema,
  brChRevApproval,
  getViolatedRequiredLabelsRules,
  processImpactAssessment,
  verRevApproval,
} from "./labelling.ts";
import type { ReviewContext } from "./review-requirements.ts";

import {
  brchTsg,
  checkAndDiagramTsg,
  defaultTsg,
  reqMetCheckTsg,
  typeSpecRequirementArmTsg,
  typeSpecRequirementDataPlaneTsg,
  typeSpecSuppressionsTsg,
  specChangePoliciesTsg,
} from "./tsgs.ts";

import fs from "node:fs/promises";
import os from "node:os";
import path from "node:path";

export type CheckMetadata = {
  precedence: number;
  name: string;
  suppressionLabels: string[];
  troubleshootingGuide: string;
};

export type CheckRunData = {
  name: string;
  status: string;
  conclusion: string | null;
  checkInfo: CheckMetadata;
  url?: string;
};

export type WorkflowRunArtifact = {
  name: string;
  id: number;
  url: string;
  archive_download_url: string;
};

export type WorkflowRunInfo = {
  name: string;
  id: number;
  databaseId: number;
  url: string;
  workflowId: number;
  status: string;
  conclusion: string;
  createdAt: string;
  updatedAt: string;
};

export type RequiredLabelRule = import("./labelling.ts").RequiredLabelRule;

export type CheckRunResult = {
  name: string;
  summary: string;
  result: "pending" | keyof typeof CheckConclusion;
  target_url?: string;
};

export type CommitStatus = CommitStatuses[0];

export type CheckRun = CheckRuns[0];

// Placing these configuration items here until we decide another way to pull them in.
const FYI_CHECK_NAMES = [
  CONTRIBUTOR_READINESS_CHECK_NAME,
  "Swagger LintDiff",
  "SDK Validation Status",
  "Swagger BreakingChange",
  "Swagger PrettierCheck",
];
const AUTOMATED_CHECK_NAME = "Automated merging requirements met";
const IMPACT_CHECK_NAME = "Summarize PR Impact";
const NEXT_STEPS_COMMENT_ID = "NextStepsToMerge";
const MAX_IMPACT_ASSESSMENT_BYTES = 16 * 1024 * 1024;

const CHECK_METADATA: CheckMetadata[] = [
  {
    precedence: 0,
    name: "Spec Change Policies",
    suppressionLabels: [],
    troubleshootingGuide: specChangePoliciesTsg,
  },
  {
    precedence: 0,
    name: "TypeSpec Requirement (resource-manager)",
    suppressionLabels: [],
    troubleshootingGuide: typeSpecRequirementArmTsg,
  },
  {
    precedence: 0,
    name: "TypeSpec Requirement (data-plane)",
    suppressionLabels: [],
    troubleshootingGuide: typeSpecRequirementDataPlaneTsg,
  },
  {
    precedence: 0,
    name: "TypeSpec Validation",
    suppressionLabels: [],
    troubleshootingGuide: defaultTsg,
  },
  {
    precedence: 0,
    name: "TypeSpec Suppressions",
    suppressionLabels: [TYPESPEC_SUPPRESSIONS_APPROVED_LABEL],
    troubleshootingGuide: typeSpecSuppressionsTsg,
  },
  {
    precedence: 0,
    name: "license/cla",
    suppressionLabels: [],
    troubleshootingGuide: defaultTsg,
  },
  {
    precedence: 1,
    name: "Swagger Avocado",
    suppressionLabels: [],
    troubleshootingGuide: defaultTsg,
  },
  {
    precedence: 1,
    name: "Swagger SpellCheck",
    suppressionLabels: [],
    troubleshootingGuide: defaultTsg,
  },
  {
    precedence: 1,
    name: "Swagger PrettierCheck",
    suppressionLabels: [],
    troubleshootingGuide: defaultTsg,
  },
  {
    precedence: 2,
    name: "Swagger SemanticValidation",
    suppressionLabels: [],
    troubleshootingGuide: defaultTsg,
  },
  {
    precedence: 3,
    name: "Swagger ModelValidation",
    suppressionLabels: [],
    troubleshootingGuide: defaultTsg,
  },
  {
    precedence: 4,
    name: "Swagger BreakingChange",
    suppressionLabels: [verRevApproval, brChRevApproval],
    troubleshootingGuide: brchTsg,
  },
  {
    precedence: 4,
    name: "Breaking Change(Cross-Version)",
    suppressionLabels: [verRevApproval, brChRevApproval],
    troubleshootingGuide: brchTsg,
  },
  {
    precedence: 5,
    name: "Swagger LintDiff",
    suppressionLabels: [],
    troubleshootingGuide: defaultTsg,
  },
  {
    precedence: 5,
    name: "Swagger Lint(RPaaS)",
    suppressionLabels: [],
    troubleshootingGuide: defaultTsg,
  },
  {
    precedence: 6,
    name: "SDK azure-sdk-for-net",
    suppressionLabels: [],
    troubleshootingGuide: checkAndDiagramTsg(3),
  },
  {
    precedence: 6,
    name: "SDK azure-sdk-for-net-track2",
    suppressionLabels: [],
    troubleshootingGuide: checkAndDiagramTsg(3),
  },
  {
    precedence: 6,
    name: "SDK azure-sdk-for-go",
    suppressionLabels: [],
    troubleshootingGuide: checkAndDiagramTsg(3),
  },
  {
    precedence: 6,
    name: "SDK azure-sdk-for-java",
    suppressionLabels: [],
    troubleshootingGuide: checkAndDiagramTsg(3),
  },
  {
    precedence: 6,
    name: "SDK azure-sdk-for-js",
    suppressionLabels: [],
    troubleshootingGuide: checkAndDiagramTsg(3),
  },
  {
    precedence: 6,
    name: "SDK azure-sdk-for-python",
    suppressionLabels: [],
    troubleshootingGuide: checkAndDiagramTsg(3),
  },
  {
    precedence: 6,
    name: "SDK azure-sdk-for-python-track2",
    suppressionLabels: [],
    troubleshootingGuide: checkAndDiagramTsg(3),
  },
  {
    precedence: 1,
    name: "Package Name Approval",
    suppressionLabels: [],
    troubleshootingGuide: defaultTsg,
  },
  {
    precedence: 10,
    name: AUTOMATED_CHECK_NAME,
    suppressionLabels: [],
    troubleshootingGuide: reqMetCheckTsg,
  },
];

// during renderAutomatedMergingRequirementsMetCheck we resolve the result of
// automated merge requirements met by from the result of and(requiredChecks).
// if any are pending, automated merging requirements is pending. This is ripe for complete removal
// in favor of just honoring the `required` checks results directly.

const EXCLUDED_CHECK_NAMES: string[] = [];

// #endregion
// #region core

type PullRequestSnapshot = RestEndpointMethodTypes["pulls"]["get"]["response"]["data"];
type RunArtifact =
  RestEndpointMethodTypes["actions"]["listWorkflowRunArtifacts"]["response"]["data"]["artifacts"][number];

export type SummarizeChecksSharedState = {
  pr?: PullRequestSnapshot;
  labelNames?: string[];
  commentsCache?: IssueCommentsCache;
  workflowRuns?: WorkflowRuns;
};

function setOutputs(
  core: Core,
  outputs: Record<string, string | number | boolean | undefined>,
): void {
  for (const [key, value] of Object.entries(outputs)) {
    if (value !== undefined) {
      core.setOutput(key, value);
    }
  }
}

const TYPESPEC_SUPPRESSIONS_STATUS_CONTEXT = "TypeSpec Suppressions";

/**
 * Verifies that `typespec-suppressions-approved` is still valid for the current head SHA under
 * the PR concurrency lock before `syncMonitoredStatusesImpl` can honor it as an override.
 *
 * Prevents a race where another workflow's unlocked `post-typespec-suppressions-comment` job
 * has not yet removed (or just removed) a stale approval label after this run snapshotted the PR.
 * Fails closed (`unverifiedOverride: true`) whenever analysis is incomplete or verification fails.
 */
async function verifyTypeSpecSuppressionApproval({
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
  listRunArtifacts: (runId: number) => Promise<ReadonlyArray<RunArtifact>>;
}): Promise<{ labels: string[]; unverifiedOverride: boolean; errors: Error[] }> {
  const labels = [...currentLabels];
  const latestRun = findLatestWorkflowRun(workflowRuns, TYPESPEC_SUPPRESSIONS_WORKFLOW_NAME);

  if (
    !latestRun ||
    latestRun.status !== CheckStatus.COMPLETED ||
    latestRun.conclusion === CheckConclusion.CANCELLED
  ) {
    core.info(
      `No completed non-cancelled TypeSpec Suppressions run is available for ${owner}/${repo}#${issueNumber}; deferring override approval.`,
    );
    return { labels, unverifiedOverride: true, errors: [] };
  }

  if (latestRun.conclusion === CheckConclusion.SUCCESS) {
    return { labels, unverifiedOverride: false, errors: [] };
  }

  try {
    const events = await github.paginate(github.rest.issues.listEvents, {
      owner,
      repo,
      issue_number: issueNumber,
      per_page: PER_PAGE_MAX,
    });

    let lastLabelEvent: "labeled" | "unlabeled" | undefined;
    let latestApprovedAt: number | undefined;
    for (const event of events) {
      if (!("label" in event) || event.label?.name !== TYPESPEC_SUPPRESSIONS_APPROVED_LABEL) {
        continue;
      }
      if (event.event === "labeled") {
        lastLabelEvent = "labeled";
        const timestamp = Date.parse(event.created_at);
        latestApprovedAt = Number.isNaN(timestamp) ? undefined : timestamp;
      } else if (event.event === "unlabeled") {
        lastLabelEvent = "unlabeled";
        latestApprovedAt = undefined;
      }
    }

    if (lastLabelEvent === "unlabeled") {
      core.info(
        `${TYPESPEC_SUPPRESSIONS_APPROVED_LABEL} was removed after the initial PR snapshot on ${owner}/${repo}#${issueNumber}; skipping stale override.`,
      );
      return {
        labels: labels.filter((label) => label !== TYPESPEC_SUPPRESSIONS_APPROVED_LABEL),
        unverifiedOverride: false,
        errors: [],
      };
    }

    const latestRunTimestamp = Date.parse(latestRun.updated_at);
    if (
      lastLabelEvent === "labeled" &&
      latestApprovedAt !== undefined &&
      !Number.isNaN(latestRunTimestamp) &&
      latestApprovedAt > latestRunTimestamp
    ) {
      return { labels, unverifiedOverride: false, errors: [] };
    }

    const artifacts = await listRunArtifacts(latestRun.id);
    if (
      !artifacts.some((artifact) => artifact.name === TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME)
    ) {
      core.warning(
        `TypeSpec suppressions report artifact unavailable for run ${latestRun.id}; failing closed on override approval.`,
      );
      return { labels, unverifiedOverride: true, errors: [] };
    }

    const reportContent = await downloadArtifactText(
      github,
      core,
      owner,
      repo,
      latestRun.id,
      TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME,
    );
    const report = JSON.parse(reportContent) as TypeSpecSuppressionsReport;
    const invalidateApproval = await shouldInvalidateSuppressionApproval(
      github,
      core,
      owner,
      repo,
      issueNumber,
      latestRun,
      report,
    );

    if (invalidateApproval) {
      core.info(
        `Removing stale ${TYPESPEC_SUPPRESSIONS_APPROVED_LABEL} label under the PR lock on ${owner}/${repo}#${issueNumber}.`,
      );
      await removeLabelIfPresent(
        github,
        owner,
        repo,
        issueNumber,
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
      );
      return {
        labels: labels.filter((label) => label !== TYPESPEC_SUPPRESSIONS_APPROVED_LABEL),
        unverifiedOverride: false,
        errors: [],
      };
    }

    core.info(
      `Preserving ${TYPESPEC_SUPPRESSIONS_APPROVED_LABEL} because approval-relevant suppressions did not change on ${owner}/${repo}#${issueNumber}.`,
    );
    return { labels, unverifiedOverride: false, errors: [] };
  } catch (error) {
    const err = error instanceof Error ? error : new Error(String(error));
    core.error(
      `Failed to verify ${TYPESPEC_SUPPRESSIONS_APPROVED_LABEL} on ${owner}/${repo}#${issueNumber}: ${err.message}`,
    );
    return { labels, unverifiedOverride: true, errors: [err] };
  }
}

export default async function summarizeChecks({
  github,
  context,
  core,
}: GitHubScriptArgs): Promise<void> {
  const outputs: {
    issue_number?: number;
    head_sha?: string;
    arm_signoff_recheck_needed: boolean;
    arm_review_ready?: boolean;
  } = {
    arm_signoff_recheck_needed: false,
  };

  try {
    const preResolved = parseResolvedTargetFromEnv(process.env, context.repo);
    let owner: string;
    let repo: string;
    let issue_number: number;
    let head_sha: string;

    if (preResolved) {
      ({ owner, repo, issue_number, head_sha } = preResolved);
    } else {
      const extracted = await extractInputs(github, context, core);
      ({ owner, repo, issue_number, head_sha } = extracted);

      // Dispatched by Update Labels, which has no PR payload.
      if (context.eventName === "workflow_dispatch") {
        ({ issue_number, head_sha } = parseSignoffDispatchInputs(
          (context.payload as WebhookEvent<"workflow-dispatch">).inputs,
        ));
      }
    }

    if (!issue_number) {
      core.warning(`No issue number found for this event. Exiting summarize-checks.js early.`);
      return;
    }

    // Fetch the live PR snapshot after acquiring the concurrency lock and gate closed PRs.
    // If an open PR advanced to a newer head SHA (e.g. a delayed older-SHA event replaced a
    // current-head pending job under `cancel-in-progress: false`), reconcile the live head SHA
    // from fresh authoritative data instead of exiting early, while clearing event-specific
    // retry targeting so stale events do not trigger spurious ARM signoff rechecks.
    const { data: pr } = await github.rest.pulls.get({ owner, repo, pull_number: issue_number });
    if (pr.state !== undefined && pr.state !== "open") {
      core.info(`Skipping Summarize Checks for closed PR #${issue_number} (${pr.state}).`);
      outputs.arm_review_ready = false;
      return;
    }

    const isStaleEventSha = !isFullGitSha(head_sha) || pr.head.sha !== head_sha;
    const effectiveHeadSha = isStaleEventSha ? pr.head.sha : head_sha;
    if (!isFullGitSha(effectiveHeadSha)) {
      core.warning(
        `Skipping Summarize Checks for PR #${issue_number}: invalid live head SHA '${effectiveHeadSha}'.`,
      );
      outputs.arm_review_ready = false;
      return;
    }
    if (isStaleEventSha) {
      core.info(
        `Event targeted commit ${head_sha}, but PR #${issue_number} head is now ${effectiveHeadSha}; reconciling live head instead.`,
      );
    }

    // Publish PR identity as step outputs so the workflow can upload issue-number / head-sha
    // handoff artifacts. Downstream workflow_run consumers (e.g. data-plane review assignment)
    // resolve the PR from these via extractInputs, since labels applied below use the default
    // token and are invisible to `labeled` triggers.
    outputs.issue_number = issue_number;
    outputs.head_sha = effectiveHeadSha;

    // Default target is this run itself
    const target_url = `https://github.com/${context.repo.owner}/${context.repo.repo}/actions/runs/${context.runId}`;

    const commentsCache = createIssueCommentsCache(github, owner, repo, issue_number);
    const artifactsByRunId = new Map<number, Promise<ReadonlyArray<RunArtifact>>>();
    const listRunArtifacts = (runId: number): Promise<ReadonlyArray<RunArtifact>> => {
      let pending = artifactsByRunId.get(runId);
      if (!pending) {
        pending = github.paginate(github.rest.actions.listWorkflowRunArtifacts, {
          owner,
          repo,
          run_id: runId,
          per_page: PER_PAGE_MAX,
        });
        artifactsByRunId.set(runId, pending);
      }
      return pending;
    };

    const shouldReconcile = shouldSyncStatusesForEvent(context);
    let workflowRuns: WorkflowRuns | undefined;
    const deferredErrors: Error[] = [];

    if (shouldReconcile) {
      try {
        workflowRuns = await github.paginate(github.rest.actions.listWorkflowRunsForRepo, {
          owner,
          repo,
          event: "pull_request",
          head_sha: effectiveHeadSha,
          per_page: PER_PAGE_MAX,
        });
      } catch (error) {
        const listError = error instanceof Error ? error : new Error(String(error));
        core.error(
          `Failed to list workflow runs for monitored check status sync: ${listError.message}`,
        );
        deferredErrors.push(listError);
      }
    }

    let currentLabels = pr.labels.map((label) => (typeof label === "string" ? label : label.name));
    const unverifiedOverrideContexts = new Set<string>();

    if (shouldReconcile && workflowRuns) {
      if (currentLabels.includes(TYPESPEC_SUPPRESSIONS_APPROVED_LABEL)) {
        const verification = await verifyTypeSpecSuppressionApproval({
          github,
          core,
          owner,
          repo,
          issueNumber: issue_number,
          workflowRuns,
          currentLabels,
          listRunArtifacts,
        });
        currentLabels = verification.labels;
        deferredErrors.push(...verification.errors);
        if (verification.unverifiedOverride) {
          unverifiedOverrideContexts.add(TYPESPEC_SUPPRESSIONS_STATUS_CONTEXT);
        }
      }

      const eventTargetedContexts = isStaleEventSha
        ? new Set<string>()
        : new Set(selectChecksForEvent(context).map((check) => check.requiredStatusName));
      try {
        const statusResult = await syncMonitoredStatusesImpl({
          owner,
          repo,
          head_sha: effectiveHeadSha,
          issue_number,
          target_url,
          github,
          core,
          checks: MONITORED_STATUS_CHECKS,
          eventTargetedContexts,
          armSignoffEligible: true,
          unverifiedOverrideContexts,
          prLabels: currentLabels,
          workflowRuns,
          listRunArtifacts,
        });
        outputs.arm_signoff_recheck_needed = statusResult.armSignoffRecheckNeeded;
        deferredErrors.push(...statusResult.errors);
      } catch (error) {
        const statusSyncError = error instanceof Error ? error : new Error(String(error));
        core.error(`Monitored check status sync reported failures: ${statusSyncError.message}`);
        deferredErrors.push(statusSyncError);
      }
    }

    // Refresh the live PR after status sync so summary mutations never act on a PR that closed,
    // advanced to a newer head SHA, or received external label updates while statuses were syncing.
    const summaryPr = shouldReconcile
      ? (await github.rest.pulls.get({ owner, repo, pull_number: issue_number })).data
      : pr;
    if (summaryPr.state !== undefined && summaryPr.state !== "open") {
      core.info(
        `Skipping summary mutations for closed PR #${issue_number} (${summaryPr.state}) after status sync.`,
      );
      outputs.arm_review_ready = false;
    } else if (summaryPr.head.sha !== effectiveHeadSha) {
      core.info(
        `Skipping summary mutations for ${effectiveHeadSha}; PR head advanced to ${summaryPr.head.sha} during status sync.`,
      );
      outputs.arm_review_ready = false;
    } else {
      const summaryLabels = summaryPr.labels.map((label) =>
        typeof label === "string" ? label : label.name,
      );
      await summarizeChecksImpl(
        github,
        core,
        owner,
        repo,
        issue_number,
        effectiveHeadSha,
        context.eventName,
        target_url,
        {
          pr: summaryPr,
          labelNames: summaryLabels,
          commentsCache,
          workflowRuns,
        },
      );
    }

    if (deferredErrors.length === 1) {
      throw deferredErrors[0];
    }
    if (deferredErrors.length > 1) {
      throw new Error(
        `Summarize Checks encountered ${deferredErrors.length} errors: ${deferredErrors.map((e) => e.message).join("; ")}`,
      );
    }
  } finally {
    setOutputs(core, outputs);
  }
}

export function outputRunDetails(
  core: Core,
  requiredCheckRuns: CheckRunData[],
  fyiCheckRuns: CheckRunData[],
) {
  core.info(
    `Observed ${requiredCheckRuns.length} required check runs ${requiredCheckRuns.length > 0 ? ":" : "."}`,
  );
  requiredCheckRuns.forEach((x) => {
    core.info(
      `Required check "${x.name}" with status "${x.status}" and conclusion "${x.conclusion}"`,
    );
  });
  core.info(
    `Observed ${fyiCheckRuns.length} FYI check runs ${fyiCheckRuns.length > 0 ? ":" : "."}`,
  );
  fyiCheckRuns.forEach((x) => {
    core.info(`FYI check "${x.name}" with status "${x.status}" and conclusion "${x.conclusion}"`);
  });
}

export async function summarizeChecksImpl(
  github: GitHub,
  core: Core,
  owner: string,
  repo: string,
  issue_number: number,
  head_sha: string,
  event_name: string,
  target_url: string,
  shared?: SummarizeChecksSharedState,
): Promise<void> {
  core.info(`Handling ${event_name} event for PR #${issue_number} in ${owner}/${repo}.`);

  const prUrl = `https://github.com/${owner}/${repo}/pull/${issue_number}`;
  core.summary.addRaw(`PR: ${link(prUrl, prUrl)}\n\n`);
  await core.summary.write();
  core.setOutput("summary", process.env.GITHUB_STEP_SUMMARY);

  const pr =
    shared?.pr ?? (await github.rest.pulls.get({ owner, repo, pull_number: issue_number })).data;
  if (pr.state !== undefined && pr.state !== "open") {
    core.info(`Skipping summary for closed PR #${issue_number} (${pr.state}).`);
    return;
  }
  if (pr.head.sha !== head_sha) {
    core.info(`Skipping summary for ${head_sha}; PR head is now ${pr.head.sha}.`);
    return;
  }
  const commentsCache =
    shared?.commentsCache ?? createIssueCommentsCache(github, owner, repo, issue_number);
  const privateFork = Boolean(
    pr.base.repo.private && pr.head.repo && pr.head.repo.id !== pr.base.repo.id,
  );
  const reviewContext: ReviewContext = {
    isDraft: pr.draft ?? false,
    targetBranch: pr.base.ref,
  };
  const targetBranch = reviewContext.targetBranch;
  let labelNames =
    shared?.labelNames !== undefined
      ? [...shared.labelNames]
      : pr.labels.map((label) => (typeof label === "string" ? label : label.name));

  const [requiredCheckRuns, fyiCheckRuns, impactAssessment] = await getCheckRunTuple(
    github,
    core,
    owner,
    repo,
    head_sha,
    targetBranch,
    EXCLUDED_CHECK_NAMES,
    issue_number,
    shared?.workflowRuns,
  );

  outputRunDetails(core, requiredCheckRuns, fyiCheckRuns);

  if (impactAssessment) {
    core.info(`ImpactAssessment: ${JSON.stringify(impactAssessment)}`);
  } else {
    core.info(
      `No impact assessment found for ${owner}/${repo}#${issue_number}. ` +
        `No labels will be added or removed in this run.`,
    );
  }

  const labelContext = updateLabels(labelNames, impactAssessment, reviewContext);

  core.info(
    `Summarize checks label actions against ${owner}/${repo}#${issue_number}: \n` +
      `The following labels were present: [${Array.from(labelContext.present).join(", ")}]` +
      `Removing labels [${Array.from(labelContext.toRemove).join(", ")}] then \n` +
      `Adding labels [${Array.from(labelContext.toAdd).join(", ")}]`,
  );

  for (const label of labelContext.toRemove) {
    core.info(`Removing label: ${label} from ${owner}/${repo}#${issue_number}.`);
    await github.rest.issues.removeLabel({
      owner: owner,
      repo: repo,
      issue_number: issue_number,
      name: label,
    });
  }

  if (labelContext.toAdd.size > 0) {
    core.info(
      `Adding labels: ${Array.from(labelContext.toAdd).join(", ")} to ${owner}/${repo}#${issue_number}.`,
    );
    await github.rest.issues.addLabels({
      owner: owner,
      repo: repo,
      issue_number: issue_number,
      labels: Array.from(labelContext.toAdd),
    });
  }

  // adjust labelNames based on labelsToAdd/labelsToRemove
  labelNames = labelNames.filter((name) => !labelContext.toRemove.has(name));
  for (const label of labelContext.toAdd) {
    if (!labelNames.includes(label)) {
      labelNames.push(label);
    }
  }

  let sdkBreakingChangesSummary: string | undefined = undefined;
  const hasSdkBreakingChange = hasSdkBreakingChanges(labelNames);
  if (hasSdkBreakingChange) {
    /* check for stale workflow-run handoff SHA */
    const { data: pull } = await github.rest.pulls.get({
      owner,
      repo,
      pull_number: issue_number,
    });
    if (pull.head.sha !== head_sha) {
      core.warning(
        `Skipping SDK breaking-change summary for stale commit ${head_sha}; current PR head is ${pull.head.sha}.`,
      );
    } else {
      const comments = await commentsCache.get();
      sdkBreakingChangesSummary = buildSdkBreakingChangesSummary(
        labelNames,
        comments ?? [],
        head_sha,
        prUrl,
      );
    }
  }

  const [commentBody, automatedChecksMet] = createNextStepsComment(
    core,
    repo,
    labelNames,
    targetBranch,
    requiredCheckRuns,
    fyiCheckRuns,
    impactAssessment !== undefined,
    target_url,
    sdkBreakingChangesSummary,
    privateFork,
  );

  automatedChecksMet.target_url = target_url;

  core.info(
    `Updating comment '${NEXT_STEPS_COMMENT_ID}' on ${owner}/${repo}#${issue_number} with body: ${commentBody}`,
  );
  core.summary.addRaw(`\n${commentBody}\n\n`);
  await core.summary.write();

  // this will remain commented until we're comfortable with the change.
  await commentOrUpdate(
    github,
    core,
    owner,
    repo,
    issue_number,
    commentBody,
    NEXT_STEPS_COMMENT_ID,
    undefined,
    { commentsCache },
  );

  // finally, update the "Automated merging requirements met" commit status
  await updateCommitStatus(github, core, owner, repo, head_sha, automatedChecksMet);

  core.info(
    `Summarize checks has identified that status of "${AUTOMATED_CHECK_NAME}" commit status should be updated to: ${JSON.stringify(automatedChecksMet)}.`,
  );
  const statusSummary = section(
    "Automated Checks Met",
    `\`\`\`json\n${JSON.stringify(automatedChecksMet, null, 2)}\n\`\`\``,
  );
  core.summary.addRaw(`${renderMarkdownDoc(statusSummary, 2)}\n\n`);
  await core.summary.write();

  core.setOutput(
    "arm_review_ready",
    !privateFork &&
      impactAssessment !== undefined &&
      !reviewContext.isDraft &&
      labelNames.includes("ARMReview") &&
      labelNames.includes("WaitForARMFeedback"),
  );
}

/**
 * Updates or creates a commit status with the given status
 */
export async function updateCommitStatus(
  github: GitHub,
  core: Core,
  owner: string,
  repo: string,
  head_sha: string,
  checkResult: CheckRunResult,
): Promise<void> {
  // Map CheckRunResult status to commit status state

  let state: "pending" | "success" | "failure" | "error";

  const validStates = [CheckConclusion.SUCCESS, CheckConclusion.FAILURE, "pending"];
  if (validStates.includes(checkResult.result.toLowerCase())) {
    state = checkResult.result.toLowerCase() as "pending" | "success" | "failure";
  } else {
    state = "error"; // fallback for unexpected values
  }

  // Create commit status instead of check run
  await github.rest.repos.createCommitStatus({
    owner,
    repo,
    sha: head_sha,
    state: state,
    description:
      checkResult.summary.length > 140
        ? checkResult.summary.substring(0, 137) + "..."
        : checkResult.summary,
    context: checkResult.name,
    target_url: checkResult.target_url,
  });

  core.info(
    `Created commit status for ${checkResult.name} with state: ${state} and description: ${checkResult.summary}`,
  );
}

export async function getExistingLabels(
  github: GitHub,
  owner: string,
  repo: string,
  issue_number: number,
): Promise<string[]> {
  const labels = await github.paginate(github.rest.issues.listLabelsOnIssue, {
    owner,
    repo,
    issue_number: issue_number,
    per_page: PER_PAGE_MAX,
  });
  return labels.map((label) => label.name);
}

// #endregion
// #region label update

function warnIfLabelSetsIntersect(labelsToAdd: Set<string>, labelsToRemove: Set<string>) {
  const intersection = [...intersect(labelsToAdd, labelsToRemove)];
  if (intersection.length > 0) {
    console.warn(
      "ASSERTION VIOLATION! The intersection of labelsToRemove and labelsToAdd is non-empty! " +
        `labelsToAdd: [${[...labelsToAdd].join(", ")}]. ` +
        `labelsToRemove: [${[...labelsToRemove].join(", ")}]. ` +
        `intersection: [${intersection.join(", ")}].`,
    );
  }
}

export function updateLabels(
  existingLabels: string[],
  impactAssessment: import("./labelling.ts").ImpactAssessment | undefined,
  context: ReviewContext,
): import("./labelling.ts").LabelContext {
  // logic for this function originally present in:
  //  - private/openapi-kebab/src/bots/pipeline/pipelineBotOnPRLabelEvent.ts
  //  - public/rest-api-specs-scripts/src/prSummary.ts
  // it has since been simplified and moved here to handle all label addition and subtraction given a PR context

  const labelContext: import("./labelling.ts").LabelContext = {
    present: new Set(existingLabels),
    toAdd: new Set(),
    toRemove: new Set(),
  };

  if (impactAssessment) {
    // will further update the label context if necessary
    processImpactAssessment(labelContext, impactAssessment, context);
  }

  warnIfLabelSetsIntersect(labelContext.toAdd, labelContext.toRemove);
  return labelContext;
}

// #endregion
// #region checks
/**
 * Extracts required status check context names from GitHub branch rules response.
 * @param checkResponseObj - The GitHub branch rules API response object
 * @returns Array of required status check context names (e.g., ["license/cla", "Swagger LintDiff"])
 */
export function getRequiredChecksFromBranchRuleOutput(
  checkResponseObj: import("@octokit/rest").RestEndpointMethodTypes["repos"]["getBranchRules"]["response"],
): string[] {
  const requiredChecks = [];

  // Look through all rules for required_status_checks type
  for (const rule of checkResponseObj.data) {
    if (rule.type === "required_status_checks" && rule.parameters?.required_status_checks) {
      for (const statusCheck of rule.parameters.required_status_checks) {
        requiredChecks.push(statusCheck.context);
      }
    }
  }

  return requiredChecks;
}

/**
 * @param owner - The repository owner.
 * @param repo - The repository name.
 * @param head_sha - The commit SHA to check.
 * @param targetBranch - The current target branch of the pull request.
 * @param issue_number - The PR whose contributor-readiness result should be summarized.
 */
export async function getCheckRunTuple(
  github: GitHub,
  core: Core,
  owner: string,
  repo: string,
  head_sha: string,
  targetBranch: string,
  excludedCheckNames: string[],
  issue_number: number,
  prefetchedWorkflowRuns?: WorkflowRuns,
): Promise<
  [CheckRunData[], CheckRunData[], import("./labelling.ts").ImpactAssessment | undefined]
> {
  // This function was originally a version of getRequiredAndFyiAndAutomatedMergingRequirementsMetCheckRuns
  // but has been simplified for clarity and purpose.

  let requiredCheckNames: string[] = [];

  let impactAssessmentWorkflowRun: number | undefined = undefined;

  let impactAssessment: import("./labelling.ts").ImpactAssessment | undefined = undefined;

  let allCheckRuns: CheckRun[] = await github.paginate(github.rest.checks.listForRef, {
    owner: owner,
    repo: repo,
    ref: head_sha,
    per_page: PER_PAGE_MAX,
  });
  const readinessExternalId = `contributor-readiness:${issue_number}`;
  if (
    allCheckRuns.some(
      (check) =>
        check.name === CONTRIBUTOR_READINESS_CHECK_NAME &&
        check.external_id !== readinessExternalId,
    )
  ) {
    const readinessHistory = await github.paginate(github.rest.checks.listForRef, {
      owner,
      repo,
      ref: head_sha,
      check_name: CONTRIBUTOR_READINESS_CHECK_NAME,
      filter: "all",
      per_page: PER_PAGE_MAX,
    });
    allCheckRuns = [
      ...allCheckRuns.filter((check) => check.name !== CONTRIBUTOR_READINESS_CHECK_NAME),
      ...readinessHistory,
    ];
  }

  const allCommitStatuses = await github.paginate(github.rest.repos.listCommitStatusesForRef, {
    owner: owner,
    repo: repo,
    ref: head_sha,
    per_page: PER_PAGE_MAX,
  });

  // Process allCheckRuns and allCommitStatuses into unified CheckRunData array
  // all checks will be considered as "FYI" until we have an impact assessment, so we can
  // determine the target branch, and from there pull branch protect rulesets to ensure we
  // are marking the required checks correctly.

  const allChecks: Array<
    CheckRunData & { _originalData: CheckRun | CommitStatus; _source: string }
  > = [];

  allCheckRuns.forEach((checkRun) => {
    if (
      checkRun.name === CONTRIBUTOR_READINESS_CHECK_NAME &&
      checkRun.external_id !== readinessExternalId
    )
      return;
    const url = checkRun.details_url || checkRun.html_url;
    allChecks.push({
      name: checkRun.name,
      status: checkRun.status,
      conclusion: checkRun.conclusion || null,
      checkInfo: getCheckInfo(checkRun.name),
      ...(url ? { url } : {}),
      // Store original object for date sorting
      _originalData: checkRun,
      _source: "checkRun",
    });
  });

  allCommitStatuses.forEach((status) => {
    if (status.context === CONTRIBUTOR_READINESS_CHECK_NAME) return;
    // Map commit status state to check run conclusion
    let conclusion = null;
    let checkStatus = "completed";

    switch (status.state) {
      case "success":
        conclusion = "success";
        break;
      case "failure":
        conclusion = "failure";
        break;
      case "error":
        conclusion = "failure";
        break;
      case "pending":
        checkStatus = "pending";
        conclusion = null;
        break;
    }

    allChecks.push({
      name: status.context,
      status: checkStatus,
      conclusion: conclusion,
      checkInfo: getCheckInfo(status.context),
      ...(status.target_url ? { url: status.target_url } : {}),
      // Store original object for date sorting and data access
      _originalData: status,
      _source: "commitStatus",
    });
  });

  // Group by name and take the latest for each

  const checksByName: Map<
    string,
    Array<CheckRunData & { _originalData: CheckRun | CommitStatus; _source: string }>
  > = new Map();

  allChecks.forEach((check) => {
    const name = check.name;
    const checks = checksByName.get(name);
    if (checks) {
      checks.push(check);
    } else {
      checksByName.set(name, [check]);
    }
  });

  // For each group, sort by date (newest first) and take the first one
  const unifiedCheckRuns = [];
  for (const [, checks] of checksByName) {
    // Sort by date - newest first using invert(byDate(...))
    const sortedChecks = checks.sort(
      invert(
        byDate((check) => {
          if (check._source === "checkRun") {
            const originalData = check._originalData as CheckRun;
            // Use the most recent available date, or "1970" (oldest possible) if the data contains no dates
            return originalData.completed_at || originalData.started_at || "1970";
          } else {
            const originalData = check._originalData as CommitStatus;
            return originalData.updated_at;
          }
        }),
      ),
    );

    const latestCheck = sortedChecks[0];

    if (
      latestCheck.name === IMPACT_CHECK_NAME &&
      latestCheck.status === "completed" &&
      latestCheck.conclusion === "success"
    ) {
      const originalData = latestCheck._originalData as CheckRun;
      const checkSuiteId = originalData.check_suite?.id;
      const matchedPrefetchedRuns =
        checkSuiteId !== undefined && prefetchedWorkflowRuns
          ? prefetchedWorkflowRuns.filter((run) => run.check_suite_id === checkSuiteId)
          : [];
      const workflowRuns =
        matchedPrefetchedRuns.length > 0
          ? matchedPrefetchedRuns
          : await github.paginate(github.rest.actions.listWorkflowRunsForRepo, {
              owner,
              repo,
              head_sha: head_sha,
              check_suite_id: checkSuiteId,
              per_page: PER_PAGE_MAX,
            });

      if (workflowRuns.length === 0) {
        core.warning(`No workflow runs found for check suite ID: ${originalData.check_suite?.id}`);
      } else {
        // Sort by updated_at to get the most recent run
        const sortedRuns = workflowRuns.sort(
          (a, b) => new Date(b.updated_at).getTime() - new Date(a.updated_at).getTime(),
        );
        impactAssessmentWorkflowRun = sortedRuns[0].id;

        if (workflowRuns.length > 1) {
          core.info(
            `Found ${workflowRuns.length} workflow runs for check suite ID: ${originalData.check_suite?.id}, using most recent: ${sortedRuns[0].id}`,
          );
        }
      }
    }

    // Create clean CheckRunData without temporary properties
    unifiedCheckRuns.push({
      name: latestCheck.name,
      status: latestCheck.status,
      conclusion: latestCheck.conclusion,
      checkInfo: latestCheck.checkInfo,
      ...(latestCheck.url ? { url: latestCheck.url } : {}),
    });
  }

  core.info(
    `Processed ${allCheckRuns.length} check runs and ${allCommitStatuses.length} commit statuses into ${unifiedCheckRuns.length} unified checks`,
  );

  if (impactAssessmentWorkflowRun) {
    core.info(
      `Impact Assessment Workflow Run ID is present: ${impactAssessmentWorkflowRun}. Downloading job summary artifact`,
    );
    impactAssessment = await getImpactAssessment(
      github,
      core,
      owner,
      repo,
      impactAssessmentWorkflowRun,
    );

    const branchRules = await github.rest.repos.getBranchRules({
      owner: owner,
      repo: repo,
      branch: targetBranch,
    });

    if (branchRules) {
      requiredCheckNames = getRequiredChecksFromBranchRuleOutput(branchRules).filter(
        // "Automated merging requirements met" may be required in repo settings, to ensure PRs cannot be merged unless
        // it's passing.  However, it must be excluded from our list of requiredCheckNames, since it's status is set
        // by our own workflow.  If this check isn't excluded, it creates a deadlock where it can never be set.
        (checkName) => checkName !== AUTOMATED_CHECK_NAME,
      );
    }
  } else {
    requiredCheckNames = [IMPACT_CHECK_NAME];
  }

  const filteredReqCheckRuns = unifiedCheckRuns.filter(
    (checkRun) =>
      !excludedCheckNames.includes(checkRun.name) && requiredCheckNames.includes(checkRun.name),
  );
  const filteredFyiCheckRuns = unifiedCheckRuns.filter(
    (checkRun) =>
      !excludedCheckNames.includes(checkRun.name) &&
      !requiredCheckNames.includes(checkRun.name) &&
      FYI_CHECK_NAMES.includes(checkRun.name),
  );

  return [filteredReqCheckRuns, filteredFyiCheckRuns, impactAssessment];
}

export function checkRunIsSuccessful(checkRun: CheckRunData): boolean | undefined {
  // If the check is still queued or in progress, return undefined
  const status = checkRun.status.toLowerCase();
  if (status === "queued" || status === "in_progress") {
    return undefined;
  }

  // At this point we expect a completed run, so conclusion should be defined
  const conclusion = checkRun.conclusion?.toLowerCase();
  if (conclusion == null) {
    return undefined;
  }

  // Return true for success or neutral, false for any other conclusion
  return conclusion === "success" || conclusion === "neutral";
}

/**
 * Get metadata for a specific check from our index.
 */
export function getCheckInfo(checkName: string): CheckMetadata {
  return (
    CHECK_METADATA.find((metadata) => metadata.name === checkName) || {
      precedence: 1000,
      name: checkName,
      suppressionLabels: [],
      troubleshootingGuide: defaultTsg,
    }
  );
}

// #endregion
// #region next steps

export function createNextStepsComment(
  core: Core,
  repo: string,
  labels: string[],
  targetBranch: string | undefined,
  requiredRuns: CheckRunData[],
  fyiRuns: CheckRunData[],
  assessmentCompleted: boolean,
  target_url: string,
  sdkBreakingChangesSummary: string = "",
  privateFork: boolean = false,
): [string, CheckRunResult] {
  const failingRequiredChecks = requiredRuns.filter((run) => checkRunIsSuccessful(run) === false);

  const pendingRequiredChecks = requiredRuns.filter(
    (run) => run.status.toLowerCase() !== "completed",
  );

  const failingFyiChecks = fyiRuns.filter(
    (run) =>
      checkRunIsSuccessful(run) === false ||
      (run.name === CONTRIBUTOR_READINESS_CHECK_NAME &&
        run.status.toLowerCase() === "completed" &&
        run.conclusion?.toLowerCase() === "neutral"),
  );
  const completedChecks = [...requiredRuns, ...fyiRuns].filter(
    (run) =>
      run.status.toLowerCase() === "completed" && run.conclusion?.toLowerCase() === "success",
  );

  const [commentBody, automatedChecksMet] = buildNextStepsToMergeCommentBody(
    core,
    labels,
    `${repo}/${targetBranch}`,
    pendingRequiredChecks,
    failingRequiredChecks,
    failingFyiChecks,
    completedChecks,
    assessmentCompleted,
    target_url,
    sdkBreakingChangesSummary,
    privateFork,
  );

  return [commentBody, automatedChecksMet];
}

/**
 * @param targetBranch // this is in the format of "repo/branch"
 */
function buildNextStepsToMergeCommentBody(
  core: Core,
  labels: string[],
  targetBranch: string,
  pendingRequiredChecks: CheckRunData[],
  failingRequiredChecks: CheckRunData[],
  failingFyiChecks: CheckRunData[],
  completedChecks: CheckRunData[],
  assessmentCompleted: boolean,
  target_url: string,
  sdkBreakingChangesSummary: string,
  privateFork: boolean,
): [string, CheckRunResult] {
  const violatedReqLabelsRules = getViolatedRequiredLabelsRules(core, labels, targetBranch);

  const anyBlockerPresent =
    privateFork || failingRequiredChecks.length > 0 || violatedReqLabelsRules.length > 0;
  const anyFyiPresent = failingFyiChecks.length > 0;
  // we consider requirements met if there are:
  // - no blockers (which includes violated labelling rules in its definition) (anyBlockerPresent)
  // - that none of the required checks are in_progress or queued
  // - and that the assessment is completed. If it is not, we assume we are still evaluating the requirements. Not having
  //   the assessment completed is a blocker, as we may end up having violated labelling rules that would be detected only after
  //   it is completed.
  const requirementsMet =
    !anyBlockerPresent && pendingRequiredChecks.length === 0 && assessmentCompleted;

  // Compose the body based on the current state
  const [commentBody, automatedChecksMet] = getCommentBody(
    requirementsMet,
    anyBlockerPresent,
    anyFyiPresent,
    failingRequiredChecks,
    failingFyiChecks,
    violatedReqLabelsRules,
    buildPendingRequirements(assessmentCompleted, pendingRequiredChecks),
    completedChecks,
    target_url,
    sdkBreakingChangesSummary,
    privateFork,
  );

  return [renderMarkdownDoc(section("Next Steps to Merge", commentBody), 2), automatedChecksMet];
}

type RequirementSummary = {
  name: string;
  status: CommentStatus;
  statusLabel?: string;
  nextStep: string;
  guidance?: string;
};

function buildPendingRequirements(
  assessmentCompleted: boolean,
  pendingRequiredChecks: CheckRunData[],
): RequirementSummary[] {
  const pendingItems = pendingRequiredChecks.map((check): RequirementSummary => {
    const state = check.status.toLowerCase();
    return {
      name: formatCheckName(check),
      status: state === "in_progress" ? "running" : "pending",
      nextStep:
        state === "in_progress"
          ? "Wait for this required check to finish."
          : state === "queued"
            ? "Wait for this required check to start."
            : "Wait for this required check's result.",
    };
  });
  if (!assessmentCompleted) {
    pendingItems.unshift({
      name: "PR impact assessment",
      status: "pending",
      nextStep: "Wait; additional requirements may be identified.",
    });
  }
  return pendingItems;
}

/**
 * Gets the proper body content based on requirements status
 * @param requirementsMet - Whether all requirements are met
 * @param anyBlockerPresent - Whether any blockers are present
 * @param anyFyiPresent - Whether any FYI issues are present
 * @param failingRequiredChecks - Failing required checks
 * @param failingFyiChecks - Failing FYI checks
 * @param violatedRequiredLabelsRules - Violated required label rules
 * @param pendingRequirements - Incomplete assessment and required checks
 * @param completedChecks - Successful monitored checks
 * @param target_url - The target URL for the automated checks met run which will be set at the outset of summarize-checks
 * @returns The Markdown body and the automated merging requirements status.
 */
function getCommentBody(
  requirementsMet: boolean,
  anyBlockerPresent: boolean,
  anyFyiPresent: boolean,
  failingRequiredChecks: CheckRunData[],
  failingFyiChecks: CheckRunData[],
  violatedRequiredLabelsRules: RequiredLabelRule[],
  pendingRequirements: RequirementSummary[],
  completedChecks: CheckRunData[],
  target_url: string,
  sdkBreakingChangesSummary: string,
  privateFork: boolean,
): [MarkdownDoc, CheckRunResult] {
  let status: "pending" | keyof typeof CheckConclusion = "pending";
  let summaryData = "The requirements for merging this PR are still being evaluated. Please wait.";

  const evaluationStatus = pendingRequirements.some(
    (requirement) => requirement.status === "running",
  )
    ? "running"
    : "pending";
  let headline = `${statusBadge(evaluationStatus, "**Still evaluating**")} — merge requirements are not final yet.`;

  if (anyBlockerPresent || anyFyiPresent) {
    if (anyBlockerPresent) {
      const count =
        failingRequiredChecks.length + violatedRequiredLabelsRules.length + Number(privateFork);
      headline = `${statusBadge("failed", "**Blocked**")} — ${count} ${count === 1 ? "requirement needs" : "requirements need"} attention.`;
      summaryData =
        "❌ This PR cannot be merged because some requirements are not met. See the details.";
      status = "FAILURE";
    }

    if (anyFyiPresent) {
      if (!anyBlockerPresent && requirementsMet) {
        headline = statusBadge(
          "warning",
          "**Automated requirements met; warnings need attention.**",
        );
        summaryData = renderMarkdownDoc([
          "⚠️ Automated requirements met; warnings need attention.",
          `To merge this PR, refer to ${link("aka.ms/azsdk/specreview/merge", "https://aka.ms/azsdk/specreview/merge")}.`,
        ]);
        status = "SUCCESS";
      }
    }
  } else if (requirementsMet) {
    headline = statusBadge("passed", "**All automated merging requirements have been met.**");
    summaryData = renderMarkdownDoc([
      "✅ All automated merging requirements have been met.",
      `To merge this PR, refer to ${link("aka.ms/azsdk/specreview/merge", "https://aka.ms/azsdk/specreview/merge")}.`,
      "For help, consult comments on this PR and see [aka.ms/azsdk/pr-getting-help](https://aka.ms/azsdk/pr-getting-help).",
    ]);
    status = "SUCCESS";
  }

  const blockingRequirements = [
    ...buildLabelRequirementSummaries(violatedRequiredLabelsRules),
    ...buildFailingCheckSummaries(failingRequiredChecks, "required"),
    ...pendingRequirements,
  ];
  if (privateFork) {
    blockingRequirements.unshift({
      name: "PR source",
      status: "failed",
      nextStep: `Open a replacement PR from a branch in this private repository, not a fork. If needed, ${link("set up or renew access", CONTRIBUTOR_ONBOARDING_URL)}.`,
      guidance:
        "Organization policy prevents required validation workflows, including TypeSpec Validation, from running on private fork PRs. Link the replacement PR and close the original. Keep private specifications in the private repository; do not move them to the public repository.",
    });
  }
  const readinessWarnings: RequirementSummary[] = failingFyiChecks
    .filter((check) => check.name === CONTRIBUTOR_READINESS_CHECK_NAME)
    .map((check) => ({
      name: formatCheckName(check),
      status: "warning",
      nextStep: `Open the access report, ${link("set up / renew access", CONTRIBUTOR_ONBOARDING_URL)}, then comment ${inlineCode(CONTRIBUTOR_READINESS_COMMAND)}.`,
    }));
  const nonBlockingChecks = buildFailingCheckSummaries(
    failingFyiChecks.filter((check) => check.name !== CONTRIBUTOR_READINESS_CHECK_NAME),
    "FYI",
  );
  const guidance = [...blockingRequirements, ...nonBlockingChecks]
    .filter((requirement) => requirement.guidance)
    .map((requirement) => section(requirement.name, requirement.guidance));

  const body: MarkdownDoc = [
    headline,
    buildRequirementsTable([
      ...(blockingRequirements.length > 0
        ? blockingRequirements
        : [
            {
              name: "Automated requirements",
              status: "passed" as const,
              nextStep: "Follow the merge process linked below.",
            },
          ]),
      ...readinessWarnings,
    ]),
    nonBlockingChecks.length > 0
      ? details(`Warnings (${nonBlockingChecks.length})`, buildRequirementsTable(nonBlockingChecks))
      : undefined,
    completedChecks.length > 0
      ? details(
          `Completed checks (${completedChecks.length})`,
          buildRequirementsTable(
            completedChecks.map((check) => ({
              name: formatCheckName(check),
              status: "passed",
              statusLabel: "Passed",
              nextStep: "No action needed.",
            })),
          ),
        )
      : undefined,
    guidance.length > 0
      ? details("Details and troubleshooting", renderMarkdownDoc(guidance, 3))
      : undefined,
    sdkBreakingChangesSummary
      ? details("SDK breaking-change reports", sdkBreakingChangesSummary)
      : undefined,
    paragraph(
      link("Merge guide", "https://aka.ms/azsdk/specreview/merge"),
      "·",
      link("Get help", "https://aka.ms/azsdk/pr-getting-help"),
      "·",
      link("Workflow run", target_url),
    ),
  ];

  const automatedChecksMet: CheckRunResult = {
    name: AUTOMATED_CHECK_NAME,
    summary: summaryData,
    result: status,
  };

  return [body, automatedChecksMet];
}

function buildRequirementsTable(requirements: RequirementSummary[]): string {
  return table([
    ["Requirement", "Status", "Next step"],
    ...requirements.map(({ name, status, statusLabel, nextStep }) => [
      name,
      statusBadge(status, statusLabel),
      nextStep,
    ]),
  ]);
}

function formatCheckName({ name, url }: Pick<CheckRunData, "name" | "url">): string {
  if (!url || !URL.canParse(url)) return inlineCode(name);
  const target = new URL(url);
  if (target.protocol !== "https:" && target.protocol !== "http:") return inlineCode(name);
  return link(escapeMarkdown(name), `<${target.href}>`);
}

/**
 * Builds next steps text for failing checks
 * @param failingChecks - Array of failing checks
 * @param checkKind - Kind of check (required or FYI)
 * @returns Table entries for all failures in priority order.
 */
function buildFailingCheckSummaries(
  failingChecks: CheckRunData[],
  checkKind: "required" | "FYI",
): RequirementSummary[] {
  return failingChecks
    .toSorted((a, b) => a.checkInfo.precedence - b.checkInfo.precedence)
    .map((check) => ({
      name: formatCheckName(check),
      status: checkKind === "required" ? "failed" : "warning",
      nextStep: "Open the failed check, address its diagnostics, then rerun CI.",
      guidance: check.checkInfo.troubleshootingGuide.trim(),
    }));
}

/**
 * Builds next steps text for violated required label rules
 * @param violatedRequiredLabelsRules - Array of violated required label rules
 * @returns Table entries for all label requirements in priority order.
 */
function buildLabelRequirementSummaries(
  violatedRequiredLabelsRules: RequiredLabelRule[],
): RequirementSummary[] {
  return violatedRequiredLabelsRules
    .toSorted((a, b) => a.precedence - b.precedence)
    .map((rule) => ({
      name: escapeMarkdown(rule.name),
      status: rule.awaitingReview ? "awaiting-review" : "action-required",
      nextStep: rule.nextStep,
      guidance: rule.troubleshootingGuide.trim(),
    }));
}
// #endregion

// #region artifact downloading
/**
 * Downloads the raw summary.json artifact, falling back to legacy job-summary ZIPs.
 * @param runId - The workflow run databaseId
 * @returns The parsed job summary data
 */
export async function getImpactAssessment(
  github: GitHub,
  core: Core,
  owner: string,
  repo: string,
  runId: number,
): Promise<import("./labelling.ts").ImpactAssessment> {
  let jobSummaryArtifacts = await github.paginate(github.rest.actions.listWorkflowRunArtifacts, {
    owner,
    repo,
    run_id: runId,
    name: "summary.json",
    per_page: PER_PAGE_MAX,
  });

  // Remove the legacy lookup and ZIP reader after the one-month migration:
  // https://github.com/Azure/azure-rest-api-specs/issues/46973.
  if (jobSummaryArtifacts.length === 0) {
    jobSummaryArtifacts = await github.paginate(github.rest.actions.listWorkflowRunArtifacts, {
      owner,
      repo,
      run_id: runId,
      name: "job-summary",
      per_page: PER_PAGE_MAX,
    });
  }

  // If multiple artifacts with same name, select latest updated
  const jobSummaryArtifact = jobSummaryArtifacts.sort(
    invert(byDate((a) => a.updated_at || "1970")),
  )[0];

  if (!jobSummaryArtifact) {
    throw new Error(
      `Unable to find summary.json or legacy job-summary artifact for run ID: ${runId}.`,
    );
  }

  if (
    jobSummaryArtifact.name === "summary.json" &&
    jobSummaryArtifact.size_in_bytes > MAX_IMPACT_ASSESSMENT_BYTES
  ) {
    throw new Error(`summary.json in artifact ID: ${jobSummaryArtifact.id} exceeds 16 MiB.`);
  }

  const download = await github.rest.actions.downloadArtifact({
    owner,
    repo,
    artifact_id: jobSummaryArtifact.id,
    // The API uses "zip" for both archived and raw artifacts.
    archive_format: "zip",
    // Keep the bytes intact regardless of the artifact's Content-Type.
    request: { parseSuccessResponseBody: false },
  });

  if (!(download.data instanceof ReadableStream)) {
    throw new Error(`Missing download stream for artifact ID: ${jobSummaryArtifact.id}.`);
  }
  const bytes = new Uint8Array(await new Response(download.data).arrayBuffer());

  core.info(
    `Successfully downloaded ${jobSummaryArtifact.name} artifact ID: ${jobSummaryArtifact.id}`,
  );

  if (jobSummaryArtifact.name === "summary.json") {
    if (bytes.byteLength > MAX_IMPACT_ASSESSMENT_BYTES) {
      throw new Error(`summary.json in artifact ID: ${jobSummaryArtifact.id} exceeds 16 MiB.`);
    }
    return ImpactAssessmentSchema.parse(JSON.parse(new TextDecoder().decode(bytes)));
  }

  core.info(`Reading legacy job-summary ZIP artifact for run ID: ${runId}.`);
  const tmpDir = await fs.mkdtemp(
    path.join(process.env.RUNNER_TEMP || os.tmpdir(), "job-summary-"),
  );
  try {
    const tmpZip = path.join(tmpDir, "summary.zip");
    await fs.writeFile(tmpZip, bytes);
    const { stdout } = await execFile("unzip", ["-p", tmpZip, "summary.json"], {
      maxBuffer: MAX_IMPACT_ASSESSMENT_BYTES,
    });

    return ImpactAssessmentSchema.parse(JSON.parse(stdout));
  } finally {
    await fs.rm(tmpDir, { recursive: true, force: true });
  }
}
// #endregion
