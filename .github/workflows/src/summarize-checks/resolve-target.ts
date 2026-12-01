import { isFullGitSha } from "../../../shared/src/git.ts";
import { extractInputs } from "../../../packages/github-core/src/context.ts";
import type { GitHubScriptArgs, WebhookEvent } from "../../../packages/github-core/src/github.ts";
import { parseSignoffDispatchInputs } from "../arm-auto-signoff/arm-signoff-dispatch.ts";

export type ResolvedSummarizeTarget = {
  owner: string;
  repo: string;
  issue_number: number;
  head_sha: string;
};

/**
 * Resolves and validates the target PR number and head SHA in a lightweight, read-only,
 * zero-dependency pre-job so `run-summarize-checks` can lock concurrency by PR number rather
 * than raw `workflow_run.head_sha` (which is `main` for default-branch workflows like Update Labels).
 *
 * Skips closed PRs and stale head SHAs (`head_sha !== pr.head.sha`) before entering the
 * `summarize-checks-pr-<N>` concurrency group so delayed older-SHA runs cannot evict
 * current-head reconciliations.
 */
export async function resolveSummarizeChecksTarget({
  github,
  context,
  core,
}: GitHubScriptArgs): Promise<ResolvedSummarizeTarget | undefined> {
  const extracted = await extractInputs(github, context, core);
  const { owner, repo } = extracted;
  let { issue_number, head_sha } = extracted;

  if (context.eventName === "workflow_dispatch") {
    ({ issue_number, head_sha } = parseSignoffDispatchInputs(
      (context.payload as WebhookEvent<"workflow-dispatch">).inputs,
    ));
  }

  if (!Number.isSafeInteger(issue_number) || issue_number <= 0) {
    core.warning(
      `No PR correlation found for event '${context.eventName}:${context.payload.action ?? ""}'; skipping Summarize Checks.`,
    );
    core.setOutput("issue_number", "");
    core.setOutput("head_sha", "");
    return undefined;
  }

  if (!head_sha || !isFullGitSha(head_sha)) {
    core.warning(
      `Missing or invalid head_sha ('${head_sha}') for PR #${issue_number}; skipping Summarize Checks.`,
    );
    core.setOutput("issue_number", "");
    core.setOutput("head_sha", "");
    return undefined;
  }

  const { data: pr } = await github.rest.pulls.get({
    owner,
    repo,
    pull_number: issue_number,
  });

  if (pr.state !== undefined && pr.state !== "open") {
    core.info(`Skipping Summarize Checks for closed PR #${issue_number} (${pr.state}).`);
    core.setOutput("issue_number", "");
    core.setOutput("head_sha", "");
    return undefined;
  }

  if (pr.head.sha !== head_sha) {
    core.info(
      `Skipping Summarize Checks for stale commit ${head_sha}; PR #${issue_number} head is now ${pr.head.sha}.`,
    );
    core.setOutput("issue_number", "");
    core.setOutput("head_sha", "");
    return undefined;
  }

  core.setOutput("issue_number", issue_number);
  core.setOutput("head_sha", head_sha);
  return { owner, repo, issue_number, head_sha };
}

/**
 * Parses PR identity forwarded from the `resolve-pr` pre-job via environment variables.
 * Returns `undefined` when not provided (e.g. direct invocations in tests).
 */
export function parseResolvedTargetFromEnv(
  env: Record<string, string | undefined>,
  repo: { owner: string; repo: string },
): ResolvedSummarizeTarget | undefined {
  const rawIssueNumber = env.RESOLVED_ISSUE_NUMBER?.trim();
  if (!rawIssueNumber) {
    return undefined;
  }
  if (!/^[1-9]\d*$/.test(rawIssueNumber)) {
    throw new Error(`Invalid RESOLVED_ISSUE_NUMBER: '${rawIssueNumber}'`);
  }
  const issue_number = Number(rawIssueNumber);
  const rawHeadSha = env.RESOLVED_HEAD_SHA?.trim() ?? "";
  if (rawHeadSha && !isFullGitSha(rawHeadSha)) {
    throw new Error(`Invalid RESOLVED_HEAD_SHA: '${rawHeadSha}'`);
  }
  return {
    owner: repo.owner,
    repo: repo.repo,
    issue_number,
    head_sha: rawHeadSha,
  };
}
