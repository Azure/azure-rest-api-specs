import { link } from "../../shared/src/markdown.ts";
import type { GitHubScriptArgs, WebhookEvent } from "../../packages/github-core/src/github.ts";

export const ACCESS_URL = "https://aka.ms/azsdk/access";

export function renderComment(username: string, repo: string): string {
  return [
    `Hi @${username}, thank you for your interest. This pull request was closed automatically ` +
      "because this repository does not accept pull requests from forks.",
    `**Microsoft employees:** push your changes to a branch in ${link(repo, `https://github.com/${repo}`)} ` +
      `and open the pull request from that branch. If you do not have write access, follow ` +
      `${link(ACCESS_URL, ACCESS_URL)} to request it.`,
    `**External contributors:** unfortunately we cannot accept third-party contributions. ` +
      `Please ${link("file an issue", `https://github.com/${repo}/issues/new/choose`)} describing ` +
      "the change, and feel free to link your fork for reference.",
  ].join("\n\n");
}

/** Comments on and closes newly opened pull requests from forks. */
export async function enforceForkPrPolicy({
  github,
  context,
  core,
}: Pick<GitHubScriptArgs, "github" | "context" | "core">): Promise<void> {
  const { pull_request: pr, repository } = context.payload as WebhookEvent<
    "pull-request",
    "opened"
  >;
  if (pr.head.repo?.full_name === repository.full_name) {
    core.info("Pull request is not from a fork.");
    return;
  }

  const { owner, repo } = context.repo;
  await github.rest.issues.createComment({
    owner,
    repo,
    issue_number: pr.number,
    body: renderComment(pr.user.login, repository.full_name),
  });
  await github.rest.pulls.update({ owner, repo, pull_number: pr.number, state: "closed" });
  core.info(`Closed fork pull request #${pr.number}.`);
}
