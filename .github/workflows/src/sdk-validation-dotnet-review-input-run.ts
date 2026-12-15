import type { GitHubScriptArgs } from "@azure-tools/github-core/github";

export const SDK_REVIEW_INPUT_WORKFLOW_PATH =
  ".github/workflows/sdk-validation-dotnet-review-handoff.yaml";

export type SdkReviewInputRun = {
  runAttempt: number;
  runId: number;
};

function parsePositiveInteger(value: unknown, label: string): number {
  if (typeof value !== "string" || !/^[1-9]\d*$/.test(value)) {
    throw new Error(`Invalid ${label}: ${JSON.stringify(value)}`);
  }
  const parsed = Number(value);
  if (!Number.isSafeInteger(parsed)) {
    throw new Error(`Invalid ${label}: ${JSON.stringify(value)}`);
  }
  return parsed;
}

function getDispatchInput(context: GitHubScriptArgs["context"], name: string): unknown {
  const inputs: unknown = context.payload.inputs;
  return typeof inputs === "object" && inputs !== null
    ? (inputs as Record<string, unknown>)[name]
    : undefined;
}

/**
 * Verifies that a dispatched review targets an input run produced by the default-branch
 * handoff workflow in this repository. Dispatch inputs are caller-controlled, so the review
 * must not read artifacts from any other run.
 */
export async function resolveSdkReviewInputRun({
  github,
  context,
}: Pick<GitHubScriptArgs, "context" | "github">): Promise<SdkReviewInputRun> {
  const runId = parsePositiveInteger(getDispatchInput(context, "input_run_id"), "input run ID");
  const runAttempt = parsePositiveInteger(
    getDispatchInput(context, "input_run_attempt"),
    "input run attempt",
  );
  const repository = context.payload.repository;
  if (!repository?.id || !repository.default_branch) {
    throw new Error("Workflow dispatch payload is missing repository identity");
  }

  const { data: run } = await github.rest.actions.getWorkflowRun({
    owner: context.repo.owner,
    repo: context.repo.repo,
    run_id: runId,
  });
  if (run.repository.id !== repository.id) {
    throw new Error(`Input run ${runId} belongs to a different repository`);
  }
  if (run.path !== SDK_REVIEW_INPUT_WORKFLOW_PATH) {
    throw new Error(`Input run ${runId} was not produced by ${SDK_REVIEW_INPUT_WORKFLOW_PATH}`);
  }
  if (run.event !== "check_run") {
    throw new Error(`Input run ${runId} was triggered by '${run.event}', not 'check_run'`);
  }
  if (run.head_branch !== repository.default_branch) {
    throw new Error(`Input run ${runId} did not run on ${repository.default_branch}`);
  }
  if (runAttempt > (run.run_attempt ?? 0)) {
    throw new Error(`Input run ${runId} has no attempt ${runAttempt}`);
  }
  return { runAttempt, runId };
}

export default async function runResolveSdkReviewInputRun({
  github,
  context,
  core,
}: GitHubScriptArgs): Promise<void> {
  const { runAttempt, runId } = await resolveSdkReviewInputRun({ github, context });
  core.setOutput("run_id", String(runId));
  core.setOutput("run_attempt", String(runAttempt));
}
