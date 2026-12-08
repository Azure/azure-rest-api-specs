import { inspect } from "node:util";
import { isFullGitSha } from "../../../shared/src/git.ts";
import { PER_PAGE_MAX } from "../../../shared/src/github.ts";
import { CoreLogger } from "./core-logger.ts";
import type { Context, Core, GitHub, WebhookEvent } from "./github.ts";
import { createLogHook, createRateLimitHook } from "./github.ts";

export type PullRequest =
  RestEndpointMethodTypes["repos"]["listPullRequestsAssociatedWithCommit"]["response"]["data"][number];

export type RestEndpointMethodTypes =
  import("@octokit/plugin-rest-endpoint-methods").RestEndpointMethodTypes;

function matchesWorkflowRunHead(
  pullRequest: PullRequest,
  workflowRun: WebhookEvent<"workflow-run">["workflow_run"],
): boolean {
  const headRepositoryId = workflowRun.head_repository?.id;
  const headBranch = workflowRun.head_branch;
  return (
    (headRepositoryId == null || pullRequest.head.repo?.id === headRepositoryId) &&
    (!headBranch || pullRequest.head.ref === headBranch)
  );
}

/**
 * Extracts inputs from context based on event name and properties.
 * run_id is only defined for "workflow_run:completed" events.
 *
 * For "workflow_run:completed", `workflow_run.event` is the event that triggered the completed
 * (upstream) run, and decides where the head SHA and PR number come from:
 * - "pull_request": the payload only (fork code could forge artifacts).
 * - "pull_request_target": the payload, overridden by the upstream run's trusted artifacts.
 * - "issue_comment", "workflow_run", "check_run", "workflow_dispatch": artifacts only.
 *
 * `head_sha` may be "" and `issue_number` may be NaN when they can't be determined.
 * @throws If artifacts conflict with each other or with the event, or the event is unsupported.
 */
export async function extractInputs(
  github: GitHub,
  context: Context,
  core: Core,
): Promise<{
  owner: string;
  repo: string;
  head_sha: string;
  issue_number: number;
  run_id: number;
  details_url?: string;
}> {
  core.info("extractInputs()");
  core.info(`  eventName: ${context.eventName}`);
  core.info(`  payload.action: ${context.payload.action}`);

  let workflowRunEvent = "undefined";
  if (context.eventName === "workflow_run") {
    const payload = context.payload as WebhookEvent<"workflow-run">;
    workflowRunEvent = payload.workflow_run?.event;
    core.info(`  payload.workflow_run.id: ${payload.workflow_run?.id ?? "undefined"}`);
    core.info(`  payload.workflow_run.name: ${payload.workflow_run?.name ?? "undefined"}`);
    core.info(`  payload.workflow_run.path: ${payload.workflow_run?.path ?? "undefined"}`);
    core.info(
      `  payload.workflow_run.conclusion: ${payload.workflow_run?.conclusion ?? "undefined"}`,
    );
  }
  core.info(`  payload.workflow_run.event: ${workflowRunEvent}`);

  // Log full context when debug is enabled.  Most workflows should be idempotent and can be re-run
  // with debug enabled to replay the previous context.
  if (core.isDebug()) {
    core.debug(`context: ${JSON.stringify(context)}`);
  }

  const coreLogger = new CoreLogger(core);
  github.hook.before("request", createLogHook(github.request.endpoint, coreLogger));
  github.hook.after("request", createRateLimitHook(coreLogger));

  let inputs: {
    owner: string;
    repo: string;
    head_sha: string;
    issue_number: number;
    run_id: number;
    details_url?: string;
  };

  // Add support for more event types as needed
  if (
    context.eventName === "pull_request" ||
    (context.eventName === "pull_request_target" &&
      // "pull_request_target" is particularly dangerous, so only support actions as needed
      (context.payload.action === "opened" ||
        context.payload.action === "synchronize" ||
        context.payload.action === "reopened" ||
        context.payload.action === "labeled" ||
        context.payload.action === "unlabeled" ||
        context.payload.action === "edited" ||
        context.payload.action === "ready_for_review" ||
        context.payload.action === "converted_to_draft"))
  ) {
    // Most properties on payload should be the same for both pull_request and pull_request_target

    const payload = context.payload as WebhookEvent<"pull-request">;

    inputs = {
      owner: payload.repository.owner.login,
      repo: payload.repository.name,
      head_sha: payload.pull_request.head.sha,
      issue_number: payload.pull_request.number,
      run_id: NaN,
    };
  } else if (context.eventName === "issue_comment" && context.payload.action === "edited") {
    const payload = context.payload as WebhookEvent<"issue-comment", "edited">;

    const owner = payload.repository.owner.login;
    const repo = payload.repository.name;
    const issue_number = payload.issue.number;

    const { data: pr } = await github.rest.pulls.get({
      owner: owner,
      repo: repo,
      pull_number: issue_number,
    });

    inputs = {
      owner: owner,
      repo: repo,
      head_sha: pr.head.sha,
      issue_number: issue_number,
      run_id: NaN,
    };
  } else if (context.eventName === "workflow_dispatch") {
    const payload = context.payload as WebhookEvent<"workflow-dispatch">;
    inputs = {
      owner: payload.repository.owner.login,
      repo: payload.repository.name,
      head_sha: "",
      issue_number: NaN,
      run_id: NaN,
    };
  } else if (context.eventName === "workflow_run" && context.payload.action === "completed") {
    const payload = context.payload as WebhookEvent<"workflow-run", "completed">;

    let issue_number: number;
    let head_sha: string;

    if (
      payload.workflow_run.event === "pull_request" ||
      payload.workflow_run.event == "pull_request_target"
    ) {
      head_sha = payload.workflow_run.head_sha;

      // Other properties on payload.workflow_run should be the same for both pull_request and pull_request_target.

      // Extract the issue number from the payload itself, or by passing the head_sha to an API.
      //
      // For pull_request, do NOT attempt to extract the issue number from an artifact, since this could be modified
      // in a fork PR.
      //
      // For pull_request_target, the workflow runs from the base branch, so its artifacts are trusted and
      // override the SHA and are checked against the PR number below.

      const eventPullRequests = payload.workflow_run.pull_requests?.filter((pr) => pr !== null);
      const pullRequest = eventPullRequests?.length === 1 ? eventPullRequests[0] : undefined;
      if (pullRequest) {
        // For non-fork PRs, we should be able to extract the PR number from the payload, which avoids an
        // unnecessary API call.  The listPullRequestsAssociatedWithCommit() API also seems to return
        // empty for non-fork PRs.  This should be the same for pull_request and pull_request_target.
        issue_number = pullRequest.number;
      } else {
        // If the event payload does not uniquely identify a PR, query the head repository for
        // associated PRs and narrow them using the trusted workflow head metadata.

        // Owner and repo for the PR head (at least one should differ from base for fork PRs)
        const { owner: head_owner, repo: head_repo } = getRepositoryInfo(
          payload.workflow_run.head_repository,
        );

        let associatedPullRequests: PullRequest[] = [];
        let pullRequests: PullRequest[] = [];

        try {
          core.info(
            `listPullRequestsAssociatedWithCommit(${head_owner}, ${head_repo}, ${head_sha})`,
          );
          associatedPullRequests = (
            await github.paginate(github.rest.repos.listPullRequestsAssociatedWithCommit, {
              owner: head_owner,
              repo: head_repo,
              commit_sha: head_sha,
              per_page: PER_PAGE_MAX,
            })
          ).filter(
            // Only include PRs to the same repo as the triggering workflow.
            //
            // Other unique keys like "full_name" should also work, but "id" is the safest since it's
            // supposed to be guaranteed unique and never change (repos can be renamed or change owners).
            (pr) => pr.base.repo.id === payload.workflow_run.repository.id,
          );
          pullRequests = associatedPullRequests.filter(
            (pr) =>
              matchesWorkflowRunHead(pr, payload.workflow_run) &&
              (!eventPullRequests?.length ||
                eventPullRequests.some((eventPr) => eventPr.number === pr.number)),
          );
        } catch (error) {
          // Short message always
          core.info(`Error: ${error instanceof Error ? error.message : "unknown"}`);

          // Long message only in debug
          core.debug(`Error: ${inspect(error)}`);
        }

        if (pullRequests.length === 0) {
          if (associatedPullRequests.length > 0) {
            throw new Error(
              `No pull requests associated with commit '${head_sha}' match the triggering ` +
                `workflow head repository and branch. PRs:\n` +
                associatedPullRequests.map((pr) => pr.html_url).join("\n"),
            );
          }

          // There are three cases where the "commits" REST API called above can return
          // empty, even if there is an open PR from the commit:
          //
          // 1. If the head branch of a fork PR is the default branch of the fork repo, the
          //    API always returns empty. (#33315)
          // 2. If a PR was just merged, the API may return empty for a brief window (#33416).
          // 3. The API may fail occasionally for no known reason (#33417).
          //
          // Look up open PRs by source branch in the target repository. Without a payload PR
          // for a pull_request run, also require the original SHA to avoid matching a reused branch.
          const headBranch = payload.workflow_run.head_branch;
          const headRepositoryId = payload.workflow_run.head_repository?.id;
          if (!headBranch || headRepositoryId == null) {
            throw new Error(
              `Cannot identify a PR for commit '${head_sha}' without the workflow head repository ID and branch.`,
            );
          }
          const candidates = (
            await github.paginate(github.rest.pulls.list, {
              ...getRepositoryInfo(payload.workflow_run.repository),
              state: "open",
              head: `${head_owner}:${headBranch}`,
              per_page: PER_PAGE_MAX,
            })
          ).filter(
            (pr) =>
              pr.base.repo.id === payload.workflow_run.repository.id &&
              matchesWorkflowRunHead(pr, payload.workflow_run) &&
              (!eventPullRequests?.length ||
                eventPullRequests.some((eventPr) => eventPr.number === pr.number)) &&
              (payload.workflow_run.event !== "pull_request" ||
                !!eventPullRequests?.length ||
                pr.head.sha === head_sha),
          );
          if (candidates.length > 1) {
            throw new Error(
              `Unexpected number of pull requests matching the triggering workflow head for commit ` +
                `'${head_sha}'. Expected: '1'. Actual: '${candidates.length}'. PRs:\n` +
                candidates.map((pr) => pr.html_url).join("\n"),
            );
          }
          issue_number = candidates[0]?.number ?? NaN;
        } else if (pullRequests.length === 1) {
          issue_number = pullRequests[0].number;
        } else {
          throw new Error(
            `Unexpected number of pull requests matching the triggering workflow head for commit ` +
              `'${head_sha}'. ` +
              `Expected: '1'. Actual: '${pullRequests.length}'. PRs:\n` +
              pullRequests.map((pr) => pr.html_url).join("\n"),
          );
        }
        if (!issue_number) {
          core.info(
            `Could not find PR for ${head_sha} in ${head_owner}:${head_repo} from the commit or source branch lookups`,
          );
        }
      }

      if (payload.workflow_run.event === "pull_request_target") {
        const artifactInputs = await getWorkflowRunArtifactInputs({
          github,
          core,
          ...getRepositoryInfo(payload.workflow_run.repository),
          runId: payload.workflow_run.id,
        });
        if (artifactInputs.headSha) {
          // The artifact can be newer than the SHA that triggered the run if a push landed in between.
          head_sha = artifactInputs.headSha;
        }
        if (artifactInputs.issueNumber) {
          if (issue_number && issue_number !== artifactInputs.issueNumber) {
            throw new Error(
              `Workflow artifacts reference PR ${artifactInputs.issueNumber}, but the event references PR ${issue_number}`,
            );
          }
          issue_number = artifactInputs.issueNumber;
        }
      }
    } else if (
      payload.workflow_run.event === "issue_comment" ||
      payload.workflow_run.event == "workflow_run" ||
      payload.workflow_run.event == "check_run" ||
      payload.workflow_run.event == "workflow_dispatch"
    ) {
      // These artifacts can be trusted because these event types run workflows from the default branch.
      const artifactInputs = await getWorkflowRunArtifactInputs({
        github,
        core,
        ...getRepositoryInfo(payload.workflow_run.repository),
        runId: payload.workflow_run.id,
      });
      head_sha = artifactInputs.headSha;
      issue_number = artifactInputs.issueNumber;
      if (!head_sha) {
        core.info(
          `Could not find 'head-sha' artifact, which is required to associate the triggering workflow run with the head SHA of a PR`,
        );
      }
      if (!issue_number) {
        core.info(
          `Could not find 'issue-number' artifact, which is required to associate the triggering workflow run with a PR`,
        );
      }
    } else {
      throw new Error(
        `Context '${context.eventName}:${context.payload.action}' with 'workflow_run.event=${payload.workflow_run.event} is not yet supported.`,
      );
    }

    inputs = {
      ...getRepositoryInfo(payload.workflow_run.repository),
      head_sha,
      issue_number,
      run_id: payload.workflow_run.id,
    };
  } else if (context.eventName === "check_run") {
    const payload = context.payload as WebhookEvent<"check-run">;
    const checkRun = payload.check_run;
    const repositoryInfo = getRepositoryInfo(payload.repository);
    inputs = {
      owner: repositoryInfo.owner,
      repo: repositoryInfo.repo,
      head_sha: checkRun.head_sha,
      details_url: checkRun.details_url,
      issue_number: NaN,
      run_id: NaN,
    };
  } else if (context.eventName === "check_suite" && context.payload.action === "completed") {
    const payload = context.payload as WebhookEvent<"check-suite", "completed">;

    const repositoryInfo = getRepositoryInfo(payload.repository);
    inputs = {
      owner: repositoryInfo.owner,
      repo: repositoryInfo.repo,
      head_sha: payload.check_suite.head_sha,

      // These are NaN today because the only consumer of this event needs only
      // the head_sha
      issue_number: NaN,
      run_id: NaN,
    };
  } else {
    throw new Error(
      `Context '${context.eventName}:${context.payload.action}' is not yet supported.`,
    );
  }

  core.info(`inputs: ${JSON.stringify(inputs)}`);
  return inputs;
}

/**
 * Reads the `head-sha=<sha>` and `issue-number=<n>` pairs from the artifact names of a workflow
 * run. Only call this for runs whose artifacts come from trusted code (see `extractInputs`).
 * @returns `headSha` ("" if absent) and `issueNumber` (NaN if absent or invalid).
 * @throws If the artifacts hold an invalid or conflicting head SHA, or conflicting PR numbers.
 */
export async function getWorkflowRunArtifactInputs({
  github,
  core,
  owner,
  repo,
  runId,
}: {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  runId: number;
}): Promise<{ headSha: string; issueNumber: number }> {
  const artifacts = await github.paginate(github.rest.actions.listWorkflowRunArtifacts, {
    owner,
    repo,
    run_id: runId,
    per_page: PER_PAGE_MAX,
  });
  const artifactNames = artifacts.map((artifact) => artifact.name);
  core.info(`artifactNames: ${JSON.stringify(artifactNames)}`);
  return parseWorkflowRunArtifactInputs(artifactNames, core);
}

/**
 * Parses `head-sha=<sha>` and `issue-number=<n>` from artifact names; other names are ignored.
 * A producer may carry both in one artifact by joining the pairs with `;`, for example
 * `head-sha=<sha>;issue-number=<n>`, which saves an upload step. Names without `;` are a single
 * pair, so existing single-value artifacts parse unchanged.
 * @returns `headSha` ("" if absent) and `issueNumber` (NaN if absent or invalid).
 * @throws If a head SHA is invalid, or two head SHAs or two PR numbers conflict.
 */
export function parseWorkflowRunArtifactInputs(
  artifactNames: string[],
  core: Core,
): { headSha: string; issueNumber: number } {
  let headSha = "";
  let issueNumber = NaN;
  for (const artifactName of artifactNames.flatMap((name) => name.split(";"))) {
    const firstEquals = artifactName.indexOf("=");
    if (firstEquals === -1) {
      continue;
    }

    const key = artifactName.substring(0, firstEquals);
    const value = artifactName.substring(firstEquals + 1);
    if (key === "head-sha") {
      if (!isFullGitSha(value)) {
        throw new Error(`head-sha is not a valid full git SHA: '${value}'`);
      }
      if (headSha && headSha.toLowerCase() !== value.toLowerCase()) {
        throw new Error(`Conflicting head-sha artifacts: '${headSha}' and '${value}'`);
      }
      headSha = value;
    } else if (key === "issue-number") {
      // Stricter than parseInt, which would accept "12abc".
      const parsedValue = /^[1-9]\d*$/.test(value) ? Number(value) : NaN;
      if (Number.isSafeInteger(parsedValue)) {
        if (Number.isSafeInteger(issueNumber) && issueNumber !== parsedValue) {
          throw new Error(
            `Conflicting issue-number artifacts: '${issueNumber}' and '${parsedValue}'`,
          );
        }
        issueNumber = parsedValue;
      } else {
        core.info(`Invalid issue-number artifact: '${value}'`);
        issueNumber = NaN;
      }
    }
  }

  return { headSha, issueNumber };
}

function getRepositoryInfo(
  repository: { name?: string; owner?: { login?: string } | null } | null | undefined,
): {
  owner: string;
  repo: string;
} {
  if (!repository || !repository.owner || !repository.owner.login || !repository.name) {
    throw new Error(
      `Could not extract repository owner or name from context payload: ${JSON.stringify(repository)}`,
    );
  }

  return {
    owner: repository.owner.login,
    repo: repository.name,
  };
}
