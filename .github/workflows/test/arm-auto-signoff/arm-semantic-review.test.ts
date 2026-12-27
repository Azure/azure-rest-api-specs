import { mkdtemp, rm, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { CommitStatusState, PER_PAGE_MAX } from "../../../shared/src/github.ts";
import {
  ARM_SEMANTIC_REVIEW_STATUS,
  evaluateSemanticReview,
  getSemanticReviewOutcome,
  addSpecificationChanges,
  checkPullRequestSize,
  parseCriticVerdict,
  parseSemanticReviewResult,
  SemanticReviewCompletion,
  SemanticReviewIncompleteReason,
  SemanticReviewOutcome,
  SemanticReviewScope,
  type ChangedFile,
  type SemanticReviewResult,
  type SpecificationTotals,
} from "../../src/arm-auto-signoff/arm-semantic-review.ts";
import publishArmSemanticReviewStatus, {
  finalizeUnpublishedArmSemanticReview,
} from "../../src/arm-auto-signoff/arm-semantic-review-workflow.ts";
import type { GitHubScriptArgs } from "@azure-tools/github-core/github";
import { createMockCore, createMockGithub } from "@azure-tools/github-core/test/mocks";

const owner = "Azure";
const repo = "azure-rest-api-specs";
const issueNumber = 123;
const headSha = "0123456789abcdef0123456789abcdef01234567";
const runId = 456;
const runAttempt = 1;
const runUrl = "https://github.com/Azure/azure-rest-api-specs/actions/runs/456";
const criticVerdict =
  "critic-verdict: finding=pass | graph=na | reconciliation=pass | coverage=approve | iteration=1 | pr=Azure/azure-rest-api-specs#123";

function criticLog(result = passedResult) {
  return runtimeLog([...criticAttempt(result.criticVerdict), recording(result)]);
}

function recording(result: SemanticReviewResult) {
  return {
    type: "tool.execution_start",
    data: {
      toolName: "safeoutputs-record_arm_semantic_review",
      toolCallId: "record",
      arguments: {
        blocking_count: String(result.blockingCount),
        new_blocking_count: String(result.newBlockingCount),
        scope: result.reviewScope,
        completeness: result.completion,
        incomplete_reason: result.incompleteReason,
        critic_verdict: result.criticVerdict,
      },
    },
  };
}

function criticResponse(marker = criticVerdict) {
  const verdict = parseCriticVerdict(marker);
  const display = (value: string) =>
    value === "na" ? "N/A" : value.replaceAll("-", " ").toUpperCase();
  return (
    `<!-- ${marker} -->\n\n### Verdict\n\n` +
    `- Finding accuracy: **${display(verdict.finding)}**\n` +
    `- Graph integrity: **${display(verdict.graph)}**\n` +
    `- Reconciliation accuracy: **${display(verdict.reconciliation)}**\n` +
    `- Coverage quality: **${display(verdict.coverage)}**`
  );
}

function criticAttempt(marker = criticVerdict, id = "critic-1") {
  return [
    {
      type: "tool.execution_start",
      data: {
        toolName: "task",
        toolCallId: id,
        arguments: {
          agent_type: "arm-api-review-critic-runtime",
          mode: "sync",
          prompt: `Review target: ${owner}/${repo}#${issueNumber}\nSession SHA: ${headSha}`,
        },
      },
    },
    {
      type: "subagent.started",
      data: { toolCallId: id, agentName: "arm-api-review-critic-runtime" },
    },
    {
      type: "tool.execution_complete",
      data: {
        toolCallId: id,
        success: true,
        result: { content: criticResponse(marker) },
      },
    },
  ];
}

function runtimeLog(events: unknown[]) {
  return runtimeAttempt(
    1,
    "review-session",
    [...events, { type: "tool.execution_complete", data: { toolCallId: "record", success: true } }],
    0,
  );
}

function cliRecordEvents(result: SemanticReviewResult = passedResult) {
  const command =
    `safeoutputs record_arm_semantic_review --blocking_count '${result.blockingCount}' ` +
    `--new_blocking_count '${result.newBlockingCount}' ` +
    `--scope '${result.reviewScope}' --completeness '${result.completion}' ` +
    `--incomplete_reason '${result.incompleteReason}' --critic_verdict '${result.criticVerdict}'`;
  // Event shape captured from github/gh-aw's Copilot smoke run 37866304925.
  return [
    {
      type: "tool.execution_start",
      data: { toolCallId: "cli-record", toolName: "bash", arguments: { command } },
    },
    {
      type: "tool.execution_complete",
      data: {
        toolCallId: "cli-record",
        success: true,
        shellExecution: { exitCode: 0 },
        result: { content: '{"result":"success"}\n' },
      },
    },
  ] as const;
}

function runtimeAttempt(attempt: number, session: string, events: unknown[], exitCode: number) {
  return [
    `[copilot-harness] attempt ${attempt}: process started (pid=123)`,
    { type: "session.start", data: { sessionId: session } },
    ...events,
    { type: "result", sessionId: session, exitCode },
    `[copilot-harness] attempt ${attempt}: process closed exitCode=${exitCode} duration=1s stdout=1B stderr=0B hasOutput=true`,
    ...(exitCode === 0
      ? [`[copilot-harness] success on attempt ${attempt}: totalDuration=1s`]
      : []),
  ]
    .map(
      (event) =>
        `2026-01-01T00:00:00.0000000Z ${typeof event === "string" ? event : JSON.stringify(event)}`,
    )
    .join("\n");
}

const passedResult: SemanticReviewResult = {
  blockingCount: 0,
  newBlockingCount: 0,
  reviewScope: SemanticReviewScope.Full,
  completion: SemanticReviewCompletion.Complete,
  incompleteReason: SemanticReviewIncompleteReason.None,
  criticVerdict,
};
const recordEvent = recording(passedResult);
const newBlocker = { ...passedResult, blockingCount: 1, newBlockingCount: 1 };

function agentOutput(result: SemanticReviewResult = passedResult) {
  return {
    items: [
      {
        type: "record_arm_semantic_review",
        ...recording(result).data.arguments,
      },
    ],
  };
}

const smallPullRequest = {
  number: issueNumber,
  state: "open",
  head: { sha: headSha },
  labels: [],
  changed_files: 1,
  additions: 10,
  deletions: 5,
};

function createPublisherGithub(recorded = passedResult) {
  const github = createMockGithub();
  github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
    data: {
      statuses: [
        {
          context: ARM_SEMANTIC_REVIEW_STATUS,
          state: "pending",
          target_url: `${runUrl}/attempts/${runAttempt}`,
          updated_at: "2026-01-01",
        },
      ],
      total_count: 1,
    },
  });
  github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({
    data: {
      artifacts: [{ name: `head-sha=${headSha}` }, { name: `issue-number=${issueNumber}` }],
    },
  });
  github.rest.actions.listJobsForWorkflowRunAttempt.mockResolvedValue({
    data: { jobs: [{ id: 789, name: "agent", conclusion: "success" }] },
  });
  github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
    data: criticLog(recorded),
  });
  // Default: small PR well within automated review limits
  github.rest.pulls.get.mockResolvedValue({ data: smallPullRequest });
  return github;
}

async function runPublisher({
  output = agentOutput(),
  includeOutput = true,
  setOutputPath = true,
  github = createPublisherGithub(),
}: {
  output?: unknown;
  includeOutput?: boolean;
  setOutputPath?: boolean;
  github?: ReturnType<typeof createPublisherGithub>;
} = {}) {
  const directory = await mkdtemp(join(tmpdir(), "arm-semantic-review-"));
  const outputPath = join(directory, "agent_output.json");
  const previousOutputPath = process.env.GH_AW_AGENT_OUTPUT;
  const previousRunAttempt = process.env.GITHUB_RUN_ATTEMPT;
  try {
    if (includeOutput) {
      await writeFile(outputPath, JSON.stringify(output), "utf8");
    }
    if (setOutputPath) {
      process.env.GH_AW_AGENT_OUTPUT = outputPath;
    } else {
      delete process.env.GH_AW_AGENT_OUTPUT;
    }
    process.env.GITHUB_RUN_ATTEMPT = String(runAttempt);
    const core = createMockCore();
    const result = await publishArmSemanticReviewStatus({
      github,
      context: {
        repo: { owner, repo },
        runId,
        serverUrl: "https://github.com",
      },
      core,
    } as unknown as GitHubScriptArgs);
    return { github, result, core };
  } finally {
    if (previousOutputPath === undefined) {
      delete process.env.GH_AW_AGENT_OUTPUT;
    } else {
      process.env.GH_AW_AGENT_OUTPUT = previousOutputPath;
    }
    if (previousRunAttempt === undefined) {
      delete process.env.GITHUB_RUN_ATTEMPT;
    } else {
      process.env.GITHUB_RUN_ATTEMPT = previousRunAttempt;
    }
    await rm(directory, { recursive: true, force: true });
  }
}

describe("parseSemanticReviewResult", () => {
  it("parses one valid result", () => {
    expect(parseSemanticReviewResult(agentOutput())).toEqual(passedResult);
  });

  it("ignores model-supplied identifiers", () => {
    const output = agentOutput();
    Object.assign(output.items[0], {
      head_sha: "675718552ce00736684ed7a184bab",
      issue_number: "999",
      run_attempt: "99",
    });

    expect(parseSemanticReviewResult(output)).toEqual(passedResult);
  });

  it("rejects missing or duplicate semantic results", () => {
    expect(() => parseSemanticReviewResult({ items: [] })).toThrow(
      "Expected one ARM semantic review result, found 0",
    );
    expect(() =>
      parseSemanticReviewResult({
        items: [
          ...agentOutput().items,
          ...agentOutput({ ...passedResult, blockingCount: 1 }).items,
        ],
      }),
    ).toThrow("Expected one ARM semantic review result, found 2");
    expect(() => parseSemanticReviewResult({})).toThrow("missing its items array");
  });

  it.each([
    { field: "blocking_count", value: "-1", message: "Invalid ARM semantic review Blocking count" },
    { field: "blocking_count", value: 0, message: "Invalid ARM semantic review Blocking count" },
    {
      field: "new_blocking_count",
      value: "1",
      message: "Invalid ARM semantic review NEW Blocking count",
    },
    {
      field: "new_blocking_count",
      value: undefined,
      message: "Invalid ARM semantic review NEW Blocking count",
    },
    {
      field: "new_blocking_count",
      value: "-1",
      message: "Invalid ARM semantic review NEW Blocking count",
    },
    { field: "scope", value: "partial", message: "Invalid ARM semantic review scope" },
    { field: "completeness", value: "unknown", message: "Invalid ARM semantic review completion" },
    {
      field: "incomplete_reason",
      value: "unknown",
      message: "Invalid ARM semantic review incomplete reason",
    },
    {
      field: "critic_verdict",
      value: undefined,
      message: "Missing or malformed final ARM Critic verdict",
    },
    {
      field: "critic_verdict",
      value: criticVerdict.replace("finding=pass", "finding=unknown"),
      message: "Missing or malformed final ARM Critic verdict",
    },
    {
      field: "critic_verdict",
      value: criticVerdict.replace("iteration=1", "iteration=4"),
      message: "Missing or malformed final ARM Critic verdict",
    },
  ])("rejects an invalid $field", ({ field, value, message }) => {
    expect(() =>
      parseSemanticReviewResult({ items: [{ ...agentOutput().items[0], [field]: value }] }),
    ).toThrow(message);
  });

  it("rejects a complete review that carries an incomplete reason", () => {
    expect(() =>
      parseSemanticReviewResult({
        items: [
          {
            ...agentOutput().items[0],
            incomplete_reason: SemanticReviewIncompleteReason.CriticUnavailable,
          },
        ],
      }),
    ).toThrow("completion 'complete' is inconsistent");
  });
});
describe("evaluateSemanticReview", () => {
  it("passes when a full, complete review has no Blocking findings", () => {
    expect(evaluateSemanticReview(passedResult)).toEqual({
      state: CommitStatusState.SUCCESS,
      description: "Passed: full review completed with no Blocking findings",
    });
  });

  it("requests changes when Blocking findings remain", () => {
    expect(
      evaluateSemanticReview({ ...passedResult, blockingCount: 3, newBlockingCount: 2 }),
    ).toEqual({
      state: CommitStatusState.FAILURE,
      description: "Changes requested: 3 Blocking finding(s)",
    });
  });

  it("requires manual review when the semantic review is scoped", () => {
    const result = { ...passedResult, reviewScope: SemanticReviewScope.Scoped };
    const description = "Manual review required: scoped review requires manual signoff";

    expect(evaluateSemanticReview(result)).toEqual({
      state: CommitStatusState.ERROR,
      description,
    });
  });

  it.each([
    SemanticReviewIncompleteReason.CriticUnavailable,
    SemanticReviewIncompleteReason.CriticVerificationFailed,
    SemanticReviewIncompleteReason.RequiredEvidenceUnavailable,
    SemanticReviewIncompleteReason.ToolFailure,
    SemanticReviewIncompleteReason.StaleSha,
    SemanticReviewIncompleteReason.DiscussionDataUnavailable,
  ])("includes incomplete reason %s in the status", (incompleteReason) => {
    const result = {
      ...passedResult,
      completion: SemanticReviewCompletion.Incomplete,
      incompleteReason,
    };

    expect(evaluateSemanticReview(result)).toEqual({
      state: CommitStatusState.ERROR,
      description: `Review incomplete: ${incompleteReason}`,
    });
  });

  it.each([
    {
      name: "scoped with blockers",
      result: { ...passedResult, reviewScope: SemanticReviewScope.Scoped, blockingCount: 2 },
      description: "Manual review required: scoped review requires manual signoff",
    },
    {
      name: "incomplete with blockers",
      result: {
        ...passedResult,
        completion: SemanticReviewCompletion.Incomplete,
        incompleteReason: SemanticReviewIncompleteReason.CriticUnavailable,
        blockingCount: 1,
      },
      description: "Review incomplete: critic-unavailable",
    },
  ])(
    "requires manual review rather than changes requested for $name",
    ({ result, description }) => {
      expect(evaluateSemanticReview(result)).toEqual({
        state: CommitStatusState.ERROR,
        description,
      });
    },
  );

  it("maps commit status states back to semantic outcomes", () => {
    expect(getSemanticReviewOutcome({ state: "pending" })).toBe(SemanticReviewOutcome.Pending);
    expect(getSemanticReviewOutcome({ state: "success" })).toBe(SemanticReviewOutcome.Passed);
    expect(getSemanticReviewOutcome({ state: "failure" })).toBe(
      SemanticReviewOutcome.ChangesRequested,
    );
    expect(getSemanticReviewOutcome({ state: "error" })).toBe(
      SemanticReviewOutcome.ReviewIncomplete,
    );
    expect(
      getSemanticReviewOutcome({
        state: "error",
        description: "Review incomplete: tool-failure",
      }),
    ).toBe(SemanticReviewOutcome.ReviewIncomplete);
    expect(
      getSemanticReviewOutcome({
        state: "error",
        description: "Manual review required: scoped review requires manual signoff",
      }),
    ).toBe(SemanticReviewOutcome.ManualReviewRequired);
    expect(getSemanticReviewOutcome(undefined)).toBeUndefined();
    expect(getSemanticReviewOutcome({ state: "unexpected" })).toBeUndefined();
  });
});

describe("checkPullRequestSize", () => {
  it.each([
    { name: "a small PR", counts: [1, 10, 5], expected: { outcome: "within" } },
    { name: "exactly 50 files", counts: [50, 50, 0], expected: { outcome: "within" } },
    { name: "exactly 5,000 lines", counts: [1, 3_000, 2_000], expected: { outcome: "within" } },
    { name: "51 files", counts: [51, 51, 0], expected: { outcome: "list-files" } },
    { name: "5,001 lines", counts: [1, 5_001, 0], expected: { outcome: "list-files" } },
    {
      // GitHub reports zero counters when the diff is too large for it to compute.
      name: "zero reported files",
      counts: [0, 0, 0],
      expected: { outcome: "manual-review", reason: "GitHub could not compute the PR's size" },
    },
    {
      name: "one file under GitHub's listing cap",
      counts: [2_999, 3_000, 0],
      expected: { outcome: "list-files" },
    },
    {
      // GitHub lists at most 3,000 files and does not say when it cut the list off.
      name: "GitHub's listing cap",
      counts: [3_000, 3_000, 0],
      expected: { outcome: "manual-review", reason: "PR has 3000 or more changed files" },
    },
  ])("$name", ({ counts: [changed_files, additions, deletions], expected }) => {
    expect(checkPullRequestSize({ changed_files, additions, deletions })).toEqual(expected);
  });
});

describe("addSpecificationChanges", () => {
  const spec = (name: string, lines = 1): ChangedFile => ({
    filename: `specification/foo/${name}.json`,
    additions: lines,
    deletions: 0,
  });
  const other = (name: string): ChangedFile => ({
    filename: `documentation/${name}.md`,
    additions: 100,
    deletions: 0,
  });
  const renamed = (from: string, to: string): ChangedFile => ({
    filename: to,
    previous_filename: from,
    additions: 0,
    deletions: 0,
  });
  const times = <T>(count: number, build: (i: number) => T) =>
    Array.from({ length: count }, (_, i) => build(i));
  const add = (files: ChangedFile[]) => {
    const totals: SpecificationTotals = { files: 0, lines: 0 };
    return { over: addSpecificationChanges(totals, files), totals };
  };

  it("is false at exactly the limits and true just over", () => {
    expect(add(times(50, (i) => spec(`f${i}`))).over).toBe(false);
    expect(add(times(51, (i) => spec(`f${i}`))).over).toBe(true);
    expect(add([spec("big", 5_000)]).over).toBe(false);
    expect(add([spec("big", 5_001)]).over).toBe(true);
  });

  it("does not count files or lines outside specification/", () => {
    const { over, totals } = add([spec("a"), ...times(500, (i) => other(`d${i}`))]);

    expect(over).toBe(false);
    expect(totals).toEqual({ files: 1, lines: 1 });
  });

  it.each([
    "specification/foo/Foo.Management/examples/2026-01-01",
    "specification/foo/resource-manager/Microsoft.Foo/stable/2026-01-01/examples",
    "specification/foo/resource-manager/Microsoft.Foo/preview/2026-01-01-preview/examples/nested",
  ])("excludes files and lines in %s", (directory) => {
    const examples = times(60, (i) => ({
      filename: `${directory}/f${i}.json`,
      additions: 3_000,
      deletions: 3_000,
    }));

    expect(add([spec("a", 5_000), ...examples])).toEqual({
      over: false,
      totals: { files: 1, lines: 5_000 },
    });
  });

  it.each(["examples.json", "examples-models/main.tsp", "my-examples/model.json"])(
    "counts %s because examples must be a directory segment",
    (name) => {
      expect(add([{ filename: `specification/foo/${name}`, additions: 3, deletions: 2 }])).toEqual({
        over: false,
        totals: { files: 1, lines: 5 },
      });
    },
  );

  it("counts 50 non-example files even when examples are present", () => {
    expect(
      add([
        ...times(50, (i) => spec(`f${i}`)),
        { filename: "specification/foo/examples/request.json", additions: 6_000, deletions: 0 },
      ]),
    ).toEqual({ over: false, totals: { files: 50, lines: 50 } });
  });

  it("accumulates across pages", () => {
    const totals: SpecificationTotals = { files: 0, lines: 0 };

    expect(
      addSpecificationChanges(
        totals,
        times(30, (i) => spec(`a${i}`)),
      ),
    ).toBe(false);
    expect(
      addSpecificationChanges(
        totals,
        times(21, (i) => spec(`b${i}`)),
      ),
    ).toBe(true);
    expect(totals.files).toBe(51);
  });

  it.each([
    { name: "moved into specification/", from: "eng", to: "specification/foo" },
    { name: "moved out of specification/", from: "specification/foo", to: "archive" },
    { name: "renamed within specification/", from: "specification/foo", to: "specification/bar" },
  ])("counts a file $name once", ({ from, to }) => {
    const { over, totals } = add(
      times(51, (i) => renamed(`${from}/f${i}.json`, `${to}/f${i}.json`)),
    );

    expect(over).toBe(true);
    expect(totals.files).toBe(51);
  });

  it("ignores a rename that never touches specification/", () => {
    const { over, totals } = add(times(51, (i) => renamed(`eng/a${i}.json`, `docs/a${i}.json`)));

    expect(over).toBe(false);
    expect(totals.files).toBe(0);
  });

  it.each([
    { from: "specification/foo/model.json", to: "specification/foo/examples/model.json" },
    { from: "specification/foo/examples/model.json", to: "specification/foo/model.json" },
  ])("counts a rename from $from to $to including its changed lines", ({ from, to }) => {
    expect(add([{ ...renamed(from, to), additions: 3_000, deletions: 2_001 }])).toEqual({
      over: true,
      totals: { files: 1, lines: 5_001 },
    });
  });

  it.each([
    { from: "specification/foo/examples/a.json", to: "specification/bar/examples/b.json" },
    { from: "specification/foo/examples/a.json", to: "archive/a.json" },
    { from: "archive/a.json", to: "specification/foo/examples/a.json" },
  ])("ignores an example rename from $from to $to", ({ from, to }) => {
    expect(add([{ ...renamed(from, to), additions: 6_000, deletions: 6_000 }])).toEqual({
      over: false,
      totals: { files: 0, lines: 0 },
    });
  });
});
describe("publishArmSemanticReviewStatus", () => {
  it.each([
    { state: "pending", target_url: `${runUrl}/attempts/2` },
    { state: "pending", target_url: `${runUrl}-newer/attempts/1` },
    { state: "success", target_url: `${runUrl}/attempts/1` },
  ])("does not overwrite a superseding result or attempt: %j", async (status) => {
    const github = createPublisherGithub(newBlocker);
    github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
      data: {
        statuses: [{ context: ARM_SEMANTIC_REVIEW_STATUS, updated_at: "2026-01-01", ...status }],
        total_count: 1,
      },
    });

    const { result } = await runPublisher({
      github,
      output: agentOutput(newBlocker),
    });

    expect(result.statusPublished).toBe(false);
    expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });

  it("publishes Passed for a clean reviewer result", async () => {
    const { github, result } = await runPublisher();

    expect(result).toEqual({ headSha, issueNumber, statusPublished: true });
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith({
      owner,
      repo,
      sha: headSha,
      state: CommitStatusState.SUCCESS,
      context: ARM_SEMANTIC_REVIEW_STATUS,
      description: "Passed: full review completed with no Blocking findings",
      target_url: `${runUrl}/attempts/${runAttempt}`,
    });
    expect(github.rest.actions.listWorkflowRunArtifacts).toHaveBeenCalledOnce();
    expect(github.rest.actions.listWorkflowRunArtifacts).toHaveBeenCalledWith({
      owner,
      repo,
      run_id: runId,
      per_page: PER_PAGE_MAX,
    });
  });

  it("escalates only the verified NEW subset without writing signoff or human decisions", async () => {
    const result = { ...newBlocker, blockingCount: 3 };
    const github = createPublisherGithub();
    github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
      data: runtimeLog([...criticAttempt(), ...cliRecordEvents(result)]),
    });
    await runPublisher({ github, output: agentOutput(result) });

    expect(github.rest.issues.addLabels).toHaveBeenCalledExactlyOnceWith({
      owner,
      repo,
      issue_number: issueNumber,
      labels: ["ARMHumanReviewRequired"],
      request: { retries: 0 },
    });
    expect(github.rest.issues.listEvents).not.toHaveBeenCalled();
    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
      expect.objectContaining({
        state: CommitStatusState.FAILURE,
        description: "Changes requested: 3 Blocking finding(s)",
      }),
    );
  });

  it.each([
    { state: "closed" },
    { head: { sha: "a".repeat(40) } },
    { labels: [{ name: "ARMHumanReviewRequired" }] },
  ])("rechecks the PR when it changes during status publication: %j", async (change) => {
    const github = createPublisherGithub(newBlocker);
    github.rest.repos.createCommitStatus.mockImplementationOnce(() => {
      github.rest.pulls.get.mockResolvedValue({ data: { ...smallPullRequest, ...change } });
    });

    const { result } = await runPublisher({ github, output: agentOutput(newBlocker) });
    expect(result.statusPublished).toBe(true);
    expect(github.rest.pulls.get).toHaveBeenCalledTimes(2);
    expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
  });

  describe("partial escalation recovery", () => {
    const published = {
      context: ARM_SEMANTIC_REVIEW_STATUS,
      state: CommitStatusState.FAILURE,
      description: "Changes requested: 1 Blocking finding(s)",
      target_url: `${runUrl}/attempts/${runAttempt}`,
      updated_at: "2026-01-01T00:00:00Z",
    };

    it("retries a failed hold write without posting the status twice", async () => {
      const github = createPublisherGithub(newBlocker);
      github.rest.repos.createCommitStatus.mockImplementationOnce(() => {
        github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
          data: { statuses: [published], total_count: 1 },
        });
      });
      github.rest.issues.addLabels.mockRejectedValueOnce(new Error("transient label failure"));

      const { result } = await runPublisher({ github, output: agentOutput(newBlocker) });
      expect(result.statusPublished).toBe(true);
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledOnce();
      expect(github.rest.repos.getCombinedStatusForRef).toHaveBeenCalledTimes(2);
      expect(github.rest.pulls.get).toHaveBeenCalledTimes(3);
      expect(github.rest.issues.addLabels).toHaveBeenCalledTimes(2);
      expect(github.rest.issues.addLabels).toHaveBeenLastCalledWith(
        expect.objectContaining({ issue_number: issueNumber, labels: ["ARMHumanReviewRequired"] }),
      );
    });

    it.each([
      { name: "same attempt and head", repair: true },
      { name: "different attempt", status: { target_url: `${runUrl}/attempts/2` } },
      {
        name: "different result",
        status: { description: "Changes requested: 2 Blocking finding(s)" },
      },
      { name: "new head before repair", moved: true },
      { name: "human removed the hold after publication", removed: true },
    ])("replays only the missing hold: $name", async ({ status, moved, removed, repair }) => {
      const github = createPublisherGithub(newBlocker);
      github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
        data: { statuses: [{ ...published, ...status }], total_count: 1 },
      });
      if (moved) {
        github.rest.pulls.get.mockResolvedValueOnce({ data: smallPullRequest }).mockResolvedValue({
          data: { ...smallPullRequest, head: { sha: "b".repeat(40) } },
        });
      }
      if (removed) {
        github.rest.issues.listEvents.mockResolvedValue({
          data: [
            {
              event: "unlabeled",
              label: { name: "ARMHumanReviewRequired" },
              created_at: "2026-01-01T00:01:00Z",
            },
          ],
        });
      }

      const { result } = await runPublisher({ github, output: agentOutput(newBlocker) });
      expect(result.statusPublished).toBe(false);
      expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
      expect(github.rest.issues.addLabels).toHaveBeenCalledTimes(repair ? 1 : 0);
    });
  });

  it.each([
    { name: "Warning or Suggestion only", blockingCount: 0, state: CommitStatusState.SUCCESS },
    { name: "Existing Blocking only", blockingCount: 1, state: CommitStatusState.FAILURE },
  ])("publishes $state without escalating $name", async ({ blockingCount, state }) => {
    const result = { ...passedResult, blockingCount };
    const { github } = await runPublisher({
      github: createPublisherGithub(result),
      output: agentOutput(result),
    });
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
      expect.objectContaining({ state }),
    );
    expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(github.rest.pulls.get).toHaveBeenCalledOnce();
  });

  it("does not clear an unresolved escalation or changes request on a clean or downgraded rerun", async () => {
    const github = createPublisherGithub();
    github.rest.pulls.get.mockResolvedValue({
      data: {
        ...smallPullRequest,
        labels: [{ name: "ARMHumanReviewRequired" }, { name: "ARMChangesRequested" }],
      },
    });
    await runPublisher({ github });
    expect(github.rest.issues.removeLabel).not.toHaveBeenCalled();
    expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
  });

  it.each([
    { state: "closed" },
    { head: { sha: "a".repeat(40) } },
    { labels: [{ name: "ARMHumanReviewRequired" }] },
  ])("does not apply stale or duplicate escalations: %j", async (change) => {
    const github = createPublisherGithub(newBlocker);
    github.rest.pulls.get.mockResolvedValue({ data: { ...smallPullRequest, ...change } });
    await runPublisher({
      github,
      output: agentOutput(newBlocker),
    });
    expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
  });

  it.each([
    { reviewScope: SemanticReviewScope.Scoped },
    {
      completion: SemanticReviewCompletion.Incomplete,
      incompleteReason: SemanticReviewIncompleteReason.CriticUnavailable,
    },
  ])("does not escalate an unverified or partial result: %j", async (change) => {
    const result = { ...newBlocker, ...change };
    const { github } = await runPublisher({
      github: createPublisherGithub(result),
      output: agentOutput(result),
    });
    expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
  });

  describe("final Critic gate", () => {
    it.each([
      { name: "no final Critic", events: [recording(newBlocker)] },
      {
        name: "failed final Critic after a passing response",
        events: [
          ...criticAttempt(),
          ...criticAttempt(
            criticVerdict
              .replace("finding=pass", "finding=fail")
              .replace("iteration=1", "iteration=2"),
            "critic-2",
          ),
          recording(newBlocker),
        ],
      },
      {
        name: "mismatched NEW count in the CLI recording",
        events: [...criticAttempt(), ...cliRecordEvents({ ...newBlocker, newBlockingCount: 0 })],
      },
      {
        name: "mismatched NEW count in the tool recording",
        events: [...criticAttempt(), recording({ ...newBlocker, newBlockingCount: 0 })],
      },
    ])("cannot set a human hold with $name", async ({ events }) => {
      const github = createPublisherGithub();
      github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
        data: runtimeLog(events),
      });
      await runPublisher({ github, output: agentOutput(newBlocker) });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
        expect.objectContaining({ state: CommitStatusState.ERROR }),
      );
      expect(github.rest.issues.addLabels).not.toHaveBeenCalled();
      expect(github.rest.pulls.get).not.toHaveBeenCalled();
    });

    it("accepts a matching verdict table", async () => {
      const body =
        `<!-- ${criticVerdict} -->\n\n### Verdict\n\n` +
        "| Track | Verdict |\n| --- | --- |\n" +
        "| Finding accuracy | PASS |\n| Graph integrity | N/A |\n" +
        "| Reconciliation accuracy | PASS |\n| Coverage quality | APPROVE |\n";
      const events = criticAttempt().map((event) =>
        event.type === "tool.execution_complete"
          ? { ...event, data: { ...event.data, result: { content: body } } }
          : event,
      );
      const github = createPublisherGithub();
      github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
        data: runtimeLog([...events, ...cliRecordEvents()]),
      });
      await runPublisher({ github });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: CommitStatusState.SUCCESS }),
      );
    });

    it.each([
      "finding=fail",
      "finding=invalidated",
      "graph=fail-fabrication",
      "reconciliation=fail",
      "reconciliation=na",
      "coverage=request-expansion",
      "coverage=needs-discussion",
      "unavailable",
    ])("withholds both completed outcomes for %s", async (failure) => {
      const field = failure.split("=")[0];
      const marker =
        failure === "unavailable"
          ? failure
          : criticVerdict.replace(new RegExp(`${field}=[^ |]+`), failure);
      for (const blockingCount of [0, 2]) {
        const { github } = await runPublisher({
          output: agentOutput({ ...passedResult, blockingCount, criticVerdict: marker }),
        });
        expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
          expect.objectContaining({
            state: CommitStatusState.ERROR,
            description: "Review incomplete: critic-verification-failed",
          }),
        );
        expect(github.rest.pulls.get).not.toHaveBeenCalled();
        expect(github.rest.actions.downloadJobLogsForWorkflowRun).not.toHaveBeenCalled();
      }
    });

    it("reads only GitHub-hosted logs from the current run attempt", async () => {
      const { github } = await runPublisher();
      expect(github.rest.actions.listJobsForWorkflowRunAttempt).toHaveBeenCalledExactlyOnceWith({
        owner,
        repo,
        run_id: runId,
        attempt_number: runAttempt,
        per_page: PER_PAGE_MAX,
      });
      expect(github.rest.actions.downloadJobLogsForWorkflowRun).toHaveBeenCalledExactlyOnceWith({
        owner,
        repo,
        job_id: 789,
      });
    });

    it("accepts a successful CLI recording after the final Critic", async () => {
      const github = createPublisherGithub();
      github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
        data: runtimeLog([...criticAttempt(), ...cliRecordEvents()]),
      });
      await runPublisher({ github });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: CommitStatusState.SUCCESS }),
      );
    });

    it("does not mistake another CLI safe output from a real smoke run for the semantic result", async () => {
      // Captured from github/gh-aw run 37866304925; paths/body omitted and tool ID replaced.
      const actualEvents = [
        {
          type: "tool.execution_start",
          data: {
            toolCallId: "other-cli-output",
            toolName: "bash",
            arguments: {
              command:
                'safeoutputs set_issue_type \'{"issue_number":"aw_smoke1","issue_type":"Bug"}\'',
            },
          },
        },
        {
          type: "tool.execution_complete",
          data: {
            toolCallId: "other-cli-output",
            success: true,
            shellExecution: { exitCode: 0 },
            result: { content: '{"result":"success"}' },
          },
        },
      ];
      const github = createPublisherGithub();
      github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
        data: runtimeLog([...criticAttempt(), ...actualEvents]),
      });
      await runPublisher({ github });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: CommitStatusState.ERROR }),
      );
    });

    it.each([
      "wrong output",
      "shell expression",
      "missing option separator",
      "failed shell",
      "record before Critic",
    ])("rejects CLI recording evidence with %s", async (kind) => {
      const [start, end] = cliRecordEvents();
      let command = start.data.arguments.command;
      if (kind === "wrong output")
        command = command.replace("--blocking_count '0'", "--blocking_count '1'");
      if (kind === "shell expression") command = `echo ignored; ${command}`;
      if (kind === "missing option separator") command = command.replace("' --scope", "'--scope");
      const events = [
        { ...start, data: { ...start.data, arguments: { command } } },
        {
          ...end,
          data: {
            ...end.data,
            shellExecution: { exitCode: kind === "failed shell" ? 1 : 0 },
          },
        },
      ];
      const github = createPublisherGithub();
      github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
        data: runtimeLog(
          kind === "record before Critic"
            ? [...events, ...criticAttempt()]
            : [...criticAttempt(), ...events],
        ),
      });
      await runPublisher({ github });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: CommitStatusState.ERROR }),
      );
    });

    it("accepts a continued session after a failed process", async () => {
      const completedRecord = {
        type: "tool.execution_complete",
        data: { toolCallId: "record", success: true },
      };
      const github = createPublisherGithub();
      github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
        data: [
          runtimeAttempt(1, "review-session", criticAttempt(), 1),
          runtimeAttempt(2, "review-session", [recordEvent, completedRecord], 0),
        ].join("\n"),
      });
      await runPublisher({ github });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: CommitStatusState.SUCCESS }),
      );
    });

    it("allows a new Critic dispatch when the previous process was interrupted mid-dispatch", async () => {
      const marker = criticVerdict.replace("iteration=1", "iteration=2");
      const result = { ...passedResult, criticVerdict: marker };
      const github = createPublisherGithub();
      github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
        data: [
          runtimeAttempt(1, "review-session", criticAttempt().slice(0, 2), 1),
          runtimeAttempt(
            2,
            "review-session",
            [...criticAttempt(marker, "critic-2"), ...cliRecordEvents(result)],
            0,
          ),
        ].join("\n"),
      });
      await runPublisher({ github, output: agentOutput(result) });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: CommitStatusState.SUCCESS }),
      );
    });

    it("accepts a fresh successful session but does not mix its evidence with the prior session", async () => {
      const completedRecord = {
        type: "tool.execution_complete",
        data: { toolCallId: "record", success: true },
      };
      const failedAttempt = runtimeAttempt(1, "old-session", criticAttempt(), 1);
      for (const [events, expected] of [
        [[...criticAttempt(), recordEvent, completedRecord], CommitStatusState.SUCCESS],
        [[recordEvent, completedRecord], CommitStatusState.ERROR],
      ] as const) {
        const github = createPublisherGithub();
        github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
          data: `${failedAttempt}\n${runtimeAttempt(2, "new-session", [...events], 0)}`,
        });
        await runPublisher({ github });
        expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
          expect.objectContaining({ state: expected }),
        );
      }
    });

    it("ignores setup diagnostics before the native runtime session", async () => {
      const github = createPublisherGithub();
      github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
        data: `2026-01-01T00:00:00.0000000Z {\npretty-printed setup diagnostics\n}\n${criticLog()}`,
      });
      await runPublisher({ github });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: CommitStatusState.SUCCESS }),
      );
    });

    it.each([
      {
        name: "a passing header with a failing body",
        body: criticResponse().replace(
          "Reconciliation accuracy: **PASS**",
          "Reconciliation accuracy: **FAIL**",
        ),
      },
      {
        name: "a missing verdict body",
        body: `<!-- ${criticVerdict} -->\nCritic report.`,
      },
      {
        name: "duplicate verdict tracks",
        body: `${criticResponse()}\n- Coverage quality: **REQUEST EXPANSION**`,
      },
    ])("rejects $name", async ({ body }) => {
      const events = criticAttempt().map((event) =>
        event.type === "tool.execution_complete"
          ? { ...event, data: { ...event.data, result: { content: body } } }
          : event,
      );
      const github = createPublisherGithub();
      github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
        data: runtimeLog([...events, recordEvent]),
      });
      await runPublisher({ github });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: CommitStatusState.ERROR }),
      );
    });

    it.each([
      {
        name: "duplicate verdict sections",
        body: `${criticResponse()}\n\n### Verdict\n\n- Reconciliation accuracy: **FAIL**`,
      },
      {
        name: "a passing example before a failing verdict",
        body:
          `${criticResponse().replace("### Verdict", "```markdown\n### Verdict")}\n` +
          "```\n\n### Verdict\n\n- Reconciliation accuracy: **FAIL**",
      },
      {
        name: "a fenced verdict without an actual verdict",
        body: `${criticResponse().replace("### Verdict", "~~~markdown\n### Verdict")}\n~~~`,
      },
      {
        name: "an unterminated fenced verdict",
        body: criticResponse().replace("### Verdict", "````markdown\n### Verdict"),
      },
    ])("withholds both completed outcomes for $name", async ({ body }) => {
      for (const blockingCount of [0, 2]) {
        const result = { ...passedResult, blockingCount };
        const events = criticAttempt().map((event) =>
          event.type === "tool.execution_complete"
            ? { ...event, data: { ...event.data, result: { content: body } } }
            : event,
        );
        const github = createPublisherGithub();
        github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
          data: runtimeLog([...events, ...cliRecordEvents(result)]),
        });
        await runPublisher({ github, output: agentOutput(result) });
        expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
          expect.objectContaining({
            state: CommitStatusState.ERROR,
            description: "Review incomplete: result could not be validated",
          }),
        );
        expect(github.rest.pulls.get).not.toHaveBeenCalled();
      }
    });

    it.each([
      { fence: "```", closing: "```" },
      { fence: "~~~", closing: "~~~~" },
      { fence: "````", closing: "`````" },
    ])("accepts an actual verdict outside $fence examples", async ({ fence, closing }) => {
      const body = criticResponse().replace(
        "### Verdict",
        `${fence}markdown\n### Verdict\n- Finding accuracy: **FAIL**\n${closing}\n\n### Verdict`,
      );
      const events = criticAttempt().map((event) =>
        event.type === "tool.execution_complete"
          ? { ...event, data: { ...event.data, result: { content: body } } }
          : event,
      );
      const github = createPublisherGithub();
      github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
        data: runtimeLog([...events, ...cliRecordEvents()]),
      });
      await runPublisher({ github });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledExactlyOnceWith(
        expect.objectContaining({ state: CommitStatusState.SUCCESS }),
      );
    });

    it.each([
      {
        name: "no dispatch",
        events: [recordEvent],
      },
      {
        name: "a quoted passing marker, not a task response",
        events: [{ type: "assistant.message", data: { content: criticVerdict } }, recordEvent],
      },
      {
        name: "a different subagent",
        events: criticAttempt().map((event) => ({
          ...event,
          data: {
            ...event.data,
            arguments: { agent_type: "explore", prompt: criticVerdict },
          },
        })),
      },
      {
        name: "a task that never spawned the configured Critic",
        events: criticAttempt().filter((event) => event.type !== "subagent.started"),
      },
      {
        name: "an unfinished final dispatch after an earlier success",
        events: [...criticAttempt(), criticAttempt(criticVerdict, "critic-2")[0]],
      },
      {
        name: "a failed final dispatch after an earlier success",
        events: [
          ...criticAttempt(),
          ...criticAttempt(criticVerdict, "critic-2").map((event) =>
            event.type === "tool.execution_complete"
              ? { ...event, data: { ...event.data, success: false } }
              : event,
          ),
        ],
      },
      {
        name: "earlier success followed by a failed verdict",
        events: [
          ...criticAttempt(),
          ...criticAttempt(
            criticVerdict.replace("reconciliation=pass", "reconciliation=fail"),
            "critic-2",
          ),
        ],
      },
      {
        name: "a verdict from another PR",
        events: criticAttempt(criticVerdict.replace("#123", "#999")),
      },
      {
        name: "a different pinned SHA in the dispatch",
        events: criticAttempt().map((event) =>
          event.type === "tool.execution_start"
            ? {
                ...event,
                data: {
                  ...event.data,
                  arguments: {
                    ...event.data.arguments,
                    prompt: `Review target: ${owner}/${repo}#${issueNumber}\nSession SHA: ${"a".repeat(40)}`,
                  },
                },
              }
            : event,
        ),
      },
      {
        name: "the result recorded before the Critic finished",
        events: [recordEvent, ...criticAttempt()],
      },
    ])("rejects a complete claim with $name", async ({ events }) => {
      const github = createPublisherGithub();
      github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
        data: runtimeLog([
          ...events,
          ...(events.some((event) => event === recordEvent) ? [] : [recordEvent]),
        ]),
      });
      const { core } = await runPublisher({ github });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({
          state: CommitStatusState.ERROR,
          description: "Review incomplete: result could not be validated",
        }),
      );
      expect(core.warning).toHaveBeenCalled();
      expect(github.rest.pulls.get).not.toHaveBeenCalled();
    });

    it.each([0, 2])("allows a genuine successful retry with %s blockers", async (blockingCount) => {
      const finalMarker = criticVerdict.replace("iteration=1", "iteration=2");
      const result = { ...passedResult, blockingCount, criticVerdict: finalMarker };
      const github = createPublisherGithub();
      github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
        data: runtimeLog([
          ...criticAttempt(
            criticVerdict
              .replace("reconciliation=pass", "reconciliation=fail")
              .replace("coverage=approve", "coverage=request-expansion"),
          ),
          ...criticAttempt(finalMarker, "critic-2"),
          recording(result),
        ]),
      });
      await runPublisher({
        github,
        output: agentOutput(result),
      });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({
          state: blockingCount === 0 ? CommitStatusState.SUCCESS : CommitStatusState.FAILURE,
        }),
      );
    });

    it("accepts non-failing warnings allowed by the Critic protocol", async () => {
      const marker = criticVerdict
        .replace("finding=pass", "finding=warn")
        .replace("graph=na", "graph=warn")
        .replace("reconciliation=pass", "reconciliation=warn");
      const github = createPublisherGithub();
      github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
        data: criticLog({ ...passedResult, criticVerdict: marker }),
      });
      await runPublisher({
        github,
        output: agentOutput({ ...passedResult, criticVerdict: marker }),
      });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: CommitStatusState.SUCCESS }),
      );
    });

    it.each([
      { name: "missing agent job", jobs: [] },
      {
        name: "failed agent job",
        jobs: [{ id: 789, name: "agent", conclusion: "failure" }],
      },
      {
        name: "ambiguous agent jobs",
        jobs: [
          { id: 789, name: "agent", conclusion: "success" },
          { id: 790, name: "agent", conclusion: "success" },
        ],
      },
    ])("fails closed for $name", async ({ jobs }) => {
      const github = createPublisherGithub();
      github.rest.actions.listJobsForWorkflowRunAttempt.mockResolvedValue({ data: { jobs } });
      await runPublisher({ github });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: CommitStatusState.ERROR }),
      );
      expect(github.rest.actions.downloadJobLogsForWorkflowRun).not.toHaveBeenCalled();
    });

    it.each([
      { name: "empty logs", log: "" },
      { name: "malformed JSON", log: "{invalid" },
      {
        name: "truncated runtime events",
        log: runtimeLog([...criticAttempt(), recordEvent])
          .split("\n")
          .slice(0, -1)
          .join("\n"),
      },
      { name: "a failed runtime", log: criticLog().replace('"exitCode":0', '"exitCode":1') },
    ])("fails closed for $name", async ({ log }) => {
      const github = createPublisherGithub();
      github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({ data: log });
      await runPublisher({ github });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: CommitStatusState.ERROR }),
      );
    });

    it("does not accept markers printed by post-processing after the runtime exits", async () => {
      const github = createPublisherGithub();
      const log = runtimeLog([recordEvent]);
      github.rest.actions.downloadJobLogsForWorkflowRun.mockResolvedValue({
        data: `${log}\n${criticLog()}`,
      });
      await runPublisher({ github });
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: CommitStatusState.ERROR }),
      );
    });

    it("fails closed and logs a job-log download error", async () => {
      const github = createPublisherGithub();
      github.rest.actions.downloadJobLogsForWorkflowRun.mockRejectedValue(
        new Error("logs expired"),
      );
      const { core } = await runPublisher({ github });
      expect(core.warning).toHaveBeenCalledWith("logs expired");
      expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
        expect.objectContaining({ state: CommitStatusState.ERROR }),
      );
    });
  });

  it("publishes Manual review required for a scoped clean review", async () => {
    const result = { ...passedResult, reviewScope: SemanticReviewScope.Scoped };
    const { github } = await runPublisher({
      github: createPublisherGithub(result),
      output: agentOutput(result),
    });

    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
      expect.objectContaining({
        state: CommitStatusState.ERROR,
        description: "Manual review required: scoped review requires manual signoff",
      }),
    );
  });

  describe("PR size limits", () => {
    const OVER_LIMITS =
      "Manual review required: specification/ changes exceed 50 files or 5000 lines";
    const spec = (name: string, lines = 1) => ({
      filename: `specification/foo/${name}.json`,
      additions: lines,
      deletions: 0,
    });
    const doc = (name: string) => ({
      filename: `documentation/${name}.md`,
      additions: 1,
      deletions: 0,
    });
    const times = <T>(count: number, build: (i: number) => T) =>
      Array.from({ length: count }, (_, i) => build(i));

    /** Publishes for a PR with the given totals; `files` is what `pulls.listFiles` returns. */
    async function publish(
      totals: { changed_files: number; additions: number; deletions: number },
      files: unknown[] = [],
    ) {
      const github = createPublisherGithub();
      github.rest.pulls.get.mockResolvedValue({ data: { number: issueNumber, ...totals } });
      github.rest.pulls.listFiles.mockResolvedValue({ data: files });
      return (await runPublisher({ github })).github;
    }
    const published = (github: ReturnType<typeof createPublisherGithub>) =>
      github.rest.repos.createCommitStatus.mock.calls[0][0] as {
        state: string;
        description: string;
      };
    const publishedState = (github: ReturnType<typeof createPublisherGithub>) =>
      published(github).state;
    const publishedDescription = (github: ReturnType<typeof createPublisherGithub>) =>
      published(github).description;

    it.each([
      { name: "a small PR", totals: { changed_files: 1, additions: 10, deletions: 5 } },
      { name: "exactly 50 files", totals: { changed_files: 50, additions: 50, deletions: 0 } },
      {
        name: "exactly 5,000 lines",
        totals: { changed_files: 1, additions: 3_000, deletions: 2_000 },
      },
    ])("does not list files for $name", async ({ totals }) => {
      const github = await publish(totals);

      expect(github.rest.pulls.listFiles).not.toHaveBeenCalled();
      expect(publishedState(github)).toBe(CommitStatusState.SUCCESS);
    });

    it.each([
      {
        name: "zero reported files",
        changed_files: 0,
        reason: "GitHub could not compute the PR's size",
      },
      // GitHub lists at most 3,000 files and does not say when it truncated the list.
      {
        name: "3,000 or more files",
        changed_files: 3_000,
        reason: "PR has 3000 or more changed files",
      },
    ])(
      "requires manual review without listing files for $name",
      async ({ changed_files, reason }) => {
        const github = await publish({ changed_files, additions: 0, deletions: 0 });

        expect(github.rest.pulls.listFiles).not.toHaveBeenCalled();
        expect(publishedDescription(github)).toBe(`Manual review required: ${reason}`);
      },
    );

    it("lists the files of the trusted PR when the totals are over the limits", async () => {
      const github = await publish({ changed_files: 51, additions: 51, deletions: 0 }, [spec("a")]);

      expect(github.rest.pulls.listFiles).toHaveBeenCalledWith(
        expect.objectContaining({ owner, repo, pull_number: issueNumber }),
      );
    });

    it("passes when only files outside specification/ push the PR over the limits", async () => {
      const files = [spec("a"), ...times(60, (i) => doc(`d${i}`))];
      const github = await publish({ changed_files: 61, additions: 61, deletions: 0 }, files);

      expect(publishedState(github)).toBe(CommitStatusState.SUCCESS);
    });

    it("passes when TypeSpec and Swagger examples push both totals over the limits", async () => {
      const files = [
        spec("model", 5_000),
        ...times(60, (i) => ({
          filename:
            i % 2 === 0
              ? `specification/foo/Foo.Management/examples/2026-01-01/f${i}.json`
              : `specification/foo/resource-manager/Microsoft.Foo/stable/2026-01-01/examples/f${i}.json`,
          additions: 100,
          deletions: 100,
        })),
      ];
      const github = await publish(
        { changed_files: 61, additions: 11_000, deletions: 6_000 },
        files,
      );

      expect(github.rest.pulls.listFiles).toHaveBeenCalledOnce();
      expect(publishedState(github)).toBe(CommitStatusState.SUCCESS);
    });

    it.each([
      { name: "too many specification files", files: times(51, (i) => spec(`f${i}`)) },
      { name: "too many specification lines", files: [spec("big", 5_001)] },
    ])("requires manual review for $name", async ({ files }) => {
      const additions = files.reduce((total, file) => total + file.additions, 0);
      const github = await publish({ changed_files: 51, additions, deletions: 0 }, files);

      expect(publishedDescription(github)).toBe(OVER_LIMITS);
    });

    it("overrides a Changes requested result when the PR is over the limits", async () => {
      // The model claimed a full review of an oversized PR, so its Blocking count is not trusted.
      const github = createPublisherGithub(newBlocker);
      github.rest.pulls.get.mockResolvedValue({
        data: { number: issueNumber, changed_files: 51, additions: 51, deletions: 0 },
      });
      github.rest.pulls.listFiles.mockResolvedValue({ data: times(51, (i) => spec(`f${i}`)) });

      const { github: g } = await runPublisher({
        github,
        output: agentOutput(newBlocker),
      });
      expect(publishedDescription(g)).toBe(OVER_LIMITS);
      expect(g.rest.issues.addLabels).not.toHaveBeenCalled();
    });

    it.each([
      {
        name: "a scoped review",
        result: { ...passedResult, reviewScope: SemanticReviewScope.Scoped },
        description: "Manual review required: scoped review requires manual signoff",
      },
      {
        name: "an incomplete review",
        result: {
          ...passedResult,
          completion: SemanticReviewCompletion.Incomplete,
          incompleteReason: SemanticReviewIncompleteReason.ToolFailure,
        },
        description: "Review incomplete: tool-failure",
      },
    ])(
      "skips the size check for $name, which already withholds signoff",
      async ({ result, description }) => {
        const github = createPublisherGithub(result);
        github.rest.pulls.get.mockResolvedValue({
          data: { number: issueNumber, changed_files: 500, additions: 9_000, deletions: 0 },
        });

        const { github: g } = await runPublisher({ github, output: agentOutput(result) });
        expect(g.rest.pulls.get).not.toHaveBeenCalled();
        expect(g.rest.pulls.listFiles).not.toHaveBeenCalled();
        expect(publishedDescription(g)).toBe(description);
      },
    );

    it("logs each step of the size decision", async () => {
      const github = createPublisherGithub();
      github.rest.pulls.get.mockResolvedValue({
        data: { number: issueNumber, changed_files: 61, additions: 61, deletions: 0 },
      });
      github.rest.pulls.listFiles.mockResolvedValue({
        data: [spec("a"), ...times(60, (i) => doc(`d${i}`))],
      });

      const { core } = await runPublisher({ github });
      const logged = core.info.mock.calls.map(([message]) => String(message));
      expect(logged).toEqual(
        expect.arrayContaining([
          expect.stringContaining("Reviewer reported: scope=full, completeness=complete"),
          expect.stringContaining("size: 61 files, +61 -0 lines"),
          expect.stringContaining("counting only the specification/ changes"),
          expect.stringContaining("page 1: 1 specification/ files, 1 lines so far"),
          expect.stringContaining("specification/ changes are within the limits: 1 files, 1 lines"),
        ]),
      );
    });

    describe("paginating the file list", () => {
      const PAGE_SIZE = 100;
      const page = (start: number, count: number, prefix: string) =>
        Array.from({ length: count }, (_, i) => ({
          filename: `${prefix}/f${start + i}.json`,
          additions: 1,
          deletions: 0,
        }));

      /** Serves `pages` through paginate's map function, honouring `done()` like Octokit does. */
      function withPages(pages: ReturnType<typeof page>[], changedFiles: number) {
        const github = createPublisherGithub();
        github.rest.pulls.get.mockResolvedValue({
          data: {
            number: issueNumber,
            changed_files: changedFiles,
            additions: changedFiles,
            deletions: 0,
          },
        });
        const requested: number[] = [];
        const originalPaginate = github.paginate;
        type MapPage = (response: { data: unknown[] }, done: () => void) => unknown[];
        github.paginate = (async (fn: unknown, params: unknown, mapFn?: MapPage) => {
          if (fn !== github.rest.pulls.listFiles || !mapFn) {
            return originalPaginate(fn as never, params as never);
          }
          const result: unknown[] = [];
          let stopped = false;
          for (const [index, data] of pages.entries()) {
            requested.push(index);
            result.push(...mapFn({ data }, () => (stopped = true)));
            if (stopped) break;
          }
          return result;
        }) as typeof github.paginate;
        return { github, requested };
      }

      it("stops after the first page when its specification/ files already exceed the limits", async () => {
        const { github, requested } = withPages(
          [
            page(0, PAGE_SIZE, "specification/foo"),
            page(PAGE_SIZE, PAGE_SIZE, "specification/foo"),
            page(2 * PAGE_SIZE, 50, "specification/foo"),
          ],
          250,
        );

        const { github: g } = await runPublisher({ github });
        expect(requested).toEqual([0]);
        expect(publishedDescription(g)).toBe(OVER_LIMITS);
      });

      it("keeps paginating while the specification/ files seen are still within the limits", async () => {
        // 250 files, but only 10 are under specification/, so no page can settle the answer early.
        const { github, requested } = withPages(
          [
            page(0, PAGE_SIZE, "documentation"),
            page(PAGE_SIZE, PAGE_SIZE, "documentation"),
            [...page(2 * PAGE_SIZE, 40, "documentation"), ...page(0, 10, "specification/foo")],
          ],
          250,
        );

        const { github: g } = await runPublisher({ github });
        expect(requested).toEqual([0, 1, 2]);
        expect(publishedState(g)).toBe(CommitStatusState.SUCCESS);
      });

      it("continues past example-only pages to detect oversized specifications", async () => {
        const { github, requested } = withPages(
          [
            page(0, PAGE_SIZE, "specification/foo/Foo.Management/examples"),
            page(0, 51, "specification/foo/resource-manager/Microsoft.Foo/stable/2026-01-01"),
          ],
          151,
        );

        const { github: g } = await runPublisher({ github });
        expect(requested).toEqual([0, 1]);
        expect(publishedDescription(g)).toBe(OVER_LIMITS);
      });
    });
  });
  it.each([
    {
      name: "missing agent output",
      options: { includeOutput: false },
      logged: "ENOENT",
    },
    {
      name: "missing semantic item",
      options: { output: { items: [] } },
      logged: "Expected one ARM semantic review result, found 0",
    },
    {
      name: "invalid Blocking count",
      options: {
        output: {
          items: [{ ...agentOutput().items[0], blocking_count: "not-a-number" }],
        },
      },
      logged: "Invalid ARM semantic review Blocking count",
    },
  ])("publishes Review incomplete for $name", async ({ options, logged }) => {
    const { github, core } = await runPublisher(options);

    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
      expect.objectContaining({
        state: CommitStatusState.ERROR,
        description: "Review incomplete: result could not be validated",
      }),
    );
    // The details go to the run log, not the public status description.
    expect(core.warning).toHaveBeenCalledWith(expect.stringContaining(logged));
  });

  it("publishes Review incomplete when the output path is not set", async () => {
    const { github } = await runPublisher({ setOutputPath: false });

    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith(
      expect.objectContaining({
        state: CommitStatusState.ERROR,
        description: "Review incomplete: result could not be validated",
      }),
    );
  });

  it("logs a thrown value that is not an Error", async () => {
    const github = createPublisherGithub();
    github.rest.pulls.get.mockRejectedValue("plain string failure");

    const { github: g, core } = await runPublisher({ github });
    expect(g.rest.repos.createCommitStatus).toHaveBeenCalledWith(
      expect.objectContaining({ state: CommitStatusState.ERROR }),
    );
    expect(core.warning).toHaveBeenCalledWith("plain string failure");
  });

  it("publishes Review incomplete without exposing the error when the PR cannot be read", async () => {
    const github = createPublisherGithub();
    github.rest.pulls.get.mockRejectedValue(new Error("boom: /home/runner/work/_temp/secret"));

    const { github: g, core } = await runPublisher({ github });
    expect(g.rest.repos.createCommitStatus).toHaveBeenCalledWith(
      expect.objectContaining({
        state: CommitStatusState.ERROR,
        description: "Review incomplete: result could not be validated",
      }),
    );
    expect(core.warning).toHaveBeenCalledWith(expect.stringContaining("boom"));
  });

  it("does nothing when trusted PR/SHA correlation is missing", async () => {
    const github = createPublisherGithub();
    github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({
      data: { artifacts: [] },
    });

    const execution = await runPublisher({ github });
    expect(execution.result).toEqual({
      headSha: "",
      issueNumber: 0,
      statusPublished: false,
    });
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });
});

describe("finalizeUnpublishedArmSemanticReview", () => {
  const ownedPending = {
    context: ARM_SEMANTIC_REVIEW_STATUS,
    state: CommitStatusState.PENDING,
    target_url: `${runUrl}/attempts/${runAttempt}`,
    updated_at: "2026-01-01T00:00:00Z",
  };

  async function runFinalizer(statuses: unknown[], github = createPublisherGithub()) {
    github.rest.repos.getCombinedStatusForRef.mockResolvedValue({
      data: { statuses, total_count: statuses.length },
    });
    const previousRunAttempt = process.env.GITHUB_RUN_ATTEMPT;
    process.env.GITHUB_RUN_ATTEMPT = String(runAttempt);
    try {
      const result = await finalizeUnpublishedArmSemanticReview({
        github,
        context: { repo: { owner, repo }, runId, serverUrl: "https://github.com" },
        core: createMockCore(),
      } as unknown as GitHubScriptArgs);
      return { github, result };
    } finally {
      if (previousRunAttempt === undefined) {
        delete process.env.GITHUB_RUN_ATTEMPT;
      } else {
        process.env.GITHUB_RUN_ATTEMPT = previousRunAttempt;
      }
    }
  }

  it("resolves a Pending status owned by this run as Review incomplete", async () => {
    const { github, result } = await runFinalizer([ownedPending]);

    expect(result).toEqual({ statusPublished: true });
    expect(github.rest.repos.getCombinedStatusForRef).toHaveBeenCalledExactlyOnceWith({
      owner,
      repo,
      ref: headSha,
      per_page: PER_PAGE_MAX,
      page: 1,
    });
    expect(github.rest.repos.listCommitStatusesForRef).not.toHaveBeenCalled();
    expect(github.rest.repos.createCommitStatus).toHaveBeenCalledWith({
      owner,
      repo,
      sha: headSha,
      state: CommitStatusState.ERROR,
      context: ARM_SEMANTIC_REVIEW_STATUS,
      description: "Review incomplete: reviewer did not publish a result",
      target_url: `${runUrl}/attempts/${runAttempt}`,
    });
  });

  it("finds the owned Pending status after the first page of latest contexts", async () => {
    const github = createPublisherGithub();
    const otherStatuses = Array.from({ length: PER_PAGE_MAX }, (_, index) => ({
      ...ownedPending,
      context: `other-status-${index}`,
    }));
    github.rest.repos.getCombinedStatusForRef
      .mockResolvedValueOnce({
        data: { statuses: otherStatuses, total_count: PER_PAGE_MAX + 1 },
      })
      .mockResolvedValueOnce({
        data: { statuses: [ownedPending], total_count: PER_PAGE_MAX + 1 },
      });

    const { result } = await runFinalizer([], github);

    expect(result).toEqual({ statusPublished: true });
    expect(github.rest.repos.getCombinedStatusForRef).toHaveBeenCalledTimes(2);
    expect(github.rest.repos.getCombinedStatusForRef).toHaveBeenLastCalledWith({
      owner,
      repo,
      ref: headSha,
      per_page: PER_PAGE_MAX,
      page: 2,
    });
    expect(github.rest.repos.listCommitStatusesForRef).not.toHaveBeenCalled();
  });

  it("does not resolve a Pending status belonging to an unrelated context", async () => {
    const { github, result } = await runFinalizer([
      { ...ownedPending, context: "Swagger LintDiff" },
    ]);

    expect(result).toEqual({ statusPublished: false });
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });

  it("does not publish from an incomplete latest-status response", async () => {
    const github = createPublisherGithub();
    github.rest.repos.getCombinedStatusForRef
      .mockResolvedValueOnce({ data: { statuses: [ownedPending], total_count: 2 } })
      .mockResolvedValueOnce({ data: { statuses: [], total_count: 2 } });

    await expect(runFinalizer([], github)).rejects.toThrow("Incomplete commit statuses");
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });

  it("does not publish when the latest-status API read fails", async () => {
    const github = createPublisherGithub();
    github.rest.repos.getCombinedStatusForRef.mockRejectedValueOnce(
      Object.assign(new Error("API rate limit exceeded for installation"), { status: 403 }),
    );

    await expect(runFinalizer([], github)).rejects.toThrow("API rate limit exceeded");
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });

  it("never publishes a manual-review hold for an unpublished result", async () => {
    const { github } = await runFinalizer([ownedPending]);

    const status = github.rest.repos.createCommitStatus.mock.calls[0]?.[0] as {
      description: string;
    };
    expect(getSemanticReviewOutcome({ state: "error", description: status.description })).toBe(
      SemanticReviewOutcome.ReviewIncomplete,
    );
  });

  it.each([
    { name: "there is no status", statuses: [] },
    {
      name: "the record job already published a result",
      statuses: [
        {
          ...ownedPending,
          state: CommitStatusState.SUCCESS,
          updated_at: "2026-01-01T00:00:01Z",
        },
      ],
    },
    {
      name: "a newer run owns the newest status",
      statuses: [
        {
          ...ownedPending,
          target_url: "https://github.com/Azure/azure-rest-api-specs/actions/runs/789/attempts/1",
          updated_at: "2026-01-01T00:00:01Z",
        },
      ],
    },
    {
      name: "a newer attempt of this run owns the newest status",
      statuses: [
        {
          ...ownedPending,
          target_url: `${runUrl}/attempts/2`,
          updated_at: "2026-01-01T00:00:01Z",
        },
      ],
    },
  ])("leaves the status unchanged when $name", async ({ statuses }) => {
    const { github, result } = await runFinalizer(statuses);

    expect(result).toEqual({ statusPublished: false });
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });

  it("leaves the status unchanged when the run has no trusted head SHA", async () => {
    const github = createPublisherGithub();
    github.rest.actions.listWorkflowRunArtifacts.mockResolvedValue({ data: { artifacts: [] } });

    const { result } = await runFinalizer([ownedPending], github);

    expect(result).toEqual({ statusPublished: false });
    expect(github.rest.repos.getCombinedStatusForRef).not.toHaveBeenCalled();
    expect(github.rest.repos.listCommitStatusesForRef).not.toHaveBeenCalled();
    expect(github.rest.repos.createCommitStatus).not.toHaveBeenCalled();
  });
});
