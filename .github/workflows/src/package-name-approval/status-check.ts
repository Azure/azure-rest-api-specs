import type { Core, GitHub } from "@azure-tools/github-core/github";
import { getLatestCommitStatuses } from "@azure-tools/github-core/commit-statuses";
import { PER_PAGE_MAX } from "../../../shared/src/github.ts";
import type { PackageNameAnalysis } from "./post-results.ts";
import { ANALYSIS_REQUIRED_MARKER, getReviewComment } from "./project-reviews.ts";

const STATUS_CONTEXT = "Package Name Approval";

type PackageNameStatus = {
  state: "success" | "pending";
  description: string;
};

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

async function getStatus({
  github,
  core,
  owner,
  repo,
  issueNumber,
  labels,
  analysis,
}: {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  issueNumber: number;
  labels: string[];
  analysis: PackageNameAnalysis;
}): Promise<PackageNameStatus> {
  if (analysis === "failed") {
    return { state: "pending", description: "Package name analysis must succeed before approval" };
  }
  const comments = await github.paginate(github.rest.issues.listComments, {
    owner,
    repo,
    issue_number: issueNumber,
    per_page: PER_PAGE_MAX,
  });
  if (getReviewComment(comments).body?.split("\n").includes(ANALYSIS_REQUIRED_MARKER)) {
    core.warning("Fresh package-name analysis is required; labels cannot approve outdated results");
    return {
      state: "pending",
      description: "Package-name results invalid or outdated; update branch from main",
    };
  }
  return getLabelStatus(core, labels);
}

/**
 * Report the "Package Name Approval" commit status for `headSha`. Failed or outdated analysis
 * keeps it pending regardless of labels. Until analysis for the head is available, only an
 * existing status is corrected, so labels from an earlier head cannot create a passing status.
 */
export async function setPackageNameStatus({
  github,
  core,
  owner,
  repo,
  issueNumber,
  headSha,
  labels,
  analysis,
}: {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  issueNumber: number;
  headSha: string;
  labels: string[];
  analysis: PackageNameAnalysis;
}) {
  const statuses = await getLatestCommitStatuses(github, owner, repo, headSha);
  const currentStatus = statuses.find((item) => item.context === STATUS_CONTEXT);
  if (!currentStatus && analysis === "unavailable") {
    core.info(`No ${STATUS_CONTEXT} status on ${headSha} yet; waiting for package-name analysis.`);
    return;
  }

  const status = await getStatus({ github, core, owner, repo, issueNumber, labels, analysis });
  if (currentStatus?.state === status.state && currentStatus.description === status.description) {
    core.info(`${STATUS_CONTEXT} status is already ${status.state}: ${status.description}`);
    return;
  }
  await github.rest.repos.createCommitStatus({
    owner,
    repo,
    sha: headSha,
    ...status,
    context: STATUS_CONTEXT,
  });
}
