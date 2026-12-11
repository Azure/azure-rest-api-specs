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

type AttemptArtifact = {
  artifact: SdkReviewArtifact;
  attempt: number;
};

function requirePositiveSafeInteger(value: number, label: string): void {
  if (!Number.isSafeInteger(value) || value < 1) {
    throw new Error(`Invalid ${label}: ${JSON.stringify(value)}`);
  }
}

function getAttemptArtifacts(
  artifacts: SdkReviewArtifact[],
  pattern: RegExp,
  maximumAttempt: number,
): AttemptArtifact[] {
  return artifacts.flatMap((artifact) => {
    const match = artifact.name.match(pattern);
    if (!match) {
      return [];
    }
    const attempt = Number(match[1]);
    return Number.isSafeInteger(attempt) && attempt <= maximumAttempt
      ? [{ artifact, attempt }]
      : [];
  });
}

function selectResultAttempt(
  resultArtifacts: AttemptArtifact[],
  trustedContextArtifacts: AttemptArtifact[],
  currentAttempt: number,
  currentReviewAttemptStarted: boolean,
): number {
  const hasCurrentAttemptArtifacts = [...resultArtifacts, ...trustedContextArtifacts].some(
    ({ attempt }) => attempt === currentAttempt,
  );
  if (currentReviewAttemptStarted || hasCurrentAttemptArtifacts) {
    return currentAttempt;
  }

  const resultAttempts = new Set(resultArtifacts.map(({ attempt }) => attempt));
  return (
    trustedContextArtifacts
      .map(({ attempt }) => attempt)
      .filter((attempt) => resultAttempts.has(attempt))
      .sort((left, right) => right - left)[0] ?? currentAttempt
  );
}

export function selectSdkReviewArtifacts(params: {
  artifacts: SdkReviewArtifact[];
  workflowRunAttempt: number;
  workflowRunId: number;
}): SdkReviewArtifactSelection {
  const { artifacts, workflowRunAttempt, workflowRunId } = params;
  requirePositiveSafeInteger(workflowRunId, "workflow run ID");
  requirePositiveSafeInteger(workflowRunAttempt, "workflow run attempt");

  const unexpiredArtifacts = artifacts.filter((artifact) => !artifact.expired);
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
  const resultArtifacts = getAttemptArtifacts(
    unexpiredArtifacts,
    /^sdk-review-result-workflow-\d+-attempt-(\d+)$/,
    workflowRunAttempt,
  );
  const trustedContextArtifacts = getAttemptArtifacts(
    unexpiredArtifacts,
    /^sdk-review-trusted-context-\d+-attempt-(\d+)$/,
    workflowRunAttempt,
  );
  const selectedResultAttempt = selectResultAttempt(
    resultArtifacts,
    trustedContextArtifacts,
    workflowRunAttempt,
    Number(selectedContextAttempt) === workflowRunAttempt,
  );
  const selectedResultArtifacts = resultArtifacts.filter(
    ({ attempt }) => attempt === selectedResultAttempt,
  );
  const selectedTrustedContextArtifacts = trustedContextArtifacts.filter(
    ({ attempt }) => attempt === selectedResultAttempt,
  );
  if (selectedContextArtifacts.length > 1) {
    throw new Error(
      `Expected at most one publication context for attempt ${selectedContextAttempt}, found ${selectedContextArtifacts.length}`,
    );
  }
  if (selectedResultArtifacts.length > 1) {
    throw new Error(
      `Expected at most one validated result for attempt ${selectedResultAttempt}, found ${selectedResultArtifacts.length}`,
    );
  }
  if (selectedTrustedContextArtifacts.length > 1) {
    throw new Error(
      `Expected at most one trusted review context for attempt ${selectedResultAttempt}, found ${selectedTrustedContextArtifacts.length}`,
    );
  }

  return {
    publicationContextArtifactName: selectedContextArtifacts[0]?.artifact.name ?? "",
    resultArtifactName: selectedResultArtifacts[0]?.artifact.name ?? "",
    trustedContextArtifactName: selectedTrustedContextArtifacts[0]?.artifact.name ?? "",
    validatedResultAvailable:
      selectedResultArtifacts.length === 1 && selectedTrustedContextArtifacts.length === 1,
  };
}
