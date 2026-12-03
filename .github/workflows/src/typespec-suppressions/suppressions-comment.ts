import { createHash } from "node:crypto";
import { Unzip, UnzipInflate, UnzipPassThrough } from "fflate";
import * as z from "zod";
import { readResponseBytesWithLimit } from "@azure-tools/github-core/artifacts";
import {
  commentOrUpdate,
  parseExistingComments,
  type IssueCommentsCache,
} from "@azure-tools/github-core/comment";
import type {
  Context,
  Core,
  GitHub,
  WebhookEvent,
  WorkflowRuns,
} from "@azure-tools/github-core/github";
import { removeLabelIfPresent } from "@azure-tools/github-core/label";
import { CheckConclusion, CheckStatus, PER_PAGE_MAX } from "../../../shared/src/github.ts";
import { byDate, invert } from "../../../shared/src/sort.ts";
import {
  TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
  TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
} from "../label.ts";
import type { RunArtifactMetadata } from "../summarize-checks/breaking-change-labels.ts";

/*
  Rendering, bounded report loading, and trusted stale-approval invalidation
  for the dedicated "TypeSpec Suppressions Review" pull request comment.

  Reconciled directly inside Summarize Checks so sticky comments, review
  labels, and commit statuses share one PR snapshot, comments cache, and
  workflow-run inventory.
*/

export type WorkflowRunInfo = WorkflowRuns[0];

const SuppressionRuleMetadataSchema = z
  .object({
    packageName: z.string().optional(),
    localRuleName: z.string().optional(),
    description: z.string().optional(),
    documentationUrl: z.string().optional(),
    guidelineCodes: z.array(z.string()).optional(),
  })
  .passthrough();

const SuppressionRecordSchema = z
  .object({
    specPath: z.string(),
    sourceKind: z.enum(["inline", "tspconfig"]),
    ruleName: z.string(),
    justification: z.string(),
    sourceFile: z.string(),
    anchorPath: z.string(),
    location: z.object({ line: z.number(), column: z.number() }).passthrough(),
    rawText: z.string(),
    ruleMetadata: SuppressionRuleMetadataSchema.optional(),
  })
  .passthrough();

const SuppressionChangeSchema = z
  .object({
    before: SuppressionRecordSchema,
    after: SuppressionRecordSchema,
  })
  .passthrough();

const CheckedSuppressionsSchema = z
  .object({
    checkRules: z.array(z.string()).default([]),
    requiresApproval: z.boolean(),
    newSuppressions: z.array(SuppressionRecordSchema).optional(),
    removedSuppressions: z.array(SuppressionRecordSchema).optional(),
    changedSuppressions: z.array(SuppressionChangeSchema).optional(),
  })
  .passthrough();

export const TypeSpecSuppressionsReportSchema = z
  .object({
    requiresApproval: z.boolean().optional(),
    newSuppressions: z.array(SuppressionRecordSchema).optional(),
    changedSuppressions: z.array(SuppressionChangeSchema).optional(),
    checkedSuppressions: CheckedSuppressionsSchema.optional(),
  })
  .passthrough()
  .refine(
    (data) =>
      typeof data.checkedSuppressions?.requiresApproval === "boolean" ||
      typeof data.requiresApproval === "boolean",
    "TypeSpec suppressions report must include a boolean requiresApproval decision",
  );

export type TypeSpecRuleMetadata = z.infer<typeof SuppressionRuleMetadataSchema>;
export type TypeSpecSourceLocation = { line: number; column: number };
export type TypeSpecSuppressionRecord = z.infer<typeof SuppressionRecordSchema>;
export type TypeSpecSuppressionChange = z.infer<typeof SuppressionChangeSchema>;
export type TypeSpecCheckedSuppressions = z.infer<typeof CheckedSuppressionsSchema>;
export type TypeSpecSuppressionsReport = z.infer<typeof TypeSpecSuppressionsReportSchema>;

export const TYPESPEC_SUPPRESSIONS_WORKFLOW_NAME = "TypeSpec Suppressions - Analyze Code";
export const TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME = "typespec-suppressions-report";
export const TYPESPEC_SUPPRESSIONS_REPORT_FILE_NAME = "typespec-suppressions-report.json";
export const TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER = "TypeSpecSuppressionsReview";
export const TYPESPEC_SUPPRESSIONS_SECTION_TITLE = "TypeSpec suppressions requiring review";
export const TYPESPEC_SUPPRESSIONS_RESOLVED_COMMENT_BODY = `## ${TYPESPEC_SUPPRESSIONS_SECTION_TITLE}\n\n✅ No TypeSpec suppressions require review for the latest commit.`;
export const MAX_SUPPRESSIONS_REPORT_ARCHIVE_BYTES = 4 * 1024 * 1024;
export const MAX_SUPPRESSIONS_REPORT_JSON_BYTES = 8 * 1024 * 1024;
const GITHUB_ACTIONS_BOT_LOGIN = "github-actions[bot]";
const ZIP_CHUNK_BYTES = 16 * 1024;
// GitHub caps comment bodies at ~65k characters, so only render a handful of suppressions
// inline per table (new and changed) and link to the analysis log for the full list.
const MAX_SUPPRESSIONS_SHOWN = 5;

const SUPPRESSIONS_STATE_MARKER_REGEX =
  /<!-- typespec-suppressions-state: run=(\d+);(?:attempt=(\d+);)?digest=([0-9a-f]{64});approved=(true|false);resolved=(true|false) -->/;

export type TypeSpecSuppressionsCommentState = {
  runId: number;
  attempt: number;
  digest: string;
  approved: boolean;
  resolved: boolean;
};

export function formatSuppressionsStateMetadata(state: TypeSpecSuppressionsCommentState): string {
  return `<!-- typespec-suppressions-state: run=${state.runId};attempt=${state.attempt};digest=${state.digest};approved=${state.approved};resolved=${state.resolved} -->`;
}

export function parseSuppressionsStateMetadata(
  commentBody: string | undefined,
): TypeSpecSuppressionsCommentState | undefined {
  if (!commentBody) {
    return undefined;
  }
  const match = SUPPRESSIONS_STATE_MARKER_REGEX.exec(commentBody);
  if (!match) {
    return undefined;
  }
  const runId = Number(match[1]);
  const attempt = match[2] ? Number(match[2]) : 1;
  if (
    !Number.isSafeInteger(runId) ||
    runId <= 0 ||
    !Number.isSafeInteger(attempt) ||
    attempt <= 0
  ) {
    return undefined;
  }
  return {
    runId,
    attempt,
    digest: match[3],
    approved: match[4] === "true",
    resolved: match[5] === "true",
  };
}

function matchesSuppressionsWorkflow(workflowName: string | null | undefined): boolean {
  return (
    workflowName === TYPESPEC_SUPPRESSIONS_WORKFLOW_NAME ||
    workflowName === `[TEST-IGNORE] ${TYPESPEC_SUPPRESSIONS_WORKFLOW_NAME}`
  );
}

function extractBoundedReportFromZip(
  zipBytes: Uint8Array,
  maxArchiveBytes: number,
  maxUncompressedBytes: number,
): string {
  if (zipBytes.byteLength > maxArchiveBytes) {
    throw new Error(
      `Artifact ZIP archive (${zipBytes.byteLength} bytes) exceeds maximum size of ${maxArchiveBytes} bytes`,
    );
  }

  let found = false;
  const chunks: Uint8Array[] = [];
  let totalBytes = 0;
  let streamError: Error | undefined;

  const unzip = new Unzip();
  unzip.register(UnzipPassThrough);
  unzip.register(UnzipInflate);
  unzip.onfile = (file) => {
    if (streamError || file.name !== TYPESPEC_SUPPRESSIONS_REPORT_FILE_NAME) {
      return;
    }
    if (found) {
      streamError = new Error(`Duplicate ZIP entry '${file.name}'`);
      return;
    }
    if (file.originalSize !== undefined && file.originalSize > maxUncompressedBytes) {
      streamError = new Error(
        `ZIP entry '${file.name}' exceeds maximum size of ${maxUncompressedBytes} bytes`,
      );
      return;
    }
    found = true;
    file.ondata = (err, chunk) => {
      if (streamError) {
        return;
      }
      if (err) {
        streamError = new Error(`Failed to decompress '${file.name}'`, { cause: err });
        return;
      }
      totalBytes += chunk.byteLength;
      if (totalBytes > maxUncompressedBytes) {
        streamError = new Error(
          `Decompressed '${file.name}' exceeds maximum size of ${maxUncompressedBytes} bytes`,
        );
        return;
      }
      chunks.push(chunk);
    };
    file.start();
  };

  for (let offset = 0; offset < zipBytes.byteLength; offset += ZIP_CHUNK_BYTES) {
    const end = Math.min(offset + ZIP_CHUNK_BYTES, zipBytes.byteLength);
    unzip.push(zipBytes.subarray(offset, end), end === zipBytes.byteLength);
    if (streamError) {
      throw streamError;
    }
  }
  if (streamError) {
    throw streamError;
  }
  if (!found) {
    throw new Error(`Expected '${TYPESPEC_SUPPRESSIONS_REPORT_FILE_NAME}' in artifact archive`);
  }

  const combined = new Uint8Array(totalBytes);
  let writeOffset = 0;
  for (const chunk of chunks) {
    combined.set(chunk, writeOffset);
    writeOffset += chunk.byteLength;
  }
  return new TextDecoder("utf-8", { fatal: true }).decode(combined);
}

/**
 * Downloads and parses the bounded TypeSpec suppressions report artifact for a workflow run.
 * Returns `undefined` when no non-expired report artifact exists on the run.
 */
async function downloadSuppressionsReport(
  github: GitHub,
  core: Core,
  owner: string,
  repo: string,
  runId: number,
  listRunArtifacts?: (runId: number) => Promise<ReadonlyArray<RunArtifactMetadata>>,
): Promise<TypeSpecSuppressionsReport | undefined> {
  const artifacts = listRunArtifacts
    ? await listRunArtifacts(runId)
    : ((await github.paginate(github.rest.actions.listWorkflowRunArtifacts, {
        owner,
        repo,
        run_id: runId,
        name: TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME,
        per_page: PER_PAGE_MAX,
      })) as RunArtifactMetadata[]);

  const artifact = artifacts
    .filter((item) => item.name === TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME && !item.expired)
    .sort((left, right) => {
      const dateDiff =
        new Date(right.updated_at || "1970").getTime() -
        new Date(left.updated_at || "1970").getTime();
      return dateDiff !== 0 ? dateDiff : (right.id ?? 0) - (left.id ?? 0);
    })[0];

  if (!artifact?.id) {
    return undefined;
  }
  if (
    typeof artifact.size_in_bytes === "number" &&
    artifact.size_in_bytes > MAX_SUPPRESSIONS_REPORT_ARCHIVE_BYTES
  ) {
    throw new Error(
      `Artifact '${TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME}' (${artifact.size_in_bytes} bytes) exceeds maximum size of ${MAX_SUPPRESSIONS_REPORT_ARCHIVE_BYTES} bytes`,
    );
  }

  const download = await github.rest.actions.downloadArtifact({
    owner,
    repo,
    artifact_id: artifact.id,
    archive_format: "zip",
    request: { parseSuccessResponseBody: false },
  });

  let zipBytes: Uint8Array;
  if (download.data instanceof Uint8Array) {
    zipBytes = download.data;
  } else if (download.data instanceof ArrayBuffer) {
    zipBytes = new Uint8Array(download.data);
  } else if (download.data instanceof ReadableStream) {
    zipBytes = await readResponseBytesWithLimit(
      new Response(download.data),
      MAX_SUPPRESSIONS_REPORT_ARCHIVE_BYTES,
    );
  } else {
    throw new Error(`Unexpected download payload for artifact ID: ${artifact.id}`);
  }

  core.info(
    `Downloaded ${TYPESPEC_SUPPRESSIONS_REPORT_ARTIFACT_NAME} artifact ID: ${artifact.id} (${zipBytes.byteLength} bytes)`,
  );

  const rawJson = extractBoundedReportFromZip(
    zipBytes,
    MAX_SUPPRESSIONS_REPORT_ARCHIVE_BYTES,
    MAX_SUPPRESSIONS_REPORT_JSON_BYTES,
  );
  return TypeSpecSuppressionsReportSchema.parse(JSON.parse(rawJson));
}

function escapeHtml(value: string): string {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

/**
 * Returns the file name (basename) of a path, e.g. `.../main.tsp` -> `main.tsp`.
 * The full path is preserved in the link's href; only the visible label is
 * shortened so the Source column stays narrow and readable.
 */
function getFileName(filePath: string): string {
  return filePath.split("/").pop() || filePath;
}

function getPullRequestDiffLineLink(
  owner: string,
  repo: string,
  pullNumber: number,
  filePath: string,
  line: number,
): string {
  const normalizedPath = filePath.replaceAll("\\", "/").replace(/^\.?\//, "");
  const fileHash = createHash("sha256").update(normalizedPath).digest("hex");
  return `https://github.com/${owner}/${repo}/pull/${pullNumber}/files#diff-${fileHash}R${line}`;
}

function pluralize(count: number, singular: string, plural: string = `${singular}s`): string {
  return `${count} ${count === 1 ? singular : plural}`;
}

function getReportedSuppressions(
  report: TypeSpecSuppressionsReport,
): TypeSpecSuppressionsReport | TypeSpecCheckedSuppressions {
  return report.checkedSuppressions ?? report;
}

function getSuppressionApprovalIdentity(suppression: TypeSpecSuppressionRecord) {
  return {
    specPath: suppression.specPath,
    sourceKind: suppression.sourceKind,
    ruleName: suppression.ruleName,
    justification: suppression.justification,
    sourceFile: suppression.sourceFile,
    anchorPath: suppression.anchorPath,
  };
}

/**
 * Returns a stable representation of the suppression content that a reviewer approves.
 * Analysis revisions, line numbers, rule metadata, and report ordering are intentionally
 * excluded because they can change after merging the target branch without changing the
 * approval decision.
 */
export function getSuppressionApprovalFingerprint(report: TypeSpecSuppressionsReport): string {
  const reported = getReportedSuppressions(report);
  const approvalItems = [
    ...(reported.newSuppressions ?? []).map((suppression) => ({
      kind: "new",
      suppression: getSuppressionApprovalIdentity(suppression),
    })),
    ...(reported.changedSuppressions ?? []).map((change) => ({
      kind: "changed",
      before: getSuppressionApprovalIdentity(change.before),
      after: getSuppressionApprovalIdentity(change.after),
    })),
  ]
    .map((item) => JSON.stringify(item))
    .sort();

  return JSON.stringify({
    requiresApproval: Boolean(reported.requiresApproval),
    approvalItems,
  });
}

export function getSuppressionApprovalDigest(report: TypeSpecSuppressionsReport): string {
  return createHash("sha256").update(getSuppressionApprovalFingerprint(report)).digest("hex");
}

function renderRuleLabel(suppression: TypeSpecSuppressionRecord): string {
  const label = `<code>${escapeHtml(suppression.ruleName)}</code>`;
  const documentationUrl = suppression.ruleMetadata?.documentationUrl;
  return documentationUrl ? `<a href="${documentationUrl}">${label}</a>` : label;
}

function renderSourceLink(
  owner: string,
  repo: string,
  pullNumber: number,
  suppression: TypeSpecSuppressionRecord,
): string {
  const sourceLabel = `${getFileName(suppression.sourceFile)}#L${suppression.location.line}`;
  const sourceUrl = getPullRequestDiffLineLink(
    owner,
    repo,
    pullNumber,
    suppression.sourceFile,
    suppression.location.line,
  );
  return `<a href="${sourceUrl}">${escapeHtml(sourceLabel)}</a>`;
}

function renderRuleCell(suppression: TypeSpecSuppressionRecord): string {
  const ruleMetadata = suppression.ruleMetadata;
  const description = ruleMetadata?.description
    ? `<br/>${escapeHtml(ruleMetadata.description)}`
    : "";
  const guidance = ruleMetadata?.guidelineCodes?.length
    ? `<br/>Azure guidance: ${ruleMetadata.guidelineCodes
        .map((code) => `<code>${escapeHtml(code)}</code>`)
        .join(", ")}`
    : "";
  return `<strong>${renderRuleLabel(suppression)}</strong>${description}${guidance}`;
}

function renderJustificationValue(justification: string | undefined): string {
  if (!justification || !justification.trim()) {
    return "<strong>NO JUSTIFICATION PROVIDED, THIS IS A REQUIRED SUPPRESSION COMPONENT</strong>";
  }
  return escapeHtml(justification);
}

function renderNewSuppressionRow(
  owner: string,
  repo: string,
  pullNumber: number,
  suppression: TypeSpecSuppressionRecord,
  statusCell: string,
): string {
  return (
    `<tr><td align="center">${statusCell}</td>` +
    `<td>${renderRuleCell(suppression)}</td>` +
    `<td>${renderSourceLink(owner, repo, pullNumber, suppression)}</td>` +
    `<td>${renderJustificationValue(suppression.justification)}</td></tr>`
  );
}

function renderChangedSuppressionRow(
  owner: string,
  repo: string,
  pullNumber: number,
  change: TypeSpecSuppressionChange,
  statusCell: string,
): string {
  return (
    `<tr><td align="center">${statusCell}</td>` +
    `<td>${renderRuleCell(change.after)}</td>` +
    `<td>${renderSourceLink(owner, repo, pullNumber, change.after)}</td>` +
    `<td>${renderJustificationValue(change.before.justification)}</td>` +
    `<td>${renderJustificationValue(change.after.justification)}</td></tr>`
  );
}

/**
 * Renders the dedicated comment body from an already-parsed analyzer report.
 *
 * Returns `undefined` when no checked suppressions require review, in which case
 * no comment should be posted (or an existing comment should be resolved).
 */
export function renderSuppressionsCommentBody(
  report: TypeSpecSuppressionsReport,
  {
    owner,
    repo,
    pullNumber,
    isApproved,
    runUrl,
  }: { owner: string; repo: string; pullNumber: number; isApproved: boolean; runUrl?: string },
): string | undefined {
  const reported = getReportedSuppressions(report);
  if (!reported.requiresApproval) {
    return undefined;
  }

  const newSuppressions = reported.newSuppressions ?? [];
  const changedSuppressions = reported.changedSuppressions ?? [];

  const statusCell = isApproved ? "✅" : "❌";
  const approvalState = isApproved ? "✅ Approved" : "❌ Approval required";

  const totalCount = newSuppressions.length + changedSuppressions.length;

  const summaryParts = [approvalState, pluralize(totalCount, "suppression")];

  const sectionLines = [
    `## ${TYPESPEC_SUPPRESSIONS_SECTION_TITLE}`,
    "",
    `**Status:** ${summaryParts.join(" — ")}`,
    "",
    `This PR adds or updates the TypeSpec suppressions listed below. <strong>Suppressions are strongly discouraged</strong> — they bypass linter rules that protect API quality and consistency. Authors should avoid adding new suppressions and prefer fixing the underlying issue; reviewers should approve only when there is a clear, compelling justification and no reasonable alternative. Review each linked rule and source location, then apply <code>${TYPESPEC_SUPPRESSIONS_APPROVED_LABEL}</code> only if every justification is acceptable. The <strong>Status</strong> column shows ✅ once the label is applied and ❌ while approval is pending.`,
    "",
  ];

  const shownNew = newSuppressions.slice(0, MAX_SUPPRESSIONS_SHOWN);
  const shownChanged = changedSuppressions.slice(0, MAX_SUPPRESSIONS_SHOWN);
  const shownCount = shownNew.length + shownChanged.length;
  const hiddenCount = totalCount - shownCount;

  if (shownNew.length > 0) {
    sectionLines.push(
      `<strong>New suppressions (${newSuppressions.length})</strong>`,
      "",
      "<table>",
      "<thead><tr><th>Status</th><th>Rule</th><th>Source</th><th>Justification</th></tr></thead>",
      "<tbody>",
      ...shownNew.map((suppression) =>
        renderNewSuppressionRow(owner, repo, pullNumber, suppression, statusCell),
      ),
      "</tbody>",
      "</table>",
      "",
    );
  }

  if (shownChanged.length > 0) {
    sectionLines.push(
      `<strong>Changed suppressions (${changedSuppressions.length})</strong>`,
      "",
      "<table>",
      "<thead><tr><th>Status</th><th>Rule</th><th>Source</th><th>Previous justification</th><th>New justification</th></tr></thead>",
      "<tbody>",
      ...shownChanged.map((change) =>
        renderChangedSuppressionRow(owner, repo, pullNumber, change, statusCell),
      ),
      "</tbody>",
      "</table>",
      "",
    );
  }

  if (hiddenCount > 0 && runUrl) {
    sectionLines.push(
      `<em>Showing ${shownCount} of ${totalCount} suppressions. See the <a href="${runUrl}">full analysis log</a> for the complete list.</em>`,
      "",
    );
  }

  sectionLines.push(
    "",
    'For an overview of TypeSpec linting rules <a href="https://aka.ms/tsp-suppress/tsp-to-lintdiff">click here</a>.<br/>For a mapping from ARM lintdiff rules to corresponding TypeSpec linting rules <a href="https://aka.ms/tsp-suppress/lintdiff-to-tsp">click here</a>.',
    "",
    '💬 Have feedback on the TypeSpec suppression flow? <a href="https://aka.ms/tsp-suppress/feedback">Let us know</a>.',
  );
  return sectionLines.join("\n");
}

export async function shouldInvalidateSuppressionApproval(
  github: GitHub,
  core: Core,
  owner: string,
  repo: string,
  pullNumber: number,
  currentRun: WorkflowRunInfo,
  currentReport: TypeSpecSuppressionsReport,
): Promise<boolean> {
  const workflowRuns = await github.paginate(github.rest.actions.listWorkflowRunsForRepo, {
    owner,
    repo,
    event: "pull_request",
    branch: currentRun.head_branch ?? undefined,
    per_page: PER_PAGE_MAX,
  });

  const previousRuns = workflowRuns
    .filter(
      (run) =>
        run.id !== currentRun.id &&
        run.status === CheckStatus.COMPLETED &&
        run.head_branch === currentRun.head_branch &&
        (!currentRun.head_repository?.id ||
          !run.head_repository?.id ||
          run.head_repository.id === currentRun.head_repository.id) &&
        matchesSuppressionsWorkflow(run.name) &&
        (!run.pull_requests?.length ||
          run.pull_requests.some((pullRequest) => pullRequest.number === pullNumber)),
    )
    .sort(invert(byDate((run) => run.updated_at)));

  for (const previousRun of previousRuns) {
    try {
      const previousReport = await downloadSuppressionsReport(
        github,
        core,
        owner,
        repo,
        previousRun.id,
      );
      if (!previousReport) {
        continue;
      }
      const changed =
        getSuppressionApprovalFingerprint(previousReport) !==
        getSuppressionApprovalFingerprint(currentReport);
      core.info(
        `TypeSpec suppression approval content ${changed ? "changed" : "did not change"} between workflow runs ${previousRun.id} and ${currentRun.id}.`,
      );
      return changed;
    } catch (error) {
      core.warning(
        `Unable to compare TypeSpec suppression report from workflow run ${previousRun.id}: ${
          error instanceof Error ? error.message : String(error)
        }`,
      );
    }
  }

  core.info(
    `No previous TypeSpec suppression report was available for ${owner}/${repo}#${pullNumber}; invalidating approval.`,
  );
  return true;
}

/**
 * Reconciles the TypeSpec suppressions sticky comment, `typespec-suppressions-review-required`
 * label, and trusted digest-based stale-approval invalidation for `head_sha`.
 *
 * Uses the same latest-run selection as `set-status.ts`, tracks `run_attempt` in bot-owned
 * comment metadata so reruns are re-verified, skips artifact downloads on clean PRs and
 * steady-state runs, preserves pre-migration approvals on unrelated triggers, and isolates
 * label/comment write failures while failing closed on unverified or invalidated overrides.
 */
export async function reconcileTypeSpecSuppressions({
  github,
  core,
  owner,
  repo,
  issueNumber,
  workflowRuns,
  currentLabels,
  commentsCache,
  listRunArtifacts,
  context,
}: {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  issueNumber: number;
  workflowRuns: WorkflowRuns;
  currentLabels: readonly string[];
  commentsCache: IssueCommentsCache;
  listRunArtifacts: (runId: number) => Promise<ReadonlyArray<RunArtifactMetadata>>;
  context?: Pick<Context, "eventName" | "payload">;
}): Promise<{ labels: string[]; unverifiedOverride: boolean; errors: Error[] }> {
  const labels = [...currentLabels];
  const errors: Error[] = [];
  const hasApprovedLabel = labels.includes(TYPESPEC_SUPPRESSIONS_APPROVED_LABEL);
  const hasReviewRequiredLabel = labels.includes(TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL);
  const isSuppressionsWorkflowTrigger =
    context?.eventName === "workflow_run" &&
    matchesSuppressionsWorkflow(
      (context.payload as WebhookEvent<"workflow-run">).workflow_run?.name,
    );

  // Pick the latest run overall (matching set-status.ts) so an older completed run cannot
  // masquerade as the current head's analysis while a rerun is in progress or cancelled.
  const latestRun = workflowRuns
    .filter((run) => matchesSuppressionsWorkflow(run.name))
    .sort(invert(byDate((run) => run.updated_at || "1970")))[0];

  if (
    !latestRun ||
    latestRun.status !== CheckStatus.COMPLETED ||
    latestRun.conclusion === CheckConclusion.CANCELLED
  ) {
    const unverifiedOverride = hasApprovedLabel || isSuppressionsWorkflowTrigger;
    if (unverifiedOverride) {
      core.warning(
        `No completed non-cancelled TypeSpec Suppressions run is available for ${owner}/${repo}#${issueNumber}; failing closed on override approval.`,
      );
    }
    return { labels, unverifiedOverride, errors };
  }

  let existingCommentId: number | undefined;
  let existingCommentBody: string | undefined;
  try {
    const comments = await commentsCache.get();
    const botComments = comments.filter(
      (comment) => comment.user?.login === GITHUB_ACTIONS_BOT_LOGIN,
    );
    [existingCommentId, existingCommentBody] = parseExistingComments(
      botComments,
      TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER,
    );
  } catch (error) {
    const err = error instanceof Error ? error : new Error(String(error));
    core.error(`Failed to read existing TypeSpec suppressions comment: ${err.message}`);
    errors.push(err);
    return { labels, unverifiedOverride: hasApprovedLabel, errors };
  }

  // Clean PR fast path: analyzer succeeded and no suppression labels or prior bot comment exist.
  if (
    latestRun.conclusion === CheckConclusion.SUCCESS &&
    !hasApprovedLabel &&
    !hasReviewRequiredLabel &&
    existingCommentId === undefined
  ) {
    return { labels, unverifiedOverride: false, errors };
  }

  const currentAttempt = latestRun.run_attempt ?? 1;
  const priorState = parseSuppressionsStateMetadata(existingCommentBody);
  const alreadyUpToDate =
    priorState !== undefined &&
    priorState.runId === latestRun.id &&
    priorState.attempt === currentAttempt &&
    (priorState.resolved
      ? !hasReviewRequiredLabel
      : priorState.approved === hasApprovedLabel && hasReviewRequiredLabel);

  if (alreadyUpToDate) {
    core.info(
      `TypeSpec suppressions feedback already reconciled for run ${latestRun.id} attempt ${currentAttempt}; skipping artifact download.`,
    );
    return { labels, unverifiedOverride: false, errors };
  }

  let report: TypeSpecSuppressionsReport | undefined;
  try {
    report = await downloadSuppressionsReport(
      github,
      core,
      owner,
      repo,
      latestRun.id,
      listRunArtifacts,
    );
  } catch (error) {
    const err = error instanceof Error ? error : new Error(String(error));
    core.error(
      `Failed to load TypeSpec suppressions report for run ${latestRun.id}: ${err.message}`,
    );
    errors.push(err);
    return { labels, unverifiedOverride: true, errors };
  }

  if (!report) {
    core.warning(
      `TypeSpec suppressions report artifact unavailable for run ${latestRun.id}; failing closed on override approval.`,
    );
    return { labels, unverifiedOverride: true, errors };
  }

  const digest = getSuppressionApprovalDigest(report);
  const requiresApproval = Boolean(getReportedSuppressions(report).requiresApproval);

  let invalidateApproval = false;
  if (hasApprovedLabel) {
    if (priorState?.runId === latestRun.id && priorState.attempt === currentAttempt) {
      invalidateApproval = false;
    } else if (priorState?.digest) {
      invalidateApproval = priorState.digest !== digest;
      core.info(
        `TypeSpec suppression approval digest ${invalidateApproval ? "changed" : "did not change"} from previous bot state for run ${latestRun.id} attempt ${currentAttempt}.`,
      );
    } else if (isSuppressionsWorkflowTrigger) {
      // Pre-migration comments have no state metadata; only run the historical run-to-run
      // comparison on TypeSpec Suppressions' own workflow_run so unrelated events never revoke
      // existing approvals at cutover.
      invalidateApproval = await shouldInvalidateSuppressionApproval(
        github,
        core,
        owner,
        repo,
        issueNumber,
        latestRun,
        report,
      );
    }
  }

  let unverifiedOverride = false;
  if (invalidateApproval) {
    // Always fail closed on a known-stale approval even if removing the label fails.
    unverifiedOverride = true;
    try {
      core.info(
        `Removing ${TYPESPEC_SUPPRESSIONS_APPROVED_LABEL} label because the approval-relevant analysis changed on ${owner}/${repo}#${issueNumber}.`,
      );
      await removeLabelIfPresent(
        github,
        owner,
        repo,
        issueNumber,
        TYPESPEC_SUPPRESSIONS_APPROVED_LABEL,
      );
      const idx = labels.indexOf(TYPESPEC_SUPPRESSIONS_APPROVED_LABEL);
      if (idx !== -1) {
        labels.splice(idx, 1);
      }
      unverifiedOverride = false;
    } catch (error) {
      const err = error instanceof Error ? error : new Error(String(error));
      core.error(`Failed to remove stale ${TYPESPEC_SUPPRESSIONS_APPROVED_LABEL}: ${err.message}`);
      errors.push(err);
    }
  }

  if (requiresApproval && !hasReviewRequiredLabel) {
    try {
      await github.rest.issues.addLabels({
        owner,
        repo,
        issue_number: issueNumber,
        labels: [TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL],
      });
      labels.push(TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL);
    } catch (error) {
      const err = error instanceof Error ? error : new Error(String(error));
      core.error(`Failed to add ${TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL}: ${err.message}`);
      errors.push(err);
    }
  } else if (!requiresApproval && hasReviewRequiredLabel) {
    try {
      await removeLabelIfPresent(
        github,
        owner,
        repo,
        issueNumber,
        TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL,
      );
      const idx = labels.indexOf(TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL);
      if (idx !== -1) {
        labels.splice(idx, 1);
      }
    } catch (error) {
      const err = error instanceof Error ? error : new Error(String(error));
      core.error(`Failed to remove ${TYPESPEC_SUPPRESSIONS_REVIEW_REQUIRED_LABEL}: ${err.message}`);
      errors.push(err);
    }
  }

  const isApproved = hasApprovedLabel && !invalidateApproval;
  const runUrl =
    latestRun.html_url ?? `https://github.com/${owner}/${repo}/actions/runs/${latestRun.id}`;
  const stateMetadata = formatSuppressionsStateMetadata({
    runId: latestRun.id,
    attempt: currentAttempt,
    digest,
    approved: isApproved,
    resolved: !requiresApproval,
  });

  try {
    if (requiresApproval) {
      const renderedBody = renderSuppressionsCommentBody(report, {
        owner,
        repo,
        pullNumber: issueNumber,
        isApproved,
        runUrl,
      });
      if (renderedBody) {
        await commentOrUpdate(
          github,
          core,
          owner,
          repo,
          issueNumber,
          `${renderedBody}\n${stateMetadata}`,
          TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER,
          GITHUB_ACTIONS_BOT_LOGIN,
          { commentsCache },
        );
      }
    } else {
      await commentOrUpdate(
        github,
        core,
        owner,
        repo,
        issueNumber,
        `${TYPESPEC_SUPPRESSIONS_RESOLVED_COMMENT_BODY}\n${stateMetadata}`,
        TYPESPEC_SUPPRESSIONS_COMMENT_IDENTIFIER,
        GITHUB_ACTIONS_BOT_LOGIN,
        { commentsCache, onlyIfExists: true },
      );
    }
  } catch (error) {
    const err = error instanceof Error ? error : new Error(String(error));
    core.error(`Failed to update TypeSpec suppressions comment: ${err.message}`);
    errors.push(err);
  }

  return { labels, unverifiedOverride, errors };
}
