import {
  downloadLatestRunArtifactText,
  type RunArtifactMetadata,
} from "@azure-tools/github-core/artifacts";
import {
  commentOrUpdate,
  parseExistingComments,
  type IssueComment,
  type IssueCommentsCache,
} from "@azure-tools/github-core/comment";
import type { Core, GitHub, WorkflowRuns } from "@azure-tools/github-core/github";
import { removeLabelIfPresent } from "@azure-tools/github-core/label";
import {
  escapeHtml,
  escapeMarkdown,
  inlineCode,
  link,
  renderMarkdownDoc,
  section,
  table,
  unorderedList,
  type MarkdownDoc,
} from "@azure-tools/specs-shared/markdown";
import { CheckConclusion, CheckStatus } from "../../../shared/src/github.ts";
import {
  TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL,
  TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL,
  TYPESPEC_UNVERSIONED_CHANGE_APPROVED_LABEL,
  TYPESPEC_UNVERSIONED_CHANGE_REVIEW_REQUIRED_LABEL,
} from "../label.ts";
import { findLatestWorkflowRun } from "../set-status.ts";
import { statusBadge, type CommentStatus } from "../summarize-checks/comment-status.ts";
import {
  evaluateReport,
  TypeSpecBreakingChangeReportSchema,
  type BreakingChangeFinding,
  type PhaseEvaluation,
  type ReportEvaluation,
  type TypeSpecBreakingChangeReport,
} from "./report.ts";

/*
  Test-mode reconciliation for the TypeSpec breaking change check, run inside Summarize Checks.

  Maintains one sticky PR comment and the review-required labels for both phases, and removes
  approval labels whose approved content changed. It never sets commit statuses or merge
  requirements: results are informational until the check is enforced.
*/

export const TYPESPEC_BREAKING_CHANGE_WORKFLOW_NAME = "TypeSpec Breaking Change - Analyze Code";
export const TYPESPEC_BREAKING_CHANGE_REPORT_ARTIFACT_NAME = "typespec-breaking-change-report.json";
export const TYPESPEC_BREAKING_CHANGE_COMMENT_IDENTIFIER = "TypeSpecBreakingChangeAnalysis";
export const TYPESPEC_BREAKING_CHANGE_COMMENT_TITLE =
  "TypeSpec Breaking Change Analysis [TEST - informational, not blocking]";
export const VERSIONED_CHECK_NAME = "TypeSpec Versioned Breaking Change";
export const UNVERSIONED_CHECK_NAME = "TypeSpec Unversioned Breaking Change";
export const MAX_BREAKING_CHANGE_REPORT_JSON_BYTES = 8 * 1024 * 1024;
// Keeps each findings table readable and the comment well under GitHub's ~65k character limit.
const MAX_FINDINGS_SHOWN = 10;
const MAX_TEXT_LENGTH = 500;
const GITHUB_ACTIONS_BOT_LOGIN = "github-actions[bot]";

const TEST_MODE_NOTE = [
  "> [!NOTE]",
  "> This check is in testing. Its results and labels are informational and don't block merging.",
  "> When the check is enforced, this comment will show the same results.",
].join("\n");

const STATE_MARKER_REGEX =
  /\n<!-- typespec-breaking-change-state: run=(\d+);attempt=(\d+);versioned=([0-9a-f]{64});unversioned=([0-9a-f]{64});labels=([01]{4}) -->\n<!-- TypeSpecBreakingChangeAnalysis -->\s*$/;

/**
 * Bot-owned state recorded in the comment so reruns and label events can be reconciled without
 * re-downloading the report, and so approvals can be invalidated when approved content changes.
 */
export type BreakingChangeCommentState = {
  runId: number;
  attempt: number;
  versionedDigest: string;
  unversionedDigest: string;
  versionedReviewRequired: boolean;
  unversionedReviewRequired: boolean;
  versionedApproved: boolean;
  unversionedApproved: boolean;
};

export function formatBreakingChangeState(state: BreakingChangeCommentState): string {
  const flags = [
    state.versionedReviewRequired,
    state.unversionedReviewRequired,
    state.versionedApproved,
    state.unversionedApproved,
  ]
    .map((flag) => (flag ? "1" : "0"))
    .join("");
  return `<!-- typespec-breaking-change-state: run=${state.runId};attempt=${state.attempt};versioned=${state.versionedDigest};unversioned=${state.unversionedDigest};labels=${flags} -->`;
}

export function parseBreakingChangeState(
  commentBody: string | undefined,
): BreakingChangeCommentState | undefined {
  const match = commentBody ? STATE_MARKER_REGEX.exec(commentBody) : null;
  if (!match) {
    return undefined;
  }
  const runId = Number(match[1]);
  const attempt = Number(match[2]);
  if (
    !Number.isSafeInteger(runId) ||
    runId <= 0 ||
    !Number.isSafeInteger(attempt) ||
    attempt <= 0
  ) {
    return undefined;
  }
  const flags = match[5];
  return {
    runId,
    attempt,
    versionedDigest: match[3],
    unversionedDigest: match[4],
    versionedReviewRequired: flags[0] === "1",
    unversionedReviewRequired: flags[1] === "1",
    versionedApproved: flags[2] === "1",
    unversionedApproved: flags[3] === "1",
  };
}

function parseTimestampMs(timestamp: string | null | undefined): number | undefined {
  if (!timestamp) {
    return undefined;
  }
  const parsed = Date.parse(timestamp);
  return Number.isNaN(parsed) ? undefined : parsed;
}

/**
 * Downloads and validates the bounded raw JSON report artifact (`archive: false`) for a run.
 * Returns `undefined` when the run has no non-expired report artifact; the analyzer only uploads
 * one when it has something to surface.
 */
export async function downloadBreakingChangeReport(
  github: GitHub,
  core: Core,
  owner: string,
  repo: string,
  runId: number,
  listRunArtifacts: (runId: number) => Promise<ReadonlyArray<RunArtifactMetadata>>,
  minCreatedAtMs?: number,
): Promise<TypeSpecBreakingChangeReport | undefined> {
  const rawJson = await downloadLatestRunArtifactText({
    github,
    core,
    owner,
    repo,
    runId,
    artifactName: TYPESPEC_BREAKING_CHANGE_REPORT_ARTIFACT_NAME,
    maxBytes: MAX_BREAKING_CHANGE_REPORT_JSON_BYTES,
    listRunArtifacts,
    minCreatedAtMs,
  });
  if (rawJson === undefined) {
    return undefined;
  }
  const parsed = TypeSpecBreakingChangeReportSchema.safeParse(JSON.parse(rawJson));
  if (!parsed.success) {
    throw new Error(
      `TypeSpec breaking change report does not match the expected schema: ${parsed.error.message}`,
    );
  }
  return parsed.data;
}

const WORKFLOW_RUN_URL_REGEX =
  /^https:\/\/github\.com\/[\w.-]+\/[\w.-]+\/actions\/runs\/\d+(?:\/attempts\/\d+)?$/;

/** Only trusts GitHub Actions run URLs; anything else falls back to the constructed run URL. */
export function getSafeRunUrl(
  htmlUrl: string | null | undefined,
  owner: string,
  repo: string,
  runId: number,
): string {
  return htmlUrl && WORKFLOW_RUN_URL_REGEX.test(htmlUrl)
    ? htmlUrl
    : `https://github.com/${encodeURIComponent(owner)}/${encodeURIComponent(repo)}/actions/runs/${runId}`;
}

function truncate(value: string): string {
  return value.length > MAX_TEXT_LENGTH ? `${value.slice(0, MAX_TEXT_LENGTH)}…` : value;
}

function pluralize(count: number, singular: string, plural = `${singular}s`): string {
  return `${count} ${count === 1 ? singular : plural}`;
}

function code(value: string): string {
  return value ? inlineCode(value) : "";
}

function renderSource(
  finding: BreakingChangeFinding,
  owner: string,
  repo: string,
  report: TypeSpecBreakingChangeReport,
): string {
  const location = finding.location;
  if (!location || !/^[\w./@-]+$/.test(location.file) || location.file.includes("..")) {
    return "";
  }
  const sha = location.revision === "base" ? report.baseRevision : report.headRevision;
  if (!/^[0-9a-f]{40}$/.test(sha)) {
    return escapeMarkdown(`${location.file}#L${location.line}`);
  }
  const label = `${location.revision === "base" ? "base: " : ""}${location.file.split("/").pop()}#L${location.line}`;
  return link(
    escapeMarkdown(label),
    `https://github.com/${owner}/${repo}/blob/${sha}/${location.file}#L${location.line}`,
  );
}

function renderFindingsSection(
  heading: string,
  findings: readonly BreakingChangeFinding[],
  detailColumn: "suggestedFix" | "justification" | undefined,
  owner: string,
  repo: string,
  report: TypeSpecBreakingChangeReport,
  runUrl: string,
): MarkdownDoc {
  if (findings.length === 0) {
    return undefined;
  }
  const header = ["Change", "Project", "Version", "Source"];
  if (detailColumn === "suggestedFix") {
    header.push("Suggested fix");
  } else if (detailColumn === "justification") {
    header.push("Justification");
  }
  const rows = findings.slice(0, MAX_FINDINGS_SHOWN).map((finding) => {
    const versions =
      finding.baseVersion === finding.headVersion
        ? escapeMarkdown(finding.headVersion)
        : `${escapeMarkdown(finding.baseVersion)} → ${escapeMarkdown(finding.headVersion)}`;
    const row = [
      `${code(finding.kind)}<br />${escapeMarkdown(truncate(finding.message))}`,
      code(finding.specPath),
      versions,
      renderSource(finding, owner, repo, report),
    ];
    if (detailColumn) {
      const detail = finding[detailColumn];
      row.push(
        !detail
          ? ""
          : detailColumn === "suggestedFix"
            ? `<code>${escapeHtml(truncate(detail))}</code>`
            : escapeMarkdown(truncate(detail)),
      );
    }
    return row;
  });
  return section(`${heading} (${findings.length})`, [
    table([header, ...rows]),
    findings.length > MAX_FINDINGS_SHOWN
      ? `_Showing ${MAX_FINDINGS_SHOWN} of ${findings.length}. See the ${link("full analysis", runUrl)} for the complete list._`
      : undefined,
  ]);
}

type PhaseSummary = { status: CommentStatus; details: string };

function summarizeVersioned(
  phase: PhaseEvaluation,
  failed: boolean,
  approved: boolean,
): PhaseSummary {
  if (failed) {
    return { status: "failed", details: "Analysis didn't complete for every project." };
  }
  if (phase.findings.length > 0) {
    return {
      status: "action-required",
      details: `${pluralize(phase.findings.length, "breaking change")} must be fixed or justified with ${inlineCode("@breakingChangeJustification")}.`,
    };
  }
  if (phase.justified.length > 0) {
    return approved
      ? {
          status: "passed",
          details: `Justifications approved with ${inlineCode(TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL)}.`,
        }
      : {
          status: "awaiting-review",
          details: `${pluralize(phase.justified.length, "justified breaking change")} ${phase.justified.length === 1 ? "needs" : "need"} reviewer approval with ${inlineCode(TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL)}.`,
        };
  }
  return { status: "passed", details: "No breaking changes between API versions." };
}

function summarizeUnversioned(
  phase: PhaseEvaluation,
  failed: boolean,
  approved: boolean,
): PhaseSummary {
  if (failed) {
    return { status: "failed", details: "Analysis didn't complete for every project." };
  }
  if (phase.findings.length > 0) {
    return approved
      ? {
          status: "passed",
          details: `Exception approved with ${inlineCode(TYPESPEC_UNVERSIONED_CHANGE_APPROVED_LABEL)}.`,
        }
      : {
          status: "awaiting-review",
          details: `${pluralize(phase.findings.length, "change")} to existing API versions ${phase.findings.length === 1 ? "needs" : "need"} to be reverted or approved with ${inlineCode(TYPESPEC_UNVERSIONED_CHANGE_APPROVED_LABEL)}.`,
        };
  }
  return { status: "passed", details: "No changes to existing API versions." };
}

/** Renders the sticky comment body (without state metadata) from an evaluated report. */
export function renderBreakingChangeCommentBody(
  report: TypeSpecBreakingChangeReport,
  evaluation: ReportEvaluation,
  {
    owner,
    repo,
    versionedApproved,
    unversionedApproved,
    runUrl,
  }: {
    owner: string;
    repo: string;
    versionedApproved: boolean;
    unversionedApproved: boolean;
    runUrl: string;
  },
): string {
  const failed = evaluation.failedProjects.length > 0;
  const versioned = summarizeVersioned(evaluation.versioned, failed, versionedApproved);
  const unversioned = summarizeUnversioned(evaluation.unversioned, failed, unversionedApproved);

  const findingsSections = [
    renderFindingsSection(
      "Breaking changes between API versions",
      evaluation.versioned.findings,
      "suggestedFix",
      owner,
      repo,
      report,
      runUrl,
    ),
    renderFindingsSection(
      "Justified breaking changes",
      evaluation.versioned.justified,
      "justification",
      owner,
      repo,
      report,
      runUrl,
    ),
    renderFindingsSection(
      "Changes to existing API versions",
      evaluation.unversioned.findings,
      undefined,
      owner,
      repo,
      report,
      runUrl,
    ),
  ];

  return renderMarkdownDoc(
    section(TYPESPEC_BREAKING_CHANGE_COMMENT_TITLE, [
      TEST_MODE_NOTE,
      table([
        ["Check", "Status", "Details"],
        [VERSIONED_CHECK_NAME, statusBadge(versioned.status), versioned.details],
        [UNVERSIONED_CHECK_NAME, statusBadge(unversioned.status), unversioned.details],
      ]),
      failed
        ? section(
            `Projects that couldn't be analyzed (${evaluation.failedProjects.length})`,
            unorderedList(
              evaluation.failedProjects
                .slice(0, MAX_FINDINGS_SHOWN)
                .map(
                  (project) =>
                    `${code(project.specPath)}: ${escapeMarkdown(truncate(project.error ?? "Unknown error"))}`,
                ),
            ),
          )
        : undefined,
      ...findingsSections,
      `See the ${link("analysis run", runUrl)} for the full report.`,
    ]),
    2,
  );
}

export const TYPESPEC_BREAKING_CHANGE_RESOLVED_COMMENT_BODY = renderMarkdownDoc(
  section(TYPESPEC_BREAKING_CHANGE_COMMENT_TITLE, [
    TEST_MODE_NOTE,
    "✅ No TypeSpec breaking changes were found for the latest commit.",
  ]),
  2,
);

/**
 * Returns the URL of the bot's TypeSpec breaking change comment when it reports something other
 * than a clean result, so other comments (e.g. Next Steps to Merge) can point to it.
 */
export function getTypeSpecBreakingChangeCommentUrl(
  comments: readonly IssueComment[],
  owner: string,
  repo: string,
  issueNumber: number,
): string | undefined {
  const [commentId, body] = parseExistingComments(
    comments.filter((comment) => comment.user?.login === GITHUB_ACTIONS_BOT_LOGIN),
    TYPESPEC_BREAKING_CHANGE_COMMENT_IDENTIFIER,
  );
  if (
    commentId === undefined ||
    !body ||
    body.startsWith(TYPESPEC_BREAKING_CHANGE_RESOLVED_COMMENT_BODY)
  ) {
    return undefined;
  }
  return `https://github.com/${owner}/${repo}/pull/${issueNumber}#issuecomment-${commentId}`;
}

type LabelPlan = {
  reviewRequiredLabel: string;
  approvedLabel: string;
  reviewRequired: boolean;
  digest: string;
  priorDigest: string | undefined;
};

/**
 * Reconciles the TypeSpec breaking change sticky comment and labels for `headSha`.
 *
 * Review-required labels follow the latest completed analysis. An approval label is removed when
 * the content it approved changed since the bot last recorded it (tracked by digest in the
 * comment state), after confirming the PR is still open at `headSha`. Review-required labels are
 * only removed when every project was analyzed, so analysis failures can't clear them. Errors are
 * returned rather than thrown so other Summarize Checks work continues.
 */
export async function reconcileTypeSpecBreakingChanges({
  github,
  core,
  owner,
  repo,
  issueNumber,
  headSha,
  workflowRuns,
  currentLabels,
  commentsCache,
  listRunArtifacts,
}: {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  issueNumber: number;
  headSha: string;
  workflowRuns: WorkflowRuns;
  currentLabels: readonly string[];
  commentsCache: IssueCommentsCache;
  listRunArtifacts: (runId: number) => Promise<ReadonlyArray<RunArtifactMetadata>>;
}): Promise<{ labels: string[]; errors: Error[] }> {
  const labels = [...currentLabels];
  const errors: Error[] = [];
  const toError = (error: unknown) => (error instanceof Error ? error : new Error(String(error)));

  const latestRun = findLatestWorkflowRun(workflowRuns, TYPESPEC_BREAKING_CHANGE_WORKFLOW_NAME);
  if (
    !latestRun ||
    latestRun.status !== CheckStatus.COMPLETED ||
    latestRun.conclusion === CheckConclusion.CANCELLED
  ) {
    return { labels, errors };
  }
  if (latestRun.conclusion !== CheckConclusion.SUCCESS) {
    // The analyzer always succeeds in test mode, so a failure means the workflow itself broke.
    core.warning(
      `TypeSpec breaking change analysis run ${latestRun.id} concluded '${latestRun.conclusion}'; leaving feedback unchanged.`,
    );
    return { labels, errors };
  }

  let existingCommentBody: string | undefined;
  try {
    const comments = (await commentsCache.get()).filter(
      (comment) => comment.user?.login === GITHUB_ACTIONS_BOT_LOGIN,
    );
    existingCommentBody = parseExistingComments(
      comments,
      TYPESPEC_BREAKING_CHANGE_COMMENT_IDENTIFIER,
    )[1];
  } catch (error) {
    const err = toError(error);
    core.error(`Failed to read existing TypeSpec breaking change comment: ${err.message}`);
    errors.push(err);
    return { labels, errors };
  }

  const priorState = parseBreakingChangeState(existingCommentBody);
  const currentAttempt = latestRun.run_attempt ?? 1;
  const has = (label: string) => labels.includes(label);

  if (
    priorState?.runId === latestRun.id &&
    priorState.attempt === currentAttempt &&
    priorState.versionedReviewRequired === has(TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL) &&
    priorState.unversionedReviewRequired ===
      has(TYPESPEC_UNVERSIONED_CHANGE_REVIEW_REQUIRED_LABEL) &&
    priorState.versionedApproved === has(TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL) &&
    priorState.unversionedApproved === has(TYPESPEC_UNVERSIONED_CHANGE_APPROVED_LABEL)
  ) {
    core.info(
      `TypeSpec breaking change feedback already reconciled for run ${latestRun.id} attempt ${currentAttempt}.`,
    );
    return { labels, errors };
  }

  // Reruns retain artifacts from earlier attempts of the same run ID.
  let minCreatedAtMs: number | undefined;
  if (currentAttempt > 1) {
    minCreatedAtMs = parseTimestampMs(latestRun.run_started_at);
    if (minCreatedAtMs === undefined) {
      core.warning(
        `TypeSpec breaking change rerun ${latestRun.id} attempt ${currentAttempt} has no valid run_started_at; leaving feedback unchanged.`,
      );
      return { labels, errors };
    }
  }

  let report: TypeSpecBreakingChangeReport | undefined;
  try {
    report = await downloadBreakingChangeReport(
      github,
      core,
      owner,
      repo,
      latestRun.id,
      listRunArtifacts,
      minCreatedAtMs,
    );
  } catch (error) {
    const err = toError(error);
    core.error(
      `Failed to load TypeSpec breaking change report for run ${latestRun.id}: ${err.message}`,
    );
    errors.push(err);
    return { labels, errors };
  }

  // No report artifact from a successful run means there was nothing to surface.
  const evaluation = report
    ? evaluateReport(report)
    : evaluateReport({
        schemaVersion: 1,
        baseRevision: "",
        headRevision: headSha,
        projects: [],
        findings: [],
      });
  const analysisComplete = evaluation.failedProjects.length === 0;

  const plans: LabelPlan[] = [
    {
      reviewRequiredLabel: TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL,
      approvedLabel: TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL,
      reviewRequired: evaluation.versioned.reviewRequired,
      digest: evaluation.versioned.approvalDigest,
      priorDigest: priorState?.versionedDigest,
    },
    {
      reviewRequiredLabel: TYPESPEC_UNVERSIONED_CHANGE_REVIEW_REQUIRED_LABEL,
      approvedLabel: TYPESPEC_UNVERSIONED_CHANGE_APPROVED_LABEL,
      reviewRequired: evaluation.unversioned.reviewRequired,
      digest: evaluation.unversioned.approvalDigest,
      priorDigest: priorState?.unversionedDigest,
    },
  ];

  const sameRunAttempt =
    priorState?.runId === latestRun.id && priorState.attempt === currentAttempt;
  // A failed project can't prove the approved content changed, so keep approvals until a complete
  // analysis confirms it.
  const staleApprovals = plans.filter(
    (plan) =>
      analysisComplete &&
      has(plan.approvedLabel) &&
      (priorState === undefined || (!sameRunAttempt && plan.priorDigest !== plan.digest)),
  );

  if (staleApprovals.length > 0) {
    try {
      const { data: livePr } = await github.rest.pulls.get({
        owner,
        repo,
        pull_number: issueNumber,
      });
      if (livePr.state !== "open" || livePr.head.sha !== headSha) {
        core.info(
          `Skipping TypeSpec breaking change reconciliation for ${owner}/${repo}#${issueNumber}; PR is now ${livePr.state} at ${livePr.head.sha} (expected open at ${headSha}).`,
        );
        return { labels, errors };
      }
      for (const plan of staleApprovals) {
        core.info(
          `Removing ${plan.approvedLabel} because the approved breaking changes changed on ${owner}/${repo}#${issueNumber}.`,
        );
        await removeLabelIfPresent(github, owner, repo, issueNumber, plan.approvedLabel);
        labels.splice(labels.indexOf(plan.approvedLabel), 1);
      }
    } catch (error) {
      const err = toError(error);
      core.error(`Failed to remove stale TypeSpec breaking change approval: ${err.message}`);
      errors.push(err);
      // Keep the prior comment state so the next reconciliation retries removal.
      return { labels, errors };
    }
  }

  const labelsToAdd = plans
    .filter((plan) => plan.reviewRequired && !has(plan.reviewRequiredLabel))
    .map((plan) => plan.reviewRequiredLabel);
  if (labelsToAdd.length > 0) {
    try {
      await github.rest.issues.addLabels({
        owner,
        repo,
        issue_number: issueNumber,
        labels: labelsToAdd,
      });
      labels.push(...labelsToAdd);
    } catch (error) {
      const err = toError(error);
      core.error(`Failed to add ${labelsToAdd.join(", ")}: ${err.message}`);
      errors.push(err);
    }
  }

  for (const plan of plans) {
    if (plan.reviewRequired || !analysisComplete || !has(plan.reviewRequiredLabel)) {
      continue;
    }
    try {
      await removeLabelIfPresent(github, owner, repo, issueNumber, plan.reviewRequiredLabel);
      labels.splice(labels.indexOf(plan.reviewRequiredLabel), 1);
    } catch (error) {
      const err = toError(error);
      core.error(`Failed to update ${plan.reviewRequiredLabel}: ${err.message}`);
      errors.push(err);
    }
  }

  const versionedApproved = has(TYPESPEC_BREAKING_CHANGE_APPROVED_LABEL);
  const unversionedApproved = has(TYPESPEC_UNVERSIONED_CHANGE_APPROVED_LABEL);
  const runUrl = getSafeRunUrl(latestRun.html_url, owner, repo, latestRun.id);
  const state = formatBreakingChangeState({
    runId: latestRun.id,
    attempt: currentAttempt,
    // Keep the last complete analysis's digests so a partial analysis can't move the baseline that
    // approvals are compared against.
    versionedDigest:
      analysisComplete || !priorState
        ? evaluation.versioned.approvalDigest
        : priorState.versionedDigest,
    unversionedDigest:
      analysisComplete || !priorState
        ? evaluation.unversioned.approvalDigest
        : priorState.unversionedDigest,
    versionedReviewRequired: has(TYPESPEC_BREAKING_CHANGE_REVIEW_REQUIRED_LABEL),
    unversionedReviewRequired: has(TYPESPEC_UNVERSIONED_CHANGE_REVIEW_REQUIRED_LABEL),
    versionedApproved,
    unversionedApproved,
  });

  try {
    if (report) {
      const body = renderBreakingChangeCommentBody(report, evaluation, {
        owner,
        repo,
        versionedApproved,
        unversionedApproved,
        runUrl,
      });
      await commentOrUpdate(
        github,
        core,
        owner,
        repo,
        issueNumber,
        `${body}\n${state}`,
        TYPESPEC_BREAKING_CHANGE_COMMENT_IDENTIFIER,
        GITHUB_ACTIONS_BOT_LOGIN,
        { commentsCache },
      );
    } else {
      await commentOrUpdate(
        github,
        core,
        owner,
        repo,
        issueNumber,
        `${TYPESPEC_BREAKING_CHANGE_RESOLVED_COMMENT_BODY}\n${state}`,
        TYPESPEC_BREAKING_CHANGE_COMMENT_IDENTIFIER,
        GITHUB_ACTIONS_BOT_LOGIN,
        { commentsCache, onlyIfExists: true },
      );
    }
  } catch (error) {
    const err = toError(error);
    core.error(`Failed to update TypeSpec breaking change comment: ${err.message}`);
    errors.push(err);
  }

  return { labels, errors };
}
