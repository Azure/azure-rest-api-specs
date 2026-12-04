import { describe, expect, it } from "vitest";
import type { WorkflowRuns } from "@azure-tools/github-core/github";
import { createMockCore, createMockGithub } from "@azure-tools/github-core/test/mocks";
import { REVIEW_REQUIRED_LABELS } from "../../../shared/src/breaking-change.ts";
import { CheckConclusion, CheckStatus } from "../../../shared/src/github.ts";
import {
  CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME,
  reconcileBreakingChangeLabels,
  SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME,
  type RunArtifactMetadata,
} from "../../src/summarize-checks/breaking-change-labels.ts";

function makeRun(
  name: string,
  overrides: Partial<{
    id: number;
    status: string;
    conclusion: string | null;
    updated_at: string;
  }> = {},
): WorkflowRuns[number] {
  return {
    id: 1,
    name,
    status: CheckStatus.COMPLETED,
    conclusion: CheckConclusion.SUCCESS,
    updated_at: "2026-01-01T00:00:00Z",
    ...overrides,
  } as unknown as WorkflowRuns[number];
}

describe("reconcileBreakingChangeLabels", () => {
  it("applies BreakingChangeReviewRequired precedence over VersioningReviewRequired", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    const artifactsByRun: Record<number, RunArtifactMetadata[]> = {
      1: [
        { name: `${REVIEW_REQUIRED_LABELS.BREAKING_CHANGE}=false` },
        { name: `${REVIEW_REQUIRED_LABELS.VERSIONING}=true` },
      ],
      2: [
        { name: `${REVIEW_REQUIRED_LABELS.BREAKING_CHANGE}=true` },
        { name: `${REVIEW_REQUIRED_LABELS.VERSIONING}=false` },
      ],
    };

    const result = await reconcileBreakingChangeLabels({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      workflowRuns: [
        makeRun(SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME, { id: 1 }),
        makeRun(CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME, { id: 2 }),
      ],
      currentLabels: [REVIEW_REQUIRED_LABELS.VERSIONING],
      listRunArtifacts: (runId) => Promise.resolve(artifactsByRun[runId] ?? []),
    });

    expect(result.errors).toEqual([]);
    expect(result.labels).toEqual([REVIEW_REQUIRED_LABELS.BREAKING_CHANGE]);
    expect(github.rest.issues.removeLabel).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "specs",
      issue_number: 42,
      name: REVIEW_REQUIRED_LABELS.VERSIONING,
    });
    expect(github.rest.issues.addLabels).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "specs",
      issue_number: 42,
      labels: [REVIEW_REQUIRED_LABELS.BREAKING_CHANGE],
    });
    expect(github.rest.issues.addLabels.mock.invocationCallOrder[0]).toBeLessThan(
      github.rest.issues.removeLabel.mock.invocationCallOrder[0],
    );
  });

  it("waits when the latest run of either workflow is still in progress even if an older run completed", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    let artifactLookups = 0;

    const result = await reconcileBreakingChangeLabels({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      workflowRuns: [
        makeRun(SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME, {
          id: 1,
          updated_at: "2026-01-01T00:00:00Z",
        }),
        makeRun(CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME, {
          id: 2,
          status: CheckStatus.COMPLETED,
          updated_at: "2026-01-01T00:00:00Z",
        }),
        makeRun(CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME, {
          id: 3,
          status: CheckStatus.IN_PROGRESS,
          conclusion: null,
          updated_at: "2026-01-01T01:00:00Z",
        }),
      ],
      currentLabels: [REVIEW_REQUIRED_LABELS.BREAKING_CHANGE],
      listRunArtifacts: () => {
        artifactLookups += 1;
        return Promise.resolve([]);
      },
    });

    expect(artifactLookups).toBe(0);
    expect(result.labels).toEqual([REVIEW_REQUIRED_LABELS.BREAKING_CHANGE]);
    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
  });

  it("does not clear an existing review label when a failed run only uploaded job-summary (missing explicit decision)", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    const artifactsByRun: Record<number, RunArtifactMetadata[]> = {
      1: [{ name: "job-summary" }],
      2: [
        { name: `${REVIEW_REQUIRED_LABELS.BREAKING_CHANGE}=false` },
        { name: `${REVIEW_REQUIRED_LABELS.VERSIONING}=false` },
      ],
    };

    const preserved = await reconcileBreakingChangeLabels({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      workflowRuns: [
        makeRun(SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME, {
          id: 1,
          conclusion: CheckConclusion.FAILURE,
        }),
        makeRun(CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME, { id: 2 }),
      ],
      currentLabels: [REVIEW_REQUIRED_LABELS.BREAKING_CHANGE],
      listRunArtifacts: (runId) => Promise.resolve(artifactsByRun[runId] ?? []),
    });

    expect(preserved.labels).toEqual([REVIEW_REQUIRED_LABELS.BREAKING_CHANGE]);
    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();

    // Once both runs emit explicit `=false`, the stale review label is cleared.
    artifactsByRun[1] = [
      { name: `${REVIEW_REQUIRED_LABELS.BREAKING_CHANGE}=false` },
      { name: `${REVIEW_REQUIRED_LABELS.VERSIONING}=false` },
    ];
    const cleared = await reconcileBreakingChangeLabels({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      workflowRuns: [
        makeRun(SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME, { id: 1 }),
        makeRun(CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME, { id: 2 }),
      ],
      currentLabels: [REVIEW_REQUIRED_LABELS.BREAKING_CHANGE],
      listRunArtifacts: (runId) => Promise.resolve(artifactsByRun[runId] ?? []),
    });

    expect(cleared.labels).toEqual([]);
    expect(github.rest.issues.removeLabel).toHaveBeenCalledTimes(1);
  });

  it("clears a stale review label when both runs succeed without label artifacts (non-production branch retarget)", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    const artifactsByRun: Record<number, RunArtifactMetadata[]> = {
      1: [{ name: "job-summary" }],
      2: [{ name: "job-summary" }],
    };

    const result = await reconcileBreakingChangeLabels({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      workflowRuns: [
        makeRun(SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME, {
          id: 1,
          conclusion: CheckConclusion.SUCCESS,
        }),
        makeRun(CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME, {
          id: 2,
          conclusion: CheckConclusion.SUCCESS,
        }),
      ],
      currentLabels: [REVIEW_REQUIRED_LABELS.BREAKING_CHANGE],
      listRunArtifacts: (runId) => Promise.resolve(artifactsByRun[runId] ?? []),
    });

    expect(result.errors).toEqual([]);
    expect(result.labels).toEqual([]);
    expect(github.rest.issues.removeLabel).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "specs",
      issue_number: 42,
      name: REVIEW_REQUIRED_LABELS.BREAKING_CHANGE,
    });
  });

  it("isolates label API failures and keeps returned labels consistent with applied mutations", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    github.rest.issues.addLabels.mockRejectedValue(new Error("secondary rate limit"));

    const result = await reconcileBreakingChangeLabels({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      workflowRuns: [
        makeRun(SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME, { id: 1 }),
        makeRun(CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME, { id: 2 }),
      ],
      currentLabels: [],
      listRunArtifacts: () =>
        Promise.resolve([{ name: `${REVIEW_REQUIRED_LABELS.BREAKING_CHANGE}=true` }]),
    });

    expect(result.labels).toEqual([]);
    expect(result.errors.map((e) => e.message)).toEqual(["secondary rate limit"]);
  });

  it("preserves VersioningReviewRequired when adding BreakingChangeReviewRequired fails", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    github.rest.issues.addLabels.mockRejectedValue(new Error("label API failure"));
    const artifactsByRun: Record<number, RunArtifactMetadata[]> = {
      1: [
        { name: `${REVIEW_REQUIRED_LABELS.BREAKING_CHANGE}=true` },
        { name: `${REVIEW_REQUIRED_LABELS.VERSIONING}=false` },
      ],
      2: [
        { name: `${REVIEW_REQUIRED_LABELS.BREAKING_CHANGE}=false` },
        { name: `${REVIEW_REQUIRED_LABELS.VERSIONING}=false` },
      ],
    };

    const result = await reconcileBreakingChangeLabels({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      workflowRuns: [
        makeRun(SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME, { id: 1 }),
        makeRun(CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME, { id: 2 }),
      ],
      currentLabels: [REVIEW_REQUIRED_LABELS.VERSIONING],
      listRunArtifacts: (runId) => Promise.resolve(artifactsByRun[runId] ?? []),
    });

    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(result.labels).toEqual([REVIEW_REQUIRED_LABELS.VERSIONING]);
    expect(result.errors.map((e) => e.message)).toEqual(["label API failure"]);
  });

  it("suppresses adding VersioningReviewRequired while an existing BreakingChangeReviewRequired cannot be cleared", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    const artifactsByRun: Record<number, RunArtifactMetadata[]> = {
      1: [
        { name: `${REVIEW_REQUIRED_LABELS.BREAKING_CHANGE}=false` },
        { name: `${REVIEW_REQUIRED_LABELS.VERSIONING}=true` },
      ],
      2: [{ name: "job-summary" }],
    };

    const result = await reconcileBreakingChangeLabels({
      github,
      core,
      owner: "Azure",
      repo: "specs",
      issueNumber: 42,
      workflowRuns: [
        makeRun(SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME, { id: 1 }),
        makeRun(CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME, {
          id: 2,
          conclusion: CheckConclusion.FAILURE,
        }),
      ],
      currentLabels: [REVIEW_REQUIRED_LABELS.BREAKING_CHANGE],
      listRunArtifacts: (runId) => Promise.resolve(artifactsByRun[runId] ?? []),
    });

    expect(result.errors).toEqual([]);
    expect(result.labels).toEqual([REVIEW_REQUIRED_LABELS.BREAKING_CHANGE]);
    expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
  });
});
