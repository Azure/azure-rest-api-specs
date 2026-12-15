import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";
import { describe, expect, it } from "vitest";
import runResolveSdkReviewInputRun, {
  resolveSdkReviewInputRun,
  SDK_REVIEW_INPUT_WORKFLOW_PATH,
} from "../src/sdk-validation-dotnet-review-input-run.ts";

const REPOSITORY_ID = 39093389;
const INPUT_RUN = {
  event: "check_run",
  head_branch: "main",
  path: SDK_REVIEW_INPUT_WORKFLOW_PATH,
  repository: { id: REPOSITORY_ID },
  run_attempt: 2,
};

function createDispatch(inputs: Record<string, unknown>, run: object = INPUT_RUN) {
  const context = createMockContext();
  context.eventName = "workflow_dispatch";
  context.payload = {
    inputs,
    repository: {
      id: REPOSITORY_ID,
      default_branch: "main",
      name: "repo",
      owner: { login: "owner" },
    },
  };
  const github = createMockGithub();
  github.rest.actions.getWorkflowRun.mockResolvedValue({ data: run });
  return { context, github };
}

describe("resolveSdkReviewInputRun", () => {
  it("accepts a current or earlier attempt of the default-branch handoff run", async () => {
    const { context, github } = createDispatch({ input_run_id: "456", input_run_attempt: "2" });
    const core = createMockCore();

    await runResolveSdkReviewInputRun({ github, context, core });

    expect(github.rest.actions.getWorkflowRun).toHaveBeenCalledExactlyOnceWith({
      owner: "owner",
      repo: "repo",
      run_id: 456,
    });
    expect(core.setOutput).toHaveBeenCalledWith("run_id", "456");
    expect(core.setOutput).toHaveBeenCalledWith("run_attempt", "2");
  });

  it.each([
    ["missing", undefined],
    ["zero", "0"],
    ["leading zero", "0456"],
    ["negative", "-1"],
    ["decimal", "1.5"],
    ["expression text", "456 || 1"],
    ["unsafe integer", "9007199254740993"],
  ])("rejects a %s run ID before calling GitHub", async (_label, runId) => {
    const { context, github } = createDispatch({ input_run_id: runId, input_run_attempt: "1" });

    await expect(resolveSdkReviewInputRun({ github, context })).rejects.toThrow(
      "Invalid input run ID",
    );
    expect(github.rest.actions.getWorkflowRun).not.toHaveBeenCalled();
  });

  it("rejects an invalid run attempt before calling GitHub", async () => {
    const { context, github } = createDispatch({ input_run_id: "456", input_run_attempt: "0" });

    await expect(resolveSdkReviewInputRun({ github, context })).rejects.toThrow(
      "Invalid input run attempt",
    );
    expect(github.rest.actions.getWorkflowRun).not.toHaveBeenCalled();
  });

  it.each([
    ["another repository", { repository: { id: 1 } }, "belongs to a different repository"],
    ["another workflow", { path: ".github/workflows/other.yaml" }, "was not produced by"],
    ["a non-check_run event", { event: "workflow_dispatch" }, "not 'check_run'"],
    ["a non-default branch", { head_branch: "feature" }, "did not run on main"],
  ])("rejects a run from %s", async (_label, override, message) => {
    const { context, github } = createDispatch(
      { input_run_id: "456", input_run_attempt: "1" },
      { ...INPUT_RUN, ...override },
    );

    await expect(resolveSdkReviewInputRun({ github, context })).rejects.toThrow(message);
  });

  it("rejects an attempt the input run has not reached", async () => {
    const { context, github } = createDispatch({ input_run_id: "456", input_run_attempt: "3" });

    await expect(resolveSdkReviewInputRun({ github, context })).rejects.toThrow("has no attempt 3");
  });
});
