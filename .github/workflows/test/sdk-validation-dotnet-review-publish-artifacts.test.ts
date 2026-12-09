import { describe, expect, it } from "vitest";
import { selectSdkReviewArtifacts } from "../src/sdk-validation-dotnet-review-publish-artifacts.ts";

describe("selectSdkReviewArtifacts", () => {
  it("reuses the latest complete artifacts when only downstream jobs are rerun", () => {
    const selection = selectSdkReviewArtifacts({
      artifacts: [
        {
          expired: false,
          name: "sdk-review-publication-context-456-attempt-1",
        },
        {
          expired: false,
          name: "sdk-review-publication-context-456-attempt-2",
        },
        {
          expired: false,
          name: "sdk-review-result-workflow-123-attempt-1",
        },
        {
          expired: false,
          name: "sdk-review-trusted-context-123-attempt-1",
        },
        {
          expired: false,
          name: "sdk-review-result-workflow-123-attempt-2",
        },
        {
          expired: false,
          name: "sdk-review-trusted-context-123-attempt-2",
        },
      ],
      workflowRunAttempt: 3,
      workflowRunId: 456,
    });

    expect(selection).toEqual({
      publicationContextArtifactName: "sdk-review-publication-context-456-attempt-2",
      resultArtifactName: "sdk-review-result-workflow-123-attempt-2",
      trustedContextArtifactName: "sdk-review-trusted-context-123-attempt-2",
      validatedResultAvailable: true,
    });
  });

  it("does not reuse an earlier result when the review reruns without finishing", () => {
    const selection = selectSdkReviewArtifacts({
      artifacts: [
        {
          expired: false,
          name: "sdk-review-publication-context-456-attempt-1",
        },
        {
          expired: false,
          name: "sdk-review-publication-context-456-attempt-2",
        },
        {
          expired: false,
          name: "sdk-review-result-workflow-123-attempt-1",
        },
        {
          expired: false,
          name: "sdk-review-trusted-context-123-attempt-1",
        },
      ],
      workflowRunAttempt: 2,
      workflowRunId: 456,
    });

    expect(selection.resultArtifactName).toBe("");
    expect(selection.trustedContextArtifactName).toBe("");
    expect(selection.validatedResultAvailable).toBe(false);
  });

  it("ignores expired and other-attempt result artifacts", () => {
    const selection = selectSdkReviewArtifacts({
      artifacts: [
        {
          expired: false,
          name: "sdk-review-publication-context-456-attempt-1",
        },
        {
          expired: false,
          name: "sdk-review-result-workflow-123-attempt-1",
        },
        {
          expired: true,
          name: "sdk-review-trusted-context-123-attempt-2",
        },
      ],
      workflowRunAttempt: 2,
      workflowRunId: 456,
    });

    expect(selection.resultArtifactName).toBe("");
    expect(selection.trustedContextArtifactName).toBe("");
    expect(selection.validatedResultAvailable).toBe(false);
  });

  it("rejects duplicate artifacts for the selected attempt", () => {
    expect(() =>
      selectSdkReviewArtifacts({
        artifacts: [
          {
            expired: false,
            name: "sdk-review-publication-context-456-attempt-2",
          },
          {
            expired: false,
            name: "sdk-review-publication-context-456-attempt-2",
          },
        ],
        workflowRunAttempt: 2,
        workflowRunId: 456,
      }),
    ).toThrow("Expected at most one publication context");
  });
});
