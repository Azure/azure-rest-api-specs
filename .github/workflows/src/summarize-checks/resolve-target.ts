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
 * Extracts the PR number and head SHA targeted by the triggering event, without validation.
 * `workflow_dispatch` events (from Update Labels) carry the target in their inputs.
 */
export async function extractSummarizeChecksTarget({
  github,
  context,
  core,
}: GitHubScriptArgs): Promise<ResolvedSummarizeTarget> {
  const { owner, repo, issue_number, head_sha } = await extractInputs(github, context, core);
  if (context.eventName === "workflow_dispatch") {
    return {
      owner,
      repo,
      ...parseSignoffDispatchInputs((context.payload as WebhookEvent<"workflow-dispatch">).inputs),
    };
  }
  return { owner, repo, issue_number, head_sha };
}

/**
 * Resolves the target PR number and head SHA in a lightweight, read-only, zero-dependency
 * pre-job so `run-summarize-checks` can lock concurrency by PR number rather than raw
 * `workflow_run.head_sha` (which is `main` for default-branch workflows like Update Labels).
 *
 * Correlation-only: authoritative open-state and head-SHA freshness checks run inside
 * `run-summarize-checks` after acquiring the per-PR concurrency lock.
 */
export async function resolveSummarizeChecksTarget({
  github,
  context,
  core,
}: GitHubScriptArgs): Promise<ResolvedSummarizeTarget | undefined> {
  const { owner, repo, issue_number, head_sha } = await extractSummarizeChecksTarget({
    github,
    context,
    core,
  });

  let target: ResolvedSummarizeTarget | undefined;
  if (!Number.isSafeInteger(issue_number) || issue_number <= 0) {
    core.warning(
      `No PR correlation found for event '${context.eventName}:${context.payload.action ?? ""}'; skipping Summarize Checks.`,
    );
  } else if (!head_sha || !isFullGitSha(head_sha)) {
    core.warning(
      `Missing or invalid head_sha ('${head_sha}') for PR #${issue_number}; skipping Summarize Checks.`,
    );
  } else {
    target = { owner, repo, issue_number, head_sha };
  }

  core.setOutput("issue_number", target?.issue_number ?? "");
  core.setOutput("head_sha", target?.head_sha ?? "");
  return target;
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
  if (!Number.isSafeInteger(issue_number)) {
    throw new Error(`Invalid RESOLVED_ISSUE_NUMBER: '${rawIssueNumber}'`);
  }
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
