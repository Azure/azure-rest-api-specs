import { describe, expect, it } from "vitest";
import type { RunArtifactMetadata } from "@azure-tools/github-core/artifacts";
import type { WorkflowRuns } from "@azure-tools/github-core/github";
import { createMockCore, createMockGithub } from "@azure-tools/github-core/test/mocks";
import { REVIEW_REQUIRED_LABELS } from "../../../shared/src/breaking-change.ts";
import { CheckConclusion, CheckStatus } from "../../../shared/src/github.ts";
import {
  CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME,
  reconcileBreakingChangeLabels,
  SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME,
} from "../../src/summarize-checks/breaking-change-labels.ts";

const { BREAKING_CHANGE: BC, VERSIONING: VER } = REVIEW_REQUIRED_LABELS;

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

function decisionArtifacts(bc: boolean, ver: boolean): RunArtifactMetadata[] {
  return [{ name: `${BC}=${bc}` }, { name: `${VER}=${ver}` }];
}

async function runReconcile({
  workflowRuns = [
    makeRun(SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME, { id: 1 }),
    makeRun(CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME, { id: 2 }),
  ],
  artifactsByRun = {},
  currentLabels = [],
  github = createMockGithub(),
}: {
  workflowRuns?: WorkflowRuns;
  artifactsByRun?: Record<number, RunArtifactMetadata[]>;
  currentLabels?: string[];
  github?: ReturnType<typeof createMockGithub>;
}) {
  const queriedRunIds: number[] = [];
  const result = await reconcileBreakingChangeLabels({
    github,
    core: createMockCore(),
    owner: "Azure",
    repo: "specs",
    issueNumber: 42,
    workflowRuns,
    currentLabels,
    listRunArtifacts: (runId) => {
      queriedRunIds.push(runId);
      return Promise.resolve(artifactsByRun[runId] ?? []);
    },
  });
  return { result, github, queriedRunIds };
}

describe("reconcileBreakingChangeLabels", () => {
  it("applies BreakingChangeReviewRequired precedence over VersioningReviewRequired", async () => {
    const { result, github } = await runReconcile({
      artifactsByRun: { 1: decisionArtifacts(false, true), 2: decisionArtifacts(true, false) },
      currentLabels: [VER],
    });

    expect(result).toEqual({ labels: [BC], errors: [] });
    expect(github.rest.issues.addLabels).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "specs",
      issue_number: 42,
      labels: [BC],
    });
    expect(github.rest.issues.removeLabel).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "specs",
      issue_number: 42,
      name: VER,
    });
    expect(github.rest.issues.addLabels.mock.invocationCallOrder[0]).toBeLessThan(
      github.rest.issues.removeLabel.mock.invocationCallOrder[0],
    );
  });

  it("adds VersioningReviewRequired on an unlabeled PR and replaces BreakingChangeReviewRequired when breaking-change is false", async () => {
    const artifactsByRun = {
      1: decisionArtifacts(false, true),
      2: decisionArtifacts(false, false),
    };

    const unlabeled = await runReconcile({ artifactsByRun });
    expect(unlabeled.result).toEqual({ labels: [VER], errors: [] });
    expect(unlabeled.github.rest.issues.addLabels).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "specs",
      issue_number: 42,
      labels: [VER],
    });
    expect(unlabeled.github.rest.issues.removeLabel).not.toHaveBeenCalled();

    const replaced = await runReconcile({ artifactsByRun, currentLabels: [BC] });
    expect(replaced.result).toEqual({ labels: [VER], errors: [] });
    expect(replaced.github.rest.issues.addLabels).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "specs",
      issue_number: 42,
      labels: [VER],
    });
    expect(replaced.github.rest.issues.removeLabel).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "specs",
      issue_number: 42,
      name: BC,
    });
    expect(replaced.github.rest.issues.addLabels.mock.invocationCallOrder[0]).toBeLessThan(
      replaced.github.rest.issues.removeLabel.mock.invocationCallOrder[0],
    );
  });

  it("prefers the newest non-expired artifact when a rerun on the same run_id flips =true to =false", async () => {
    const { result, github } = await runReconcile({
      artifactsByRun: {
        // Attempt 1 uploaded =true; Attempt 2 uploaded =false later.
        1: [
          { id: 10, name: `${BC}=true`, updated_at: "2026-01-01T00:00:00Z" },
          { id: 11, name: `${BC}=false`, updated_at: "2026-01-01T00:05:00Z" },
          { id: 12, name: `${VER}=false`, updated_at: "2026-01-01T00:05:00Z" },
        ],
        // Same timestamp tie-broken by higher artifact id.
        2: [
          { id: 20, name: `${BC}=true`, updated_at: "2026-01-01T00:05:00Z" },
          { id: 21, name: `${BC}=false`, updated_at: "2026-01-01T00:05:00Z" },
          { id: 22, name: `${VER}=false`, updated_at: "2026-01-01T00:05:00Z" },
        ],
      },
      currentLabels: [BC],
    });

    expect(result).toEqual({ labels: [], errors: [] });
    expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
    expect(github.rest.issues.removeLabel).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "specs",
      issue_number: 42,
      name: BC,
    });
  });

  it("handles incomplete or cancelled siblings: preserves existing labels until both complete, but adds from a completed positive run", async () => {
    // In-progress newer rerun prevents consulting the superseded completed run or clearing BC.
    const pending = await runReconcile({
      workflowRuns: [
        makeRun(SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME, { id: 1 }),
        makeRun(CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME, { id: 2 }),
        makeRun(CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME, {
          id: 3,
          status: CheckStatus.IN_PROGRESS,
          conclusion: null,
          updated_at: "2026-01-01T01:00:00Z",
        }),
      ],
      artifactsByRun: { 1: decisionArtifacts(false, false) },
      currentLabels: [BC],
    });
    expect(pending.queriedRunIds).toEqual([1]);
    expect(pending.result).toEqual({ labels: [BC], errors: [] });
    expect(pending.github.rest.issues.removeLabel).not.toHaveBeenCalled();

    // Positive completed run still adds BC when sibling is in progress or cancelled.
    for (const sibling of [
      { status: CheckStatus.IN_PROGRESS, conclusion: null },
      { status: CheckStatus.COMPLETED, conclusion: CheckConclusion.CANCELLED },
    ]) {
      const positive = await runReconcile({
        workflowRuns: [
          makeRun(SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME, {
            id: 1,
            conclusion: CheckConclusion.FAILURE,
          }),
          makeRun(CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME, { id: 2, ...sibling }),
        ],
        artifactsByRun: { 1: decisionArtifacts(true, false) },
      });
      expect(positive.queriedRunIds).toEqual([1]);
      expect(positive.result).toEqual({ labels: [BC], errors: [] });
      expect(positive.github.rest.issues.addLabels).toHaveBeenCalledExactlyOnceWith({
        owner: "Azure",
        repo: "specs",
        issue_number: 42,
        labels: [BC],
      });
    }
  });

  it("preserves existing labels on failed job-summary-only runs, and clears them on explicit =false or successful non-production runs", async () => {
    const failed = await runReconcile({
      workflowRuns: [
        makeRun(SWAGGER_BREAKING_CHANGE_WORKFLOW_NAME, {
          id: 1,
          conclusion: CheckConclusion.FAILURE,
        }),
        makeRun(CROSS_VERSION_BREAKING_CHANGE_WORKFLOW_NAME, { id: 2 }),
      ],
      artifactsByRun: { 1: [{ name: "job-summary" }], 2: decisionArtifacts(false, false) },
      currentLabels: [BC],
    });
    expect(failed.result).toEqual({ labels: [BC], errors: [] });
    expect(failed.github.rest.issues.removeLabel).not.toHaveBeenCalled();

    const explicitFalse = await runReconcile({
      artifactsByRun: { 1: decisionArtifacts(false, false), 2: decisionArtifacts(false, false) },
      currentLabels: [BC],
    });
    expect(explicitFalse.result).toEqual({ labels: [], errors: [] });
    expect(explicitFalse.github.rest.issues.removeLabel).toHaveBeenCalledTimes(1);

    const nonProdSuccess = await runReconcile({
      artifactsByRun: { 1: [{ name: "job-summary" }], 2: [{ name: "job-summary" }] },
      currentLabels: [BC],
    });
    expect(nonProdSuccess.result).toEqual({ labels: [], errors: [] });
    expect(nonProdSuccess.github.rest.issues.removeLabel).toHaveBeenCalledTimes(1);
  });

  it("isolates label API failures without dropping superseded labels or mutating returned labels", async () => {
    const github = createMockGithub();
    github.rest.issues.addLabels.mockRejectedValue(new Error("label API failure"));

    const { result } = await runReconcile({
      github,
      artifactsByRun: { 1: decisionArtifacts(true, false), 2: decisionArtifacts(false, false) },
      currentLabels: [VER],
    });

    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(result.labels).toEqual([VER]);
    expect(result.errors.map((e) => e.message)).toEqual(["label API failure"]);
  });
});
