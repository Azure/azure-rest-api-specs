import { describe, expect, it, vi } from "vitest";
import { createMockCore, createMockGithub } from "@azure-tools/github-core/test/mocks";
import type { GitHubScriptArgs } from "@azure-tools/github-core/github";
import {
  createArmQuotaRecoveryRecord,
  findArmQuotaRecoveryRuns,
  isArmQuotaRecoveryDue,
  parseArmQuotaRecoveryRecord,
  recoverArmQuotaReview,
} from "../../src/arm-review/arm-review-quota-recovery.ts";

const now = Date.parse("2026-11-30T12:00:00Z");
const identity = {
  repository: "Azure/azure-rest-api-specs",
  pullNumber: 123,
  headSha: "a".repeat(40),
  reservationUrl: "https://github.com/Azure/azure-rest-api-specs/actions/runs/456",
  sourceRunId: 789,
  sourceRunAttempt: 1,
  recoveryAttempt: 0 as const,
};

function quotaError() {
  return {
    response: {
      status: 403,
      headers: {
        "x-ratelimit-remaining": "0",
        "x-ratelimit-reset": String((now + 30 * 60_000) / 1000),
        "x-ratelimit-resource": "core",
      },
    },
  };
}

describe("bounded ARM quota recovery evidence", () => {
  it("records a confirmed primary quota denial without using error-message text", () => {
    const record = createArmQuotaRecoveryRecord(quotaError(), identity, now);
    expect(record).toEqual({
      ...identity,
      version: 1,
      stage: "resolve-target",
      observedAt: now,
      resetAt: now + 30 * 60_000,
    });
    expect(parseArmQuotaRecoveryRecord(record)).toEqual(record);
  });

  it.each([null, {}, new Error("API rate limit exceeded"), { response: { status: 403 } }])(
    "does not convert unproven failures into automatic retries: %j",
    (error) => {
      expect(createArmQuotaRecoveryRecord(error, identity, now)).toBeUndefined();
    },
  );

  it.each([
    { status: 401 },
    { status: 404 },
    { status: 500 },
    { headers: { "x-ratelimit-remaining": "1", "x-ratelimit-reset": "1796043600" } },
    { headers: { "x-ratelimit-remaining": "0", "x-ratelimit-reset": "bad" } },
    { headers: { "retry-after": "60" } },
  ])("rejects unrelated authorization, capacity, and secondary-limit errors: %j", (change) => {
    const error = quotaError();
    expect(
      createArmQuotaRecoveryRecord({ response: { ...error.response, ...change } }, identity, now),
    ).toBeUndefined();
  });

  it("accepts case-insensitive HTTP headers", () => {
    const error = quotaError();
    error.response.headers = Object.fromEntries(
      Object.entries(error.response.headers).map(([name, value]) => [name.toUpperCase(), value]),
    ) as typeof error.response.headers;
    expect(createArmQuotaRecoveryRecord(error, identity, now)).toBeDefined();
  });

  it("preserves retry-startup quota evidence for terminal cleanup only", () => {
    const record = createArmQuotaRecoveryRecord(
      quotaError(),
      { ...identity, recoveryAttempt: 1 },
      now,
    );
    expect(record?.recoveryAttempt).toBe(1);
    expect(parseArmQuotaRecoveryRecord(record)).toEqual(record);
  });

  it.each([
    { recoveryAttempt: 2 },
    { stage: "publish-result" },
    { sourceRunId: 0 },
    { pullNumber: 1.5 },
    { headSha: "main" },
    { resetAt: now },
    { resetAt: now + 91 * 60_000 },
    { reservationUrl: "https://evil.example/Azure/azure-rest-api-specs/actions/runs/456" },
    { reservationUrl: "https://github.com/other/repo/actions/runs/456" },
    { reservationUrl: "https://github.com/Azure/azure-rest-api-specs/actions/runs/456?extra=1" },
  ])("rejects unsafe or unbounded recovery records: %j", (change) => {
    const record = createArmQuotaRecoveryRecord(quotaError(), identity, now);
    expect(record).toBeDefined();
    expect(() => parseArmQuotaRecoveryRecord({ ...record, ...change })).toThrow();
  });

  it("waits through reset plus a safety margin and expires stale evidence", () => {
    const record = createArmQuotaRecoveryRecord(quotaError(), identity, now);
    if (!record) throw new Error("Expected quota record");
    expect(isArmQuotaRecoveryDue(record, record.resetAt + 59_999)).toBe(false);
    expect(isArmQuotaRecoveryDue(record, record.resetAt + 60_000)).toBe(true);
    expect(isArmQuotaRecoveryDue(record, now + 6 * 60 * 60_000)).toBe(true);
    expect(isArmQuotaRecoveryDue(record, now + 6 * 60 * 60_000 + 1)).toBe(false);
  });
});

function recoveryFixture(recoveryAttempt: 0 | 1 = 0) {
  const github = createMockGithub();
  const core = createMockCore();
  const context = {
    repo: { owner: "Azure", repo: "azure-rest-api-specs" },
    serverUrl: "https://github.com",
    runId: 999,
  } as GitHubScriptArgs["context"];
  const source = {
    path: ".github/workflows/arm-api-review.lock.yml",
    event: "workflow_dispatch",
    status: "completed",
    conclusion: "failure",
    run_attempt: 1,
    actor: { login: "github-actions[bot]" },
    triggering_actor: { login: "github-actions[bot]" },
    repository: { full_name: identity.repository },
    head_repository: { full_name: identity.repository },
    head_branch: "main",
  };
  const pull = {
    state: "open",
    draft: false,
    head: { sha: identity.headSha },
    base: { repo: { default_branch: "main" } },
    labels: ["ARMReview", "WaitForARMFeedback", "ARMInitialReviewRequested"].map((name) => ({
      name,
    })),
  };
  const pending = {
    context: "ARM Semantic Review",
    state: "pending",
    target_url: identity.reservationUrl,
    updated_at: new Date(now).toISOString(),
  };
  github.rest.actions.getWorkflowRun.mockResolvedValue({ data: source });
  github.rest.pulls.get.mockResolvedValue({ data: pull });
  github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
    data: { statuses: [pending], total_count: 1 },
  });
  const record = createArmQuotaRecoveryRecord(quotaError(), { ...identity, recoveryAttempt }, now);
  if (!record) throw new Error("Expected quota record");
  const args = { github, context, core };
  return {
    ...args,
    args,
    source,
    pull,
    pending,
    record,
    run: (dryRun = false) =>
      recoverArmQuotaReview(args, record, identity.sourceRunId, dryRun, record.resetAt + 60_000),
  };
}

describe("one bounded automatic ARM startup recovery", () => {
  it("reserves the unchanged head before one dispatch with recovery attempt 1", async () => {
    const { github, run } = recoveryFixture();
    expect(await run()).toBe(true);
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({
        sha: identity.headSha,
        state: "pending",
        target_url: "https://github.com/Azure/azure-rest-api-specs/actions/runs/999",
      }),
    );
    expect(github.rest.actions.createWorkflowDispatch).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "azure-rest-api-specs",
      workflow_id: "arm-api-review.lock.yml",
      ref: "main",
      inputs: {
        pr_number: "123",
        head_sha: identity.headSha,
        reservation_url: "https://github.com/Azure/azure-rest-api-specs/actions/runs/999",
        quota_recovery_attempt: "1",
      },
    });
    expect(github.rest.repos.createCommitStatus.mock.invocationCallOrder[0]).toBeLessThan(
      github.rest.actions.createWorkflowDispatch.mock.invocationCallOrder[0],
    );
    expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
  });

  it("does not write or dispatch in dry-run mode", async () => {
    const { github, run } = recoveryFixture();
    expect(await run(true)).toBe(false);
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
    expect(github.rest.actions.deleteArtifact).not.toHaveBeenCalled();
  });

  it("retires only its temporary evidence after dispatch so old records cannot starve the batch", async () => {
    const { github, run } = recoveryFixture();
    github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({
      data: {
        artifacts: [
          { id: 12, name: "arm-review-quota-recovery", expired: false },
          { id: 13, name: "other-review-evidence", expired: false },
        ],
      },
    });
    expect(await run()).toBe(true);
    expect(github.rest.actions.deleteArtifact).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "azure-rest-api-specs",
      artifact_id: 12,
    });
    expect(github.rest.actions.createWorkflowDispatch.mock.invocationCallOrder[0]).toBeLessThan(
      github.rest.actions.deleteArtifact.mock.invocationCallOrder[0],
    );
  });

  it("retains not-yet-due evidence without reading or mutating GitHub", async () => {
    const { github, args, record } = recoveryFixture();
    expect(
      await recoverArmQuotaReview(args, record, identity.sourceRunId, false, record.resetAt),
    ).toBe(false);
    expect(github.rest.actions.getWorkflowRun).not.toHaveBeenCalled();
    expect(github.rest.actions.deleteArtifact).not.toHaveBeenCalled();
  });

  it.each([
    { event: "pull_request" },
    { status: "in_progress" },
    { conclusion: "success" },
    { run_attempt: 2 },
    { path: ".github/workflows/other.yml" },
    { actor: { login: "external-user" } },
    { triggering_actor: { login: "maintainer" } },
    { repository: { full_name: "other/repo" } },
    { head_repository: null },
  ])("rejects an untrusted, rerun, or active source: %j", async (change) => {
    const { github, source, run } = recoveryFixture();
    github.rest.actions.getWorkflowRun.mockResolvedValue({ data: { ...source, ...change } });
    expect(await run()).toBe(false);
    expect(github.rest.pulls.get).not.toHaveBeenCalled();
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
  });

  it.each([
    { state: "closed" },
    { draft: true },
    { head: { sha: "b".repeat(40) } },
    { labels: [] },
    ...[
      "NotReadyForARMReview",
      "ARMChangesRequested",
      "ARMFeedbackDelivered",
      "ARMManualSignoffRequired",
      "ARMSignedOff",
      "skip-arm-review",
    ].map((name) => ({
      labels: ["ARMReview", "WaitForARMFeedback", "ARMInitialReviewRequested", name].map(
        (name) => ({ name }),
      ),
    })),
  ])("does not restart a changed, unready, held, or signed-off PR: %j", async (change) => {
    const { github, pull, run } = recoveryFixture();
    github.rest.pulls.get.mockResolvedValue({ data: { ...pull, ...change } });
    expect(await run()).toBe(false);
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
  });

  it.each([
    { state: "success" },
    { state: "failure" },
    { state: "error" },
    { target_url: "https://github.com/Azure/azure-rest-api-specs/actions/runs/1000/attempts/1" },
  ])("preserves completed or superseding semantic evidence: %j", async (change) => {
    const { github, pending, run } = recoveryFixture();
    github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
      data: { statuses: [{ ...pending, ...change }], total_count: 1 },
    });
    expect(await run()).toBe(false);
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });

  it("rechecks the head before reservation", async () => {
    const { github, pull, run } = recoveryFixture();
    github.rest.pulls.get
      .mockResolvedValueOnce({ data: pull })
      .mockResolvedValueOnce({ data: { ...pull, head: { sha: "b".repeat(40) } } });
    expect(await run()).toBe(false);
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });

  it("does not dispatch when the reservation write fails", async () => {
    const { github, run } = recoveryFixture();
    github.rest.repos.createCommitStatus.mockRejectedValue(new Error("Quota still exhausted"));
    await expect(run()).rejects.toThrow("Quota still exhausted");
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
  });

  it("cleans up a reservation saved before its response fails without dispatching", async () => {
    const { github, pending, run } = recoveryFixture();
    github.rest.repos.createCommitStatus.mockImplementationOnce(
      ({ target_url }: { target_url?: string }) => {
        pending.target_url = target_url ?? "";
        return Promise.reject(new Error("Reservation response lost"));
      },
    );
    await expect(run()).rejects.toThrow("Reservation response lost");
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledTimes(2);
    expect(github.rest.repos.createCommitStatus).toHaveBeenLastCalledWith(
      expect.objectContaining({ state: "error", target_url: pending.target_url }),
    );
    expect(github.rest.actions.deleteArtifact).not.toHaveBeenCalled();
  });

  it("preserves a newer review after an ambiguous reservation response", async () => {
    const { github, pending, run } = recoveryFixture();
    github.rest.repos.createCommitStatus.mockImplementationOnce(() => {
      pending.target_url =
        "https://github.com/Azure/azure-rest-api-specs/actions/runs/1000/attempts/1";
      return Promise.reject(new Error("Reservation response lost"));
    });
    await expect(run()).rejects.toThrow("Reservation response lost");
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledOnce();
  });

  it("reports both an ambiguous reservation failure and a failed ownership check", async () => {
    const { github, pending, run } = recoveryFixture();
    const reservationError = new Error("Reservation response lost");
    const cleanupError = new Error("Status lookup unavailable");
    github.rest.repos.getCombinedStatusForRef
      .mockResolvedValueOnce({ data: { statuses: [pending], total_count: 1 } })
      .mockResolvedValueOnce({ data: { statuses: [pending], total_count: 1 } })
      .mockRejectedValue(cleanupError);
    github.rest.repos.createCommitStatus.mockImplementationOnce(
      ({ target_url }: { target_url?: string }) => {
        pending.target_url = target_url ?? "";
        return Promise.reject(reservationError);
      },
    );
    await expect(run()).rejects.toMatchObject({
      errors: [reservationError, cleanupError],
      cause: cleanupError,
    });
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
    expect(github.rest.actions.deleteArtifact).not.toHaveBeenCalled();
  });

  it("cannot repeat a handoff after its reservation supersedes the original", async () => {
    const { github, pending, run } = recoveryFixture();
    github.rest.repos.createCommitStatus.mockImplementationOnce(() => {
      pending.target_url = "https://github.com/Azure/azure-rest-api-specs/actions/runs/999";
      return Promise.resolve();
    });
    expect(await run()).toBe(true);
    expect(await run()).toBe(false);
    expect(github.rest.actions.createWorkflowDispatch).toHaveBeenCalledOnce();
  });

  it("does not repeat an ambiguous dispatch response after reserving the retry", async () => {
    const { github, pending, run } = recoveryFixture();
    github.rest.repos.createCommitStatus.mockImplementationOnce(() => {
      pending.target_url = "https://github.com/Azure/azure-rest-api-specs/actions/runs/999";
      return Promise.resolve();
    });
    github.rest.actions.createWorkflowDispatch.mockRejectedValue(new Error("Dispatch timed out"));
    await expect(run()).rejects.toThrow("Dispatch timed out");
    expect(github.rest.repos.createCommitStatus).toHaveBeenLastCalledWith(
      expect.objectContaining({ state: "error", target_url: pending.target_url }),
    );
    expect(await run()).toBe(false);
    expect(github.rest.actions.createWorkflowDispatch).toHaveBeenCalledOnce();
  });

  it("does not clean up a newer review that took ownership during a failed dispatch", async () => {
    const { github, pending, run } = recoveryFixture();
    github.rest.actions.createWorkflowDispatch.mockImplementationOnce(() => {
      pending.target_url =
        "https://github.com/Azure/azure-rest-api-specs/actions/runs/1000/attempts/1";
      return Promise.reject(new Error("Dispatch timed out"));
    });
    await expect(run()).rejects.toThrow("Dispatch timed out");
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledOnce();
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalledWith(
      expect.objectContaining({ state: "error" }),
    );
  });

  it("preserves a concurrent explicit review before the final reservation write", async () => {
    const { github, pending, run } = recoveryFixture();
    github.rest.repos.getCombinedStatusForRef
      .mockResolvedValueOnce({ data: { statuses: [pending], total_count: 1 } })
      .mockResolvedValueOnce({
        data: {
          statuses: [
            {
              ...pending,
              target_url:
                "https://github.com/Azure/azure-rest-api-specs/actions/runs/1000/attempts/1",
            },
          ],
          total_count: 1,
        },
      });
    expect(await run()).toBe(false);
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
  });
});

describe("terminal cleanup of a quota-denied retry startup", () => {
  it.each([
    "NotReadyForARMReview",
    "ARMChangesRequested",
    "ARMFeedbackDelivered",
    "ARMManualSignoffRequired",
    "ARMSignedOff",
    "skip-arm-review",
  ])(
    "clears only the failed attempt's Pending status before retiring evidence with %s",
    async (label) => {
      const { github, pull, pending, run } = recoveryFixture(1);
      pull.labels.push({ name: label });
      github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({
        data: { artifacts: [{ id: 12, name: "arm-review-quota-recovery", expired: false }] },
      });
      github.rest.repos.createCommitStatus.mockImplementation(({ state }: { state: string }) => {
        pending.state = state;
        return Promise.resolve({ data: {} });
      });
      expect(await run()).toBe(false);
      expect(pending.state).toBe("error");
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledOnce();
      expect(github.rest.actions.deleteArtifact).toHaveBeenCalledExactlyOnceWith({
        owner: "Azure",
        repo: "azure-rest-api-specs",
        artifact_id: 12,
      });
      expect(github.rest.repos.createCommitStatus.mock.invocationCallOrder[0]).toBeLessThan(
        github.rest.actions.deleteArtifact.mock.invocationCallOrder[0],
      );
      expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
      expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
    },
  );

  it.each([{ state: "closed" }, { draft: true }, { labels: [] }])(
    "does not require dispatch readiness to close a failed attempt: %j",
    async (change) => {
      const { github, pull, run } = recoveryFixture(1);
      github.rest.pulls.get.mockResolvedValue({ data: { ...pull, ...change } });
      expect(await run()).toBe(false);
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
        expect.objectContaining({ state: "error", sha: identity.headSha }),
      );
      expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
    },
  );

  it("finishes terminal cleanup when a hold arrives before the final head check", async () => {
    const { github, pull, run } = recoveryFixture(1);
    github.rest.pulls.get.mockResolvedValueOnce({ data: pull }).mockResolvedValueOnce({
      data: { ...pull, labels: [...pull.labels, { name: "NotReadyForARMReview" }] },
    });
    expect(await run()).toBe(false);
    expect(github.rest.pulls.get).toHaveBeenCalledTimes(2);
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({ state: "error", sha: identity.headSha }),
    );
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
  });

  it("preserves a newer owner discovered during held-PR cleanup", async () => {
    const { github, pull, pending, run } = recoveryFixture(1);
    pull.labels.push({ name: "NotReadyForARMReview" });
    github.rest.repos.getCombinedStatusForRef
      .mockResolvedValueOnce({ data: { statuses: [pending], total_count: 1 } })
      .mockResolvedValueOnce({
        data: {
          statuses: [
            {
              ...pending,
              target_url:
                "https://github.com/Azure/azure-rest-api-specs/actions/runs/1000/attempts/1",
            },
          ],
          total_count: 1,
        },
      });
    expect(await run()).toBe(false);
    expect(github.rest.pulls.get).toHaveBeenCalledTimes(2);
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
  });

  it("still rejects cleanup for a different current head", async () => {
    const { github, pull, run } = recoveryFixture(1);
    github.rest.pulls.get.mockResolvedValue({
      data: { ...pull, head: { sha: "b".repeat(40) } },
    });
    expect(await run()).toBe(false);
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
  });

  it("cleans up a quota-denied dispatched retry without allowing a second handoff", async () => {
    const { github, args, pending, run } = recoveryFixture();
    github.rest.repos.createCommitStatus.mockImplementation(
      ({ state, target_url }: { state: string; target_url?: string }) => {
        pending.state = state;
        pending.target_url = target_url ?? "";
        return Promise.resolve({ data: {} });
      },
    );
    expect(await run()).toBe(true);
    const record = createArmQuotaRecoveryRecord(
      quotaError(),
      {
        ...identity,
        sourceRunId: 1001,
        recoveryAttempt: 1,
        reservationUrl: pending.target_url,
      },
      now,
    );
    if (!record) throw new Error("Expected terminal quota record");
    expect(await recoverArmQuotaReview(args, record, 1001, false, record.resetAt + 60_000)).toBe(
      false,
    );
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledTimes(2);
    expect(github.rest.repos.createCommitStatus).toHaveBeenNthCalledWith(
      1,
      expect.objectContaining({ state: "pending" }),
    );
    expect(github.rest.repos.createCommitStatus).toHaveBeenNthCalledWith(
      2,
      expect.objectContaining({ state: "error" }),
    );
    expect(github.rest.actions.createWorkflowDispatch).toHaveBeenCalledOnce();
    expect(pending.state).toBe("error");
    expect(pending.target_url).toBe(
      "https://github.com/Azure/azure-rest-api-specs/actions/runs/1001/attempts/1",
    );
  });

  it("marks its reservation incomplete without reserving or dispatching another review", async () => {
    const { github, run } = recoveryFixture(1);
    expect(await run()).toBe(false);
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({
        sha: identity.headSha,
        state: "error",
        description:
          "Review incomplete: automatic quota retry failed at startup; retry with /arm-review",
        target_url: "https://github.com/Azure/azure-rest-api-specs/actions/runs/789/attempts/1",
      }),
    );
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
    expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
  });

  it("does not clean up before reset plus the safety margin", async () => {
    const { github, args, record } = recoveryFixture(1);
    expect(
      await recoverArmQuotaReview(args, record, identity.sourceRunId, false, record.resetAt),
    ).toBe(false);
    expect(github.rest.actions.getWorkflowRun).not.toHaveBeenCalled();
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
    expect(github.rest.actions.deleteArtifact).not.toHaveBeenCalled();
  });

  it("keeps dry-run cleanup read-only", async () => {
    const { github, run } = recoveryFixture(1);
    expect(await run(true)).toBe(false);
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
    expect(github.rest.actions.deleteArtifact).not.toHaveBeenCalled();
  });

  it.each([
    { state: "success" },
    { state: "failure" },
    { state: "error" },
    { target_url: "https://github.com/Azure/azure-rest-api-specs/actions/runs/1000/attempts/1" },
  ])("does not overwrite completed or newer review evidence: %j", async (change) => {
    const { github, pull, pending, run } = recoveryFixture(1);
    pull.labels.push({ name: "NotReadyForARMReview" });
    github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
      data: { statuses: [{ ...pending, ...change }], total_count: 1 },
    });
    expect(await run()).toBe(false);
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
  });

  it("rejects cleanup evidence from a human-triggered source", async () => {
    const { github, source, run } = recoveryFixture(1);
    github.rest.actions.getWorkflowRun.mockResolvedValue({
      data: { ...source, triggering_actor: { login: "maintainer" } },
    });
    expect(await run()).toBe(false);
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });

  it("preserves held-PR evidence when the cleanup status cannot be published", async () => {
    const { github, pull, run } = recoveryFixture(1);
    pull.labels.push({ name: "NotReadyForARMReview" });
    github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({
      data: { artifacts: [{ id: 12, name: "arm-review-quota-recovery", expired: false }] },
    });
    github.rest.repos.createCommitStatus.mockRejectedValue(new Error("Quota still exhausted"));
    await expect(run()).rejects.toThrow("Quota still exhausted");
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
    expect(github.rest.actions.deleteArtifact).not.toHaveBeenCalled();
  });

  it("retires only its evidence after terminal cleanup succeeds", async () => {
    const { github, run } = recoveryFixture(1);
    github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({
      data: {
        artifacts: [
          { id: 12, name: "arm-review-quota-recovery", expired: false },
          { id: 13, name: "other-review-evidence", expired: false },
        ],
      },
    });
    expect(await run()).toBe(false);
    expect(github.rest.actions.deleteArtifact).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "azure-rest-api-specs",
      artifact_id: 12,
    });
    expect(github.rest.repos.createCommitStatus.mock.invocationCallOrder[0]).toBeLessThan(
      github.rest.actions.deleteArtifact.mock.invocationCallOrder[0],
    );
    expect(github.rest.actions.createWorkflowDispatch).not.toHaveBeenCalled();
  });
});

type DiscoveryArtifact = {
  id: number;
  name: string;
  expired: boolean;
  created_at: string | null;
  workflow_run: { id: number } | null;
};

function discoveryFixture(remaining = 1000) {
  const fixture = recoveryFixture();
  const makeArtifact = (id: number): DiscoveryArtifact => ({
    id,
    name: "arm-review-quota-recovery",
    expired: false,
    created_at: new Date(now).toISOString(),
    workflow_run: { id },
  });
  const pages = [
    Array.from({ length: 20 }, (_, index) => makeArtifact(index + 1)),
    Array.from({ length: 20 }, (_, index) => makeArtifact(index + 21)),
  ];
  const trustedRuns = new Set<number>();
  const artifacts = vi.fn(({ page }: { page: number; per_page: number }) =>
    Promise.resolve({
      data: { artifacts: pages[page - 1] ?? [] },
    }),
  );
  Object.assign(fixture.github.rest, {
    rateLimit: {
      get: vi.fn().mockResolvedValue({ data: { resources: { core: { remaining } } } }),
    },
  });
  Object.assign(fixture.github.rest.actions, { listArtifactsForRepo: artifacts });
  fixture.github.rest.actions.getWorkflowRun.mockImplementation(({ run_id }: { run_id: number }) =>
    Promise.resolve({
      data: {
        ...fixture.source,
        actor: { login: trustedRuns.has(run_id) ? "github-actions[bot]" : "untrusted" },
      },
    }),
  );
  return { ...fixture, pages, artifacts, trustedRuns, makeArtifact };
}

describe("bounded quota recovery discovery", () => {
  it.each([0, 99])(
    "stops discovery before run scans with %i requests remaining",
    async (remaining) => {
      const { github, args } = recoveryFixture();
      const quota = vi.fn().mockResolvedValue({ data: { resources: { core: { remaining } } } });
      const runs = vi.fn();
      Object.assign(github.rest, { rateLimit: { get: quota } });
      Object.assign(github.rest.actions, { listArtifactsForRepo: runs });
      expect(await findArmQuotaRecoveryRuns(args, now)).toEqual([]);
      expect(runs).not.toHaveBeenCalled();
    },
  );

  it("stops after five candidates on the first page", async () => {
    const { github, args, artifacts, trustedRuns } = discoveryFixture();
    for (const id of [1, 2, 3, 4, 5, 6]) trustedRuns.add(id);
    expect(await findArmQuotaRecoveryRuns(args, now)).toEqual([1, 2, 3, 4, 5]);
    expect(github.rest.actions.getWorkflowRun).toHaveBeenCalledTimes(5);
    expect(artifacts).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({
        name: "arm-review-quota-recovery",
        per_page: 20,
        page: 1,
      }),
    );
  });

  it("finds trusted evidence beyond the first twenty artifacts", async () => {
    const { github, args, trustedRuns, artifacts } = discoveryFixture(200);
    trustedRuns.add(21);
    expect(await findArmQuotaRecoveryRuns(args, now)).toEqual([21]);
    expect(artifacts.mock.calls.map(([request]) => request.page)).toEqual([1, 2]);
    expect(github.rest.actions.getWorkflowRun).toHaveBeenCalledTimes(40);
  });

  it.each([100, 199])("keeps to one page with %i requests remaining", async (remaining) => {
    const { github, args, trustedRuns, artifacts } = discoveryFixture(remaining);
    trustedRuns.add(21);
    expect(await findArmQuotaRecoveryRuns(args, now)).toEqual([]);
    expect(artifacts).toHaveBeenCalledOnce();
    expect(github.rest.actions.getWorkflowRun).toHaveBeenCalledTimes(20);
  });

  it("stops run checks as soon as the second page fills the candidate batch", async () => {
    const { github, args, trustedRuns } = discoveryFixture();
    for (const run of [21, 22, 23, 24, 25, 26]) trustedRuns.add(run);
    expect(await findArmQuotaRecoveryRuns(args, now)).toEqual([21, 22, 23, 24, 25]);
    expect(github.rest.actions.getWorkflowRun).toHaveBeenCalledTimes(25);
  });

  it("caps a single discovery tick at two artifact pages", async () => {
    const { github, args, pages, trustedRuns, artifacts, makeArtifact } = discoveryFixture();
    pages.push([makeArtifact(41)]);
    trustedRuns.add(41);
    expect(await findArmQuotaRecoveryRuns(args, now)).toEqual([]);
    expect(artifacts).toHaveBeenCalledTimes(2);
    expect(github.rest.actions.getWorkflowRun).toHaveBeenCalledTimes(40);
  });

  it("reaches all 41 eligible records over bounded ticks while failed-run history stays unchanged", async () => {
    const { github, args, source, pull, pending, artifacts, makeArtifact } = discoveryFixture();
    const failedRuns = Array.from({ length: 41 }, (_, index) => index + 1);
    const history = vi.fn().mockResolvedValue({ data: { workflow_runs: failedRuns } });
    Object.assign(github.rest.actions, { listWorkflowRuns: history });
    const liveArtifacts = new Map<number, DiscoveryArtifact>();
    const records = new Map<number, ReturnType<typeof parseArmQuotaRecoveryRecord>>();
    const statuses = new Map<string, typeof pending>();
    const headFor = (runId: number) => runId.toString(16).padStart(40, "0");
    for (const runId of failedRuns) {
      liveArtifacts.set(runId, makeArtifact(runId));
      const reservationUrl = `https://github.com/Azure/azure-rest-api-specs/actions/runs/${1000 + runId}`;
      const record = createArmQuotaRecoveryRecord(
        quotaError(),
        {
          ...identity,
          sourceRunId: runId,
          pullNumber: identity.pullNumber + runId,
          headSha: headFor(runId),
          reservationUrl,
        },
        now,
      );
      if (!record) throw new Error("Expected quota record");
      records.set(runId, record);
      statuses.set(record.headSha, { ...pending, target_url: reservationUrl });
    }
    artifacts.mockImplementation(({ page, per_page }: { page: number; per_page: number }) =>
      Promise.resolve({
        data: {
          artifacts: [...liveArtifacts.values()]
            .sort((left, right) => right.id - left.id)
            .slice((page - 1) * per_page, page * per_page),
        },
      }),
    );
    github.rest.actions.getWorkflowRun.mockResolvedValue({ data: source });
    github.rest.pulls.get.mockImplementation(({ pull_number }: { pull_number: number }) =>
      Promise.resolve({
        data: { ...pull, head: { sha: headFor(pull_number - identity.pullNumber) } },
      }),
    );
    github.rest.repos.getCombinedStatusForRef.mockImplementation(({ ref }: { ref: string }) => {
      const status = statuses.get(ref);
      return Promise.resolve({
        data: { statuses: status ? [status] : [], total_count: status ? 1 : 0 },
      });
    });
    github.rest.repos.createCommitStatus.mockImplementation(
      ({ sha, state, target_url }: { sha: string; state: string; target_url?: string }) => {
        const status = statuses.get(sha);
        if (!status) throw new Error("Unknown test head");
        status.state = state;
        status.target_url = target_url ?? "";
        return Promise.resolve({ data: {} });
      },
    );
    github.rest.actions.listWorkflowRunArtifacts.mockImplementation(
      ({ run_id }: { run_id: number }) =>
        Promise.resolve({
          data: {
            artifacts: [...liveArtifacts.values()].filter(
              (artifact) => artifact.workflow_run?.id === run_id,
            ),
          },
        }),
    );
    github.rest.actions.deleteArtifact.mockImplementation(
      ({ artifact_id }: { artifact_id: number }) => {
        liveArtifacts.delete(artifact_id);
        return Promise.resolve();
      },
    );
    const dispatched: string[] = [];
    github.rest.actions.createWorkflowDispatch.mockImplementation(
      ({ inputs }: { inputs: { pr_number: string } }) => {
        dispatched.push(inputs.pr_number);
        return Promise.resolve();
      },
    );
    const batches: number[][] = [];
    for (let tick = 0; tick < 9; tick++) {
      const artifactCalls = artifacts.mock.calls.length;
      const sourceCalls = github.rest.actions.getWorkflowRun.mock.calls.length;
      const tickTime = now + 31 * 60_000 + tick * 15 * 60_000;
      const candidates = await findArmQuotaRecoveryRuns(args, tickTime);
      expect(candidates.length).toBeGreaterThan(0);
      expect(candidates.length).toBeLessThanOrEqual(5);
      expect(
        1 +
          artifacts.mock.calls.length -
          artifactCalls +
          github.rest.actions.getWorkflowRun.mock.calls.length -
          sourceCalls,
      ).toBeLessThanOrEqual(43);
      batches.push(candidates);
      for (const runId of candidates) {
        const record = records.get(runId);
        if (!record) throw new Error("Unknown test evidence");
        expect(await recoverArmQuotaReview(args, record, runId, false, tickTime)).toBe(true);
      }
    }
    expect(batches[8]).toEqual([1]);
    expect(new Set(batches.flat()).size).toBe(41);
    expect(liveArtifacts.size).toBe(0);
    expect(dispatched).toHaveLength(41);
    expect(new Set(dispatched).size).toBe(41);
    expect(failedRuns).toHaveLength(41);
    expect(history).not.toHaveBeenCalled();
  });

  it.each([
    { expired: true },
    { name: "unrelated-artifact" },
    { created_at: null },
    { created_at: "not-a-date" },
    { created_at: new Date(now + 1).toISOString() },
    { created_at: new Date(now - 6 * 60 * 60_000 - 1).toISOString() },
    { workflow_run: null },
    { workflow_run: { id: 0 } },
  ])("rejects unusable artifact metadata before reading a source run: %j", async (change) => {
    const { github, args, pages, trustedRuns, makeArtifact } = discoveryFixture();
    pages[0] = [{ ...makeArtifact(1), ...change }, makeArtifact(2)];
    trustedRuns.add(2);
    expect(await findArmQuotaRecoveryRuns(args, now)).toEqual([2]);
    expect(github.rest.actions.getWorkflowRun).toHaveBeenCalledExactlyOnceWith({
      ...args.context.repo,
      run_id: 2,
    });
  });

  it.each([
    { event: "pull_request" },
    { path: ".github/workflows/other.yaml" },
    { triggering_actor: { login: "maintainer" } },
    { repository: { full_name: "other/repo" } },
  ])("does not admit evidence from an untrusted source: %j", async (change) => {
    const { github, args, source, pages } = discoveryFixture();
    pages[0] = pages[0].slice(0, 1);
    github.rest.actions.getWorkflowRun.mockResolvedValue({ data: { ...source, ...change } });
    expect(await findArmQuotaRecoveryRuns(args, now)).toEqual([]);
  });

  it("does not enqueue the same source run twice for duplicate artifacts", async () => {
    const { github, args, pages, trustedRuns, makeArtifact } = discoveryFixture();
    pages[0] = [makeArtifact(1), { ...makeArtifact(1), id: 42 }];
    trustedRuns.add(1);
    expect(await findArmQuotaRecoveryRuns(args, now)).toEqual([1]);
    expect(github.rest.actions.getWorkflowRun).toHaveBeenCalledOnce();
  });

  it("does not request another page after a short page", async () => {
    const { github, args, pages, trustedRuns, artifacts } = discoveryFixture();
    pages[0] = pages[0].slice(0, 3);
    trustedRuns.add(2);
    expect(await findArmQuotaRecoveryRuns(args, now)).toEqual([2]);
    expect(artifacts).toHaveBeenCalledOnce();
    expect(github.rest.actions.getWorkflowRun).toHaveBeenCalledTimes(3);
  });

  it("skips expired artifacts without spending source-run requests", async () => {
    const { github, args, pages, trustedRuns, artifacts } = discoveryFixture();
    for (const artifact of pages[0]) artifact.expired = true;
    trustedRuns.add(21);
    expect(await findArmQuotaRecoveryRuns(args, now)).toEqual([21]);
    expect(artifacts).toHaveBeenCalledTimes(2);
    expect(github.rest.actions.getWorkflowRun).toHaveBeenCalledTimes(20);
  });
});
