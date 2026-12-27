import { RequestError } from "@octokit/request-error";
import { vi, type Mock } from "vitest";
import type { Context, Core, GitHub } from "../src/github.ts";

export function createMockGithub(): GitHub & ReturnType<typeof createMockGithubImpl> {
  return createMockGithubImpl() as GitHub & ReturnType<typeof createMockGithubImpl>;
}

/**
 * `github` mock as returned by {@link createMockGithub}, including vitest `Mock`
 * helpers (e.g. `.mockResolvedValue`) on the `rest.*` methods.
 */
export type MockGithub = ReturnType<typeof createMockGithub>;

// Partial mock of `github` parameter passed into github-script actions
function createMockGithubImpl() {
  const request = Object.assign(vi.fn(), { endpoint: vi.fn() });
  return {
    hook: {
      after: vi.fn(),
      before: vi.fn(),
    },
    paginate: async <T, U>(
      func: (input: T) => Promise<{ data: Array<U> | Record<string, Array<U>> }>,
      params: T,
      mapFn?: (response: { data: Array<U> | Record<string, Array<U>> }, done: () => void) => U[],
    ) => {
      // Assume all test data fits in single page
      const response = await func(params);
      if (mapFn) {
        return mapFn(response, () => {});
      }
      const data = response.data;

      // Simulate normalization performed by real impl
      return Array.isArray(data) ? data : data[Object.keys(data)[0]];
    },
    rest: {
      actions: {
        createWorkflowDispatch: vi.fn(),
        deleteArtifact: vi.fn(),
        getWorkflowRun: vi.fn(),
        downloadArtifact: vi.fn().mockResolvedValue({ data: new ArrayBuffer(0) }),
        downloadJobLogsForWorkflowRun: vi.fn(),
        listJobsForWorkflowRun: vi.fn().mockResolvedValue({ data: [] }),
        listJobsForWorkflowRunAttempt: vi.fn().mockResolvedValue({ data: { jobs: [] } }),
        listWorkflowRunArtifacts: vi.fn().mockResolvedValue({ data: { artifacts: [] } }),
        listWorkflowRunsForRepo: vi.fn().mockResolvedValue({ data: { workflow_runs: [] } }),
      },
      checks: {
        listForRef: vi.fn().mockResolvedValue({ data: { check_runs: [] } }),
      },
      issues: {
        addLabels: vi.fn(),
        createComment: vi.fn().mockResolvedValue({ data: { id: 1 } }),
        deleteComment: vi.fn(),
        listComments: vi.fn().mockResolvedValue({ data: [] }),
        listEvents: vi.fn().mockResolvedValue({ data: [] }),
        listLabelsOnIssue: vi.fn().mockResolvedValue({ data: [] }),
        removeLabel: vi.fn(),
        updateComment: vi.fn(),
      },
      pulls: {
        createReviewComment: vi.fn().mockResolvedValue({ data: { id: 1 } }),
        deleteReviewComment: vi.fn(),
        get: vi.fn(),
        listFiles: vi.fn().mockResolvedValue({ data: [] }),
        listReviewComments: vi.fn().mockResolvedValue({ data: [] }),
        updateReviewComment: vi.fn(),
      },
      repos: {
        compareCommitsWithBasehead: vi.fn().mockResolvedValue({
          data: { files: [], merge_base_commit: { sha: "1".repeat(40) } },
        }),
        createCommitStatus: vi.fn(),
        getContent: vi.fn(),
        getBranchRules: vi.fn().mockResolvedValue({ data: [] }),
        getCombinedStatusForRef: vi.fn().mockResolvedValue({
          data: { statuses: [], total_count: 0 },
        }),
        listCommitStatusesForRef: vi.fn().mockResolvedValue({ data: [] }),
        listPullRequestsAssociatedWithCommit: vi.fn().mockResolvedValue({
          data: [],
        }),
      },
      search: {
        issuesAndPullRequests: vi.fn(),
      },
    },
    request,
  };
}

export function createMockCore(): Core & ReturnType<typeof createMockCoreImpl> {
  return createMockCoreImpl() as Core & ReturnType<typeof createMockCoreImpl>;
}

// Partial mock of `core` parameter passed into to github-script actions
function createMockCoreImpl() {
  const summary = {} as { addRaw: Mock; write: Mock };
  summary.addRaw = vi.fn().mockReturnValue(summary);
  summary.write = vi.fn().mockResolvedValue(undefined);

  return {
    debug: vi.fn(console.debug),
    info: vi.fn(console.log),
    notice: vi.fn(console.log),
    error: vi.fn(console.error),
    warning: vi.fn(console.warn),
    isDebug: vi.fn().mockReturnValue(true),
    setOutput: vi.fn((name, value) => console.log(`setOutput('${name}', '${value}')`)),
    setFailed: vi.fn((msg) => console.log(`setFailed('${msg}')`)),
    summary,
  };
}

export function createMockRequestError(status: number): RequestError {
  return new RequestError(`mock RequestError with status '${status}'`, status, {
    // request properties "url" and "headers" must be defined to prevent errors
    request: { method: "GET", url: "test url", headers: {} },
  });
}

export function createMockContext(): Context & ReturnType<typeof createMockContextImpl> {
  return createMockContextImpl() as Context & ReturnType<typeof createMockContextImpl>;
}

// Partial mock of `context` parameter passed into github-script actions
function createMockContextImpl() {
  return {
    eventName: "check_run",
    payload: {},
    runAttempt: 1,
    runId: 123,
    repo: {
      owner: "owner",
      repo: "repo",
    },
  };
}

export function createMockLogger() {
  return {
    debug: vi.fn(),
    error: vi.fn(),
    info: vi.fn(),
    isDebug: vi.fn().mockReturnValue(false),
    warning: vi.fn(),
  };
}
