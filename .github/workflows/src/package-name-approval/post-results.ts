import { renderMarkdownDoc } from "@azure-tools/specs-shared/markdown";
import { unlink, writeFile } from "node:fs/promises";
import { join } from "node:path";
import { z } from "zod";
import { execFile } from "../../../shared/src/exec.ts";
import { PER_PAGE_MAX } from "../../../shared/src/github.ts";
import { commentOrUpdate, parseExistingComments } from "@azure-tools/github-core/comment";
import { extractInputs } from "@azure-tools/github-core/context";
import type { Core, GitHub, GitHubScriptArgs } from "@azure-tools/github-core/github";
import { loadApproversConfig } from "./approvers.ts";
import { buildApprovalResetComment } from "../label-policy-comments.ts";
import { ALLOWED_BOT_LOGINS } from "./policy.ts";
import { removeLabelIfPresent } from "@azure-tools/github-core/label";
import {
  FormatValidationResultSchema,
  ProjectNamespaceResultSchema,
  parseProjectReviewTables,
  projectReviewMarker,
  reviewProject,
  type ProjectNamespaceResult,
  type ReviewRow,
} from "./project-reviews.ts";

const REVIEW_COMMENT_AUTHOR = "github-actions[bot]";

const NamespaceResultsSchema = z
  .object({
    namespacesFound: z.record(z.string(), z.string()).default({}),
    namespaces: z.record(z.string(), z.string()).optional().default({}),
    allConfiguredPackageNames: z.record(z.string(), z.string()).optional().default({}),
    allConfiguredNamespaces: z.record(z.string(), z.string()).optional().default({}),
    formatResults: z.array(FormatValidationResultSchema).optional().default([]),
    isMgmt: z.boolean(),
    isDataPlane: z.boolean(),
    prNumber: z.number().int().positive(),
    action: z.string().optional(),
    schemaVersion: z.literal(2).optional(),
    typespecPath: z.string().min(1).nullable().optional(),
    projects: z.array(ProjectNamespaceResultSchema).min(2).optional(),
  })
  .superRefine((results, ctx) => {
    if (results.projects) {
      const paths = results.projects.map((project) => project.typespecPath);
      if (
        results.schemaVersion !== 2 ||
        new Set(paths).size !== paths.length ||
        results.projects.some(
          (project) =>
            project.isMgmt !== results.isMgmt ||
            project.isDataPlane !== results.isDataPlane ||
            project.isMgmt === project.isDataPlane ||
            Object.keys(project.namespacesFound).length === 0,
        )
      ) {
        ctx.addIssue({ code: "custom", message: "Invalid or mixed-plane package-name projects" });
      }
    } else if (results.schemaVersion === 2 || Object.keys(results.namespacesFound).length === 0) {
      ctx.addIssue({ code: "custom", message: "Package-name results contain no review proposals" });
    }
  });

async function downloadNamespaceResults(
  github: GitHub,
  core: Core,
  owner: string,
  repo: string,
  runId: number,
): Promise<z.infer<typeof NamespaceResultsSchema> | null> {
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
    return NamespaceResultsSchema.parse(JSON.parse(stdout));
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
 * Parse the package name review table from an existing bot comment.
 *
 * Extracts language, package name, and approval status from each row.
 * Table format: Language | Package Name | Namespace | Format | Status | Approvers
 * @param body - The full comment body.
 */
export function parseCommentTable(
  body: string,
): Map<string, { namespace: string; status: string }> {
  const results: Map<string, { namespace: string; status: string }> = new Map();
  // 6-column row: | language | `packageName` | `namespace` | format | status | approvers |
  const rowRegex = /\| (\w+)[^|]*\| `([^`]+)` \| [^|]+ \| [^|]+ \| ([^|]+) \|/g;
  let match;
  while ((match = rowRegex.exec(body)) !== null) {
    const lang = match[1];
    if (!results.has(lang)) {
      results.set(lang, {
        namespace: match[2],
        status: match[3].trim(),
      });
    }
  }
  return results;
}

/**
 * Whether the add-only "Mgmt" label should be cleared. post-results is its only writer,
 * so it goes stale when a push removes the management tspconfig. Label hygiene now that
 * authorization keys off resource-manager, not "Mgmt" (#46785). Mixed PRs (isMgmt) keep it.
 */
export function shouldRemoveStaleMgmtLabel(isMgmt: boolean, existingLabels: string[]): boolean {
  return !isMgmt && existingLabels.includes("Mgmt");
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

export function buildCommentBody({
  approversConfig,
  namespacesFound,
  namespaces,
  allConfiguredPackageNames,
  allConfiguredNamespaces,
  formatResults,
  isMgmt,
  baseRef,
  resetLanguages,
  preservedApprovals,
  allLanguages,
  projectPath,
  includeGuidance = true,
  showProjectHeading = true,
}: {
  approversConfig: import("./approvers.ts").ApproversConfig;
  namespacesFound: Record<string, string>;
  namespaces?: Record<string, string>;
  allConfiguredPackageNames?: Record<string, string>;
  allConfiguredNamespaces?: Record<string, string>;
  formatResults: z.infer<typeof FormatValidationResultSchema>[];
  isMgmt: boolean;
  baseRef: string;
  resetLanguages?: string[];
  preservedApprovals?: ReadonlyMap<string, ReviewRow>;
  allLanguages: string[];
  projectPath?: string;
  includeGuidance?: boolean;
  showProjectHeading?: boolean;
}) {
  const planeType = isMgmt ? "Management Plane" : "Data Plane";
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

    // Three states:
    // 1. Changed: show new name, pending approval
    // 2. Configured but unchanged: show existing name, no approval needed
    // 3. Not configured: show "(not yet configured)", pending approval
    let displayName;
    let displayNs;
    let status;

    if (isChanged) {
      displayName = `\`${changedName}\``;
      displayNs = `\`${namespaces?.[language] ?? "—"}\``;
      const preserved = preservedApprovals?.get(language);
      status = preserved?.status ?? "⏳ Pending";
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
    projectPath
      ? `${showProjectHeading ? `### Project: \`${projectPath}\`\n\n` : ""}${projectReviewMarker(projectPath)}`
      : "## Package Name Review Required",
    `**Plane:** ${planeType}`,
    reviewTable.join("\n"),
    formatErrors.length > 0
      ? [
          "> **⚠️ Format issues detected:**",
          ...formatErrors.map((error) => `> - **${error.language}:** ${error.error}`),
          ">",
          "> _Format validation does not block approval but should be reviewed._",
        ].join("\n")
      : undefined,
    includeGuidance ? approvalGuidance() : undefined,
    resetLanguages && resetLanguages.length > 0
      ? `> ⚠️ **Package name changed** -- approvals for ${resetLanguages.join(", ")} have been reset.`
      : undefined,
    includeGuidance
      ? [
          `_Approver list: [.github/protected-labels.yml](../blob/${baseRef}/.github/protected-labels.yml)_`,
          `_Process: [.github/workflows/src/package-name-approval/PACKAGE-NAME-REVIEW-PROCESS.md](../blob/${baseRef}/.github/workflows/src/package-name-approval/PACKAGE-NAME-REVIEW-PROCESS.md)_`,
          "_Package names extracted via tsp compile with typespec-metadata emitter_",
        ].join("\n")
      : undefined,
  ]);
}

function approvalGuidance(multipleProjects = false): string {
  return [
    "**How to approve:**",
    "- Per language: apply `package-name-<language>-approved` label",
    "- All at once: apply `package-name-approved-all` label (shortcut for mgmt plane)",
    ...(multipleProjects
      ? ["", "A language approval applies to that language in every project shown above."]
      : []),
    "",
    multipleProjects
      ? "Merge is blocked until every required language is approved for every project."
      : "Merge is blocked until all languages are approved.",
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
  const comments = await github.paginate(github.rest.issues.listComments, {
    owner,
    repo,
    issue_number: issueNumber,
    per_page: PER_PAGE_MAX,
  });
  const [, existingBody] = parseExistingComments(
    comments.filter((comment) => comment.user?.login === REVIEW_COMMENT_AUTHOR),
    "package-name-review-bot",
  );
  let previous = parseProjectReviewTables(existingBody ?? "");
  if (previous.size === 0 && projects.length === 1 && existingBody) {
    previous = parseProjectReviewTables(
      `${projectReviewMarker(projects[0].typespecPath)}\n${existingBody}`,
    );
  }
  const tier1 = projects[0].isMgmt
    ? (approversConfig.tier1?.["management-plane"] ?? [])
    : (approversConfig.tier1?.["data-plane"] ?? []);
  const reviews = projects.map((project) => ({
    project,
    ...reviewProject(project, tier1, previous.get(project.typespecPath)),
  }));
  const languages = new Set(reviews.flatMap((review) => review.languages));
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
  const sections = reviews.map((review) =>
    buildCommentBody({
      approversConfig,
      ...review.project,
      baseRef,
      allLanguages: review.languages,
      preservedApprovals: review.preservedApprovals,
      resetLanguages: review.resetLanguages,
      projectPath: review.project.typespecPath,
      includeGuidance: false,
      showProjectHeading: projects.length > 1,
    }),
  );
  const body = renderMarkdownDoc([
    "## Package Name Review Required",
    ...sections,
    `**Overall:** ${pending.size === 0 ? "✅ Approved" : "⏳ Pending"}`,
    approvalGuidance(projects.length > 1),
    `_Approver list: [.github/protected-labels.yml](../blob/${baseRef}/.github/protected-labels.yml)_`,
    `_Process: [.github/workflows/src/package-name-approval/PACKAGE-NAME-REVIEW-PROCESS.md](../blob/${baseRef}/.github/workflows/src/package-name-approval/PACKAGE-NAME-REVIEW-PROCESS.md)_`,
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
  const approversConfig = await loadApproversConfig();
  const results = await downloadNamespaceResults(github, core, owner, repo, run_id);

  if (!results) {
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
      const botComment = comments.find(
        (comment: { user?: { type?: string } | null; body?: string }) =>
          comment.user?.type === "Bot" &&
          (comment.body?.includes("<!-- package-name-review-bot -->") ?? false),
      );
      if (botComment) {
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

  const existingLabels: string[] = pr.labels.map((label: { name?: string }) => label.name ?? "");
  if (results.projects || results.typespecPath) {
    const projects = results.projects ?? [ProjectNamespaceResultSchema.parse(results)];
    await postProjectResults({
      github,
      core,
      owner,
      repo,
      issueNumber: issue_number,
      projects,
      existingLabels,
      approversConfig,
      baseRef: pr.base.ref,
    });
    return;
  }
  const languages = Object.keys(results.namespacesFound);

  const resetLanguages: string[] = [];

  const preservedApprovals: Map<string, { namespace: string; status: string }> = new Map();

  if (results.action === "synchronize") {
    // Fetch existing bot comment to compare package names per language
    const comments = await github.paginate(github.rest.issues.listComments, {
      owner,
      repo,
      issue_number,
      per_page: PER_PAGE_MAX,
    });
    const [, existingBody] = parseExistingComments(comments, "package-name-review-bot");

    const previousTable = existingBody
      ? parseCommentTable(existingBody)
      : new Map<string, { namespace: string; status: string }>();

    for (const language of languages) {
      const prev = previousTable.get(language);
      const newNs = results.namespacesFound[language];

      if (prev && prev.namespace !== newNs) {
        // Package name genuinely changed from a previously-recorded value
        const approvedLabel = `package-name-${language}-approved`;
        if (existingLabels.includes(approvedLabel)) {
          core.info(
            `Package name changed for ${language}: "${prev.namespace}" → "${newNs}", resetting approval`,
          );
          await removeLabelIfPresent(github, owner, repo, issue_number, approvedLabel);
          existingLabels.splice(existingLabels.indexOf(approvedLabel), 1);
          resetLanguages.push(language);
        }
      } else if (prev && prev.status && !prev.status.includes("Pending")) {
        // Package name unchanged and previously approved: preserve status
        core.info(`Package name unchanged for ${language}: "${newNs}", preserving approval`);
        preservedApprovals.set(language, prev);
      }
      // No previous entry (!prev) means first detection — treat as new pending (no reset).
      // This covers the "not yet configured" → "configured" transition: parseCommentTable
      // cannot parse rows without backtick-wrapped names, so prev will be undefined.
      // By design, adding a NEW language config does not cascade-reset other approvals —
      // only CHANGING an existing name triggers cross-language re-review.
    }

    // If any Tier 1 language name changed, reset ALL Tier 1 approvals for cross-language
    // re-review. This ensures architects re-confirm naming alignment across the board.
    // Note: resetLanguages.push(lang) below is safe — we iterate `tier1`, not `resetLanguages`.
    // After this loop, resetLanguages contains both originally-changed AND cascade-reset languages,
    // which buildCommentBody uses to display the reset warning.
    if (resetLanguages.length > 0) {
      const tier1 = results.isMgmt
        ? (approversConfig.tier1?.["management-plane"] ?? [])
        : (approversConfig.tier1?.["data-plane"] ?? []);
      for (const lang of tier1) {
        if (resetLanguages.includes(lang)) continue; // already reset above
        const approvedLabel = `package-name-${lang}-approved`;
        if (existingLabels.includes(approvedLabel)) {
          core.info(
            `Resetting ${lang} approval for cross-language re-review (${resetLanguages.join(", ")} changed)`,
          );
          await removeLabelIfPresent(github, owner, repo, issue_number, approvedLabel);
          existingLabels.splice(existingLabels.indexOf(approvedLabel), 1);
          resetLanguages.push(lang);
        }
      }
      for (const label of ["package-name-approved-all", "package-name-approved"]) {
        if (existingLabels.includes(label)) {
          await removeLabelIfPresent(github, owner, repo, issue_number, label);
          existingLabels.splice(existingLabels.indexOf(label), 1);
        }
      }
    }
  }

  if (languages.length === 0) {
    core.info("No package name changes detected");
    return;
  }

  // Use Tier 1 order first for consistent table rendering, then any extra detected languages
  const tier1 = results.isMgmt
    ? (approversConfig.tier1?.["management-plane"] ?? [])
    : (approversConfig.tier1?.["data-plane"] ?? []);
  const extraLanguages = languages.filter((l) => !tier1.includes(l));
  const allLanguages = [...tier1, ...extraLanguages];

  const labelsToAdd = new Set(["package-name-review-required"]);
  if (results.isMgmt) {
    labelsToAdd.add("Mgmt");
  }
  if (results.isDataPlane) {
    labelsToAdd.add("data-plane");
  }
  for (const language of allLanguages) {
    // Skip adding pending label if language is already approved
    const approvedLabel = `package-name-${language}-approved`;
    if (existingLabels.includes(approvedLabel)) continue;

    // All Tier 1 languages get pending — even configured-unchanged ones need to
    // re-confirm alignment when any other language's name changes.
    labelsToAdd.add(`package-name-${language}-pending`);
  }

  // Don't re-add package-name-review-required if all Tier 1 languages are already approved
  const allApproved =
    allLanguages.length > 0 &&
    allLanguages.every((lang) => existingLabels.includes(`package-name-${lang}-approved`));
  if (allApproved) {
    labelsToAdd.delete("package-name-review-required");
  }

  for (const label of labelsToAdd) {
    if (!existingLabels.includes(label)) {
      await github.rest.issues.addLabels({
        owner,
        repo,
        issue_number,
        labels: [label],
      });
    }
  }

  // Clear the stale add-only "Mgmt" label. See shouldRemoveStaleMgmtLabel (#46785).
  if (shouldRemoveStaleMgmtLabel(results.isMgmt, existingLabels)) {
    await removeLabelIfPresent(github, owner, repo, issue_number, "Mgmt");
  }

  const body = buildCommentBody({
    approversConfig,
    namespacesFound: results.namespacesFound,
    namespaces: results.namespaces,
    allConfiguredPackageNames: results.allConfiguredPackageNames,
    allConfiguredNamespaces: results.allConfiguredNamespaces,
    formatResults: results.formatResults,
    isMgmt: results.isMgmt,
    baseRef: pr.base.ref,
    resetLanguages,
    preservedApprovals,
    allLanguages,
  });

  await commentOrUpdate(github, core, owner, repo, issue_number, body, "package-name-review-bot");

  // Notify approvers whose sign-off was invalidated by the package name change (#46786).
  // The review table already shows the reset row, but updating that comment does not send
  // a notification, so post a distinct note (naturally de-duplicated: the approved label is
  // gone after the reset, so a later synchronize will not re-detect the same reset).
  if (resetLanguages.length > 0) {
    const approvers = await resolveResetApprovers(
      github,
      owner,
      repo,
      issue_number,
      resetLanguages,
    );
    await github.rest.issues.createComment({
      owner,
      repo,
      issue_number,
      body: buildApprovalResetComment({ resetLanguages, approvers }),
    });
  }
}
