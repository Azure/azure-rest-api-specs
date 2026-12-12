import { renderMarkdownDoc } from "@azure-tools/specs-shared/markdown";
import { unlink, writeFile } from "node:fs/promises";
import { join } from "node:path";
import type { z } from "zod";
import { execFile } from "../../../shared/src/exec.ts";
import { PER_PAGE_MAX } from "../../../shared/src/github.ts";
import { commentOrUpdate, createIssueCommentsCache } from "@azure-tools/github-core/comment";
import { extractInputs } from "@azure-tools/github-core/context";
import type { Core, GitHub, GitHubScriptArgs } from "@azure-tools/github-core/github";
import { loadApproversConfig } from "./approvers.ts";
import { buildApprovalResetComment } from "../label-policy-comments.ts";
import { ALLOWED_BOT_LOGINS } from "./policy.ts";
import { removeLabelIfPresent } from "@azure-tools/github-core/label";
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

async function downloadNamespaceResults(
  github: GitHub,
  core: Core,
  owner: string,
  repo: string,
  runId: number,
): Promise<string | null> {
  const artifacts = await github.paginate(github.rest.actions.listWorkflowRunArtifacts, {
    owner,
    repo,
    run_id: runId,
    name: "package-name-results",
    per_page: PER_PAGE_MAX,
  });

  const artifact = artifacts.sort((left, right) => {
    const leftTime = new Date(left.updated_at ?? 0).getTime();
    const rightTime = new Date(right.updated_at ?? 0).getTime();
    return rightTime - leftTime;
  })[0];

  if (!artifact) {
    core.info(
      `No package-name-results artifact found for run ${runId} (PR likely has no tspconfig changes)`,
    );
    return null;
  }

  const download = await github.rest.actions.downloadArtifact({
    owner,
    repo,
    artifact_id: artifact.id,
    archive_format: "zip",
  });

  const runnerTemp = process.env.RUNNER_TEMP;
  if (!runnerTemp) {
    throw new Error("RUNNER_TEMP environment variable is required");
  }
  const zipPath = join(runnerTemp, `package-name-results-${runId}.zip`);
  const zipBuffer = Buffer.from(new Uint8Array(download.data as ArrayBuffer));
  await writeFile(zipPath, zipBuffer);

  try {
    const { stdout } = await execFile("unzip", ["-p", zipPath, "package-name-results.json"]);
    return stdout;
  } finally {
    await unlink(zipPath).catch(() => undefined);
  }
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
}): Promise<void> {
  const commentsCache = createIssueCommentsCache(github, owner, repo, issueNumber);
  const { body: existingBody } = getReviewComment(await commentsCache.get());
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

export default async function postResults({ github, context, core }: GitHubScriptArgs) {
  const { owner, repo, issue_number, run_id, head_sha } = await extractInputs(
    github,
    context,
    core,
  );
  const artifact = await downloadNamespaceResults(github, core, owner, repo, run_id);

  if (artifact === null) {
    core.info("No package name results to process");

    // Only clean up labels if the code workflow completed successfully (meaning no package
    // name changes were found). A missing artifact from a failed workflow run does NOT mean
    // config was reverted — it could be a compilation or detection failure.
    // The conclusion is available directly from the workflow_run event payload.
    const workflowConclusion = (
      context.payload as {
        workflow_run?: {
          conclusion?: string;
        };
      }
    ).workflow_run?.conclusion;
    if (workflowConclusion !== "success") {
      core.info(
        `Code workflow run ${run_id} concluded with "${workflowConclusion}", skipping cleanup`,
      );
      return;
    }

    // Clean up if package-name labels were previously applied but config was reverted.
    // Without this, removing package name entries from tspconfig leaves stale pending
    // labels and a blocking status check.
    const { data: pr } = await github.rest.pulls.get({
      owner,
      repo,
      pull_number: issue_number,
    });
    if (pr.head.sha !== head_sha) {
      core.warning(`Ignoring stale package-name results from run ${run_id}`);
      return;
    }
    const existingLabels = pr.labels.map((label: { name?: string }) => label.name ?? "");

    if (existingLabels.includes("package-name-review-required")) {
      core.info("Cleaning up stale package-name labels (config was reverted)");
      const packageNameLabels = existingLabels.filter((l) => l.startsWith("package-name-"));
      for (const label of packageNameLabels) {
        await removeLabelIfPresent(github, owner, repo, issue_number, label);
      }
      // The tspconfig was removed, so this is no longer a package PR. Clear the stale
      // add-only "Mgmt" label here too, since the results-based reconcile below is
      // skipped on the no-artifact path (#46785).
      await removeLabelIfPresent(github, owner, repo, issue_number, "Mgmt");

      // Update status check to success
      await github.rest.repos.createCommitStatus({
        owner,
        repo,
        sha: pr.head.sha,
        state: "success",
        context: "Package Name Approval",
        description: "No package name review required (config reverted)",
      });

      // Delete the bot comment — configuration was reverted, table is no longer relevant
      const comments = await github.paginate(github.rest.issues.listComments, {
        owner,
        repo,
        issue_number,
        per_page: PER_PAGE_MAX,
      });
      const botComment = getReviewComment(comments);
      if (botComment.id !== undefined) {
        await github.rest.issues.deleteComment({ owner, repo, comment_id: botComment.id });
      }
    }
    return;
  }

  const { data: pr } = await github.rest.pulls.get({
    owner,
    repo,
    pull_number: issue_number,
  });
  if (pr.head.sha !== head_sha) {
    core.warning(`Ignoring stale package-name results from run ${run_id}`);
    return;
  }

  let results: z.infer<typeof PackageNameResultsSchema>;
  try {
    results = PackageNameResultsSchema.parse(JSON.parse(artifact));
    if (results.prNumber !== issue_number) {
      throw new Error("Package-name results belong to a different pull request");
    }
  } catch (error) {
    // Old flat artifacts may have lost projects through name overwrites; do not infer them.
    // Keep approval blocked until analysis with the current producer supplies project identity.
    await github.rest.repos.createCommitStatus({
      owner,
      repo,
      sha: head_sha,
      state: "pending",
      context: "Package Name Approval",
      description: "Package-name results invalid or outdated; update branch from main",
    });
    // A commit status alone can be overwritten by later label events. Persist the block
    // in the review comment until current-head analysis replaces it or confirms a revert.
    await commentOrUpdate(
      github,
      core,
      owner,
      repo,
      issue_number,
      renderMarkdownDoc([
        "## Package Name Review Required",
        "Package-name analysis is invalid or outdated. Update the PR branch from main to run fresh analysis before approving package names.",
        ANALYSIS_REQUIRED_MARKER,
      ]),
      "package-name-review-bot",
      REVIEW_COMMENT_AUTHOR,
    );
    if (!pr.labels.some((label) => label.name === "package-name-review-required")) {
      await github.rest.issues.addLabels({
        owner,
        repo,
        issue_number,
        labels: ["package-name-review-required"],
      });
    }
    throw new Error(
      "Invalid or outdated package-name results. Update the PR branch from main to run fresh package-name analysis.",
      { cause: error },
    );
  }

  const approversConfig = await loadApproversConfig();
  await postProjectResults({
    github,
    core,
    owner,
    repo,
    issueNumber: issue_number,
    projects: results.projects,
    existingLabels: pr.labels.map((label: { name?: string }) => label.name ?? ""),
    approversConfig,
    baseRef: pr.base.ref,
  });
}
