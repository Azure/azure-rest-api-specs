import { renderMarkdownDoc } from "@azure-tools/specs-shared/markdown";
import type { z } from "zod";
import { CheckConclusion, CheckStatus, PER_PAGE_MAX } from "../../../shared/src/github.ts";
import {
  readResponseBytesWithLimit,
  type RunArtifactMetadata,
} from "@azure-tools/github-core/artifacts";
import { commentOrUpdate, type IssueCommentsCache } from "@azure-tools/github-core/comment";
import type { Core, GitHub, WorkflowRuns } from "@azure-tools/github-core/github";
import { loadApproversConfig } from "./approvers.ts";
import { buildApprovalResetComment } from "../label-policy-comments.ts";
import { ALLOWED_BOT_LOGINS } from "./policy.ts";
import { removeLabelIfPresent } from "@azure-tools/github-core/label";
import { findLatestWorkflowRun } from "../set-status.ts";
import {
  FormatValidationResultSchema,
  PackageNameResultsSchema,
  ANALYSIS_REQUIRED_MARKER,
  REVIEW_COMMENT_AUTHOR,
  getReviewComment,
  parseProjectReviewTables,
  projectReviewMarker,
  reviewProject,
  type ProjectNamespaceResult,
  type ReviewRow,
} from "./project-reviews.ts";

export const PACKAGE_NAME_ANALYSIS_WORKFLOW_NAME = "Package Name Approval - Analyze Code";
export const PACKAGE_NAME_RESULTS_ARTIFACT_NAME = "package-name-results.json";
// Zipped artifact uploaded by analyzer runs that predate single-file results.
const LEGACY_RESULTS_ARTIFACT_NAME = "package-name-results";
const MAX_RESULTS_BYTES = 4 * 1024 * 1024;
const MAX_RESULTS_LOOKUPS = 10;

/** Whether this head has usable analysis: complete, failed, or not (yet) available. */
export type PackageNameAnalysis = "complete" | "failed" | "unavailable";

type AnalysisRun = WorkflowRuns[number];

/** Records which analyzer run attempt the review comment reflects, so it is applied once. */
function analysisRunMarker(run: AnalysisRun): string {
  return `<!-- package-name-analysis-run:${run.id}:${run.run_attempt ?? 1} -->`;
}

type PackageNameResultsDownload =
  | { kind: "outdated"; reason: string }
  | { kind: "results"; text: string };

/**
 * Download the single-file results artifact uploaded by this run attempt. Artifacts from earlier
 * attempts of the same run are ignored. Legacy or expired results are reported as outdated, so
 * they are never mistaken for an analysis that found no package-name changes.
 */
async function downloadPackageNameResults(
  github: GitHub,
  owner: string,
  repo: string,
  run: AnalysisRun,
  listRunArtifacts: (runId: number) => Promise<ReadonlyArray<RunArtifactMetadata>>,
): Promise<PackageNameResultsDownload> {
  const startedAt = Date.parse(run.run_started_at ?? "");
  const artifact = (await listRunArtifacts(run.id))
    .filter(
      (item) =>
        (item.name === PACKAGE_NAME_RESULTS_ARTIFACT_NAME ||
          item.name === LEGACY_RESULTS_ARTIFACT_NAME) &&
        (Number.isNaN(startedAt) || Date.parse(item.created_at ?? "") >= startedAt),
    )
    .sort((left, right) => (right.id ?? 0) - (left.id ?? 0))[0];
  if (!artifact?.id) {
    return { kind: "outdated", reason: "results artifact is missing for the current run attempt" };
  }
  if (artifact.name === LEGACY_RESULTS_ARTIFACT_NAME) {
    return { kind: "outdated", reason: "results use the legacy artifact format" };
  }
  if (artifact.expired) {
    return { kind: "outdated", reason: `results artifact ${artifact.id} has expired` };
  }
  if ((artifact.size_in_bytes ?? 0) > MAX_RESULTS_BYTES) {
    throw new Error(
      `Package-name results artifact ${artifact.id} exceeds ${MAX_RESULTS_BYTES} bytes`,
    );
  }

  const download = await github.rest.actions.downloadArtifact({
    owner,
    repo,
    artifact_id: artifact.id,
    // The REST API uses "zip" even for single-file (archive: false) artifacts.
    archive_format: "zip",
    request: { parseSuccessResponseBody: false },
  });
  const data: unknown = download.data;
  const bytes =
    data instanceof ReadableStream
      ? await readResponseBytesWithLimit(new Response(data), MAX_RESULTS_BYTES)
      : data instanceof ArrayBuffer || data instanceof Uint8Array
        ? new Uint8Array(data)
        : undefined;
  if (!bytes || bytes.byteLength > MAX_RESULTS_BYTES) {
    throw new Error(`Unexpected or oversized download for artifact ${artifact.id}`);
  }
  return { kind: "results", text: new TextDecoder("utf-8", { fatal: true }).decode(bytes) };
}

export function getApprovers(
  approversConfig: import("./approvers.ts").ApproversConfig,
  isMgmt: boolean,
  language: string,
): string[] | "unprotected" {
  if (isMgmt) {
    if (approversConfig.unprotected?.["management-plane"]?.includes(language)) {
      return "unprotected";
    }
    const mgmtApprovers = approversConfig["management-plane"]?.all;
    if (mgmtApprovers) {
      return mgmtApprovers;
    }
  }

  if (approversConfig.unprotected?.["data-plane"]?.includes(language)) {
    return "unprotected";
  }

  const approvers = approversConfig["data-plane"]?.[language];
  if (!approvers) {
    throw new Error(
      `No approvers configured for language "${language}" in .github/protected-labels.yml`,
    );
  }
  return approvers;
}

/**
 * Resolve who applied each reset language's approval label so the reset notice can
 * @-mention them (#46786). Reads the structured label timeline (issue events) rather than
 * scraping the rendered review comment: the "labeled" event carries the actor directly, so
 * there is no dependency on the comment's markdown formatting. Trusted bots are excluded (a
 * label re-applied by automation is not a person to ping), and only the latest approver of
 * each label is kept (a name can be approved, reset, then re-approved by someone else).
 */
export async function resolveResetApprovers(
  github: GitHub,
  owner: string,
  repo: string,
  issueNumber: number,
  resetLanguages: string[],
): Promise<string[]> {
  if (resetLanguages.length === 0) return [];

  const approvedLabels = new Set(resetLanguages.map((lang) => `package-name-${lang}-approved`));
  const events = await github.paginate(github.rest.issues.listEvents, {
    owner,
    repo,
    issue_number: issueNumber,
    per_page: PER_PAGE_MAX,
  });

  // Events are returned in chronological order, so a later "labeled" event overwrites an
  // earlier one for the same label, leaving the most recent approver per label.
  const latestApproverByLabel = new Map<string, string>();
  for (const event of events) {
    if (event.event !== "labeled" || !("label" in event)) continue;
    const labelName = event.label?.name;
    const login = event.actor?.login;
    if (
      labelName &&
      approvedLabels.has(labelName) &&
      login &&
      !ALLOWED_BOT_LOGINS.includes(login)
    ) {
      latestApproverByLabel.set(labelName, login);
    }
  }

  return [...new Set(latestApproverByLabel.values())];
}

export function buildProjectReviewSection({
  approversConfig,
  namespacesFound,
  namespaces,
  allConfiguredPackageNames,
  allConfiguredNamespaces,
  formatResults,
  isMgmt,
  resetLanguages,
  preservedApprovals,
  allLanguages,
  projectPath,
  showProjectHeading = true,
}: {
  approversConfig: import("./approvers.ts").ApproversConfig;
  namespacesFound: Record<string, string>;
  namespaces?: Record<string, string>;
  allConfiguredPackageNames?: Record<string, string>;
  allConfiguredNamespaces?: Record<string, string>;
  formatResults: z.infer<typeof FormatValidationResultSchema>[];
  isMgmt: boolean;
  resetLanguages?: string[];
  preservedApprovals?: ReadonlyMap<string, ReviewRow>;
  allLanguages: string[];
  projectPath: string;
  showProjectHeading?: boolean;
}) {
  const reviewTable = [
    "| Language | Package Name | Namespace | Format | Status | Approvers |",
    "|----------|--------------|-----------|--------|--------|----------|",
  ];

  const formatMap: Map<string, z.infer<typeof FormatValidationResultSchema>> = new Map();
  for (const r of formatResults) {
    formatMap.set(r.language, r);
  }

  for (const language of allLanguages) {
    const changedName = namespacesFound[language];
    const configuredName = allConfiguredPackageNames?.[language];
    const isChanged = changedName !== undefined;
    const isConfigured = configuredName !== undefined;

    let displayName;
    let displayNs;
    let status;

    if (isChanged) {
      displayName = `\`${changedName}\``;
      displayNs = `\`${namespaces?.[language] ?? "—"}\``;
      status = "⏳ Pending";
    } else if (isConfigured) {
      displayName = `\`${configuredName}\``;
      displayNs = `\`${allConfiguredNamespaces?.[language] ?? "—"}\``;
      status = "⏳ Pending _(unchanged)_";
    } else {
      displayName = "_(not yet configured)_";
      displayNs = "—";
      status = "⏳ Pending";
    }
    status = preservedApprovals?.get(language)?.status ?? status;

    const formatResult = formatMap.get(language);
    const formatStatus = !isChanged
      ? "—"
      : !formatResult
        ? "—"
        : formatResult.valid
          ? "✅"
          : "⚠️ Invalid";
    const approversCell = getApprovers(approversConfig, isMgmt, language);
    const approversText =
      approversCell === "unprotected" ? "_anyone_" : approversCell.map((a) => `@${a}`).join(", ");
    reviewTable.push(
      `| ${language} | ${displayName} | ${displayNs} | ${formatStatus} | ${status} | ${approversText} |`,
    );
  }

  const formatErrors = formatResults.filter((result) => !result.valid);
  return renderMarkdownDoc([
    `${showProjectHeading ? `### Project: \`${projectPath}\`\n\n` : ""}${projectReviewMarker(projectPath)}`,
    reviewTable.join("\n"),
    formatErrors.length > 0
      ? [
          "> **⚠️ Format issues detected:**",
          ...formatErrors.map((error) => `> - **${error.language}:** ${error.error}`),
          ">",
          "> _Format validation does not block approval but should be reviewed._",
        ].join("\n")
      : undefined,
    approvalResetWarning(resetLanguages),
  ]);
}

function approvalResetWarning(languages: string[] = []): string | undefined {
  return languages.length > 0
    ? `> ⚠️ **Package name changed** -- approvals for ${languages.join(", ")} have been reset.`
    : undefined;
}

function approvalGuidance(): string {
  return [
    "**How to approve:**",
    "- Per language: apply `package-name-<language>-approved` label",
    "- All at once: apply `package-name-approved-all` label (shortcut for mgmt plane)",
    "",
    "Merge is blocked until all languages are approved.",
  ].join("\n");
}

async function postProjectResults({
  github,
  core,
  owner,
  repo,
  issueNumber,
  projects,
  existingLabels,
  approversConfig,
  baseRef,
  commentsCache,
  existingBody,
  runMarker,
}: {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  issueNumber: number;
  projects: ProjectNamespaceResult[];
  existingLabels: string[];
  approversConfig: import("./approvers.ts").ApproversConfig;
  baseRef: string;
  commentsCache: IssueCommentsCache;
  existingBody: string | undefined;
  runMarker: string;
}): Promise<void> {
  const previous = parseProjectReviewTables(existingBody ?? "");
  if (previous.size === 0 && existingBody) {
    core.info("Previous review has no project identifiers; requiring fresh project approvals");
  }
  const tier1 = projects[0].isMgmt
    ? (approversConfig.tier1?.["management-plane"] ?? [])
    : (approversConfig.tier1?.["data-plane"] ?? []);
  const reviews = projects.map((project) => ({
    project,
    ...reviewProject(project, tier1, previous.get(project.typespecPath)),
  }));
  const languages = new Set(reviews.flatMap((review) => review.languages));
  // Labels summarize all tables; one pending project keeps that language pending PR-wide.
  const pending = new Set(reviews.flatMap((review) => review.pendingLanguages));
  const resets = [...new Set(reviews.flatMap((review) => review.resetLanguages))];
  const labelsToAdd = new Set<string>();
  const labelsToRemove = new Set<string>();
  for (const language of languages) {
    const approved = `package-name-${language}-approved`;
    const pendingLabel = `package-name-${language}-pending`;
    labelsToAdd.add(pending.has(language) ? pendingLabel : approved);
    labelsToRemove.add(pending.has(language) ? approved : pendingLabel);
  }
  for (const label of existingLabels) {
    const language = /^package-name-(\w+)-(?:pending|approved)$/.exec(label)?.[1];
    if (language && !languages.has(language)) labelsToRemove.add(label);
  }
  if (pending.size > 0) {
    labelsToAdd.add("package-name-review-required");
    labelsToRemove.add("package-name-approved");
    labelsToRemove.add("package-name-approved-all");
  } else {
    labelsToAdd.add("package-name-approved");
    labelsToRemove.add("package-name-review-required");
  }
  if (projects[0].isMgmt) labelsToAdd.add("Mgmt");
  else {
    labelsToAdd.add("data-plane");
    if (existingLabels.includes("Mgmt")) labelsToRemove.add("Mgmt");
  }
  const multipleProjects = projects.length > 1;
  const sections = reviews.map((review) =>
    buildProjectReviewSection({
      approversConfig,
      ...review.project,
      allLanguages: review.languages,
      preservedApprovals: review.preservedApprovals,
      resetLanguages: multipleProjects ? review.resetLanguages : undefined,
      projectPath: review.project.typespecPath,
      showProjectHeading: multipleProjects,
    }),
  );
  const body = renderMarkdownDoc([
    "## Package Name Review Required",
    `**Plane:** ${projects[0].isMgmt ? "Management Plane" : "Data Plane"}`,
    ...sections,
    approvalGuidance(),
    multipleProjects ? undefined : approvalResetWarning(reviews[0].resetLanguages),
    [
      `_Approver list: [.github/protected-labels.yml](../blob/${baseRef}/.github/protected-labels.yml)_`,
      `_Process: [.github/workflows/src/package-name-approval/PACKAGE-NAME-REVIEW-PROCESS.md](../blob/${baseRef}/.github/workflows/src/package-name-approval/PACKAGE-NAME-REVIEW-PROCESS.md)_`,
      "_Package names extracted via tsp compile with typespec-metadata emitter_",
    ].join("\n"),
    runMarker,
  ]);
  // Resolve reset actors before removing the labels that identify their approvals.
  const approvers = await resolveResetApprovers(github, owner, repo, issueNumber, resets);
  for (const label of labelsToAdd) {
    if (!existingLabels.includes(label)) {
      await github.rest.issues.addLabels({
        owner,
        repo,
        issue_number: issueNumber,
        labels: [label],
      });
    }
  }
  for (const label of labelsToRemove) {
    if (existingLabels.includes(label)) {
      await removeLabelIfPresent(github, owner, repo, issueNumber, label);
    }
  }
  await commentOrUpdate(
    github,
    core,
    owner,
    repo,
    issueNumber,
    body,
    "package-name-review-bot",
    REVIEW_COMMENT_AUTHOR,
    { commentsCache },
  );
  if (resets.length > 0) {
    await github.rest.issues.createComment({
      owner,
      repo,
      issue_number: issueNumber,
      body: buildApprovalResetComment({ resetLanguages: resets, approvers }),
    });
  }
}

/**
 * Applies this PR's latest package-name analysis for `headSha` to the review comment and labels.
 * Each analyzer run attempt is applied once; later Summarize Checks runs on the same head reuse
 * the recorded result. The caller publishes the commit status from the returned state.
 */
export async function reconcilePackageNameAnalysis({
  github,
  core,
  owner,
  repo,
  issueNumber,
  baseRef,
  currentLabels,
  workflowRuns,
  commentsCache,
  listRunArtifacts,
}: {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  issueNumber: number;
  baseRef: string;
  currentLabels: string[];
  workflowRuns: WorkflowRuns;
  commentsCache: IssueCommentsCache;
  listRunArtifacts: (runId: number) => Promise<ReadonlyArray<RunArtifactMetadata>>;
}): Promise<{ analysis: PackageNameAnalysis; changed: boolean }> {
  let candidates = workflowRuns.filter(
    (run) =>
      !run.pull_requests?.length || run.pull_requests.some((pr) => pr.number === issueNumber),
  );
  let lookups = 0;
  while (true) {
    const run = findLatestWorkflowRun(candidates, PACKAGE_NAME_ANALYSIS_WORKFLOW_NAME);
    if (!run || run.status !== CheckStatus.COMPLETED) {
      return { analysis: "unavailable", changed: false };
    }
    if (run.conclusion !== CheckConclusion.SUCCESS) {
      core.warning(`Package-name analysis run ${run.id} concluded with "${run.conclusion}"`);
      return { analysis: "failed", changed: false };
    }

    const runMarker = analysisRunMarker(run);
    const review = getReviewComment(await commentsCache.get());
    if (review.body?.split("\n").includes(runMarker)) {
      return { analysis: "complete", changed: false };
    }

    if (++lookups > MAX_RESULTS_LOOKUPS) {
      throw new Error(
        `Package-name analysis lookup exceeded ${MAX_RESULTS_LOOKUPS} artifacts; rerun analysis for PR #${issueNumber}`,
      );
    }
    const download = await downloadPackageNameResults(github, owner, repo, run, listRunArtifacts);
    let results: z.infer<typeof PackageNameResultsSchema>;
    try {
      if (download.kind === "outdated") throw new Error(download.reason);
      results = PackageNameResultsSchema.parse(JSON.parse(download.text));
    } catch (error) {
      // Old flat artifacts may have lost projects through name overwrites; do not infer them.
      // Persist the block in the review comment until current-head analysis replaces it.
      core.warning(
        `Invalid or outdated package-name results in run ${run.id}: ${error instanceof Error ? error.message : String(error)}`,
      );
      await commentOrUpdate(
        github,
        core,
        owner,
        repo,
        issueNumber,
        renderMarkdownDoc([
          "## Package Name Review Required",
          "Package-name analysis is invalid or outdated. Update the PR branch from main to run fresh analysis before approving package names.",
          ANALYSIS_REQUIRED_MARKER,
          runMarker,
        ]),
        "package-name-review-bot",
        REVIEW_COMMENT_AUTHOR,
        { commentsCache },
      );
      if (!currentLabels.includes("package-name-review-required")) {
        await github.rest.issues.addLabels({
          owner,
          repo,
          issue_number: issueNumber,
          labels: ["package-name-review-required"],
        });
      }
      return { analysis: "complete", changed: true };
    }
    if (results.prNumber !== issueNumber) {
      core.warning(`Package-name analysis run ${run.id} belongs to PR #${results.prNumber}`);
      // A sole GitHub association contradicting the artifact must not revive an older success.
      if (run.pull_requests?.length === 1) return { analysis: "unavailable", changed: false };
      // Fork runs can lack PR associations. Their artifact identifies which PR to skip.
      candidates = candidates.filter((candidate) => candidate.id !== run.id);
      continue;
    }

    if (results.projects.length === 0) {
      const staleLabels = currentLabels.filter((name) => name.startsWith("package-name-"));
      if (staleLabels.length === 0 && review.id === undefined) {
        return { analysis: "complete", changed: false };
      }
      core.info("Cleaning up stale package-name review (verified no package-name changes)");
      for (const label of staleLabels) {
        await removeLabelIfPresent(github, owner, repo, issueNumber, label);
      }
      // The add-only "Mgmt" label is only reconciled from results (#46785).
      await removeLabelIfPresent(github, owner, repo, issueNumber, "Mgmt");
      if (review.id !== undefined) {
        await github.rest.issues.deleteComment({ owner, repo, comment_id: review.id });
        commentsCache.recordDeleted(review.id);
      }
      return { analysis: "complete", changed: true };
    }

    await postProjectResults({
      github,
      core,
      owner,
      repo,
      issueNumber,
      projects: results.projects,
      existingLabels: currentLabels,
      approversConfig: await loadApproversConfig(),
      baseRef,
      commentsCache,
      existingBody: review.body,
      runMarker,
    });
    return { analysis: "complete", changed: true };
  }
}
