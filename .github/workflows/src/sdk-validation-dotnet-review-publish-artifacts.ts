export type SdkReviewArtifact = {
  expired: boolean;
  name: string;
};

export type SdkReviewArtifactSelection = {
  publicationContextArtifactName: string;
  resultArtifactName: string;
  trustedContextArtifactName: string;
  validatedResultAvailable: boolean;
};

function requirePositiveSafeInteger(value: number, label: string): void {
  if (!Number.isSafeInteger(value) || value < 1) {
    throw new Error(`Invalid ${label}: ${JSON.stringify(value)}`);
  }
}

export function selectSdkReviewArtifacts(params: {
  artifacts: SdkReviewArtifact[];
  workflowConclusion: string;
  workflowRunAttempt: number;
  workflowRunId: number;
}): SdkReviewArtifactSelection {
  const { artifacts, workflowConclusion, workflowRunAttempt, workflowRunId } = params;
  requirePositiveSafeInteger(workflowRunId, "workflow run ID");
  requirePositiveSafeInteger(workflowRunAttempt, "workflow run attempt");

  const attemptSuffix = `-attempt-${workflowRunAttempt}`;
  const unexpiredArtifacts = artifacts.filter((artifact) => !artifact.expired);
  const currentAttemptArtifacts = unexpiredArtifacts.filter((artifact) =>
    artifact.name.endsWith(attemptSuffix),
  );
  const contextArtifacts = unexpiredArtifacts
    .map((artifact) => ({
      artifact,
      match: artifact.name.match(/^sdk-review-publication-context-(\d+)-attempt-(\d+)$/),
    }))
    .filter(({ match }) => {
      if (!match) {
        return false;
      }
      const runId = Number(match[1]);
      const runAttempt = Number(match[2]);
      return (
        Number.isSafeInteger(runId) &&
        Number.isSafeInteger(runAttempt) &&
        runId === workflowRunId &&
        runAttempt <= workflowRunAttempt
      );
    })
    .sort((left, right) => Number(right.match?.[2]) - Number(left.match?.[2]));
  const selectedContextAttempt = contextArtifacts[0]?.match?.[2];
  const selectedContextArtifacts = contextArtifacts.filter(
    ({ match }) => match?.[2] === selectedContextAttempt,
  );
  const resultArtifacts = currentAttemptArtifacts.filter((artifact) =>
    artifact.name.startsWith("sdk-review-result-workflow-"),
  );
  const trustedContextArtifacts = currentAttemptArtifacts.filter((artifact) =>
    artifact.name.startsWith("sdk-review-trusted-context-"),
  );
  if (selectedContextArtifacts.length > 1) {
    throw new Error(
      `Expected at most one publication context for attempt ${selectedContextAttempt}, found ${selectedContextArtifacts.length}`,
    );
  }
  if (resultArtifacts.length > 1) {
    throw new Error(`Expected at most one validated result, found ${resultArtifacts.length}`);
  }
  if (trustedContextArtifacts.length > 1) {
    throw new Error(
      `Expected at most one trusted review context, found ${trustedContextArtifacts.length}`,
    );
  }

  return {
    publicationContextArtifactName: selectedContextArtifacts[0]?.artifact.name ?? "",
    resultArtifactName: resultArtifacts[0]?.name ?? "",
    trustedContextArtifactName: trustedContextArtifacts[0]?.name ?? "",
    validatedResultAvailable:
      workflowConclusion === "success" &&
      resultArtifacts.length === 1 &&
      trustedContextArtifacts.length === 1,
  };
}
