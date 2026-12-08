import type { Core, GitHub, GitHubScriptArgs } from "@azure-tools/github-core/github";
import { getLatestCommitStatuses } from "@azure-tools/github-core/commit-statuses";
import { extractInputs } from "@azure-tools/github-core/context";
import { PER_PAGE_MAX } from "../../../shared/src/github.ts";
import { ANALYSIS_REQUIRED_MARKER, getReviewComment } from "./project-reviews.ts";

const STATUS_CONTEXT = "Package Name Approval";

type PackageNameStatus = {
  state: "success" | "pending";
  description: string;
};

type StatusTarget = {
  github: GitHub;
  owner: string;
  repo: string;
  headSha: string;
};

async function writeStatus({ github, owner, repo, headSha }: StatusTarget, status: PackageNameStatus) {
  await github.rest.repos.createCommitStatus({
    owner,
    repo,
    sha: headSha,
    ...status,
    context: STATUS_CONTEXT,
  });
}

/**
 * Verify package name approval status and report as a commit status on the PR.
 */
export default async function statusCheck({ github, context, core }: GitHubScriptArgs) {
  const { owner, repo, issue_number, head_sha } = await extractInputs(github, context, core);
  const { data: pr } = await github.rest.pulls.get({
    owner,
    repo,
    pull_number: issue_number,
  });
  const target = { github, owner, repo, headSha: pr.head.sha };

  if (context.eventName === "workflow_run") {
    if (pr.head.sha !== head_sha) {
      core.warning("Ignoring stale package-name analysis status");
      return;
    }
    const conclusion = (context.payload as { workflow_run?: { conclusion?: string } }).workflow_run
      ?.conclusion;
    if (conclusion !== "success") {
      core.warning(`Package-name analysis did not succeed (${conclusion}); keeping review pending`);
      await writeStatus(target, {
        state: "pending",
        description: "Package name analysis must succeed before approval",
      });
      return;
    }
  }

  await setPackageNameStatus({
    ...target,
    core,
    issueNumber: issue_number,
    labels: pr.labels.map((label: { name?: string }) => label.name ?? ""),
  });
}

function getLabelStatus(core: Core, labels: string[]): PackageNameStatus {
  if (!labels.includes("package-name-review-required")) {
    core.info("No package name review required, passing");
    return { state: "success", description: "No package name review required" };
  }

  const pendingLabels = labels.filter(
    (label) => label.startsWith("package-name-") && label.endsWith("-pending"),
  );
  if (pendingLabels.length > 0) {
    const pending = pendingLabels
      .map((l) => l.replace("package-name-", "").replace("-pending", ""))
      .join(", ");
    core.info(`Package name approval pending for: ${pending}`);
    return { state: "pending", description: `Pending: ${pending}` };
  }
  if (labels.includes("package-name-approved")) {
    core.info("All package names approved - merge allowed");
    return { state: "success", description: "All package names approved" };
  }
  core.warning("package-name-review-required is set but no pending or approved labels found");
  return { state: "pending", description: "Package name review in progress" };
}

/**
 * Report the "Package Name Approval" commit status derived from the PR's package-name labels.
 * Outdated or invalid analysis keeps the status pending regardless of labels.
 * With `updateExistingOnly`, only a status that already exists on the commit is corrected, so a
 * caller running before namespace detection cannot create the first status for a new head.
 */
export async function setPackageNameStatus({
  github,
  core,
  owner,
  repo,
  issueNumber,
  headSha,
  labels,
  updateExistingOnly = false,
}: StatusTarget & {
  core: Core;
  issueNumber: number;
  labels: string[];
  updateExistingOnly?: boolean;
}) {
  const statuses = await getLatestCommitStatuses(github, owner, repo, headSha);
  const currentStatus = statuses.find((item) => item.context === STATUS_CONTEXT);
  if (!currentStatus && updateExistingOnly) {
    core.info(`No ${STATUS_CONTEXT} status on ${headSha} yet; namespace detection will set it.`);
    return;
  }

  const comments = await github.paginate(github.rest.issues.listComments, {
    owner,
    repo,
    issue_number: issueNumber,
    per_page: PER_PAGE_MAX,
  });
  const { body } = getReviewComment(comments);
  let status: PackageNameStatus;
  if (body?.split("\n").includes(ANALYSIS_REQUIRED_MARKER)) {
    core.warning("Fresh package-name analysis is required; labels cannot approve outdated results");
    status = {
      state: "pending",
      description: "Package-name results invalid or outdated; update branch from main",
    };
  } else {
    status = getLabelStatus(core, labels);
  }

  if (currentStatus?.state === status.state && currentStatus.description === status.description) {
    core.info(`${STATUS_CONTEXT} status is already ${status.state}: ${status.description}`);
    return;
  }
  await writeStatus({ github, owner, repo, headSha }, status);
}