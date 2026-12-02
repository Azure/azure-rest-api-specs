import { describe, expect, it } from "vitest";
import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";
import { fullGitSha } from "../../../shared/test/examples.ts";
import {
  parseResolvedTargetFromEnv,
  resolveSummarizeChecksTarget,
} from "../../src/summarize-checks/resolve-target.ts";

describe("resolveSummarizeChecksTarget", () => {
  it("resolves PR number and head SHA from pull_request_target events", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    github.rest.pulls.get.mockResolvedValue({
      data: { state: "open", head: { sha: fullGitSha } },
    });
    const context = Object.assign(createMockContext(), {
      eventName: "pull_request_target",
      repo: { owner: "Azure", repo: "azure-rest-api-specs" },
      payload: {
        action: "synchronize",
        repository: { owner: { login: "Azure" }, name: "azure-rest-api-specs" },
        pull_request: { number: 42, head: { sha: fullGitSha } },
      },
    });

    const result = await resolveSummarizeChecksTarget({ github, context, core });

    expect(result).toEqual({
      owner: "Azure",
      repo: "azure-rest-api-specs",
      issue_number: 42,
      head_sha: fullGitSha,
    });
    expect(core.setOutput).toHaveBeenCalledWith("issue_number", 42);
    expect(core.setOutput).toHaveBeenCalledWith("head_sha", fullGitSha);
  });

  it("resolves PR number and head SHA from workflow_dispatch inputs", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    github.rest.pulls.get.mockResolvedValue({
      data: { state: "open", head: { sha: fullGitSha } },
    });
    const context = Object.assign(createMockContext(), {
      eventName: "workflow_dispatch",
      repo: { owner: "Azure", repo: "azure-rest-api-specs" },
      payload: {
        repository: { owner: { login: "Azure" }, name: "azure-rest-api-specs" },
        inputs: { pr_number: "123", head_sha: fullGitSha },
      },
    });

    const result = await resolveSummarizeChecksTarget({ github, context, core });

    expect(result).toEqual({
      owner: "Azure",
      repo: "azure-rest-api-specs",
      issue_number: 123,
      head_sha: fullGitSha,
    });
    expect(core.setOutput).toHaveBeenCalledWith("issue_number", 123);
    expect(core.setOutput).toHaveBeenCalledWith("head_sha", fullGitSha);
  });

  it("skips stale head SHAs and closed PRs before entering the concurrency group", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    const newerSha = "b".repeat(40);
    github.rest.pulls.get.mockResolvedValue({
      data: { state: "open", head: { sha: newerSha } },
    });
    const staleContext = Object.assign(createMockContext(), {
      eventName: "workflow_dispatch",
      repo: { owner: "Azure", repo: "azure-rest-api-specs" },
      payload: {
        repository: { owner: { login: "Azure" }, name: "azure-rest-api-specs" },
        inputs: { pr_number: "123", head_sha: fullGitSha },
      },
    });

    expect(
      await resolveSummarizeChecksTarget({ github, context: staleContext, core }),
    ).toBeUndefined();
    expect(core.setOutput).toHaveBeenCalledWith("issue_number", "");

    github.rest.pulls.get.mockResolvedValue({
      data: { state: "closed", head: { sha: fullGitSha } },
    });
    expect(
      await resolveSummarizeChecksTarget({ github, context: staleContext, core }),
    ).toBeUndefined();
  });

  it("warns and emits empty outputs when a workflow_run has no PR correlation", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    const context = Object.assign(createMockContext(), {
      eventName: "workflow_run",
      repo: { owner: "Azure", repo: "azure-rest-api-specs" },
      payload: {
        action: "completed",
        workflow_run: {
          id: 99,
          event: "workflow_run",
          head_sha: fullGitSha,
          repository: { id: 1, owner: { login: "Azure" }, name: "azure-rest-api-specs" },
        },
      },
    });
    github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({ data: { artifacts: [] } });

    const result = await resolveSummarizeChecksTarget({ github, context, core });

    expect(result).toBeUndefined();
    expect(core.warning).toHaveBeenCalledWith(expect.stringContaining("No PR correlation found"));
    expect(core.setOutput).toHaveBeenCalledWith("issue_number", "");
    expect(core.setOutput).toHaveBeenCalledWith("head_sha", "");
  });
});

describe("parseResolvedTargetFromEnv", () => {
  const repo = { owner: "Azure", repo: "azure-rest-api-specs" };

  it("returns undefined when RESOLVED_ISSUE_NUMBER is absent", () => {
    expect(parseResolvedTargetFromEnv({}, repo)).toBeUndefined();
  });

  it("parses valid forwarded PR identity", () => {
    expect(
      parseResolvedTargetFromEnv(
        { RESOLVED_ISSUE_NUMBER: "42", RESOLVED_HEAD_SHA: fullGitSha },
        repo,
      ),
    ).toEqual({ ...repo, issue_number: 42, head_sha: fullGitSha });
  });

  it("rejects malformed forwarded PR number or head SHA", () => {
    expect(() => parseResolvedTargetFromEnv({ RESOLVED_ISSUE_NUMBER: "0" }, repo)).toThrow(
      "Invalid RESOLVED_ISSUE_NUMBER",
    );
    expect(() =>
      parseResolvedTargetFromEnv({ RESOLVED_ISSUE_NUMBER: "42", RESOLVED_HEAD_SHA: "short" }, repo),
    ).toThrow("Invalid RESOLVED_HEAD_SHA");
  });
});
