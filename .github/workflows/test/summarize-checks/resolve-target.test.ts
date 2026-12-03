import { describe, expect, it } from "vitest";
import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";
import { fullGitSha } from "../../../shared/test/examples.ts";
import { resolveSummarizeChecksTarget } from "../../src/summarize-checks/resolve-target.ts";

describe("resolveSummarizeChecksTarget", () => {
  it("resolves PR number and head SHA from default-branch workflow_run artifacts without calling pulls.get", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    const context = Object.assign(createMockContext(), {
      eventName: "workflow_run",
      payload: {
        action: "completed",
        workflow_run: {
          id: 9001,
          event: "workflow_run",
          head_sha: "1".repeat(40), // default branch main SHA, not the PR head
          repository: { owner: { login: "Azure" }, name: "azure-rest-api-specs" },
        },
      },
    });
    github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({
      data: {
        artifacts: [{ name: `head-sha=${fullGitSha}` }, { name: "issue-number=48505" }],
      },
    });

    const target = await resolveSummarizeChecksTarget({ github, context, core });

    expect(target).toEqual({
      owner: "Azure",
      repo: "azure-rest-api-specs",
      issue_number: 48505,
      head_sha: fullGitSha,
    });
    expect(github.rest.pulls.get).not.toHaveBeenCalled();
    expect(core.setOutput).toHaveBeenCalledWith("issue_number", 48505);
    expect(core.setOutput).toHaveBeenCalledWith("head_sha", fullGitSha);
  });

  it("resolves workflow_dispatch inputs and clears outputs when PR cannot be correlated", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    const dispatchContext = Object.assign(createMockContext(), {
      eventName: "workflow_dispatch",
      payload: {
        inputs: { pr_number: "77", head_sha: fullGitSha },
        repository: { owner: { login: "Azure" }, name: "azure-rest-api-specs" },
      },
    });

    expect(await resolveSummarizeChecksTarget({ github, context: dispatchContext, core })).toEqual({
      owner: "Azure",
      repo: "azure-rest-api-specs",
      issue_number: 77,
      head_sha: fullGitSha,
    });

    const missingContext = Object.assign(createMockContext(), {
      eventName: "workflow_run",
      payload: {
        action: "completed",
        workflow_run: {
          id: 9002,
          event: "workflow_run",
          repository: { owner: { login: "Azure" }, name: "azure-rest-api-specs" },
        },
      },
    });
    github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({ data: { artifacts: [] } });

    expect(
      await resolveSummarizeChecksTarget({ github, context: missingContext, core }),
    ).toBeUndefined();
    expect(core.setOutput).toHaveBeenCalledWith("issue_number", "");
    expect(github.rest.pulls.get).not.toHaveBeenCalled();
  });
});
