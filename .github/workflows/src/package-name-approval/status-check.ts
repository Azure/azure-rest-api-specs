import type { GitHubScriptArgs } from "@azure-tools/github-core/github";
import { extractInputs } from "@azure-tools/github-core/context";
import { PER_PAGE_MAX } from "../../../shared/src/github.ts";
import { ANALYSIS_REQUIRED_MARKER, getReviewComment } from "./project-reviews.ts";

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

  const labels: string[] = pr.labels.map((label: { name?: string }) => label.name ?? "");
  if (context.eventName === "workflow_run") {
    if (pr.head.sha !== head_sha) {
      core.warning("Ignoring stale package-name analysis status");
      return;
    }
    const conclusion = (context.payload as { workflow_run?: { conclusion?: string } }).workflow_run
      ?.conclusion;
    if (conclusion !== "success") {
      core.warning(`Package-name analysis did not succeed (${conclusion}); keeping review pending`);
      await github.rest.repos.createCommitStatus({
        owner,
        repo,
        sha: pr.head.sha,
        state: "pending",
        context: "Package Name Approval",
        description: "Package name analysis must succeed before approval",
      });
      return;
    }
  }

  const comments = await github.paginate(github.rest.issues.listComments, {
    owner,
    repo,
    issue_number,
    per_page: PER_PAGE_MAX,
  });
  const { body } = getReviewComment(comments);
  if (body?.split("\n").includes(ANALYSIS_REQUIRED_MARKER)) {
    core.warning("Fresh package-name analysis is required; labels cannot approve outdated results");
    await github.rest.repos.createCommitStatus({
      owner,
      repo,
      sha: pr.head.sha,
      state: "pending",
      context: "Package Name Approval",
      description: "Package-name results invalid or outdated; update branch from main",
    });
    return;
  }

  if (!labels.includes("package-name-review-required")) {
    core.info("No package name review required, passing");
    await github.rest.repos.createCommitStatus({
      owner,
      repo,
      sha: pr.head.sha,
      state: "success",
      context: "Package Name Approval",
      description: "No package name review required",
    });
    return;
  }

  const pendingLabels = labels.filter(
    (label) => label.startsWith("package-name-") && label.endsWith("-pending"),
  );
  if (pendingLabels.length > 0) {
    const pending = pendingLabels
      .map((l) => l.replace("package-name-", "").replace("-pending", ""))
      .join(", ");
    await github.rest.repos.createCommitStatus({
      owner,
      repo,
      sha: pr.head.sha,
      state: "pending",
      context: "Package Name Approval",
      description: `Pending: ${pending}`,
    });
    core.info(`Package name approval pending for: ${pending}`);
  } else if (labels.includes("package-name-approved")) {
    core.info("All package names approved - merge allowed");
    await github.rest.repos.createCommitStatus({
      owner,
      repo,
      sha: pr.head.sha,
      state: "success",
      context: "Package Name Approval",
      description: "All package names approved",
    });
  } else {
    core.warning("package-name-review-required is set but no pending or approved labels found");
    await github.rest.repos.createCommitStatus({
      owner,
      repo,
      sha: pr.head.sha,
      state: "pending",
      context: "Package Name Approval",
      description: "Package name review in progress",
    });
  }
}
